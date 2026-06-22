# AI-Assisted Windrose Modding Attempts

This repository is a public lab notebook for attempts to mod Windrose with AI coding help. It is meant to show the process: forming a mod idea, using AI to inspect source surfaces, writing scouts, recording failures, adding safety gates, and keeping unproven claims separated from local proof.

This is not a mod pack and not a promise that the folders under `mods/` are ready to install. Before treating any folder as a usable mod, read `_analysis/windrose-mod-release-readiness-audit.md`, `_analysis/windrose-mod-decision-index.md`, the mod's `manifest/mod.json`, and the mod's README or `CURRENT-STATE.md` when present.

## Public Scope

The public example set is every tracked mod workspace under `mods/` that has not been moved to an archive-only location. That includes active lab/scout work and preserved historical attempts. Retired folders are still useful examples of what failed or was intentionally stopped, but they should not be described as active mods.

Local-only material is intentionally excluded from Git: extracted game assets, raw FModel exports, saves, crash dumps, logs, screenshots, generated packages, installers, local settings, private evidence folders, and machine-specific Workbench output.

## How To Read The Examples

Use these labels as the first filter:

- `stable`: proven behavior, documented, removable, and suitable for the intended audience.
- `scout`: read-only or diagnostic; not advertised as a gameplay-changing public release.
- `lab`: private/local test work; may be unproven, mutating, crash-prone, or pending evidence.
- `historical`: preserved evidence from an attempt that is retired or superseded.

Also check `confidence`, `isInstallable`, and `packageReady` in each manifest. A folder can contain useful source and notes while still being unfit to install or share as a gameplay mod.

## Example Map

| Folder | What It Shows | Current Public Framing | Start Here |
| --- | --- | --- | --- |
| `mods/ConsoleEnablerMod` | A shared UE4SS utility used to expose a visible console for local testing. | `scout`; utility only, not a gameplay mod. | `mods/ConsoleEnablerMod/README.md` |
| `mods/AlphaGoatProject` | AI-assisted pak/IoStore target narrowing for goat strength and stat experiments. | `lab`; source/preflight research, not installable or package-ready. | `mods/AlphaGoatProject/README.md` and `mods/AlphaGoatProject/notes/research-tool-pak-targets.md` |
| `mods/WR_RumrunnerTradeNetwork_v001` | The new umbrella plan combining PTD display-only warnings with TradeNetwork economy, Drowned merchant, player-market, and salvage routes. | `lab`; planning only, no combined runtime module or package. | `mods/WR_RumrunnerTradeNetwork_v001/CURRENT-STATE.md` |
| `mods/PirateTreasureDelusion` | A long-running display-only tooltip/UI experiment, plus a host/server-first feasibility route. | `scout`; mixed client-side proof, no host-only package proof yet. | `mods/PirateTreasureDelusion/CURRENT-STATE.md` |
| `mods/TradeNetwork` | An economy-mod evidence pipeline for merchant/outpost, currency, player-market, and salvage ideas. | `lab`; no release-ready economy package. | `mods/TradeNetwork/README.md` |
| `mods/WR_DrownedEnemyDirector_v001` | Drowned enemy data, BusinessRules targets, and read-only runtime scout profile ownership. | `lab`; no installable gameplay package. | `mods/WR_DrownedEnemyDirector_v001/README.md` |
| `mods/WR_BoardingCompletionScout_v001` | A read-only boarding reward hook scout and evidence lane for later reward work. | `scout`; gameplay hook test still pending. | `mods/WR_BoardingCompletionScout_v001/README.md` |
| `mods/WR_EveryShipIsAWhale_v001` | A runtime/lore bridge lab for boarding reward ideas, with the reward grant path disabled by default. | `lab`; no public reward grant. | `mods/WR_EveryShipIsAWhale_v001/README.md` |
| `mods/WR_FollowTheBall_v001` | A loot-attraction and pickup-radius runtime lab with conservative startup defaults. | `lab`; pending restart and gameplay testing. | `mods/WR_FollowTheBall_v001/README.md` |
| `mods/WR_TritonsTrumpet_BeachBundle_v001` | A source-only pickup reward bundle target spec plus a narrow read-only loot-field scout. | `lab`; not installable and not package-ready. | `mods/WR_TritonsTrumpet_BeachBundle_v001/CURRENT-STATE.md` |
| `mods/WR_FullFriendlyFire_v001` | A preserved friendly-fire runtime mutation attempt that was intentionally retired. | `historical`; do not run as an active route. | `mods/WR_FullFriendlyFire_v001/README.md` |
| `mods/WR_MagneticLootRadius_v001` | A preserved pickup-radius route superseded by `WR_FollowTheBall_v001`. | `historical`; reference only. | `mods/WR_MagneticLootRadius_v001/README.md` |

## What This Repository Is Useful For

- Studying how AI-assisted coding can move from a game idea to a bounded modding hypothesis.
- Seeing how release claims are kept separate from local proof, community claims, and unverified guesses.
- Reviewing conservative UE4SS scout patterns, command allowlists, kill switches, and runtime safety notes.
- Tracking failed attempts without promoting them into current instructions.
- Comparing source-only plans, runtime scouts, pak/IoStore target research, and Workbench release-gate documents.

## What This Repository Is Not

- It is not a collection of ready-to-install Windrose mods.
- It does not include proprietary extracted game assets.
- It does not include generated release archives.
- It should not be used to bypass platform rules, anti-cheat, authentication, multiplayer consent, or another author's permissions.

If a future folder becomes a real public mod, the release readiness audit and the folder's manifest should say so explicitly.
