# Pirate Treasure Delusion v0.26 Gameplay Test

Date: 2026-05-15

Mod or tool under test: PirateTreasureDelusion

Build: `v0.26-f6-equipment-index-window`

Session type: gameplay test session

Confidence before test: `candidate`

## Environment

Game/test date: 2026-05-15

Mode: local client, mode unverified

Screen tested: Character > Inventory, with armor, accessories, ammo, action slots, and backpack visible.

## Expected Result

Pressing `F6` should run a bounded read-only equipment UI scout and print `equipment-widget-global` lines for the likely equipment index window `37-50`.

The scan should not read widget text, mutate inventory, change save data, or freeze the game.

## Observed Result

`v0.26-f6-equipment-index-window` loaded correctly.

`F6` completed and printed:

```text
equipment panel widget-tree scout begin panels=3
WBP_InventorySlot_Default_C class_total=56
WBP_InventorySlot_Base_C class_total=95
WBP_VirtualSlot_C class_total=4
WBP_Inventory_Item_C class_total=116
equipment panel widget-tree scout end panel_reports=3 global_reports=57
```

The useful default slot window included indices `37-44`, with index `41` now visible. Based on the screenshot and visible slot layout, index `41` remains the strongest candidate for the helmet/head armor slot.

No crash marker was observed in the copied handoff.

## Handoff Coverage

Expected version marker present: yes

Expected start/end marker present: yes

Workbench handoff captured the important lines: yes

## Evidence Files

Copied log:

```text
Original copied log path from old workspace: UE4SS.log
```

Prepared handoff:

```text
Original prepared handoff path from old workspace: _analysis/WindroseModWorkbench/latest-log-handoff.md
```

## Result

Result: pass for read-only UI scout.

Confidence after test: `runtime-confirmed` for the UI widget index discovery, but the mod remains `candidate` overall because the final head-slot trigger is not implemented.

Decision: continue. Next pass should use the index evidence to narrow or verify the candidate head slot without broad property probing.


