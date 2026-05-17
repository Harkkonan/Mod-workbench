# Every ship is a Whale! v007 No Static Lookup

Date: 2026-05-17

## Trigger

`whale cockpit` succeeded. `whale discover` with v006 safe-shallow discovery progressed through:

- `discovery-mode safe-shallow`
- `discovery-skip pawn-property-probe`
- `discovery-skip playerstate-property-probe`
- `discovery-class begin/end` for `R5BLInventoryView`
- `R5DefaultInventoryVM`
- `R5PlayerState`
- `R5GameState`

It then crashed immediately after:

`StaticFindObject piastre: R5BLInventoryItem /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02`

Crash dump observed:

`R5/Binaries/Win64/ue4ss/crash_2026_05_16_23_27_32.0164341.dmp`

## Fix

- Changed build to `v007-no-static-lookup`.
- Added `ENABLE_STATIC_PIASTRE_LOOKUP=false`.
- Skipped StaticFindObject Piastre lookup during `whale discover` and `find_piastre_slots` unless explicitly enabled.
- Kept begin/end markers around static lookup for future isolated tests.

## Next Test

1. Restart Windrose.
2. Confirm `v007-no-static-lookup loaded`.
3. Run `whale cockpit`.
4. Run `whale discover` while standing on the boat.
5. Confirm no crash and look for `static-piastre-lookup skipped reason=disabled-after-live-crash`.
