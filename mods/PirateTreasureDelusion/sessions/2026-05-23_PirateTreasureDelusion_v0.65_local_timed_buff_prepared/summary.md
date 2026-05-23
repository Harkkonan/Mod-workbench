# Pirate Treasure Delusion v0.65 Local Timed Buff Prepared

Date: 2026-05-23

Session label: `ptd_v065_buff`

Runtime build: `v0.65-local-timed-buff`

Result: prepared, pending gameplay proof.

## Purpose

Turn the v0.64 Rum TTL proof into an explicit PTD-local timed buff without
creating or mutating a real Windrose status effect.

## Build Change

- `ptd drunk` still runs manually and path-filters to the visible Rum Bottle
  long-effect tooltip before reading text.
- When Rum evidence is observed, PTD now starts or refreshes a local
  `Rum Delusion` buff for 60 seconds.
- `ptd buff` prints the buff name, state, source, start time, expiry time,
  age, remaining seconds, TTL, refresh count, and refresh reason.
- `ptd triggers`, `ptd cockpit`, `ptd status`, `ptd config`, `ptd safe`, and
  `ptd handoff` also report `local_timed_buff`.
- Rum-based paint now requires `local_timed_buff state=active` and reports
  `reason=rum-delusion-buff-active`. After expiry it blocks with an
  expired-buff reason.
- `ptd reset` and `ptd session <label> reset` clear Conquistador trigger
  evidence, Rum evidence, and the local timed buff.

## Safety

- Display-only tooltip paint remains the only intended UI change.
- No inventory, save, item count, toolbar slot, price, recipe, currency, or real
  status-effect data is written.
- Runtime hotkeys remain removed; use console or Workbench bridge commands only.
- `ptd helm` remains disabled-after-crash.
- Icon/toolbelt badge painting remains disabled by default.

## Test Route

Start CPU/memory capture from the repo root before testing:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v065_timed_buff -DurationSeconds 420
```

Then in-game:

```text
ptd ping
ptd cockpit
ptd session ptd_v065_buff reset
hover Piastre with no Rum buff
ptd piastre
drink/use Rum Bottle
open Inventory status buffs or Character Status effects
hover the Rum Bottle tooltip
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active
ptd piastre
wait more than 60 seconds without ptd drunk or ptd effects
ptd buff
ptd triggers
hover Piastre
ptd piastre
ptd cockpit
ptd handoff
```

Expected:

- blocked/no-buff Piastre: `blocked-trigger-gate`, zero display paints, zero
  icon paints.
- active buff: `local_timed_buff state=active`, `remaining_seconds` near 60,
  `source=rum_long_effect`, and `food_status_runtime_only=true`.
- active-buff Piastre: one display-only tooltip paint, stopped after first
  successful paint, zero icon paints.
- expired buff: `local_timed_buff state=expired`, `remaining_seconds=0`, and
  Rum-based paint blocked until `ptd drunk` observes Rum again.

Use Workbench Logs > Copy + Prepare Analysis after `ptd handoff`.
