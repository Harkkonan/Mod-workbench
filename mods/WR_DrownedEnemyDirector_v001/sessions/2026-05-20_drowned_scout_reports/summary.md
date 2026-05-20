# 2026-05-20 Drowned Scout Reports

Mod: `WR_DrownedEnemyDirector_v001`

Installed runtime scouts:

- `WR_DrownedRuntimeScout` v001-narrow-read-only
- `WR_DrownedBusinessRulesScout` v001-read-only-loadobject

Evidence source:

```text
C:\Dev\WindroseModWorkbench\UE4SS.log
C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\Mods\WR_DrownedRuntimeScout\Scripts\WR_DrownedRuntimeScout.log
C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\Mods\WR_DrownedBusinessRulesScout\Scripts\WR_DrownedBusinessRulesScout.log
```

## Result

Partial pass.

`drownedbr report` succeeded as a read-only BusinessRules path proof. It ended with:

```text
targets=19 found=19 missed=0
```

This promotes the configured Drowned BusinessRules customization, loot table, and loot override paths to `runtime-confirmed` as loadable runtime objects.

`drownedrt report` ran without actor dumping or mutation, but found no loaded objects for its configured Drowned/spawner class names:

```text
classes=10 reported=0 errors=10
```

Treat this as inconclusive for live Drowned actor/spawner presence. It does not disprove the asset paths; it only means this narrow `FindAllOf` class-name pass did not see loaded instances in this run.

## BusinessRules Hits

Customization preset targets:

- `/R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_Preset_Archetype01` loaded as `R5CharacterCustomizationPresetArchetype`.
- `/R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_CompositeMeshComponentPresetParams` loaded as `R5CharacterCustomizationPresetParams`.

Loot table targets loaded as `R5BLLootParams`:

- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_Drowned_Final`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_Drowned_Final_2`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_Drowned_Final_3`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_Drowned_Final_4`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_2`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_3`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_4`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_OldKey`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_2_OldKey`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedCrab_Final`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedCrab_Final_2`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedCrab_Final_3`
- `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedCrab_Final_4`

Loot override targets loaded as `R5OverridesDeathLootParams`:

- `/R5BusinessRules/LootTablesOverrides/Mobs/DA_ODL_Mob_Drowned`
- `/R5BusinessRules/LootTablesOverrides/Mobs/DA_ODL_Mob_DrownedArmor`
- `/R5BusinessRules/LootTablesOverrides/Mobs/DA_ODL_Mob_DrownedCrab`

Readable property evidence:

- `R5BLLootParams` targets exposed `LootTableId`, `LootTableType`, and `LootData`.
- Most `LootData` arrays reported count `3`; the Armored old-key loot tables reported count `4`.
- `R5OverridesDeathLootParams` targets exposed `LootModifiers`.
- `DA_ODL_Mob_Drowned` and `DA_ODL_Mob_DrownedCrab` reported `LootModifiers` count `20`; `DA_ODL_Mob_DrownedArmor` reported count `22`.

## Runtime Class Scout Misses

The runtime scout did not find loaded objects for:

- `BP_Mob_Drowned_Naked_C`
- `BP_Mob_Drowned_Armored_C`
- `BP_Mob_Drowned_Spitter_C`
- `BP_Mob_Crab_Drowned_C`
- `BP_Mob_AIController_Drowned_C`
- `BP_Mob_AIController_Drowned_Spitter_C`
- `BP_Mob_AIController_Crab_Drowned_C`
- `R5BLGameplaySpawner`
- `R5BLGameplaySpawner_V0_8_0`
- `R5BLGameplaySpawner_V0_9_0`

Next attempt should not broaden to actor dumping. Use a narrower class-resolution scout, Object Dump names, `.usmap`/Lua type output, or a test location where Drowned are visibly spawned.

## Next Visible-Drowned Test

Use a throwaway/local world for the next runtime pass.

1. Find a normal visible Drowned away from quest, recruit, tutorial, boss, or story locations.
2. Stay near the Drowned so the enemy should be active/loaded.
3. Run `drownedrt report`.
4. Use `Copy + Prepare Analysis`.
5. Preserve useful `object-summary`, resolved-class, or missed-class lines in the research notes.

Do not use `Dump All Actors` for this pass. If the visible-Drowned run still reports `classes=10 reported=0 errors=10`, refine the runtime class list from Object Dump, the generated `.usmap`, or generated Lua types before attempting another scout.

## Safety

- No mutation commands were run.
- No spawning commands were run.
- Full UE4SS actor dumping was not used.
- No crash marker was observed in the copied log for this scout pass.
