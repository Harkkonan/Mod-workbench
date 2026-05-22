# Full Friendly Fire v001 Test Session

## Current Status Banner

This session plan is historical evidence, not a current test request. The Full Friendly Fire route was retired on 2026-05-22 before this pending throwaway-world test was run.

## Mod

- ID: `WR_FullFriendlyFire_v001`
- Version: `0.1.0`
- Build: `v001-runtime-damageability-pass`
- Type: `ue4ss-lua`
- Package: no tracked package yet; any `dist/` zip is local-only generated output

## Status

Retired before in-game test.

## Expected Behavior

Friendly characters, ships, and buildings should be able to receive damage after the runtime pass applies exposed damageability and PVP-style flags.

## Test Plan

Historical plan only. Do not run this as a current Workbench test unless Brian explicitly reopens the retired route.

1. Install `WR_FullFriendlyFire` into the UE4SS Mods folder.
2. Enable `WR_FullFriendlyFire : 1`.
3. Restart Windrose and load a hosted/listen-host world.
4. Press `F7` after the world loads.
5. Try damaging one friendly character, one friendly/player ship, and one player building.
6. Copy `UE4SS.log` and check for `[WR_FullFriendlyFire] pass-summary`. Damage-event hooks are off by default until a manual pass proves safe.

## Result

Retired before run; no gameplay proof was collected.

## Known Risks

- May only enable exposed flags if deeper team/faction checks block friendly hits.
- Could damage player-owned property unexpectedly; use a backup or throwaway test world.
- Dedicated-server behavior is untested.
