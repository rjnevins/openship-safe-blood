# Blood upstream check — 2026-12-26

**Installed default:** Blood `0.0.19` (`#54f5e63e`, store vintage `#c0ae8ad1`).
**Upstream latest:** `v0.0.24` (release 2026-12-26T19:17:25Z, commit `41b020de0f8213cccfbd1d538d937ca0eb4b9c1a`).
**Installed 0.0.24 toolchain:** `~/.blood/toolchains/v0.0.24`, archive SHA-256 `092cfc0b1a1b47b59e237d0ccf419a0c39ccc57e2f88b348fea947490574fac7` (matches release asset `blood-0.0.24-macos-arm64.tar.gz`).

## Relevant upstream changes

- **v0.0.20:** ownership-checker memory-safety fixes; tightened method/`@derive` resolution; `sql.sqlite.Memory` requires `std.sys.Clock`; store cache format bump.
- **v0.0.21:** Windows archives; compiler/toolchain fixes; `std.sync.Mutex.with_try` removed; `std.meta` updates; package API removals.
- **v0.0.22:** cross-package `priv` field reads enforced (`sealed_field_read`); `std.sys.Fs` adds `read_regular_bounded_fd`, `Stat.nlink`, `std.Ord` for `FileId`; custom `Fs` layers must report real `nlink`/file IDs; `std.dbg_site`/`std.test.expect_at` restrictions; `pkg/http`/`pkg/git` changes.
- **v0.0.23:** workspace cache moved to user cache (`<cache>/v1/ws/...`), `.blood` ignored; minimum checkout pin `0.0.23`; `blood rewrite --pass`; `blood lint --fix` changes; external namespaces; scoped dot-calls; `std.tasks` lifecycle restrictions.
- **v0.0.24:** stricter ownership for borrowed handles/callbacks/non-text constants/read-only results; `blood rewrite --to` migrations; `blood lint --json` schema change; `--frozen` semantics; `std.sys.Fs` custom layers; `std.sys.Process`/`Command`/`Output`/`Exit` signatures unchanged; `std.json`, `std.text`, `std.time`, `std.path`, `std.num` APIs used by the app unchanged.

## Compatibility check of OpenShip Safe

- `BLOOD_TOOLCHAIN=0.0.24 blood check` — ok.
- `BLOOD_TOOLCHAIN=0.0.24 blood test` — 49 tests passed at upstream check; 51 after the PQC update.
- `BLOOD_TOOLCHAIN=0.0.24 blood lint` — 0 findings; `--dead` 0 dead.
- `BLOOD_TOOLCHAIN=0.0.24 blood build openship.cli.main -o ./openship-safe-v24` — built; JSON list output verified.
- `BLOOD_TOOLCHAIN=0.0.24 blood rewrite --to 0.0.24 --from 0.0.23` — 7 files scanned, 0 files changed at upstream check; 9 files scanned, 0 changes after the PQC update.
- `api-diff.txt` grep for APIs used by the app (`std.sys.Process`, `Command`, `Output`, `Exit`, `Fs`, `Env`, `Stdio`, `Clock`, `Host`, `MemFs`, `write_text`, `std.json.encode/decode`, `std.text`, `std.time`, `std.path`, `std.num`) found no relevant removals/changes.
- `blood rewrite --pass explicit-visibility` preview found no changes after marking hidden helpers `priv`.
- `blood rewrite --pass leading-dot --apply` applied; check/test/lint still pass.

## App updates applied

1. README and scripts now target `BLOOD_TOOLCHAIN=0.0.24` (scripts default to 0.0.24 unless overridden).
2. Hidden helpers marked `priv` explicitly (`openship-cli`, `openship-core`, test helpers).
3. `leading-dot` rewrite pass applied to enum variant references.
4. Docs updated with 0.0.24 verification and upstream notes.

## Recommendation

Update the app/toolchain to `0.0.24` and keep scripts pinned to `BLOOD_TOOLCHAIN=0.0.24`. No code migration is required; the app passes check/test/lint/build under 0.0.24. The upstream release remains pre-alpha with unaudited crypto/TLS, so keep delegating TLS/SSH to system tools.
