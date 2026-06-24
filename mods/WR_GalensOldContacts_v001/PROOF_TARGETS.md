# Galen's Old Contacts Proof Targets

This file is intentionally strict. Do not mark anything proven unless a local
file, dump, asset export, or runtime session proves it.

## Proven

- Doctor Galen visual actor lead:
  `/Game/Gameplay/Character/AI/NPC/GalenSkelton/BP_NPC_GalenSkelton`,
  class `BP_NPC_GalenSkelton_C`.
  - Evidence: `mods/WR_FollowTheBall_v001/notes/research.md` and
    `mods/WR_FollowTheBall_v001/manifest/mod.json`.
  - This proves a visual/NPC actor lead only. It does not prove a dialogue,
    quest, interaction, or reward asset.
- Piastre item path:
  `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02`,
  class `R5BLInventoryItem`.
  - Evidence: `mods/TradeNetwork/sessions/2026-05-20_TradeNetworkScout_runtime_asset_pass/summary.md`
    and related TradeNetwork notes.
  - This proves the item identity only. It does not prove a safe grant route.
- Natural Resources trade contact and build route:
  `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources`,
  `/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Resources`,
  and `/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources`.
  - Evidence: `mods/TradeNetwork/sessions/2026-05-20_TradeNetworkScout_runtime_asset_pass/summary.md`.
  - This proves the resources trade-outpost family exists. It does not prove
    People of Tortuga Level 2 gating or a Galen reward path.
- Food trader building item lead:
  `/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Food`,
  class `R5BuildingItem`.
  - Evidence: TradeNetwork manifest and notes cite FModel readable JSON export
    and runtime scout evidence.
  - This proves a Food trader building item lead. It does not prove a Food
    trade contact item path or People of Tortuga Provisioner sale rule.
- Galen main dialogue graph:
  `/Game/Gameplay/Scenario/Dialogues/NPC/Galen/SC_ScGraph_NPC_Galen_A2_MainDialogueGraph`.
  - Evidence: local FModel JSON export under
    `.research/fmodel-exports/galen-market-start/`.
  - This proves the dialogue graph asset and a generic `Reward` item-stack
    property exist. It does not prove the correct old-contacts branch or a safe
    patching route.
- Galen Residents of Tortuga dialogue subgraph:
  `/Game/Gameplay/Scenario/Dialogues/NPC/Galen/DialogueParts/SC_SubGraph_NPC_Galen_ResidentsOfTortuga`.
  - Evidence: local FModel JSON export under
    `.research/fmodel-exports/galen-market-start/`.
  - The export references
    `/Game/Gameplay/Scenario/Player/FactionQuests/ResidentsOfTortuga/DA_QP_FactionQuest_ResidentOfTortuga_Sub04`
    and
    `/Game/Gameplay/Scenario/Player/FactionQuests/ResidentsOfTortuga/DA_QP_FactionQuest_ResidentOfTortuga_Sub05`.
- Scenario reward task class and property lead:
  `/Script/R5.R5ScenarioTask_AddReward` with `Reward`,
  `RewardWithAttributeModifier`, and `bHideNotification`.
  - Evidence: current `UE4SS_ObjectDump.txt` and `CXXHeaderDump/R5.hpp` under
    `.research/dumps/`.
  - This proves a reward-task schema lead only. It does not prove that a Lua mod
    can safely call it or that a packaged graph patch will load.
- Trade contact item paths:
  `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Food`,
  `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources`,
  and
  `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Animals`.
  - Evidence: current `UE4SS_ObjectDump.txt`.
  - This proves item paths only. It does not prove who sells them or the
    required reputation.
- Faction sign item and sell recipe leads:
  `/R5BusinessRules/InventoryItems/DefaultItems/Trading/DA_DID_Reputation_FactionSign_01`,
  plus Brethren, Bucaneers, Civilians, and Smugglers sell recipes under
  `/R5BusinessRules/Recipes/Economy/TradeGoods/`.
  - Evidence: current `UE4SS_ObjectDump.txt`.
  - This may be the Letter of Favor route, but that display identity and its
    reputation result still need asset export proof.
- Bounty-agent interaction dump leads:
  - No literal `Bounty` or `BountyAgent` names were found in the fresh object
    dump or CXX headers.
  - Candidate internal turn-in station assets loaded under
    `/Game/Gameplay/POI/TradePost/Civilians/` and
    `/Game/Gameplay/POI/TradePost/Smugglers/`, including
    `POI_Trade_Civilians_ReputationTrader_01`,
    `POI_Trade_Smugglers_ReputationTrader_01`,
    `BP_Trade_Civilians1_PlayerSells`,
    `BP_Trade_Civilians1_PlayerSells_02`,
    `BP_Trade_Civilians1_PlayerBuys_02`,
    `BP_Trade_Smugglers1_PlayerSells`,
    `BP_Trade_Smugglers1_PlayerSells_02`, and
    `BP_Trade_Smugglers1_PlayerBuys_02`.
  - Evidence: `.research/dumps/bounty-agent-20260623-1659/`.
  - This proves candidate internal trade-post station names only. It does not
    prove their player-facing label, exact UI route, or turn-in behavior.
- TradePost FModel export leads:
  - `POI_Trade_Civilians_ReputationTrader_01` contains Tortuga citizen merchant
    actor class
    `/Game/Gameplay/Character/AI/NPC/FactionActors/TortugaCitizen/AnimatedActor/BP_AnimatedActor_TortugaCitizen_Merchant_04`
    and building item
    `/Game/Gameplay/POI/TradePost/Civilians/DA_BI_Trade_Civilians1_PlayerBuys_02`.
  - `POI_Trade_Smugglers_ReputationTrader_01` contains Smugglers merchant
    actor class
    `/Game/Gameplay/Character/AI/NPC/FactionActors/Smugglers/AnimatedActor/BP_AnimatedActor_Smugglers_Merchant_01`
    and building item
    `/Game/Gameplay/POI/TradePost/Smugglers/DA_BI_Trade_Smugglers1_PlayerBuys_02`.
  - Civilians and Smugglers `DA_BI_Trade_*` exports point to
    `R5BusinessRules/Production/ItemsCreator/TradeCivilians/` and
    `R5BusinessRules/Production/ItemsCreator/TradeSmugglers/` assets for
    `PlayerBuys_02`, `PlayerSells`, and `PlayerSells_02`.
  - Evidence:
    `.research/fmodel-exports/galen-market-start/R5/Content/Gameplay/POI/TradePost/`
    and
    `mods/WR_GalensOldContacts_v001/notes/tradepost-fmodel-export-findings-2026-06-23.md`.
  - This proves the POI -> building item -> ItemsCreator chain. It does not
    prove the recipe lists, reputation requirements, or reputation results.
- Reputation/recipe schema leads:
  - `UR5BLRecipeData` contains `RecipeCost`, `RecipeResult`,
    `ResultBlackboardValuesToAdd`, `CraftRequirement`, `RecipeTag`, and
    `UIData`.
  - `FR5BLRecipeBBValueData` contains `BlackboardKey` and `Amount`.
  - `FR5BLQuestLogicData` contains `RewardReputationTag` and
    `RewardReputationValue`.
  - `UR5BLProductionReputationParams` contains `FactionBlackboardTag`,
    `ReputationLevels`, `FactionName`, `FactionDescription`, `FactionIcon`,
    `AccentColor`, and `MarkdownTag`.
  - Evidence: `.research/dumps/bounty-agent-20260623-1659/CXXHeaderDump/R5BusinessRules.hpp`.
  - This strongly suggests the faction-sign recipes and quest params can reveal
    exact reputation keys and amounts after JSON export.

No Letter of Favor display identity, People of Tortuga reputation threshold,
player-facing Bounty Agent identity, Provisioner vendor list, exact Galen branch
insertion point, or one-time old-contacts reward is proven yet.

## Likely But Not Proven

- `Letter of Favor` as the preferred reputation paper.
- `10x Letter of Favor` as a route to People of Tortuga Level 2.
- `People of Tortuga Level 2` as the gate for Food and Natural Resources
  merchant contracts.
- `Merchant Contract: Food` as a starter supply contract.
- `Merchant Contract: Natural Resources` as a starter supply contract.
- Player-facing Bounty Agent behavior as internal `ReputationTrader` or
  `PlayerSells` trade-post assets.
- Doctor Galen as the best story hook for the starting choice.
- Runtime reward/add rule names such as `R5BLInventory_ApplyRewardFromLootTableRule`,
  `R5BLInventory_AddItemsRule`, `R5BLChest_AddPersonalRewardRule`, and
  `R5BLChest_AddSharedRewardRule`.

These remain gameplay names or architecture leads until local files prove their
exact asset paths, rows, schemas, or hookability.

## Not Found

- Exact Letter of Favor item asset path or row.
- Exact player-facing Bounty Agent asset, interaction, or turn-in data.
- Exact relationship between the Bounty Agent label and internal
  `ReputationTrader` / `PlayerSells` assets.
- Exact People of Tortuga faction/reputation asset or row.
- Exact People of Tortuga Level 2 threshold in local data.
- Exact People of Tortuga Provisioner vendor-list data.
- Exact Merchant Contract: Food item path or row.
- Exact Merchant Contract: Natural Resources item path or row.
- Exact faction-sign display identity and reputation result.
- Exact ItemsCreator recipe lists behind Civilians and Smugglers
  `PlayerBuys_02`, `PlayerSells`, and `PlayerSells_02`.
- Exact trade-contact buy recipe costs and reputation requirements.
- Exact Galen old-contacts dialogue branch, condition, or localization schema.
- Exact old-contacts reward data using contacts, faction signs, and Piastre.
- Public quest slug mappings to local asset paths.

## Blocked

- Functional mod package.
- Galen dialogue patch.
- Quest reward patch.
- Letter of Favor grant.
- Piastre grant.
- People of Tortuga reputation gate patch.
- Provisioner or merchant-contract patch.
- Any runtime hook.
- Public implementation package.

## Required Proof Checklist

- Exact Galen dialogue, quest, or interaction asset path.
- Exact Letter of Favor item asset path or row.
- Exact Piastre grant route.
- Exact People of Tortuga reputation/faction asset path or row.
- Exact People of Tortuga Level 2 threshold in local data.
- Exact People of Tortuga Provisioner vendor-list asset or row.
- Exact Merchant Contract: Food item asset path or row.
- Exact Merchant Contract: Natural Resources item asset path or row.
- Exact `ItemsCreator` recipe lists for `ReputationTrader`, `PlayerSells`, and
  `PlayerBuys` in the relevant faction route.
- Exact faction-sign and trade-contact recipe values, including blackboard keys,
  amounts, costs, and production-reputation params.
- Exact old-contacts reward item stacks.
- Exact Galen branch, condition, or localization schema.
- Save/reload behavior.
- Uninstall or rollback behavior.

## Report Notes

The generated report files contain many self-references from this planning
folder and older mod notes. Treat hits under `mods/WR_GalensOldContacts_v001`
as project intent, not asset proof.

High-value reports:

- `reports/01_galen.txt`
- `reports/03_dialogue_quest_reward.txt`
- `reports/04_people_of_tortuga.txt`
- `reports/09_reputation_items.txt`
- `reports/10_letter_of_favor_slug_terms.txt`
- `reports/11_merchant_contracts_vendors.txt`
- `reports/14_coinpiastre_exact_asset_name.txt`
- `reports/15_coinpiastre_exact_path.txt`
- `reports/17_cxx_objectdump_systems.txt`
- `reports/18_cxx_possible_grant_hooks.txt`
