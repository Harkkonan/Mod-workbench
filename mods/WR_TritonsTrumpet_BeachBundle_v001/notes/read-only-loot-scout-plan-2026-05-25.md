# Triton's Trumpet Read-Only Loot Scout Plan - 2026-05-25

Reviewer hats: Compatibility Analyst and Log Triage, because this next step depends on UE4SS runtime evidence, generated type fields, and crash-safe log markers.

## Question

Brian asked whether we have already done something like this and whether the better next research option should be:

- use UE4SS Object Dump as path/existence evidence
- build a narrow read-only UE4SS scout to inspect the loaded `R5BLLootParams` object properties such as `LootTableType`, `LootData`, `LootItem`, `min`, and `max`

## Existing Precedent

Yes. Two existing project scouts are directly relevant:

- `WR_DrownedBusinessRulesScout`: used Object Dump plus targeted `StaticFindObject` and `LoadAsset` calls to prove hidden `/R5BusinessRules` paths even when FModel did not expose the full virtual folder tree.
- `TradeNetworkScout`: used exact-field reads against known `R5BusinessRules` targets, including `R5BLLootParams`, `LootTableType`, and `LootData`.

The Triton scout follows the same evidence model but narrows scope further: no hotkeys, no broad class/object scans, no actor mutation, no inventory grants, and only six known target paths.

## Scout Target Paths

Pickup params:

```text
/Game/Gameplay/Foliage/PickupResources/DA_Coast_Jungle_PickupResource_TritonsTrumpet.DA_Coast_Jungle_PickupResource_TritonsTrumpet
```

Pickup loot table:

```text
/R5BusinessRules/LootTables/PickupResource/DA_LT_PickupResource_TritonsTrumpet.DA_LT_PickupResource_TritonsTrumpet
```

Target item data:

```text
/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_Wood_T01.DA_DID_Resource_Wood_T01
/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_Stone_T01.DA_DID_Resource_Stone_T01
/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_FiberPlant_T01.DA_DID_Resource_FiberPlant_T01
/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_TritonsTrumpet_T01.DA_DID_Resource_TritonsTrumpet_T01
```

## Commands

```text
tritonloot status
tritonloot report
tritonloot handoff
tritonloot disable
tritonloot enable
```

## Desired Evidence

The useful result is a session log that shows:

- `target-found` for the pickup params and loot table
- `R5BLLootParams` class on the loot table
- readable `LootTableType`
- readable `LootData` count
- readable or partially readable `FR5BLLootData` row fields: `min`, `max`, `Weight`, `LootItem`, `LootTable`, `ItemAttributeModifiers`
- whether the target item objects resolve as `R5BLInventoryItem`

If `LootData` entries remain wrapped as `LocalUnrealParam` or `RemoteUnrealParam`, that is still useful evidence. It means the pak build should stay blocked until we inspect the cooked asset/struct shape through another route.

## Safety

This scout is read-only. It does not:

- grant inventory
- change `LootData`
- edit save files
- move pickup actors
- scan all objects
- register runtime hotkeys

F12 remains free for Steam screenshots.
