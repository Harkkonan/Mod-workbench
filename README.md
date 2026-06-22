# Mod Workbench

This is the clean Windrose mod-making workspace. It tracks durable standards, Workbench source code, active mod workspaces, small structured research notes, and release/test documentation.

It intentionally does not track extracted game assets, pak archives, crash dumps, installers, logs, screenshots, private save data, local settings, or generated packages.

Public readers should start with `AI_MODDING_ATTEMPTS.md`. The repo is being published as examples of AI-assisted attempts to mod Windrose, including active lab/scout work and preserved historical attempts. It is not a bundle of ready-to-install mods.

## Canonical Workspace

Active work now lives at:

```text
C:\Dev\WindroseModWorkbench
```

The old OneDrive `Mod workbench` folder is archive-only reference storage after the 2026-05-17 migration. Do not edit, stage, commit, or push from that copy. If historical material is needed, bring forward only reviewed notes or files through this active workspace in a dedicated task.

Private OneDrive evidence folders such as `New project` and `Agent edit` are not active workspaces. The local `tools/Windrose Character Editor` copy may be used for private Character Editor research and save backups, but it stays local-only and outside Git. The ignored `WindroseModWorkbench/settings.json` file may point to those local evidence sources so the dashboard can search local FModel exports or read-only Character Editor Agent reports.

## Start Here

Read these first when opening a new Codex chat or starting a new mod:

- `AGENTS.md` (AI assistant instructions for this repo)
- `AI_MODDING_ATTEMPTS.md` (public reader guide for the tracked mod attempts)
- `WINDROSE_MOD_WORKBENCH_REWRITE_PLAN.md` (legacy filename; current Workbench charter)
- `_analysis/windrose-mod-workbench-doc-index.md`
- `_analysis/windrose-chat-starter-guide.md`
- `_analysis/windrose-community-mod-standard.md`
- `_analysis/windrose-agent-research-and-standards-workflow-2026-05-19.md`
- `_analysis/windrose-compatibility-matrix.md`
- `_analysis/windrose-mod-manifest-schema.md`
- `_analysis/windrose-mod-release-workflow.md`
- `_analysis/windrose-release-gate-checklist.md`
- `_analysis/windrose-session-review-template.md`
- `_analysis/windrose-ethical-modding-policy.md`
- `_analysis/windrose-save-cloud-safety-notes.md`
- `_analysis/windrose-fmodel-asset-library-guide.md`
- `_analysis/windrose-asset-request-tool-research-2026-05-16.md`
- `_analysis/windrose-workbench-implementation-backlog.md`
- `_analysis/windrose-mod-release-readiness-audit.md`
- `_analysis/windrose-mod-decision-index.md`
- `_analysis/windrose-community-research-index.md`

Before treating any mod as installable, package-ready, publishable, or current,
check `_analysis/windrose-mod-release-readiness-audit.md`,
`_analysis/windrose-mod-decision-index.md`, and the decision records linked from
`_analysis/windrose-mod-workbench-doc-index.md`.

## Active Work Areas

- `WindroseModWorkbench/`: active browser dashboard source and Workbench docs.
- `mods/`: active mod workspaces only.
- `_analysis/`: durable standards, target catalogs, and distilled research.

Current migrated mod folders:

- `mods/ConsoleEnablerMod/` (Workbench utility for the visible in-game console)
- `mods/AlphaGoatProject/`
- `mods/WR_RumrunnerTradeNetwork_v001/` (new umbrella planning folder combining Pirate Treasure Delusion and TradeNetwork)
- `mods/PirateTreasureDelusion/`
- `mods/TradeNetwork/`
- `mods/WR_DrownedEnemyDirector_v001/`
- `mods/WR_BoardingCompletionScout_v001/`
- `mods/WR_EveryShipIsAWhale_v001/`
- `mods/WR_FullFriendlyFire_v001/` (retired historical runtime attempt; not an active test route)
- `mods/WR_FollowTheBall_v001/`
- `mods/WR_MagneticLootRadius_v001/` (retired historical standalone route; merged into Follow the Ball)
- `mods/WR_TritonsTrumpet_BeachBundle_v001/` (source-only hybrid lab target spec and read-only UE4SS scout; not installable yet)

## Local-Only Material

Keep these outside Git and outside normal release packages:

- extracted FModel exports
- Character Editor binaries, local tool copies, save dumps, and backups
- Character Editor Agent raw exports, preset JSON, save UUIDs, account paths, and backup inventories
- private local evidence folders such as `New project` and `Agent edit`
- UE4SS logs and crash dumps
- packaged `.pak`, `.ucas`, `.utoc`, `.zip`, `.7z`, `.exe`, and `.dll` files
- machine-specific `settings.json`
- generated Workbench backups and package caches

Use `settings.example.json` files as templates when configuring this machine.
`dist/.gitkeep` files may be tracked only to preserve folder shape; actual packages in `dist/` stay local-only.

## Git Workflow

The dashboard has a Git tab for the normal mod snapshot path. Use it to initialize the clean workspace repo, stage a selected mod, optionally stage Workbench and standards docs, review the safety gate, commit staged files, set an `origin`, and push when ready.

The Git tab blocks local-only artifacts such as generated packages, logs, dumps, binaries, private asset-library output, Workbench backups, and machine settings before commit. It also runs the Workbench edit guard and Local-Only Sweep so broad-edit damage, dashboard syntax errors, F12 hotkey regressions, stale runtime mod-list parsing, staged private evidence, raw FModel exports, cooked assets, paks, IoStore sidecars, crash dumps, logs, and generated packages stop the snapshot.

The Workshop page is the artist-guided first surface for everyday mod review. It shows a curated one-book-per-mod shelf for current mod routes, keeps source/archive duplicates in the goggles dashboard, opens the selected mod into a concise bench/book summary, renders plain-language quest/status charms from existing Workbench evidence, and uses the goggles indicator to surface critical Release Gate, Before Test, conflict, install-match, local-only, runtime-safety, and profile-marker attention states. The classic tabs remain the detailed control layer for exact paths, commands, and checks.

The Mods page puts daily testing choices first: selected source actions, current selected-mod status, next-test route, current-truth drift, live UE4SS runtime enablement, installed pak files, and runtime Enable/Disable/Uninstall controls appear above the advanced drawers. Use Inspect, Current Truth, Preview Install, Check Conflicts, and Validate Release to see whether the selected mod's current-state card, source/stage/install claims, latest evidence age, before-test runtime truth, profile markers, pending command/ack state, restart status, README evidence, runtime crash guards, command risk tiers, community source trust, entry behavior, conflict surface, intentional compatibility acknowledgements, built archive layout, local-only sweep, pak/IoStore provenance, sidecars, hashes, generated/local file boundary, manifest files, and uninstall rules agree before treating a package as shareable. The Next Test view shows the selected mod's current test route from project evidence and labels stale or fallback instructions instead of trusting old local tracker pages. Validate Release also drafts plain release notes from the manifest, package files, provenance, known risks, and linked test evidence.

The Installed Runtime Mods list shows the live UE4SS mod-list truth for each runtime folder: `ENABLED`, `DISABLED`, or `UNLISTED`, plus the exact `mods.txt` and `enabled.txt` flag values. Use it before gameplay tests to confirm only the intended scout/runtime mods are enabled, and restart Windrose after changing a flag because UE4SS reads the mod list during startup.

The Archive Helper on the Mods page is a non-destructive packaging assistant. It drafts the recommended `dist/<mod>_v<version>.zip` name, one-folder archive shape, `files/pak` or `files/ue4ss` file layout, release-manifest preview with current hashes/sizes, manual packaging outline, and pak/IoStore provenance checklist. It does not create, move, delete, or publish files; after building an archive manually, select the built `.zip` or `.7z` and run Validate Release against it.

The Known Sources chooser hides manifests marked `lifecycleStatus: retired` from the normal All/Lua/Pak filters. Use the Retired / historical filter only when you deliberately need old evidence or an old profile comparison.

The Mods page also has Manifest Backfill helpers. Use them after Release Gate, Community Research, Runtime Safety, Asset Confidence, or Archive Provenance warnings identify missing manifest facts. The Workbench can safely apply locally provable fields such as current file hashes/sizes and Workbench-authored source trust; provenance, runtime safety promises, entry behavior classifications, and tracked manifest asset-confidence changes stay review-first drafts unless a person confirms the evidence.

The Mods page also has a Decision Index / Retired Knowledge view. Use it to separate current source routes from lab evidence, generated output, retired attempts, and older notes that need status banners.

The Retired Knowledge cleanup helper is suggestion-only. It can point out live UE4SS backup folders, stale runtime mod-list entries, retired installed routes, old generated dist snapshots, package caches, retired versioned local installer clutter, and backup pileups, but it does not delete, move, disable, or edit anything automatically.

The Mods page Community Research view keeps public claims and imported-mod questions separate from local proof. Use it for Nexus/CurseForge/manual-review source trust, entry behavior, Discord candidate target leads, and fatal-error support triage.

The Assets page starts with Research This Mod. Use it to choose a research focus, load suggested terms, create a local-only dossier, review top candidate asset leads, and decide the next safe evidence step before opening the raw search tools. Drowned first proof, PTD, TradeNetwork, Whale, AlphaGoat, and general presets are guide rails only; dossier matches are leads until asset confidence and test/session evidence support them.

The Assets page can also show read-only Character Editor Agent evidence from the local `Agent edit` folder. It reports latest `report`, `health`, `fleet`, `worlds`, and `diff` export folders and only imports distilled CSV/TXT facts; raw JSON, presets, save UUIDs, account paths, copied saves, and backup inventories stay local-only.

The Assets page also tracks local asset/name relationship confidence. Use it to mark asset targets as `candidate`, `linked`, `runtime-confirmed`, or `mod-proven`; `mod-proven` requires a linked session summary or session folder so a target is not promoted from memory alone. The Asset Confidence panel can search, filter, and edit local relationship records, read a gameplay/session summary, suggest path promotions from the summary's named assets, apply those suggestions to the local relationship store without copying raw FModel exports or private logs into Git, and show when linked proof is stale because source/stage/manifest files changed afterward.

The Debug page can prepare and finalize gameplay evidence. Start Gameplay Session captures local logs, runtime state, conflict status, and safety reports into the ignored Workbench session area; Finalize Summary turns the result into a readable proof summary and can mirror only the sanitized `summary.md` into the owning mod's `sessions/` folder for Release Gate evidence. Use In Debug can copy the selected mod's Next Test route into the session proof fields without queueing any live console command. When requested, finalization can also apply local asset-confidence promotions from the summary's named asset targets.

After a meaningful completed slice, Codex should decide whether the work is checkpoint-worthy. If the relevant reviewer hat says the slice is proper and the required checks pass, Codex may stage only the completed task files and create a local checkpoint commit with a concise message. Codex should list unrelated dirty files that were left alone.

Codex should not merely ask you to paste back a commit request when the safe next step is a local checkpoint commit. Codex must never push, pull, reset, clean, rewrite history, or commit generated/local/private artifacts unless you explicitly ask for that specific action.

Plain-language Git status:

- `dirty`: local files changed and are not committed yet.
- `ahead`: local commits exist that have not been pushed yet.
- `behind`: the remote has commits you have not pulled yet.

Before launching or committing after a fast edit pass, run:

```powershell
node WindroseModWorkbench\Tools\workbench-edit-guard.js
node WindroseModWorkbench\Tools\local-only-sweep.js
```

Command-line equivalent:

Check what changed:

```powershell
git status
```

Stage only the files that belong to the completed task:

```powershell
git add path\to\changed-file.md path\to\another-owned-file.lua
```

Commit a snapshot:

```powershell
git commit -m "Describe the change"
```

Do not commit generated packages, extracted game assets, private saves, logs, dumps, installers, or local settings.
Do not use `git add .` unless the whole changed set has already been reviewed and every dirty file belongs to the same intended checkpoint.
