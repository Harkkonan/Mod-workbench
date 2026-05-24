# Pirate Treasure Delusion v0.70 Rum Surface Guard Prepared

Date: 2026-05-24
Status: superseded by runtime proof session `2026-05-24_PirateTreasureDelusion_v0.70_rum_surface_guard`.
Evidence labels: `local-confirmed` for repo/source/stage preparation and Workbench install checks; runtime proof is recorded in the follow-up session summary.

## Goal

Prove that PTD starts the runtime-only `Rum Delusion` local timed buff from the
active Rum Bottle long-effect/status tooltip only. The ordinary Rum Bottle
inventory item tooltip can be visible, but it should not start the local buff by
itself.

## Change

- Build: `v0.70-rum-surface-guard`.
- Session label: `ptd_v070_surface`.
- Performance label: `ptd_v070_surface_guard`.
- Rum Delusion remains a PTD-local runtime timer for `120` seconds.
- `ptd drunk` now says and logs `required_surface=long-effect-tooltip` and
  `inventory_item_tooltip_allowed=false`.
- `false_treasure_directions` is now version `1.1.0` with more opening,
  mid-window, and late-window fake treasure lines.
- No automatic polling, real treasure, map markers, dig spots, reward grants,
  inventory mutation, save mutation, real status-effect mutation, slot badge
  paint, or runtime hotkeys were added.

## Test Route

Start the CPU/memory watcher from the repo root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v070_surface_guard -DurationSeconds 360
```

Then run in game:

```text
ptd ping
ptd cockpit
ptd session ptd_v070_surface reset
hover Piastre with no Rum buff and run ptd piastre
hover the ordinary Rum Bottle inventory item tooltip and run ptd drunk
ptd buff
ptd triggers
drink/use Rum Bottle
open Inventory status buffs or Character Status effects
hover the active Rum Bottle effect tooltip
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active and run ptd piastre
wait about 60 seconds without ptd drunk
ptd buff
ptd triggers
hover Piastre again while the same local_timed_buff is active and run ptd piastre
optional: near the last 30 seconds, run one more ptd piastre
ptd cockpit
ptd handoff
```

Use Workbench Logs > Copy + Prepare Analysis after `ptd handoff`.

Runtime proof now exists in
`mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.70_rum_surface_guard/summary.md`.

## Expected Result

- The first Piastre command blocks with zero display paints and zero icon paints.
- The ordinary Rum Bottle inventory item tooltip check logs
  `inventory_item_tooltip_allowed=false`, leaves `rum_long_effect` missing or
  not-found, and does not start the local timed buff.
- The active Rum Bottle effect tooltip check logs
  `required_surface=long-effect-tooltip`, observes `rum_long_effect`, and starts
  or refreshes `local_timed_buff` with `ttl_seconds=120`.
- Active Piastre paint selects `currency-lore timed-buff-message` from
  `false_treasure_directions`, paints one visible tooltip amount widget, runs
  one `display-repaint delay_ms=150`, keeps `icon_paints=0`, and disarms after
  the first successful paint.
- PTD remains display-only and does not create real treasure, map markers,
  rewards, inventory changes, save changes, or real Windrose status effects.

## Why This Matters

Rum Bottle can show a tooltip as a normal inventory item and as an active
food/status effect. PTD should treat only the active effect surface as evidence
for the delusion, because the fantasy is "money talks after drinking," not
"money talks whenever the player owns or hovers a Rum Bottle."
