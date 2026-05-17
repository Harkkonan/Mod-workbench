# Every ship is a Whale! v009 Character Editor Currency Map

Date: 2026-05-17

## Trigger

The Agent Edit project exported Character Editor data that included Piastre and Guinea inventory rows, catalog entries, and raw save shape evidence.

Confirmed Piastre evidence:

- Player default inventory: module `Inventory.Module.Default`, slot `0`, count `2536`
- Player action module: module `Inventory.Module.Action`, slot `7`, count `2537`
- Ship inventory: module `Inventory.Module.Default`, slot `42`, count `34`
- Item key: `DA_DID_Misc_CoinPiastre_T02`
- Slug: `did_misc_coinpiastre_t02`
- Item tag: `ItemData.Misc.CoinPiastre.T02`
- Asset path: `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02`
- Save shape: `inventory.modules[].slots[].count` with nested `item.itemParams`

## Fix

- Added `v009-character-editor-currency-map`.
- Added exact Piastre and Guinea target constants from the Character Editor export.
- Updated runtime Piastre detection to recognize exact key/slug/tag/path/icon identifiers.
- Added lowercase count fields such as `count` and nested item paths such as `item.itemParams`.
- Strengthened slot scoring so player default inventory outranks player action-module and ship/chest Piastre copies.

## Next Test

1. Restart Windrose with v009 installed.
2. Run `whale cockpit` and confirm `v009-character-editor-currency-map`.
3. Run `whale discover`.
4. Look for `currency-target`, `piastre-slot`, `piastre-slot-nested`, and `piastre-tracking` lines.
5. Only run `whale arm` after `piastre-tracking` points at a believable player/default Piastre count.

## Gameplay Test Result

Captured from the prepared UE4SS handoff at `2026-05-17T08:58:13Z`.

- v009 loaded correctly at `01:53:39`.
- `whale cockpit` confirmed build `v009-character-editor-currency-map`.
- `whale discover` completed the safe-shallow path without a crash.
- The crash-prone paths stayed disabled: pawn property probing was skipped while piloting/safe-shallow, player-state property probing was skipped, and static Piastre lookup was skipped.
- Character Editor currency targets were loaded and logged for Piastre and Guinea.
- No writable Piastre slot was found: `piastre-slots-found: 0`.

Interpretation: v009 is stable enough for the next scout step, but the live Piastre stack is not exposed through the shallow inventory/view-model arrays that were scanned in this pass. The next useful test is `whale ui` with the inventory/currency UI open, then another handoff.

## UI Scout Test Result

Captured from the prepared UE4SS handoff at `2026-05-17T09:03:39Z`.

- `whale ui` completed without a crash.
- The TextBlock scan reported `701` scanned widgets, `507` matches, and `40` capped reports.
- The current v009 path filter is too broad because `inventory` and `amount` match many unrelated item/action/craft amount widgets.
- Useful candidate amounts appeared:
  - `2,537` under `WBP_InventorySlot_ActionRing_C ... txt_ItemAmount`
  - `2,537` under `WBP_InventorySlot_Action_C ... txt_ItemAmount`
  - `1,268` under `WBP_SplitItemsPopup_C.txt_Amount` and `WBP_VirtualSlot_C ... txt_ItemAmount`
- The `2,537` value matches the Character Editor Piastre action-module stack count from the Agent Edit export, so the UI is seeing at least one likely Piastre-adjacent amount.
- The scout did not yet prove item identity for that amount; no safe mutation target is available.

Interpretation: the next build should make UI scouting narrower and report item identity around amount widgets, especially sibling tooltip/item-name/icon data for `WBP_InventorySlot_ActionRing_C`, `WBP_InventorySlot_Action_C`, `WBP_VirtualSlot_C`, and `WBP_Tooltip_Item_C`. Do not run `whale arm` from this result alone.
