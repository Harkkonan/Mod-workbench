# Currency And Character Editor Targets

Date: 2026-05-17

Source research:

- `_analysis/windrose-character-editor-tool-analysis-2026-05-16.md`
- `_analysis/windrose-currency-target-catalog-2026-05-16.md`

This note folds the `[Research] Currency And Character Editor Targets` findings into TradeNetwork. It is a target and safety map, not a save-edit plan.

## TradeNetwork Consequences

TradeNetwork changes vendor/trade availability, prices, and quantities. Currency research matters because prices may be represented as normal inventory items, recipe costs, wallet values, or trade UI view-model values.

Confirmed from Character Editor research:

- Piastre and Guinea appear as standard inventory stack items in a real structured save dump.
- Currency slots use `item.itemParams` for the item reference and integer `count` for quantity.
- Currency can exist in more than one place, including player inventory and ship inventory.
- There is no proven single canonical wallet slot.
- The Character Editor validates asset paths and blocks dangerous writes such as equipment stacks above `1`.

TradeNetwork rule:

- Do not assume prices consume a wallet value until runtime/static evidence proves it.
- Do not normalize, merge, top up, or edit currency stacks.
- Do not use save mutation as a release route for TradeNetwork.
- Treat Character Editor output as private mapping evidence only.

## Confirmed Currency Item Targets

```text
piastreItem:
/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02

guineaItem:
/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03.DA_DID_Misc_CoinGuinea_T03
```

Save-facing surfaces:

```text
character.inventory.modules[].slots[]
ships[].inventory.modules[].slots[]
slotItemPath: item.itemParams
slotQuantity: count
```

TradeNetwork interpretation:

- These are cost/currency comparison targets for vendor and trade UI research.
- They are not proof that Trade Outpost purchases use direct slot mutation.
- They are not build-approved override targets until readable fields and authority behavior are known.

## Economy Recipe Leads

Observed as recipe/data references in Character Editor research:

```text
/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy.DA_RD_Piastre_Buy
/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy.DA_RD_Guinea_Buy
```

TradeNetwork use:

- Add these to `TradeNetworkScout` target assets.
- Compare them against the Trade Outpost recipe candidates under `/R5BusinessRules/Recipes/Economy/HandymanNew/`.
- Look for fields that reveal cost item, output item, quantity, stack count, source inventory group, output inventory group, or authority validation.

## Runtime Authority Vocabulary

The currency catalog points at reward and inventory rule names that are useful for class/function scouting:

```text
R5BLInventory_ApplyRewardFromLootTableRule
R5BLInventory_AddItemsRule
R5BLChest_AddPersonalRewardRule
R5BLChest_AddSharedRewardRule
```

TradeNetworkScout v003 now includes these names plus:

```text
itemParams
module
slot
stack
count
coin
piastre
guinea
reward
loot
chest
rule
event
```

## Character Editor Safety Rules

Promote these to TradeNetwork release gates:

- Back up `%LOCALAPPDATA%\R5\Saved\SaveProfiles` before any local save mapping.
- Disable Steam Cloud before save tests.
- Use a throwaway local character for any `9999` stack proof.
- Keep raw dumps, save paths, screenshots, and private IDs out of tracked docs.
- Refuse unknown `itemParams` paths.
- Block equipment item counts above `1`.
- Preserve unknown fields, bags, modules, slots, item levels, item data, ship inventory structure, recipes, discoveries, quests, and progression.
- Validate reload behavior after every save-facing test.

## Strengthened Test Gate

Before TradeNetwork ships any economy package, prove:

```text
priceCurrencyItem:
priceQuantityField:
costSourceInventoryGroup:
outputInventoryGroup:
piastreOrGuineaUsed:
walletOrInventorySlotUsed:
hostServerAuthorityEvidence:
saveReloadEvidence:
uninstallEvidence:
duplicateCurrencyStackBehavior:
shipInventoryUnaffected:
```

Stop if:

- the game clamps or repairs a currency count;
- purchase validation is server/host-authoritative in an unhandled way;
- a proof touches ship inventory unexpectedly;
- a raw save dump would need to be committed to explain the result;
- Steam Cloud conflict, character select loop, or crash dump appears.
