# Pirate Treasure Delusion v0.16 Test Session

Build: `v0.16-focused-equipment-slot-scout`

Goal:
Find the Windrose runtime path for an eyepatch or other head-slot item so the Pirate Treasure Delusion can later be enabled by worn equipment instead of only a hotkey.

Expected test:

1. Install v0.16 and restart Windrose.
2. Load the world.
3. Press F5 before equipping the eyepatch/head item.
4. Equip the eyepatch/head item.
5. Press F5 again.
6. Open inventory, hover Piastre or Guinea, and press F4 if tooltip paint still needs checking.
7. Use the Workbench `Copy log and prepare for analysis` button.

What to look for:

- `focused-equipment-scout start`
- `focused-equipment source=...`
- `equipment-array [EquipmentSlotsView] count=...`
- `equipment-entry ... [EquipmentSlotsView] ...`
- `equipment-value ... HeadSlot`, `HeadItem`, `Slot`, `Item`, or eyepatch-like names

Safety:
This build is still read-only for equipment. It does not mutate inventory, equipment, saves, stack sizes, or status effects.
