# Bounty-Agent Runtime Dump Findings

Date: 2026-06-23

Scope: UE4SS object dump and CXX headers generated while interacting with the
player-facing bounty-agent route.

## Local Files

- `.research/dumps/bounty-agent-20260623-1659/UE4SS_ObjectDump.txt`
- `.research/dumps/bounty-agent-20260623-1659/CXXHeaderDump/`

The copied CXX dump contains 3,312 `.hpp` files. The object dump was copied
from the live UE4SS folder and kept under `.research/`, which is local-only.

## Verified

- No literal `Bounty` or `BountyAgent` names were found in the fresh object dump
  or CXX headers.
- The interaction loaded trade-post station assets for Civilians and Smugglers.
  The best internal candidates for the player-facing bounty-agent behavior are
  the `ReputationTrader` and `PlayerSells` assets.
- Candidate Civilians paths include:
  - `/Game/Gameplay/POI/TradePost/Civilians/POI_Trade_Civilians_ReputationTrader_01`
  - `/Game/Gameplay/POI/TradePost/Civilians/POI_Trade_Civilians_SignificanceTrader_01`
  - `/Game/Gameplay/POI/TradePost/Civilians/POI_Trade_Civilians_Seller_01`
  - `/Game/Gameplay/POI/TradePost/Civilians/BP_Trade_Civilians1_PlayerSells`
  - `/Game/Gameplay/POI/TradePost/Civilians/BP_Trade_Civilians1_PlayerSells_02`
  - `/Game/Gameplay/POI/TradePost/Civilians/BP_Trade_Civilians1_PlayerBuys_02`
- Candidate Smugglers paths include:
  - `/Game/Gameplay/POI/TradePost/Smugglers/POI_Trade_Smugglers_ReputationTrader_01`
  - `/Game/Gameplay/POI/TradePost/Smugglers/POI_Trade_Smugglers_SignificanceTrader_01`
  - `/Game/Gameplay/POI/TradePost/Smugglers/POI_Trade_Smugglers_Seller_01`
  - `/Game/Gameplay/POI/TradePost/Smugglers/BP_Trade_Smugglers1_PlayerSells`
  - `/Game/Gameplay/POI/TradePost/Smugglers/BP_Trade_Smugglers1_PlayerSells_02`
  - `/Game/Gameplay/POI/TradePost/Smugglers/BP_Trade_Smugglers1_PlayerBuys_02`
- The fresh dump again confirms the faction-sign item and sell recipes:
  - `/R5BusinessRules/InventoryItems/DefaultItems/Trading/DA_DID_Reputation_FactionSign_01`
  - `/R5BusinessRules/Recipes/Economy/TradeGoods/DA_RD_DID_Reputation_FactionSign_01_Civilians_Sell`
  - `/R5BusinessRules/Recipes/Economy/TradeGoods/DA_RD_DID_Reputation_FactionSign_01_Smugglers_Sell`
- `UR5BLRecipeData` contains `ResultBlackboardValuesToAdd`.
- `FR5BLRecipeBBValueData` contains `BlackboardKey` and `Amount`.
- `FR5BLQuestLogicData` contains `RewardReputationTag` and
  `RewardReputationValue`.
- `UR5BLProductionReputationParams` contains `FactionBlackboardTag`,
  `ReputationLevels`, `FactionName`, `FactionDescription`, `FactionIcon`,
  `AccentColor`, and `MarkdownTag`.

## Inferred

- The player-facing bounty-agent turn-in may be implemented as a trade-post
  sell recipe rather than a uniquely named Bounty Agent class.
- The faction-sign sell recipes are likely the highest-value next exports
  because recipe JSON should expose cost, result, blackboard key, and amount.
- Civilians is still only a candidate internal faction route for People or
  Residents of Tortuga. It must be confirmed from exported reputation params or
  visible UI text before the mod treats it as truth.

## Unknown

- Exact player-facing name behind the `ReputationTrader` assets.
- Whether Civilians, Residents of Tortuga, or another tag is the actual market
  start faction gate.
- Exact reputation value granted by each faction-sign sell recipe.
- Exact reputation level thresholds.
- Exact merchant-contract buy requirements for Food and Resources.
- Whether `PlayerSells`, `PlayerSells_02`, or `ReputationTrader_01` is the
  exact asset opened by the player-facing bounty-agent interaction.

## Next Export Targets

- `/Game/Gameplay/POI/TradePost/Civilians/POI_Trade_Civilians_ReputationTrader_01`
- `/Game/Gameplay/POI/TradePost/Civilians/BP_Trade_Civilians1_PlayerSells`
- `/Game/Gameplay/POI/TradePost/Civilians/BP_Trade_Civilians1_PlayerSells_02`
- `/Game/Gameplay/POI/TradePost/Civilians/BP_Trade_Civilians1_PlayerBuys_02`
- `/Game/Gameplay/POI/TradePost/Smugglers/POI_Trade_Smugglers_ReputationTrader_01`
- `/Game/Gameplay/POI/TradePost/Smugglers/BP_Trade_Smugglers1_PlayerSells`
- `/Game/Gameplay/POI/TradePost/Smugglers/BP_Trade_Smugglers1_PlayerSells_02`
- `/Game/Gameplay/POI/TradePost/Smugglers/BP_Trade_Smugglers1_PlayerBuys_02`
- `/R5BusinessRules/Recipes/Economy/TradeGoods/DA_RD_DID_Reputation_FactionSign_01_Civilians_Sell`
- `/R5BusinessRules/Recipes/Economy/TradeGoods/DA_RD_DID_Reputation_FactionSign_01_Smugglers_Sell`
- `/R5BusinessRules/InventoryItems/DefaultItems/Trading/DA_DID_Reputation_FactionSign_01`
