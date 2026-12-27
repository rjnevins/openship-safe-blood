# VULN-001 — Tampered registry cadence traps `std.time.add_days`

Runtime: live CLI probe (`./openship-safe app review`)
Attacker controls: local actor able to modify the JSON registry state file (`review_cadence_days` field) across the local store boundary -> CLI process availability.

## PoC

1. Register `finhub-rust` with a temporary state file.
2. Tamper `review_cadence_days` in the registry JSON to `9223372036854775807` (i64 max).
3. Run `./openship-safe app review finhub-rust --date 2026-12-22 --revision e124343a2e737d1363f42a3bee4fb1aa1ee99abc --verdict green --state <state>`.

Pre-fix result: `blood trap: integer_overflow in std.time.add_days` (exit 101).
Post-fix result: exit 2 with `Review cadence must be between 1 and 365 days.`

Executable artifact: `exploit_tests/test_vuln_001_registry_cadence_overflow.sh`.
