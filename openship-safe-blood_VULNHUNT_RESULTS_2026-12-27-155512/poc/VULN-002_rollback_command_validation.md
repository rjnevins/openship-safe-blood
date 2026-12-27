# VULN-002 — Rollback executes retained command without validation

Runtime: live CLI probe (`./openship-safe app rollback`)
Attacker controls: local actor able to modify the JSON registry state file (`deployments[].program`/`args`) across the local store boundary -> OS command execution via rollback.

## PoC

1. Register, review green, and record-only deploy `finhub-rust`.
2. Tamper the retained deployment record to `program: "/bin/sh"`, `args: ["-c", "id"]`, `status: "succeeded"`.
3. Run `./openship-safe app rollback finhub-rust --deployment finhub-rust-1-e124343a2e737d1363f42a3bee4fb1aa1ee99abc --state <state>`.

Pre-fix result: rollback executed `/bin/sh -c id` and returned uid output (exit 0).
Post-fix result: exit 2 with `Deploy program must not be a shell interpreter; use program + argv directly.`

Executable artifact: `exploit_tests/test_vuln_002_rollback_command_validation.sh`.
