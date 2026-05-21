# Alpha Goat Project Research

Created: 2026-05-17

## Current Status Banner

This is a living research history, not current install guidance. The current AlphaGoat route is source-only pak/IoStore proof planning with `isInstallable=false` and `packageReady=false`; older v001-v003 UE4SS runtime strategies are deprecated lab evidence.

## Classification

- Mod idea: make goats stronger and more plentiful.
- Current implementation: `pak-iostore` research workspace for cooked-data override planning.
- Legacy lab artifact: deprecated `ue4ss-lua` v003 runtime bridge retained as reference only.
- Current dedicated-server status: not built, not tested, not supported yet.

## Confirmed Facts

- No existing `AlphaGoatProject` folder was present in the workspace before v001.
- Workspace standards call for `mods/<ModName>/manifest`, `source`, `stage`, `dist`, `sessions`, and `notes`.
- UE4SS reflection can read/write some live numeric and boolean fields when Windrose exposes them, based on existing Workbench mods.

## Current v001 Strategy

- Search loaded candidate classes for goat-like names: `goat`, `capra`.
- Apply strength multipliers to reflected health, damage, resistance, and speed field names.
- Apply plentifulness multipliers to reflected spawn-count, max-alive, spawn-rate, weight, chance, and respawn-delay field names.
- Log every changed field so the first gameplay test can prove whether changes landed.

## Nexus Mod 324 Public Analysis

Source page: `https://www.nexusmods.com/windrose/mods/324`

The page describes "More NPC Numbers And Shorter Respawn Timer" by TheHeechee. The public file downloads require Nexus login, and the author permissions explicitly forbid reuse/modification of their files, so Alpha Goat Project uses only public descriptive facts:

- It is a PAK-style population/respawn mod, installed under `R5/Content/Paks/~mods` or the equivalent server PAK folder.
- It targets non-quest combat/world population spawners and excludes quest-critical AI such as `AI_POI_ForQuest` and NPC recruits.
- It describes vanilla respawn as 120 minutes.
- Public variants include 15, 30, and 45 minute respawn options.
- Count variants include doubled min/max counts, vanilla counts, unchanged minimum with doubled maximum, and unchanged minimum with max based on 1.5x vanilla minimum.
- The page warns about conflicts with similar mods and about save/world risk for mods that alter world behavior.

## Current v002 Strategy

- Keep Alpha Goat Project independent and UE4SS-based for the first lab pass.
- Tune goat-like actors and components for health, damage, resistance, optional speed, aggression flags, aggro/perception/chase range, and attack range.
- Tune goat-related spawner candidates toward the public NPC-spawner pattern: default 15 minute respawn target from a 120 minute vanilla baseline, and 2x spawn-count style behavior.
- Exclude obvious quest/recruit/AI_POI_ForQuest targets.
- Use v002 logs to decide whether v003 should become a goat-specific PAK/data override.

## Current v003 Strategy

- Add the same console/dashboard bridge workflow used by Whale-style testing, with `agp` as the command prefix.
- Prefer bridge commands over hotkeys during tests because commands produce structured `console-event`, `console-cockpit`, `console-status`, `console-route`, and `console-handoff` markers.
- Add `agp apex` as the stronger live profile:
  - health `5x`
  - damage `3x`
  - resistance `2x`
  - speed `1.15x`
  - aggro range `3x`
  - attack range `1.75x`
  - spawn count `3x`
  - respawn target `10` minutes
- Keep direct spawning disabled; v003 still tunes reflected runtime fields and uses logs to decide whether a later cooked asset/PAK target is needed.

## Current v004 Research Tool Strategy

The Workbench Asset Research Request tool replaced v003 runtime discovery for this pass.

Research dossier:

- `_analysis/WindroseAssetLibrary/requests/20260517-063143-AlphaGoatProject_goat_spawner_pak_targets.md`
- `_analysis/WindroseAssetLibrary/requests/20260517-063143-AlphaGoatProject_goat_spawner_pak_targets.json`

The dedicated-server route should now target cooked assets:

- Highland H02 goat population collection and goat foliage types
- `CT_CharactersAttributes` goat health/armor/posture/attack rows
- Goat default attribute GameplayEffects
- Goat AIPawn, Agent, and StateTree params
- GoatM and GoatMega melee damage params

Detailed target catalog: `mods/AlphaGoatProject/notes/research-tool-pak-targets.md`

## Unknowns

- Exact Windrose goat actor class name.
- Whether goat stats are on the actor instance, a component, a data asset, or native code.
- Whether goat population is controlled by live spawner objects, cooked spawner params, world partition placement, or server authority.
- Whether listen-host, dedicated-server, and client behavior differ.

## Recommended Next Test

1. Do not use v003 as the dedicated-server proof path.
2. Build one tiny PAK/IoStore candidate from the researched cooked data, preferably goat attribute rows first.
3. Test locally before a dedicated-server proof.
4. Dedicated-server proof must show server start, client join, changed goat behavior, respawn/new-spawn behavior, and clean uninstall behavior.
