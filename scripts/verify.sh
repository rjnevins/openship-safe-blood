#!/usr/bin/env bash
# OpenShip Safe verify gate.
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.blood/bin:$PATH"
export BLOOD_TOOLCHAIN="${BLOOD_TOOLCHAIN:-0.0.24}"
echo "== check =="
blood check
echo "== test =="
blood test
echo "== lint =="
blood lint
echo "== build =="
blood build openship.cli.main -o ./openship-safe
blood build openship.ui.main -o ./openship-ui-app
echo "== smoke =="
state=$(mktemp -d /private/var/folders/66/_nk3hhy90fl7bzzf59b16n9h0000gn/T/opencode/openship-safe-smoke.XXXXXX)/apps.json
./openship-safe app list --state "$state" >/dev/null
./openship-safe app register finhub-rust --name "FinHub (Rust)" --language rust --source /Users/rj/Projects/finhub --revision e124343a2e737d1363f42a3bee4fb1aa1ee99abc --state "$state" >/dev/null
./openship-safe app review finhub-rust --date 2026-12-22 --revision e124343a2e737d1363f42a3bee4fb1aa1ee99abc --verdict green --state "$state" >/dev/null
./openship-safe app deploy finhub-rust --revision e124343a2e737d1363f42a3bee4fb1aa1ee99abc --record-only --state "$state" >/dev/null
./openship-safe app show finhub-rust --state "$state" >/dev/null
echo "== e2e =="
./scripts/e2e.sh
echo "== verify: OK =="
