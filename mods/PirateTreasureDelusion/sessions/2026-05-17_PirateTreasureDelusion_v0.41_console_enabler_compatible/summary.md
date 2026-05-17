# Pirate Treasure Delusion v0.41 Console Enabler Smoke Test

Date: 2026-05-16 local / 2026-05-17 UTC

## Setup

- Build tested: `v0.41-console-enabler-compatible`
- UE4SS mods enabled: `ConsoleEnablerMod`, `PirateTreasureDelusion`, `WR_EveryShipIsAWhale`
- Console keys registered by ConsoleEnablerMod: `Tilde`, `F10`
- PTD no-console goals fallback key in this historical build: `F12` (superseded; current builds reserve `F12` for Steam screenshots and use `F11` where a fallback is needed)
- In-game session label: `loaded_goals_test`

## Commands Run

```text
ptd goals
ptd route
ptd session loaded_goals_test
ptd handoff
```

## Result

The visible UE4SS console path worked. PTD accepted every command and logged the expected command events:

```text
console-event kind=goals session=default command_id=20260516-192818-1 build=v0.41-console-enabler-compatible result=printed
console-event kind=route session=default command_id=20260516-192936-2 result=printed
console-event kind=session session=loaded_goals_test command_id=20260516-193135-3 label=loaded_goals_test
console-event kind=handoff session=loaded_goals_test command_id=20260516-193202-4 result=ready
```

The handoff status confirmed:

```text
console-status keys F4=paint F5=equipment F6=panel F7=effects F8=classes F9=status F12=goals
console-goals Enabled UE4SS mods: ConsoleEnablerMod, PirateTreasureDelusion, WR_EveryShipIsAWhale
console-handoff focus=ptd_console route status equipment panel effects paint errors crashes
```

## Interpretation

The v0.41 console workflow proved the visible console route. This note is historical: newer builds moved the fallback away from `F12` so Steam screenshots stay untouched.

The broader gameplay scouts were not run in this pass. Handoff correctly reports `equipment=not-run`, `effects reports=0`, and no tooltip paint evidence yet.

## Next Step

Use the in-game console for the next PTD pass:

```text
ptd ping
ptd status
ptd mark before_equipment
ptd equipment
ptd panel
ptd effects
ptd paint
ptd handoff
```

Then use Workbench Logs > Copy + Prepare Analysis.
