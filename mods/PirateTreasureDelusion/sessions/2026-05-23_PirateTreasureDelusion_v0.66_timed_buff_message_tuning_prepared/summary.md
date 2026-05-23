# Pirate Treasure Delusion v0.66 Timed-Buff Message Tuning Prepared

Date: 2026-05-23
Status: prepared; gameplay proof pending.

## Scope

v0.66 keeps the proven Rum Bottle -> PTD-local Rum Delusion route and tunes the
message window before adding new detector types. The build does not add
automatic scans, runtime hotkeys, inventory writes, save writes, real Windrose
status-effect writes, item-count writes, or slot badge paint.

## Prepared Changes

- `RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS` remains `60`, preserving the raw Rum
  Bottle long-effect evidence freshness window proven in v0.64/v0.65.
- `RUM_DELUSION_TIMED_BUFF_SECONDS` is set to `90`, giving the PTD-local Rum
  Delusion buff a separate player-feel test window.
- `rum_delusion_default` adds TimedBuff Piastre and Guinea messages for the
  active local buff.
- Currency lore now recognizes `TimedBuff` priority, the `rumDelusion` pool,
  local timed-buff state conditions, and `{buffName}` / `{remainingSeconds}`
  placeholders.
- `ptd route`, `ptd goals`, `ptd config`, startup markers, dashboard markers,
  and README guidance now point at the v0.66 route.

## Test Route

Start performance capture from the repo root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v066_timed_buff_tuning -DurationSeconds 420
```

Then in game:

```text
ptd ping
ptd cockpit
ptd session ptd_v066_msg reset
hover Piastre with no Rum buff and run ptd piastre
drink/use Rum Bottle
hover Rum Bottle tooltip in Inventory buffs or Character Status effects
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active and run ptd piastre
wait more than 90 seconds without ptd drunk
ptd buff
ptd triggers
ptd cockpit
ptd handoff
```

## Expected Result

The no-buff Piastre attempt blocks with zero paints. `ptd drunk` starts or
refreshes `local_timed_buff` with `ttl_seconds=90` and `source=rum_long_effect`.
The active Piastre tooltip paint uses the `rum_delusion_default` TimedBuff pool,
stops after the first successful paint, keeps `icon_paints=0`, and does not
mutate inventory or saves. After more than 90 seconds, `ptd buff` / `ptd
triggers` should show expired local buff state and Rum-based paint should block.

If a connected-mod direct message from Whale or another provider is present,
record it through `ptd config` / `ptd handoff` and clear or ignore that bridge
state before judging the TimedBuff message-source proof.
