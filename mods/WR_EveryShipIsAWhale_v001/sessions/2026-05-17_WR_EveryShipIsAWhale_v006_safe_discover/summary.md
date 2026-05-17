# Every ship is a Whale! v006 Safe Discover

Date: 2026-05-17

## Trigger

`whale cockpit` succeeded in-game. `whale discover` then crashed while the player was driving a ship out to sea.

Latest Whale log showed:

- `v005-dashboard-console-bridge loaded`
- `console-cockpit` completed
- `whale discover` queued
- `==== INVENTORY DISCOVERY BEGIN ====`
- `PlayerController: ...`
- `Pawn: BP_Ship_Frigate_Brethren_C ...`
- crash before any `Pawn.InventoryComponent` line

Crash dump observed:

`R5/Binaries/Win64/ue4ss/crash_2026_05_16_22_46_35.2856916.dmp`

## Fix

- Changed build to `v006-safe-discover`.
- Made `whale discover` safe-shallow by default.
- Skipped direct live Pawn and PlayerState property probes unless `ENABLE_DEEP_DISCOVERY=true`.
- Limited default discovery and arm scans to safer inventory/view/state classes.
- Added per-class `begin` and `end` markers for future scan boundary evidence.

## Next Test

1. Restart Windrose.
2. Confirm `v006-safe-discover loaded`.
3. Run `whale cockpit`.
4. Run `whale discover` while at sea.
5. Confirm no crash and look for `discovery-mode safe-shallow`, `discovery-skip pawn-property-probe`, and class begin/end markers.
6. Only after safe discovery survives, test `whale arm` before boarding reward.
