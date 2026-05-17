# Every ship is a Whale! v004 Runtime Prep

Date: 2026-05-16

## Mod

- ID: `WR_EveryShipIsAWhale_v001`
- Display name: `Every ship is a Whale!`
- Version: `0.2.2`
- Workbench build: `v004-runtime-inventory-scan-hardening`
- Type: `ue4ss-lua`
- Release channel: `lab`
- Confidence: `candidate`

## Purpose

Prepare the runtime Piastre multiplier for the next host/listen-host boarding test after cleaning up the obsolete cooked-pak path.

The active build now watches one selected Piastre slot while the `F9` window is armed, then writes the bonus to that same slot after the game's own boarding reward lands.

## Cleanup

- Removed old cooked-pak build script from the active mod folder.
- Removed old cooked-pak source spec from the active mod folder.
- Removed old `stage/R5` cooked asset override tree.
- Removed old `files/pak` package folder.
- Preserved the pak-era evidence in historical notes and the 2026-05-15 session summary.

## v004 Runtime Changes

- Kept repeated polling on the game thread.
- Kept wall-clock armed-window timing.
- Added reflected UObject text matching for Piastre references.
- Added duplicate-slot filtering.
- Added player-looking slot scoring and `piastre-tracking` logging.
- Changed live reward detection to track one selected Piastre slot instead of summing all matching slots.
- Added `MAX_SCAN_ITEMS=250` for bounded array scanning.
- Updated Workbench `Copy + Prepare Analysis` handoff markers for v004.

## Validation

- `manifest/mod.json` parses as JSON.
- Root `mod.json` parses as JSON.
- Root `mod.json` and `manifest/mod.json` match.
- `source`, `stage`, and `files` UE4SS script/readme/config copies match.
- Stale `stage/R5`, `files/pak`, pak build script, and pak source spec are absent.
- File hashes and sizes in both manifests were recalculated.
- Workbench dashboard `server.js` passes Node syntax check.
- Local Lua syntax checker was not available in this workspace.

## Next In-Game Test

Install target:

`R5/Binaries/Win64/ue4ss/Mods/WR_EveryShipIsAWhale`

Expected startup marker:

`[WR_EveryShipIsAWhale] v004-runtime-inventory-scan-hardening loaded`

Test steps:

1. Start Windrose fresh as host/listen-host.
2. Begin boarding an enemy ship.
3. Press `F9` before completing the crew quota.
4. Confirm the log shows `ARMED` and a `piastre-tracking` source.
5. Finish boarding and record the visible Piastre reward.
6. Check `WR_EveryShipIsAWhale.log` for `REWARD-DETECTED` and `grant-success`.
7. Record whether the final Piastre total reflects the configured `10x` multiplier.

Pass criteria:

- The game does not crash during the armed window.
- The mod finds at least one Piastre slot.
- The chosen `piastre-tracking` owner/source looks player/local/account-related, not ship/chest-related.
- A boarding reward produces `REWARD-DETECTED`.
- The bonus produces `grant-success`.
- The final visible Piastre total increases by the expected bonus.

Known limitation:

Any Piastre increase while armed can trigger the bonus, so avoid trading, looting other currency, or changing Piastre by another route during the armed window.
