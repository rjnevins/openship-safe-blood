# VulnHunter Security Audit Report

**Run ID**: openship-safe-blood_VULNHUNT_RESULTS_2026-12-27-155512
**Repository**: openship-safe-blood
**Audit Date**: 2026-12-27
**Branch**: main [336589f]
**Model**: maya-deepseek
**Models**: orchestrator=maya-deepseek; phase1=maya-deepseek; phase2=maya-deepseek; phase2b=maya-deepseek; phase3=maya-deepseek; advisor=none
**Skills**: vulnhunt@unknown (source 273acba); vulnhunter-fix@unknown (source 273acba); vulnhunt-fix-verify@unknown (source 273acba)
**Skills match source**: no (skills used directly from `/Users/rj/Projects/VulnHunter`; no installed catalog copy verified by `vh check-skills`)
**Inputs**: scaffold 0 / inventoried 70
**Breadth gate**: NOT ENFORCED (scaffold 0 rows; no Blood pack matched)
**Report gate**: PASS
**Findings Summary**: 0 High+, 0 High, 0 Medium, 4 Low, 0 Informational

## Summary

| ID | Title | CWE | Severity | Runtime | Exploit Test | Measured Impact | Status |
|---|---|---|---|---|---|---|---|
| VULN-001 | Tampered registry cadence traps `std.time.add_days` | CWE-190 | Low | live CLI probe | PASS | 1 of 1 pre-fix payload crashed CLI (exit 101); 1 of 1 post-fix rejected cleanly (exit 2 usage error) | Fixed/Verified |
| VULN-002 | Rollback executes retained command without validation | CWE-78 | Low | live CLI probe | PASS | 1 of 1 pre-fix tampered shell command executed via rollback (exit 0, uid output); 1 of 1 post-fix rejected (exit 2 usage error) | Fixed/Verified |
| VULN-003 | Deploy shell-interpreter validation bypass via wrapper arguments | CWE-78 | Low | live CLI probe | PASS | 2 of 2 pre-fix wrapper payloads executed shell (exit 0); 2 of 2 post-fix rejected (exit 2 usage error) | Fixed/Verified |
| VULN-004 | Signed review payload newline ambiguity | CWE-347 | Low | live CLI probe | PASS | 1 of 1 pre-fix tampered signed review passed deploy (exit 0); 1 of 1 post-fix rejected (exit 3 blocked) | Fixed/Verified |

## Findings

### [VULN-001] Tampered registry cadence traps `std.time.add_days`
| Field | Value |
|---|---|
| **Title** | Tampered registry cadence traps `std.time.add_days` |
| **Input** | inventory #33: registry JSON `review_cadence_days` |
| **CWE** | CWE-190: Integer Overflow or Wraparound |
| **Severity** | Low |
| **Location** | `openship-cli/main.blood:490-542` |
| **Entry Point** | `openship-safe app review` |
| **Data Flow** | registry JSON -> `load_registry` -> `app.review_cadence_days` -> `record_review` -> `std.time.add_days` -> trap |
| **Runtime** | live CLI probe (`./openship-safe app review`) |
| **Attacker controls** | local actor able to modify the JSON registry state file (`review_cadence_days`) across the local store boundary -> CLI process availability |
| **PoC** | `poc/VULN-001_registry_cadence_overflow.md` |
| **Exploit Test** | `exploit_tests/test_vuln_001_registry_cadence_overflow.sh` — PASS |
| **Measured Impact** | Unit: CLI process crashes; Result: 1 of 1 pre-fix payload crashed CLI (exit 101), 1 of 1 post-fix rejected cleanly (exit 2 usage error); Basis: executed built CLI; Denominator: 1 tampered cadence payload; Negative space: `validate_cadence` rejects out-of-range cadence |
| **Fix** | `record_review` validates `app.review_cadence_days` before `std.time.add_days`; invalid cadence returns usage error |
| **Root Cause** | Unchecked registry cadence arithmetic |
| **Status** | Fixed/Verified |

### [VULN-002] Rollback executes retained command without validation
| Field | Value |
|---|---|
| **Title** | Rollback executes retained command without validation |
| **Input** | inventory #34/#35: registry JSON `deployments[].program`/`args` |
| **CWE** | CWE-78: Improper Neutralization of Special Elements used in an OS Command ('OS Command Injection') |
| **Severity** | Low |
| **Location** | `openship-cli/main.blood:639-665` |
| **Entry Point** | `openship-safe app rollback` |
| **Data Flow** | registry JSON -> `load_registry` -> `deployments[].program/args` -> `check_rollback_gate` -> `rollback_app` -> `run_command` -> `std.sys.Process.run_status` |
| **Runtime** | live CLI probe (`./openship-safe app rollback`) |
| **Attacker controls** | local actor able to modify the JSON registry state file (`deployments[].program/args`) across the local store boundary -> OS command execution via rollback |
| **PoC** | `poc/VULN-002_rollback_command_validation.md` |
| **Exploit Test** | `exploit_tests/test_vuln_002_rollback_command_validation.sh` — PASS |
| **Measured Impact** | Unit: shell command execution; Result: 1 of 1 pre-fix tampered shell command executed via rollback (exit 0, uid output), 1 of 1 post-fix rejected (exit 2 usage error); Basis: executed built CLI; Denominator: 1 tampered deployment payload; Negative space: `validate_command` rejects shell interpreter |
| **Fix** | `rollback_app` calls `validate_command(target.program, target.args)` before executing a retained non-empty command |
| **Root Cause** | Rollback command validation omission |
| **Status** | Fixed/Verified |

### [VULN-003] Deploy shell-interpreter validation bypass via wrapper arguments
| Field | Value |
|---|---|
| **Title** | Deploy shell-interpreter validation bypass via wrapper arguments |
| **Input** | inventory #18/#19: CLI `--program`/`--arg` |
| **CWE** | CWE-78: Improper Neutralization of Special Elements used in an OS Command ('OS Command Injection') |
| **Severity** | Low |
| **Location** | `openship-core/rules.blood:183-199` |
| **Entry Point** | `openship-safe app deploy` |
| **Data Flow** | CLI argv -> `parse_args` -> `deploy_app` -> `validate_command` -> `run_command` -> `std.sys.Process.run_status` |
| **Runtime** | live CLI probe (`./openship-safe app deploy`) |
| **Attacker controls** | CLI `--program`/`--arg` values across the local CLI boundary -> OS command execution through wrapper programs (`env`) that launch shell interpreters |
| **PoC** | `poc/VULN-003_wrapper_shell_bypass.md` |
| **Exploit Test** | `exploit_tests/test_vuln_003_wrapper_shell_bypass.sh` — PASS |
| **Measured Impact** | Unit: shell command execution; Result: 2 of 2 pre-fix wrapper payloads executed shell (exit 0), 2 of 2 post-fix rejected (exit 2 usage error); Basis: executed built CLI; Denominator: 2 wrapper payloads (`env /bin/sh -c id`, `env -S '/bin/sh -c id'`); Negative space: `validate_command` rejects shell interpreter tokens in arguments |
| **Fix** | `validate_command` rejects shell interpreter tokens in arguments, covering wrapper `env` and `env -S` forms; deploy and rollback share validation |
| **Root Cause** | Shell interpreter validation bypass |
| **Status** | Fixed/Verified |

### [VULN-004] Signed review payload newline ambiguity
| Field | Value |
|---|---|
| **Title** | Signed review payload newline ambiguity |
| **Input** | inventory #36/#37: registry JSON `last_review_report`/`findings` |
| **CWE** | CWE-347: Improper Verification of Cryptographic Signature |
| **Severity** | Low |
| **Location** | `openship-core/rules.blood:228-291` |
| **Entry Point** | `openship-safe app deploy` |
| **Data Flow** | registry JSON -> `load_registry` -> `last_review_report`/`next_review_date`/`findings` -> `review_signature_payload` -> `verify_review_signature` -> `mldsa65_verify` |
| **Runtime** | live CLI probe (`./openship-safe app deploy`) |
| **Attacker controls** | local actor able to modify the JSON registry state file (`last_review_report`, `next_review_date`, `findings`) across the local store boundary -> tampering signed review metadata while ML-DSA-65 verification still passes |
| **PoC** | `poc/VULN-004_signature_payload_ambiguity.md` |
| **Exploit Test** | `exploit_tests/test_vuln_004_signature_payload_ambiguity.sh` — PASS |
| **Measured Impact** | Unit: signed review metadata tampering; Result: 1 of 1 pre-fix tampered signed review passed deploy (exit 0), 1 of 1 post-fix rejected (exit 3 blocked); Basis: executed built CLI; Denominator: 1 ambiguity payload; Negative space: line-break/NUL validation rejects ambiguous report/findings |
| **Fix** | `record_review` validates report/findings for line breaks/NUL; `verify_review_signature` rejects line-break/NUL report/findings before ML-DSA-65 verify |
| **Root Cause** | Signed payload field-boundary ambiguity |
| **Status** | Fixed/Verified |

## Resolved Input Inventory Dispositions

Full inventory is in `phase1_output.md`; disposition lines are in `results/sg-1_*_results.md`, `results/sg-2_*_results.md`, and `results/sink_results.md`.

| Input range | Disposition summary |
|---|---|
| #1-#21 | SAFE except #18/#19 CANDIDATE -> VULN-003; CLI command/subcommand/id/name/language/source/repo/revision/deploy-target/health-url/cadence/status/date/verdict/report/next-review/finding/timeout/deployment validated; JSON encode escapes; no shell interpolation |
| #22-#25 | SAFE — host/user validated against option injection; trust file absolute/no control chars; port bounded; ssh argv fixed options |
| #26-#32 | SAFE/DESIGN-INTENT — local state path, flags, HOME env; local CLI operator boundary |
| #33-#58 | #33/#34/#35/#36/#37 CANDIDATE -> VULN-001/002/004; registry fields otherwise SAFE (signature length/algorithm checks, verdict/revision gates, JSON encode escapes, URL/path validation) |
| #59-#60 | SAFE — trust file path/content read fail-closed; pinned ssh trust |
| #61-#64 | SAFE — process stdout/stderr capped/stored; JSON encode escapes |
| #65 | SAFE — ssh stderr capped and returned in Blocked message |
| #66-#69 | SAFE — base64/length checks and fixed-size FFI buffers; ML-DSA-65 verify/sign |
| #70 | SAFE — no CLI stdin path |

## Code Quality / Defense in Depth

| Field | Value |
|---|---|
| **Location** | `openship-core/rules.blood:263-292` |
| **Pattern** | Review signature verification trusts the ML-DSA-65 public key stored alongside the mutable review record; no external trust anchor/pinning |
| **Downgrade reason** | Gate 3 outcome not independently proven as a security capability: the local CLI operator can already invoke `app review` and choose verdict/revision; the stored-key caveat is documented in README and docs/PQC-UPGRADE.md. Eliminated candidate C-17. |
| **Risk if conditions change** | If registry state file can be modified by an actor without CLI review privileges, they can replace the stored public key/signature with an attacker-generated ML-DSA-65 keypair and re-sign a tampered review. |
| **Recommendation** | Add external trust anchoring/pinning of review public keys (e.g., a separate pinned trust file) if state-file tampering is an untrusted boundary. |

| Field | Value |
|---|---|
| **Location** | `openship-cli/main.blood:129-136` |
| **Pattern** | `--state` and `HOME` select arbitrary local state paths; `save_registry` creates parent directories and writes there |
| **Downgrade reason** | Local CLI operator already has filesystem access; path is intended state-file selection, not a remote trust boundary. |
| **Risk if conditions change** | If CLI were invoked by an untrusted automation caller, arbitrary local file write/read paths would become a capability. |
| **Recommendation** | Restrict `--state` to a fixed workspace path if CLI becomes remotely invoked. |

| Field | Value |
|---|---|
| **Location** | `openship-cli/main.blood:715-727` |
| **Pattern** | Health check delegates to system `curl` with validated URL; no PQC TLS enforcement |
| **Downgrade reason** | URL is local operator input; curl argv has no shell interpolation; health status is observational. |
| **Risk if conditions change** | If health URL is untrusted, curl could probe internal endpoints; no credentials are sent. |
| **Recommendation** | Restrict health URLs to expected hosts/ports and enforce TLS policy if exposed beyond local operator. |

## Sweep Verification Table

| Root Cause | Grep Pattern | Total Found | Candidates | Mitigated | Held | Dev-Only | Remaining |
|---|---|---|---|---|---|---|---|
| Unchecked registry cadence arithmetic | `review_cadence_days\|add_days` in `openship-*/*.blood` | 3 pre-fix; 3 post-fix | 1 (VULN-001) | record_review validates cadence before add_days; register_app validates CLI cadence; latest_review_is_due parses dates | 0 | 0 | 0 |
| Rollback command validation omission | `run_command\|validate_command` in `openship-cli/main.blood` | 3 pre-fix; 4 post-fix | 1 (VULN-002) | deploy validates command; rollback validates retained command; health/host use fixed programs | 0 | 0 | 0 |
| Shell interpreter validation bypass | `is_shell_program\|validate_command\|std.sys.command` in `openship-*/*.blood` | 4 pre-fix; 5 post-fix | 1 (VULN-003) | validate_command rejects shell interpreter program and argument tokens; deploy/rollback share validation | 0 | 0 | 0 |
| Signed review payload newline ambiguity | `review_signature_payload\|last_review_report\|findings\|verify_review_signature` in `openship-*/*.blood` | 6 pre-fix; 8 post-fix | 1 (VULN-004) | record_review validates report/findings; verify_review_signature rejects line-break/NUL fields | 0 | 0 | 0 |
| Stored review public key re-signing | `last_review_signature_key\|verify_review_signature` in `openship-core/rules.blood` | 2 | 0 (C-17 eliminated Gate 3) | documented caveat: public key stored alongside record, not externally pinned | 0 | 0 | 0 |

## Unverified

None. No `HOLD-UNVERIFIED` candidates remain open; all Phase 2b candidates were confirmed or mapped to confirmed sinks, and C-17 was eliminated under Gate 3 as a documented caveat.
