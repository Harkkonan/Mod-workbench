# Full Friendly Fire

## Current Status Banner

This is historical evidence, not current install or test guidance. Brian retired this Workbench route on 2026-05-22 because it is no longer worth active project time, similar friendly-fire routes exist outside this project, and the feature is expected to be handled by the base game.

Do not run the old `F7` throwaway-world test or spend time advancing this route unless Brian explicitly reopens it. If an old copy is installed, disable or remove it before normal Windrose mod tests.

UE4SS Lua lab mod for Windrose.

Current workbench build: `v001-runtime-damageability-pass`

## Historical Purpose

Attempted to turn on full friendly fire by making friendly characters, ships, and buildings damageable at runtime.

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

## Historical Test Flow

This is kept for evidence review only. It is not a current next test.

1. Install and restart Windrose.
2. Load a throwaway or backed-up hosted/listen-host world.
3. Press `F7`.
4. Try damaging a friendly crew character, a player-owned ship, and a placed building.
5. Copy `UE4SS.log` and look for `[WR_FullFriendlyFire] pass-summary`.
6. Record whether each target actually lost health, whether any ownership/hostility warnings appeared, and whether rollback/uninstall restored the previous state.

## Safety

This is a retired lab candidate, not a proven public release. If Windrose filters friendly fire before normal damage is applied, this mod may only enable damage flags and log proof without forcing damage through. The first test was never completed before retirement.

Current evidence gate:

- No active Workbench test route.
- No code change unless Brian explicitly reopens this retired route.
- Do not expose this through the dashboard/mobile bridge.

## Uninstall

Remove the `WR_FullFriendlyFire` folder from the UE4SS `Mods` folder and remove or disable `WR_FullFriendlyFire : 1` from `mods.txt`.
