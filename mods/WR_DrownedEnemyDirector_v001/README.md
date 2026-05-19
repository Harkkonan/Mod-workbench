# Drowned Enemy Director

Workspace ID: `WR_DrownedEnemyDirector_v001`

## Purpose

Drowned Enemy Director is a planned public-intended Windrose mod and authoring workflow for editing known Drowned enemy variants and placing those variants into safe spawn locations.

The long-term goal is a character-editor-like UI that lets the author tune Drowned enemy attributes, aggression, stamina, health, loot, special behavior, and spawn placement. The public gameplay package should be generated from those settings as cooked-data overrides after the targets are proven.

## Current Status

- Release channel: `lab`
- Confidence: `candidate`
- Current package status: research only
- Current installable package: none
- Intended first proof: tiny cooked-data Drowned stats or aggression change
- Intended release route: generated `pak-iostore` package for dedicated server plus required clients
- Workspace classification: `hybrid`

This workspace is source-only right now. It does not install anything into the game and does not include generated paks.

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
- Optional `ue4ss-lua` scout: local read-only or desktop-confirmed lab helper for runtime verification only.

Public packages should not depend on runtime mutation, dashboard bridge commands, or hidden multiplayer behavior.

## Safety

Spawner and AI work can affect multiplayer, save/world state, and server authority. The safe default is:

- no startup mutation
- no direct spawning
- no runtime spawn replacement in public builds
- no quest/recruit/tutorial/boss/story locations
- no mobile/LAN mutating commands
- no public `mutating-lab` or `server-risk` bridge commands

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

## Current Blockers

- The configured FModel export path in `WindroseModWorkbench/settings.json` is not currently present on this machine.
- Direct UnrealPak listing of the installed pak failed because the game pak requires an encryption key.
- Drowned combat/stat/loot/spawner target paths still need a fresh asset-library pass or other approved evidence source.

## Next Step

Run a focused Drowned asset discovery pass once FModel exports are available again. The first target catalog should separate:

- Drowned visible names and variants
- Drowned Blueprint/runtime classes
- attribute and ability-system data
- AI pawn, agent, state-tree, perception, aggression, and attack data
- melee/ranged damage data
- loot/drop tables and weapon equipment data
- spawner, POI, encounter, camp, ship, and biome links
- quest/recruit/story exclusions
