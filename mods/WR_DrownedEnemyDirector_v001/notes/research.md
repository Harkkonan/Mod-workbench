# Drowned Enemy Director Research

Created: 2026-05-19

## Request Reflection

The goal is to build a Drowned enemy editing workflow. The author should eventually be able to select known Drowned enemies in a UI, edit their attributes, aggression, stamina, health, loot, special behaviors, and spawn placement, then generate a removable mod package that makes existing spawn locations produce those modified Drowned variants.

Because the first priority is dedicated-server support and public release potential, the preferred gameplay route is cooked-data `pak-iostore`, not runtime mutation. A UE4SS helper may still be useful as a local scout, but any bridge/runtime commands that mutate AI, spawners, loot, or actor state must stay lab-only, desktop-confirmed, and out of public packages.

## User Decisions

- First enemy family: Drowned.
- Public intent: yes.
- Primary install target: dedicated server first, then all affected players as needed.
- Test ladder: throwaway/local world first, dedicated server after local proof.
- Spawner policy: use existing spawn locations and safe spawn pools; direct where mobs spawn only after mapping location/spawner assets.
- Quest safety: exclude quest, recruit, tutorial, boss, and story-related locations.
- First build size: tiny; start with one safe lever such as stats or aggression before broad spawner work.
- Success criteria: existing, newly spawned, and respawned enemies change; uninstall restores vanilla future spawns; no crashes, quest breakage, or save corruption.

## Classification

Workspace type: `hybrid`

Planned parts:

- `tool-only`: Workbench UI/editor for Drowned variant presets.
- `pak-iostore`: generated public gameplay packages for cooked-data overrides.
- `ue4ss-lua`: optional local scout/verification helper only.

No new mod-type vocabulary is needed yet. The existing `hybrid`, `tool-only`, `pak-iostore`, and `ue4ss-lua` categories cover the plan.

## Existing Evidence

Prior TradeNetwork Drowned merchant visual research confirmed a full Drowned mob Blueprint and visual donor assets:

- `/Game/Gameplay/Character/AI/Mob/Drowned/BP_Mob_Drowned_Naked`
- `/Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Meshes/SK_Drowned_Male_01`
- `/Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Materials/MI_Drowned_Male_Medium`
- `/Game/Character/Animation_Blueprints/Human/Regular/Drowned/ABP_Drowned`
- `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_CompositeMeshComponentParams`
- `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_BodyTypesParams`
- `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_MorphParams`
- `/R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_CompositeMeshComponentPresetParams`

Important caveat: this evidence was collected for visual donor work. It does not yet prove which data controls Drowned attributes, ability systems, equipment, loot, AI behavior, or spawners.

## Current Local Export Evidence

Initial setup found `WindroseModWorkbench/settings.json` pointing to the old missing export path:

```text
C:\Users\Brian\OneDrive\Documents\New project\FModel\Output\Exports\R5
```

That path was not present during the first research pass. On 2026-05-19, the local setting was changed to:

```text
C:\Dev\Fmodel Exports\Exports\R5
```

Follow-up FModel exports now include the core Drowned gameplay folders under:

```text
C:\Dev\Fmodel Exports\Exports\R5\Content\Gameplay\Character\AI\Mob\Drowned
C:\Dev\Fmodel Exports\Exports\R5\Content\Gameplay\Character\AI\Mob\Crab_Drowned
C:\Dev\Fmodel Exports\Exports\R5\Content\Gameplay\Character\Player\Parameters\CT_CharactersAttributes.json
```

The exported Drowned gameplay data confirms these first useful edit surfaces:

- Drowned Blueprint classes for Naked, Armored, Spitter, and Crab Drowned variants.
- Default attribute GameplayEffects that pull values from `/Game/Gameplay/Character/Player/Parameters/CT_CharactersAttributes`.
- AI pawn params with aggression, chase, wander speed, spawn-zone radius, and combo-param links.
- Agent params with target selection/perception/category logic.
- Ability system params for each variant.
- Death params and Blueprint-level loot table references.

The Workbench Asset Library metadata index was rebuilt from the same root:

```text
C:\Dev\WindroseModWorkbench\_analysis\WindroseAssetLibrary\asset-index.json
```

Rebuild summary:

- Generated: `2026-05-19T04:42:49.634Z` UTC.
- Export root: `C:\Dev\Fmodel Exports\Exports\R5`.
- Total indexed files: 11,006.
- JSON exports: 10,505.
- Drowned path matches in the index: 433.
- Drowned/Crab_Drowned gameplay mob files in the index: 182.

The current `R5BusinessRules` export only contains NPC customization/common files. It does not contain `/R5BusinessRules/Character/Customization/AI/Drowned`, and that absence is not currently blocking the stats/aggression proof because the working Drowned combat/stat data lives under `/Game/Gameplay/Character/AI/Mob/...`.

Raw local container scans on 2026-05-19 found the missing `R5BusinessRules` names in the main content containers, not in `global.utoc` as a useful browse target:

- Client path hits: `R5\Content\Paks\pakchunk0-Windows.pak` and `R5\Content\Paks\pakchunk0_s3-Windows.ucas`.
- Dedicated server path hits: `R5\Builds\WindowsServer\R5\Content\Paks\pakchunk0-WindowsServer.pak` and `R5\Builds\WindowsServer\R5\Content\Paks\pakchunk0-WindowsServer.ucas`.
- `global.utoc` is tiny and should not be treated as the primary container for these assets in FModel.
- Current visible Drowned customization preset reference from the containers is `/R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_Preset_Archetype01`, not the older `DA_Mob_Regular_Drowned_CompositeMeshComponentPresetParams` path from prior notes.
- Drowned loot names found in containers include `DA_LT_Mob_Drowned_Final_2`, `DA_LT_Mob_Drowned_Final_3`, `DA_LT_Mob_Drowned_Final_4`, `DA_LT_Mob_DrownedArmor_Final_2`, `DA_LT_Mob_DrownedArmor_Final_3`, `DA_LT_Mob_DrownedArmor_Final_4`, `DA_LT_Mob_DrownedCrab_Final_2`, `DA_LT_Mob_DrownedCrab_Final_3`, `DA_LT_Mob_DrownedCrab_Final_4`, and their `Rss` component loot tables.

Direct `UnrealPak.exe -List` against the installed base pak failed with an encryption-key error, so installed game files still are not a replacement for targeted FModel export coverage.

## UE4SS 06474186 Discovery Evidence

On 2026-05-19, the local Windrose UE4SS install was updated to the Nexus Windrose experimental build with Git marker `06474186`.

User test results after the update:

- `ptd ping` returned `pong`.
- `Generate .usmap` succeeded and produced `R5-5.6.1-0+UE5-06474186.usmap`.
- `Dump Objects` succeeded; dumping `GUObjectArray` took `4.9163139` seconds.
- SDK generation succeeded in `13.2991689` seconds.
- `Dump All Actors` crashed the game.

Conclusion:

- Stable tools for this route: Object Dump, generated `.usmap`, generated Lua types, and narrow read-only scouts.
- Unsafe normal workflow: full actor dumping.
- Spawn mapping should use known class/name probes with hard caps instead of broad actor enumeration.

## Runtime BusinessRules Load Scout

Created on 2026-05-19:

```text
mods/WR_DrownedEnemyDirector_v001/source/ue4ss/WR_DrownedBusinessRulesScout
```

Purpose:

- read-only runtime proof for hidden `/R5BusinessRules/...` Drowned customization and loot paths,
- no startup mutation, no spawning, no AI edits, no loot edits, no save/world writes,
- F10 runs the report, F11 disables further scans for the current session,
- console command, when available: `drownedbr status`, `drownedbr report`, `drownedbr disable`.

Scout target groups:

- Drowned customization preset candidates under `/R5BusinessRules/Character/Customization/AI/Drowned/Preset`.
- Drowned, Armored Drowned, and Crab Drowned loot-table candidates under `/R5BusinessRules/LootTables/Mobs`.
- Drowned, Armored Drowned, and Crab Drowned loot override candidates under `/R5BusinessRules/LootTablesOverrides/Mobs`.

Evidence policy:

- `target-found` with a class/name from this scout can promote that path from `candidate` to `runtime-confirmed`.
- `target-miss` does not prove the asset is absent; it may mean the path, object suffix, plugin virtual path, or load context is wrong.
- Keep the full UE4SS log local. Copy only the relevant `target-found`, `target-miss`, class, and property lines back into this note.

2026-05-19 local / 2026-05-20 UTC report result:

- `drownedbr report` completed with `targets=19 found=19 missed=0`.
- Runtime-confirmed classes included `R5CharacterCustomizationPresetArchetype`, `R5CharacterCustomizationPresetParams`, `R5BLLootParams`, and `R5OverridesDeathLootParams`.
- Drowned, Armored Drowned, and Crab Drowned loot table targets exposed `LootTableId`, `LootTableType`, and `LootData`.
- Drowned, Armored Drowned, and Crab Drowned loot override targets exposed `LootModifiers`.
- Evidence summary: `mods/WR_DrownedEnemyDirector_v001/sessions/2026-05-20_drowned_scout_reports/summary.md`.

## Runtime Drowned Class Scout

Created on 2026-05-19:

```text
mods/WR_DrownedEnemyDirector_v001/source/ue4ss/WR_DrownedRuntimeScout
```

Purpose:

- read-only runtime proof for known Drowned Blueprint classes and `R5BLGameplaySpawner` class-family presence,
- no startup scans, no hotkeys, no spawning, no AI edits, no loot edits, no save/world writes,
- console command, when available: `drownedrt status`, `drownedrt report`, `drownedrt disable`, `drownedrt enable`,
- capped output per class; direct property probes are disabled by default and limited to a small allowlist if manually enabled.

Initial target classes:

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

2026-05-19 local / 2026-05-20 UTC report result:

- `drownedrt report` completed without actor dumping or mutation.
- Result was `classes=10 reported=0 errors=10`.
- Treat this as inconclusive for live Drowned actor/spawner presence. It does not disprove the Drowned Blueprint paths or the `R5BLGameplaySpawner` class lead.
- Next proof should use Object Dump names, generated `.usmap`/Lua type output, or a visible Drowned test location rather than full actor dumping.
- Current chosen next in-game step: find a normal visible Drowned in a throwaway/local world, avoid quest/story-critical areas, stay close enough for it to be loaded, run `drownedrt report`, then use `Copy + Prepare Analysis` to bring back only the useful runtime lines.

Next Drowned research needs:

- targeted FModel exports for `/R5BusinessRules/LootTables/Mobs` and `/R5BusinessRules/LootTablesOverrides/Mobs` if loot editing becomes part of the first pass,
- targeted exports for spawner, encounter, POI, biome, population, or island-generator folders before changing where Drowned appear,
- a fresh asset request/index run after those exports are available.

## Confirmed Baseline Drowned Rows

These values come from `CT_CharactersAttributes.json` and are referenced by the exported default attribute GameplayEffects.

| Row | Value |
|---|---:|
| `Crab_Drowned_Health` / `Crab_Drowned_MaxHealth` | 1100 |
| `Crab_Drowned_Stamina` / `Crab_Drowned_MaxStamina` | 100 |
| `Crab_Drowned_StaminaRegRate` | 75 |
| `Crab_Drowned_Armor` | 0 |
| `Crab_Drowned_MaxPosture` | 40 |
| `Crab_Drowned_PostureRegRate` | 10 |
| `Crab_Drowned_StaggerDefence` | 3 |
| `Crab_Drowned_DefencePwr` / `Crab_Drowned_AttackPwr` | 120 |
| `Drowned_Naked_Health` / `Drowned_Naked_MaxHealth` | 1760 |
| `Drowned_Naked_Stamina` / `Drowned_Naked_MaxStamina` | 100 |
| `Drowned_Naked_StaminaRegRate` | 75 |
| `Drowned_Naked_Armor` | 0 |
| `Drowned_Naked_MaxPosture` | 60 |
| `Drowned_Naked_PostureRegRate` | 10 |
| `Drowned_Naked_StaggerDefence` | 3 |
| `Drowned_Naked_DefencePwr` / `Drowned_Naked_AttackPwr` | 120 |
| `Drowned_Naked_SlashWkn` | 0 |
| `Drowned_Naked_FireWkn` | 0.4 |
| `Drowned_Armored_Health` / `Drowned_Armored_MaxHealth` | 2000 |
| `Drowned_Armored_Stamina` / `Drowned_Armored_MaxStamina` | 100 |
| `Drowned_Armored_StaminaRegRate` | 75 |
| `Drowned_Armored_Armor` | 40 |
| `Drowned_Armored_MaxPosture` | 80 |
| `Drowned_Armored_PostureRegRate` | 10 |
| `Drowned_Armored_StaggerDefence` | 4 |
| `Drowned_Armored_DefencePwr` / `Drowned_Armored_AttackPwr` | 140 |
| `Drowned_Armored_CrudeWkn` / `Drowned_Armored_PierceWkn` | 0 |
| `Drowned_Armored_FireWkn` | 0.4 |
| `Drowned_Spitter_Health` / `Drowned_Spitter_MaxHealth` | 1760 |
| `Drowned_Spitter_Stamina` / `Drowned_Spitter_MaxStamina` | 100 |
| `Drowned_Spitter_StaminaRegRate` | 75 |
| `Drowned_Spitter_Armor` | 0 |
| `Drowned_Spitter_MaxPosture` | 40 |
| `Drowned_Spitter_PostureRegRate` | 10 |
| `Drowned_Spitter_StaggerDefence` | 3 |
| `Drowned_Spitter_DefencePwr` / `Drowned_Spitter_AttackPwr` | 120 |
| `Drowned_Spitter_SlashWkn` | 0 |
| `Drowned_Spitter_FireWkn` | 0.4 |

## Confirmed Aggression/Movement Params

| Asset | Wander | Aggression Radius | Aggression Speed | Chase Radius | Spawn Zone Radius | Notes |
|---|---:|---:|---:|---:|---:|---|
| `/Game/Gameplay/Character/AI/Mob/Drowned/Behavior/DA_Mob_Drowned_AIPawnParams` | 75 | 1500 | 312 | 2000 | 1000 | Shared by regular Drowned Naked; Armored appears to inherit or override less directly in the exported Blueprint. |
| `/Game/Gameplay/Character/AI/Mob/Drowned/DrownedSpitter/Behavior/DA_Mob_Drowned_Spitter_AIPawnParams` | 75 | 1500 | 244 | 2000 | 1000 | Spitter-specific pawn params. |
| `/Game/Gameplay/Character/AI/Mob/Crab_Drowned/Behavior/DA_Mob_Crab_Drowned_AIPawnParams` | 100 | 1000 | 420 | 1500 | 700 | Crab Drowned is a nearby family member; include only if we decide it is in the first Drowned family scope. |

## Target Discovery Checklist

For each Drowned target, record:

```text
Visible name:
Search terms used:
Cooked asset path:
Asset class:
Runtime class:
Runtime object path/name:
Related data table or row:
Related ability/effect path:
Related AI pawn/agent/state-tree path:
Related equipment/weapon path:
Related loot/drop table:
Related spawner/POI/encounter/biome:
Quest/recruit/story risk:
Evidence source:
Confidence:
Next test:
```

## Recommended First Proof

Use the tracked source-only proof spec:

```text
mods/WR_DrownedEnemyDirector_v001/source/cooked-data/first-proof-drowned-naked-health.json
```

First proof shape:

1. Target only `Drowned_Naked_Health` and `Drowned_Naked_MaxHealth` in `/Game/Gameplay/Character/Player/Parameters/CT_CharactersAttributes`.
2. Leave Spitter and Armored Drowned health rows unchanged as controls.
3. Do not build from FModel JSON bodies; use them only as evidence for row names and references.
4. Build one local-only cooked-data candidate only after the source container and `pak-iostore` sidecar route are reviewed.
5. Test locally in a throwaway world.
6. Only after local proof, test dedicated server start, client join, changed Drowned behavior, respawn proof, and uninstall proof.

## Deferred Until After First Proof

- Rare weapon loot edits.
- Special dropped-loot push behavior.
- Direct spawn-pool replacement.
- Site-by-site spawn scheduling.
- Editor UI implementation.
- Runtime mutation beyond read-only scouts.
