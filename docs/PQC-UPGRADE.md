# OpenShip Safe PQC update — 2026-12-27

**Scope:** update OpenShip Safe (Blood 0.0.24) to post-quantum cryptography for review-record signing and SSH host verification.

## What changed

1. **New `openship-pqc` package.** OpenSSL 4.1 EVP FFI bindings expose ML-DSA-65 key generation, signing, and verification through `openship_pqc_mldsa65_keygen`, `openship_pqc_mldsa65_sign`, and `openship_pqc_mldsa65_verify`. The package links Homebrew OpenSSL 4.1 (`libcrypto`) on macOS and uses a narrow C shim (`pqc_shim.c`). Blood's unaudited `std.crypto` is not used for PQC.
2. **ML-DSA-65-signed review records.** `AppEntry` now carries `last_review_signature`, `last_review_signature_key`, and `last_review_signature_alg`. `app review` generates an ML-DSA-65 keypair, signs the canonical review payload (`openship-safe-review-v1` plus id, revision, verdict, date, report, next-review date, findings), and stores base64 signature/public key plus `ML-DSA-65`.
3. **Fail-closed PQC deploy gate.** `check_deploy_gate` now requires a green review of the exact revision and verifies the stored ML-DSA-65 signature. Missing signature returns `ReviewSignatureRequired`; invalid/tampered signature returns `ReviewSignatureInvalid`; both map to CLI exit code 3.
4. **PQC SSH host verification.** `host verify` always forces `KexAlgorithms=mlkem768x25519-sha256` (hybrid ML-KEM-768 + X25519). `--pqc-host-key` additionally forces `HostKeyAlgorithms=ssh-mldsa44-ed25519` (hybrid ML-DSA-44 + Ed25519) and fails closed if the host does not offer it.
5. **Preserved signatures across re-registration.** `app register` on an existing app preserves the review signature fields so a later deploy still verifies the signed review.

## Verification

- `BLOOD_TOOLCHAIN=0.0.24 blood check` — ok.
- `BLOOD_TOOLCHAIN=0.0.24 blood test` — **57 tests passed** (including ML-DSA-65 roundtrip/tamper tests and CLI signature/tampered-review tests, plus VulnHunter regression tests for cadence, rollback, wrapper shell arguments, and payload ambiguity).
- `BLOOD_TOOLCHAIN=0.0.24 blood lint` — 0 findings; `blood lint --dead` — 0 dead definitions.
- `BLOOD_TOOLCHAIN=0.0.24 blood build openship.cli.main -o ./openship-safe` — built; binary smoke produced ML-DSA-65 signature (4412 base64 chars) and public key (2604 base64 chars), and record-only deploy succeeded.
- `scripts/verify.sh` — check/test/lint/build/smoke/e2e all pass.
- VulnHunter audit (2026-12-27): 4 confirmed Low findings fixed and verified (registry cadence overflow trap, rollback command validation bypass, wrapper shell-interpreter validation bypass, signed review payload newline ambiguity); report `openship-safe-blood_VULNHUNT_RESULTS_2026-12-27-155512/README.md`, summary `docs/VULNHUNTER-AUDIT.md`; gates phase 2/2b/3/4 PASS; all four exploit tests PASS.
- Freefall CLI walkthrough (2026-12-27): with terminal Screen Recording/Accessibility permissions OK, `--capture-backend auto` (screencapturekit) and local `openai-compatible:qwen4-35b-q5` (`FREEFALL_MAX_TOKENS=2048`) opened Terminal and ran OpenShip Safe commands: `app list --json`, `app register finhub-rust`, `app review --verdict green` (ML-DSA-65 signature), `app deploy --record-only` (`recorded`), `app rollback` (`rolled_back`), `app register --health-url`, `app health` (`unhealthy`, curl error 7), `host verify` missing trust (exit 3 blocked), `app deploy --program git --arg status` (`succeeded`, exit 0, git status stdout), `app logs`, and `app show`. Final state file verified: active deployment `finhub-rust-3` succeeded, deployments recorded/rolled_back/succeeded, last health unhealthy, review Green ML-DSA-65. Freefall.app MCP `freefall_observe` still returns `no screen frame` because Freefall.app's recorded permissions show MISSING; CLI screencapturekit works with terminal permissions OK.
- Native desktop app + Freefall GUI walkthrough (2026-12-28): `openship-ui` built with Blood `ui.run` and installed as `/Applications/OpenShip Safe.app` (Info.plist, icon, ad-hoc codesign). Freefall CLI (`screencapturekit`, local qwen4, `FREEFALL_MAX_TOKENS=4096`) captured the app window and clicked Register FinHub, Review Green, Deploy Record, Rollback, Health Check, and Host Verify. Verified state: `finhub-rust` registered with health URL `http://127.0.0.1:1/health`, review Green ML-DSA-65, deployments recorded/rolled_back/rolled_back with active `finhub-rust-4`, last health `unhealthy` curl error 7. Freefall.app MCP observe still reports `no screen frame` due Freefall.app recorded permissions MISSING; CLI screencapturekit works with terminal permissions OK.
- `scripts/e2e.sh` — now asserts review JSON contains `ML-DSA-65` and a signature, checks `--pqc-host-key` missing-trust fail-closed exit 3, and tampers the stored review report to confirm deploy returns exit 3.
- Real host check on Mac16 (`192.168.10.114:22222`) with a pinned ML-DSA trust entry and `--pqc-host-key` returned exit 3: `Unable to negotiate ... no matching host key type found. Their offer: ecdsa-sha2-nistp384,ssh-ed25519`. This confirms fail-closed PQC host-key enforcement against the current sshd config.
- `blood rewrite --to 0.0.24 --from 0.0.23` — 9 files scanned, 0 migration changes.
- `blood rewrite --pass explicit-visibility` — 9 files scanned, 0 changes.
- `blood rewrite --pass leading-dot --apply` — applied to new enum variant references; check/test/lint still pass.
- Source-only strict RepoBeagle scan of `79d33bf` snapshot (docs excluded, privacy skipped): YELLOW, 0 critical/high/medium, 1 low Coverage-low (10.0% source bytes inspected). Privacy-enabled scan: YELLOW, 0 critical/high, 4 low findings (pii-email example.test, data-retention, privacy-doc, Coverage-low).

## Host PQC status observed

- OpenSSL 4.1.1 is installed on Mac16 (`/opt/homebrew/include/openssl`, `/opt/homebrew/lib/libcrypto.4.dylib`).
- Current mac16/mac48 sshd configs offer classical host keys (`ecdsa-sha2-nistp384`, `ssh-ed25519`) and hybrid ML-KEM KEX (`mlkem768x25519-sha256`). They do not currently offer `ssh-mldsa44-ed25519`; `--pqc-host-key` therefore fails closed on those hosts until their sshd configs load the ML-DSA hybrid host key again.
- Halo OpenSSH 10.0p2 does not support ML-DSA host keys; `--pqc-host-key` fails closed there.
- Health checks still delegate to system `curl` (LibreSSL 3.3.6 on Mac16); this update does not enforce PQC TLS groups in health checks.

## Caveats

- ML-DSA-65 review signatures are tamper-evident local records: the public key is stored with the review record, not externally pinned. External trust anchoring of review keys is not implemented.
- Blood 0.0.24 remains pre-alpha; crypto/TLS APIs are unaudited. PQC signatures rely on OpenSSL 4.1 EVP, not Blood's `std.crypto`.
- The FFI build links Homebrew OpenSSL 4.1 and emits a macOS deployment-target warning (binary built for macOS-15.0, libcrypto built for newer target); runtime verification passed.
