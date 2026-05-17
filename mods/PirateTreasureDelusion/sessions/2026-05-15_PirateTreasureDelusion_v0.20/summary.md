# Pirate Treasure Delusion v0.20 Test Session

Date: 2026-05-15

Build: `v0.20-head-trigger-candidate-scout`

Install target: UE4SS runtime mod, client-local test.

## Goal

Prove whether one chosen worn head item produces a stable readable runtime signal before adding automatic tooltip gating.

## Expected Test Flow

1. Start Windrose fresh.
2. Press `F5` before equipping the chosen head item.
3. Equip the chosen head item.
4. Press `F5` again.
5. Open inventory/equipment and press `F6` once.
6. Hover Piastre or Guinea and press `F4`.
7. Use Workbench `Copy log and prepare for analysis`.

## Expected Evidence

- `head-trigger-candidate` lines from F5 or F6.
- Before/after difference for the chosen head item.
- F6 custom slot widget evidence, especially `WBP_InventorySlot_Default_C`, `WBP_InventorySlot_Base_C`, or `WBP_VirtualSlot_C`.
- F4 tooltip paint still works for Piastre/Guinea while the item is worn.

## Result

Pending in-game test.
