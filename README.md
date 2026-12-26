# OpenShip Safe — Blood app control plane

A fail-closed, local app-management CLI built in Blood (0.0.24 pre-alpha; originally built on 0.0.19). It is a safe replacement for the OpenShip v2.1.2 paths that were held after review: it does not mutate the operator's default SSH `known_hosts`, does not use a Docker socket, does not run shell deploy commands, and does not depend on the vulnerable JS dependency chain.

## Layout

- `openship-core` — app register, review verdicts, validation, deploy/rollback gates.
- `openship-store` — JSON persistence for the app register and deployment history.
- `openship-cli` — CLI commands: `app list/show/register/review/deploy/rollback/health/logs`, `host verify`.
- `docs/` — Graphify and REA evidence from OpenShip v2.1.2, plus safety decisions.

## Commands

```sh
export PATH="$HOME/.blood/bin:$PATH"
export BLOOD_TOOLCHAIN=0.0.24
cd ~/Projects/openship-safe-blood
blood check
blood test
blood lint
blood build openship.cli.main -o ./openship-safe
```

CLI usage:

```text
openship-safe app list [--json]
openship-safe app show <id> [--json]
openship-safe app register <id> --name <name> --language <lang> --source <path>
    [--repo <url>] [--revision <sha>] [--deploy-target <target>] [--health-url <url>]
    [--review-cadence <days>] [--status <active|paused|retired>] [--state <path>] [--json]
openship-safe app review <id> --date <YYYY-MM-DD> --revision <sha> --verdict <green|amber|red>
    [--report <path>] [--next-review <YYYY-MM-DD>] [--finding <text>]... [--state <path>] [--json]
openship-safe app deploy <id> --revision <sha> [--program <program>] [--arg <arg>]...
    [--timeout <seconds>] [--record-only] [--state <path>] [--json]
openship-safe app rollback <id> --deployment <id> [--state <path>] [--json]
openship-safe app health <id> [--state <path>] [--json]
openship-safe app logs <id> [--deployment <id>] [--state <path>] [--json]
openship-safe host verify --host <host> --user <user> --trust-file <path>
    [--port <port>] [--state <path>] [--json]
```

Default state file: `~/.local/share/openship-safe/apps.json` (override with `--state`).

## Safety properties

1. **Fail-closed SSH trust.** `host verify` requires an existing non-empty pinned trust file, uses `ssh -F /dev/null` with `StrictHostKeyChecking=yes` and `UserKnownHostsFile=<pinned>`, and never runs `ssh-keyscan` or `ssh-keygen -R`. It does not touch `~/.ssh/known_hosts`.
2. **Review gate.** Deploy is allowed only when the app has a recorded green review of the exact revision. Missing review, amber/red verdict, or revision mismatch returns exit code 3.
3. **No shell deploy.** Deploy commands are a program plus argv array through `std.sys.Process`, bounded by timeout; no shell interpolation.
4. **Retained rollback.** Successful/recorded deployments retain their command/revision. Rollback restores a retained release; a failed rollback leaves the current active deployment intact.
5. **Atomic local state.** Registry writes go through `std.sys.write_text` (atomic replacement) and decode failures fail closed.

## Verification

`scripts/verify.sh` runs `blood check`, `blood test`, `blood lint`, builds the binary, smoke-tests it against a temporary state file, and runs `scripts/e2e.sh` end-to-end checks (JSON output, review gate, deploy/rollback, failed deploy/logs, health, host trust fail-closed, option-injection rejection, shell-program rejection).

## Caveats

- Blood 0.0.24 is pre-alpha; crypto/TLS APIs are unaudited. This tool delegates health checks to system `curl` and host verification to system `ssh`, and does not implement its own TLS stack.
- `std.Map` is unseeded; CLI flag maps are local and bounded, not exposed to untrusted network input.
- Graphify's AST extractor has no Blood language rules, so the Graphify evidence in `docs/` is from OpenShip's TypeScript source, not this Blood project.
- Upstream check (2026-12-26): latest release is `v0.0.24`. The app compiles, tests (49), lints, and builds under 0.0.24; `blood rewrite --to 0.0.24 --from 0.0.23` found no migration changes. App updates applied: explicit `priv` helpers, `leading-dot` rewrite pass, and scripts/docs target 0.0.24. See `docs/BLOOD-UPSTREAM-0.0.24.md`.
