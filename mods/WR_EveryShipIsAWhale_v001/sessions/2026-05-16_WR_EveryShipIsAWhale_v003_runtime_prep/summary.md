# Every ship is a Whale! v003 Runtime Prep

Date: 2026-05-16

Status note: superseded by `2026-05-16_WR_EveryShipIsAWhale_v004_runtime_prep`. Use v004 for the next install/gameplay test.

## Mod

- ID: `WR_EveryShipIsAWhale_v001`
- Display name: `Every ship is a Whale!`
- Version: `0.2.1`
- Workbench build: `v003-runtime-game-thread-polling`
- Type: `ue4ss-lua`
- Release channel: `lab`
- Confidence: `candidate`

## Purpose

Prepare the runtime Piastre multiplier for the next in-game host/listen-host test.

The cooked pak loot-table approach was kept as historical evidence only. The active build now monitors live Piastre count while manually armed and grants a bonus when the boarding reward arrives.

## Files Prepared

- `source/ue4ss/WR_EveryShipIsAWhale/Scripts/main.lua`
- `source/ue4ss/WR_EveryShipIsAWhale/Scripts/config.txt`
- `source/ue4ss/WR_EveryShipIsAWhale/README.txt`
- `stage/ue4ss/WR_EveryShipIsAWhale/Scripts/main.lua`
- `stage/ue4ss/WR_EveryShipIsAWhale/Scripts/config.txt`
- `stage/ue4ss/WR_EveryShipIsAWhale/README.txt`
- `files/ue4ss/WR_EveryShipIsAWhale/Scripts/main.lua`
- `files/ue4ss/WR_EveryShipIsAWhale/Scripts/config.txt`
- `files/ue4ss/WR_EveryShipIsAWhale/README.txt`

## v003 Change

- Changed the repeated Piastre poll to run inside `ExecuteInGameThread`.
- Added a guard for missing `LoopAsync`.
- Changed the armed window timer from `os.clock()` to `os.time()`.
- Updated README, research notes, changelog, root `mod.json`, and `manifest/mod.json`.
- Added a canonical editable `source/ue4ss` copy matching `stage` and `files`.
- Updated Workbench `Copy + Prepare Analysis` handoff patterns for Whale runtime markers.

## Validation

- `manifest/mod.json` parses as JSON.
- Root `mod.json` parses as JSON.
- Root `mod.json` and `manifest/mod.json` match.
- `source`, `stage`, and `files` UE4SS script/readme/config copies match.
- File hashes and sizes in both manifests were recalculated.
- Workbench dashboard `server.js` passes Node syntax check.
- Local Lua syntax checker was not available in this workspace.

## Next In-Game Test

Install target:

`R5/Binaries/Win64/ue4ss/Mods/WR_EveryShipIsAWhale`

Expected startup marker:

`[WR_EveryShipIsAWhale] v003-runtime-game-thread-polling loaded`

Test steps:

1. Start Windrose fresh as host/listen-host.
2. Begin boarding an enemy ship.
3. Press `F9` before completing the crew quota.
4. Finish boarding and record the visible Piastre reward.
5. Check `WR_EveryShipIsAWhale.log` for `ARMED`, `REWARD-DETECTED`, and `grant-success`.
6. Record whether the final Piastre total reflects the configured `10x` multiplier.

Pass criteria:

- The game does not crash during the armed window.
- The mod finds at least one Piastre slot.
- A boarding reward produces `REWARD-DETECTED`.
- The bonus produces `grant-success`.
- The final visible Piastre total increases by the expected bonus.

Known limitation:

Any Piastre increase while armed can trigger the bonus, so avoid trading, looting other currency, or changing Piastre by another route during the armed window.
