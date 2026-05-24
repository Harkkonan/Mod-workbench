# Pirate Treasure Delusion v0.73 Broad-Paint Diagnostic Prepared

Date: 2026-05-24
Status: prepared, pending gameplay proof.
Evidence labels: `local-configured` for repo/source/stage preparation and Workbench install checks once installed; gameplay proof pending until in-game session `ptd_v073_broad`.

## Goal

Test the regression theory behind logged-but-not-visible coin tooltip paints.
Older v0.56-v0.66 routes could paint Piastre/Guinea reliably on toolbelt and
inventory surfaces, but v0.67 reduced active paint work to one tooltip root,
one display paint, and one 150ms repaint for better player feel. v0.71/v0.72
logs showed successful `SetText` calls even when Brian did not see the tooltip
change.

Follow-up v0.72 data from Brian: the same logged-success/visible-failure
pattern also happened on his normal character, not only the throwaway test
character. Messages were still visually unreliable even when logs showed
success; sometimes visible paints worked briefly, then became less reliable
after a few successes. This makes the v0.73 diagnostic a cross-character
tooltip-visibility test rather than a save-specific investigation.

## Change

- Build: `v0.73-broad-paint-diagnostic`.
- Session label: `ptd_v073_broad`.
- Performance label: `ptd_v073_broad_paint`.
- Keeps the v0.70 Rum surface guard and the v0.72 delayed hover cue.
- Temporarily changes active coin paint coverage:
  - `MAX_TOOLTIP_ROOTS=3`
  - `MAX_DISPLAY_PAINTS=3`
  - `DISPLAY_PAINT_RETRY_MS=0,75,150,300,600`
- Keeps runtime hotkeys removed.
- Keeps icon/toolbelt badge paint disabled.
- Adds no automatic polling, new trigger type, inventory/save/status mutation,
  real treasure, map marker, reward, or item-count change.

## Test Route

```text
ptd ping
ptd cockpit
ptd session ptd_v073_broad reset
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
repeat once with Piastre in inventory
ptd cockpit
ptd handoff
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
- Diagnostic paint may report `display_paints=1`, `2`, or `3`, and repaint
  markers at `0`, `75`, `150`, `300`, and `600ms`.
- Brian records whether toolbelt and inventory Piastre become visibly reliable
  again, and whether the broader pass feels clunky.

## Decision Gate

If v0.73 restores visible toolbelt and inventory paint without noticeable
clunk, keep the Rum/tooltip route and tune toward the smallest reliable root
and display-paint limits. If v0.73 still logs paint but remains invisible, stop
adding timing work and inspect tooltip identity/readback instead.
