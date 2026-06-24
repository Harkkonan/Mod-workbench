# TradePost FModel Export Findings

Date: 2026-06-23

Scope: FModel JSON exports for Galen dialogue, faction quest subgraphs,
trade-post POIs, trade-post building items, and trade crafting UI widgets.

## Local Files

- `.research/fmodel-exports/galen-market-start/R5/Content/Gameplay/Scenario/Dialogues/NPC/Galen/`
- `.research/fmodel-exports/galen-market-start/R5/Content/Gameplay/Scenario/Player/FactionQuests/`
- `.research/fmodel-exports/galen-market-start/R5/Content/Gameplay/POI/TradePost/`
- `.research/fmodel-exports/galen-market-start/R5/Content/UI/META/Crafting/Trade/`

The raw JSON exports stay under `.research/` and are local-only.

## Verified

- Additional Galen dialogue exports were copied locally. They reference Galen's
  first-meet, main dialogue, About Doctors and Secrets, Residents of Tortuga,
  and supporting dialogue-part graphs.
- Galen dialogue exports reference existing quest assets and small normal
  rewards, including healing potion and coffee. They do not directly reference
  `TradeContact`, `FactionSign`, `CoinPiastre`, or the trade-post recipe data.
- The Galen Residents of Tortuga subgraph references:
  - `/Game/Gameplay/Scenario/Player/FactionQuests/ResidentsOfTortuga/DA_QP_FactionQuest_ResidentOfTortuga_Sub04`
  - `/Game/Gameplay/Scenario/Player/FactionQuests/ResidentsOfTortuga/DA_QP_FactionQuest_ResidentOfTortuga_Sub05`
- The faction quest subgraph exports list quest-param assets for Brotherhood,
  Buccaneer, Residents of Tortuga, and Smugglers. This proves the quest-param
  asset families but not their reward or reputation values.
- `POI_Trade_Civilians_ReputationTrader_01` contains:
  - actor class `/Game/Gameplay/Character/AI/NPC/FactionActors/TortugaCitizen/AnimatedActor/BP_AnimatedActor_TortugaCitizen_Merchant_04`
  - building item `/Game/Gameplay/POI/TradePost/Civilians/DA_BI_Trade_Civilians1_PlayerBuys_02`
- `POI_Trade_Smugglers_ReputationTrader_01` contains:
  - actor class `/Game/Gameplay/Character/AI/NPC/FactionActors/Smugglers/AnimatedActor/BP_AnimatedActor_Smugglers_Merchant_01`
  - building item `/Game/Gameplay/POI/TradePost/Smugglers/DA_BI_Trade_Smugglers1_PlayerBuys_02`
- The trade-post building-item exports prove the next data layer:
  - Civilians `PlayerBuys_02` -> `/R5BusinessRules/Production/ItemsCreator/TradeCivilians/DA_IC_Trade_Civilian1_PlayerBuys_02`
  - Civilians `PlayerSells` -> `/R5BusinessRules/Production/ItemsCreator/TradeCivilians/DA_IC_Trade_Civilian1_PlayerSells`
  - Civilians `PlayerSells_02` -> `/R5BusinessRules/Production/ItemsCreator/TradeCivilians/DA_IC_Trade_Civilian1_PlayerSells_02`
  - Smugglers `PlayerBuys_02` -> `/R5BusinessRules/Production/ItemsCreator/TradeSmugglers/DA_IC_Trade_Smugglers1_PlayerBuys_02`
  - Smugglers `PlayerSells` -> `/R5BusinessRules/Production/ItemsCreator/TradeSmugglers/DA_IC_Trade_Smugglers1_PlayerSells`
  - Smugglers `PlayerSells_02` -> `/R5BusinessRules/Production/ItemsCreator/TradeSmugglers/DA_IC_Trade_Smugglers1_PlayerSells_02`
- Equivalent `PlayerBuys_02`, `PlayerSells`, and `PlayerSells_02` ItemsCreator
  paths were also verified for Brethren and Bucaneers.
- The trade crafting UI exports reference `R5BLProductionReputationParams`.
  The sell detail widget also references `GetResultBlackboardValuesToAdd`.
  This supports the current theory that recipe exports can reveal reputation
  blackboard keys and reputation amounts.
- The active FModel output folder did not contain `R5BusinessRules` JSON
  exports for the ItemsCreator or recipe assets during this pass.

## Inferred

- The latest exports stop one layer above the exact recipe/reputation math.
  They prove which `ItemsCreator` assets to export next.
- `PlayerSells` or `PlayerSells_02` is still the best candidate for faction
  sign turn-ins. `PlayerBuys_02` is still the best candidate for market/contact
  purchases. Both need recipe-list proof from the ItemsCreator exports.
- The Civilians route is plausibly the internal route for the Tortuga market
  start, but this still needs display text, faction param, or quest proof before
  the mod treats it as confirmed.

## Unknown

- Exact recipe lists inside the Civilians and Smugglers ItemsCreator assets.
- Exact faction-sign sell recipe cost, result, blackboard key, and amount.
- Exact trade-contact buy recipe costs and reputation requirements.
- Exact production reputation params and level thresholds.
- Whether `ReputationTrader_01` opens the buy path, sell path, or a combined UI
  route in gameplay.
- Exact player-facing label for `NPC_Name_Merchant_PlayerBuys_02`,
  `NPC_Name_Merchant_PlayerSells`, and `NPC_Name_Merchant_PlayerSells_02`.

## Next Export Targets

In FModel, export these from `R5BusinessRules/Production/ItemsCreator/`:

- `TradeCivilians/DA_IC_Trade_Civilian1_PlayerBuys_02`
- `TradeCivilians/DA_IC_Trade_Civilian1_PlayerSells`
- `TradeCivilians/DA_IC_Trade_Civilian1_PlayerSells_02`
- `TradeSmugglers/DA_IC_Trade_Smugglers1_PlayerBuys_02`
- `TradeSmugglers/DA_IC_Trade_Smugglers1_PlayerSells`
- `TradeSmugglers/DA_IC_Trade_Smugglers1_PlayerSells_02`

After those export cleanly, export the recipe and reputation-param assets listed
inside them, especially:

- `/R5BusinessRules/Recipes/Economy/TradeGoods/DA_RD_DID_Reputation_FactionSign_01_Civilians_Sell`
- `/R5BusinessRules/Recipes/Economy/TradeGoods/DA_RD_DID_Reputation_FactionSign_01_Smugglers_Sell`
- `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_DID_Misc_TradeContact_Food_Buy`
- `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_DID_Misc_TradeContact_Resources_Buy`
- `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_DID_Misc_TradeContact_Animals_Buy`
