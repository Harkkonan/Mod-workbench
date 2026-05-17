# Pirate Treasure Delusion v0.17 Test Session

Build: `v0.17-head-equipment-ui-scout`

Goal:
Find a stable Windrose head-slot equipment signal for a future pirate-themed head item. This build does not search for an existing eyepatch asset.

Expected test:

1. Install v0.17 and restart Windrose.
2. Load the world.
3. Press F5 before equipping the chosen head item.
4. Equip the chosen head item.
5. Press F5 again.
6. Use the Workbench `Copy log and prepare for analysis` button.

What to look for:

- `focused-equipment-scout start`
- `focused-value ... HeadSlot`
- `focused-value ... HeadItem`
- `equipment ui/viewmodel scout begin`
- `BP_InventoryEquipmentManager_SC_C`
- `WBP_PlayerEquipment_Panel_C`
- `R5DefaultInventoryVM`
- `PlayerEquipmentWidget`

Safety:
This build is still read-only for equipment. It does not mutate inventory, equipment, saves, stack sizes, or status effects.
