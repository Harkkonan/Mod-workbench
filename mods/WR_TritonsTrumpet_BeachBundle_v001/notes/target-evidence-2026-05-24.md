# Triton's Trumpet Pickup Target Evidence - 2026-05-24

Reviewer hats: Standards Reviewer and Release Gatekeeper, because this creates a new mod folder and decides release state. Compatibility Analyst lens, because the safe route depends on UE4SS/FModel evidence and pak/IoStore packaging.

## User Intent

Change the beach Triton's horn shell pickup to reward:

- `10` wood
- `10` stone
- `10` plant fiber
- `1` Triton's horn/shell

Brian also observed that the shell seems to move on beaches and may have special functions.

## Local-Confirmed Findings

Local UE4SS Object Dump evidence confirms that the item and pickup use the current shipped name `TritonsTrumpet`:

```text
/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_TritonsTrumpet_T01.DA_DID_Resource_TritonsTrumpet_T01
/R5BusinessRules/LootTables/PickupResource/DA_LT_PickupResource_TritonsTrumpet.DA_LT_PickupResource_TritonsTrumpet
/Game/Gameplay/Foliage/PickupResources/DA_Coast_Jungle_PickupResource_TritonsTrumpet.DA_Coast_Jungle_PickupResource_TritonsTrumpet
```

The same dump shows live map instances shaped like:

```text
R5GOS_GenericActors_Collection_BP_Coast_Jungle_PickupResource_TritonsTrumpet_01_C_(X=... Y=... Z=0)_1
```

That supports the user observation: this is represented as a pickup-resource collection actor with interaction/collision/destruction/generated-loot state, not a simple loose item.

Local UE4SS Object Dump evidence also confirms the requested resource item data paths:

```text
/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_Wood_T01.DA_DID_Resource_Wood_T01
/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_Stone_T01.DA_DID_Resource_Stone_T01
/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_FiberPlant_T01.DA_DID_Resource_FiberPlant_T01
```

Local FModel export leads confirm the visible mesh and icon naming:

```text
/Game/TMP/ResourcesTEMP/Loot/SM_Loot_T01_TritonsTrumpet_01
/Game/UI/Icons/Items/New/T_ItemIcon_Loot_T01_TritonsTrumpet_01
```

## Relevant Types

UE4SS type/object evidence shows:

- `UR5PickupResourceParams` has `LootParams`, which points to `UR5BLLootParams`.
- `UR5BLLootParams` has `LootTableId`, `LootTableType`, and `LootData`.
- `FR5BLLootData` has `min`, `max`, `Weight`, `LootItem`, optional `ItemAttributeModifiers`, and optional nested `LootTable`.
- `EER5BLLootTableType` values are `Weight`, `List`, `Ordered`, and `WeightedOnetime`.
- `R5BLActor_PickupResource` has `islandId`, `GeneratedLoot`, and `IsDestroyed`, so pickup state and generated loot must be treated as save-sensitive.

## Design Decision

Use a cooked data override target spec first:

```text
/R5BusinessRules/LootTables/PickupResource/DA_LT_PickupResource_TritonsTrumpet
```

Do not start with a UE4SS runtime inventory grant. A runtime grant would touch inventory/progression authority directly and would be riskier than changing the pickup's data-driven reward table.

## Packaging Gate

Before package creation, export the exact current loot table and verify its current `LootTableType`. The intended result requires all four rows to be granted. If the table type behaves as a weighted single-roll table, the package must set a proven all-row type or use a proven nested table structure.

Generated packages, cooked exports, logs, and screenshots remain local-only unless a later review creates clean tracked source from conclusions only.
