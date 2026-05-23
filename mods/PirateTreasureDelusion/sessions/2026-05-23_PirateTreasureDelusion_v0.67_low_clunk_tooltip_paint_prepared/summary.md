# Pirate Treasure Delusion v0.67 Low-Clunk Tooltip Paint Prepared

Date: 2026-05-23
Status: prepared; gameplay proof pending.
Evidence labels: `local-confirmed` for the v0.66.1 baseline being tuned; `unverified` for v0.67 behavior until the next in-game pass.

## Scope

v0.66.1 proved the Rum Delusion TimedBuff message source but Brian reported the
pass worked with lag that was hard to track and a clunky feel. The v0.67 slice
keeps the proven route and changes only the active tooltip-paint workload.

## Changes Prepared

- Kept the manual `ptd drunk` Rum Bottle long-effect route and the 90-second
  PTD-local `Rum Delusion` buff.
- Kept `rum_delusion_default` TimedBuff messages as the active-buff message
  source.
- Kept stop-after-first paint, no runtime hotkeys, no icon-count paint, no
  inventory/save/status mutation, and no direct equipment property walk.
- Added low-clunk scan limits:
  - `STOP_UI_SCAN_AFTER_TARGET_ROOTS=true`
  - `MAX_TOOLTIP_ROOTS=1`
  - `MAX_DISPLAY_PAINTS=1`
  - `DISPLAY_PAINT_RETRY_MS=150`
- Added cockpit/status/config/log markers for UI scan count, early-stop state,
  max tooltip roots, max display paints, and repaint timing.

## Expected Test

Start capture from repo root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v067_low_clunk -DurationSeconds 300
```

Then in-game:

```text
ptd ping
ptd cockpit
ptd session ptd_v067_clunk reset
hover Piastre with no Rum buff and run ptd piastre
drink/use Rum Bottle
hover Rum Bottle tooltip in Inventory buffs or Character Status effects
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active and run ptd piastre
record feel immediately: tooltip delay, input freeze, stutter, or no noticeable change
ptd cockpit
ptd handoff
```

Expected active-paint markers:

- `currency-lore timed-buff-message`
- `ui scout complete ... stopped_early=true ... max_roots=1`
- `display_paints=1`
- one `display-repaint delay_ms=150`
- `icon_paints=0`
- `treasure-hunt disarmed reason=painted`

The key question is whether the visible message still appears while the pass
feels less clunky than v0.66.1.
