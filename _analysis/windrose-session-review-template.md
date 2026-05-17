# Windrose Session Review Template

Use this template for each gameplay test session.

For a Workbench install-only session, record copied files, backups, enabled runtime mods, and hashes/sizes, but do not treat that as gameplay proof. A gameplay test session starts when the game is launched and behavior or log evidence is observed.

## Session Identity

Session ID:

Date:

Tester:

Mod or tool under test:

Goal:

Request understood as:

Gameplay purpose:

Assumptions to verify:

Confidence before test: `candidate`, `linked`, `runtime-confirmed`, or `mod-proven`

## Environment

Game version/build or test date:

Mode: single-player, host/listen-server, remote client, or dedicated server

World/save:

Location:

Restarted before test:

Fresh install state:

Backup or rollback available:

Steam Cloud state:

- disabled
- enabled
- unknown
- not applicable

Save/profile backup path:

## Installed Mods

Paks installed:

```text

```

IoStore sidecars installed:

```text

```

Runtime tools installed:

```text

```

Runtime install verified after latest edit:

Installed `main.lua` matches staged/source:

Installed `config.txt` matches staged/source:

Expected version marker loaded from game log:

Stale runtime folder/cache ruled out:

Workbench/profile used:

Manifest used:

Dashboard mode:

- desktop-only
- Mobile/LAN
- not used

Bridge profile / console prefix:

Command queued:

Command ID:

Pending command cleared:

Ack status/result:

Mobile command used:

Mobile command was in mobile-safe subset:

Session type:

- install session
- gameplay test session
- crash investigation
- compatibility test

## Expected Result

What should happen if the test passes:

What evidence should prove it:

## Observed Result

What actually happened:

Important counts, values, or log markers:

```text

```

Unexpected warnings/errors/crashes:

```text

```

## Handoff Coverage

Expected version marker present:

Expected start marker present:

Expected end marker present:

Workbench handoff captured the important lines:

Dashboard bridge markers captured:

- `dashboard-bridge watching`
- `dashboard-bridge command-received`
- `dashboard-bridge command-ack`
- command ID
- session label
- `console-handoff`

Mobile/LAN pairing or desktop-only state recorded:

## Evidence Files

Logs:

Screenshots:

Companion captures:

Pak list/export:

Manifest:

Summary:

## Result

Result: pass, fail, inconclusive, or crash/unsafe

Confidence after test: `candidate`, `linked`, `runtime-confirmed`, or `mod-proven`

Decision: continue, revise and retest, retire, or promote to stable

## Uninstall Or Rollback Check

Uninstall tested:

Previous state restored:

Files removed:

```text

```

## Notes For Next Session

Next action:

Risks to avoid:

Questions still open:
