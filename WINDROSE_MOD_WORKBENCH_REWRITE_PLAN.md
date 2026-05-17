# Windrose Mod Workbench Rewrite Plan

## Purpose

Remake the original Windrose Pak Workbench into a cleaner, pipeline-safe tool that can be understood by future modders, server hosts, or external tools without needing our chat history.

Current implementation status:

- The browser dashboard under `WindroseModWorkbench/Dashboard/` is the active Workbench.
- The old PowerShell WinForms workbench is retired/reference-only.
- Sections below still describe the larger rewrite target; treat WinForms-era migration language as historical unless `WindroseModWorkbench/README.txt` says the browser dashboard already implements it.

Primary long-term goal:

```text
Build a searchable asset/name relationship library for Windrose.
```

The Workbench should help modders connect player-visible names to internal cooked asset paths, Blueprint/DataAsset names, runtime UE4SS classes, UI widgets, loot tables, recipes, equipment slots, Companion actor classes, and test evidence. This relationship library is core infrastructure, not a side feature.

Working name:

```text
Windrose Mod Workbench
```

The rewrite should use stable, interoperable names similar to dedicated server managers, mod managers, and tools like WindrosePlus.

## Naming Principles

Use stable nouns for permanent app concepts.

Good names:

- Mod
- Pak
- Profile
- Runtime Tool
- Capture
- Session
- Evidence Export
- World Snapshot
- Companion Capture
- Resource Monitor

Avoid making temporary experiments part of the core app identity.

Avoid as top-level concepts:

- Clay Logger
- Pak Checker v99
- Tuner
- F7 test thing
- Workbench Pak Tab
- Treasure Scout

Experiment-specific names can still exist inside profiles, logs, or session details.

## Recommended App Name

Recommended:

```text
Windrose Mod Workbench
```

Possible folder name:

```text
WindroseModWorkbench
```

Other possible names:

- Windrose Mod Pipeline
- Windrose Mod Manager
- Windrose Server And Mod Workbench

## Proposed UI Modules

Replace the current tab structure with clearer module names:

```text
Mods
Runtime Tools
World Map
Logs
Asset Library
Test Sessions
Settings
```

Module purpose:

- Mods: install, uninstall, list paks, and run pre-game pak checks.
- Runtime Tools: install and enable UE4SS helpers.
- World Map: Companion snapshots, timed captures, object picker, map viewer.
- Logs: UE4SS log viewer, Companion feed, search, filters, exports.
- Asset Library: searchable local relationship index for FModel exports, mappings/USMAP names, UE4SS runtime discoveries, Companion captures, and session evidence.
- Test Sessions: start and end tests, add markers, bundle evidence.
- Settings: Windrose path, UE4SS path, project paths, Companion endpoint.

## Proposed Folder Structure

Long-term module target:

```text
WindroseModWorkbench/
  App/
    Main.ps1
    UI.ps1
    Settings.ps1
  Modules/
    PakManager/
    RuntimeTools/
    AssetLibrary/
    CompanionCapture/
    MapViewer/
    LogViewer/
    TestSessions/
  Profiles/
    ClayYield/
    TreasureUiScout/
  Exports/
  Docs/
```

This keeps the base app general while allowing focused test workflows to live as profiles.

## Profiles

Profiles should define focused workflows without hardcoding them into the whole app.

Example:

```text
Profiles/
  ClayYield/
    filters.json
    markers.json
    runtime-tool.json
    export-template.json
```

Future profiles could include:

- ClayYield
- TreasureUiScout
- MineralRespawn
- ShipSpawn
- DedicatedServerCheck

Each profile can define:

- search terms
- Companion filters
- marker buttons
- relevant runtime tools
- export naming
- checklist steps

## Pipeline-Safe File Naming

Use predictable names that sort well and explain themselves.

Example session folder:

```text
_analysis/WindroseModWorkbench/sessions/
  2026-05-14_ClayYield_WR_ResourceClay_MMRClayOnly10_v001/
```

Example session contents:

```text
session.json
installed-paks.json
ue4ss.log
companion-events.jsonl
companion-map.json
summary.md
```

## Interoperability Targets

Use formats other tools can read:

- json for settings and summaries
- jsonl for event streams
- log for human-readable logs
- md for review notes

The Asset Library should use structured records so relationship data can be searched, filtered, exported, and reused:

- visible display names
- search terms
- cooked asset paths
- asset classes
- runtime classes and object paths
- UI/widget paths
- data tables and row names
- loot, recipe, equipment, spawner, POI, and Companion links
- evidence sources and confidence

Avoid:

- storing important state only in GUI text
- ambiguous filenames
- hidden assumptions like "latest means the last test we did"
- UI labels that only make sense inside one experiment

## Community Standard Documents

Keep durable community-facing rules in `_analysis` so future chats and tools can find them:

- `_analysis/windrose-mod-workbench-doc-index.md`
- `_analysis/windrose-community-mod-standard.md`
- `_analysis/windrose-mod-manifest-schema.md`
- `_analysis/windrose-mod-release-workflow.md`

These documents define package layout, `mod.json`, install targets, conflict rules, release testing, backup/rollback expectations, and public mod naming.

## Migration Plan

Status: partially complete. The browser dashboard is active; remaining items are backlog/features, not a reason to keep using the old WinForms tool.

1. Freeze the old Windrose Pak Workbench as the working legacy tool. Complete; old WinForms work is retired/reference-only.
2. Create the new `WindroseModWorkbench` folder. Complete.
3. Move stable features first:
   - path settings
   - pak install
   - pak uninstall
   - pak list
   - pre-game pak check
   - UE4SS log copy
   - UE4SS log view/search
4. Add Companion map capture.
5. Add Asset Library path search and saved searches.
6. Add Runtime Tools install/enable.
7. Add Test Sessions.
8. Add relationship records that connect FModel paths, UE4SS log findings, Companion captures, and session notes.
9. Move Clay Yield into a profile.
10. Move Treasure UI Scout into a profile.
11. Retire or archive the old Workbench after the new one covers the workflow.

## First Rewrite Milestone

The first useful version should do only this:

- save paths
- install, uninstall, and list paks
- copy UE4SS log into the project
- show and search the copied log
- search the local Asset Library by path/name/content
- save useful asset/name relationship findings
- capture Companion map as quick, 5 second, 10 second, or 20 second capture
- create a test session folder
- export session evidence

Do not hardcode clay-specific behavior into the base app at this stage.

## Asset/Name Relationship Library

This is a primary Workbench goal.

The Workbench should gradually build a local, searchable knowledge base that answers questions like:

- What is this visible item, effect, resource, recipe, UI label, or actor called internally?
- Which cooked assets, data tables, Blueprint classes, widgets, and runtime objects are associated with it?
- Which names are proven by runtime evidence and which are only static-search candidates?
- Which mod or test session last touched, confirmed, or disproved a target?

The library should not store bulk extracted game content in Git. It should store compact relationship records, paths, evidence pointers, confidence, and notes.

Suggested record shape:

```text
visibleName
topic
searchTerms
cookedAssetPaths
assetClasses
runtimeClasses
runtimeObjectPaths
uiWidgetPaths
dataTables
rowNames
lootRecipeEquipmentSpawnerPoiLinks
companionClasses
evidenceSources
confidence
lastVerified
notes
```

Asset Library inputs:

- FModel export path and readable JSON previews
- mappings/USMAP class, struct, enum, function, and property names
- UE4SS log markers and read-only probes
- Companion captures and world snapshots
- mod manifests and session summaries
- local research notes

## Open Decisions

- Final app name.
- Browser dashboard is the active app stack; future work should improve it rather than revive the retired WinForms tool.
- Whether profiles are json files, folders, or both.
- Whether `WindroseTuner` should be renamed as a general runtime tool.
- What session/export format should be considered official.
- Whether dedicated-server support is a first-class module or a later profile.

## Current Recommendation

Use:

```text
Windrose Mod Workbench
```

Treat the current app as a prototype and the rewrite as a modular, profile-driven mod pipeline tool.
