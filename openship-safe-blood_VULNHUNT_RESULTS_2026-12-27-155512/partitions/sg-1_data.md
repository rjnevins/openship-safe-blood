# SG-1 partition data — CLI app commands and registry store

Inputs: #1-#21, #26-#58, #61-#64, #66-#69.
Entry points: `openship-safe app list/show/register/review/deploy/rollback/health/logs`.
App-specific files:
- `openship-cli/main.blood`
- `openship-core/rules.blood`
- `openship-store/store.blood`
- `openship-pqc/lib.blood`
Shared nodes: `std.sys.Process`, `std.sys.Fs`, `std.json`, `std.enc`, `std.time`, OpenSSL FFI.
