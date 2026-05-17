# Pirate Treasure Delusion v0.19 Session

Build: `v0.19-equipment-panel-widget-tree-scout`

## Purpose

Focus F6 on the equipment panel widget tree after v0.18 proved the live `WBP_PlayerEquipment_Panel_C` objects exist while the inventory/equipment screen is open.

## Hotkeys

- `F4`: Piastre/Guinea tooltip full-stack display painter.
- `F5`: focused local player equipment and head-slot scout.
- `F6`: equipment panel widget-tree scout.
- `F7`: backup equipment/status class and function hunt.

## Test Plan

1. Install v0.19 and restart Windrose.
2. Equip the chosen helmet/head item.
3. Open the inventory/equipment screen.
4. Press `F6` once.
5. Use `Copy log and prepare for analysis` in the Workbench.

## Expected Log Markers

- `v0.19-equipment-panel-widget-tree-scout`
- `equipment panel widget-tree scout`
- `equipment-panel`
- `equipment-panel-widget`
- `equipment-panel-text`
- `WBP_PlayerEquipment_Panel_C`
