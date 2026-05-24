# Windrose Mod Workbench Changelog

## 2026-05-22 - Workshop View prototype

- Added the Workshop page as the first dashboard surface with mod books, an open-book selected-mod view, status charms, and safety-attention goggles.
- Wired the Workshop View to existing Next Test, Release Gate, Conflict Detection, runtime install match, profile marker, runtime safety, and local-only sweep evidence without changing backend behavior.
- Curated the Workshop shelf to one active book per mod route while keeping source folders, archives, and generated package duplicates in the goggles dashboard.
- Simplified the open-book view into a concise mod description, navigator-flavored next-test summary, and plain-language charms; exact command lists remain in the detailed dashboard.
- Hid retired/historical mod manifests from normal source filters and the immersive shelf; the standalone Magnetic Loot Radius route is now explicitly superseded by Follow the Ball.
- Kept classic tabs available as the detailed control layer for review, testing, install, release, debug, and Git workflows.
- Added Debug-page Session History so older Workbench and mirrored mod summaries can be previewed, filtered, and reopened when the local gameplay `session.json` still exists.
- Added suggestion-only Retired Knowledge cleanup helpers for live UE4SS backup folders, stale runtime list entries, retired installed routes, old generated dist snapshots, package caches, and Workbench backup pileups.
- Added a non-destructive Archive Helper for release packaging: it drafts the dist archive name, one-folder zip shape, `files/pak` or `files/ue4ss` layout, release-manifest preview, manual packaging outline, and pak/IoStore provenance checklist.
- Polished Asset Confidence records with search, topic/confidence/evidence filters, record editing, and a clearer selected/editing state for Drowned-style asset proof work.
- Made Installed Runtime Mods show explicit enabled/disabled/unlisted badges, exact `mods.txt`/`enabled.txt` values, restart guidance, and an Enable action for disabled scouts.
- Reorganized the Mods tab so daily decisions now appear first: selected source actions, selected-mod status, next-test route, live runtime enablement, installed pak files, and safe runtime actions are above collapsed release/evidence/research/maintenance drawers; advanced action buttons open their matching drawer when they produce results.
- Added a tracked information-architecture review note with a tab inventory and first per-mod Workbench-function audit for future UI cleanup.
- Reworked the Assets tab around a top Research This Mod guide with curated term presets, a dossier summary, top candidate leads, plain next-step guidance, and advanced drawers for search, asset confidence, private evidence, and metadata tools.

## 2026-05-21 - selected next-test guidance

- Added a selected-mod Next Test view to the Mods and Debug pages so the Workbench can show the current test route from project evidence.
- Ignored the retired `local/mod-change-sync` localhost tracker as a source of next-test truth and surfaced stale/fallback warnings instead.
- Added Use In Debug prep so a selected route can fill session proof fields without queueing a live console command.

## 2026-05-17 - polish safety pass

- Added ConsoleEnablerMod as a first-class Workbench utility package for the visible in-game console.
- Migrated active-workspace guidance from OneDrive to `C:\Dev\WindroseModWorkbench` and kept OneDrive as archive/backup storage.
- Made manifest file hash and size mismatches block install previews instead of reporting as warnings.
- Added request body size limits and moved LAN mobile write authentication before body parsing.
- Added a second edit-guard check after Git staging and unstaged the selected files if the guard fails.
- Expanded the edit guard so `include standards` checks tracked `_analysis` guidance files instead of only a small handpicked set.
- Clarified bridge profile IDs versus in-game command prefixes in the README.
- Preserved tracked `dist/.gitkeep` placeholders while keeping generated packages ignored.
