# Pirate Treasure Delusion v0.72 Delayed Hover Cue Prepared

Date: 2026-05-24
Status: prepared, pending gameplay proof.
Evidence labels: `local-configured` for repo/source/stage preparation and Workbench install checks once installed; gameplay proof pending until in-game session `ptd_v072_cue`.

## Goal

Solve the v0.71 testing problem where logs showed successful tooltip `SetText`
and repaint markers, but Brian did not visibly see the Piastre tooltip change.
The likely test issue is focus/timing: using the dashboard removes Windrose
hover focus, and using the console can leave the tooltip hidden or refreshed at
the wrong moment.

## Change

- Build: `v0.72-delayed-hover-cue`.
- Session label: `ptd_v072_cue`.
- Performance label: `ptd_v072_delayed_hover`.
- Adds `ptd cue piastre 5` / `ptd cue guinea 5`.
- Adds shorthand `ptd piastre 5` / `ptd guinea 5`.
- The cue checks the same paint gate, waits inside Windrose, then starts the
  existing low-clunk treasure watch after the countdown.
- Keeps v0.71 repaint timing: `DISPLAY_PAINT_RETRY_MS=150,500,1000`.
- Keeps v0.67 low-clunk caps: one target tooltip root and one display paint.
- Adds markers: `delayed-paint armed`, `delayed-paint firing`,
  `delayed_paint_seconds`, and `console-delayed-paint`.
- Keeps runtime hotkeys removed.

## Test Route

```text
ptd ping
ptd cockpit
ptd session ptd_v072_cue reset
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
hover Piastre and keep Windrose focused until the cue fires
ptd cockpit
ptd handoff
```

Shorthand option for the active paint step:

```text
ptd piastre 5
```

## Expected Proof

- No-buff Piastre stays blocked with `display_paints=0` and `icon_paints=0`.
- Ordinary Rum Bottle inventory tooltip does not start Rum Delusion.
- Active Rum Bottle long-effect/status tooltip starts the 120-second PTD-local
  Rum Delusion buff.
- Delayed cue logs `delayed-paint armed` and `delayed-paint firing`.
- Active Piastre paint uses the `false_treasure_directions` TimedBuff pool.
- Paint remains display-only: one target tooltip root, one display paint,
  `display-repaint` at `150`, `500`, and `1000ms`, `icon_paints=0`, and no
  inventory, save, real status-effect, reward, map marker, or item mutation.
- Brian records whether the message was actually visible while Windrose kept
  focus.

## Decision Gate

If v0.72 logs successful paint and Brian sees the tooltip change, keep the
delayed cue as the normal manual test route. If logs still show paint but the
tooltip remains visually unchanged, the next slice should inspect visual
readback/target identity rather than adding more timing retries or hotkeys.
