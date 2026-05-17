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
- Local package: `dist/WR_FullFriendlyFire_v001.zip`

## Controls

- `F7`: run the friendly-fire pass and print a summary to `UE4SS.log`.
- Startup: enabled by default after short delays so late-spawned actors are covered.
- Loop: disabled by default for the first test so logs stay readable. Press `F7` after spawning or moving to a new target.

## Test Flow

1. Install and restart Windrose.
2. Load a hosted/listen-host world.
3. Press `F7`.
4. Try damaging a friendly crew character, a player-owned ship, and a placed building.
5. Copy `UE4SS.log` and look for `[WR_FullFriendlyFire] pass-summary`.

## Safety

This is a lab candidate, not a proven public release. If Windrose filters friendly fire before normal damage is applied, this mod may only enable damage flags and log proof without forcing damage through. The first test should confirm which targets actually lose health.

## Uninstall

Remove the `WR_FullFriendlyFire` folder from the UE4SS `Mods` folder and remove or disable `WR_FullFriendlyFire : 1` from `mods.txt`.
