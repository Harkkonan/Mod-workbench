# Changelog

## 0.4.2 - first-strength-pak-preflight - 2026-05-20

- Added a source-only first proof spec for doubling `GoatF_Health` and `GoatF_MaxHealth` through `CT_CharactersAttributes`.
- Recorded the 2026-05-20 first strength PAK attempt as blocked before package build because the workspace has FModel JSON evidence but no reviewed cooked asset edit/repack route for the target table.
- Captured local toolchain blockers: missing active-shell encrypted package settings, no local `repak.exe` or `retoc.exe` found under `C:\Dev`, and UE 5.7 packaging tools still unverified for observed Windrose UE 5.6.1.
- Noted that the fresh 2026-05-20 UE4SS crash was not AlphaGoat evidence because no AlphaGoat pak or runtime folder was installed.

## 0.4.1 - safety-default-polish - 2026-05-17

- Kept the old v003 UE4SS runtime artifact manual-first by default if the lab path is reopened.
- Clarified that the current Workbench target is research/cooked-data planning, not a current installable runtime package.
- Synchronized the root and canonical manifests to version `0.4.1`, current `pak-iostore` target metadata, and explicit `isInstallable=false` / `packageReady=false` intent.
- Expanded the deprecated v003 runtime control docs to match the actual `F8`/`F9`/`F10`/`F11` controls and `agp` bridge command allowlist.
- Corrected the v003 runtime startup log text so it names `F8`, `F9`, `F10`, and `F11` accurately.

## 0.4.0 - 2026-05-17

- Reclassified the active workspace away from the v003 runtime path and toward a dedicated-server-oriented `pak-iostore` cooked-data target.
- Added the Workbench Asset Research Request dossier for goat spawner, attribute, aggression, and damage assets.
- Recorded exact goat population, strength, aggression, state-tree, and melee damage candidates in `notes/research-tool-pak-targets.md`.
- Marked `AlphaGoatProject_v003.zip` as a deprecated local lab artifact, not a dedicated-server release.
- Updated the manifest source assets with research-backed cooked asset paths.

## 0.3.0 - 2026-05-17

- Added in-game console command registration with the `agp` prefix.
- Added dashboard command bridge support matching the Whale/Workbench bridge pattern.
- Added bridge commands for `agp cockpit`, `agp goals`, `agp route`, `agp status`, `agp report`, `agp apply`, `agp apex`, `agp hunt`, and `agp handoff`.
- Added the stronger `apex` runtime profile for harsher goat health, damage, resistance, aggression, attack range, spawn count, and respawn tuning.
- Added file logging, F11 bridge status logging, and Workbench handoff markers.
- Updated the Workbench dashboard bridge profile and log handoff filters for Alpha Goat Project.

## 0.2.0 - 2026-05-17

- Updated the design using public information from Nexus mod 324: non-quest NPC population spawner focus, 120 minute vanilla respawn, 15/30/45 minute style respawn targets, and spawn-count variants.
- Added aggression tuning for hostile/aggressive booleans, aggro/perception/chase ranges, and attack range fields.
- Added component tuning for goat actors so health/damage/aggression fields can be found on attached components, not only the actor itself.
- Added quest/recruit/AI_POI_ForQuest exclusions to avoid obvious quest-critical population targets.
- Changed the staged package target to `AlphaGoatProject_v002.zip`.

## 0.1.0 - 2026-05-17

- Added v001 UE4SS Lua lab mod for runtime goat strength and spawn tuning.
- Added configurable health, damage, resistance, speed, spawn-count, spawn-rate, and respawn-delay multipliers.
- Added F8 apply, F9 report, and F10 class/function hunt controls.
- Added standard Workbench layout, notes, stage files, and manifest.
