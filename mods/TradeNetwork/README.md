# TradeNetwork

TradeNetwork is currently an evidence-first Windrose economy project. Its long-term goal is still to make natural resources, animal products, and food easier to buy or rebalance, but the current milestone is the `TradeOutpost Evidence Pipeline`, not a playable economy package.

## Classification

- Current workspace target: `workbench-only` TradeOutpost evidence pipeline plus TradeNetwork-owned Drowned Trade Network two-mode design lanes
- Installable now: optional visual module lab harness only; economy package no
- Package-ready now: no
- Manifest meaning: `isInstallable=true` applies only to the staged TradeNetwork-owned Drowned Merchant visual module lab harness; `packageReady=false` means there is no release-ready TradeNetwork economy mod.
- Intended implementation type: `pak-override` for vendor/economy data; optional TradeNetwork visual module for drowned booth visuals once proven
- Current channel: `lab`
- Current confidence: `candidate`
- Optional support tooling: `source/ue4ss/TradeNetworkScout` is a separate read-only UE4SS Lua scout for proving Trade Outpost/vendor/shop targets when static asset-library searches are incomplete. Current scout source version: `v006-console-only-progression-scout`.
- Optional visual module: `source/ue4ss/TradeNetworkDrownedMerchantVisual` is the current UE4SS lab harness for TradeNetwork's Drowned Merchant visual module. The runtime folder name remains separate so it can be tested, enabled, disabled, and removed cleanly during lab work, but the feature belongs to TradeNetwork and is not a separate public mod identity. Current helper source version: `v005-apply-crash-guard`.
- Optional player-merchant lane: Drowned Trade Network Player Merchant is design-only. It would let a player-built drowned merchant list goods from boxes connected to the same campfire or storage cluster, with buyer warnings through Pirate Treasure Delusion coin messages when prices are suspiciously high or low. Transfers are intended to be rapid but server-capped at one transfer operation per second. It has no runtime implementation yet.
- Optional immersive salvage lane: Drowned Trade Network Immersive Salvage is design-only. It would stock the network only from server-confirmed sunken NPC and eligible player ships, keep at most 100 active salvage entries, expire entries after 28 in-game days, and refill only when the sunk-ship tally updates. It has no runtime implementation yet.

Clay is already sold by the base game, so Clay is now the vanilla comparator for proving transaction fields, stack behavior, delivery, save/reload, and packaging behavior. Public catalog rows are useful leads only, labeled `community-claim`, until local runtime/FModel/gameplay evidence confirms them.

Vendor stock, item prices, timers, crate outputs, and shop quantities should still start as cooked-data overrides because they are likely data assets, tables, recipes, or shop definitions. The drowned booth merchant visual stays a TradeNetwork optional module with a separate lab harness because cooked Blueprint override tooling is not yet proven safe in this workspace.

## Package Status

This workspace is planning/discovery plus staged lab tooling. It has no build-approved staged pak files, no publishable economy package, no player-merchant transaction package, and no immersive salvage package. `manifest/mod.json` lists only the staged TradeNetwork Drowned Merchant visual module lab harness so Workbench installs, backups, and removals can be tracked. `sourceAssets` may contain candidate paths as discovery evidence, but those economy paths are not approved for staging until their fields, relationships, packaging route, authority boundary, stack behavior, and save/reload behavior are proven.

## Evidence Pipeline

Current tracked matrix:

```text
notes/tradeoutpost-evidence-matrix.md
```

TradeNetwork stays `releaseChannel=lab` and `packageReady=false` until one target has all of these locally proven:

- Exact cost/result/timer/output fields.
- Local package override behavior.
- Currency source and before/after inventory behavior.
- Ship inventory behavior.
- Duplicate-stack behavior.
- Delivered cargo and opened-container behavior.
- Save/reload behavior.
- Host/client or authority boundary.

## Workbench Next Test

The current Workbench-facing next test is the progression/unlock comparison scout. This is a read-only TradeNetworkScout pass, not an economy package test, not a Drowned visual test, and not a Character Editor save-edit route.

Setup:

- Install or enable `TradeNetworkScout` v006 only.
- Use a controlled local/private session.
- Use the same world/vendor route for each comparison character when practical: a fresh or low-progress character that can visit stalls, the normally progressed Dandin baseline, and edited Dandinn as mismatch evidence only.
- Open the target merchant stall UI before each scout snapshot.
- Do not use `tn apply`, `tn apply-*`, `tn restore`, `tn rebuild-*`, or any visual mutation command for this pass.
- Do not use Character Editor writes, console progression triggers, boss/quest commands, inventory edits, or save edits for this pass.

Route:

1. Optional: use the UE4SS console command `tns session fresh_stall`, `tns session dandin_progressed`, or `tns session dandinn_edited` before each comparison snapshot.
2. With the same merchant UI open, run `tns progress` and wait for the `progression-scout` end marker.
3. If exact recipe/cost fields are also needed during the same session, run `tns assets`, wait for the asset-scout end marker, run `tns objects`, wait for the trade-object-scout end marker, then run `tns exact` and wait for the exact-field-scout end marker.
4. Run `tns disable` to disable further scans for the current run.
5. Copy `TradeNetworkScout.log` and the fresh `UE4SS.log`.
6. Use Workbench Logs > Copy + Prepare Analysis.

Useful evidence terms:

- `progression-scout`
- `progression-target`
- `progression-prop`
- `progression-array`
- `progression-array-entry`
- `outpost_progression_giver`
- `recipe_loot_unlock_researcher`
- `progression_live_R5ItemGroupRecipeListVM`
- `exact-target`
- `exact-prop`
- `exact-array`
- `exact-array-entry`
- `field-probe`
- `RecipeCost`
- `RecipeResult`
- `LootData`
- `RecipesLists`
- `CraftInventoriesData`
- `OutputInventoryParams`
- `CoinPiastre`
- `CoinGuinea`

Stop if the scan becomes noisy or slow, a warning or crash appears, or a `begin` marker has no matching `end` marker. Do not build, change prices, create listings, move storage items, fire progression events, or touch saves from this scout.

## Optional Module Policy

Drowned Merchant belongs inside TradeNetwork. The current `TradeNetworkDrownedMerchantVisual` UE4SS folder is a test harness/load unit, not the final public mod identity. Release packaging should present one `TradeNetwork` mod with a Drowned Merchant optional module that can be enabled or disabled through an obvious module option, config toggle, or optional file group.

Current lab controls:

- UE4SS can enable or disable the harness folder independently for clean tests.
- `ENABLE_DROWNED_VISUAL_MODULE=false` blocks visual apply passes and `tn enable` until the next restart while leaving report/status/handoff/restore available.
- `tn disable` and `F7` disable further apply passes for the current run.
- Visual mutation commands remain desktop-only lab actions; Mobile/LAN stays read-only or log-label only.

Release rule: keep the module default-off or clearly optional until Resources, Food, Animals, trade interaction, save/reload, and removal tests prove that the visual module is safe enough to ship.

## Drowned Trade Network Modes

Drowned Trade Network is the release concept for the Drowned Merchant side of TradeNetwork. It has two planned economy modes plus the existing visual presentation module:

- Drowned Merchant Visual: optional presentation layer for trader booths.
- Player Merchant Network: intentional campfire-to-campfire trade from player-owned boxes.
- Immersive Salvage Network: finite timed listings created only from server-confirmed sunk ships.

The two-mode concept note is tracked here:

```text
notes/drowned-trade-network-two-mode-concept.md
```

### Player Merchant Network

Brian's player-merchant idea is now folded into TradeNetwork as an optional future module, not a separate mod. The target experience is a Drowned Merchant connected to a campfire or base storage cluster that can list selected goods from nearby boxes for trusted private/co-op players to buy.

This lane is blocked before implementation. It touches player storage, cross-player trade, currency flow, pricing, save state, and authority. The first proof must be read-only: identify the campfire, box/storage, ownership, and trader UI relationship without moving items or writing saves.

Transfers should be fast but not bursty: the design cap is one server-authoritative Drowned Trade Network transfer operation per second, regardless of queue length. Failed or changed listings should stop safely and require buyer reconfirmation.

Pirate Treasure Delusion is the preferred warning surface because its connected-mod direct-message route can show display-only coin messages. TradeNetwork can later use that route to warn when a listing is wildly overpriced, suspiciously underpriced, stale, or owner-unknown. PTD remains optional and display-only; TradeNetwork must fail closed if a warning or authority check is missing.

Design note:

```text
notes/drowned-trade-network-player-merchant-design.md
```

### Immersive Salvage Network

The immersive module is a separate optional mode for release planning. It should sell only salvage from server-confirmed sunken NPC ships and eligible player ships. The network list is finite: maximum 100 active salvage entries, oldest entry removed when a new one arrives over the cap, and each entry expires after 28 in-game days.

If the list is depleted by purchases, it should remain depleted until more ships sink and the server-side sunk-ship tally updates. This keeps the network from becoming an infinite convenience store and preserves the value of sailing cargo directly to another player for bulk or guaranteed trade.

This lane is blocked until a read-only scout identifies the server-side ship-sink event or state, cargo/loot/part source, world-time or day counter, and safe persistence route for active listings and expiry.

## Intended Design

The mod should add broadly useful purchasable goods to appropriate vendors:

- Natural resources
- Animal products
- Food

Prices, delivery timers, crate outputs, and stack quantities should be congruent across comparable item tiers. The first implementation pass should avoid direct inventory grants, save editing, item duplication, or hidden multiplayer changes.

## Workspace Layout

- `manifest/mod.json`: editable workspace manifest
- `source/`: editable source inputs and future cooked-data work files
- `stage/`: install-ready lab helper layout now; future economy build files only after gates pass
- `dist/`: generated packages only
- `sessions/`: install and gameplay test evidence
- `notes/`: discovery notes, market-reference lessons, and asset/name relationship records

Top-level `mod.json` belongs only inside built packages or generated package folders, not in this workspace root.

## Lab Runtime Scout

`source/ue4ss/TradeNetworkScout` is a separate lab-only UE4SS helper for the TradeOutpost evidence pipeline. It is read-only and console-only for prerelease testing. It is not a TradeNetwork gameplay package, not staged, and not publishable.

Scout console commands:

- `tns progress`: read-only progression scout for the current merchant UI and progression/unlock assets. Use it to compare a fresh/low-progress character, normally progressed Dandin, and edited Dandinn without firing quests or editing saves.
- `tns assets`: targeted asset scout for the clay trade-outpost candidate chain, Piastre/Guinea item paths, Piastre/Guinea buy recipe leads, resource/food/animal trader assets, outpost trade UI, and progression/unlock assets.
- `tns objects`: loaded trade UI/object scout for market, contract, recipe, inventory slot/count, currency, and vendor-like objects.
- `tns exact`: exact-field scout for already-confirmed Clay/resource trader/currency targets, especially `RecipeCost`, `RecipeResult`, `LootData`, `RecipesLists`, `CraftInventoriesData`, and output inventory fields.
- `tns status`: print current scout state.
- `tns session <label>` and `tns mark <label>`: label comparison runs in the log.
- `tns disable`: disable further scans for the current run.

Use it only to collect `TradeNetworkScout.log` and `UE4SS.log` evidence, then copy the findings back into `notes/asset-name-relationship-targets.md`.

Scout crash protection:

- Startup mutation: off; the scout only registers the allowlisted `tns` console command and prints a load marker.
- Gameplay mutation: absent; it does not grant items, change prices, write saves, or edit inventory.
- Progression mutation: absent; it does not fire quest, boss, scenario, discovery, or recipe-unlock events.
- Safe mode: on by default in `Scripts/config.txt`; it reduces scan caps for first-pass testing.
- Loops/timers: off; all discovery scans are manual console-command passes.
- Kill switch: `tns disable` disables further scans and writes a `[TradeNetworkScout] console-disable scans_enabled=false` marker.
- Protected calls: console scan bodies run behind guarded calls with `begin`, `end`, `warning`, and `skip` markers.
- Broad authority/function scan: disabled by default through `ENABLE_AUTHORITY_COMMAND=false`; re-enable only after reviewing exact-field output.
- Dedicated evidence log: `Scripts/TradeNetworkScout.log`, with `UE4SS.log` as fallback if file logging fails.

## Currency And Character Editor Targets

The Currency and Character Editor research is now folded into TradeNetwork as mapping evidence only. It is not a save-edit implementation route.

Confirmed currency targets:

- Piastre: `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02`
- Guinea: `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03`
- Piastre buy lead: `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy`
- Guinea buy lead: `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy`

Character Editor output shows Piastre and Guinea as normal inventory stack items using `item.itemParams` and integer `count` fields under character and ship inventory module/slot structures. TradeNetwork must not assume there is one canonical wallet, must not merge or top up duplicate currency stacks, and must not touch ship inventory unless a specific purchase route proves it is the source inventory.

Use `notes/currency-and-character-editor-targets.md` as the safety map for this pass. Raw save dumps, private save paths, character IDs, and screenshots stay out of tracked TradeNetwork docs.

## Drowned Merchant Visual Module Lab

`source/ue4ss/TradeNetworkDrownedMerchantVisual` implements the TradeNetwork Drowned Merchant visual module proof. Its install-ready lab harness is staged at `stage/ue4ss/TradeNetworkDrownedMerchantVisual`. It targets only the player-built trader booth buyer actors:

- Resources booth: `BP_AnimatedActor_Buyer_03`
- Food booth: `BP_AnimatedActor_Buyer_02`
- Animals booth: `BP_AnimatedActor_Buyer_01`

It does not replace the booth child actor with `BP_Mob_Drowned_Naked`. That full drowned enemy Blueprint carries AI, combat, faction, death, movement, and loot behavior and is used only as visual donor evidence. The lab proof swaps the existing passive buyer visual components toward `SK_Drowned_Male_01` and hides pirate weapon mesh components. v005 keeps the v004 direct `Mesh` lookup, but crash-guards the apply path after the 08:32 `tn apply-animals` dump by applying mesh first and leaving composite params, material override, render refresh, and rebuild methods disabled by default.

Visual proof hotkeys:

- `F7`: disable further visual apply passes for the current run.
- `F8`: write a console-style status block to the log.
- `F9`: apply the drowned visual pass to live booth buyer actors.
- `F10`: report live booth child actor, mesh, composite, animation, weapon, and interaction component state.
- `F11`: restore visual fields changed during the current run.
- `F12`: intentionally unused; reserved for Steam screenshots by current Workbench rules.

Console/dashboard bridge:

- In-game console command: `tn`
- Workbench desktop bridge profile: `tradenetwork`
- Dashboard command file: `Scripts/dashboard-command.txt`
- Dashboard acknowledgement file: `Scripts/dashboard-command-ack.txt`
- Pending behavior: one command file at a time; the Workbench should refuse to overwrite a pending command until the game writes an acknowledgement or the pending command is deliberately cleared.
- Command IDs: Workbench IDs look like `dashboard-YYYYMMDDHHMMSS-xxxxxx`; in-game command IDs look like `tn-HHMMSS-####`.
- Recommended route: `tn cockpit`, `tn session drowned_booth_animals`, the matching `tn report-*`, `tn mark before_visual_apply`, the matching `tn apply-*`, verify the `mesh-step-begin/end` lines complete without a crash, optional `tn portrait` while the trade screen is open if the menu portrait stays human, `tn restore`, `tn handoff`. Do not enable rebuild/material/composite settings until the mesh-only pass is proven.

Mobile/LAN-safe bridge commands are read-only or log-label actions:

- `tn help`, `tn ping`, `tn cockpit`, `tn status`, `tn goals`, `tn goal`, `tn todo`
- `tn route`, `tn plan`, `tn config`, `tn safe`, `tn safety`, `tn assets`
- `tn session <short-test-name>`, `tn mark <label>`, `tn handoff`
- `tn report`, `tn report-resources`, `tn report-food`, `tn report-animals`
- `tn portrait`, alias `tn ui`, while the trade window is open; read-only scout only

Desktop-only bridge commands can mutate live visual state or apply-state and should be run only from the PC dashboard or in-game console during a controlled lab test:

- `tn apply`, `tn apply-resources`, `tn apply-food`, `tn apply-animals`, alias `tn f9`
- `tn rebuild`, `tn rebuild-resources`, `tn rebuild-food`, `tn rebuild-animals`; these log a disabled skip unless explicitly re-enabled in config
- `tn restore`, alias `tn f11`
- `tn disable`, alias `tn f7`
- `tn enable`
- `tn scan` is a read-only report alias, but keep it desktop-only and prefer target-specific reports.

Safety defaults:

- Module gate: `ENABLE_DROWNED_VISUAL_MODULE` can disable visual apply passes at startup while keeping report/status/handoff/restore available.
- Startup mutation: off.
- Animation class: passive buyer idle retained; `ABP_Drowned` is disabled by default.
- Crash guard: composite params, material override, render refresh, and rebuild methods are disabled by default after the 08:32 v004 apply crash.
- Gameplay mutation: visual components only; no booth Blueprint, craft handler, inventory, trade UI, stock, price, save, AI, faction, loot, or interaction target edits.
- Trade UI portrait scout: read-only evidence only; no widget, trade data, inventory, save, or economy writes.
- First run: test one placed booth at a time. Use the target-specific report/apply command for the booth you are actually standing at and capture handoff before changing crash-guard settings.

Current evidence gate:

- Do not build the economy package yet.
- v005 Resources booth visual helper test completed on 2026-05-20: `SetSkeletalMesh` reached `mesh-step-end` with `changed=0`, did not crash, left the booth visually unchanged, and booth interaction still worked.
- Keep the economy route in FModel/Agent/UE4SS evidence mode until one exact vendor stock, price/cost, timer/output, package override, purchase authority, currency source, stack, and save/reload path is proven.
- Controlled Clay baseline on 2026-05-20 confirmed the default Natural Resources Clay order path as a vanilla purchase-mechanics comparator, not as the first thing TradeNetwork is trying to add. Project-owner observation says the order consumed Piastre from character inventory, did not consume ship inventory currency, waited on a 70-minute delivery timer/current-state panel, delivered cargo back to the trader UI, and allowed the Clay box to be opened after pickup. Exact recipe fields, duplicate stack behavior, box/output asset paths, purchase authority, and save/reload behavior remain unresolved.
- TradeNetworkScout runtime pass on 2026-05-20 confirmed the core Clay/outpost/currency target classes and readable top-level fields: Clay recipe `R5BLRecipeData`, Clay item `R5BLInventoryItem`, Clay loot table `R5BLLootParams`, Resources trade contact `R5BLInventoryItem`, Resources items creator `R5BLItemsCreatorParams`, Resources build recipe `R5BLRecipeData`, Piastre/Guinea items `R5BLInventoryItem`, and Piastre/Guinea buy recipes `R5BLRecipeData`. The pass also found live outpost craft UI/view-model objects, but exact cost/result/loot entries stayed hidden behind `LocalUnrealParam`/`RemoteUnrealParam` handles and authority remained unresolved.
- TradeNetworkScout v006 is prepared as the next source-only test helper. It uses the console-only `tns progress` route for read-only progression/unlock snapshots while keeping `tns exact` as the narrow exact-field expansion pass for the known objects and leaving the broad authority class hunt disabled by default.
- Keep Agent currency evidence read-only; do not touch duplicate currency stacks, ship inventory, saves, or item counts as part of TradeNetwork.
- Keep mobile-safe `tn` commands read-only/log-only. Apply, restore, rebuild, disable, and enable stay desktop-only lab actions.

## External Reference Lessons

Public Nexus reference: [Enhanced Merchant](https://www.nexusmods.com/windrose/mods/119), by christianwidjaya. Observed public page state on 2026-05-17: version 3, last updated 2026-05-11.

Use this only as behavior and risk inspiration, not as source material. The relevant lessons are:

- The likely player-facing surface is the permit-based base market or contract merchant, not only wandering NPC merchants.
- A save-safer first build should replace one existing market/contract entry instead of adding a new entry until removal behavior is proven.
- Package/container-style goods may be a useful pattern for bundles, but the opened-result item and quantity must be proven separately.
- Progression flags matter. Boss-gated materials, recipe visibility, and unlock state need controlled tests before broad item lists.
- Unopened package/container stacks may behave differently after update or uninstall, so testing must record both unopened and opened states.
- Merchant-listing mods can conflict with other merchant, building-name/localization, recipe, or loot-table overrides.

## Discovery Plan

1. Search the Asset Library for vendor, shop, trade, price, stock, item, resource, animal product, and food terms.
2. Use the FModel export root configured in ignored `WindroseModWorkbench/settings.json`. The 2026-05-17 research used the private local evidence path `C:\Users\Brian\OneDrive\Documents\New project\FModel\Output\Exports\R5`; that path is not the active Workbench workspace.
3. Run the Workbench Asset Research Request tool for `TradeNetwork vendor markets`; current refined route dossier is `_analysis/WindroseAssetLibrary/requests/20260517-035745-TradeNetwork_outpost_trader_route.md`.
4. Record candidate cooked paths and related internal names in `notes/asset-name-relationship-targets.md`.
5. Link static evidence before editing: vendor definition, stock table, item data, price data, recipe row, market/contract/outpost entry, unlock flag, delivery timer, or shop UI reference.
6. If static evidence is incomplete, use the lab-only read-only scout with bounded known-target searches and stable log markers.
7. Prove whether the first purchase consumes Piastre, Guinea, another DID item, a wallet-like component, or a recipe cost field.
8. Build only after exact Windrose cooked override paths are known and one tiny replacement target is selected.

## Discovery Pass 1

Before implementation, prove the smallest useful slice:

- Find one exact vendor or trade surface. Current strongest route: Trade Outpost/resource trader, not the generic merchant alone.
- Linked static outpost route: `/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Resources`, `/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Food`, `/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Animals`, `/Game/UI/System/HFSM/OverlayUI/Meta/Craft/BP_HFSM_Trade_Outpost`, `/Game/UI/META/Crafting/Generic/DA_CraftParams_Outpost`, and `/Game/UI/META/Crafting/Trade/WBP_CraftTrade_Outpost_Screen`.
- Find one existing vendor stock list. Current candidate chain: `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources`, trade-outpost recipes under `/R5BusinessRules/Recipes/Economy/HandymanNew/`, candidate items creator `/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources`, and candidate loot/stock output table `/R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01`.
- Find one item price or trade-value source. Current baseline comparator: `/R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01`.
- Use Clay as the first vanilla baseline if the controlled session confirms the project-owner note that merchants already sell Clay by default. That baseline should test purchase mechanics before any stock change.
- Map the exact purchase cost source: cost item path, cost quantity field, source inventory group, output inventory group, and whether Piastre/Guinea are used directly.
- Map progression and unlocks. Current linked sources: `/Game/Gameplay/Scenario/Player/RecipeOutpostProgression/SC_RecipeOutpostProgression_Giver` and `/Game/Gameplay/Scenario/Player/RecipeLootUnlock/SC_RecipeLootUnlock_Researcher`.
- Determine whether vendor purchase validation is host/server authoritative. Current status: unresolved from static exports; needs runtime or controlled host/client evidence.

Do not build until the trade-outpost item, recipe, items-creator, build-recipe, loot-table, and currency/cost fields are readable or runtime-confirmed, purchase authority is known, duplicate currency stack behavior is understood, ship inventory remains untouched unless explicitly proven as the source, and the first package changes one tiny vendor target. Clay should be tested first as an existing vanilla sale/comparator, not as proof that TradeNetwork can add new stock.

## Next Discovery Slice

Targeted export or runtime struct inspection is still needed for these exact assets before any staged economy files are created. The 2026-05-20 scout pass confirms many classes and top-level fields, but the exact `RecipeCost`, `RecipeResult`, `LootData`, `RecipesLists`, and craft-inventory struct entries still need expansion:

- `/R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01`
- `/R5BusinessRules/InventoryItems/Consumables/SeaTrade/DA_CID_TradeOutpost_ClayT01`
- `/R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01`
- `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources`
- `/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Resources`
- `/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources`
- `/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Food`
- `/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Food`
- `/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Animals`
- `/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Animals`
- `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02`
- `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03`
- `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy`
- `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy`

## Test Plan

- Install sessions and gameplay test sessions must be separate.
- First gameplay proof should use a controlled private/local session.
- Use the normally progressed Dandin save as the current TradeNetwork gameplay baseline because that character reached Local Threat progression in-game and can currently exercise the fuller merchant order list.
- Do not use the Character Editor-progressed Dandinn save as merchant unlock proof unless the test is explicitly about edited-save mismatch behavior. The 2026-05-21 Agent compare showed Dandinn had Local Threat discovery rows marked complete, but no quest/adventure completion and far fewer TradeOutpost order recipes than the progressed Dandin baseline.
- The v005 Resources visual helper proved the mesh-step path can complete without crashing, but the body did not visually change. Do not call the visual proof successful yet.
- The default Clay sale baseline now proves the timed order/cargo/open-box path and character Piastre consumption by project-owner observation.
- The scout pass now proves the target classes and top-level fields. Next, use the v005 progression scout to compare fresh/low-progress, normally progressed, and edited-save merchant recognition; then expand `RecipeCost`, `RecipeResult`, `LootData`, `RecipesLists`, and `CraftInventoriesData` entries before testing duplicate character Piastre stacks, save/reload, and authority without changing stock.
- Keep the console-trigger idea as a later TradeNetwork lab test, not a current shortcut. Only revisit it after exact outpost fields and normal gameplay baselines show that progression authority must be tested directly; start with read-only event/scenario logging, not blind boss/quest completion commands.
- Test at least one vendor expected to sell each resource group.
- Record item names, quantities, prices, purchase success, crash status, and rollback result.
- Record which currency item or wallet source was consumed, whether duplicate currency stacks changed, and whether ship inventory stayed unchanged.

## Uninstall

For the current lab visual module harness, remove the `TradeNetworkDrownedMerchantVisual` folder from the UE4SS Mods folder and remove or disable its entry from `mods.txt`/`enabled.txt`. Future TradeNetwork releases should expose the Drowned Merchant visual as an optional module/config/file group, and uninstall must remove only files listed in `manifest/mod.json`.
