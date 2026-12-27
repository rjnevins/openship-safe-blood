# VulnHunter Phase 2b — Adversarial Verification

## Candidate Manifest

Candidates from `results/`:
- SG-1 INJ C-01 input #18/#19 -> wrapper shell bypass
- SG-1 INJ C-02 input #33 -> registry cadence overflow trap
- SG-1 INJ C-03 input #34/#35 -> rollback command validation bypass
- SG-1 INJ C-04 input #36/#37 -> signed review payload ambiguity
- SG-1 LOG C-05 input #18/#19 -> wrapper shell bypass
- SG-1 LOG C-06 input #33 -> registry cadence overflow trap
- SG-1 LOG C-07 input #34/#35 -> rollback command validation bypass
- SG-1 LOG C-08 input #36/#37 -> signed review payload ambiguity
- SG-1 NAV C-09 input #18/#19 -> wrapper shell bypass
- SG-1 NAV C-10 input #33 -> registry cadence overflow trap
- SG-1 NAV C-11 input #34/#35 -> rollback command validation bypass
- SG-1 NAV C-12 input #36/#37 -> signed review payload ambiguity
- Sink-driven C-13 input #18/#19 -> wrapper shell bypass
- Sink-driven C-14 input #33 -> registry cadence overflow trap
- Sink-driven C-15 input #34/#35 -> rollback command validation bypass
- Sink-driven C-16 input #36/#37 -> signed review payload ambiguity
- Sink-driven C-17 registry public key/signature -> re-signing tampered review

Candidate count: 17 candidate entries (including cross-class duplicates); verification rows below cover every candidate.

## Verification Table

| Finding | Gates complete? | Production-reachable? | Defenses cover attack? | Severity correct? | Runtime decision | All call sites checked? | Closing claim | Claim type | Evidence | Path reasoned about | Verdict |
|---|---|---|---|---|---|---|---|---|---|---|---|
| C-01 | Yes | Yes — CLI deploy | No — validate_command checks program only, wrapper args launch shell | Yes — Low | live CLI probe | 2/2 deploy/rollback call sites checked | wrapper program `env` launches `/bin/sh -c id` despite shell-program rejection | structural | runtime-test | `deploy_app` -> `validate_command` -> `run_command` (`openship-cli/main.blood:584-601`) | CONFIRMED (VULN-003) |
| C-02 | Yes | Yes — CLI app review | No — registry cadence loaded without validation reaches add_days | Yes — Low | live CLI probe | 1/1 add_days call site checked | tampered registry cadence traps `std.time.add_days` (exit 101) | structural | runtime-test | `load_registry` -> `app.review_cadence_days` -> `std.time.add_days` (`openship-cli/main.blood:542`) | CONFIRMED (VULN-001) |
| C-03 | Yes | Yes — CLI app rollback | No — rollback runs retained program/args without validate_command | Yes — Low | live CLI probe | 1/1 rollback run_command call site checked | tampered retained deployment `/bin/sh -c id` executes via rollback | structural | runtime-test | `load_registry` -> `deployments[].program/args` -> `run_command` (`openship-cli/main.blood:665`) | CONFIRMED (VULN-002) |
| C-04 | Yes | Yes — CLI app deploy | No — report/findings newline ambiguity preserves signed payload | Yes — Low | live CLI probe | 1/1 signature payload construction checked | tampered report/next/findings boundaries pass ML-DSA-65 verify | structural | runtime-test | `load_registry` -> `review_signature_payload` -> `mldsa65_verify` (`openship-core/rules.blood:228-291`) | CONFIRMED (VULN-004) |
| C-05 | Yes | Yes — CLI deploy | No — wrapper args shell bypass | Yes — Low | live CLI probe | 2/2 call sites checked | wrapper program launches shell interpreter | structural | runtime-test | `deploy_app` -> `validate_command` -> `run_command` | CONFIRMED (VULN-003) |
| C-06 | Yes | Yes — CLI app review | No — cadence unvalidated | Yes — Low | live CLI probe | 1/1 call site checked | tampered cadence traps add_days | structural | runtime-test | `record_review` -> `std.time.add_days` | CONFIRMED (VULN-001) |
| C-07 | Yes | Yes — CLI app rollback | No — rollback command validation omitted | Yes — Low | live CLI probe | 1/1 call site checked | tampered retained command executes via rollback | structural | runtime-test | `rollback_app` -> `run_command` | CONFIRMED (VULN-002) |
| C-08 | Yes | Yes — CLI app deploy | No — payload newline ambiguity | Yes — Low | live CLI probe | 1/1 call site checked | tampered signed review metadata passes verify | structural | runtime-test | `verify_review_signature` -> `mldsa65_verify` | CONFIRMED (VULN-004) |
| C-09 | Yes | Yes — CLI deploy | No — wrapper shell bypass | Yes — Low | live CLI probe | 2/2 call sites checked | wrapper program launches shell interpreter | structural | runtime-test | `validate_command` -> `run_command` | CONFIRMED (VULN-003) |
| C-10 | Yes | Yes — CLI app review | No — cadence unvalidated | Yes — Low | live CLI probe | 1/1 call site checked | tampered cadence traps add_days | structural | runtime-test | `record_review` -> `std.time.add_days` | CONFIRMED (VULN-001) |
| C-11 | Yes | Yes — CLI app rollback | No — rollback validation omitted | Yes — Low | live CLI probe | 1/1 call site checked | tampered retained command executes via rollback | structural | runtime-test | `rollback_app` -> `run_command` | CONFIRMED (VULN-002) |
| C-12 | Yes | Yes — CLI app deploy | No — payload ambiguity | Yes — Low | live CLI probe | 1/1 call site checked | tampered signed review metadata passes verify | structural | runtime-test | `verify_review_signature` -> `mldsa65_verify` | CONFIRMED (VULN-004) |
| C-13 | Yes | Yes — CLI deploy | No — wrapper shell bypass | Yes — Low | live CLI probe | 2/2 call sites checked | wrapper program launches shell interpreter | structural | runtime-test | `run_command` sink (`openship-cli/main.blood:208-216`) | CONFIRMED (VULN-003) |
| C-14 | Yes | Yes — CLI app review | No — cadence unvalidated | Yes — Low | live CLI probe | 1/1 call site checked | tampered cadence traps add_days | structural | runtime-test | `std.time.add_days` sink (`openship-cli/main.blood:542`) | CONFIRMED (VULN-001) |
| C-15 | Yes | Yes — CLI app rollback | No — rollback validation omitted | Yes — Low | live CLI probe | 1/1 call site checked | tampered retained command executes via rollback | structural | runtime-test | `run_command` sink (`openship-cli/main.blood:665`) | CONFIRMED (VULN-002) |
| C-16 | Yes | Yes — CLI app deploy | No — payload ambiguity | Yes — Low | live CLI probe | 1/1 call site checked | tampered signed review metadata passes verify | structural | runtime-test | `mldsa65_verify` sink (`openship-core/rules.blood:291`) | CONFIRMED (VULN-004) |
| C-17 | Yes | Yes — CLI deploy gate | Partial — stored public key is attacker-replaceable; documented caveat | Yes — Low | live CLI probe | 1/1 verify call site checked | re-signing tampered review with attacker ML-DSA-65 keypair passes gate | structural | runtime-test | `verify_review_signature` uses `last_review_signature_key` stored alongside record | ELIMINATED — Gate 3 (local CLI user can already run app review; documented caveat, not confirmed vulnerability) |

## False Positives / Eliminations

- C-17 eliminated under Gate 3: the local CLI operator can already invoke `app review` and choose verdict/revision; the stored public key caveat is documented in README and docs/PQC-UPGRADE.md, not a confirmed vulnerability. Listed under Code Quality / Defense in Depth in the final report.
- No HOLD-UNVERIFIED rows remain.

## Runtime Decisions

- VULN-001, VULN-002, VULN-003, VULN-004: executed against the built `./openship-safe` binary with temporary state files and executable probes.
- All claims are structural validation/arithmetic/payload omissions; runtime probes confirm observed outcomes.
