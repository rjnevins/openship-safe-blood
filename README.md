# OpenShip Safe — Blood app control plane

[![License: MITNC-1.1](https://img.shields.io/badge/License-MITNC--1.1-red.svg)](https://github.com/the-shop/mitnc/blob/v1.1/LICENSE)

A fail-closed, local app-management CLI built in Blood (0.0.24 pre-alpha; originally built on 0.0.19). It is a safe replacement for the OpenShip v2.1.2 paths that were held after review: it does not mutate the operator's default SSH `known_hosts`, does not use a Docker socket, does not run shell deploy commands, and does not depend on the vulnerable JS dependency chain. Post-quantum update: review records are signed with ML-DSA-65 through OpenSSL 4.1 EVP, and host verification enforces hybrid ML-KEM SSH key exchange.

## Layout

- `openship-core` — app register, review verdicts, validation, deploy/rollback gates, ML-DSA-65 review signature verification.
- `openship-pqc` — OpenSSL 4.1 EVP FFI bindings for ML-DSA-65 key generation, signing, and verification.
- `openship-store` — JSON persistence for the app register and deployment history.
- `openship-cli` — CLI commands: `app list/show/register/review/deploy/rollback/health/logs`, `host verify`.
- `openship-ui` — native Blood desktop app (`ui.run`) with an OpenShip Safe dashboard and CLI-backed actions; packaged as `/Applications/OpenShip Safe.app`.
- `docs/` — Graphify and REA evidence from OpenShip v2.1.2, upstream Blood notes, PQC upgrade notes, and safety decisions.

## Commands

```sh
export PATH="$HOME/.blood/bin:$PATH"
export BLOOD_TOOLCHAIN=0.0.24
cd ~/Projects/openship-safe-blood
blood check
blood test
blood lint
blood build openship.cli.main -o ./openship-safe
blood build openship.ui.main -o ./openship-ui-app
./scripts/package_app.sh
```

Desktop app: `./scripts/package_app.sh` builds the Blood UI binary, generates `OpenShipSafe.icns`, and installs `/Applications/OpenShip Safe.app` (Info.plist, ad-hoc codesign). Launch it from Applications/Launchpad; the window shows a clickable registered-apps list, selected app detail, and action buttons (Register FinHub Demo, Review Selected Green, Deploy Selected Record, Rollback Selected, Health Check Selected, Host Verify) that run OpenShip Safe commands on the selected app, plus command output.

CLI usage:

```text
openship-safe app list [--json]
openship-safe app show <id> [--json]
openship-safe app register <id> --name <name> --language <lang> --source <path>
    [--repo <url>] [--revision <sha>] [--deploy-target <target>] [--health-url <url>]
    [--review-cadence <days>] [--status <active|paused|retired>] [--state <path>] [--json]
openship-safe app review <id> --date <YYYY-MM-DD> --revision <sha> --verdict <green|amber|red>
    [--report <path>] [--next-review <YYYY-MM-DD>] [--finding <text>]... [--state <path>] [--json]
openship-safe app deploy <id> --revision <sha> [--program <program>] [--arg <arg>]...
    [--timeout <seconds>] [--record-only] [--state <path>] [--json]
openship-safe app rollback <id> --deployment <id> [--state <path>] [--json]
openship-safe app health <id> [--state <path>] [--json]
openship-safe app logs <id> [--deployment <id>] [--state <path>] [--json]
openship-safe host verify --host <host> --user <user> --trust-file <path>
    [--port <port>] [--pqc-host-key] [--state <path>] [--json]
```

Default state file: `~/.local/share/openship-safe/apps.json` (override with `--state`).

## Safety properties

1. **Fail-closed SSH trust with PQC KEX.** `host verify` requires an existing non-empty pinned trust file, uses `ssh -F /dev/null` with `StrictHostKeyChecking=yes` and `UserKnownHostsFile=<pinned>`, forces `KexAlgorithms=mlkem768x25519-sha256` (hybrid ML-KEM-768 + X25519), and never runs `ssh-keyscan` or `ssh-keygen -R`. It does not touch `~/.ssh/known_hosts`. `--pqc-host-key` additionally forces `HostKeyAlgorithms=ssh-mldsa44-ed25519` (hybrid ML-DSA-44 + Ed25519) and fails closed if the host does not offer it.
2. **PQC-signed review gate.** `app review` generates an ML-DSA-65 keypair, signs the canonical review payload, and stores the signature, public key, and algorithm with the review record. Deploy is allowed only when the app has a recorded green review of the exact revision and a valid ML-DSA-65 signature; missing review, amber/red verdict, revision mismatch, missing signature, or tampered signature returns exit code 3.
3. **No shell deploy.** Deploy commands are a program plus argv array through `std.sys.Process`, bounded by timeout; no shell interpolation.
4. **Retained rollback.** Successful/recorded deployments retain their command/revision. Rollback restores a retained release; a failed rollback leaves the current active deployment intact.
5. **Atomic local state.** Registry writes go through `std.sys.write_text` (atomic replacement) and decode failures fail closed.

## Registered apps

The local registry (`~/.local/share/openship-safe/apps.json`) tracks these apps for the desktop dashboard:

| App ID | Name | Language | Revision | Review | Active deployment | Health URL |
|---|---|---|---|---|---|---|
| `openship` | OpenShip Safe | blood | `2d6cd9d896b141530eaccd6f7d6372f185a87aaf` | Green, ML-DSA-65 | `openship-1-2d6cd9d…` | none |
| `openbot-blood` | OpenBot Blood | blood | `b138bf808fdabf37ea326e8d88097bcdb5a460223214919791cbee64ae72f961` | Green, ML-DSA-65 | `openbot-blood-3-b138bf80…` | none |
| `openbot-mobile` | OpenBot Mobile | swift | `6dcc2ddefc0533e6af2ef1710c50b7bbdb7a5738090926f045352997c60e2f47` | Green, ML-DSA-65 | `openbot-mobile-1-6dcc2dde…` | none |
| `finhub-blood` | FinHub Blood | blood | `2cb2b971f7fbf94a5ec5fd3393e53032b4d5d26d34c83f16ff391cf23c35209f` | Green, ML-DSA-65 | `finhub-blood-1-2cb2b971…` | `http://127.0.0.1:8791/healthz` |

The existing `finhub-rust` demo app remains registered. Revisions for the non-git repos are SHA-256 source-snapshot digests; `openship` uses the git commit SHA. The desktop UI selects any registered app and runs review/deploy/rollback/health actions against it.

## Verification

`scripts/verify.sh` runs `blood check`, `blood test`, `blood lint`, builds the binary, smoke-tests it against a temporary state file, and runs `scripts/e2e.sh` end-to-end checks (JSON output, ML-DSA-65 review signature, review gate, deploy/rollback, failed deploy/logs, health, host trust fail-closed, PQC host-key flag fail-closed, option-injection rejection, shell-program rejection, tampered-signature deploy rejection).

Post-fix verification (2026-12-27):
- `blood check` ok; `blood test` 57 picked / 40 executed / 57 passed; `blood lint` 0 findings; `blood lint --dead` 0 dead; `blood build openship.cli.main -o ./openship-safe` ok.
- `scripts/verify.sh` and `scripts/e2e.sh` pass.
- VulnHunter audit: 4 confirmed Low findings fixed and verified (registry cadence overflow trap, rollback command validation bypass, wrapper shell-interpreter validation bypass, signed review payload newline ambiguity); report in `openship-safe-blood_VULNHUNT_RESULTS_2026-12-27-155512/README.md`, summary in `docs/VULNHUNTER-AUDIT.md`.
- Freefall CLI walkthrough (2026-12-27): with terminal Screen Recording/Accessibility permissions OK, `--capture-backend auto` (screencapturekit) and local `openai-compatible:qwen4-35b-q5` (`FREEFALL_MAX_TOKENS=2048`) opened Terminal and ran OpenShip Safe commands: `app list --json` (`{"schema_version":1,"apps":[]}`), `app register finhub-rust`, `app review --verdict green` (ML-DSA-65 signature), `app deploy --record-only` (`recorded`), `app rollback` (`rolled_back`), `app register --health-url`, `app health` (`unhealthy`, curl error 7), `host verify` missing trust (exit 3 blocked), `app deploy --program git --arg status` (`succeeded`, exit 0, git status stdout), `app logs`, and `app show`. Final state file verified: active deployment `finhub-rust-3` succeeded, deployments recorded/rolled_back/succeeded, last health unhealthy, review Green ML-DSA-65. Freefall.app permissions are granted; MCP `freefall_observe` returns frames (readiness.json is stale false, live observe works); CLI screencapturekit also works.
- Native desktop app + Freefall GUI walkthrough (2026-12-28): `openship-ui` built with Blood `ui.run` and installed as `/Applications/OpenShip Safe.app` (Info.plist, icon, ad-hoc codesign). Freefall CLI (`screencapturekit`, local qwen4, `FREEFALL_MAX_TOKENS=4096`) captured the app window and clicked Register FinHub, Review Green, Deploy Record, Rollback, Health Check, and Host Verify. Verified state: `finhub-rust` registered with health URL `http://127.0.0.1:1/health`, review Green ML-DSA-65, deployments recorded/rolled_back/rolled_back with active `finhub-rust-4`, last health `unhealthy` curl error 7. Freefall.app permissions are granted; MCP `freefall_observe` returns frames (readiness.json is stale false, live observe works); CLI screencapturekit also works.
- Registry + generic desktop UI (2026-12-29): registered `openship`, `openbot-blood`, `openbot-mobile`, and `finhub-blood` with green ML-DSA-65 reviews and active deployments. `openship-ui` updated to render a clickable registered-apps list and run review/deploy/rollback/health on the selected app. `scripts/verify.sh` passed (check, 57 tests, lint 0, CLI/UI builds, smoke, e2e). Freefall MCP `freefall_observe` returned frames; accessibility-tree verification confirmed all four apps and generic actions render. UI presses verified selection of OpenBot Blood and FinHub Blood, Review Selected Green, Deploy Selected Record, Rollback Selected, and Health Check Selected; FinHub Blood health returned healthy HTTP 200. OpenBot Blood health check returned "no health URL" (no HTTP health route); OpenBot Mobile and OpenShip Safe have no HTTP health endpoint.

## License

OpenShip Safe is licensed under **MIT + No Capture License (MITNC-1.1)** — a source-available license (not OSI Open Source) that grants MIT-style use, copy, modify, merge, publish, distribute, sublicense, and sell rights to non-Excluded parties while reserving text-and-data-mining rights against AI labs that impose asymmetric research restrictions or VIP gating. The full license text is in [`LICENSE`](LICENSE) with the project copyright notice `Copyright (c) 2026 Precision AI Labs LLC`. SPDX identifier: `LicenseRef-MITNC-1.1`.

## Privacy and secret audit

- No passwords, API keys, tokens, bearer credentials, private keys, `.env*` files, or email addresses are stored in the app source, docs, scripts, or packaged app bundle.
- Personal machine paths and usernames were removed from source, tests, scripts, and the desktop UI. Fixtures now use generic `/workspace/finhub` and `/home/user` paths; the app resolves its state path from `$HOME` at runtime rather than embedding a user path.
- Copyright attribution uses the company notice `Precision AI Labs LLC` rather than a personal name.

## Caveats

- Blood 0.0.24 is pre-alpha; crypto/TLS APIs are unaudited. This tool delegates health checks to system `curl` and host verification to system `ssh`, and does not implement its own TLS stack. ML-DSA-65 signatures come from OpenSSL 4.1 EVP through a narrow FFI shim (`openship-pqc`), not from Blood's unaudited `std.crypto`.
- ML-DSA-65 review signatures are tamper-evident local records: the public key is stored alongside the review record, not externally pinned. External trust anchoring of review keys is not implemented. VulnHunter fixed newline ambiguity in the signed payload and added rollback command validation; the stored-key caveat remains documented.
- `std.Map` is unseeded; CLI flag maps are local and bounded, not exposed to untrusted network input.
- Graphify's AST extractor has no Blood language rules, so the Graphify evidence in `docs/` is from OpenShip's TypeScript source, not this Blood project.
- Upstream check (2026-12-26): latest release is `v0.0.24`. The app compiles, tests (51), lints, and builds under 0.0.24; `blood rewrite --to 0.0.24 --from 0.0.23` found no migration changes. App updates applied: explicit `priv` helpers, `leading-dot` rewrite pass, and scripts/docs target 0.0.24. See `docs/BLOOD-UPSTREAM-0.0.24.md`.
- PQC update (2026-12-27): `openship-pqc` FFI package added; review records signed with ML-DSA-65 and deploy gate verifies signature; host verify enforces hybrid ML-KEM KEX and optional ML-DSA host key. Current test-host sshd configs offer classical host keys (ecdsa-sha2-nistp384/ssh-ed25519), so `--pqc-host-key` fails closed until those daemons offer `ssh-mldsa44-ed25519`. See `docs/PQC-UPGRADE.md`.
