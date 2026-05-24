# Pirate Treasure Delusion Current State

Last updated: 2026-05-24
Evidence label: local-confirmed for linked session summaries; project-contributor-input for Brian's visual/player-feel notes.

## Current Truth

- Current build: `v0.75.1-stale-root-surface-guard-hotfix`
- Current route: rerun the inventory-surface visibility proof after the v0.75 helper-scope hotfix, keeping v0.74's visible toolbelt control and logging/skipping stale already-painted tooltip roots before the inventory Piastre pass.
- Release state: `scout`
- Evidence confidence: `linked`
- Human confirmation required: yes
- Human proof type: visual-tooltip, player-feel, humor-readability
- Install guidance: use the Workbench Mods page. Local versioned admin installers
  such as `Install-PirateTreasureDelusion-v0.51-Admin.ps1` are historical
  helpers, not current test guidance; the local version-neutral helper copies
  the whole staged UE4SS folder if a manual install helper is needed.

PTD is a display-only UE4SS Lua scout. It changes live Piastre and Guinea tooltip text during bounded manual test windows. It must not change real inventory counts, item data, prices, saves, rewards, map markers, status effects, or toolbar slots.

## Latest Confirmed Behavior

- v0.70 runtime-confirmed the Rum surface guard: the ordinary Rum Bottle inventory item tooltip did not start Rum Delusion, while the active Rum Bottle long-effect/status tooltip did.
- v0.70 visibly confirmed active Piastre false-treasure tooltip paint in game with one target tooltip root, one display paint, one `150ms` repaint, and `icon_paints=0`.
- v0.72 moved the hover timing back inside Windrose focus, but the visible inventory-tooltip paint remained unreliable even when logs reported successful `SetText`/repaint markers.
- v0.73 runtime-confirmed the broad-paint diagnostic: delayed Piastre paint worked with `target=3`, `roots=3`, `display_paints=3`, and `icon_paints=0`, with no noticeable lag reported by Brian aside from a possible tiny watched-for stutter.
- v0.74 runtime-confirmed the narrowed two-root/two-paint route as stable and display-only. Blocked/no-Rum Piastre stayed blocked, ordinary Rum Bottle inventory tooltip stayed negative, active Rum Bottle long-effect/status tooltip started the PTD-local Rum Delusion buff, toolbelt Piastre visibly painted with `screenshot_toolbelt_visible`, and inventory Piastre logged `target=2`, `roots=2`, `display_paints=2`, `icon_paints=0` but Brian did not see the inventory tooltip change and marked `screenshot_visible_missed`.
- v0.74 performance evidence found `173` process samples, `0` not-responding samples, stable thread count, no memory growth pattern during the paint windows, and Brian reported no noticeable lag, freeze, delay, or clunk.
- v0.75.1 hotfixes the v0.75 test blocker where the delayed paint loop could call `collect_text_values` before the helper was in local scope, causing `attempt to call a nil value` on every paint tick. It keeps the v0.75 route: v0.74 paint limits, `root_id`/`surface_hint` trace markers, and stale-root skips for already-painted tooltip roots.

## Current Problem

The current problem is no longer "we do not know how to paint coin tooltips." Earlier PTD versions painted Guinea and Piastre repeatedly. The current problem is surface-specific reliability: v0.74 was visible on toolbelt Piastre, but inventory Piastre can still log successful `SetText` calls without visible player confirmation.

Do not respond to this by inventing a new trigger, reviving direct equipment walking, adding hotkeys, or touching inventory data. Use the known-working paths first, then tune the smallest visible paint coverage that preserves the v0.70 Rum surface guard and display-only safety.

## Next Test

Recommended next route:

1. Treat v0.74 as a mixed proof, not a failure and not a final default.
2. Keep the proven safety invariants: no hotkeys, no icon-count paint, no inventory/save/status mutation, no automatic polling, and no direct helmet property walk.
3. Use the v0.74 toolbelt pass as the visible two-root/two-paint control.
4. Run v0.75.1 with `ptd session ptd_v075_surface reset`, then compare toolbelt Piastre and inventory Piastre while watching for `target-tooltip-root`, `target-tooltip-root-skip reason=already-painted`, `root_id`, `surface_hint`, and `no-fresh-tooltip-root`.
5. Keep screenshots local-only and record only labels, surfaces, and visible/not-visible conclusions in tracked summaries.

Expected invariant markers: `required_surface=long-effect-tooltip`, `inventory_item_tooltip_allowed=false`, `local_timed_buff_ttl_seconds=120`, `false_treasure_directions`, `icon_paints=0`, `stale_root_surface_guard=true`, `skip_already_painted_tooltip_roots=true`, no inventory/save/status mutation, and no real treasure/reward/map marker.

Raw screenshots are local-only evidence. Track only the screenshot label, tested
surface, and visible/not-visible conclusion in summaries or notes.

## Known Working Path First

Before changing tooltip paint, trigger gates, Rum timing, message pools, or PTD command flow, read:

- `mods/PirateTreasureDelusion/notes/known-working-paths.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.74_visible_paint_narrowing/summary.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.73_broad_paint_diagnostic/summary.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.70_rum_surface_guard/summary.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-23_PirateTreasureDelusion_v0.67_low_clunk_tooltip_paint/summary.md`

## Retired Or Banned Paths

- Direct `R5PlayerEquipment` helmet identity walk is retired after the v0.57 crash. `ptd helm` should only log `disabled-after-crash`.
- Slot/icon/toolbelt badge paint is retired after the v0.51 crash. Keep `ENABLE_ICON_COUNT_PAINT=false`.
- Broad automatic status/effects scanning is not a normal gameplay trigger. `ptd effects` stays manual/test-only because it visibly stalled the UI in earlier testing.
- Runtime hotkeys are removed for PTD testing builds. Use only `ptd` console/dashboard commands.
- Logs alone cannot prove visible UI paint. If the question is whether Brian can see the tooltip change, Brian's visual confirmation is required.
