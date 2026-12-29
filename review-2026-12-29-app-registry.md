# Review — registered apps + generic desktop UI — 2026-12-29

**Scope:** `openship-ui/main.blood`, README, evidence doc, local registry state. Base: commit `2d6cd9d`.

## Changes reviewed

- Registered `openship`, `openbot-blood`, `openbot-mobile`, and `finhub-blood` in `~/.local/share/openship-safe/apps.json` with green ML-DSA-65 reviews and active deployments. Revisions: git SHA for `openship`, SHA-256 source-snapshot digests for the three non-git repos.
- Updated `openship-ui` to:
  - render a clickable registered-apps list with review badges;
  - select any registered app and show its detail;
  - run Review Selected Green, Deploy Selected Record, Rollback Selected, and Health Check Selected against the selected app;
  - keep Register FinHub Demo and Host Verify.
- Increased apps list height and tightened row padding so all five apps are visible without scrolling.
- Added README Registered apps section and verification notes.

## Verification

- `scripts/verify.sh` passed: `blood check` ok, 57 tests passed, lint 0 findings, CLI and UI builds ok, smoke and e2e pass.
- `/Applications/OpenShip Safe.app` rebuilt and relaunched.
- Freefall MCP `freefall_observe` returned frames; accessibility-tree inspection confirmed all four apps and generic actions render.
- Accessibility presses verified selection of OpenBot Blood and FinHub Blood, Review Selected Green, Deploy Selected Record, Rollback Selected, and Health Check Selected.
- FinHub Blood health check returned healthy HTTP 200; OpenBot Blood health check returned "no health URL" because its automation server has no unauthenticated HTTP health route. OpenBot Mobile and OpenShip Safe have no HTTP health endpoint.

## Verdict

**APPROVE** — apps are tracked and manageable through the desktop UI. Caveats: OpenBot Blood/OpenBot Mobile/OpenShip Safe have no HTTP health URL; OpenBot Blood health check therefore reports no health URL; revisions for non-git repos are source-snapshot digests rather than git commits.
