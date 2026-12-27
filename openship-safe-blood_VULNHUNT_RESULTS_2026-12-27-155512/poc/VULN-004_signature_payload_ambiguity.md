# VULN-004 — Signed review payload newline ambiguity

Runtime: live CLI probe (`./openship-safe app deploy`)
Attacker controls: local actor able to modify the JSON registry state file (`last_review_report`, `next_review_date`, `findings`) across the local store boundary -> tampering signed review metadata while ML-DSA-65 verification still passes.

## PoC

1. Register `finhub-rust` and review green with findings `2027-02-01`, `F`.
2. Tamper registry: move `next_review_date` into `last_review_report`, set `next_review_date` to the first finding date, drop the first finding. The concatenated payload remains identical.
3. Run `./openship-safe app deploy finhub-rust --revision e124343a2e737d1363f42a3bee4fb1aa1ee99abc --record-only --state <state>`.

Pre-fix result: deploy succeeded (exit 0) because payload string was unchanged.
Post-fix result: exit 3 with `Review report path contains line breaks or NUL bytes; signed payload is ambiguous.`

Executable artifact: `exploit_tests/test_vuln_004_signature_payload_ambiguity.sh`.
