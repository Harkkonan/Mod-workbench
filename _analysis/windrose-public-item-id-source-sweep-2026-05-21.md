# Windrose Public Item ID Source Sweep - 2026-05-21

Purpose: preserve the 2026-05-21 public-source and game-property sweep as a portfolio-wide research note. This is a follow-up to `_analysis/windrose-public-modding-research-update-2026-05-20.md`, which first made WindrosePlus a durable Workbench lead.

Evidence labels:

- All public repos, public DB pages, public wiki pages, and third-party mod notes in this file are `community-claim` unless a row explicitly says otherwise.
- Live public counts are also `volatile-web-count`.
- Local Workbench notes, manifests, sessions, and FModel-derived request dossiers remain the only local Workbench evidence cited here.
- No public source in this sweep changes a release state, package route, behavior claim, mod rule, or safety rule without later local proof.

## Discovery Story

This sweep began in chat as a narrow question about game item identification repos and TradeNetwork terms. The first effective scout found [HumanGenome/WindrosePlus](https://github.com/HumanGenome/WindrosePlus), especially its public `server/web/catalog/v1/` catalog files. That discovery was important enough that the Workbench recorded it on 2026-05-20 in `_analysis/windrose-public-modding-research-update-2026-05-20.md`.

The 2026-05-20 note was useful, but it was still TradeNetwork-heavy: Piastre, Guinea, Trade Outpost, and Clay were the center of gravity. The next chat request corrected the scope. The user asked for a broader review, including Drowned, AlphaGoat, boarding/reward, currency/UI, pickup/loot, and any useful game property data from verified public sources. This note is that redo.

Process note: chat context is used here only to explain how the research moved from "we found WindrosePlus" to "portfolio-wide public source sweep." It is not used as game-property evidence.

## Sweep Boundaries

- Quarantine root: `%TEMP%\windrose-public-source-sweep-20260521\`.
- Workbench status before and after quarantine clones: clean `main...origin/main`; the repository was unchanged by downloads.
- Downloads were shallow Git clones only, outside tracked Git.
- Raw third-party catalogs, icons, paks, IoStore sidecars, binaries, generated packages, saves, and extracted asset bodies were not copied into the Workbench repo.
- The local asset-library cross-check ledger for this pass is `_analysis/WindroseAssetLibrary/requests/20260521-public-source-property-crosscheck.md`; that directory is ignored and remains local-only.

## Public Web Leads

Checked: 2026-05-21.

| Source | What it exposed | Evidence label | Reviewer action |
|---|---|---|---|
| [WindrosePlus GitHub](https://github.com/HumanGenome/WindrosePlus) | Source code, config, `items_full.json`, `item_usage.json`, resource zones, icon manifest, entity stats config. | `community-claim` | Strong usable lead; inspect source/data only, do not copy icons/assets. |
| [Windrose Items at gaming.tools](https://windrose.gaming.tools/items) | Public items/categories, Windrose version `0.10.0`, page last updated 2026-04-25. | `community-claim`, `volatile-web-count` | Web lead only; use for name discovery, not proof. |
| [Windrose DB](https://windrose-db.com/) | Public database reporting Windrose `v0.10.0.6.213-f90b3bc1`, 1,066 items, 943 building parts, 1,843 recipes on this check. | `community-claim`, `volatile-web-count` | Strong public cross-check lead; counts differ from other sites, so treat as version/scope dependent. |
| [Windrose Wiki item index](https://windrosewiki.org/database/items/all) | Public item index reporting 976 items and category counts. | `community-claim`, `volatile-web-count` | Useful name/category lead; not source proof. |
| [Windrose Wiki home](https://windrose.wiki/) | Public wiki landing page. | `community-claim` | Low-detail lead in this pass. |

## Candidate Ledger

Checked: 2026-05-21. Commit SHAs are from the quarantine clones.

| Candidate | Commit or page version | Source type | Inspected files | Risk flags | Source-policy action |
|---|---:|---|---|---|---|
| [HumanGenome/WindrosePlus](https://github.com/HumanGenome/WindrosePlus) | `367f7ba520c1dfae4526f3a5ea1e669823fdb1fa` | Server mod framework plus public catalog | JSON catalog, item usage, resource zones, INI configs, docs | 588 `.webp`, 17 `.png`, generated catalog data | Usable lead. Do not copy icons or catalog bodies into tracked Git. |
| [KeplerXG/WIM-Windrose-Inventory-Manager](https://github.com/KeplerXG/WIM-Windrose-Inventory-Manager) | `c3b26d8b74b89762892b3a95b1e1d5ef987126de` | Inventory/save editor with SQLite item DB | C#/Python source, `windrose_items.db` schema and selected rows | SQLite DB includes icon PNG blobs; repo text mentions decompiled/source-disclosed routes | Local-only inspect; use distilled row/path facts only. |
| [RimmyCode/Windrose-Save-Editor](https://github.com/RimmyCode/Windrose-Save-Editor) | `bad30b51f33c67c0aed7ed48efb7834d2c24fa2f` | Save editor plus item ID HTML | Python source, `Item ID Database.html`, optional FModel path list | Bundled RocksDB `.dll`/`.so`; item database is third-party extracted reference | Local-only inspect; useful path/name lead. |
| [ltroylove/windrose-mod-tool](https://github.com/ltroylove/windrose-mod-tool) | `8ba1441088a69008d22bef4a79b0161208921b29` | Mod tool plus extracted JSON docs | Docs, Python source, extracted JSON paths | Initial checkout hit Windows path-length errors until `core.longpaths=true`; includes extracted game JSON and `repak` binaries | Local-only inspect. Use paths/class names carefully; do not treat MoreStacks-derived values as vanilla baselines. |
| [themelektaus/windrose-quartermaster-mod](https://github.com/themelektaus/windrose-quartermaster-mod) | `525bd53754843c78d1c009ba308d1d628f81c005` | Data-pak configurator/build pipeline | C# endpoints, README, docs, patcher source | Embedded/source-tree `.usmap`/asset references, `.uasset`/`.uexp`, generated package workflow | Usable source lead with caution; do not vendor assets/tools. |
| [Mancavegaming/admiral-admin](https://github.com/Mancavegaming/admiral-admin) | `1a277e7b1506db0777c3e82d70bd3381fa246e36` | WindrosePlus admin panel and spawn-item sidecar | README, changelog, C++/Lua/Python source | Save-file/RocksDB mutation claims; high save-risk workflow | Lead for inventory architecture only; not a Workbench mutation route. |
| [Raelaziel/APO_KillEXPMod](https://github.com/Raelaziel/APO_KillEXPMod) | `a708cc2148528ad26d2e02f13cbdf3dad4a05750` | UE4SS Lua kill EXP mod | Lua source and `exp_rules.json` | Includes `.pak` and UE4SS `.dll` files; no license found locally | Inspect config/source only; skip binaries/pak. |
| [Claire1940/windrosewiki_wiki](https://github.com/Claire1940/windrosewiki_wiki) | `c83031f15dc4855ed6d26b97b8fb81b1920b8a3c` | Wiki source | MDX/MD/TS/JSON content | Some images/log files | Web/wiki lead, not strong property proof. |
| [dereknorrbom/Windrose-Modding](https://github.com/dereknorrbom/Windrose-Modding) | `913bfab063df0618e1380c4f57b29528e601f3d9` | Modding monorepo/toolkit/examples | Docs, recipes, JSON, Python/PowerShell | Tool binaries under `modding_tools/bin` | Local-only inspect; useful loot-bounty workflow lead. |
| [frendan-braser/Windrose-Modding](https://github.com/frendan-braser/Windrose-Modding) | `03db6dd230e6f3955de7146dd931c2f4e08449f6` | Learning-focused modding workspace | Docs, recipes, JSON, Python/PowerShell | Tool binaries under `modding_tools/bin` | Local-only inspect; useful goat/crab/loot workflow lead. |
| [UberMorgott/ShareShip](https://github.com/UberMorgott/ShareShip) | `8bd18e66a83e236e21d6aade60d2c585cf2bed99` | Cooked-asset ship-management override | README, changelog, build notes | Ships `.pak`, `.ucas`, `.utoc`, `.uasset`, `.uexp` | Skip as item source; web-only compatibility and ship interaction evidence. |
| [UberMorgott/Windrose-Modding-Toolkit](https://github.com/UberMorgott/Windrose-Modding-Toolkit) | `7d07e7a7fb1f13a879f58f0980e47e7bc81c0478` | Tooling and reverse-engineering notes | Go/Python tools and Markdown notes | Tooling research, not item catalog | Usable tooling lead; not a game-property source. |
| [Solengleng/Windrose-Stack-Patcher](https://github.com/Solengleng/Windrose-Stack-Patcher) | `7e8b5744b0fd44364e1bcc721ff42fa51c2a1b7f` | Stack patcher | README/C++ source | 14 `.pak` files | Skip packaged outputs; source-only inspection if stack-route research resumes. |
| [Mr-Qaimaq/SellAllGoods](https://github.com/Mr-Qaimaq/SellAllGoods) | `fc08f7e861a57fa7150e84289497665f2809b078` | Small UE4SS Lua vendor mod | README/Lua | Low coverage for target terms | Low-priority lead for vendor/buyer UI hooks. |
| [indifferentbroccoli/windrose-server-docker](https://github.com/indifferentbroccoli/windrose-server-docker) | `b31c631f572d5de06f9410e76d71decedc7af3c6` | Dedicated server deployment | Shell/YAML/docs | Infrastructure only | Web/deployment lead only. |
| [shipstuff/windrose-self-hosted](https://github.com/shipstuff/windrose-self-hosted) | `1fd3a3810020839703505d4b93db4eb4f189dcb4` | Self-hosted server/deployment UI | Shell/YAML/Python/docs | Infrastructure only | Web/deployment lead only. |

## Portfolio Validation Matrix

Validation goal: strong candidates should be checked across active Workbench lanes. If a candidate only covers one lane, other lanes are `not applicable`, not failed.

| Candidate | Economy/item | Drowned | AlphaGoat | Currency/UI | Boarding/reward | Loot/pickup | Result |
|---|---|---|---|---|---|---|---|
| WindrosePlus | `Piastre`, `Guinea`, `TradeOutpost`, `Clay`, `DA_CID`, `DA_RD`, recipes/vendors | `Drowned_Naked`, `Drowned_Armored`, `Crab_Drowned`, Drowned loot items | `GoatF_Health`, `GoatF_MaxHealth`, `GoatM`, `GoatBig`, `CT_CharactersAttributes` | Coin item IDs and icon refs; no widget proof | `Boarding`, `LootTable`, ship crew gear items | `GoatHorn`, `Loot`, `Drop`, `Pickup` terms | Strongest broad source lead. |
| WIM Inventory Manager | Coin/item paths, TradeOutpost/Clay rows | Drowned item rows and one Drowned curve row | Not applicable for GoatF stats | `InventorySlot` source terms, coin rows | `Saber_Boarding_*` curve rows | `GoatHorn` rows, loot/drop text | Strong item DB lead with DB/icon risk. |
| Rimmy Save Editor | 1,268-item HTML database includes Piastre/Guinea/Clay | Drowned item rows | Not applicable except broad path leads | Coin paths and item tags | 31 Boarding matches | GoatHorn rows and FModel path list | Strong save/item lead with bundled binary risk. |
| ltroylove mod tool | DA item path examples and stack categories | Drowned loot tables under extracted JSON | GoatF loot tables | `R5BLInventory` and inventory docs | Boarding difficulty/config terms | GoatHorn, loot table, pickup paths | Useful local-only source; values may be modded. |
| Quartermaster | Piastre hardcoded template and item endpoints | Drowned/loot term coverage | Goat term coverage only shallow | No WBP widget evidence | LootTable endpoint and `R5BLInventory` terms | `GA_Loot_AutoPickup`, `MagnetRadius`, pickup patcher | Strong tooling lead, not proof of Workbench behavior. |
| Admiral Admin | Item catalog and spawn architecture claims | Not applicable | Not applicable | Inventory architecture terms | `R5BLInventory_AddItemsRule`, `FR5BLReward`, reward path claims | `R5LootActor`, auto-pickup failure notes | High-risk architecture lead only. |
| KillEXPMod | Not applicable | `BP_Mob_Drowned_Naked_C`, `BP_Mob_Drowned_Armored_C`, `BP_Mob_Drowned_Spitter_C`, `BP_Mob_Crab_Drowned_C` | `BP_Mob_GoatF_C`, `BP_Mob_GoatM_C`, `BP_Mob_GoatMega_C` | Not applicable | Human/boarding crew target patterns | Not applicable | Good actor-pattern lead; skip binaries/pak. |
| ShareShip | Not applicable | Not applicable | Not applicable | Not applicable | Ship management, `Boarding.Loser`, `Boarding.SteeringProhibited`, owner-gate notes | Not applicable | Ship-interaction compatibility lead only. |
| Public DB/wiki sites | Names/categories/counts | Creature/page leads only | Name/page leads only | Names/categories only | Item/page names | Names/categories only | Useful public search leads, not source proof. |

## Distilled Property Leads

These are relationship leads, not proof that a mod works.

### Economy And Item Data

- WindrosePlus catalog snapshot reports `items_total=840`, generated 2026-05-08, with `recipeCount=1762`, `vendorCount=22`, and `itemsWithUsage=511`.
- WindrosePlus `items_full.json` has:
  - `did-misc-coin-piastre-t02`, display name `Piastre`, tag `ItemData.Misc.CoinPiastre.T02`, rarity `rare`, tier `2`.
  - `did-misc-coin-guinea-t03`, display name `Guinea`, tag `ItemData.Misc.CoinGuinea.T03`, rarity `rare`, tier `3`.
  - 35 `TradeOutpost` item matches, including `cid-trade-outpost-clay-t01` with tag `ConsData.SeaTrade.TradeOutpost.ClayT01`.
- WIM and Rimmy both independently expose:
  - `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02`
  - `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03.DA_DID_Misc_CoinGuinea_T03`
  - `/R5BusinessRules/InventoryItems/Consumables/SeaTrade/DA_CID_TradeOutpost_ClayT01.DA_CID_TradeOutpost_ClayT01`
- WIM/Rimmy show Piastre and Guinea as `Inventory.ItemType.Resource`, rarity `Rare`, category `Resource`, max stack/count `9999`, weight `0.0`, and keep-on-death true in Rimmy's HTML data.
- ltroylove's extracted MoreStacks-derived JSON shows the same item paths and `R5BLInventoryItem` class, but its `MaxCountInSlot` values are modded examples (`999900` for coins and `3000` for GoatHorn). Do not use those as vanilla baselines.

### Drowned

- WindrosePlus `windrose_plus.entities.default.ini` exposes `CT_CharactersAttributes` rows:
  - `Drowned_Naked_Health = 1760`, `Drowned_Naked_MaxHealth = 1760`, armor `0`, attack/defence `120`, fire weakness `0.4`.
  - `Drowned_Armored_Health = 2000`, `Drowned_Armored_MaxHealth = 2000`, armor `40`, attack/defence `140`.
  - `Crab_Drowned_Health = 1100`, `Crab_Drowned_MaxHealth = 1100`, attack/defence `120`.
- ltroylove exposes many Drowned mob loot-table filenames under `R5/Plugins/R5BusinessRules/Content/LootTables/Mobs/`, including `DA_LT_Mob_DrownedArmor_Final*` and `DA_LT_Mob_DrownedCrab_Final*`.
- KillEXPMod `exp_rules.json` exposes target-pattern leads:
  - `BP_Mob_Drowned_Naked_C`
  - `BP_Mob_Drowned_Armored_C`
  - `BP_Mob_Drowned_Spitter_C`
  - `BP_Mob_Crab_Drowned_C`
- Local Workbench cross-check: `mods/WR_DrownedEnemyDirector_v001/source/cooked-data/first-proof-drowned-naked-health.json` already targets `Drowned_Naked_Health` and `Drowned_Naked_MaxHealth`, with local evidence still required for package-load behavior.

### AlphaGoat

- WindrosePlus `windrose_plus.entities.default.ini` exposes `CT_CharactersAttributes` rows:
  - `GoatF_Health = 720`, `GoatF_MaxHealth = 720`, attack/defence `200`.
  - `GoatM_Health = 1520`, `GoatM_MaxHealth = 1520`, attack/defence `200`.
- ltroylove exposes GoatF loot-table filenames:
  - `DA_LT_Mob_GoatF_Final`
  - `DA_LT_Mob_GoatF_Bezoar`
  - `DA_LT_Mob_GoatF_Leather`
  - `DA_LT_Mob_GoatF_Meat`
- KillEXPMod exposes target-pattern leads:
  - `BP_Mob_GoatF_C`, `BP_Mob_GoatM_C`, `BP_Mob_GoatMega_C`.
- Local Workbench cross-check: AlphaGoat already has a first proof spec around `GoatF_Health` and `GoatF_MaxHealth`; public values only help confirm the target vocabulary.

### Currency And UI

- Public sources strongly confirm currency item IDs and paths, but did not validate `WBP_Currency_Item` or `WBP_Tooltip_Item` as deeply as local PTD notes.
- Keep `mods/PirateTreasureDelusion/` and `_analysis/windrose-currency-target-catalog-2026-05-16.md` as the main UI/widget evidence for Piastre/Guinea tooltip work.
- Public DB/wiki pages are useful for visible item names, category, rarity, and search terms, not for widget behavior.

### Boarding And Reward

- WIM `curve_data` exposes `Saber_Boarding_*` rows in `/Game/Gameplay/ItemsLogic/Weapon/Shared/CT_Weapon_GE_Values.CT_Weapon_GE_Values`.
- WindrosePlus and Rimmy expose `DA_EID_Ship_CrewPower_Blank_Base` as `Boarding Party Gear`.
- ShareShip build notes identify ship-management interaction targets:
  - `/Game/Gameplay/Interaction/Options/DA_InteractionOption_ShipManagement`
  - `/Game/Gameplay/Interaction/Params/Ship/DA_InteractionTarget_ShipSteeringWheel`
  - requirements including `R5Requirement_CanOpenShipManagement`, `R5IsTargetAliveRequirement`, and `R5Requirement_CommonTagBased` with tags `Boarding.Loser` and `Boarding.SteeringProhibited`.
- Admiral Admin's notes claim inventory reward/add flow names such as `R5BLInventory_AddItemsRule`, `R5BLInventory_AddItems`, and `FR5BLReward`; treat these as architecture leads only because the repo also documents failed give-item routes and save-file mutation.

### Loot, Pickup, Radius, Follow

- Quartermaster README/source describes `GA_Loot_AutoPickup`, `MagnetRadius`, and a pickup radius build route that patches `400 * multiplier` through a UAssetAPI/retoc path.
- WIM and Rimmy both expose `DA_DID_Resource_GoatHorn_T02`:
  - item tag `ItemData.Resource.GoatHorn.T02`
  - item type `Inventory.ItemType.Resource`
  - rarity `Common`
  - category `Resource`
  - max stack/count `30`
  - weight around `0.3000000119`
- WindrosePlus exposes both GoatHorn variants:
  - `cid-trade-outpost-goat-horn-t02`, tag `ConsData.SeaTrade.TradeOutpost.GoatHornT02`.
  - `did-resource-goat-horn-t02`, tag `ItemData.Resource.GoatHorn.T02`.
- ltroylove and the Windrose-Modding repos expose loot-bounty patterns for goat, crab, crocodile, wolf, boar, and other mob/resource tables. These are useful for path discovery but do not prove Workbench package behavior.

## Reviewer Decisions

- WindrosePlus remains the best broad public source lead because it covers item catalog, usage relationships, and entity stats in one repo.
- WIM and Rimmy are strong item/path corroborators, but their databases and save-editor context make them local-only inspect sources.
- ltroylove, Quartermaster, dereknorrbom, and frendan-braser are useful for tooling patterns and loot-table paths, but their extracted data and generated packages should stay quarantined.
- Admiral Admin is high-value for inventory architecture vocabulary and high-risk for save mutation. Do not adopt its spawn/save route without a separate safety review.
- KillEXPMod is useful for Drowned and Goat actor-pattern vocabulary; skip its binaries and pak.
- ShareShip is not an item-ID source, but it adds useful boarding/ship-management compatibility vocabulary.
- Public DB/wiki pages are search leads and count cross-checks only. Different public counts are expected because version, inclusion rules, and extraction scope differ.

## Next Sweep Additions

If the team continues this pass, use the same quarantine workflow and add:

- API-only metadata first for any repo containing paks, binaries, saves, asset blobs, or deep extracted JSON.
- Source-policy review before clone if a repo contains save editors, generated assets, or packaged mods.
- A lane-specific query per candidate instead of a single three-term validation:
  - economy/item: `Piastre`, `Guinea`, `TradeOutpost`, `Clay`, `DA_CID`, `DA_DID`, `DA_RD`.
  - Drowned: `Drowned_Naked`, `BP_Mob_Drowned`, `DA_LT_Mob_Drowned`.
  - AlphaGoat: `GoatF_Health`, `FT_SP_GoatF`, `CT_CharactersAttributes`.
  - currency/UI: `WBP_Currency_Item`, `WBP_Tooltip_Item`, `InventorySlot`.
  - boarding/reward: `Boarding`, `LootTable`, `FR5BLReward`, `R5BLInventory_AddItemsRule`.
  - pickup/loot: `Pickup`, `Drop`, `GoatHorn`, `R5Pickup`, `MagnetRadius`.

## Open Questions

- Which public candidate best matches the current installed local Windrose build after the 2026-05-17/2026-05-20 update window?
- Can local FModel or UE4SS confirm the WindrosePlus `GoatF` and Drowned `CT_CharactersAttributes` rows against the same build now installed?
- Which candidate's item count should the Workbench helper use as its external cross-check baseline: WindrosePlus 840, Windrose DB 1,066, Rimmy 1,268, WIM 1,074, or a local-only FModel export?
- Can a future helper safely join public catalog rows to local FModel exports without copying public catalog JSON or icons into tracked Git?
