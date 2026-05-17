# Full Friendly Fire

UE4SS Lua lab mod for Windrose.

Current workbench build: `v001-runtime-damageability-pass`

## Purpose

Attempts to turn on full friendly fire by making friendly characters, ships, and buildings damageable at runtime.

The mod applies safe, narrow flags to live actors and selected components:

- player and crew-style characters
- player and AI ships
- building/building-block actors
- common Windrose damageable components
- game/server objects that expose PVP or building-damage settings

## Install Target

- Type: `ue4ss-lua`
- Target: `ue4ss-runtime`
- Tested install requirement: untested, likely host/listen-host side for gameplay behavior
- Current package: no tracked package; any `dist/` zip is local-only generated output

## Controls

- `F7`: run the friendly-fire pass and print a summary to `UE4SS.log`.
- Startup: disabled by default. Use a manual `F7` pass in a throwaway or backed-up world.
- Loop: disabled by default for the first test so logs stay readable. Press `F7` after spawning or moving to a new target.
- Damage event hooks: disabled by default until the manual pass proves useful and reversible.

## Test Flow

1. Install and restart Windrose.
2. Load a throwaway or backed-up hosted/listen-host world.
3. Press `F7`.
4. Try damaging a friendly crew character, a player-owned ship, and a placed building.
5. Copy `UE4SS.log` and look for `[WR_FullFriendlyFire] pass-summary`.
6. Record whether each target actually lost health, whether any ownership/hostility warnings appeared, and whether rollback/uninstall restored the previous state.

## Safety

This is a lab candidate, not a proven public release. If Windrose filters friendly fire before normal damage is applied, this mod may only enable damage flags and log proof without forcing damage through. The first test should confirm which targets actually lose health.

Current evidence gate:

- No code change before the first throwaway-world F7 validation.
- Keep startup, hook, and loop behavior conservative until the manual F7 pass proves useful and reversible.
- Do not expose this through the dashboard/mobile bridge until the target classes, safety posture, and rollback story are proven.

## Uninstall

Remove the `WR_FullFriendlyFire` folder from the UE4SS `Mods` folder and remove or disable `WR_FullFriendlyFire : 1` from `mods.txt`.
