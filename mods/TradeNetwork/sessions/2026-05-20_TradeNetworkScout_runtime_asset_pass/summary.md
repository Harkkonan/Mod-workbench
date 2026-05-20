# TradeNetworkScout Runtime Asset Pass

Date: 2026-05-20

Reviewer hat: Log Triage / Release Gatekeeper

## Scope

Read-only TradeNetworkScout pass after the vanilla Clay order baseline. This was a discovery session only. No TradeNetwork economy package was built, no stock or price data was edited, and no inventory, save, currency, ship, booth, or UI state was intentionally mutated by the scout.

## Environment

- Runtime helper: `TradeNetworkScout`
- Scout build observed in log: `v003-currency-character-editor-targets`
- Safe mode: `true`
- Install target: UE4SS runtime helper
- Dedicated log inspected: `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\Mods\TradeNetworkScout\Scripts\TradeNetworkScout.log`
- UE4SS log inspected: `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\UE4SS.log`
- Mod control files during the run: `ConsoleEnablerMod : 1`, `TradeNetworkDrownedMerchantVisual : 0`, `TradeNetworkScout : 1`
- Raw logs and crash dumps were not copied into the repo.

## Commands And Markers

- `16:14:48`: scout loaded with `session-start version=v003-currency-character-editor-targets safeMode=true`.
- `16:21:00`: `F5` asset scout started.
- `16:21:02`: `F5` asset scout ended.
- `16:21:27`: `F6` trade object scout started.
- `16:21:30`: `F6` trade object scout ended.
- `16:21:33`: `F7` authority/function scout started.
- `16:21:34`: `F7` authority/function scout ended.
- `16:21:36`: `F8` disabled further scans for the current run.

## Runtime Asset Findings

The F5 pass runtime-confirmed several target classes that were previously cache-only or only statically linked:

- Clay recipe: `/R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01`, class `R5BLRecipeData`.
- Clay trade-outpost item: `/R5BusinessRules/InventoryItems/Consumables/SeaTrade/DA_CID_TradeOutpost_ClayT01`, class `R5BLInventoryItem`.
- Clay loot/output table: `/R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01`, class `R5BLLootParams`.
- Resources trade contact: `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources`, class `R5BLInventoryItem`.
- Resources trade-outpost build recipe: `/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Resources`, class `R5BLRecipeData`.
- Resources items creator: `/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources`, class `R5BLItemsCreatorParams`.
- Piastre item: `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02`, class `R5BLInventoryItem`.
- Guinea item: `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03`, class `R5BLInventoryItem`.
- Piastre buy recipe: `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy`, class `R5BLRecipeData`.
- Guinea buy recipe: `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy`, class `R5BLRecipeData`.
- Resource, Food, and Animals trader building items were already loaded as class `R5BuildingItem`.

Readable top-level fields:

- `R5BLRecipeData` targets exposed `RecipeCost`, `RecipeResult`, `ResultLootTable`, `CraftRequirement`, `RecipeTag`, `UIData`, and `RecipeOverrides`.
- Clay recipe `RecipeCost` count was `1`, `RecipeResult` count was `1`, and `RecipeOverrides` count was `0`.
- Piastre and Guinea buy recipes each showed `RecipeCost` count `1`, `RecipeResult` count `1`, and `RecipeOverrides` count `0`.
- Clay loot table exposed `LootTableType=1` and `LootData` count `1`.
- Resource items creator exposed `RecipesLists` count `1` and `UnlockedByDefault=false`.
- Trader building items exposed optional inventory, default inventory, craft params, items creator params, building cost, and one crafting-comfort entry.

## Trade Object Findings

The F6 pass found the live outpost trade UI/craft route:

- `DA_CraftParams_Outpost` was live as `R5BaseCraftUIParams`.
- Its `BaseRecipeListData`, `CraftInventoriesData`, and `OutputInventoryParams` were readable.
- `OutputInventoryParams` pointed to `/Game/UI/META/Inventory/Params/Production/DA_CraftOutput_IP.DA_CraftOutput_IP`.
- `R5ItemGroupRecipeListVM` live objects were found with `List` count `7`.
- `R5ItemGroupCraftVM` live objects exposed `SelectedRecipePanelVM`, `ItemGroupRecipeListVM`, `CraftReputationVM`, `CraftQueueVM`, and `OutputInventoryVN`.
- `R5CraftQueueVM` live objects were present with `List` count `1`.
- `R5CraftHandlerComponent` live objects were found on resource trader, animals trader, and buy/sell trade actors. The resource trader component exposed `CraftView`, `OutputInventoryView`, `bReplicateUsingRegisteredSubObjectList=false`, and function `DoUpdateCraft`.

Several broad class scans were unavailable, including inventory component/view-model classes, market/vendor component names, recipe component names, and the broad inventory reward/chest rule class names. This is useful as a limitation, not a failure of the run.

## Limitations

- The exact cost item, cost quantity, result item, loot output entry, and recipe-list entries did not expand out of `LocalUnrealParam`/`RemoteUnrealParam` handles.
- Some UI and scenario target assets failed during F5 with `LoadAsset can only be called from within the game thread`. F6 later found `DA_CraftParams_Outpost` live, so this is a game-thread/static-load limitation, not proof those assets are missing.
- F7 did not produce authority details because the broad class enumeration route was unavailable.
- The pass did not test duplicate Piastre stacks, ship inventory edge cases, save/reload, co-op authority, or stock/price edits.

## Crash State

No new crash dump appeared after the `16:21` TradeNetworkScout run. The newest crash dump found during review was `crash_2026_05_20_12_29_19.0217529.dmp`, which predates this scout run and is not treated as TradeNetworkScout evidence.

## Interpretation

This pass promotes the core Clay/outpost/currency target classes from candidate/cache-only evidence to runtime-confirmed class and top-level-field evidence. It still does not unblock an economy build, because the actual editable values are inside struct/array entries that this scout did not expand.

The strongest next technical move is to improve or replace the scout with a narrow struct-entry expansion pass for these already-proven objects. The next gameplay baseline is still duplicate Piastre stack and save/reload behavior, but that should not start until the field reader can tell us exactly which recipe/cost/output fields we are watching.

## Next Step

Keep the economy package blocked. Next testing/development step:

1. Update `TradeNetworkScout` or a one-off read-only inspector to expand `RecipeCost`, `RecipeResult`, `LootData`, `RecipesLists`, and `CraftInventoriesData` entries for the already-confirmed objects.
2. Avoid broad authority class enumeration; use narrow loaded-object/function/property scans around `R5CraftHandlerComponent`, `R5ItemGroupCraftVM`, `R5ItemGroupRecipeListVM`, and the resource trader `CraftView` / `OutputInventoryView`.
3. After exact cost/output fields are readable, run a duplicate-Piastre-stack baseline and save/reload baseline without changing stock or prices.
