# Drowned Enemy Director

Workspace ID: `WR_DrownedEnemyDirector_v001`

## Purpose

Drowned Enemy Director is a planned public-intended Windrose mod and authoring workflow for editing known Drowned enemy variants and placing those variants into safe spawn locations.

The long-term goal is a character-editor-like UI that lets the author tune Drowned enemy attributes, aggression, stamina, health, loot, special behavior, and spawn placement. The public gameplay package should be generated from those settings as cooked-data overrides after the targets are proven.

## Current Status

- Release channel: `lab`
- Confidence: `candidate`
- Current package status: research plus source-only read-only UE4SS scouts and first cooked-data proof spec
- Current installable package: none
- Intended first proof: tiny cooked-data Naked Drowned health row change
- Intended release route: generated `pak-iostore` package for dedicated server plus required clients
- Workspace classification: `hybrid`

This workspace is source-only right now. It does not install anything into the game and does not include generated paks. The proof spec under `source/cooked-data` records the first tiny target without copying extracted game asset bodies. The UE4SS scouts under `source/ue4ss` are local lab helpers only and are not public packages.

## Runtime Scout Profiles

The two Drowned UE4SS scouts are separate console-only profiles. They do not use the Workbench file-backed dashboard command/ack bridge, so there is no `dashboard-command.txt` or `dashboard-command-ack.txt` for them. Run these commands directly in the UE4SS console while the scout is installed locally.

`WR_DrownedBusinessRulesScout` uses profile `drownedbr`, console prefix `drownedbr`, and version marker `v001-read-only-loadobject`.

- `drownedbr help`: list the scout commands.
- `drownedbr status`: print read-only status, target count, last result, and console state.
- `drownedbr report`: run the bounded BusinessRules path load report.
- `drownedbr disable`: disable further scans for this session.
- `drownedbr enable`: re-enable scans for this session.

`WR_DrownedRuntimeScout` uses profile `drownedrt`, console prefix `drownedrt`, and version marker `v001-narrow-read-only`.

- `drownedrt help`: list the scout commands.
- `drownedrt status`: print read-only status, configured class count, cap, direct-property state, and last result.
- `drownedrt report`: run the capped known-class report.
- `drownedrt disable`: disable runtime scans for this session.
- `drownedrt enable`: re-enable runtime scans for this session.

Only `status` is Mobile/LAN-safe in the manifest. `report` is a bounded scout command but should be run deliberately from the desktop/console during local lab testing because it touches runtime object discovery. Neither scout mutates AI, loot, spawners, attributes, inventory, saves, or world state.

## Scope

First enemy family:

- Drowned

Allowed first-pass goals:

- Identify Drowned combat, attribute, AI, loot, visual, and spawner assets.
- Build a small association map for visible enemy names, cooked paths, runtime classes, data assets, and spawn locations.
- Prefer a small stats or aggression change before modifying spawn pools.
- Keep quest, recruit, tutorial, boss, and story-critical spawners out of scope unless a future proof explicitly clears one.

Deferred goals:

- Rare weapon loot injection.
- Special dropped-loot push behavior.
- Broad spawn pool replacement.
- Site-by-site spawn directing.
- Public UI/editor release.

## Planned Architecture

This is not one simple runtime mod. Treat it as a hybrid workspace:

- `tool-only` authoring UI: a Workbench editor surface for Drowned enemy presets.
- `pak-iostore` generated gameplay package: cooked-data output for dedicated-server-first testing and public release.
- Optional `ue4ss-lua` scouts: local read-only lab helpers for runtime verification only. `WR_DrownedBusinessRulesScout` checks hidden BusinessRules path loads, and `WR_DrownedRuntimeScout` checks known Drowned/spawner classes with hard caps.

Public packages should not depend on runtime mutation, dashboard bridge commands, or hidden multiplayer behavior.

## Safety

Spawner and AI work can affect multiplayer, save/world state, and server authority. The safe default is:

- no startup mutation
- no direct spawning
- no runtime spawn replacement in public builds
- no quest/recruit/tutorial/boss/story locations
- no mobile/LAN mutating commands
- no public `mutating-lab` or `server-risk` bridge commands
- no full actor dumping as a normal workflow; `Dump All Actors` crashed Windrose during the 2026-05-19 UE4SS 06474186 test

Testing should use a throwaway local world first, then a dedicated-server proof only after local behavior works.

Success means:

- existing Drowned behavior changes when expected
- newly spawned Drowned use the changed data
- respawned Drowned use the changed data
- uninstall returns future spawns to vanilla behavior
- no crashes
- no quest breakage
- no save corruption

## Known Evidence

Prior TradeNetwork visual work found these Drowned visual donor paths:

- `/Game/Gameplay/Character/AI/Mob/Drowned/BP_Mob_Drowned_Naked`
- `/Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Meshes/SK_Drowned_Male_01`
- `/Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Materials/MI_Drowned_Male_Medium`
- `/Game/Character/Animation_Blueprints/Human/Regular/Drowned/ABP_Drowned`
- `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_CompositeMeshComponentParams`
- `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_BodyTypesParams`
- `/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_MorphParams`
- `/R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_CompositeMeshComponentPresetParams`

These are linked visual/composite leads, not enough by themselves for combat, loot, or spawner editing.

The 2026-05-19 UE4SS 06474186 test sharpened the safe discovery route:

- `Generate .usmap` succeeded and produced `R5-5.6.1-0+UE5-06474186.usmap`.
- `Dump Objects` succeeded and generated useful object/class evidence.
- UE4SS SDK generation succeeded.
- `Dump All Actors` crashed the game and should be treated as unsafe for normal spawn mapping.

Use Object Dump, `.usmap`, generated Lua types, and narrow crash-guarded scouts instead of broad live actor enumeration.

## Current Blockers

- FModel is not currently browsing all `R5BusinessRules` plugin virtual paths, even though raw container scans found Drowned BusinessRules names in `pakchunk0` client and dedicated-server containers.
- Direct UnrealPak listing of the installed pak failed because the game pak requires an encryption key.
- Actual Drowned BusinessRules loot/customization objects still need FModel JSON export or runtime `LoadAsset` proof.
- Drowned combat/stat leads are linked; loot/spawner target paths still need stronger proof before editing.
- Cooked-data packaging is not yet proven for `CT_CharactersAttributes`; FModel JSON is evidence, not a cooked asset source.

## Next Step

Keep the first proof focused on the tracked source spec:

```text
mods/WR_DrownedEnemyDirector_v001/source/cooked-data/first-proof-drowned-naked-health.json
```

That spec targets only `Drowned_Naked_Health` and `Drowned_Naked_MaxHealth` as a local throwaway proof. Do not build or publish it until the cooked asset source and `pak-iostore` sidecar route are reviewed.

Install local read-only scouts only when ready to test in game:

```text
mods/WR_DrownedEnemyDirector_v001/source/ue4ss/WR_DrownedBusinessRulesScout
mods/WR_DrownedEnemyDirector_v001/source/ue4ss/WR_DrownedRuntimeScout
```

The next in-game proof should be a visible-Drowned runtime pass:

1. Load a throwaway/local world.
2. Find a normal visible Drowned away from quest, recruit, tutorial, boss, or story locations.
3. Stay near enough that the Drowned is active/loaded, then run `drownedrt report`.
4. Use `Copy + Prepare Analysis` and keep only useful resolved/missed or `object-summary` lines in the research notes.

Run `drownedbr report` again only if we need to re-check hidden BusinessRules path loading. Do not use full actor dumping for this pass. If the visible-Drowned `drownedrt report` still returns no objects, refine class names from Object Dump, the generated `.usmap`, or generated Lua types instead of broadening the scan.

After that, continue the focused Drowned asset discovery pass and keep the target catalog separated by:

- Drowned visible names and variants
- Drowned Blueprint/runtime classes
- attribute and ability-system data
- AI pawn, agent, state-tree, perception, aggression, and attack data
- melee/ranged damage data
- loot/drop tables and weapon equipment data
- spawner, POI, encounter, camp, ship, and biome links
- quest/recruit/story exclusions
