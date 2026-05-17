# Full Friendly Fire v001 Test Session

## Mod

- ID: `WR_FullFriendlyFire_v001`
- Version: `0.1.0`
- Build: `v001-runtime-damageability-pass`
- Type: `ue4ss-lua`
- Local package: `mods/WR_FullFriendlyFire_v001/dist/WR_FullFriendlyFire_v001.zip`
- Package SHA256: `CEAB48906189D084A2063880DCD58E8EB7A813DDF081E95EAD971780E8977908`

## Status

Pending in-game test.

## Expected Behavior

Friendly characters, ships, and buildings should be able to receive damage after the runtime pass applies exposed damageability and PVP-style flags.

## Test Plan

1. Install `WR_FullFriendlyFire` into the UE4SS Mods folder.
2. Enable `WR_FullFriendlyFire : 1`.
3. Restart Windrose and load a hosted/listen-host world.
4. Press `F7` after the world loads.
5. Try damaging one friendly character, one friendly/player ship, and one player building.
6. Copy `UE4SS.log` and check for `[WR_FullFriendlyFire] pass-summary` plus any `damage-event` lines.

## Result

Pending.

## Known Risks

- May only enable exposed flags if deeper team/faction checks block friendly hits.
- Could damage player-owned property unexpectedly; use a backup or throwaway test world.
- Dedicated-server behavior is untested.
