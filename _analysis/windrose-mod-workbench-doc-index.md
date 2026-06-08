# Windrose Mod Workbench Document Index

Last updated: 2026-05-24

Purpose: make the durable Windrose modding rules easy for future chats, tools, or collaborators to find without needing chat history.

This index is for the clean `Mod workbench` workspace at:

`C:\Dev\WindroseModWorkbench`

After the 2026-05-17 workspace migration, the old OneDrive `Mod workbench` copy is archive-only reference storage, not the live editing workspace.

## Path Roles After Migration

- `C:\Dev\WindroseModWorkbench` is the only active Workbench repo and the only normal edit/commit/push location.
- The old OneDrive `Mod workbench` copy is archive-only. Do not edit, stage, commit, or push from it.
- `C:\Users\Brian\OneDrive\Documents\Agent edit` is private read-only Character Editor Agent evidence, not a Workbench repo.
- `C:\Dev\WindroseModWorkbench\tools\Windrose Character Editor` is a local Character Editor tool copy for research and backup-supported save inspection. Treat it as local-only evidence/tooling, not tracked source.
- `C:\Users\Brian\OneDrive\Documents\New project` is private historical/local FModel and research evidence, not a Workbench repo.
- Ignored local evidence under `_analysis/WindroseModWorkbench/` and `_analysis/WindroseAssetLibrary/` can be used for analysis, but only distilled conclusions belong in tracked docs.

## Start Here

- `AGENTS.md`
  - Root instructions for Codex and other AI coding assistants working in this repo.
  - Read this first when opening a new assistant chat because it points to the durable standards, release gates, compatibility matrix, and evidence labels.

- `README.md`
  - Root overview for the clean workspace: what belongs here, what stays local-only, and which active mods migrated.

- `AI_MODDING_ATTEMPTS.md`
  - Public reader guide for the tracked, non-archive mod attempts in `mods/`.
  - Use this to explain the repository as AI-assisted modding examples without implying the folders are ready-to-install public mods.

- `WINDROSE_MOD_WORKBENCH_REWRITE_PLAN.md`
  - Legacy filename; current root-level Workbench charter.
  - Defines the active browser dashboard posture, workspace standards, local-only boundaries, safety rules, asset/name relationship-library purpose, and backlog handoff.
  - Treat old rewrite framing as historical; the browser dashboard is already the active Workbench.

- `WindroseModWorkbench/README.txt`
  - Current source of truth for the active browser dashboard, bridge profiles, Mobile/LAN operation, runtime install/list behavior, and dashboard workflow.

- `_analysis/windrose-chat-starter-guide.md`
  - Copy-paste starters and naming conventions for Workbench, mod, research, and test chats.
  - Use this to keep each chat focused and easy to find later, especially when a mod participates in the shared dashboard command bridge or Mobile/LAN test surface.
  - Also records the current shared Character Editor Agent and UE4SS logger/debugging defaults that future chats should preserve.

## Current Status And Decision Records

- `_analysis/windrose-mod-release-readiness-audit.md`
  - Current release-state table for each migrated `mods/` folder.
  - Read this before assuming a mod is active, lab-only, scout, stable, package-ready, or publishable.

- `_analysis/windrose-mod-decision-index.md`
  - Current route and retired-knowledge map for each migrated `mods/` folder.
  - Read this before reviving an old lab route, generated package, runtime scout, cooked-pak experiment, or historical install note.

- `_analysis/windrose-workbench-ui-design-consultant-brief-2026-05-20.md`
  - Current Workbench UI design consultant status and graphite-artist brief.
  - Use this when Brian brings in private contributor feedback, sketches, or design notes; classify that input as `project-contributor-input`, not public web research.

- `_analysis/windrose-workbench-ui-artist-input-2026-05-21.md`
  - First private artist-guided GUI concept record for the Workbench.
  - Translates the books, charms, goggles, and bench sketch into implementation requirements without tracking the raw private image.

- `_analysis/windrose-workbench-information-architecture-review-2026-05-22.md`
  - Current Workbench tab and feature inventory for keeping non-programmer daily decisions near the top while preserving expert evidence, release safety, research, and maintenance tools below.
  - Records the first per-mod Workbench-function audit so future UI cleanup can decide which panels matter for each mod without deleting safety machinery by accident.

- `_analysis/windrose-external-memory-structures-review-2026-05-24.md`
  - Current review of the Workbench's external memory structures for Codex, future chats, and human collaborators.
  - Use this when a long experimental mod, especially PTD, needs a smaller current-truth surface, known-working-path ledger, or stale-doc cleanup before more agent work.

- `mods/PirateTreasureDelusion/CURRENT-STATE.md`
  - PTD pilot current-truth card.
  - Use this before editing PTD tooltip paint, trigger, message, or test-route behavior so newer chats start from the active route instead of stale session memory.

- `mods/AlphaGoatProject/notes/research-tool-pak-targets.md`
  - Current AlphaGoatProject direction record.
  - Treat AlphaGoatProject as pak/IoStore research with `isInstallable=false` and `packageReady=false` until a dedicated build/test proves otherwise.

- `mods/WR_EveryShipIsAWhale_v001/notes/cooked-pak-experiment-review-2026-05-17.md`
  - Current Whale cooked-pak decision record.
  - Keep the existing cooked-pak build helper, override spec, generated `stage/R5` tree, and future pak output ignored unless a dedicated Whale review creates fresh safe source.

## Community Standard Documents

- `_analysis/windrose-community-mod-standard.md`
  - Durable naming, packaging, install-target, compatibility, conflict, crash handling, logging, and publishing rules.
  - Use this when designing new mods or workbench features.

- `_analysis/windrose-agent-research-and-standards-workflow-2026-05-19.md`
  - Manual-run research and standards-review workflow for Codex chats and future assistants.
  - Use this to apply evidence labels, run the five-pass standards review, and keep agent roles as documented workflows instead of background bots.

- `_analysis/windrose-compatibility-matrix.md`
  - Current game/toolchain compatibility facts for Windrose engine metadata, package formats, UE4SS, FModel, repak, retoc, UnrealPak, and install targets.
  - Use this before recommending Unreal installs, package tools, server/client requirements, dependencies, conflicts, or release compatibility.

- `_analysis/windrose-mod-manifest-schema.md`
  - Proposed `mod.json` schema for every generated or imported mod.
  - Use this when building import/export, validation, install history, or release metadata.

- `_analysis/windrose-mod-release-workflow.md`
  - Step-by-step workflow for making, testing, packaging, publishing, updating, and retiring mods.
  - Use this as the release checklist before sharing a mod with other players.

- `_analysis/windrose-release-gate-checklist.md`
  - Compact pre-publish checklist for identity, manifest, layout, safety, evidence, conflicts, and release channel.
  - Use this before treating any package as shareable.

- `_analysis/windrose-session-review-template.md`
  - Standard session review shape for environment, installed mods, expected/observed result, handoff coverage, evidence, and rollback.
  - Use this for generated or manual test summaries.

- `_analysis/windrose-curseforge-may-18-contest-publishing-guide.md`
  - Contest-specific publishing guide for the CurseForge Windrose modding contest ending May 18, 2026.
  - Use this for contest facts, CurseForge Windrose upload rules, project-page prep, release blockers, and the dedicated `[Publish]` chat starter.

- `_analysis/windrose-discord-modding-research-2026-05-18.md`
  - Distilled Discord modding-channel research from the user's open Chrome session.
  - Use this for community guidance on trusted sources, `repak` versus `retoc`, IoStore sidecars, Windrose UE 5.6.1 packaging-tool evidence, save-risk patterns, new-item/build-menu claims, multiplayer authority, terraform target leads, and DLSS fatal-error triage.

- `_analysis/windrose-community-research-index.md`
  - Compact Workbench index for trusted source status, entry behavior vocabulary, Discord target leads, and fatal-error support triage.
  - Use this before importing a public mod, recording Nexus/CurseForge/manual review status, or turning community claims into Workbench metadata.

- `_analysis/windrose-public-modding-research-update-2026-05-20.md`
  - Public-source follow-up from WindrosePlus, retoc, repak, UE4SS, Vortex, hosting guides, CurseForge, and Steam discussion pages.
  - Use this for the public catalog cross-check lane, TradeNetwork vendor/recipe pathway, bounded runtime-scout lessons, storage/authority cautions, and packaging/toolchain follow-ups.

- `_analysis/windrose-public-item-id-source-sweep-2026-05-21.md`
  - Portfolio-wide public source sweep for GitHub item/property identification leads, public DB/wiki leads, WindrosePlus catalog data, WIM/Rimmy item database corroboration, Drowned/AlphaGoat/boarding/pickup validation lanes, and source-policy decisions.
  - Use this when a future chat needs to know how the WindrosePlus discovery expanded from TradeNetwork into a broader public game-property research workflow.

- `_analysis/windrose-pinned-ue-modding-resources-review-2026-05-23.md`
  - Review of Discord-pinned general UE modding resources from `Buckminsterfullerene02/UE-Modding-Tools` and `Dmgvol/UE_Modding`.
  - Use this for local-only resource folder location, `.usmap` choice, UE5.6 `retoc` proof lanes, FModel Zen export cautions, UHT/header discovery, CDO/template-object leads, and hotkey cleanup guidance.

- `_analysis/windrose-ue4ss-best-practices-review-2026-05-23.md`
  - Review of Brian's downloaded Discord community UE4SS best-practices note.
  - Use this for Windrose-specific runtime safety rules: UE4SS engine override, F10 console, player/location lookup, `K2_SetActorLocation` out-parameter safety, hook hazards, UMG/HFSM screen-text cautions, and root `enabled.txt` as an unverified loader lead.

- `_analysis/windrose-ethical-modding-policy.md`
  - Local policy for consent, private testing, save safety, and respecting game-owned assets or other mod authors' work.
  - Starts with the project ethical north star: learn the letter, respect the purpose, document reasoning, and do not use ambiguity as camouflage for harm.
  - Use this before deciding whether a tool, mod, or asset workflow belongs in the normal pipeline.

- `_analysis/windrose-save-cloud-safety-notes.md`
  - Workspace rules for Steam Cloud, save recovery, inventory mutation, backups, and save-editor risk.
  - Use this before any save editing, inventory mutation, item injection, Character Editor, or recovery workflow.

- `_analysis/windrose-fmodel-asset-library-guide.md`
  - Rules for using local FModel exports as a private asset/path/property index without redistributing game-owned content.
  - Use this when searching for internal names, building relationship records, or deciding whether to re-export targeted assets.

- `_analysis/windrose-workbench-implementation-backlog.md`
  - Prioritized implementation backlog for Workbench features and release validation.
  - Use this to choose the next Workbench feature slice.

## Active Research And Target Catalogs

- `_analysis/windrose-equipment-status-mod-research-2026-05-15.md`
  - Research notes for equipment, status effects, buffs, debuffs, CurveTables, and table targets.

- `_analysis/windrose-every-ship-is-a-whale-research-2026-05-15.md`
  - Research for boarding Piastre rewards, cooked loot-table attempts, and future runtime reward hooks.

- `_analysis/windrose-character-editor-tool-analysis-2026-05-16.md`
  - Notes on using the local Character Editor and `Agent edit` project as structured read-only save, inventory, fleet, and diff evidence, with confirmed facts, unknowns, validation rules, and safe mapping protocol.

- `_analysis/windrose-currency-target-catalog-2026-05-16.md`
  - Confirmed Piastre and Guinea inventory item paths, save surfaces, runtime reward leads, `9999` proof plan, and currency design route guidance.

- `_analysis/windrose-loot-movement-pickup-radius-research-2026-05-17.md`
  - Research on player auto-pickup, interaction distance, drop components, and data-driven loot pop-out impulse/radius leads.

- `_analysis/windrose-third-party-radius-harvest-mods-review-2026-05-17.md`
  - Review of third-party pickup, ship-loot, bonfire, and harvest-radius mods, including temporary package inspection findings and FModel target paths.

Local-only supporting evidence:

- `C:\Users\Brian\OneDrive\Documents\Agent edit`
  - Private read-only Character Editor Agent project and generated exports. Use it for current evidence, but do not copy raw dumps, presets, save UUIDs, account paths, or backups into tracked docs.
- `C:\Dev\WindroseModWorkbench\tools\Windrose Character Editor`
  - Local Character Editor app copy and bundled catalogs. Use it as needed for private research, edited-character checks, and backup-supported target mapping, but keep binaries, backups, raw saves, and generated exports out of Git.
- `C:\Users\Brian\OneDrive\Documents\New project`
  - Private historical/local evidence workspace, including older FModel exports and UE4SS logger lessons. Pull forward only distilled lessons when needed, especially direct hook payloads, capped class/function discovery, stale runtime installs, and retired broad scan shapes.

- `_analysis/pirate-treasure-delusion-next-step-plan.md`
  - Current next-step plan for the Pirate Treasure Delusion scout line.

## Rule Of Thumb For Future Chats

When starting Windrose modding work:

1. Read `AGENTS.md`.
2. Read the root README.
3. Read this index.
4. Read the release-readiness audit before assuming current mod status.
5. Read the decision index before resurrecting old package, runtime, or lab evidence.
6. Read the chat starter guide when opening a new focused chat.
7. Read the community standard, research workflow, and compatibility matrix.
8. Read the ethical modding policy.
9. Read the release workflow and release gate checklist.
10. Read the relevant research note only for the specific mod idea.
