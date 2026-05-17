# Pirate Treasure Delusion v0.18 Session

Build: `v0.18-split-equipment-ui-scout`

## Purpose

Split the v0.17 equipment research into separate hotkey tests so the next log is easier to read.

## Hotkeys

- `F4`: Piastre/Guinea tooltip full-stack display painter.
- `F5`: focused local player equipment and head-slot scout.
- `F6`: inventory/equipment UI view-model scout. Open the inventory/equipment screen before pressing it.
- `F7`: backup equipment/status class and function hunt.

## Test Plan

1. Install v0.18 and restart Windrose.
2. Press `F5` before equipping the chosen head item.
3. Equip the chosen head item and press `F5` again.
4. Open the inventory/equipment screen and press `F6` once.
5. Use `Copy log and prepare for analysis` in the Workbench.

## Expected Log Markers

- `v0.18-split-equipment-ui-scout`
- `focused equipment scout`
- `equipment ui/viewmodel scout`
- `equipment_ui_key=F6`
- `equipment_class_key=F7`
