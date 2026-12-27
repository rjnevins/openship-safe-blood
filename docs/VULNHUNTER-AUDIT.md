# OpenShip Safe — VulnHunter audit and remediation

Audit date: 2026-12-27. Scope: production source of `openship-core`, `openship-store`,
`openship-cli`, `openship-pqc` (tests/docs excluded). Results directory:
`openship-safe-blood_VULNHUNT_RESULTS_2026-12-27-155512/` (report `README.md`, phase outputs,
PoCs, executable exploit tests).

## Confirmed findings fixed

| ID | Finding | CWE | Severity | Fix |
|---|---|---|---|---|
| VULN-001 | Tampered registry cadence traps `std.time.add_days` | CWE-190 | Low | `record_review` validates `app.review_cadence_days` with `validate_cadence` before `std.time.add_days`; invalid cadence returns usage error |
| VULN-002 | Rollback executes retained command without validation | CWE-78 | Low | `rollback_app` calls `validate_command(target.program, target.args)` before executing a retained non-empty command |
| VULN-003 | Deploy shell-interpreter validation bypass via wrapper arguments | CWE-78 | Low | `validate_command` rejects shell interpreter tokens in arguments (covers `env /bin/sh -c id` and `env -S '/bin/sh -c id'`) |
| VULN-004 | Signed review payload newline ambiguity | CWE-347 | Low | `record_review` rejects line-break/NUL report/findings; `verify_review_signature` rejects line-break/NUL report/findings before ML-DSA-65 verify |

## Verification evidence

- Pre-fix live CLI probes:
  - tampered `review_cadence_days` (i64 max) crashed `app review` with `integer_overflow` trap (exit 101);
  - tampered retained deployment `/bin/sh -c id` executed via `app rollback` (exit 0, uid output);
  - `app deploy --program env --arg /bin/sh --arg -c --arg id` and `env -S '/bin/sh -c id'` executed shell (exit 0);
  - tampered signed review report/next/findings boundaries passed deploy gate (exit 0) because payload string stayed identical.
- Post-fix live CLI probes:
  - tampered cadence rejected cleanly (exit 2, `Review cadence must be between 1 and 365 days.`);
  - tampered rollback shell command rejected (exit 2, shell-interpreter error);
  - wrapper shell payloads rejected (exit 2, shell-interpreter argument error);
  - tampered signed review payload rejected (exit 3, `signed payload is ambiguous`).
- All four executable exploit tests in `openship-safe-blood_VULNHUNT_RESULTS_2026-12-27-155512/
  exploit_tests/` PASS.
- VulnHunter gates: phase 1 `NOT ENFORCED (scaffold 0 rows; no Blood pack matched)`; phase 2,
  2b, 3, and 4 `PASS`.
- Project verification: `blood check` ok; `blood test` 57 picked / 40 executed / 57 passed;
  `blood lint` 0 findings; `blood lint --dead` 0 dead; `blood build openship.cli.main -o
  ./openship-safe` ok; `scripts/verify.sh` exit 0; `scripts/e2e.sh` exit 0.
- Freefall CLI walkthrough (2026-12-27): with terminal Screen Recording/Accessibility permissions
  OK, `--capture-backend auto` (screencapturekit) and local `openai-compatible:qwen4-35b-q5`
  (`FREEFALL_MAX_TOKENS=2048`) opened Terminal and ran OpenShip Safe commands:
  - `app list --json` -> `{"schema_version":1,"apps":[]}` (session `20261227-161946-88f8f8`)
  - `app register finhub-rust ...` -> app record JSON (session `20261227-162301-c754f3`)
  - `app review finhub-rust ... --verdict green` -> green review with ML-DSA-65 signature/key
    (session `20261227-162607-1d4620`)
  - `app deploy ... --record-only` -> status `recorded` (session `20261227-162919-0b8339`)
  - `app rollback ...` -> status `rolled_back` (session `20261227-163110-245a8f`)
  - `app register ... --health-url http://127.0.0.1:1/health` -> health URL stored
    (session `20261227-163354-fcfa6f`)
  - `app health finhub-rust` -> status `unhealthy`, curl error 7 (session `20261227-163607-65acf6`)
  - `host verify ... --trust-file /tmp/openship-freefall-missing` -> exit 3 blocked, trust file
    missing (session `20261227-163807-4b24c7`)
  - `app deploy ... --program git --arg status` -> status `succeeded`, exit 0, stdout git status
    (session `20261227-164006-82b893`)
  - `app logs finhub-rust` (session `20261227-164149-a21d3b`) and `app show finhub-rust`
    (session `20261227-164531-28be69`) ran; state file verified directly after.
  - Final state file `/tmp/openship-freefall/apps.json`: active deployment
    `finhub-rust-3-e124343a2e737d1363f42a3bee4fb1aa1ee99abc` (`succeeded`, git status exit 0),
    deployments recorded/rolled_back/succeeded, last health `unhealthy`, review Green ML-DSA-65.
  - Freefall.app MCP `freefall_observe` still returns `no screen frame` because Freefall.app's
    recorded permissions show Screen Recording/Accessibility MISSING; CLI screencapturekit works
    with terminal permissions OK.

## Code-quality notes (not confirmed vulnerabilities)

- Review signature verification trusts the ML-DSA-65 public key stored alongside the mutable
  review record; no external trust anchor/pinning. Local CLI operator can already run `app review`;
  documented caveat, eliminated candidate C-17 under Gate 3. Add external pinning if state-file
  tampering is an untrusted boundary.
- `--state`/`HOME` select arbitrary local state paths; local CLI operator already has filesystem
  access. Restrict to fixed workspace path if CLI becomes remotely invoked.
- Health checks delegate to system `curl` with validated URL; no PQC TLS enforcement. Restrict
  health URLs to expected hosts/ports if exposed beyond local operator.
