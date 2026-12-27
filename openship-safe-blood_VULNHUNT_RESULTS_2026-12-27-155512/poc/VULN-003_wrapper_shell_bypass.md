# VULN-003 — Deploy shell-interpreter validation bypass via wrapper arguments

Runtime: live CLI probe (`./openship-safe app deploy`)
Attacker controls: CLI `--program`/`--arg` values across the local CLI boundary -> OS command execution through wrapper programs (`env`) that launch shell interpreters.

## PoC

1. Register and review green `finhub-rust`.
2. Run `./openship-safe app deploy finhub-rust --revision e124343a2e737d1363f42a3bee4fb1aa1ee99abc --program env --arg /bin/sh --arg -c --arg id --state <state>`.
3. Also test `--program env --arg -S --arg '/bin/sh -c id'`.

Pre-fix result: deploy succeeded and executed shell command (exit 0).
Post-fix result: exit 2 with `Deploy argument must not launch a shell interpreter; use program + argv directly.`

Executable artifact: `exploit_tests/test_vuln_003_wrapper_shell_bypass.sh`.
