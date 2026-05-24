# TradeNetwork Asset/Name Relationship Targets

Use this file to record compact relationship records for vendor, shop, resource, animal product, food, price, and quantity targets. Store conclusions, paths, confidence, and evidence. Do not copy extracted asset contents here.

This is a discovery-only note until at least one exact vendor asset, vendor stock list, price/trade-value source, and authority finding are recorded. Do not use candidate names from this file to build staged files.

## Search Terms

Initial Asset Library search terms:

- vendor
- shop
- trade
- price
- cost
- stock
- inventory
- resource
- food
- meat
- hide
- leather
- animal
- product
- recipe
- item data
- currency
- wallet
- coin
- piastre
- guinea
- itemparams
- count
- buy
- sell
- market
- contract
- permit
- delivery
- timer
- restock
- package
- crate
- container
- unlock
- boss
- flag
- localization
- building

## Workbench Research Request - 2026-05-17

```text
requestDossier: _analysis/WindroseAssetLibrary/requests/20260517-031620-TradeNetwork_vendor_markets.md
requestJson: _analysis/WindroseAssetLibrary/requests/20260517-031620-TradeNetwork_vendor_markets.json
result: dossier created; no static FModel matches because the configured local FModel evidence root was missing
missingRoot: C:\Users\Brian\OneDrive\Documents\Mod workbench\FModel\Output\Exports\R5
nextAction: superseded by corrected request after the ignored Workbench setting was pointed at the private local evidence export root
```

Corrected Asset Library search:

```text
localEvidenceFModelRoot: C:\Users\Brian\OneDrive\Documents\New project\FModel\Output\Exports\R5
requestDossier: _analysis/WindroseAssetLibrary/requests/20260517-034424-TradeNetwork_vendor_markets.md
requestJson: _analysis/WindroseAssetLibrary/requests/20260517-034424-TradeNetwork_vendor_markets.json
refinedRouteDossier: _analysis/WindroseAssetLibrary/requests/20260517-035745-TradeNetwork_outpost_trader_route.md
refinedRouteJson: _analysis/WindroseAssetLibrary/requests/20260517-035745-TradeNetwork_outpost_trader_route.json
result: dossier created with static matches
usefulTermHits: TradeOutpost=6, TradeContact=1, ClayT01=1, CraftTrade=1, DA_CraftParams_Trade=1, R5BLLootParams=25, contract=1, unlock=32, vendor=52
refinedUsefulTermHits: TradeOutpost=6, Trader_Resources=5, Trader_Food=5, Trader_Animals=9, DA_CraftParams_Outpost=3, BP_HFSM_Trade_Outpost=3, WBP_CraftTrade_Outpost=4, RecipeOutpostProgression=3, RecipeLootUnlock=3, ClayT01=1, TradeContract=2
noisyTermWarning: package, stock, and recipe are broad content terms against Unreal JSON metadata; use exact asset-name fragments for follow-up searches
```

## Candidate Record Template

```text
visibleName:
topic:
searchTerms:
cookedAssetPaths:
assetPrefix:
baseAssetName:
descriptor:
variant:
suffix:
assetClasses:
runtimeClasses:
runtimeObjectPaths:
uiWidgetPaths:
dataTables:
rowNames:
lootRecipeEquipmentSpawnerPoiLinks:
companionClasses:
evidenceSources:
confidence:
lastVerified:
notes:
```

## Discovery Pass 1 Required Records

Record one complete chain before building anything:

```text
vendorAsset:
vendorAssetClass:
vendorStockList:
stockRowsOrEntries:
itemPriceOrTradeValueSource:
priceFieldsOrRows:
priceCurrencyItem:
priceQuantityField:
costSourceInventoryGroup:
outputInventoryGroup:
piastreOrGuineaUsed:
walletOrInventorySlotUsed:
duplicateCurrencyStackBehavior:
shipInventoryUnaffected:
hostServerAuthorityEvidence:
marketOrContractRoute:
permitOrUnlockGate:
deliveryOrRestockFields:
replacementRowCandidate:
containerOrPackageOutput:
baselinePurchaseTarget:
firstActualBuildTarget:
confidence:
nextAction:
```

Current evidence matrix:

```text
mods/TradeNetwork/notes/tradeoutpost-evidence-matrix.md
```

Use that matrix for row-by-row Trade Outpost evidence status. Keep this file focused on relationship records and unresolved target identities.

## Discovery Pass 1 Findings - 2026-05-16

```text
vendorAsset: strongest current route is Trade Outpost/resource trader; generic merchant remains comparison evidence only
vendorAssetClass: R5BuildingItem and BlueprintGeneratedClass linked for trader building path
vendorStockList: candidate chain: /Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Resources, /R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources, /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources, /R5BusinessRules/Recipes/Economy/HandymanNew/*, and /R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01
stockRowsOrEntries: candidate clay entries include /R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01, _02, _05, and _10 from ObjectInspectorAssetsCache; candidate output/quantity table /R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01 from prior R5BLLootParams runtime evidence
defaultSaleBaseline: project-owner note on 2026-05-20 says merchants already sell Clay by default; confirm in a controlled session and use Clay as a vanilla purchase-mechanics comparator, not as proof of added stock
defaultClayPurchaseObserved: project-owner observed a Clay purchase consuming Piastre during the 2026-05-20 v005 Resources visual session; treat as player-observed baseline evidence only until before/after stacks and authority are recorded
orderFlowObserved: user-provided screenshot on 2026-05-20 shows Merchant: Natural Resources with Available orders, Order size buttons, Price, Delivery time, Another order in progress, Current state, En Route to Collect Cargo, Cancel, and Take all UI surfaces
delayedCargoModel: user observed Clay arrives later in the trader UI and must be taken from the merchant after the timer completes; not an instant inventory grant
boxOutputObserved: user observed Clay arrives in boxes; each opened Clay box gives 50 Clay, displayed as 40 plus 10 when opened; ordering 10 boxes gives 50 per opened box
itemPriceOrTradeValueSource: /R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01
priceFieldsOrRows: unresolved; individual recipe JSON export was not present in the current FModel export set
priceCurrencyItem: unresolved; compare against Piastre, Guinea, wallet-like components, and recipe cost fields
priceQuantityField: unresolved; Character Editor research confirms save-facing stacks use count, but purchase recipe/view-model fields are not proven
costSourceInventoryGroup: unresolved; DA_CraftParams_Outpost reports SourceInventoriesGroup=3, but exact transaction source still needs purchase proof
outputInventoryGroup: unresolved; DA_CraftParams_Outpost reports OutputInventoriesGroup=2, but exact output write path still needs purchase proof
piastreOrGuineaUsed: unresolved; confirmed item targets are /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02 and /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03
walletOrInventorySlotUsed: unresolved; do not assume a single wallet because save research shows currency can be normal inventory stacks in character and ship inventory modules
duplicateCurrencyStackBehavior: unresolved; first proof must observe whether the game consumes one matching stack, multiple stacks, or a wallet/view-model value
shipInventoryUnaffected: player-observed yes for the 2026-05-20 Clay baseline; still needs repeated proof with exact stack counts and save/reload evidence
outputOrQuantitySource: /R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01, class R5BLLootParams from prior runtime scout evidence
hostServerAuthorityEvidence: unresolved; static exports identify trade UI and recipe/list view classes but do not prove purchase validation authority
marketOrContractRoute: strongest current static route is Trade Outpost/resource trader via BP_HFSM_Trade_Outpost, WBP_CraftTrade_Outpost_Screen, DA_CraftParams_Outpost, and DA_BI_Employee_Trader_Resources/Food/Animals
permitOrUnlockGate: linked unlock/progression sources are SC_RecipeOutpostProgression_Giver and SC_RecipeLootUnlock_Researcher; exact gate fields still unresolved
deliveryOrRestockFields: unresolved; delivery timer or restock timing may be separate from item/price rows
replacementRowCandidate: unresolved; first build should replace one existing trade/contract row rather than adding a new row until save/remove behavior is proven
containerOrPackageOutput: unresolved; if a sold item is a package/container, record both the sold container and the opened output/quantity
baselinePurchaseTarget: Clay 01 default trade-outpost purchase candidate, /R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01 with item /R5BusinessRules/InventoryItems/Consumables/SeaTrade/DA_CID_TradeOutpost_ClayT01
firstActualBuildTarget: unresolved; choose after the Clay baseline proves cost fields, output fields, stack behavior, ship inventory behavior, and authority
confidence: runtime-confirmed for core R5BusinessRules target classes and top-level fields after the 2026-05-20 TradeNetworkScout pass; linked for outpost UI/building/progression assets; candidate/unresolved for exact struct entry values, duplicate-stack behavior, save/reload, and authority
nextAction: test TradeNetworkScout v006 console-only progression comparison first, then use its exact-field expansion for R5BLRecipeData RecipeCost/RecipeResult, R5BLLootParams LootData, R5BLItemsCreatorParams RecipesLists, and R5BaseCraftUIParams CraftInventoriesData before duplicate-stack/save-reload/authority testing or any build work
```

## Default Clay Purchase Baseline - 2026-05-20

Evidence label: `local-confirmed` for the marker sequence and project-owner observations. The helper does not log exact inventory quantities.

Project-owner note: merchants already sell Clay by default. Use this as the next economy test after the v005 visual helper, because it lets TradeNetwork observe the vanilla transaction path without changing stock.

Record:

```text
visibleSurface:
visibleClayListingName:
visibleClayQuantity:
visibleClayPrice:
orderSizeOptions:
deliveryTimer:
currentStatePanel:
arrivalPickupSurface:
boxItemName:
boxesPerOrderSize:
openedBoxOutput:
openedBoxStackSplit:
priceConsumesPiastre:
priceConsumesGuinea:
priceConsumesOtherDidItem:
priceConsumesWalletLikeValue:
recipeCostFieldObserved:
characterCurrencyStacksBeforeAfter:
duplicateStackConsumptionBehavior:
shipInventoryBeforeAfter:
purchaseAuthorityEvidence:
saveReloadResult:
notes:
```

Current partial result:

```text
sessionSummary: mods/TradeNetwork/sessions/2026-05-20_TradeNetwork_clay_order_baseline/summary.md
priceConsumesPiastre: player-observed yes; 2026-05-20 Clay baseline says Piastre was consumed from character inventory
deliveryTimer: 70 minutes by project-owner observation; user screenshot/markers showed timer/current-state flow
orderSizeOptions: screenshot shows x1, x2, x5, x10 order buttons
arrivalPickupSurface: 2026-05-20 Clay baseline completed cargo pickup from the trader UI after the timer
openedBoxOutput: user observed one Clay box opens into 50 Clay
openedBoxStackSplit: earlier user observation says 50 Clay appears as 40 plus 10, likely revealing a stack cap; this helper did not log quantities
characterCurrencyStacksBeforeAfter: player-observed character inventory consumed; exact stack counts not logged by TradeNetworkDrownedMerchantVisual
duplicateStackConsumptionBehavior: unresolved
shipInventoryBeforeAfter: player-observed ship inventory not consumed; exact stack counts not logged
purchaseAuthorityEvidence: unresolved
saveReloadResult: unresolved
```

Runtime scout evidence target:

```text
scoutName: TradeNetworkScout
scoutVersion: v006-console-only-progression-scout
scoutPath: source/ue4ss/TradeNetworkScout
logMarker: [TradeNetworkScout]
consoleCommand: tns
progressionCommand: tns progress
assetScanCommand: tns assets
tradeObjectScanCommand: tns objects
exactFieldCommand: tns exact
disableScansCommand: tns disable
dedicatedLog: Scripts/TradeNetworkScout.log
expectedEvidence: class names, readable price/cost/stock/output fields, loaded trade object names, read-only progression/unlock snapshots, exact RecipeCost/RecipeResult/LootData/RecipesLists/CraftInventoriesData entries where UE4SS can safely expand them
expectedEvidenceExtra: Piastre/Guinea item and recipe references, itemParams/count slot vocabulary, source/output inventory groups, market/contract/permit route, delivery timer/restock fields, unlock/boss/flag fields, live merchant recipe-list visibility, package/container/opened-output links, localization/building-name references
expectedMarkers: session-start, loaded, runtime-hotkeys disabled, hotkeys=removed, console-interface registered, console-event, begin progression-scout, end progression-scout, progression-target, progression-prop, progression-array, progression-array-entry, begin asset-scout, end asset-scout, begin trade-object-scout, end trade-object-scout, begin exact-field-scout, end exact-field-scout, exact-target, exact-prop, exact-array, exact-array-entry, field-probe, CoinPiastre, CoinGuinea, itemParams, count, warning, skip, disabled scans
safetyDefaults: safe mode on, scan caps reduced, no startup scan, no gameplay mutation, no runtime hotkeys, tns disable disables further scans
status: first runtime pass recorded 2026-05-20 with v003; target classes and top-level fields confirmed, exact struct entries and authority unresolved. v006 source is prepared for the next console-only progression comparison and exact-field pass but not runtime-tested yet
```

## Runtime Scout Pass - 2026-05-20

Evidence label: `local-confirmed` for the installed helper load, hotkey marker sequence, target classes, top-level reflected fields, and no-new-crash result. Raw logs were inspected from the local game folder and not copied into the repo.

Session summary:

```text
sessionSummary: mods/TradeNetwork/sessions/2026-05-20_TradeNetworkScout_runtime_asset_pass/summary.md
scoutVersion: v003-currency-character-editor-targets
modControl: ConsoleEnablerMod=1, TradeNetworkDrownedMerchantVisual=0, TradeNetworkScout=1
markers: F5 asset scout begin/end, F6 trade-object scout begin/end, F7 authority-function scout begin/end, F8 disabled scans
crashResult: no new crash dump after the 16:21 scout run
```

Runtime-confirmed target classes:

```text
clayRecipe: /R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01, class R5BLRecipeData, RecipeCost count=1, RecipeResult count=1, RecipeOverrides count=0
clayTradeOutpostItem: /R5BusinessRules/InventoryItems/Consumables/SeaTrade/DA_CID_TradeOutpost_ClayT01, class R5BLInventoryItem
clayLootOutputTable: /R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01, class R5BLLootParams, LootTableType=1, LootData count=1
resourcesTradeContact: /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources, class R5BLInventoryItem
resourcesBuildRecipe: /R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Resources, class R5BLRecipeData, RecipeCost count=1, RecipeResult count=0
resourcesItemsCreator: /R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources, class R5BLItemsCreatorParams, RecipesLists count=1, UnlockedByDefault=false
piastreItem: /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02, class R5BLInventoryItem
guineaItem: /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03, class R5BLInventoryItem
piastreBuyRecipe: /R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy, class R5BLRecipeData, RecipeCost count=1, RecipeResult count=1
guineaBuyRecipe: /R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy, class R5BLRecipeData, RecipeCost count=1, RecipeResult count=1
resourceFoodAnimalTraderItems: /Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Resources, _Food, and _Animals, class R5BuildingItem
```

Live UI/object route findings:

```text
outpostCraftParamsLive: /Game/UI/META/Crafting/Generic/DA_CraftParams_Outpost, class R5BaseCraftUIParams
outpostCraftParamsFields: BaseRecipeListData readable, CraftInventoriesData readable, OutputInventoryParams readable and points to /Game/UI/META/Inventory/Params/Production/DA_CraftOutput_IP
recipeListVm: R5ItemGroupRecipeListVM live objects found, List count=7
craftVm: R5ItemGroupCraftVM live objects found, selected recipe panel/list/queue/reputation/output inventory fields readable
craftQueueVm: R5CraftQueueVM live objects found, List count=1
craftHandler: R5CraftHandlerComponent found on resource/animals trader and buy/sell trade actors; CraftView and OutputInventoryView readable; DoUpdateCraft function listed
```

Unresolved after this pass:

```text
exactCostItemPath: unresolved; RecipeCost entry stayed LocalUnrealParam
exactCostQuantityField: unresolved
exactRecipeResultItemOrContainer: unresolved; RecipeResult entry stayed LocalUnrealParam
exactLootOutputEntry: unresolved; LootData entry stayed LocalUnrealParam
recipesListEntries: unresolved; RecipesLists entry stayed LocalUnrealParam
sourceInventoryGroupRuntimeValue: unresolved; CraftInventoriesData was readable as a struct but not expanded
outputInventoryGroupRuntimeValue: unresolved; OutputInventoryParams path found, exact output transaction path still unresolved
purchaseAuthorityEvidence: unresolved; F7 reported authority-hunt class enumeration unavailable
duplicateCurrencyStackBehavior: unresolved
saveReloadResult: unresolved
```

## Currency And Character Editor Targets - 2026-05-17

Currency target evidence:

```text
sourceNote: notes/currency-and-character-editor-targets.md
researchSources: _analysis/windrose-character-editor-tool-analysis-2026-05-16.md, _analysis/windrose-currency-target-catalog-2026-05-16.md
piastreItem: /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02
piastreItemFullObject: /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02
guineaItem: /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03
guineaItemFullObject: /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03.DA_DID_Misc_CoinGuinea_T03
piastreBuyRecipeLead: /R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy
guineaBuyRecipeLead: /R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy
saveFacingSlotPath: character.inventory.modules[].slots[] and ships[].inventory.modules[].slots[]
saveFacingItemField: item.itemParams
saveFacingQuantityField: count
interpretation: mapping evidence only; not build approval and not a save-edit route
```

TradeNetwork rules:

```text
doNotAssumeCanonicalWallet: true
doNotNormalizeCurrencyStacks: true
doNotMergeDuplicateCurrencyStacks: true
doNotTopUpEveryMatchingCurrencySlot: true
doNotTouchShipInventoryByDefault: true
doNotUseCharacterEditorPutAsReleaseRoute: true
rawSaveDumpsTrackedInDocs: false
```

Currency proof checklist:

```text
visiblePriceItemOrIcon:
runtimeCostItemPath:
runtimeCostQuantityField:
runtimeCostSourceInventoryGroup:
runtimeOutputInventoryGroup:
characterCurrencyStackBeforeAfter:
shipCurrencyStackBeforeAfter:
duplicateStackConsumptionBehavior:
hostServerAuthorityEvidence:
saveReloadEvidence:
uninstallEvidence:
stopIfClampRepairCloudConflictOrCrash:
```

Related UI/runtime path evidence:

```text
tradeUiParams: /Game/UI/META/Crafting/Generic/DA_CraftParams_Trade, class R5BaseCraftUIParams
buyState: /Game/UI/System/HFSM/OverlayUI/Meta/Craft/BP_HFSM_Trade_Buy
buyScreen: /Game/UI/META/Crafting/Trade/WBP_CraftTrade_Buy_Screen
buyRecipeList: /Game/UI/META/Crafting/Trade/WBP_CraftTrade_RecipeList_Buy
outpostUiParams: /Game/UI/META/Crafting/Generic/DA_CraftParams_Outpost, class R5BaseCraftUIParams, SourceInventoriesGroup=3, OutputInventoriesGroup=2
outpostState: /Game/UI/System/HFSM/OverlayUI/Meta/Craft/BP_HFSM_Trade_Outpost links WBP_CraftTrade_Outpost_Screen_C and DA_CraftParams_Outpost
outpostScreen: /Game/UI/META/Crafting/Trade/WBP_CraftTrade_Outpost_Screen uses item-group recipe list, craft queue, selected recipe panel, and output inventory VMs
outpostRecipeList: /Game/UI/META/Crafting/Trade/WBP_CraftTrade_RecipeList_Outpost uses R5ItemGroupRecipeListVM
resourceTraderBuildingItem: /Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Resources, class R5BuildingItem, links BP_BuildingBlock_Employee_Trader_Resources, DA_IC_Handyman_Trader_Resources, DA_RD_BuildObject_TradeOutpost_Resources, and recipe lock
foodTraderBuildingItem: /Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Food, class R5BuildingItem, parallel Food family
animalTraderBuildingItem: /Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Animals, class R5BuildingItem, parallel Animals family
outpostProgression: /Game/Gameplay/Scenario/Player/RecipeOutpostProgression/SC_RecipeOutpostProgression_Giver lists T01/T02 TradeOutpost recipe arrays
outpostUnlocks: /Game/Gameplay/Scenario/Player/RecipeLootUnlock/SC_RecipeLootUnlock_Researcher references TradeOutpost Resources/Food/Animals quest params
```

External behavior reference:

```text
source: https://www.nexusmods.com/windrose/mods/119
modName: Enhanced Merchant
author: christianwidjaya
observedPublicVersion: 3
observedLastUpdated: 2026-05-11
relevance: public behavior/risk reference only; do not copy files
learnedLeads: permit-based base market, contract markets, 60-second delivery timer, replacement entries, package/container outputs, progression-gated listings, merchant/localization/building conflict risks
TradeNetworkRule: use this to decide what to search and what to test, not as implementation source
```

Targeted export list before staging:

```text
/R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01
/R5BusinessRules/InventoryItems/Consumables/SeaTrade/DA_CID_TradeOutpost_ClayT01
/R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01
/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources
/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Resources
/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources
/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Food
/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Food
/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Animals
/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Animals
/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02
/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03
/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy
/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy
```

## Drowned Merchant Booth Visual Relationships - 2026-05-17

Scope decision:

```text
surface: player-built trader booths only
resourcesBooth: /Game/Gameplay/Building/BuildingEmployees/BP_BuildingBlock_Employee_Trader_Resources
resourcesVisualActor: /Game/Gameplay/Character/AI/NPC/Merchant/Merchant_Buyer/BP_AnimatedActor_Buyer_03
foodBooth: /Game/Gameplay/Building/BuildingEmployees/BP_BuildingBlock_Employee_Trader_Food
foodVisualActor: /Game/Gameplay/Character/AI/NPC/Merchant/Merchant_Buyer/BP_AnimatedActor_Buyer_02
animalsBooth: /Game/Gameplay/Building/BuildingEmployees/BP_BuildingBlock_Employee_Trader_Animals
animalsVisualActor: /Game/Gameplay/Character/AI/NPC/Merchant/Merchant_Buyer/BP_AnimatedActor_Buyer_01
strategy: override or runtime-swap passive buyer actor visuals in place; keep booth child actor class and trade systems unchanged
nonTarget: POI_Trade_* merchants and R5POIBitActor.Class entries are deferred
```

Reference search:

```text
BP_AnimatedActor_Buyer_01 references: Animals trader booth, its own JSON, ObjectInspectorAssetsCache
BP_AnimatedActor_Buyer_02 references: Food trader booth, its own JSON, ObjectInspectorAssetsCache
BP_AnimatedActor_Buyer_03 references: Resources trader booth, its own JSON, ObjectInspectorAssetsCache
interpretation: Buyer_01/02/03 are safe candidate visual default targets because each maps to its matching player-built booth and is not broadly reused by unrelated merchant systems in the current FModel export set
```

Drowned donor visual:

```text
donorBlueprintForEvidenceOnly: /Game/Gameplay/Character/AI/Mob/Drowned/BP_Mob_Drowned_Naked
doNotUseAsChildActor: true
reason: full drowned mob class inherits AI character behavior and carries AI/combat/faction/death/movement/loot behavior
fallbackMesh: /Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Meshes/SK_Drowned_Male_01
fallbackMaterial: /Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Materials/MI_Drowned_Male_Medium
optionalAnimClass: /Game/Character/Animation_Blueprints/Human/Regular/Drowned/ABP_Drowned
defaultAnimPolicy: keep passive buyer standing idle until ABP_Drowned proves safe without AI-side state
compositeDefaultParams: /Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_CompositeMeshComponentParams
bodyTypeParams: /Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_BodyTypesParams
morphParams: /Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_MorphParams
presetParams: /R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_CompositeMeshComponentPresetParams
```

Runtime proof helper:

```text
helperName: TradeNetworkDrownedMerchantVisual
moduleOwner: TradeNetwork
moduleId: drownedMerchantVisual
publicStandaloneMod: false
releaseTogglePolicy: expose as an optional TradeNetwork module/config/file group, not a separate public mod; default off or clearly optional until full visual, interaction, save/reload, and removal proof exists
currentConfigGate: ENABLE_DROWNED_VISUAL_MODULE
helperVersion: v005-apply-crash-guard
helperPath: source/ue4ss/TradeNetworkDrownedMerchantVisual
consoleCommand: tn
dashboardProfile: tradenetwork
dashboardCommandMagic: TRADENET-DASHBOARD-COMMAND v1
dashboardAckMagic: TRADENET-DASHBOARD-ACK v1
dashboardMobileSafeCommands: tn cockpit, tn status, tn assets, tn report, tn report-resources, tn report-food, tn report-animals, tn portrait, tn ui, tn handoff
dashboardDesktopOnlyCommands: tn apply, tn apply-resources, tn apply-food, tn apply-animals, tn rebuild, tn rebuild-resources, tn rebuild-food, tn rebuild-animals, tn restore, tn disable, tn enable
dashboardPendingBehavior: one command file at a time; do not overwrite pending command before ack or deliberate clear
dashboardCommands: tn cockpit, tn report-animals, tn apply-animals, tn rebuild-animals, tn portrait, tn restore, tn handoff
statusKey: F8
applyKey: F9
reportKey: F10
restoreKey: F11
disableKey: F7
reservedSteamScreenshotKey: F12
dedicatedLog: Scripts/TradeNetworkDrownedMerchantVisual.log
startupMutation: false
gameplayMutation: visual components only; v005 keeps direct buyer Mesh detection but applies mesh-first and leaves composite params, direct property writes, material override, render refresh, and rebuild methods disabled by default after the 08:32 apply crash
inventoryMutation: false
tradeUiMutation: false
saveMutation: false
portraitScoutMutation: false
status: staged TradeNetwork-owned visual module lab harness; no standalone public mod, no packaged pak override, and no successful visual-change proof recorded yet
```

Visual proof pass/fail checklist:

```text
resourcesBoothShowsDrowned:
foodBoothShowsDrowned:
animalsBoothShowsDrowned:
tradeInteractionStillOpens:
stockAndPricesUnchanged:
noAggroTargetLockHealthBarCombatAudioLoot:
noCollisionOrPathingRegression:
saveReloadStillSafe:
removeHelperReturnsVanillaVisuals:
notes:
```

## Open Questions

- Are vendor stock lists defined per vendor, vendor type, region, faction, or global shop table?
- Are prices stored on item data, sell/buy recipes, vendor rows, or a shared economy table?
- Are purchase quantities fixed stock counts, stack sizes, recipe outputs, or restock rules?
- Do purchases consume Piastre, Guinea, another DID currency item, a wallet-like value, or recipe cost entries?
- If currency exists in multiple stacks, does the transaction consume a single selected stack, scan all character stacks, or use a separate wallet/view-model value?
- Can the player-built trade route ever consume ship inventory currency, or is ship inventory only a save-facing location seen in Character Editor output?
- Does the host/server own vendor transaction validation in co-op?
- Are natural resources, animal products, and prepared food all represented by the same item-data family?
