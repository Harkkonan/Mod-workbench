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
| Drowned customization preset | `/R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_CompositeMeshComponentPresetParams` | DataAsset | linked | Business-rules customization lead. |

## Needed Categories

The following target classes are not proven yet and need a fresh asset-library pass:

- Drowned attribute rows or data assets.
- Drowned default GameplayEffects.
- Drowned ability-system params.
- Drowned AI pawn params.
- Drowned agent/perception params.
- Drowned state-tree params.
- Drowned attack/damage params.
- Drowned equipment/weapon loadout params.
- Drowned loot/drop tables.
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
