# Drowned Target Catalog

Created: 2026-05-19

Confidence legend:

- `candidate`: found by search or prior notes, not yet linked enough to change.
- `linked`: static references connect the target to related assets.
- `runtime-confirmed`: runtime evidence confirms the target.
- `mod-proven`: a package changed behavior in game.

## Known Linked Visual And Composite Leads

| Purpose | Asset path | Class | Confidence | Notes |
|---|---|---|---|---|
| Full Drowned mob donor | `/Game/Gameplay/Character/AI/Mob/Drowned/BP_Mob_Drowned_Naked` | BlueprintGeneratedClass | linked | Carries AI, combat, faction, death, movement, and loot behavior. Use as evidence, not as a passive visual replacement. |
| Regular Drowned mesh | `/Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Meshes/SK_Drowned_Male_01` | SkeletalMesh | linked | Prior TradeNetwork visual fallback. |
| Regular Drowned material | `/Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Materials/MI_Drowned_Male_Medium` | MaterialInstanceConstant | linked | Prior TradeNetwork material fallback. |
| Drowned animation class | `/Game/Character/Animation_Blueprints/Human/Regular/Drowned/ABP_Drowned` | AnimBlueprintGeneratedClass | candidate | May require AI-side state; keep out of passive visual tests until proven. |
| Naked Drowned composite params | `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_CompositeMeshComponentParams` | DataAsset | linked | Visual/composite lead only. |
| Drowned body type params | `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_BodyTypesParams` | DataAsset | linked | Visual/composite lead only. |
| Drowned morph params | `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_MorphParams` | DataAsset | linked | Visual/composite lead only. |
| Drowned customization preset, older note | `/R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_CompositeMeshComponentPresetParams` | R5CharacterCustomizationPresetParams | runtime-confirmed | `drownedbr report` loaded this at runtime on 2026-05-19 local / 2026-05-20 UTC. It exposes `ArchetypePresets`; no editing route proven. |
| Drowned customization preset, current container lead | `/R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_Preset_Archetype01` | R5CharacterCustomizationPresetArchetype | runtime-confirmed | `drownedbr report` loaded this at runtime on 2026-05-19 local / 2026-05-20 UTC. It exposes preset/body/skin fields; no editing route proven. |

## Confirmed Gameplay Leads From Current FModel Export

Evidence source for this section:

```text
C:\Dev\Fmodel Exports\Exports\R5
```

| Purpose | Asset path | Class | Confidence | Notes |
|---|---|---|---|---|
| Naked Drowned mob | `/Game/Gameplay/Character/AI/Mob/Drowned/BP_Mob_Drowned_Naked` | BlueprintGeneratedClass | linked | Links ability-system params, AI pawn params, agent params, equipment params, death params, and Drowned loot table paths. Best first runtime target. |
| Armored Drowned mob | `/Game/Gameplay/Character/AI/Mob/Drowned/BP_Mob_Drowned_Armored` | BlueprintGeneratedClass | linked | Links Armored ability-system params and DrownedArmor loot table paths. Confirm inherited/shared AI params before editing. |
| Drowned Spitter mob | `/Game/Gameplay/Character/AI/Mob/Drowned/DrownedSpitter/BP_Mob_Drowned_Spitter` | BlueprintGeneratedClass | linked | Links Spitter ability-system params and Spitter AI pawn params. Includes throw and channeling-beam abilities. |
| Crab Drowned mob | `/Game/Gameplay/Character/AI/Mob/Crab_Drowned/BP_Mob_Crab_Drowned` | BlueprintGeneratedClass | linked | Adjacent Drowned-family creature with its own AI, attributes, death, and loot params. Include only if family scope deliberately includes Crab Drowned. |
| Character attribute table | `/Game/Gameplay/Character/Player/Parameters/CT_CharactersAttributes` | CurveTable | linked | Holds baseline Drowned health, stamina, armor, posture, attack, defense, and weakness rows used by default attribute effects. |
| Naked default attributes | `/Game/Gameplay/Character/AI/Mob/Drowned/Params/GE_Mob_Drowned_Naked_DefaultAttributes` | GameplayEffect Blueprint | linked | References `Drowned_Naked_*` rows in `CT_CharactersAttributes`. Good first stats lever. |
| Armored default attributes | `/Game/Gameplay/Character/AI/Mob/Drowned/Params/GE_Mob_Drowned_Armored_DefaultAttributes` | GameplayEffect Blueprint | linked | References `Drowned_Armored_*` rows in `CT_CharactersAttributes`. |
| Spitter default attributes | `/Game/Gameplay/Character/AI/Mob/Drowned/DrownedSpitter/Params/GE_Mob_Drowned_Spitter_DefaultAttributes` | GameplayEffect Blueprint | linked | References `Drowned_Spitter_*` rows in `CT_CharactersAttributes`. |
| Crab default attributes | `/Game/Gameplay/Character/AI/Mob/Crab_Drowned/Params/GE_Mob_Crab_Drowned_DefaultAttributes` | GameplayEffect Blueprint | linked | References `Crab_Drowned_*` rows in `CT_CharactersAttributes`. |
| Regular Drowned AI pawn params | `/Game/Gameplay/Character/AI/Mob/Drowned/Behavior/DA_Mob_Drowned_AIPawnParams` | R5AIPawnParams | linked | Contains `WanderSpeed=75`, `AggressionRadius=1500`, `AggressionSpeed=312`, `ChasingRadius=2000`, `SpawnZoneRadius=1000`. Good first aggression lever after stat proof. |
| Spitter AI pawn params | `/Game/Gameplay/Character/AI/Mob/Drowned/DrownedSpitter/Behavior/DA_Mob_Drowned_Spitter_AIPawnParams` | R5AIPawnParams | linked | Contains `WanderSpeed=75`, `AggressionRadius=1500`, `AggressionSpeed=244`, `ChasingRadius=2000`, `SpawnZoneRadius=1000`. |
| Crab AI pawn params | `/Game/Gameplay/Character/AI/Mob/Crab_Drowned/Behavior/DA_Mob_Crab_Drowned_AIPawnParams` | R5AIPawnParams | linked | Contains `WanderSpeed=100`, `AggressionRadius=1000`, `AggressionSpeed=420`, `ChasingRadius=1500`, `SpawnZoneRadius=700`. |
| Regular Drowned agent params | `/Game/Gameplay/Character/AI/Mob/Drowned/Behavior/DA_Mob_Drowned_AgentParams` | R5AS_AgentParams | linked | Contains collector/categorizer/target-selector logic. More risky than pawn speed/radius fields. |
| Regular Drowned death params | `/Game/Gameplay/Character/AI/Mob/Drowned/Params/DeathParams/DA_Mob_Drowned_DeathParams` | R5DeathParams | linked | References base actor death params and personal death params. Loot-push behavior is not proven here yet. |
| Regular Drowned loot table | `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_Drowned_Final` | R5BLLootParams | runtime-confirmed | Runtime loaded by `drownedbr report`; exposes `LootTableId`, `LootTableType`, and `LootData` count 3. |
| Regular Drowned loot table, current container leads | `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_Drowned_Final_2`, `_3`, `_4` | R5BLLootParams | runtime-confirmed | Runtime loaded by `drownedbr report`; each exposes `LootData` count 3. Needs FModel export or cooked source proof before editing. |
| Regular Drowned loot override | `/R5BusinessRules/LootTablesOverrides/Mobs/DA_ODL_Mob_Drowned` | R5OverridesDeathLootParams | runtime-confirmed | Runtime loaded by `drownedbr report`; exposes `LootModifiers` count 20. |
| Armored Drowned loot table | `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final` | R5BLLootParams | runtime-confirmed | Runtime loaded by `drownedbr report`; exposes `LootData` count 3. |
| Armored Drowned loot table, current container leads | `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_2`, `_3`, `_4` | R5BLLootParams | runtime-confirmed | Runtime loaded by `drownedbr report`; each exposes `LootData` count 3. Needs FModel export or cooked source proof before editing. |
| Armored Drowned old-key loot tables | `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_OldKey`, `_2_OldKey` | R5BLLootParams | runtime-confirmed | Runtime loaded by `drownedbr report`; each exposes `LootData` count 4. Treat as compatibility/history leads, not first-edit targets. |
| Armored Drowned loot override | `/R5BusinessRules/LootTablesOverrides/Mobs/DA_ODL_Mob_DrownedArmor` | R5OverridesDeathLootParams | runtime-confirmed | Runtime loaded by `drownedbr report`; exposes `LootModifiers` count 22. |
| Crab Drowned loot table | `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedCrab_Final` | R5BLLootParams | runtime-confirmed | Runtime loaded by `drownedbr report`; exposes `LootData` count 3. |
| Crab Drowned loot table, current container leads | `/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedCrab_Final_2`, `_3`, `_4` | R5BLLootParams | runtime-confirmed | Runtime loaded by `drownedbr report`; each exposes `LootData` count 3. Needs FModel export or cooked source proof before editing. |
| Crab Drowned loot override | `/R5BusinessRules/LootTablesOverrides/Mobs/DA_ODL_Mob_DrownedCrab` | R5OverridesDeathLootParams | runtime-confirmed | Runtime loaded by `drownedbr report`; exposes `LootModifiers` count 20. |

## First Proof Candidate

Tracked source-only spec:

```text
mods/WR_DrownedEnemyDirector_v001/source/cooked-data/first-proof-drowned-naked-health.json
```

| Purpose | Target | Baseline | Proof value | Confidence | Notes |
|---|---|---:|---:|---|---|
| Naked Drowned current health | `CT_CharactersAttributes` row `Drowned_Naked_Health` | 1760 | 1400 | linked | Tiny local-only cooked-data proof candidate. |
| Naked Drowned max health | `CT_CharactersAttributes` row `Drowned_Naked_MaxHealth` | 1760 | 1400 | linked | Keep current/max health aligned for a clean proof. |
| Spitter health control | `Drowned_Spitter_Health` / `Drowned_Spitter_MaxHealth` | 1760 | unchanged | linked | Nearby Drowned-family control. |
| Armored health control | `Drowned_Armored_Health` / `Drowned_Armored_MaxHealth` | 2000 | unchanged | linked | Keeps first blast radius small. |

Do not stage extracted FModel JSON or generated cooked packages from this spec. It is a reviewed target and test plan, not a packaged asset.

## Runtime Scout Coverage

`WR_DrownedBusinessRulesScout` is available under:

```text
mods/WR_DrownedEnemyDirector_v001/source/ue4ss/WR_DrownedBusinessRulesScout
```

It probes the Drowned BusinessRules preset and loot/override paths above with `StaticFindObject` and `LoadAsset`. On 2026-05-19 local / 2026-05-20 UTC, `drownedbr report` returned `targets=19 found=19 missed=0`, promoting the configured BusinessRules targets above to `runtime-confirmed`. This is path/class/load proof, not an editing or behavior proof.

`WR_DrownedRuntimeScout` is available under:

```text
mods/WR_DrownedEnemyDirector_v001/source/ue4ss/WR_DrownedRuntimeScout
```

It probes only configured known Drowned classes and `R5BLGameplaySpawner` class-family names with hard caps. It has no hotkeys and no mutation. On 2026-05-19 local / 2026-05-20 UTC, `drownedrt report` returned `classes=10 reported=0 errors=10`; treat that as inconclusive for live actor/spawner presence.

Do not use full UE4SS actor dumping for normal spawn mapping. It crashed Windrose after the 06474186 UE4SS update on 2026-05-19.

## Needed Categories

The following target classes still need a fresh asset-library pass or targeted FModel export:

- Direct editable cooked package route for `CT_CharactersAttributes` and related default GameplayEffects.
- Reviewed local build route for the first Naked Drowned health proof, including original container provenance and complete `pak-iostore` sidecars.
- Drowned state-tree params, calm/aggressive StateTrees, and whether simple aggression changes require them.
- Attack/damage params and whether they are safer than attribute-row attack values.
- Equipment/weapon loadout params, especially before adding rare weapons.
- Actual BusinessRules loot/drop table JSON for referenced Drowned loot assets.
- Drowned spawn groups, encounter data, POI links, biome links, camp/ship links, and respawn timers.

## Candidate Behavior Leads

| Purpose | Asset path | Class | Confidence | Notes |
|---|---|---|---|---|
| Drowned Spitter aggressive state tree | `/Game/Gameplay/Character/AI/Mob/Drowned/DrownedSpitter/Behavior/ST_Mob_Drowned_Spitter_Aggressive` | StateTree | candidate | Found in `_analysis/WindroseAssetLibrary/requests/20260517-063143-AlphaGoatProject_goat_spawner_pak_targets.json` as cached content evidence. Needs fresh export preview and reference mapping before editing. |

## Exclusion Rules

Exclude until proven safe:

- quest spawners
- recruit spawners
- tutorial spawners
- boss spawners
- story POIs
- hidden or unreleased enemies
- direct player inventory/economy grants
- save edits

## First Search Terms

Use these once the FModel export/index is restored:

```text
Drowned
Mob_Drowned
BP_Mob_Drowned
DA_Mob_Drowned
Regular_Drowned
Armored_Drowned
Drowned_Naked
AIPawnParams
AgentParams
StateTreeParams
AbilitySystemParams
DefaultAttributes
DamageParams
Loot
Drop
Spawner
Encounter
POI
```
