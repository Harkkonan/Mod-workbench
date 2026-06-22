# Windrose Mod Decision Index

Last updated: 2026-05-25

Purpose: keep the current route for each mod separate from old lab evidence, generated output, and retired research so future Workbench chats do not accidentally revive a failed or unsafe approach.

This index is a map and review trigger, not release proof and not a permanent blocker. Use `_analysis/windrose-mod-release-readiness-audit.md`, per-mod `CURRENT-STATE.md` files when present, and the Workbench Release Gate before treating a mod as installable, package-ready, stable, or shareable.

## Rules

- Current route means the path we should work from next.
- Retired or deferred route means lesson only, not install guidance.
- Generated packages, stage output, logs, dumps, raw FModel exports, save data, and private Workbench evidence stay local-only unless a later review creates clean tracked source.
- Older notes with install commands, package references, pak/IoStore references, or UE4SS runtime instructions need a top-of-file status banner when their guidance is no longer current.
- If this index, a manifest, a current-state card, and newer session evidence disagree, pause and run the Standards Reviewer before editing. Reconcile the current route instead of treating this index as the single source of truth.

## Current Mod Routes

| Mod | Current route | Retired or deferred knowledge |
| --- | --- | --- |
| `ConsoleEnablerMod` | Workbench utility scout for visible UE4SS console access. Keep F12 free and verify restart/log proof before relying on it for tests. | No retired gameplay route. Keep it separate from dashboard bridge authority and server gameplay access. |
| `AlphaGoatProject` | Source-only pak/IoStore planning for goat spawner, strength, aggression, and damage targets. Manifest says `isInstallable=false` and `packageReady=false`. | v003 UE4SS runtime bridge and `dist/AlphaGoatProject_v003.zip` are deprecated lab evidence. FModel JSON is private evidence, not repackable source. UE5.7/UE4.27 tooling assumptions remain unverified for Windrose UE5.6.x. |
| `WR_RumrunnerTradeNetwork_v001` | New umbrella planning route for the merged Pirate Treasure Delusion and TradeNetwork concept. Current route is documentation-only: use PTD as the optional display-only Rum/coin warning voice and TradeNetwork as the evidence-first economy, Drowned merchant, player-market, and salvage route. First safe combined proof should be a fake TradeNetwork warning state displayed through PTD with no inventory, save, currency, price, storage, reward, map, listing, seller payout, buyer charge, or salvage mutation. | Do not move code, create a combined runtime module, create a package, delete old folders, create live listings, touch player storage, move currency, edit saves, or create salvage entries until a dedicated migration/proof pass approves it. Original `PirateTreasureDelusion` and `TradeNetwork` folders remain source evidence. |
| `PirateTreasureDelusion` | Active display-only scout plus new host/server-first feasibility track. Current strategic route is to prove whether vanilla Rum/status UI text can carry PTD text through data/package evidence before expanding live UE4SS tooltip painting. First target is `PTD_HOST_PROOF_RUM_TEXT` on the active Rum Bottle long-effect/status tooltip, not coin tooltips. v0.75.1 remains the current client-side lab/scout proof, and v0.76 low-clunk visible-root trace is paused unless needed as comparison evidence. Read `mods/PirateTreasureDelusion/CURRENT-STATE.md`, `mods/PirateTreasureDelusion/notes/host-only-route-research-2026-05-25.md`, and `mods/PirateTreasureDelusion/notes/known-working-paths.md` before changing paint, trigger, package, or message behavior. Logs alone do not prove visible tooltip paint; Brian visual/player-feel confirmation is required for visible/readability/humor claims. | Runtime hotkeys are removed for testing; use only `ptd` console/dashboard commands. Host-only feasibility is unverified until a solo package proof and later two-client proof succeed. Do not edit Rum duration/stat rows, inventory, saves, status ownership, rewards, maps, or currency for the proof. WindrosePlus `Food_RumBottle`, `CT_Food_GE_Values`, and `CT_Consumable_GE_Values` are community-claim leads, not release proof. v0.75.1 is mixed runtime proof, not a final default. v0.73 is diagnostic evidence, not the final release default. v0.70 is a guard/readability proof, not a new detector or real treasure feature. v0.57 direct helm equipment walk crashed and is retired. v0.51 icon-count paint and deep status/buff/widget probes remain disabled or lab-only. |
| `TradeNetwork` | TradeOutpost Evidence Pipeline plus TradeNetwork-owned Drowned Trade Network lanes. The visual module remains a lab harness. The economy concept now has two design-only modes: Player Merchant Network for campfire-connected box listings with PTD coin-message warnings, and Immersive Salvage Network for finite 100-entry/28-day salvage from server-confirmed sunken ships. Clay is the vanilla comparator for exact-field, packaging, stack, save/reload, and authority proof; economy, player-merchant, and salvage transaction packages are not release-ready. | Direct save mutation, broad discovery scans, broad authority class hunts, standalone Drowned Merchant public-mod identity, live player-storage listing/transaction writes, live sunk-ship salvage writes, and composite/material rebuild paths after crash stay retired or lab-only until fresh proof exists. |
| `WR_DrownedEnemyDirector_v001` | Source-only Drowned first-proof planning plus narrow read-only runtime scouts. First proof should target Drowned attribute/effect data before spawn mutation. | Full actor dumping and broad actor enumeration crashed or are too risky. Use Object Dump, `.usmap`, generated Lua types, and capped known-class scouts instead. |
| `WR_BoardingCompletionScout_v001` | Read-only boarding reward hook scout and Whale v015 companion evidence lane. Use v004 during boarding completion while Whale `ENABLE_REWARD_GRANT_PATH=false`. Needs a current gameplay session before it supports release claims. | No retired package route yet; keep it scout-only until hook fires, visible Piastre reward, and later Workbench/Agent evidence agree. Broad combat scans and text/field probing stay retired. |
| `WR_EveryShipIsAWhale_v001` | Guarded UE4SS runtime/lore bridge lab for boarding Piastre testing. v015 disables the reward grant path by default; `F9`, `whale arm`, and `whale poll` should log `reward-grant-path disabled` while Boarding Completion Scout gathers hook evidence. | Cooked-pak boarding loot-table attempt stays ignored local evidence. `whale ui` live TextBlock scan, StaticFindObject, deep discovery, and old armed poll grants remain retired or disabled by default until a hook-aware v016 design has proof. |
| `WR_FullFriendlyFire_v001` | Retired historical evidence only. Keep the v001 runtime mutation attempt, notes, and pending session summary for reference; do not install or run the old F7 test as normal Workbench work. | Retired by Brian on 2026-05-22 because it is not worth current project time, similar routes exist outside this project, and the feature is expected to be handled by the base game. Reopen only if Brian explicitly asks for a fresh Friendly Fire review; any base-game feature claim still needs its own checked evidence before becoming a public compatibility fact. |
| `WR_FollowTheBall_v001` | Active merged loot-attraction lab. Use v002 for both the playful visual-target dropped-item pull lane and the former Magnetic Loot Radius `MagnetRadius` cockpit through `ball magnet-*` Workbench commands. | Actor fallbacks, broad movement/discovery paths, startup magnet writes, startup magnet reports, and static ability lookup stay off until safer target identity and radius proof exists. |
| `WR_MagneticLootRadius_v001` | Superseded historical evidence. Keep the folder for old `magloot` source/reference only; the current pickup-radius route is inside `WR_FollowTheBall_v001`. | Do not install standalone with the merged Follow the Ball build unless a later lab plan explicitly needs old-profile comparison. |
| `WR_TritonsTrumpet_BeachBundle_v001` | Source-only hybrid lab route for the beach Triton's Trumpet pickup reward bundle. Current manifest build is `v002-read-only-loot-scout` / version `0.2.0`. Current safe route is UE4SS Object Dump path evidence plus the narrow read-only `WR_TritonsTrumpetLootScout` field pass, followed by a cooked loot-table override of `DA_LT_PickupResource_TritonsTrumpet` with `10` wood, `10` stone, `10` plant fiber, and `1` Triton's Trumpet if `LootTableType`/`LootData` proof supports it. | No gameplay package exists. The UE4SS scout is source-only and read-only; it is not a runtime inventory grant. Do not install or claim behavior until runtime/cooked export review, `LootTableType` all-row proof, package-load proof, pickup reward proof, save/reload proof, and uninstall proof exist. |

## Historical Note Banner Standard

Use this banner shape near the top of older notes when they contain install or package instructions that are no longer current:

```text
## Current Status Banner

This is historical evidence, not current install guidance. The active route is ...
Do not treat the package/build/runtime instructions in this note as release-ready unless a newer manifest, session summary, and Release Gate pass say so.
```

## Recently Bannered Notes

- `mods/AlphaGoatProject/notes/research-tool-pak-targets.md`: needs to stay clear that the dedicated-server path is source-only pak/IoStore planning and that v003 UE4SS runtime evidence is deprecated.
- `mods/AlphaGoatProject/notes/research.md`: needs to stay clear that the v001-v003 UE4SS runtime strategies are historical and the current route is source-only pak/IoStore planning.
- `_analysis/windrose-currency-target-catalog-2026-05-16.md`: needs to stay clear that currency stack/edit notes are research, not save-edit package guidance.
- `_analysis/windrose-loot-movement-pickup-radius-research-2026-05-17.md`: needs to stay clear that `WR_FollowTheBall_v001` v002 is the guarded current pickup-radius route and old broad scans plus standalone `WR_MagneticLootRadius_v001` install guidance are retired.
- `mods/WR_EveryShipIsAWhale_v001/notes/cooked-pak-experiment-review-2026-05-17.md`: needs to stay clear that the cooked-pak files are historical negative evidence and not current package source.
- `mods/WR_EveryShipIsAWhale_v001/notes/research.md`: needs to stay clear that the cooked-pak route and live UI TextBlock scan are retired or disabled.

## Workbench Support

The Mods page Decision Index panel now exposes:

- current route by manifest
- source/stage/dist lane counts
- generated package/output warnings
- retired or deferred lessons from manifest decisions, risks, variants, and sessions
- historical note banner checks for old install/package notes
