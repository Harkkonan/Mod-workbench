# Triton's Trumpet Beach Bundle Current State

Last updated: 2026-05-25
Current build: `v002-read-only-loot-scout`

## Status

Source-only hybrid lab target spec. No installable gameplay package exists.

## Current Truth

- The beach shell/horn pickup maps to the shipped Triton's Trumpet naming, not a separate `TritonsHorn` asset name in current local evidence.
- Local UE4SS Object Dump evidence confirms the item data path:
  `/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_TritonsTrumpet_T01.DA_DID_Resource_TritonsTrumpet_T01`
- Local UE4SS Object Dump evidence confirms the pickup loot table:
  `/R5BusinessRules/LootTables/PickupResource/DA_LT_PickupResource_TritonsTrumpet.DA_LT_PickupResource_TritonsTrumpet`
- Local UE4SS Object Dump evidence confirms the pickup params:
  `/Game/Gameplay/Foliage/PickupResources/DA_Coast_Jungle_PickupResource_TritonsTrumpet.DA_Coast_Jungle_PickupResource_TritonsTrumpet`
- Local runtime evidence shows beach instances as `R5GOS_GenericActors_Collection_BP_Coast_Jungle_PickupResource_TritonsTrumpet_01_C`, which supports Brian's observation that these pickups have special behavior compared with ordinary loose items.
- This repo already has similar read-only runtime research precedent in `WR_DrownedBusinessRulesScout` and `TradeNetworkScout`. The Triton route now has its own narrow console-only scout at `source/ue4ss/WR_TritonsTrumpetLootScout`.

## Blockers Before Install

- Export the exact cooked pickup loot table and pickup params.
- Confirm current `LootTableType` behavior. The desired bundle needs an all-row grant, not a single weighted roll.
- Run `WR_TritonsTrumpetLootScout` in a local UE4SS session and record whether the loaded `R5BLLootParams` object exposes `LootTableType`, `LootData`, and useful row fields.
- Build with a Windrose-compatible UE 5.6.x pak/IoStore toolchain.
- Prove the package loads and one pickup grants exactly the requested bundle.
- Prove save/reload and uninstall behavior in a backed-up throwaway test world.

## Next Safe Step

Use UE4SS Object Dump as path/existence evidence, then copy/install only the read-only `source/ue4ss/WR_TritonsTrumpetLootScout` source into the local UE4SS Mods folder and run `tritonloot report`.

Expected useful markers are `target-found`, `exact-prop`, `LootTableType`, `LootData`, `exact-array`, and `field-probe-prop`. If row fields stay wrapped or unreadable, keep the cooked-package build blocked and use a targeted struct/export route next.

Keep `source/patch-spec/tritons-trumpet-beach-bundle-v001.json` as the package-build target spec. Do not use a UE4SS runtime inventory grant for this first proof unless a later dedicated safety review explicitly chooses that route.
