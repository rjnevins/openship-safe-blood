# OpenShip Safe — reverse-engineering evidence and safety decisions

## Sources analyzed

- **Graphify (graphifyy 0.8.51, AST-only):** OpenShip stable tag `v2.1.2` at commit `b38d5a3586b3ce5ff679a0dd01330674260b694b`, cloned into a temporary source tree and extracted over `apps`, `packages`, and `scripts`.
  - 8,599 code files, 57,183 nodes, 145,703 edges, 2,211 communities.
  - Top god nodes include `useI18n()` (degree 1,825), `repos` (704), `AppError` (597), `safeErrorMessage()` (571), `operationContext()` (558).
  - Query/explain evidence traced `connectSshClient()` -> `reconcileKnownHosts()` and showed `ssh-support.ts` owns `reconcileKnownHosts`, `parseKnownHostsEntries`, and `execFileText`.
  - Summary saved at `docs/graphify-openship-summary.json`; full stats at `docs/graphify-openship-stats.json`.
- **REA (rea-agents 7.2.0, static JavaScript/Electron application analysis):** selected OpenShip desktop sources `apps/desktop/src/main/index.ts`, `apps/desktop/src/main/updater.ts`, `apps/desktop/src/preload/index.ts`, and `apps/desktop/package.json`.
  - 3 parsed JavaScript files, 6,027 AST nodes, 182 findings, 1 BrowserWindow, 4 explicit web preferences, 1 preload entrypoint, 1 context bridge API, 52 exposed API members, 38 IPC operations, 37 literal channels, 1 main handler, 30 renderer transmissions, 7 renderer listeners, 1 protocol registration, 1 sender-validation observation.
  - Coverage was partial: 7,687 inventoried files outside the selected source scope, 86,044 semantic unknowns, 24 limitations. REA did not execute the app; it analyzed inert syntax.
  - Summary saved at `docs/rea-openship-desktop-summary.json`; full Evidence bundle retained at `~/.local/share/pal-app-audits/openship-v2.1.2-rea-desktop.json`.

## Why OpenShip v2.1.2 was held

1. **SSH trust mutation:** `connectSshClient()` calls `reconcileKnownHosts()` before connecting on non-Cloudflare transports. `ssh-support.ts` reads the operator's default `~/.ssh/known_hosts`, compares entries with unauthenticated `ssh-keyscan`, and removes entries for the destination when none match. That is not fail-closed and can destroy existing trust.
2. **Vulnerable WebSocket dependency:** self-hosted API declares `ws`; root lock resolves `8.22.2`, flagged by GHSA-37g9-w4hg-h9qr, fixed in `8.23.0`.
3. **Host Docker socket blast radius:** Linux Compose API mounts the host Docker socket and uses host networking/SSH for host operations. Not malware, but too broad for initial qualification.
4. **Release provenance gap:** Apple signing/notarization jobs succeeded and the ARM64 DMG manifest signature verified, but the actual DMG bytes were not independently fetched/verified and the release is mutable.

## What OpenShip Safe changes

- **No default `known_hosts` mutation.** `host verify` reads a pinned trust file, rejects missing/empty files, runs `ssh -F /dev/null -o BatchMode=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=<pinned> -o IdentitiesOnly=yes -o ConnectTimeout=10`, forces hybrid ML-KEM KEX (`KexAlgorithms=mlkem768x25519-sha256`), and fails closed on mismatch. It never runs `ssh-keyscan` or `ssh-keygen -R`. `--pqc-host-key` additionally forces ML-DSA hybrid host key (`HostKeyAlgorithms=ssh-mldsa44-ed25519`) and fails closed if unavailable.
- **PQC-signed review gate before deploy.** Deploy requires a recorded green review of the exact revision and a valid ML-DSA-65 signature. Missing review, amber/red verdict, revision mismatch, missing signature, or tampered signature blocks deploy (exit 3).
- **No shell deployment.** Deploy commands are `program` + argv array through `std.sys.Process`, with a bounded timeout; no shell interpolation, no Docker socket, no JS dependency chain.
- **Retained rollback.** Successful/recorded deployments retain their command/revision; rollback re-runs or restores the retained release, and a failed rollback leaves the current active deployment intact.
- **Plain local state.** App register is JSON at `~/.local/share/openship-safe/apps.json` (or `--state`), written atomically through Blood's `std.sys.write_text`.
- **Health/logs are observable.** Health uses system `curl` with bounded timeout and records HTTP status; logs show stored deployment stdout/stderr capped at 8,000 bytes.

## Verification of OpenShip Safe

- `blood check`: ok under Blood 0.0.19 and 0.0.24.
- `blood test`: 57 tests passed (core, store, CLI, PQC) under Blood 0.0.24; 49 tests passed under Blood 0.0.19 before the PQC update.
- `blood lint`: 0 findings; `blood lint --dead`: 0 dead definitions.
- `blood build openship.cli.main -o ./openship-safe`: built successfully.
- Binary smoke test: register FinHub (Rust), green review, record-only deploy, show, logs, JSON list, and missing-trust-file host verification (exit 3) all behaved as expected.
- End-to-end `scripts/e2e.sh`: JSON list/show output, ML-DSA-65 review signature assertion, help exit 0, review gate, record-only and command deploy, rollback, failed deploy/logs, health unhealthy exit, missing trust exit 3, `--pqc-host-key` missing-trust exit 3, option-injection host exit 2, shell-program deploy exit 2, tampered-review deploy exit 3.
- Review fixes: JSON mode now emits command JSON instead of only `ok/exitCode`; JSON error responses are encoded with `std.json.encode`; `--help` exits 0 with usage; SSH host/user validation rejects option injection; trust file must be absolute; deploy rejects shell interpreters; source paths reject `..` traversal segments.
- VulnHunter audit (2026-12-27): 4 confirmed Low findings fixed and verified (registry cadence overflow trap, rollback command validation bypass, wrapper shell-interpreter validation bypass, signed review payload newline ambiguity); report in `openship-safe-blood_VULNHUNT_RESULTS_2026-12-27-155512/README.md`, summary in `docs/VULNHUNTER-AUDIT.md`. Gates phase 1 `NOT ENFORCED (scaffold 0 rows; no Blood pack matched)`, phases 2/2b/3/4 `PASS`; all four exploit tests PASS.
- Post-fix live CLI probes: tampered cadence rejected exit 2; tampered rollback shell command rejected exit 2; wrapper shell payloads rejected exit 2; tampered signed review payload rejected exit 3.
- Freefall CLI walkthrough (2026-12-27): with terminal Screen Recording/Accessibility permissions OK, `--capture-backend auto` (screencapturekit) and local `openai-compatible:qwen4-35b-q5` (`FREEFALL_MAX_TOKENS=2048`) opened Terminal and ran OpenShip Safe commands: `app list --json` (`{"schema_version":1,"apps":[]}`), `app register finhub-rust`, `app review --verdict green` (ML-DSA-65 signature), `app deploy --record-only` (`recorded`), `app rollback` (`rolled_back`), `app register --health-url`, `app health` (`unhealthy`, curl error 7), `host verify` missing trust (exit 3 blocked), `app deploy --program git --arg status` (`succeeded`, exit 0, git status stdout), `app logs`, and `app show`. Final state file verified: active deployment `finhub-rust-3` succeeded, deployments recorded/rolled_back/succeeded, last health unhealthy, review Green ML-DSA-65. Freefall.app MCP `freefall_observe` still returns `no screen frame` because Freefall.app's recorded permissions show MISSING; CLI screencapturekit works with terminal permissions OK.
- Native desktop app + Freefall GUI walkthrough (2026-12-28): `openship-ui` built with Blood `ui.run` and installed as `/Applications/OpenShip Safe.app` (Info.plist, icon, ad-hoc codesign). Freefall CLI (`screencapturekit`, local qwen4, `FREEFALL_MAX_TOKENS=4096`) captured the app window and clicked Register FinHub, Review Green, Deploy Record, Rollback, Health Check, and Host Verify. Verified state: `finhub-rust` registered with health URL `http://127.0.0.1:1/health`, review Green ML-DSA-65, deployments recorded/rolled_back/rolled_back with active `finhub-rust-4`, last health `unhealthy` curl error 7. Freefall.app MCP observe still reports `no screen frame` due Freefall.app recorded permissions MISSING; CLI screencapturekit works with terminal permissions OK.
- Source-only strict RepoBeagle scan of current source snapshot at revision `79d33bf` (docs excluded, privacy checks skipped): YELLOW, 0 critical/high/medium, 1 low finding (`Coverage-low`: only 10.0% of source bytes inspected; Blood and C FFI shim have limited language-aware coverage). Privacy-enabled scan: YELLOW, 0 critical/high, 4 low findings (`pii-email` example.test, `data-retention`, `privacy-doc`, `Coverage-low`). Evidence saved at `~/.local/share/pal-app-audits/openship-safe-source.json` and `openship-safe-source-privacy.json`.
- Full OpenShip Graphify graph saved at `~/.local/share/pal-app-audits/openship-v2.1.2-graph.json`; stats at `openship-v2.1.2-graph-stats.json`.
