# Pirate Treasure Delusion Current State

Last updated: 2026-05-24
Evidence label: local-confirmed for linked session summaries; project-contributor-input for Brian's visual/player-feel notes.

## Current Truth

- Current build: `v0.74-visible-paint-narrowing`
- Current route: test whether the v0.73 visible reliability gain holds after narrowing to two tooltip roots, two display paints, and `0/150/300/600ms` repaints.
- Release state: `scout`
- Evidence confidence: `linked`
- Human confirmation required: yes
- Human proof type: visual-tooltip, player-feel, humor-readability

PTD is a display-only UE4SS Lua scout. It changes live Piastre and Guinea tooltip text during bounded manual test windows. It must not change real inventory counts, item data, prices, saves, rewards, map markers, status effects, or toolbar slots.

## Latest Confirmed Behavior

- v0.70 runtime-confirmed the Rum surface guard: the ordinary Rum Bottle inventory item tooltip did not start Rum Delusion, while the active Rum Bottle long-effect/status tooltip did.
- v0.70 visibly confirmed active Piastre false-treasure tooltip paint in game with one target tooltip root, one display paint, one `150ms` repaint, and `icon_paints=0`.
- v0.72 moved the hover timing back inside Windrose focus, but the visible inventory-tooltip paint remained unreliable even when logs reported successful `SetText`/repaint markers.
- v0.73 runtime-confirmed the broad-paint diagnostic: delayed Piastre paint worked with `target=3`, `roots=3`, `display_paints=3`, and `icon_paints=0`, with no noticeable lag reported by Brian aside from a possible tiny watched-for stutter.
- v0.74 is prepared to narrow that proof to `MAX_TOOLTIP_ROOTS=2`, `MAX_DISPLAY_PAINTS=2`, and `DISPLAY_PAINT_RETRY_MS=0,150,300,600`.

## Current Problem

The current problem is no longer "we do not know how to paint coin tooltips." Earlier PTD versions painted Guinea and Piastre repeatedly. The current problem is that the v0.67 one-root/one-paint low-clunk cap appears too narrow for reliable visible paint on the current inventory tooltip route, even while logs report successful `SetText` calls.

Do not respond to this by inventing a new trigger, reviving direct equipment walking, adding hotkeys, or touching inventory data. Use the known-working paths first, then tune the smallest visible paint coverage that preserves the v0.70 Rum surface guard and display-only safety.

## Next Test

Recommended next route:

1. Confirm the installed/staged build is `v0.74-visible-paint-narrowing`.
2. Start from `ptd session ptd_v074_tune reset`.
3. Confirm blocked/no-buff Piastre still blocks.
4. Confirm ordinary Rum Bottle inventory item tooltip does not start Rum Delusion.
5. Use active Rum Bottle long-effect/status tooltip plus `ptd drunk` to start the PTD-local 120-second Rum Delusion window.
6. Use `ptd cue piastre 5`, close the console, and hover Piastre while Windrose keeps focus.
7. Compare toolbelt and inventory Piastre separately.
8. If a painted tooltip is visible, take a screenshot while it is open, then run a matching `ptd mark screenshot_*` marker after the hover test.
9. Record Brian's visual confirmation, player-feel note, screenshot label/surface, and humor/readability note before promoting behavior.

Expected invariant markers: `required_surface=long-effect-tooltip`, `inventory_item_tooltip_allowed=false`, `local_timed_buff_ttl_seconds=120`, `false_treasure_directions`, `icon_paints=0`, no inventory/save/status mutation, and no real treasure/reward/map marker.

Raw screenshots are local-only evidence. Track only the screenshot label, tested
surface, and visible/not-visible conclusion in summaries or notes.

## Known Working Path First

Before changing tooltip paint, trigger gates, Rum timing, message pools, or PTD command flow, read:

- `mods/PirateTreasureDelusion/notes/known-working-paths.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.73_broad_paint_diagnostic/summary.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.70_rum_surface_guard/summary.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-23_PirateTreasureDelusion_v0.67_low_clunk_tooltip_paint/summary.md`

## Retired Or Banned Paths

- Direct `R5PlayerEquipment` helmet identity walk is retired after the v0.57 crash. `ptd helm` should only log `disabled-after-crash`.
- Slot/icon/toolbelt badge paint is retired after the v0.51 crash. Keep `ENABLE_ICON_COUNT_PAINT=false`.
- Broad automatic status/effects scanning is not a normal gameplay trigger. `ptd effects` stays manual/test-only because it visibly stalled the UI in earlier testing.
- Runtime hotkeys are removed for PTD testing builds. Use only `ptd` console/dashboard commands.
- Logs alone cannot prove visible UI paint. If the question is whether Brian can see the tooltip change, Brian's visual confirmation is required.
