# Triton's Trumpet Beach Bundle

Source-only Windrose pak/IoStore lab mod plan.

Current workbench build: `v001-source-target-spec`

## Purpose

Change the beach Triton's Trumpet shell pickup so one pickup rewards:

- `10` wood
- `10` stone
- `10` plant fiber
- `1` Triton's Trumpet

This folder does not contain an installable package yet. It captures the target evidence and the exact reward spec so the next step can be a cooked-data package build instead of a risky UE4SS runtime inventory grant.

## Current Finding

Brian's hunch is right: the beach shell is not just a normal loose item. Local UE4SS Object Dump evidence shows live map instances named like:

```text
R5GOS_GenericActors_Collection_BP_Coast_Jungle_PickupResource_TritonsTrumpet_01_C_(X=... Y=... Z=0)_1
```

Those instances use pickup-resource systems with interaction, collision, explosion reaction, and generated-loot state. The useful data-driven target is:

```text
/R5BusinessRules/LootTables/PickupResource/DA_LT_PickupResource_TritonsTrumpet.DA_LT_PickupResource_TritonsTrumpet
```

The linked pickup params are:

```text
/Game/Gameplay/Foliage/PickupResources/DA_Coast_Jungle_PickupResource_TritonsTrumpet.DA_Coast_Jungle_PickupResource_TritonsTrumpet
```

## How It Should Work

The intended package should override the Triton's Trumpet pickup loot table, not the visible mesh and not the player's inventory at runtime.

Desired `R5BLLootData` rows:

| Item | Item data path | Min | Max |
| --- | --- | ---: | ---: |
| Wood | `/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_Wood_T01.DA_DID_Resource_Wood_T01` | 10 | 10 |
| Stone | `/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_Stone_T01.DA_DID_Resource_Stone_T01` | 10 | 10 |
| Plant fiber | `/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_FiberPlant_T01.DA_DID_Resource_FiberPlant_T01` | 10 | 10 |
| Triton's Trumpet | `/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_TritonsTrumpet_T01.DA_DID_Resource_TritonsTrumpet_T01` | 1 | 1 |

Important: `R5BLLootParams` has a `LootTableType` enum with `Weight`, `List`, `Ordered`, and `WeightedOnetime`. The package must prove that the chosen type grants all four rows. If `List` does not behave as an all-row bundle in Windrose, use the proven all-grant table type or a nested table shape instead.

## Install Target

- Type: `pak-iostore`
- Current state: source-only target spec
- Installable now: no
- First proof target: private throwaway host/listen-host world with save backup

## Test Flow

No install test exists yet. First package proof should:

1. Export the exact pickup params and loot table from current Windrose cooked content.
2. Confirm current `LootTableType` and original `LootData` shape.
3. Build a package that preserves pickup params and changes only the reward table needed for the bundle.
4. Install the full IoStore sidecar group if required.
5. Start a backed-up throwaway test world.
6. Pick up one beach Triton's Trumpet.
7. Confirm the inventory receives exactly `10` wood, `10` stone, `10` plant fiber, and `1` Triton's Trumpet.
8. Save, reload, and confirm the pickup remains collected and inventory counts persist.
9. Remove the package, restart, and confirm no package-load or save errors.

## Safety And Limitations

- No generated `.pak`, `.ucas`, `.utoc`, or extracted cooked asset is tracked here.
- No save file should be edited directly.
- This is a resource/inventory reward change, so use backups and keep Steam Cloud risk in mind.
- Do not claim this mod works until an in-game pickup session proves the exact reward bundle.
- UE 5.7 packaging tools are still unverified for Windrose UE 5.6.x until a package-load session proves compatibility.

## Uninstall

No files are installable yet. A future package must list every generated sidecar in `manifest/mod.json`; uninstall should remove only those listed files from `R5/Content/Paks/~mods`.
