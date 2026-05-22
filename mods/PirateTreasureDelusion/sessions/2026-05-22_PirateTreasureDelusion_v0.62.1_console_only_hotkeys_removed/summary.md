# Pirate Treasure Delusion v0.62.1 Console-Only Hotkeys Removed

Date: 2026-05-22

Session label: `ptd_v062_rum_narrow`

Result: prepared and installed; runtime load proof pending.

## Purpose

Remove PTD runtime hotkeys from the testing build. Current PTD testing should
use only explicit `ptd` console commands or the Workbench dashboard command
bridge. Hotkeys can be reconsidered later for release only if there is a clear
player-facing reason and a conflict review.

## Changes

- Removed all active `RegisterKeyBind` registrations from PTD.
- Removed F-key config entries from `Scripts/config.txt`.
- Kept the same active actions reachable through console commands:
  `ptd paint`, `ptd equipment`, `ptd panel`, `ptd effects`, `ptd classes`,
  `ptd drunk`, `ptd piastre`, `ptd guinea`, `ptd stop`, and the status/route
  helpers.
- Added startup markers:
  `runtime-hotkeys disabled reason=testing-console-only` and `hotkeys=removed`.
- Updated current README, installed notes, manifest, and route/help text so
  current testing instructions are console-only.

## Expected Runtime Proof

- PTD loads as `v0.62.1-console-only-rum-scout`.
- No `RegisterKeyBind` lines are present in the active PTD Lua source.
- `ptd help`, `ptd cockpit`, `ptd route`, `ptd drunk`, `ptd triggers`, and
  `ptd handoff` still work from the console/dashboard path.
- The log includes `runtime-hotkeys disabled` and `hotkeys=removed`.
- Pressing old PTD F-key shortcuts should do nothing from PTD.

## Next Test

Use the existing v0.62 Rum Bottle route, but console-only:

```text
ptd ping
ptd cockpit
ptd session ptd_v062_rum_narrow reset
drink/use Rum Bottle in-game
open Inventory status buffs or Character Status effects, hover the Rum Bottle tooltip
ptd drunk
ptd triggers
ptd mark rum_long_effect_seen
or
ptd mark rum_long_effect_missing
ptd cockpit
ptd handoff
```

Do not use PTD hotkeys; they are intentionally absent in this build.
