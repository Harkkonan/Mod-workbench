# Pirate Treasure Delusion v0.71 Visibility Repaint Tuning Prepared

Date: 2026-05-24
Status: prepared, pending gameplay proof
Evidence labels: `local-configured` for repo/source/stage preparation and Workbench install checks once installed; gameplay proof pending until in-game session `ptd_v071_visibility`.

## Goal

Tune the first-attempt visibility of the proven Rum Delusion tooltip route
without adding new detectors, automatic polling, inventory mutation, save
mutation, real status-effect mutation, slot badge paint, or runtime hotkeys.

## Change

- Build: `v0.71-visibility-repaint-tuning`.
- Session label: `ptd_v071_visibility`.
- Performance label: `ptd_v071_visibility`.
- Keeps the v0.70 Rum surface guard: only the active Rum Bottle
  long-effect/status tooltip should start or refresh the PTD-local buff.
- Keeps one target tooltip root and one display paint.
- Changes `DISPLAY_PAINT_RETRY_MS` from `150` to `150,500,1000`.
- Repaints only the same already-painted tooltip amount widget; it does not
  scan additional roots or touch inventory slots.

## Test Route

```text
ptd ping
ptd cockpit
ptd session ptd_v071_visibility reset
hover Piastre with no Rum buff and run ptd piastre
hover ordinary Rum Bottle inventory item tooltip and run ptd drunk
ptd buff
ptd triggers
drink/use Rum Bottle
hover active Rum Bottle effect tooltip in Inventory buffs or Character Status effects
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active and run ptd piastre
keep the mouse steady for about one second
optional: hover Piastre again while the same local_timed_buff is active and run ptd piastre
ptd cockpit
ptd handoff
```

If the first active paint is logged but not visible, run:

```text
ptd mark first_visibility_missed
```

## Expected Proof

- First Piastre attempt blocks with `display_paints=0` and `icon_paints=0`.
- Ordinary Rum Bottle inventory item tooltip does not start Rum Delusion.
- Active Rum Bottle long-effect/status tooltip starts the 120-second local
  `Rum Delusion` buff.
- Active Piastre paint uses `false_treasure_directions`, keeps
  `display_paints=1`, keeps `icon_paints=0`, and logs `display-repaint` at
  `150`, `500`, and `1000ms`.
- Player-feel note records whether the first message is easier to see and
  whether the one-second repaint window causes any clunk.

## Safety

This build remains display-only and runtime-only. It does not create real
treasure, map markers, rewards, status effects, inventory writes, save writes,
toolbar writes, item count edits, or hotkeys.
