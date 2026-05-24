# TradeNetwork Classification And Plan

Date: 2026-05-16

Latest strengthening pass: 2026-05-21

Process update: TradeNetwork is now an evidence-first TradeOutpost pipeline. Clay is a vanilla comparator for transaction proof, not the first feature to add. Public catalog facts are narrowing leads with `community-claim` status until local FModel/runtime/gameplay/package evidence confirms them. Character Editor Agent evidence and UE4SS logger/debugging lessons remain part of the gate, but Agent outputs stay read-only mapping evidence. UE4SS helper work should prefer direct breadcrumbs and capped known-target scans over broad object/property discovery.

## Mod Classification

Current planning target: `workbench-only`.

Recommended implementation classification after discovery: `pak-override` for vendor/economy data.

Current lab classification after the drowned merchant visual request: `hybrid` mod type on the `lab` release channel.

Current package status: TradeOutpost evidence pipeline for the economy package; staged TradeNetwork Drowned Merchant visual module lab harness exists; not package-ready for public release.

Reasoning:

- The desired behavior changes vendor availability, prices, and quantities.
- Those are likely represented by cooked vendor/shop/item/recipe/table data.
- A removable cooked-data override is safer and easier to inspect than runtime mutation.
- Runtime probing may help discover internal names, but it should remain a separate lab-only scout unless it becomes necessary for the shipped behavior.

Not selected:

- `ue4ss-lua`: not the first choice because live vendor/inventory mutation can be fragile, multiplayer-sensitive, and harder to make reversible.
- `tool-only`: not enough because the goal is a gameplay change, not only a Workbench helper.
- `hybrid` for the economy package: premature until evidence proves that a pak override cannot cover vendor stock or pricing.

Promotion rule:

- Keep the economy package workbench-only and not package-ready until exact cooked paths, one tiny vendor test target, package override proof, authority, stack behavior, and save/reload behavior exist.
- Keep `modType` as `pak-override` while only cooked-data files are shipped.
- Change to `hybrid` only if the package includes both cooked overrides and a runtime UE4SS component.
- Keep any risky UE4SS discovery build as `lab` and separate from the gameplay package until proven safe.
- The drowned merchant booth visual belongs to TradeNetwork as an optional module. Its current `TradeNetworkDrownedMerchantVisual` UE4SS folder is only a lab test harness/load unit so it can be tested and toggled separately while cooked Blueprint override tooling is unproven. Do not publish it as a standalone mod identity, and do not treat it as approval to move vendor/economy data to runtime mutation.

Current lab scout:

- `source/ue4ss/TradeNetworkScout`
- Version: `v006-console-only-progression-scout`
- Purpose: read-only runtime discovery for the TradeOutpost evidence pipeline, including a same-merchant progression/unlock comparison pass plus exact-field expansion for the runtime-confirmed Clay/resource/currency recipe, loot, items-creator, and craft UI targets.
- Package status: source-only, not staged, not installable, not publishable.
- Log marker: `[TradeNetworkScout]`.
- Dedicated evidence log: `Scripts/TradeNetworkScout.log` when installed under UE4SS.
- Safety controls: safe mode on by default, guarded console-command scan bodies, no runtime hotkeys, broad authority scan disabled by default through `ENABLE_AUTHORITY_COMMAND=false`, and `tns disable` disables further scans for the current run.
- Latest result: 2026-05-20 runtime pass loaded cleanly and completed v003 `F5`, `F6`, `F7`, and `F8` markers. It runtime-confirmed the core Clay/outpost/currency target classes and readable top-level fields, found live outpost craft UI/view-model objects, and did not produce a new crash dump. v006 is prepared for the next console-only progression comparison and exact-field test and has not yet produced runtime evidence.

Current optional visual module lab harness:

- `source/ue4ss/TradeNetworkDrownedMerchantVisual`
- Version: `v005-apply-crash-guard`
- Module owner: `TradeNetwork`
- Public standalone mod: no
- Release toggle goal: expose as a TradeNetwork optional module, config toggle, or optional file group; keep default-off or clearly optional until full visual, interaction, save/reload, and removal proof exists.
- Purpose: manual visual-only runtime proof plus `tn` console/dashboard bridge for making the three player-built trader booth buyers look like regular unarmored drowned enemies. v005 keeps the native `Mesh` component detection from v004 and crash-guards the apply path after the 08:32 `tn apply-animals` dump.
- Scope: Resources booth `BP_AnimatedActor_Buyer_03`, Food booth `BP_AnimatedActor_Buyer_02`, Animals booth `BP_AnimatedActor_Buyer_01`.
- Package status: staged lab UE4SS helper, not a cooked pak override and not publishable.
- Log marker: `[TradeNetworkDrownedMerchantVisual]`.
- Dedicated evidence log: `Scripts/TradeNetworkDrownedMerchantVisual.log` when installed under UE4SS.
- Safety controls: `ENABLE_DROWNED_VISUAL_MODULE` module gate, startup apply off by default, mesh-only first apply, composite params off by default, material override off by default, render refresh/rebuild methods off by default, `F8` log status, `F9` manual apply, `F10` report, `F11` restore current-run visual fields, `F7` disable further apply passes, `F12` reserved for Steam screenshots, read-only trade UI portrait scout, and allowlisted `tn` dashboard commands.
- Bridge policy: Mobile/LAN is limited to read-only or log-label commands such as cockpit, status, assets, report, and portrait/UI scout. Visual mutation commands such as apply, rebuild, restore, disable, and enable are desktop-only lab actions.
- Default animation choice: preserve passive buyer standing idle. `ABP_Drowned` is configured but disabled until a controlled test proves it does not require AI-side state.
- Latest result: 2026-05-20 Resources booth v005 test completed `SetSkeletalMesh` with `changed=0`, no crash, no visible body change, and booth interaction still worked. Treat this as a safe mesh-step/no-visual-change proof, not a visual success.
- Explicit non-target: do not use `BP_Mob_Drowned_Naked` as the booth child actor because that full mob class carries AI, combat, faction, death, movement, and loot behavior.

## Drowned Merchant Booth Visual Route - 2026-05-17

Decision:

- Implement the requested plan as a TradeNetwork-owned optional module with a staged lab UE4SS runtime proof first because this workspace does not yet contain a safe cooked Blueprint override build path.
- Keep booth Blueprints, `ChildActor_GEN_VARIABLE`, craft handlers, interaction targets, inventory data, stock, prices, trade UI, and saves unchanged.
- Mutate only live buyer visual components during the current run. v005 default apply is mesh-first plus weapon visibility only; direct property writes, drowned material slot, composite params, render refresh, and rebuild/refresh candidates are disabled until the mesh-only crash guard passes.

FModel evidence:

- Resources booth child actor: `/Game/Gameplay/Character/AI/NPC/Merchant/Merchant_Buyer/BP_AnimatedActor_Buyer_03`
- Food booth child actor: `/Game/Gameplay/Character/AI/NPC/Merchant/Merchant_Buyer/BP_AnimatedActor_Buyer_02`
- Animals booth child actor: `/Game/Gameplay/Character/AI/NPC/Merchant/Merchant_Buyer/BP_AnimatedActor_Buyer_01`
- Visual donor mesh: `/Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Meshes/SK_Drowned_Male_01`
- Visual donor material: `/Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Materials/MI_Drowned_Male_Medium`
- Optional animation class: `/Game/Character/Animation_Blueprints/Human/Regular/Drowned/ABP_Drowned`
- Composite params: `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_CompositeMeshComponentParams`, `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_BodyTypesParams`, and `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_MorphParams`.

Test order:

1. Install only the `TradeNetworkDrownedMerchantVisual` lab harness when testing the TradeNetwork Drowned Merchant visual module.
2. Load or place one trader booth.
3. Queue `tn cockpit`, then the matching `tn report-resources`, `tn report-food`, or `tn report-animals`; confirm the live buyer is `BP_AnimatedActor_Buyer_03`, `BP_AnimatedActor_Buyer_02`, or `BP_AnimatedActor_Buyer_01` and that the `Mesh` component is reported.
4. Queue the matching `tn apply-*` command and confirm the `mesh-step-begin/end` lines finish without a crash; if the booth shows a drowned visual, also confirm no aggro, target lock, health bar, combat audio, loot, blocking collision, or pathing behavior.
5. If the world booth still shows a human, do not enable rebuild/material/composite settings yet; queue `tn handoff` and inspect the mesh-step breadcrumbs first.
6. Open trade only after the world-booth apply is stable and confirm stock/prices remain unchanged. If the trade-window portrait still shows the human/pirate, queue `tn portrait` while that screen is open to capture the read-only UI route.
7. Queue `tn restore` and confirm current-run visual restore.
8. Repeat for Food, Animals, and Resources with the matching target-specific commands.
9. Queue `tn handoff`, then use Workbench Logs > Copy + Prepare Analysis.

Follow-up after proof:

- If the UE4SS proof passes, build a cooked Blueprint override only when the toolchain can safely override the three passive buyer actor defaults in place.
- Keep POI trade-post merchants deferred because their visuals are placed through `POI_Trade_*` `R5POIBitActor.Class` entries and are a separate target family.

## Workbench Research Request - 2026-05-17

Initial local dossier:

```text
_analysis/WindroseAssetLibrary/requests/20260517-031620-TradeNetwork_vendor_markets.md
```

Initial result:

- The new request tool ran successfully and gathered existing TradeNetwork notes, Workbench standards, recent log evidence, and related local research.
- Static asset matches were not available because the configured local FModel evidence root did not exist: `C:\Users\Brian\OneDrive\Documents\Mod workbench\FModel\Output\Exports\R5`.
- No relationship seeds could be inferred until targeted FModel exports are restored or re-exported.

Corrected result:

```text
localEvidenceFModelRoot: C:\Users\Brian\OneDrive\Documents\New project\FModel\Output\Exports\R5
requestDossier: _analysis/WindroseAssetLibrary/requests/20260517-034424-TradeNetwork_vendor_markets.md
requestJson: _analysis/WindroseAssetLibrary/requests/20260517-034424-TradeNetwork_vendor_markets.json
refinedRouteDossier: _analysis/WindroseAssetLibrary/requests/20260517-035745-TradeNetwork_outpost_trader_route.md
refinedRouteJson: _analysis/WindroseAssetLibrary/requests/20260517-035745-TradeNetwork_outpost_trader_route.json
```

- At the time of this request, ignored Workbench settings pointed at the private local FModel evidence root in `C:\Users\Brian\OneDrive\Documents\New project\FModel\Output\Exports\R5`.
- The request was rerun after the path fix and produced static matches.
- Useful exact hits include `TradeOutpost`, `TradeContact`, `ClayT01`, `CraftTrade`, `DA_CraftParams_Trade`, `R5BLLootParams`, `contract`, `unlock`, and `vendor`.
- Broad content terms such as `package`, `stock`, and `recipe` are noisy because Unreal JSON metadata repeats those words. Refined follow-up searches should use exact asset fragments such as `TradeOutpost`, `Trader_Resources`, `DA_CraftParams_Outpost`, `WBP_CraftTrade_Outpost`, `RecipeOutpostProgression`, and `RecipeLootUnlock`.
- The refined route dossier ranks the trader building items, outpost UI, progression/unlock scenarios, `BP_R5HUD` route references, `TradeContract` icon, and ObjectInspector cache references above generic matches.

## External Reference Lessons

Public reference: Nexus Mods Windrose mod 119, `Enhanced Merchant`, by christianwidjaya. Observed public page state on 2026-05-17: version 3, last updated 2026-05-11.

Use this reference only for design and risk lessons. Do not copy, unpack, redistribute, or reupload the author's files.

Useful lessons for TradeNetwork:

- The relevant system may be the permit-based base market or contract merchant, not just a generic NPC vendor.
- Replacing existing market/contract entries is safer than adding unproven new entries, because removal behavior and save references must be proven.
- Delivery timers, package/container items, and opened-result quantities are separate targets and should be mapped separately.
- Boss/progression gates can affect whether materials are legal to list before or after specific unlocks.
- Unopened package/container stacks may behave differently after update or uninstall, so the test plan must record before-opened and after-opened states.
- Merchant-listing mods are likely to conflict with other merchant, recipe, loot, localization, or building-name overrides.

TradeNetwork design consequence:

- First build target should be one tiny replacement of an existing Trade Outpost or trade/contract row, not a new row.
- First build should keep the original entry's unlock/progression behavior unless the field is identified and intentionally changed.
- Any bundle/container target needs a separate record for the sold container, opened output, output quantity, and whether unopened stacks survive uninstall or update.

## Currency And Character Editor Target Strengthening - 2026-05-17

Source notes:

```text
_analysis/windrose-character-editor-tool-analysis-2026-05-16.md
_analysis/windrose-currency-target-catalog-2026-05-16.md
mods/TradeNetwork/notes/currency-and-character-editor-targets.md
```

Confirmed mapping evidence:

- Piastre item path: `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02`.
- Guinea item path: `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03`.
- Recipe/data leads: `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy` and `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy`.
- Character Editor save-facing currency stacks use `item.itemParams` and integer `count` under `character.inventory.modules[].slots[]` and `ships[].inventory.modules[].slots[]`.

TradeNetwork design consequence:

- Treat Character Editor output as private target-mapping evidence only.
- Do not use save mutation, Character Editor `PUT`, or manual currency injection as the TradeNetwork release route.
- Do not assume a single wallet. The first purchase proof must record whether the cost comes from Piastre, Guinea, another DID item, a wallet-like component, or a recipe cost field.
- Do not normalize, merge, top up, or bulk-edit duplicate currency stacks.
- Do not touch ship inventory unless the exact purchase route proves ship inventory is the source inventory.
- Agent `health`/`diff` can be used before and after a controlled trade test to prove no unintended inventory/fact/recipe change, but raw Agent exports and presets stay local-only.

Implementation consequence:

- `TradeNetworkScout` v003 now includes the currency item paths, buy recipe leads, `itemParams`, `count`, slot/module/stack terms, and reward/loot/chest rule names.
- The economy package remains blocked until the first tiny purchase target proves the price item, quantity field, source inventory group, output inventory group, authority route, save/reload behavior, uninstall behavior, duplicate-stack behavior, and ship-inventory behavior.

## Planned Workspace

```text
mods/TradeNetwork/
  manifest/
    mod.json
  README.md
  CHANGELOG.md
  source/
  stage/
  dist/
  sessions/
  notes/
    classification-and-plan.md
    asset-name-relationship-targets.md
```

## Implementation Gate

Do not build installable economy files until these are known:

- Confirm the Trade Outpost/resource trader is the player-facing surface, or document if permit/contract market is actually the surface.
- One existing stock/list owning source with exact editable fields.
- One item price or trade-value source.
- Whether purchase prices use Piastre, Guinea, another DID currency item, a wallet-like component, or a recipe cost field.
- Exact cost item path, cost quantity field, cost source inventory group, and output inventory group for the first test purchase.
- Duplicate currency stack behavior, with no merge/top-up/normalization behavior introduced by TradeNetwork.
- Proof that ship inventory remains unchanged unless the selected trade route explicitly uses it.
- Save/reload proof from a controlled throwaway test without committing raw save dumps or private save paths.
- Exact cooked vendor/shop stock paths.
- Exact item price or trade-value data paths.
- Whether quantities are defined per vendor row, item stack, recipe output, or another table.
- Whether the target is the Trade Outpost/resource trader route, permit market, contract market, generic merchant, or other trade UI route.
- Whether the intended first change can replace an existing row instead of adding a new entry.
- Whether the item has progression, boss, recipe, permit, or discovery flag requirements.
- Whether package/container outputs are involved, and if so which output asset opens into the final goods.
- Whether vendor purchases are host/server authoritative, client-side, or dedicated-server relevant.
- Which popular/current mods touch the same vendor, shop, item, recipe, or economy targets.
- One tiny vendor test target suitable for a first build.

Current manifest `files` entries are only for the staged TradeNetwork Drowned Merchant visual module lab harness. `sourceAssets` may list candidate discovery paths, but those entries are not build-approved economy files until their fields, relationships, and one tiny target are proven.

## Discovery Pass 1

Goal: prove the smallest complete vendor-purchase path before touching build files.

Required findings:

- Vendor or trade surface: strongest current route is the Trade Outpost/resource trader path, not the generic merchant alone.
- Vendor/building assets: linked readable exports found for `/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Resources`, `/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Food`, and `/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Animals`, all class `R5BuildingItem`.
- Runtime actor/UI route: linked readable exports found for `/Game/Gameplay/Building/BuildingEmployees/BP_BuildingBlock_Employee_Trader_Resources`, `/Game/UI/System/HFSM/OverlayUI/Meta/Craft/BP_HFSM_Trade_Outpost`, `/Game/UI/META/Crafting/Trade/WBP_CraftTrade_Outpost_Screen`, and `/Game/UI/META/Crafting/Generic/DA_CraftParams_Outpost`.
- Vendor stock list: candidate chain found, `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources`, recipes under `/R5BusinessRules/Recipes/Economy/HandymanNew/`, candidate items creator `/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources`, and candidate loot/stock output table `/R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01`.
- Price or trade-value source: candidate found, `/R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01`; exact price/quantity fields are not readable in the current export set.
- Output or quantity source: candidate found, `/R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01`, class `R5BLLootParams` from prior runtime scout evidence; exact fields are not readable in the current export set.
- Progression/unlock sources: linked readable exports found for `/Game/Gameplay/Scenario/Player/RecipeOutpostProgression/SC_RecipeOutpostProgression_Giver` and `/Game/Gameplay/Scenario/Player/RecipeLootUnlock/SC_RecipeLootUnlock_Researcher`.
- Currency/cost proof: partially observed. Piastre and Guinea are confirmed save-facing item paths, and the 2026-05-20 Clay baseline observed character Piastre consumption with no ship inventory consumption for that order. The Trade Outpost purchase path still needs proof of exact cost item, cost quantity field, source inventory group, output inventory group, and duplicate-stack behavior. Clay is a vanilla purchase baseline rather than the first item TradeNetwork needs to add.
- Authority proof: unresolved. Static exports show trade UI and replicated UI/marker evidence, but not the authoritative purchase validation path.
- Vanilla baseline target: Clay, `/R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01`, paired with `/R5BusinessRules/InventoryItems/Consumables/SeaTrade/DA_CID_TradeOutpost_ClayT01`. The first controlled baseline proved character Piastre consumption, no ship inventory consumption for that order, timed delivery, cargo pickup, and box opening by project-owner observation. Use follow-up tests to prove duplicate stack behavior, exact fields, save/reload, and purchase authority before choosing the first actual replacement/addition target.

Output:

- Add exact candidate paths to `manifest/mod.json` `sourceAssets`.
- Add relationship records to `notes/asset-name-relationship-targets.md`.
- Keep confidence at `candidate` until static links or runtime evidence justify promotion.

Discovery Pass 1 status: strengthened but still blocked from build. The exact outpost UI, trader building, progression, and unlock assets are linked from readable exports, and the 2026-05-20 TradeNetworkScout pass runtime-confirmed the core R5BusinessRules classes and top-level fields for the Clay recipe, Clay item, Clay loot/output table, Resources contact/build/items-creator path, and Piastre/Guinea item/buy recipe targets. The exact cost item, cost quantity, result item/container, loot output entry, recipe-list entries, duplicate currency stack behavior, save/reload behavior, and purchase authority remain unresolved. Clay is now framed as an existing default sale/comparator, not as an added-stock proof. Do not build yet.

## Public Catalog Cross-Check - 2026-05-20

Source note:

```text
_analysis/windrose-public-modding-research-update-2026-05-20.md
```

Public-source status: `community-claim` until locally proven against the current installed build.

Useful WindrosePlus catalog findings:

- Public `items_full.json` and `item_usage.json` from WindrosePlus contain an 840-item catalog snapshot generated 2026-05-08.
- The catalog lists 35 `DA_CID_TradeOutpost_*` container items and 140 `DA_RD_CID_TradeOutpost_*` recipes.
- All 140 Trade Outpost recipes found in that catalog use `durationSeconds=4200`.
- Station split in the public catalog: Resources trader `28` recipes, Food trader `68`, Animals trader `44`.
- Clay public-catalog route:
  - `DA_CID_TradeOutpost_ClayT01`, tag `ConsData.SeaTrade.TradeOutpost.ClayT01`, description says the crate opens into 50 Clay.
  - `DA_RD_CID_TradeOutpost_ClayT01_01`: 10 Piastre -> 1 Clay crate.
  - `DA_RD_CID_TradeOutpost_ClayT01_02`: 20 Piastre -> 2 Clay crates.
  - `DA_RD_CID_TradeOutpost_ClayT01_05`: 50 Piastre -> 5 Clay crates.
  - `DA_RD_CID_TradeOutpost_ClayT01_10`: 100 Piastre -> 10 Clay crates.
- `DA_DID_Misc_TradeContact_Resources` appears as a 100 Piastre vendor purchase and as a construction input for `DA_BI_Employee_Trader_Resources` through `DA_RD_BuildObject_TradeOutpost_Resources`.
- Food and Animals trade contacts have parallel public-catalog construction routes.
- Public catalog currency exchange leads match current Workbench leads: `DA_RD_Guinea_Buy` and `DA_RD_Piastre_Buy`.

Design consequence:

- Use the public catalog as a narrowing/index source before more runtime scouting, not as release evidence.
- Next scout/export pass should verify the catalog's exact fields locally instead of broad-scanning for whether the relationships exist.
- The next TradeNetwork helper can produce a candidate table by joining public catalog facts with local FModel/runtime evidence, but it must not copy public catalog JSON, icons, third-party files, or raw game assets into this repo.

## TradeOutpost Evidence Pipeline - 2026-05-21

Matrix note:

```text
mods/TradeNetwork/notes/tradeoutpost-evidence-matrix.md
```

Decision:

- Treat Clay as the comparator for proving the Trade Outpost transaction path, package override path, stacks, delivery, and save/reload behavior.
- Do not select a player-facing TradeNetwork gameplay change until the Clay comparator has exact local field proof plus package proof.
- Keep the Drowned Merchant visual module separate from the economy evidence lane; it remains TradeNetwork-owned lab-only visual evidence and does not move the economy package toward release.
- Keep public catalog facts as `community-claim` rows in the matrix, never as release proof or raw copied data.

Pipeline gates:

- Exact cost/result/timer/output fields.
- Local package override behavior.
- Currency source and before/after inventory behavior.
- Ship inventory behavior.
- Duplicate-stack behavior.
- Delivered cargo and opened-container behavior.
- Save/reload behavior.
- Host/client or authority boundary.

## TradeNetworkScout Runtime Pass - 2026-05-20

Session summary:

```text
mods/TradeNetwork/sessions/2026-05-20_TradeNetworkScout_runtime_asset_pass/summary.md
```

Result:

- `F5` confirmed target classes and top-level fields for the Clay recipe/item/loot table, Resources trade contact/build recipe/items creator, Piastre/Guinea items, Piastre/Guinea buy recipes, and trader building items.
- `F6` found the live outpost craft route: `DA_CraftParams_Outpost`, `R5ItemGroupRecipeListVM`, `R5ItemGroupCraftVM`, `R5CraftQueueVM`, and `R5CraftHandlerComponent` on trader and trade actors.
- `F7` ended cleanly but did not produce authority evidence because class enumeration was unavailable.
- Some static `LoadAsset` calls for UI/scenario assets failed from a game-thread restriction, while the live scan still found `DA_CraftParams_Outpost`.
- No new crash dump appeared after the scout run.

Design consequence:

- Build remains blocked, but the target list is no longer just cache/path evidence.
- Next code/testing slice should be a narrow struct-entry expansion pass for the runtime-confirmed objects, not a broad scan.
- Do not run duplicate-stack, save/reload, or authority baseline testing until the field reader can identify the exact `RecipeCost`, `RecipeResult`, `LootData`, `RecipesLists`, and `CraftInventoriesData` values involved.
- TradeNetworkScout v006 implements the next source-only progression comparison through `tns progress`, keeps the exact-field pass on `tns exact` for already-known objects, removes prerelease hotkeys, and leaves the broad authority class hunt disabled unless a later review explicitly re-enables it.

## Clay Economy Baseline - 2026-05-20

Run a no-mod/default-economy Clay purchase baseline before building any economy package.

Purpose:

- Confirm the actual player-facing purchase surface for an existing default sale.
- Prove whether the purchase consumes Piastre, Guinea, another DID item, a wallet-like value, or recipe cost fields.
- Observe duplicate currency stack behavior without merging, normalizing, topping up, or editing stacks.
- Record whether ship inventory changes or remains untouched.
- Look for purchase authority evidence from logs, UI route, host/client behavior, or bounded read-only scouts.

Clay remains useful because it is already available by default. That makes it a safe comparator for the transaction path, not the first TradeNetwork item to add.

Update after the first controlled Clay baseline:

- Session summary: `mods/TradeNetwork/sessions/2026-05-20_TradeNetwork_clay_order_baseline/summary.md`.
- Player observed a Clay purchase consumed Piastre from character inventory and did not consume ship inventory currency.
- The order showed a 70-minute timer/current-state panel.
- Delivered cargo arrived back in the trader UI and was taken there.
- The Clay box opened successfully.
- The visual helper logs do not contain before/after currency stack, ship inventory, or authority evidence because that helper is not an economy scout.
- User-provided screenshot showed the Natural Resources merchant order UI has an `Available orders` list, `Order size` choices, a delivery timer, an `Another order in progress` blocker, and a `Current state` panel for en-route cargo. This means the default route is a timed order/container flow, not instant item delivery.
- User observation for Clay: delivered cargo arrives back in the trader UI as boxes. One Clay box opens into 50 Clay and currently appears as a stack of 40 plus a stack of 10; ordering 10 boxes yields 50 Clay each time a box is opened. Treat the 40/10 split as a likely stack-cap clue until a dedicated baseline confirms it.
- Follow-up proof still needs read-only before/after stack evidence, duplicate-stack coverage, save/reload evidence, and authority evidence.

## Targeted Export Or Struct Inspection Needed

Before creating staged economy files, inspect, re-export, or runtime-expand these exact assets. The first scout pass has confirmed several classes and top-level fields, but exact struct entries still need to be readable:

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

The export goal is to identify the owning stock relationship, purchase cost fields, output quantity fields, build/progression gates, and whether the clay `_01` recipe is a safe default-sale comparator for the first transaction-path test.

Currency comparison exports or runtime target checks:

- `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02`
- `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03`
- `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy`
- `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy`

## Runtime Scout Pass

Approved lab-only scout: `TradeNetworkScout`.

Run order:

1. Install only the scout folder into UE4SS as a lab helper.
2. Open a controlled local/private session.
3. Run `tns progress` with the target merchant UI open when comparing fresh, normally progressed, and edited-save merchant recognition.
4. Run `tns assets` near/after opening relevant trade UI if exact context is needed; this attempts to resolve the target assets, including Piastre/Guinea items and buy recipe leads, and prints filtered properties/functions.
5. Run `tns objects` with the buy/trade UI open; this scans loaded trade/list/market/contract/inventory/currency objects.
6. Run `tns exact` once; this runs the exact-field scout for `RecipeCost`, `RecipeResult`, `LootData`, `RecipesLists`, `CraftInventoriesData`, output inventory, and related known-target fields.
7. Run `tns disable` if the scan becomes noisy, slow, or suspicious; this disables further scans for the current run.
8. Copy `TradeNetworkScout.log` and `UE4SS.log`, search for `[TradeNetworkScout]`, `runtime-hotkeys disabled`, `hotkeys=removed`, `console-event`, `begin`, `end`, `warning`, `skip`, and `disabled scans`, then update the relationship notes.

Stop conditions:

- Do not run repeated broad scans if the log becomes noisy or slow.
- Do not change `LOAD_TARGET_ASSETS` or scan caps upward until the first run is reviewed.
- Do not set `ENABLE_AUTHORITY_COMMAND=true` until the exact-field output is reviewed.
- Do not build staged files from scout output until the candidate fields and one tiny test row are reviewed.
- If a warning, crash, or missing end marker appears, record the last marker and narrow or retire that scan before retrying.
- If the v005 drowned visual apply path crashes or lacks an end marker, keep composite params, material override, render refresh, and rebuild disabled. Test only the mesh-first route until the session evidence says otherwise.

## Release Gate

TradeNetwork cannot move beyond `lab` until:

- `sourceAssets` lists exact cooked paths.
- `files` lists every staged/installable file.
- An install session proves files are copied and removable.
- A gameplay test session proves vendors sell the intended items at intended prices/quantities.
- Rollback removes the package cleanly.
