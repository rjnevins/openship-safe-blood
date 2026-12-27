# VulnHunter Phase 3d — Sweep Verification

Sweep scope: full production source (`openship-core`, `openship-store`, `openship-cli`, `openship-pqc`), excluding tests/docs/results.

## Sweep Table

| Root Cause | Grep Pattern | Total Found | Candidates | Mitigated | Held | Dev-Only | Remaining |
|---|---|---|---|---|---|---|---|
| Unchecked registry cadence arithmetic | `review_cadence_days\|add_days` in `openship-*/*.blood` | 3 pre-fix; 3 post-fix | 1 (VULN-001) | record_review validates cadence before add_days; register_app validates CLI cadence; latest_review_is_due parses dates | 0 | 0 | 0 |
| Rollback command validation omission | `run_command\|validate_command` in `openship-cli/main.blood` | 3 pre-fix; 4 post-fix | 1 (VULN-002) | deploy validates command; rollback validates retained command; health/host use fixed programs | 0 | 0 | 0 |
| Shell interpreter validation bypass | `is_shell_program\|validate_command\|std.sys.command` in `openship-*/*.blood` | 4 pre-fix; 5 post-fix | 1 (VULN-003) | validate_command rejects shell interpreter program and argument tokens; deploy/rollback share validation | 0 | 0 | 0 |
| Signed review payload newline ambiguity | `review_signature_payload\|last_review_report\|findings\|verify_review_signature` in `openship-*/*.blood` | 6 pre-fix; 8 post-fix | 1 (VULN-004) | record_review validates report/findings; verify_review_signature rejects line-break/NUL fields | 0 | 0 | 0 |
| Stored review public key re-signing | `last_review_signature_key\|verify_review_signature` in `openship-core/rules.blood` | 2 | 0 (C-17 eliminated Gate 3) | documented caveat: public key stored alongside record, not externally pinned | 0 | 0 | 0 |

## Instance Triage

- `openship-cli/main.blood:542` — `std.time.add_days(d, app.review_cadence_days)` unchecked registry cadence; candidate -> VULN-001; fixed by validating cadence in record_review.
- `openship-cli/main.blood:665` — `run_command(target.program, target.args, ...)` rollback without validation; candidate -> VULN-002; fixed by validate_command before rollback execution.
- `openship-core/rules.blood:183-199` — validate_command only checked program shell interpreter; wrapper args bypass; candidate -> VULN-003; fixed by rejecting shell interpreter tokens in args.
- `openship-core/rules.blood:228-291` — newline-delimited signature payload ambiguity; candidate -> VULN-004; fixed by rejecting line-break/NUL report/findings at creation and verification.
- `openship-core/rules.blood:263-292` — stored public key alongside record; C-17 eliminated Gate 3 (local CLI user can run app review; documented caveat).
- `openship-cli/main.blood:257,269,281,733` — numeric parsing catches overflow; mitigated by parse error handling.
- `openship-cli/main.blood:715-727` — health curl fixed program + validated URL argv; mitigated.
- `openship-cli/main.blood:806-831` — host ssh fixed program + validated host/user/trust path; mitigated.

## Held / Unverified

None. Every sweep instance is accounted for; no HOLD-UNVERIFIED instance remains.
