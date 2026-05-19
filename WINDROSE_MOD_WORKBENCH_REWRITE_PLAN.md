# Windrose Mod Workbench Current Charter

This file keeps its legacy name for compatibility with chat starters, the
dashboard health check, and Git whitelist rules. Its content is now the current
Workbench charter, not an instruction to restart the project.

## Current State

- The browser dashboard under `WindroseModWorkbench/Dashboard/` is the active
  Windrose Mod Workbench.
- The canonical active workspace is `C:\Dev\WindroseModWorkbench`.
- The old OneDrive `Mod workbench` folder is archive-only reference storage.
- The retired PowerShell WinForms workbench and early browser-rewrite notes are
  historical only. Future work should improve the current browser dashboard
  unless a dedicated plan says otherwise.

## Workbench Purpose

Windrose Mod Workbench is the shared local pipeline for building, testing, and
documenting Windrose mods. It should make each mod understandable from tracked
files rather than chat history.

The Workbench should help with:

- maintaining standard mod folders and manifests
- installing and backing up UE4SS runtime mods and pak packages
- copying and searching UE4SS logs
- routing tiered dashboard bridge commands to supported runtime mods
- recording test sessions, evidence, confidence, and release state
- building a searchable asset/name relationship library from distilled local
  evidence

## Active Standards

Active mods belong under `mods/<ModName>/` and should use:

- `manifest/` for editable `mod.json`
- `source/` for maintained source files
- `stage/` for install-ready staged files
- `dist/` for generated local packages only
- `sessions/` for install/gameplay test summaries
- `notes/` for durable mod-specific research and decisions

Use `manifest/mod.json` as the canonical workspace manifest. A top-level
`mod.json` may exist inside a mod folder only as a packaged/install mirror that
matches the current staged build.

Release channels and confidence should stay explicit:

- `lab`: private or risky exploration
- `scout`: bounded evidence-gathering tool or early candidate
- `stable`: tested release candidate
- `candidate`, `linked`, `runtime-confirmed`, or `mod-proven` confidence as
  defined by the manifest and release docs

## Local-Only Boundaries

Do not commit extracted game assets, generated packages, logs, crash dumps,
installers, private save data, account paths, local settings, or raw Character
Editor/FModel exports.

Use local evidence only to promote compact conclusions into tracked docs:

- exact asset paths
- widget/class/function names
- confidence level
- test evidence summaries
- risks, blockers, and rollback notes

## Safety Rules

- Prefer read-only UE4SS probes before runtime mutation.
- Treat console/dashboard commands as `read-only`, `scout`, `mutating-lab`, or
  `server-risk`; keep mutating commands desktop-confirmed and keep server-risk
  commands out of normal/public routing.
- Keep crash-prone scans, broad property dumps, save edits, and inventory
  mutation disabled by default unless a dedicated lab plan approves them.
- Separate install sessions from gameplay test sessions.
- Preserve exact cooked paths for pak overrides.
- Back up runtime mod folders before install/replace actions.
- Use the release-readiness audit before treating a mod as installable,
  package-ready, publishable, or current.

## Asset/Name Relationship Library

The asset library is core Workbench infrastructure. It should connect
player-visible names to internal Windrose evidence such as cooked asset paths,
Blueprint/DataAsset names, UI widgets, runtime UE4SS classes, loot tables,
recipes, equipment slots, actor classes, and test sessions.

Tracked records should stay compact and metadata-only. Bulk exported assets stay
local and ignored.

Useful relationship fields include:

- visible name and topic
- search terms
- cooked asset paths and asset classes
- runtime classes and object paths
- UI/widget paths
- data tables and row names
- loot, recipe, equipment, spawner, and POI links
- evidence sources
- confidence and last verified date

## Current Source Of Truth

Read these documents with this charter:

- `README.md`
- `WindroseModWorkbench/README.txt`
- `_analysis/windrose-mod-workbench-doc-index.md`
- `_analysis/windrose-chat-starter-guide.md`
- `_analysis/windrose-community-mod-standard.md`
- `_analysis/windrose-mod-manifest-schema.md`
- `_analysis/windrose-mod-release-workflow.md`
- `_analysis/windrose-release-gate-checklist.md`
- `_analysis/windrose-mod-release-readiness-audit.md`

## Backlog

Future Workbench ideas belong in
`_analysis/windrose-workbench-implementation-backlog.md`, not in this charter.
Examples include deeper asset-library records, richer test-session workflows,
new dashboard bridge profiles, package builders, and future server-support
helpers.
