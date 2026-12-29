#!/usr/bin/env bash
# End-to-end smoke test for the built OpenShip Safe binary.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.blood/bin:$PATH"
export BLOOD_TOOLCHAIN="${BLOOD_TOOLCHAIN:-0.0.24}"
bin=./openship-safe
state=$(mktemp -d /private/var/folders/66/_nk3hhy90fl7bzzf59b16n9h0000gn/T/opencode/openship-safe-e2e.XXXXXX)/apps.json
source=$(mktemp -d /private/var/folders/66/_nk3hhy90fl7bzzf59b16n9h0000gn/T/opencode/openship-safe-e2e-source.XXXXXX)
git -C "$source" init -q
rev=e124343a2e737d1363f42a3bee4fb1aa1ee99abc

expect_code() {
  local want="$1"; shift
  set +e
  "$@" >/dev/null 2>&1
  local got=$?
  set -e
  if [ "$got" -ne "$want" ]; then
    echo "expected exit $want, got $got: $*" >&2
    exit 1
  fi
}

# Help and empty list.
expect_code 0 "$bin" --help
expect_code 0 "$bin" app list --state "$state"
json_list=$("$bin" app list --state "$state" --json)
case "$json_list" in
  *'"schema_version"'*'"apps"'*) ;;
  *) echo "JSON list did not contain registry JSON: $json_list" >&2; exit 1 ;;
esac

# Register, review, record-only deploy, command deploy, rollback.
expect_code 0 "$bin" app register finhub-rust --name "FinHub (Rust)" --language rust --source "$source" --revision "$rev" --state "$state"
review_json=$("$bin" app review finhub-rust --date 2026-12-22 --revision "$rev" --verdict green --state "$state" --json)
case "$review_json" in
  *'"last_review_signature_alg":"ML-DSA-65"'*) ;;
  *) echo "Review JSON did not name ML-DSA-65: $review_json" >&2; exit 1 ;;
esac
case "$review_json" in
  *'"last_review_signature":"'*) ;;
  *) echo "Review JSON did not contain a signature: $review_json" >&2; exit 1 ;;
esac
expect_code 0 "$bin" app deploy finhub-rust --revision "$rev" --record-only --state "$state"
expect_code 0 "$bin" app deploy finhub-rust --revision "$rev" --program git --arg status --state "$state"
expect_code 0 "$bin" app rollback finhub-rust --deployment "finhub-rust-1-$rev" --state "$state"

# Failed deploy and logs.
expect_code 1 "$bin" app deploy finhub-rust --revision "$rev" --program git --arg status --arg --no-such-option --state "$state"
logs=$("$bin" app logs finhub-rust --state "$state")
case "$logs" in
  *"status: failed"*) ;;
  *) echo "logs did not show failed deployment: $logs" >&2; exit 1 ;;
esac

# Health check against a closed local port -> unhealthy.
expect_code 0 "$bin" app register finhub-rust --name "FinHub (Rust)" --language rust --source "$source" --revision "$rev" --health-url http://127.0.0.1:1/health --state "$state"
expect_code 1 "$bin" app health finhub-rust --state "$state"

# Host trust fail-closed and option injection rejection.
expect_code 3 "$bin" host verify --host server.example.test --user root --trust-file /private/var/folders/66/_nk3hhy90fl7bzzf59b16n9h0000gn/T/opencode/openship-safe-e2e-missing --state "$state"
expect_code 3 "$bin" host verify --host server.example.test --user root --trust-file /private/var/folders/66/_nk3hhy90fl7bzzf59b16n9h0000gn/T/opencode/openship-safe-e2e-missing --pqc-host-key --state "$state"
expect_code 2 "$bin" host verify --host -oProxyCommand=id --user root --trust-file /trust/known_hosts --state "$state"
set +e
json_err=$("$bin" host verify --host -oProxyCommand=id --user root --trust-file /trust/known_hosts --state "$state" --json 2>/dev/null)
json_err_code=$?
set -e
if [ "$json_err_code" -ne 2 ]; then echo "JSON error expected exit 2, got $json_err_code" >&2; exit 1; fi
case "$json_err" in
  *'"ok":false'*'"exitCode"'*) ;;
  *) echo "JSON error did not contain ok:false/exitCode: $json_err" >&2; exit 1 ;;
esac

# Shell interpreter deploy rejection.
expect_code 2 "$bin" app deploy finhub-rust --revision "$rev" --program /bin/sh --arg -c --arg id --state "$state"

# JSON show output.
json_show=$("$bin" app show finhub-rust --state "$state" --json)
case "$json_show" in
  *'"id":"finhub-rust"'*) ;;
  *) echo "JSON show did not contain app JSON: $json_show" >&2; exit 1 ;;
esac

# Tampered signed review blocks deploy.
python3 - "$state" <<'PY'
import json, sys
path = sys.argv[1]
with open(path) as f:
    registry = json.load(f)
for app in registry["apps"]:
    if app["id"] == "finhub-rust":
        app["last_review_report"] = "/tampered/report.md"
with open(path, "w") as f:
    json.dump(registry, f)
PY
expect_code 3 "$bin" app deploy finhub-rust --revision "$rev" --record-only --state "$state"

echo "== e2e: OK =="
