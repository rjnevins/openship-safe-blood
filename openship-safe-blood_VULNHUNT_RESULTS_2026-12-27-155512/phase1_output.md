# VulnHunter Phase 1 Recon Output — OpenShip Safe Blood

**Languages**: Blood (0.0.24 pre-alpha), first-party C FFI shim (`openship-pqc/pqc_shim.c`).
**Frameworks**: Blood `std.sys.Process` (program+argv process execution), `std.sys.Fs` (local files), `std.json`, `std.enc` base64, `std.time`, OpenSSL 4.1 EVP ML-DSA-65 FFI.

Production source files audited (tests, docs, build scripts excluded):
- `openship-core/types.blood`, `openship-core/rules.blood`
- `openship-store/store.blood`
- `openship-cli/main.blood`
- `openship-pqc/lib.blood`, `openship-pqc/pqc_shim.c`

## Input Inventory

| # | Source Type | Location | Variable | Entry Point | Trust Level |
|---|---|---|---|---|---|
| 1 | CLI positional | openship-cli/main.blood:888 | `command` | all CLI commands | local |
| 2 | CLI positional | openship-cli/main.blood:893 | `sub` | app subcommands | local |
| 3 | CLI positional | openship-cli/main.blood:905 | `id` | app show/register/review/deploy/rollback/health/logs | local |
| 4 | CLI flag | openship-cli/main.blood:398 | `--name` | app register | local |
| 5 | CLI flag | openship-cli/main.blood:399 | `--language` | app register | local |
| 6 | CLI flag | openship-cli/main.blood:400 | `--source` | app register | local |
| 7 | CLI flag | openship-cli/main.blood:420 | `--repo` | app register | local |
| 8 | CLI flag | openship-cli/main.blood:421 | `--revision` | app register/review/deploy | local |
| 9 | CLI flag | openship-cli/main.blood:422 | `--deploy-target` | app register | local |
| 10 | CLI flag | openship-cli/main.blood:423 | `--health-url` | app register/health | local |
| 11 | CLI flag | openship-cli/main.blood:425 | `--review-cadence` | app register | local |
| 12 | CLI flag | openship-cli/main.blood:424 | `--status` | app register | local |
| 13 | CLI flag | openship-cli/main.blood:496 | `--date` | app review | local |
| 14 | CLI flag | openship-cli/main.blood:498 | `--verdict` | app review | local |
| 15 | CLI flag | openship-cli/main.blood:519 | `--report` | app review | local |
| 16 | CLI flag | openship-cli/main.blood:534 | `--next-review` | app review | local |
| 17 | CLI repeated flag | openship-cli/main.blood:524 | `--finding` | app review | local |
| 18 | CLI flag | openship-cli/main.blood:584 | `--program` | app deploy/rollback | local |
| 19 | CLI repeated flag | openship-cli/main.blood:585 | `--arg` | app deploy/rollback | local |
| 20 | CLI flag | openship-cli/main.blood:593 | `--timeout` | app deploy/rollback | local |
| 21 | CLI flag | openship-cli/main.blood:644 | `--deployment` | app rollback/logs | local |
| 22 | CLI flag | openship-cli/main.blood:777 | `--host` | host verify | local |
| 23 | CLI flag | openship-cli/main.blood:778 | `--user` | host verify | local |
| 24 | CLI flag | openship-cli/main.blood:779 | `--trust-file` | host verify | local |
| 25 | CLI flag | openship-cli/main.blood:797 | `--port` | host verify | local |
| 26 | CLI flag | openship-cli/main.blood:130 | `--state` | all CLI commands | local |
| 27 | CLI boolean flag | openship-cli/main.blood:885 | `--json` | CLI output mode | local |
| 28 | CLI boolean flag | openship-cli/main.blood:586 | `--record-only` | app deploy | local |
| 29 | CLI boolean flag | openship-cli/main.blood:821 | `--pqc-host-key` | host verify | local |
| 30 | CLI boolean flag | openship-cli/main.blood:879 | `--help` | CLI help | local |
| 31 | env var | openship-cli/main.blood:134 | `HOME` | CLI startup | local/deployment-adjacent |
| 32 | CLI file path | openship-cli/main.blood:886 | `state` | CLI startup | local |
| 33 | file content | openship-store/store.blood:26 | `review_cadence_days` | registry load | local/store |
| 34 | file content | openship-store/store.blood:26 | `deployments[].program` | registry load -> rollback | local/store |
| 35 | file content | openship-store/store.blood:26 | `deployments[].args` | registry load -> rollback | local/store |
| 36 | file content | openship-store/store.blood:26 | `last_review_report` | registry load -> signature verify | local/store |
| 37 | file content | openship-store/store.blood:26 | `findings` | registry load -> signature verify | local/store |
| 38 | file content | openship-store/store.blood:26 | `last_review_signature` | registry load -> signature verify | local/store |
| 39 | file content | openship-store/store.blood:26 | `last_review_signature_key` | registry load -> signature verify | local/store |
| 40 | file content | openship-store/store.blood:26 | `last_review_signature_alg` | registry load -> signature verify | local/store |
| 41 | file content | openship-store/store.blood:26 | `last_review_verdict` | registry load -> deploy gate | local/store |
| 42 | file content | openship-store/store.blood:26 | `last_review_revision` | registry load -> deploy gate | local/store |
| 43 | file content | openship-store/store.blood:26 | `next_review_date` | registry load -> review due/signature verify | local/store |
| 44 | file content | openship-store/store.blood:26 | `source_path` | registry load -> deploy/rollback cwd | local/store |
| 45 | file content | openship-store/store.blood:26 | `health_url` | registry load -> health curl | local/store |
| 46 | file content | openship-store/store.blood:26 | `deployments[].status` | registry load -> rollback gate | local/store |
| 47 | file content | openship-store/store.blood:26 | `deployments[].id` | registry load -> rollback/logs lookup | local/store |
| 48 | file content | openship-store/store.blood:26 | `deployments[].revision` | registry load -> rollback target | local/store |
| 49 | file content | openship-store/store.blood:26 | `apps[].id` | registry load -> lookup/list/show | local/store |
| 50 | file content | openship-store/store.blood:26 | `apps[].name` | registry load -> list/show | local/store |
| 51 | file content | openship-store/store.blood:26 | `apps[].language` | registry load -> list/show | local/store |
| 52 | file content | openship-store/store.blood:26 | `apps[].repo_url` | registry load -> show | local/store |
| 53 | file content | openship-store/store.blood:26 | `apps[].deploy_target` | registry load -> show | local/store |
| 54 | file content | openship-store/store.blood:26 | `apps[].status` | registry load -> list/show | local/store |
| 55 | file content | openship-store/store.blood:26 | `apps[].active_deployment_id` | registry load -> rollback/deploy state | local/store |
| 56 | file content | openship-store/store.blood:26 | `apps[].last_review_date` | registry load -> signature payload | local/store |
| 57 | file content | openship-store/store.blood:26 | `apps[].last_review_report` | registry load -> signature payload | local/store |
| 58 | file content | openship-store/store.blood:26 | `apps[].last_health_status` | registry load -> show | local/store |
| 59 | CLI file path | openship-cli/main.blood:779 | `trust_file` | host verify | local |
| 60 | file content | openship-cli/main.blood:802 | `trust_text` | host verify | local |
| 61 | process output | openship-cli/main.blood:216 | `stdout` | deploy/rollback command | local |
| 62 | process output | openship-cli/main.blood:216 | `stderr` | deploy/rollback command | local |
| 63 | process output | openship-cli/main.blood:727 | `stdout` | health curl | local/remote URL |
| 64 | process output | openship-cli/main.blood:727 | `stderr` | health curl | local/remote URL |
| 65 | process output | openship-cli/main.blood:831 | `stderr` | host ssh | local/remote host |
| 66 | FFI input | openship-core/rules.blood:281 | `pub_bytes` | review signature verify | local/store |
| 67 | FFI input | openship-core/rules.blood:282 | `sig_bytes` | review signature verify | local/store |
| 68 | FFI input | openship-cli/main.blood:559 | `payload` | review signing | local |
| 69 | FFI input | openship-cli/main.blood:558 | `kp.private_key` | review signing | generated locally |
| 70 | CLI stdin | none | `N/A` | no stdin path | N/A |

## Threat Model

| Entry-point group | App-layer auth enforcement | Caller identity binding | Per-resource authorization |
|---|---|---|---|
| CLI app commands | local process boundary (`openship-cli/main.blood:877-980`) | local operator; state file path controlled by CLI | app-scoped lookup by `id` in local registry |
| CLI host verify | local process boundary (`openship-cli/main.blood:774-848`) | local operator; pinned trust file required | host/user/trust-file validated; ssh pinned trust |
| Registry store | local JSON file (`openship-store/store.blood:14-36`) | local filesystem writer | no field validation on load; tampered fields flow into gates/commands |
| Review signature gate | ML-DSA-65 verify (`openship-core/rules.blood:263-292`) | public key stored alongside record, not externally pinned | deploy gate requires green review exact revision + signature |
| Process execution | program+argv via `std.sys.Process` | local operator/registry deployment record | deploy validates command; rollback previously did not |

- **Attacker profile (CLI)**: local user with CLI argv, environment, and filesystem/state-file access.
- **Attacker profile (store tampering)**: local actor able to modify the JSON registry state file.
- **Attacker controls**: CLI positional/flags/repeated flags, `--state` path, `HOME`, registry JSON fields, trust-file path/content, process outputs.
- **Attacker does NOT control**: ML-DSA-65 private key generated during review; pinned SSH trust file content is local operator input; remote host/health responses are external but only stored/displayed.

## Application Call Graph

| Entry Point | Inputs | App Functions Called | Sinks Reached | Files Touched |
|---|---|---|---|---|
| CLI app commands | #1-#21, #26-#30, #32-#58 | `parse_args`, `state_file`, `load_registry_or_fail`, `register_app`, `record_review`, `deploy_app`, `rollback_app`, `health_app`, `logs_app`, `run_command`, `save_registry_or_fail` | JSON decode/encode, file read/write, `std.sys.Process.run_status`, `std.time.add_days`, OpenSSL FFI sign/verify | `openship-cli/main.blood`, `openship-core/rules.blood`, `openship-store/store.blood`, `openship-pqc/lib.blood` |
| CLI host verify | #22-#25, #59-#60, #65 | `parse_port`, `validate_ssh_host`, `validate_ssh_user`, `host_verify` | file exists/read, `std.sys.Process.run_status` (`ssh`) | `openship-cli/main.blood`, `openship-core/rules.blood` |
| Registry load/save | #32-#58 | `load_registry`, `save_registry`, `find_app`, `upsert_app`, `replace_app` | JSON decode/encode, file read/write, directory creation | `openship-store/store.blood` |
| Review signature gate | #33, #36-#43, #56-#57, #66-#69 | `review_signature_payload`, `verify_review_signature`, `check_deploy_gate` | base64 decode, OpenSSL FFI verify/sign | `openship-core/rules.blood`, `openship-cli/main.blood`, `openship-pqc/lib.blood` |

## Shared Infrastructure Catalog

| Module | Role | Files |
|---|---|---|
| Blood `std.sys.Process` | program+argv process execution | dependency, audited read-only |
| Blood `std.sys.Fs` | local file read/write/exists/make_dir_all | dependency |
| Blood `std.json` | JSON encode/decode | dependency |
| Blood `std.enc` | base64 encode/decode | dependency |
| Blood `std.time` | date parse/add_days/days_from_civil | dependency |
| OpenSSL 4.1 EVP ML-DSA-65 FFI | review signatures | `openship-pqc/lib.blood`, `openship-pqc/pqc_shim.c` |

## Subgraph Partition Table

| Partition | Inputs | Entry Points | App-Specific Files | Shared Nodes Used |
|---|---|---|---|---|
| SG-1 | #1-#21, #26-#58, #61-#64, #66-#69 | CLI app commands + registry store | `openship-cli/main.blood`, `openship-core/rules.blood`, `openship-store/store.blood`, `openship-pqc/lib.blood` | `std.sys.Process`, `std.sys.Fs`, `std.json`, `std.enc`, `std.time`, OpenSSL FFI |
| SG-2 | #22-#25, #59-#60, #65 | CLI host verify | `openship-cli/main.blood`, `openship-core/rules.blood` | `std.sys.Process`, `std.sys.Fs`, `std.num` |

## Production Reachability

- SG-1: PRODUCTION — CLI entry invoked by `openship.cli.main` (`openship-cli/main.blood:981-989`); registry store loaded/saved on every command.
- SG-2: PRODUCTION — `host verify` command registered in `run_cli` (`openship-cli/main.blood:975-978`).

## Sink Inventory (production source only)

- Process execution: `run_command` (`openship-cli/main.blood:208-216`) for deploy/rollback; `health_app` curl (`openship-cli/main.blood:715-727`); `host_verify` ssh (`openship-cli/main.blood:806-831`).
- Filesystem: `load_registry` exists/read (`openship-store/store.blood:18-22`); `save_registry` parent/make_dir_all/write_text (`openship-store/store.blood:31-36`); trust file exists/read (`openship-cli/main.blood:798-802`).
- JSON decode/encode: registry decode (`openship-store/store.blood:26`); output encode (`openship-cli/main.blood:900,907,916,925,937,950,959,967,977,868`).
- Base64 decode/encode: signature/public key decode (`openship-core/rules.blood:281-282`); review encode (`openship-cli/main.blood:560-561`).
- OpenSSL FFI: `mldsa65_keygen/sign/verify` (`openship-pqc/lib.blood:30-44`; `openship-pqc/pqc_shim.c:17-77`).
- Date arithmetic: `std.time.add_days` (`openship-cli/main.blood:542`); date parse (`openship-core/rules.blood:144,337-338`; `openship-cli/main.blood:541`).
- Numeric parsing: timeout/cadence/port/health code (`openship-cli/main.blood:257,269,281,733`).
