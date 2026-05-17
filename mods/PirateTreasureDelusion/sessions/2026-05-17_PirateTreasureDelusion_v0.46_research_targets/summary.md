# Pirate Treasure Delusion v0.46 Research Targets

Date: 2026-05-16 local / 2026-05-17 UTC

## Reason

Use the Workbench Asset Research Request tool the same way TradeNetwork did:
gather local static asset evidence, promote only conclusions into durable PTD
docs/code, and strengthen the in-game testing surface without copying game
assets.

## Research Dossier

Local-only dossier:

```text
_analysis/WindroseAssetLibrary/requests/20260517-035004-Pirate_Treasure_Delusion_tooltip_equipment_status_research.md
```

Useful promoted conclusions:

```text
WBP_Tooltip_Item_C
/Game/UI/META/Inventory/WBP_Tooltip_Item
txt_ItemName
txt_Amount
WBP_Currency_Item_C
/Game/UI/META/Inventory/WBP_Currency_Item
ST_Inventory_Item_Data Amount / ItemName fields
WBP_PlayerEquipment_Panel_C
WBP_InventorySlot_Default_C
WBP_InventorySlot_Base_C
WBP_VirtualSlot_C
WBP_Inventory_Item_C
WBP_CharacterStats_ScreenBig_C
WBP_CharacterBuff_C
WBP_CharacterBuffDescription_C
ST_CharacterBuff
```

## Change

`v0.46-research-targets`:

- aligns F4 focus/paint filters with `WBP_Tooltip_Item`, `WBP_Currency_Item`,
  `txt_ItemName`, and `txt_Amount`;
- adds `ptd research`, with aliases `ptd targets` and `ptd evidence`;
- emits `console-research` lines during `ptd research` and `ptd handoff`;
- preserves the v0.45 dashboard bridge and adds `research` to the safe
  non-action bridge allowlist.

## Next Smoke Test

Install `v0.46-research-targets`, restart Windrose, then run:

```text
ptd cockpit
ptd research
ptd session research_targets
hover Piastre or Guinea
ptd paint
ptd cockpit
ptd handoff
```

Pass if `ptd research` prints the WBP tooltip targets, `ptd paint` still stays
UI-only, and the copied log includes `console-research`, `target-tooltip-root`,
and `display-paint` evidence without crashes.
