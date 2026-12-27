# VulnHunter Phase 3 Output — PoCs, Measured Impact, Fix Strategies

## VULN-NNN Assignment Table

| VULN-NNN | Phase 2b # | Title | Severity | Runtime |
|---|---|---|---|---|
| VULN-001 | C-02/C-06/C-10/C-14 | Tampered registry cadence traps `std.time.add_days` | Low | live CLI probe (`./openship-safe app review`) |
| VULN-002 | C-03/C-07/C-11/C-15 | Rollback executes retained command without validation | Low | live CLI probe (`./openship-safe app rollback`) |
| VULN-003 | C-01/C-05/C-09/C-13 | Deploy shell-interpreter validation bypass via wrapper arguments | Low | live CLI probe (`./openship-safe app deploy`) |
| VULN-004 | C-04/C-08/C-12/C-16 | Signed review payload newline ambiguity | Low | live CLI probe (`./openship-safe app deploy`) |

## Per-Finding Fix Strategies

- **VULN-001**: `openship-cli/main.blood:490-542` — validate `app.review_cadence_days` with `openship.core.validate_cadence` before calling `std.time.add_days`; invalid cadence returns usage error instead of trapping.
- **VULN-002**: `openship-cli/main.blood:639-665` — call `openship.core.validate_command(target.program, target.args)` before rollback executes a retained non-empty command; reject tampered shell interpreter commands.
- **VULN-003**: `openship-core/rules.blood:183-199` — extend `validate_command` to reject shell interpreter tokens in arguments (including wrapper `env`/`env -S` forms); deploy and rollback both use the same validation.
- **VULN-004**: `openship-core/rules.blood:228-291` and `openship-cli/main.blood:519-524` — reject newline/CR/NUL in review report and findings at review creation and at signature verification so the signed payload has unambiguous field boundaries.

## HOLD-UNVERIFIED Intake

None. All Phase 2b candidates were confirmed or mapped to confirmed sinks; C-17 was eliminated under Gate 3 and recorded as a documented caveat.

## Exploit Test Results

All four executable exploit tests PASS after the fixes:
- `test_vuln_001_registry_cadence_overflow.sh` — PASS
- `test_vuln_002_rollback_command_validation.sh` — PASS
- `test_vuln_003_wrapper_shell_bypass.sh` — PASS
- `test_vuln_004_signature_payload_ambiguity.sh` — PASS
