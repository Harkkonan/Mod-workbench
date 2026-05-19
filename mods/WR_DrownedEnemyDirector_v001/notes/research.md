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

## Current Local Evidence Gap

`WindroseModWorkbench/settings.json` currently points to:

```text
C:\Users\Brian\OneDrive\Documents\New project\FModel\Output\Exports\R5
```

That path was not present during this research pass. Direct `UnrealPak.exe -List` against the installed base pak failed with an encryption-key error, so the installed game files were not a replacement for the missing FModel export tree.

Next Drowned research needs either:

- a restored/reconfigured FModel export path, or
- a fresh asset request/index run after FModel exports are available.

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

1. Restore or rebuild the local FModel asset export/index.
2. Find Drowned stat/AI assets by path and reference search.
3. Pick one non-quest Drowned variant and one low-blast-radius lever, preferably health or aggression.
4. Build one tiny cooked-data candidate.
5. Test locally in a throwaway world.
6. Only after local proof, test dedicated server start, client join, changed Drowned behavior, respawn proof, and uninstall proof.

## Deferred Until After First Proof

- Rare weapon loot edits.
- Special dropped-loot push behavior.
- Direct spawn-pool replacement.
- Site-by-site spawn scheduling.
- Editor UI implementation.
- Runtime mutation beyond read-only scouts.
