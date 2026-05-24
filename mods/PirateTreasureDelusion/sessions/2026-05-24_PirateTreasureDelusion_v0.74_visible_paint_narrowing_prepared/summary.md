# Pirate Treasure Delusion v0.74 Visible-Paint Narrowing Prepared

Date: 2026-05-24
Status: prepared, pending gameplay proof.
Evidence labels: `local-configured` for repo/source/stage preparation and
Workbench install checks once installed; gameplay proof pending until in-game
session `ptd_v074_tune`.

## Goal

Narrow from the runtime-confirmed v0.73 broad-paint diagnostic toward the
smallest reliable visible-paint limits. v0.73 proved delayed Piastre paint could
be visible again with three tooltip roots, three display paints, and
`0/75/150/300/600ms` repaints. v0.74 tests whether two roots, two display
paints, and `0/150/300/600ms` repaints keep that reliability without noticeable
clunk.

## Change

- Build: `v0.74-visible-paint-narrowing`.
- Session label: `ptd_v074_tune`.
- Performance label: `ptd_v074_paint_tuning`.
- Keeps the v0.70 Rum surface guard.
- Keeps the v0.72 delayed in-game hover cue.
- Keeps runtime hotkeys removed.
- Keeps icon/toolbelt badge paint disabled.
- Keeps the `false_treasure_directions` TimedBuff message route.
- Changes active coin paint coverage:
  - `MAX_TOOLTIP_ROOTS=2`
  - `MAX_DISPLAY_PAINTS=2`
  - `DISPLAY_PAINT_RETRY_MS=0,150,300,600`
- Adds no automatic polling, new trigger type, inventory/save/status mutation,
  real treasure, map marker, reward, or item-count change.

## Screenshot Evidence

Screenshots are useful only as player-visible proof. Raw screenshots stay
local-only, normally in the Steam screenshot folder or a local Workbench session
`screenshots/` folder. Do not commit raw screenshots with the mod.

For tracked evidence, record only:

- screenshot label
- tested surface: toolbelt Piastre, inventory Piastre, Guinea control, or Rum
  status tooltip
- visible/not-visible result
- matching log marker, such as `ptd mark screenshot_toolbelt_visible`,
  `ptd mark screenshot_inventory_visible`, or
  `ptd mark screenshot_visible_missed`

## Test Route

```text
ptd ping
ptd cockpit
ptd session ptd_v074_tune reset
hover Piastre with no Rum buff and run ptd piastre
hover ordinary Rum Bottle inventory item tooltip and run ptd drunk
ptd buff
ptd triggers
drink/use Rum Bottle in-game
open Inventory status buffs or Character Status effects
hover the active Rum Bottle effect tooltip
ptd drunk
ptd buff
ptd triggers
ptd cue piastre 5
close the console immediately
hover Piastre in the toolbelt and keep Windrose focused until the cue fires
take a screenshot if the painted tooltip is visible
ptd mark screenshot_toolbelt_visible
repeat once with Piastre in inventory if practical
ptd cockpit
ptd handoff
```

Use this performance capture from the repo root when practical:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v074_paint_tuning -DurationSeconds 300
```

## Expected Proof

- No-buff Piastre stays blocked with `display_paints=0` and `icon_paints=0`.
- Ordinary Rum Bottle inventory tooltip does not start Rum Delusion.
- Active Rum Bottle long-effect/status tooltip starts the 120-second PTD-local
  Rum Delusion buff.
- Delayed cue logs `delayed-paint armed` and `delayed-paint firing`.
- Active Piastre paint uses the `false_treasure_directions` TimedBuff pool.
- Paint remains display-only with `icon_paints=0` and no inventory/save/status
  mutation.
- Diagnostic paint should report `display_paints=1` or `2`, repaint markers at
  `0`, `150`, `300`, and `600ms`, and `max_roots=2`.
- Brian records whether toolbelt and inventory Piastre are visibly reliable,
  whether the message is readable/funny, and whether the narrowed pass feels
  clunky.

## Decision Gate

If v0.74 is visibly reliable on both toolbelt and inventory Piastre without
noticeable clunk, treat two roots/two display paints as the next candidate
default. If v0.74 is less reliable than v0.73, keep v0.73 as the diagnostic
baseline and decide whether the third root, third paint, or 75ms repaint was the
useful part before adding new triggers or flavor.
