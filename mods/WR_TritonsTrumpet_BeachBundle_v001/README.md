# Triton's Trumpet Beach Bundle

Source-only Windrose hybrid lab mod plan.

Current workbench build: `v002-read-only-loot-scout`

## Purpose

Change the beach Triton's Trumpet shell pickup so one pickup rewards:

- `10` wood
- `10` stone
- `10` plant fiber
- `1` Triton's Trumpet

This folder does not contain an installable gameplay package yet. It captures the target evidence, the exact reward spec, and a read-only UE4SS scout so the next step can prove the loaded loot-table shape before a cooked-data package build. The intended gameplay implementation is still a pak/IoStore override, not a runtime inventory grant.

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

## Existing Precedent

Yes, this project has already done similar work:

- `WR_DrownedBusinessRulesScout` used UE4SS Object Dump plus targeted `StaticFindObject`/`LoadAsset` calls to prove hidden `/R5BusinessRules` paths at runtime when FModel did not show the full virtual folder tree.
- `TradeNetworkScout` added exact-field reads for known `R5BusinessRules` targets, including `R5BLLootParams`, `LootTableType`, and `LootData`.

The Triton scout reuses that conservative pattern but narrows it further: it is console-only, registers no hotkeys, does not run broad object/class scans, and targets only the pickup params, pickup loot table, and four item data paths needed for this bundle.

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

## Read-Only UE4SS Scout

Source path:

```text
source/ue4ss/WR_TritonsTrumpetLootScout
```

Console command:

```text
tritonloot
```

Commands:

- `tritonloot status`: print build, config, target count, and last report result.
- `tritonloot report`: inspect exactly six known paths: pickup params, loot table, wood item, stone item, plant-fiber item, and Triton's Trumpet item.
- `tritonloot handoff`: emit Workbench analysis markers for log review.
- `tritonloot disable`: disable further scans for the current run.
- `tritonloot enable`: re-enable read-only scans for the current run.

The scout is intended to answer whether the live `R5BLLootParams` object exposes `LootTableType`, `LootData`, and row fields such as `min`, `max`, `Weight`, `LootItem`, `LootTable`, and `ItemAttributeModifiers`.

Crash protection:

- startup mutation: off
- inventory grants: none
- save writes: none
- runtime hotkeys: none
- broad discovery: off
- activation: manual console command only
- scan caps: six target paths, eight array entries per array, one-level field probing
- kill switch: `tritonloot disable`
- useful markers: `target-found`, `exact-prop`, `exact-array`, `field-probe-prop`, `console-handoff focus=tritonloot`

## Install Target

- Type: `hybrid` lab source folder
- Planned gameplay package type: `pak-iostore`
- Current state: source-only target spec plus source-only read-only UE4SS scout
- Installable now: no
- First scout proof target: local UE4SS runtime, console-only, read-only
- First package proof target: private throwaway host/listen-host world with save backup

## Test Flow

No install test exists yet. First research proof should:

1. Use UE4SS Object Dump as path/existence evidence for the target objects.
2. Install or copy only `WR_TritonsTrumpetLootScout` into the local UE4SS Mods folder.
3. Start Windrose, open the UE4SS console, and run `tritonloot status`.
4. Run `tritonloot report`.
5. Check `WR_TritonsTrumpetLootScout.log` and `UE4SS.log` for `target-found`, `LootTableType`, `LootData`, and row field markers.
6. Run `tritonloot handoff` and copy the useful markers into a session summary.
7. If the row fields are still hidden behind `LocalUnrealParam`/`RemoteUnrealParam`, keep the pak build blocked and use a more targeted struct/export route next.

First package proof should then:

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
- The UE4SS scout is read-only and must not be converted into a runtime inventory grant as the first proof.
- This is a resource/inventory reward change, so use backups and keep Steam Cloud risk in mind.
- Do not claim this mod works until an in-game pickup session proves the exact reward bundle.
- UE 5.7 packaging tools are still unverified for Windrose UE 5.6.x until a package-load session proves compatibility.

## Uninstall

No files are installable yet. A future package must list every generated sidecar in `manifest/mod.json`; uninstall should remove only those listed files from `R5/Content/Paks/~mods`.
