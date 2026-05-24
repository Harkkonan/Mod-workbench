# Windrose Workbench Information Architecture Review

Date: 2026-05-22

Evidence label: local-confirmed repo and dashboard source review

Purpose: keep the Workbench friendly for daily mod testing without hiding the safety systems that make the project trustworthy. Each tab should start with plain, non-programmer decisions and move downward into evidence, release safety, research, and maintenance tools.

## Direction

- Keep the current tab names for now.
- Put current status, safe next action, and visible operations at the top of each tab.
- Keep expert detail available below the daily controls instead of deleting it.
- Do not remove Workbench safety features during layout cleanup. Mark them by purpose first, then prune only after a deliberate review.
- Treat the Workshop view as the friendly story layer and the classic tabs as the direct "goggles" control layer.

## Tab Inventory

| Tab | Plain daily decision at the top | Expert or support tools below | Category labels |
| --- | --- | --- | --- |
| Workshop | Which current mod can be tested, what story/quest is next, and whether goggles need attention. | Charm/catalog refinement, release/conflict/proof signals folded into the open-book view. | daily, test evidence, release safety |
| Mods | Select a mod, inspect/preview/install it, see live runtime enabled state, see installed pak state, and read the next test route. | Release Gate, Conflict Check, Archive Helper, Release Notes, Manifest, README, Backfill, Package Details, Install Preview, Decision Index, Cleanup Suggestions, Community Research. | daily, release safety, test evidence, research, maintenance |
| Assets | Choose what the mod is researching, load suggested terms, create a local dossier, see top candidate leads, and decide the next safe evidence step. | Raw FModel/local searches, saved searches, asset confidence editing, proof aging, Character Editor evidence, metadata index, previews. | daily, research, test evidence, maintenance |
| Logs | Copy UE4SS/game logs, prepare handoff, and use the console bridge without guessing which file matters. | Bridge command files, acknowledgement state, Mobile/LAN companion, profile-specific log markers. | daily, test evidence |
| Debug | Prepare a gameplay test and see the combined before-test truth verdict. | Gameplay session generation, session history/reopening, runtime install match, profile marker checks, command risk, restart state. | test evidence, release safety, maintenance |
| Git | See whether the tree is dirty/ahead/behind and make a safe checkpoint. | Local-only sweep, edit guard, staging detail, commit, explicit push. | daily, maintenance, release safety |
| Settings | See whether local paths and workspace health are configured. | Machine-specific paths, game install, UE4SS runtime path, local evidence folders. | daily, maintenance |

## Mods Tab First Slice

The Mods tab now reads from daily actions into advanced review:

- Top daily card: selected source, source scan, inspect, preview install, install, and backup toggle.
- First viewport support: known source picker, selected-mod status, health check, next-test summary, test route, installed runtime mods, and installed pak files.
- Runtime mod rows stay high on the page because enable, disable, uninstall, and restart guidance are common gameplay-test decisions.
- Advanced drawers are grouped as:
  - Safety & Release: Release Gate, Conflict Check, Archive Helper, Release Notes.
  - Evidence & Manifest: Install Preview, Manifest, package files, README, Manifest Backfill.
  - Research & Maintenance: Decision Index, Retired Knowledge, Cleanup Suggestions, Community Research.

This keeps the safety machinery intact while making the first screen answer: "What is selected, is it installed, is it enabled, what pak/runtime files are live, and what should I test next?"

## Assets Tab First Slice

The Assets tab now starts with a Research This Mod guide instead of raw search controls:

- Research focus presets explain what the mod is trying to learn and provide suggested terms.
- The first preset is Drowned first proof, aimed at Drowned Naked/Spitter default attribute and gameplay-effect leads.
- Create Dossier still uses the existing local-only research request backend, but the top view now summarizes match counts, relationship seeds, note/log evidence, and top candidate leads.
- A candidate lead can be loaded into the existing Asset Confidence form as a `candidate` record for human review.
- Advanced drawers are grouped as:
  - Search & Dossiers: raw asset search, saved searches, local asset library, reference attachment, search results, preview.
  - Asset Confidence: relationship editing, filtering, session suggestions, promotion workflow.
  - Private Evidence: Character Editor Agent evidence.
  - Metadata & Preview: metadata-only index and recent exports.

This makes the first screen answer: "What am I researching, what terms should I use, what did it find, and what do I do next?" It keeps raw FModel exports and local evidence private.

## Per-Mod Workbench Function Audit

This is the first review output, not a manifest rewrite. Use it to decide which Workbench panels matter for each current mod before deeper UI cleanup.

| Mod | Install type and runtime/pak family | Enable/disable behavior | Next-test source | Console/profile owner | Release state | Workbench panels that matter most |
| --- | --- | --- | --- | --- | --- | --- |
| ConsoleEnablerMod | UE4SS runtime folder `ConsoleEnablerMod`. | Toggle through Installed Runtime Mods; restart Windrose after flag changes. | Sessions and utility README; no gameplay proof claim by itself. | No gameplay command owner; visible console utility. | scout utility, not a server permission system. | Mods daily status, Runtime Mods, Release Gate, Conflict Check. |
| PirateTreasureDelusion | UE4SS runtime folder `PirateTreasureDelusion`. | Toggle through Installed Runtime Mods; avoid enabling conflicting runtime tests at the same time. | Next Test route from current sessions, manifest, and changelog evidence. | `ptd` console/profile surface. | scout. | Mods daily status, Next Test, Logs, Debug truth gate, Session History, Release Gate, Asset Confidence. |
| TradeNetwork | Hybrid Workbench/lab route; current runtime folder `TradeNetworkDrownedMerchantVisual`; scout source also includes `TradeNetworkScout`. | Runtime modules should be enabled one at a time for controlled local tests. | Manifest `nextTest` and session evidence for Clay/Drowned routes. | `tn` for TradeNetwork visual/profile work; scout routes remain lab-only. | lab, not package-ready. | Mods daily status, Runtime Mods, Debug truth gate, Logs, Asset Confidence, Release Gate. |
| WR_DrownedEnemyDirector_v001 | Workbench-only hybrid proof route right now; Drowned cooked-data proof remains lab. | No normal runtime enable/disable until a concrete install route is promoted. | Drowned proof notes, asset confidence, and future session summaries. | Split Drowned scout ownership: `drownedbr` and `drownedrt` console-only profiles. | lab, not installable/package-ready. | Assets, Asset Confidence, Debug sessions, Mods Next Test, Release Gate. |
| WR_BoardingCompletionScout_v001 | UE4SS runtime folder `WR_BoardingCompletionScout`. | Toggle through Installed Runtime Mods; restart after changes. | Manifest/session evidence. | Boarding scout console/profile surface. | scout. | Mods daily status, Runtime Mods, Logs, Debug truth gate, Session History. |
| WR_EveryShipIsAWhale_v001 | UE4SS runtime folder `WR_EveryShipIsAWhale`. | Toggle only for deliberate lab tests; retired crashy routes stay disabled/documented. | Session summaries and retired-scan notes. | `whale` console/profile surface. | lab. | Mods Runtime Mods, Debug truth gate, Logs, Retired Knowledge, Release Gate. |
| WR_FollowTheBall_v001 | UE4SS runtime folder `WR_FollowTheBall`; now owns merged magnet tests. | Toggle through Installed Runtime Mods; do not install the retired standalone magnet route beside it unless explicitly testing old behavior. | Manifest/session evidence. | `ball` dashboard/console surface. | lab. | Mods daily status, Runtime Mods, Logs, Debug truth gate, Release Gate, Conflict Check. |
| AlphaGoatProject | Pak/IoStore research and workbench-only historical runtime evidence. | No current runtime enable/disable route. | Research notes and future package-load proof only. | Historical `agp` lab command evidence, not current install guidance. | lab, not installable/package-ready. | Assets, Archive Helper, Release Gate, Decision Index, Retired Knowledge. |
| WR_FullFriendlyFire_v001 | Retired UE4SS runtime folder `WR_FullFriendlyFire`. | Do not enable except for explicit historical comparison. | Retired notes only. | Retired profile evidence. | retired lab. | Retired Knowledge, Cleanup Suggestions, Decision Index. |
| WR_MagneticLootRadius_v001 | Retired standalone UE4SS runtime folder `WR_MagneticLootRadius`; active magnet route moved into Follow the Ball. | Do not install beside Follow the Ball unless a later review reopens old-profile comparison. | Retired notes only. | Historical `magloot` route. | retired lab. | Retired Knowledge, Cleanup Suggestions, Decision Index, Conflict Check. |

## Future Cleanup Questions

- Should the Mods tab eventually show a single selected-mod operations card powered by a combined internal status endpoint?
- Should retired mods move out of the normal Mods tab source list entirely unless the Retired filter is active?
- Which panels belong in Workshop as simplified charm/status signals instead of detailed drawers?
- Which feature names should change for non-programmers without losing expert accuracy?
- Which per-mod facts should be promoted into manifests after the audit proves the UI needs them?
