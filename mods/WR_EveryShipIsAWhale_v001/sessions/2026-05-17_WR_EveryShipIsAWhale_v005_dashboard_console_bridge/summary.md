# Every ship is a Whale! v005 Dashboard Console Bridge

Date: 2026-05-17

## Package

- ID: `WR_EveryShipIsAWhale_v001`
- Display name: `Every ship is a Whale!`
- Version: `0.2.3`
- Workbench build: `v005-dashboard-console-bridge`
- Type: `ue4ss-lua`

## Changes

- Added the `whale` in-game console command.
- Added file-backed dashboard bridge support using `dashboard-command.txt` and `dashboard-command-ack.txt`.
- Added test commands: `whale cockpit`, `whale status`, `whale discover`, `whale arm`, `whale disarm`, `whale route`, `whale handoff`, `whale session`, and `whale mark`.
- Added F10 status logging.
- Updated the Workbench dashboard bridge to route `whale ...` commands to `WR_EveryShipIsAWhale` and `ptd ...` commands to `PirateTreasureDelusion`.
- Updated log handoff markers for Whale console and dashboard bridge evidence.

## Test Route

1. Start Windrose fresh as host/listen-host.
2. Confirm `v005-dashboard-console-bridge loaded`.
3. In the Workbench bridge, send `whale cockpit`.
4. Send `whale discover` and confirm `piastre-slot` plus `piastre-tracking` lines.
5. Start boarding an enemy ship.
6. Send `whale arm` before the crew quota completes, or press F9.
7. Send `whale mark before_reward`.
8. Finish boarding.
9. Send `whale status`, then `whale handoff`.
10. Copy the UE4SS log and prepare analysis.

## Expected Markers

- `console-interface registered command=whale`
- `dashboard-bridge watching`
- `dashboard-bridge command-received`
- `dashboard-bridge command-ack`
- `console-cockpit`
- `console-status`
- `console-mark`
- `console-handoff`
- `piastre-tracking`
- `ARMED`
- `REWARD-DETECTED`
- `grant-success`

## Status

Prepared for in-game testing.
