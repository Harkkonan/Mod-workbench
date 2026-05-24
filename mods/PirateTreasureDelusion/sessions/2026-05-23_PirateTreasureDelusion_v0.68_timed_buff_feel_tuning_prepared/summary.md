# Pirate Treasure Delusion v0.68 Timed-Buff Feel Tuning Prepared

Date: 2026-05-23
Status: prepared, pending gameplay proof.
Evidence labels: `local-confirmed` for repo/source/stage preparation and Workbench install checks once installed; gameplay proof pending until in-game session `ptd_v068_feel`.

## Goal

Keep the v0.67 low-clunk tooltip-paint route and tune only the player-feel side
of the PTD-local Rum Delusion timed buff before adding any new trigger type.

## Change

- Build: `v0.68-timed-buff-feel-tuning`.
- Session label: `ptd_v068_feel`.
- Performance label: `ptd_v068_feel_window`.
- Local Rum Delusion buff duration: `120` seconds.
- Raw Rum Bottle long-effect evidence freshness remains `60` seconds.
- Tooltip paint remains low-clunk by default: one target tooltip root, one
  display paint, and one `150ms` repaint.
- `rum_delusion_default` is now version `1.1.0` with opening, mid-window, and
  late-window TimedBuff messages.

## Safety

This slice adds no new detector, no automatic polling, no runtime hotkeys, no
inventory mutation, no save mutation, no real Windrose status-effect mutation,
and no slot badge paint. `ptd helm` remains disabled-after-crash, and
`ptd effects` remains a deliberate comparison diagnostic only.

## Test Route

Start the sampler from the repo root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v068_feel_window -DurationSeconds 360
```

Then in-game:

```text
ptd ping
ptd cockpit
ptd session ptd_v068_feel reset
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
ptd cockpit
ptd handoff
```

## Expected Result

The first Piastre command blocks with zero paints. `ptd drunk` starts a
runtime-only local buff with `ttl_seconds=120`. Both active Piastre commands
paint one live tooltip amount widget, log `currency-lore timed-buff-message`
from `rum_delusion_default`, keep `icon_paints=0`, run one `150ms` repaint, and
disarm after the first successful paint. Record whether the 120-second window
feels useful, too long, sticky, clunky, or invisible.
