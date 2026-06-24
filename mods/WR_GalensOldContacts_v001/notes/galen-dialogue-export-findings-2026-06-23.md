# Galen Dialogue Export Findings

Date: 2026-06-23

Scope: local FModel JSON exports and current UE4SS dumps for Galen's
old-contacts market-start route.

## Local Files

- `.research/fmodel-exports/galen-market-start/R5/Content/Gameplay/Scenario/Dialogues/NPC/Galen/SC_ScGraph_NPC_Galen_A2_MainDialogueGraph.json`
- `.research/fmodel-exports/galen-market-start/R5/Content/Gameplay/Scenario/Dialogues/NPC/Galen/DialogueParts/SC_SubGraph_NPC_Galen_ResidentsOfTortuga.json`
- `.research/dumps/market-start-20260623-1632/UE4SS_ObjectDump.txt`
- `.research/dumps/market-start-20260623-1627/CXXHeaderDump/R5.hpp`

## Verified

- Galen's main dialogue graph exists at
  `/Game/Gameplay/Scenario/Dialogues/NPC/Galen/SC_ScGraph_NPC_Galen_A2_MainDialogueGraph`.
- The main graph has a `Reward` array shaped like item stacks. The visible
  example grants one healing potion using:
  `Item.ItemParams.AssetPathName`, empty `Attributes`, empty `ItemId`, empty
  `Effects`, and `Count`.
- The main graph also references Galen's side quest:
  `/Game/Gameplay/Scenario/Player/SideQuest/AboutDoctorsAndSecrets/DA_QP_SideQuest_AboutDoctorsAndSecretsQuest_Core`
  and
  `/Game/Gameplay/Scenario/Player/SideQuest/AboutDoctorsAndSecrets/DA_QP_SideQuest_AboutDoctorsAndSecretsQuest_Sub3`.
- Galen's Residents of Tortuga subgraph exists at
  `/Game/Gameplay/Scenario/Dialogues/NPC/Galen/DialogueParts/SC_SubGraph_NPC_Galen_ResidentsOfTortuga`.
- That subgraph references Residents of Tortuga Sub04 and Sub05 quest params.
- `R5ScenarioTask_AddReward` exists and exposes `Reward`,
  `RewardWithAttributeModifier`, and `bHideNotification`.
- Current object dump paths now prove Food, Resources, and Animals trade-contact
  item assets.
- Current object dump paths now prove the faction-sign item lead and sell recipe
  leads for Brethren, Bucaneers, Civilians, and Smugglers.
- Current object dump paths now prove TradeOutpost recipe-unlock quest params
  for Food, Resources, and Animals.

## Inferred

- The safest first implementation path is still data-driven: patch or extend a
  Galen scenario/dialogue reward path using the same item-stack shape, if a
  clean one-time branch can be proven.
- `DA_DID_Reputation_FactionSign_01` is probably the local asset behind the
  reputation-paper idea, but the user-facing name and exact reputation result
  must be confirmed by exporting the item and sell recipes.
- `Civilians` may be the internal route for People/Residents of Tortuga, but
  that must be proven from faction/reputation data before it becomes design
  truth.

## Unknown

- Exact Galen branch or node to edit for the old-contacts choice.
- Whether the old-contacts reward can be made one-time-only without breaking
  Galen's existing dialogue.
- Whether the correct route is Residents of Tortuga, Smugglers, or another
  faction gate.
- Exact reputation amount granted by each faction-sign sell recipe.
- Exact merchant-contract unlock requirements.
- Exact Provisioner/vendor data for Food and Natural Resources trade contacts.
- Whether pak/IoStore data patching, Blueprint LogicMod, or a UE4SS research
  helper is the safest prototype route.

## Next Export Targets

- `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Food`
- `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources`
- `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Animals`
- `/R5BusinessRules/InventoryItems/DefaultItems/Trading/DA_DID_Reputation_FactionSign_01`
- `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_DID_Misc_TradeContact_Food_Buy`
- `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_DID_Misc_TradeContact_Resources_Buy`
- `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_DID_Misc_TradeContact_Animals_Buy`
- `/R5BusinessRules/Recipes/Economy/TradeGoods/DA_RD_DID_Reputation_FactionSign_01_Civilians_Sell`
- `/R5BusinessRules/Recipes/Economy/TradeGoods/DA_RD_DID_Reputation_FactionSign_01_Smugglers_Sell`
- `/Game/Gameplay/POI/TradePost/Civilians/POI_Trade_Civilians_ReputationTrader_01`
- `/Game/Gameplay/POI/TradePost/Smugglers/POI_Trade_Smugglers_ReputationTrader_01`
- `/Game/Gameplay/Scenario/Player/RecipeLootUnlock/QuestParams/Traders/DA_QP_RecipePaperUnlock_TradeOutpost_Food`
- `/Game/Gameplay/Scenario/Player/RecipeLootUnlock/QuestParams/Traders/DA_QP_RecipePaperUnlock_TradeOutpost_Resources`
- `/Game/Gameplay/Scenario/Player/FactionQuests/ResidentsOfTortuga/DA_QP_FactionQuest_ResidentOfTortuga_Sub04`
- `/Game/Gameplay/Scenario/Player/FactionQuests/ResidentsOfTortuga/DA_QP_FactionQuest_ResidentOfTortuga_Sub05`
