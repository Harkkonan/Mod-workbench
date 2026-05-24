# Pirate Treasure Delusion v0.69 False Treasure Directions Prepared

Date: 2026-05-23
Status: prepared, pending gameplay proof.
Evidence labels: `local-confirmed` for repo/source/stage preparation and Workbench install checks once installed; gameplay proof pending until in-game session `ptd_v069_treasure`.

## Goal

Add Brian's funny treasure-directions idea as a PTD message module only. Coins
can tell the player to dig in absurd places, go one pace farther, and keep
digging deeper than a dog can dig, while PTD stays display-only.

## Change

- Build: `v0.69-false-treasure-directions`.
- Session label: `ptd_v069_treasure`.
- Performance label: `ptd_v069_treasure_msgs`.
- New theme: `false_treasure_directions` version `1.0.0`, labeled "Life of a Drunken saylur! Rum cycle."
- The theme has higher priority than `rum_delusion_default` while the
  PTD-local Rum Delusion timed buff is active.
- The low-clunk paint route remains unchanged: one target tooltip root, one
  display paint, and one `150ms` repaint.

## Safety

This slice adds no detector, no automatic polling, no runtime hotkeys, no real
treasure, no map markers, no dig spots, no reward grants, no inventory
mutation, no save mutation, no real status-effect mutation, and no slot badge
paint. It only changes live visible tooltip text during manual commands.

## Test Route

Start the sampler from the repo root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v069_treasure_msgs -DurationSeconds 360
```

Then in-game:

```text
ptd ping
ptd cockpit
ptd session ptd_v069_treasure reset
hover Piastre with no Rum buff and run ptd piastre
drink/use Rum Bottle
hover Rum Bottle tooltip in Inventory buffs or Character Status effects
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

## Expected Result

The first Piastre command blocks with zero paints. `ptd drunk` starts a
runtime-only local buff with `ttl_seconds=120`. Each active Piastre command
paints one live tooltip amount widget, logs `currency-lore timed-buff-message`
from `false_treasure_directions`, keeps `icon_paints=0`, runs one `150ms`
repaint, and disarms after the first successful paint.

Record player feel and humor/readability: tooltip delay, input freeze, stutter,
no noticeable change, too silly, not silly enough, or nicely deranged.
