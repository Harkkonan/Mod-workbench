# Pirate Treasure Delusion v0.62.1 Console-Only Hotkeys Removed

Date: 2026-05-22

Session label: `ptd_v062_rum_narrow`

Result: runtime-confirmed console-only load and narrow Rum Bottle scout pass.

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

- PTD loaded as `v0.62.1-console-only-rum-scout`.
- No `RegisterKeyBind` lines are present in the active PTD Lua source.
- `ptd ping`, `ptd cockpit`, `ptd help`, `ptd session`, `ptd drunk`,
  `ptd triggers`, `ptd mark`, and `ptd handoff` worked from the console path.
- The log included `runtime-hotkeys disabled` and `hotkeys=removed`.
- The active input line reported `input=console-only hotkeys=removed`.

## Runtime Rum Scout Proof

The `ptd_v062_rum_narrow` pass ran after a clean
`ptd session ptd_v062_rum_narrow reset`.

- `ptd drunk` ran at `21:00:54`.
- The scout used `mode=long-effect-focused`.
- It scanned `666` TextBlocks but path-filtered to `path_candidates=4`.
- It read only `text_reads=4`, matched `reports=2`, and ended with
  `stopped_early=true`.
- It observed `rum_long_effect=true` from the long-effect tooltip surface.
- The observed text was the Rum Bottle long-effect tooltip and flavor text.
- `ptd mark rum_long_effect_seen` recorded the result.
- `ptd triggers`, `ptd cockpit`, and `ptd handoff` all preserved
  `paint_gate=blocked` with `reason=trigger-not-observed`.
- The pass produced `display_paints=0`, `icon_paints=0`, and no inventory/save
  mutation evidence.

## Decision

This proves the v0.62.1 path-filtered Rum Bottle scout is much cheaper than the
v0.61 broad pass. The useful next slice is to make `rum_long_effect` an
alternate fresh trigger source for tooltip paint, while keeping it manual,
short-lived, console-only, tooltip-only, and blocked from inventory/save/item
mutation.

Brian's design requirement for that slice: treat the Rum Bottle trigger like a
food status effect. It should be runtime-only, expire when the logged-in game
session ends, clear on reset/session reset, and never be restored from PTD logs,
dashboard files, manifests, or save data.
