# Windrose FModel Asset Library Guide

Created: 2026-05-15
Last updated: 2026-05-23

## Purpose

The Workbench Asset Library uses the local FModel export tree as a private search index for mod research. Its primary goal is to grow into a searchable asset/name relationship library for Windrose.

It is meant to help find and connect:

- player-visible names
- asset paths
- readable JSON properties
- Blueprint/DataAsset names
- UI names and widget paths
- loot tables
- recipes
- equipment slots and item data
- spawners and POIs
- Companion actor classes
- UE4SS runtime classes and object names
- evidence that can guide or validate a mod

Default local export path:

`<local-only FModel export path>` (for example, a private ignored folder outside Git).

## Ethical Boundary

The full FModel export is game-owned content. Keep it local, ignored by Git, and out of shared mod packages.

Use FModel exports to learn:

- asset paths
- property names
- relationships between assets
- likely override targets
- runtime log keywords to look for

Use the relationship library to store conclusions and pointers, not extracted game content.

Do not use FModel exports to redistribute proprietary game assets unless the game's modding terms clearly permit it.

## Recommended Workflow

1. Search the Asset Library for the mod topic.
2. Preview readable JSON files inside the dashboard.
3. Attach local references to a research topic when an asset matters.
4. Pair static FModel findings with UE4SS logs or in-game tests.
5. Copy only conclusions, paths, and small notes into durable mod docs.
6. Keep extracted assets, bulk JSON exports, cooked files, and screenshots local-only unless a specific file is intentionally curated, cleared by Source Policy review, and allowed by the game's modding terms or other explicit permission.

For broader questions, use the dashboard's Asset `Research Request` panel. It creates a local dossier from a natural-language request plus optional search terms, combining asset matches, saved searches, existing notes, local references, recent log evidence, and candidate relationship seeds.

## Relationship Record Goal

When a useful game name is discovered, store a compact relationship record.

Minimum fields:

```text
visibleName:
topic:
searchTerms:
cookedAssetPaths:
assetPrefix:
baseAssetName:
descriptor:
variant:
suffix:
assetClasses:
runtimeClasses:
runtimeObjectPaths:
uiWidgetPaths:
dataTables:
rowNames:
lootRecipeEquipmentSpawnerPoiLinks:
companionClasses:
evidenceSources:
confidence:
lastVerified:
notes:
```

Confidence should be explicit:

- `candidate`: found by name/path search only.
- `linked`: static references connect it to related assets.
- `runtime-confirmed`: UE4SS, Companion, or an in-game test confirmed it.
- `mod-proven`: a mod or package changed the expected behavior.

The Workbench should make these records searchable by visible name, cooked path, class name, property name, row name, mod, session, confidence, and evidence source.

The dashboard Asset page now keeps local relationship confidence records under `_analysis/WindroseAssetLibrary/relationships/`. These records are local-only evidence indexes, not release files. `mod-proven` promotion requires an existing linked Workbench/mod session summary or session folder; weaker confidence levels should still name the static, runtime, Companion, Agent, or note evidence that supports the relationship.

Unreal naming compatibility:

- Preserve exact Windrose cooked paths.
- Also parse Epic-style names shaped like `AssetTypePrefix_AssetName_Descriptor_OptionalVariant`.
- Prefer Epic's official prefixes for new catalog metadata, including `SM_` for Static Mesh, `S_` for Sound, `T_` for Texture, `M_` for Material, `MI_` for Material Instance, `BP_` for Blueprint, `WBP_` for Widget Blueprint, `CT_` for Curve Table, and `DT_` for Data Table.
- Also recognize common shipped or community prefixes such as `DA_`, `GE_`, and `GA_` when Windrose assets use them.
- Do not rename extracted or game-owned assets; use the parsed naming fields only for cataloging and search.

## When To Re-Export From FModel

Re-export targeted assets when:

- Windrose updates
- an asset path from old notes no longer exists
- UE4SS logs mention a class or object not in the current export tree
- a mod idea needs a new asset family, such as recipes, rewards, equipment, POIs, or UI

Do not re-export everything unless the goal is to rebuild the local reference index.

## Workbench Rules

- The dashboard may search local FModel exports.
- The dashboard may preview readable JSON/TXT/MD exports.
- The dashboard should create local reference notes instead of copying bulk asset content.
- `_analysis/WindroseAssetLibrary/` is local research output and should remain ignored by Git.
- Shared mods should include original mod code/config only, not extracted game assets.

## Large Export Handling

When a folder export takes a long time, do not immediately read every JSON body.

Use this order:

1. Build the dashboard metadata index.
2. Review counts, sizes, recent files, and top folders.
3. Search paths first with JSON content search turned off.
4. Open only the few JSON files that look relevant.
5. Attach references for useful paths instead of copying the exports into tracked docs.
6. Save expensive search results as snapshots when they are useful.

## Saved Searches

The dashboard can save Asset search result snapshots under `_analysis/WindroseAssetLibrary/saved-searches/`.

Use saved searches for terms that take a while or that you expect to revisit, such as `Loot`, `Inventory`, `Reward`, `Recipe`, `Equipment`, `Tooltip`, `Clay`, or `Piastre`.

Saved searches are snapshots. If more FModel exports are added later, rerun the search and save it again.

## Research Request Dossiers

Request dossiers live under `_analysis/WindroseAssetLibrary/requests/` and remain local-only.

Use them when a mod asks for "everything we know" about a target such as a currency, reward path, equipment slot, widget, recipe, loot table, POI, or runtime class. A dossier is meant to collect leads and evidence in one place, then guide the next preview, UE4SS scout, or mod test.

Do not treat a dossier match as proof by itself. Path and text matches start as `candidate` relationship seeds. Promote confidence only after static links, runtime logs, in-game evidence, Companion captures, or a mod-proven behavior change support the relationship.

