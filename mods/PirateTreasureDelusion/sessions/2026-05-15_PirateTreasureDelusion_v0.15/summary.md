# Pirate Treasure Delusion v0.15 Test Session

Date: 2026-05-15

Status: pending

## Expected Behavior

- `F4` still paints only the live Piastre/Guinea expanded tooltip amount.
- `F5` logs before/after equipment/head-slot/status snapshots.
- `F6` logs broader equipment/effect class and function names only if needed.
- Inventory icon counts remain unchanged.

## Test Steps

1. Install v0.15.
2. Restart Windrose.
3. Press `F5` before equipping the eyepatch or chosen head item.
4. Equip the eyepatch/head item.
5. Press `F5` again.
6. Update `UE4SS.log` and compare `equipment/status scout` blocks.

## Result

Pending user test.

## Known Risks

- The exact head-slot/equipment runtime object is not proven yet.
- This build should not be treated as a finished public release until the F5 evidence is reviewed.
