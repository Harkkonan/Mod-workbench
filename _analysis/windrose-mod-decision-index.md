# Windrose Mod Decision Index

Last updated: 2026-05-24

Purpose: keep the current route for each mod separate from old lab evidence, generated output, and retired research so future Workbench chats do not accidentally revive a failed or unsafe approach.

This index is a map, not release proof. Use `_analysis/windrose-mod-release-readiness-audit.md` and the Workbench Release Gate before treating a mod as installable, package-ready, stable, or shareable.

## Rules

- Current route means the path we should work from next.
- Retired or deferred route means lesson only, not install guidance.
- Generated packages, stage output, logs, dumps, raw FModel exports, save data, and private Workbench evidence stay local-only unless a later review creates clean tracked source.
- Older notes with install commands, package references, pak/IoStore references, or UE4SS runtime instructions need a top-of-file status banner when their guidance is no longer current.
- If this index and a manifest disagree, pause and run the Standards Reviewer before editing.

## Current Mod Routes

| Mod | Current route | Retired or deferred knowledge |
| --- | --- | --- |
| `ConsoleEnablerMod` | Workbench utility scout for visible UE4SS console access. Keep F12 free and verify restart/log proof before relying on it for tests. | No retired gameplay route. Keep it separate from dashboard bridge authority and server gameplay access. |
| `AlphaGoatProject` | Source-only pak/IoStore planning for goat spawner, strength, aggression, and damage targets. Manifest says `isInstallable=false` and `packageReady=false`. | v003 UE4SS runtime bridge and `dist/AlphaGoatProject_v003.zip` are deprecated lab evidence. FModel JSON is private evidence, not repackable source. UE5.7/UE4.27 tooling assumptions remain unverified for Windrose UE5.6.x. |
| `PirateTreasureDelusion` | Active display-only scout with runtime-confirmed v0.67 low-clunk PTD-local `Rum Delusion` timed-buff tooltip paint plus the older Conquistador-gated tooltip paint route. No inventory/save mutation and no real Windrose status-effect mutation. The `ptd_v063_rum_gate` pass proved blocked/no-rum first, then fresh Rum allowed Piastre tooltip paint with `icon_paints=0` while Conquistador evidence stayed reset/missing. The `ptd_v064_ttl` pass proved the expiry boundary: after the second `ptd drunk`, Rum was fresh at `age_seconds=17`, nearly expired at `age_seconds=58`, stale at `age_seconds=76` with `expires_in=0`, and Piastre blocked with `reason=rum-long-effect-stale`, `display_paints=0`, and `icon_paints=0`. The `ptd_v065_buff` pass proved the named local timed buff: blocked/no-buff Piastre first, `ptd drunk` observed Rum Bottle long-effect tooltip evidence, active-buff Piastre painted once with `display_paints=2` and `icon_paints=0`, expired-buff Piastre blocked with `reason=rum-delusion-buff-expired`, and the paired perf capture plus Brian's feel note found no noticeable performance impact. The `ptd_v066_msg` pass proved the 90-second local buff timer/gate behavior: blocked first, Rum observed, active-buff Piastre painted once with `display_paints=1` and `icon_paints=0`, and expired-buff blocking worked. It did not prove the intended TimedBuff message source because the selected message came from fallback AmountTier. v0.66.1 proved the intended `rum_delusion_default` TimedBuff message source, and v0.67 `ptd_v067_clunk` proved the lower-clunk route: one target tooltip root, one display paint, one `150ms` repaint, `scan_scanned=640`, `display_paints=1`, no not-responding samples, no memory growth, and no noticeable lag reported by Brian. v0.68 prepared the 120-second feel window; v0.69 `ptd_v069_msg` runtime-confirmed `false_treasure_directions` as a funny fake-dig-direction module using the same low-clunk route: blocked/no-buff first, 120-second Rum Delusion buff, active Piastre paint from `false_treasure_directions`, `display_paints=1`, `icon_paints=0`, one `150ms` repaint, no not-responding samples, and no memory growth. v0.70 runtime-confirmed the surface guard for that same route: ordinary Rum Bottle inventory item tooltip did not start Rum Delusion, active Rum Bottle long-effect/status tooltip did, `required_surface=long-effect-tooltip` plus `inventory_item_tooltip_allowed=false` made the boundary visible in logs and handoff, and repeated active Piastre paints were visibly observed in-game. v0.71 is the current prepared route: keep the same surface guard and one-root/one-paint scan caps, change only the delayed repaint list to `150/500/1000ms` on the already-painted tooltip widget, then judge first-message visibility and feel before adding new detectors. Keep equipment detection as a separate static/UI-only investigation. | Runtime hotkeys are removed for testing; use only `ptd` console/dashboard commands. v0.66.1 gameplay proof passed, but Brian reported lag that was hard to track and a clunky feel; v0.67 resolved that immediate clunk concern in the captured pass. v0.69 is a runtime-confirmed message-module slice, not a trigger expansion or real treasure feature; v0.70 is a runtime-confirmed guard/readability proof, not a new detector or real treasure feature; v0.71 is a prepared visibility tuning pass, not a new detector or real treasure feature. v0.57 direct helm equipment walk crashed and is retired. v0.51 icon-count paint and deep status/buff/widget probes remain disabled or lab-only. Broad v0.61 `ptd drunk` scanning is manual lab evidence now replaced by the focused v0.62.1/v0.63/v0.65/v0.67/v0.68/v0.69/v0.70/v0.71 route. |
| `TradeNetwork` | TradeOutpost Evidence Pipeline plus TradeNetwork-owned Drowned Trade Network lanes. The visual module remains a lab harness. The economy concept now has two design-only modes: Player Merchant Network for campfire-connected box listings with PTD coin-message warnings, and Immersive Salvage Network for finite 100-entry/28-day salvage from server-confirmed sunken ships. Clay is the vanilla comparator for exact-field, packaging, stack, save/reload, and authority proof; economy, player-merchant, and salvage transaction packages are not release-ready. | Direct save mutation, broad discovery scans, broad authority class hunts, standalone Drowned Merchant public-mod identity, live player-storage listing/transaction writes, live sunk-ship salvage writes, and composite/material rebuild paths after crash stay retired or lab-only until fresh proof exists. |
| `WR_DrownedEnemyDirector_v001` | Source-only Drowned first-proof planning plus narrow read-only runtime scouts. First proof should target Drowned attribute/effect data before spawn mutation. | Full actor dumping and broad actor enumeration crashed or are too risky. Use Object Dump, `.usmap`, generated Lua types, and capped known-class scouts instead. |
| `WR_BoardingCompletionScout_v001` | Read-only boarding reward hook scout and Whale v015 companion evidence lane. Use v004 during boarding completion while Whale `ENABLE_REWARD_GRANT_PATH=false`. Needs a current gameplay session before it supports release claims. | No retired package route yet; keep it scout-only until hook fires, visible Piastre reward, and later Workbench/Agent evidence agree. Broad combat scans and text/field probing stay retired. |
| `WR_EveryShipIsAWhale_v001` | Guarded UE4SS runtime/lore bridge lab for boarding Piastre testing. v015 disables the reward grant path by default; `F9`, `whale arm`, and `whale poll` should log `reward-grant-path disabled` while Boarding Completion Scout gathers hook evidence. | Cooked-pak boarding loot-table attempt stays ignored local evidence. `whale ui` live TextBlock scan, StaticFindObject, deep discovery, and old armed poll grants remain retired or disabled by default until a hook-aware v016 design has proof. |
| `WR_FullFriendlyFire_v001` | Retired historical evidence only. Keep the v001 runtime mutation attempt, notes, and pending session summary for reference; do not install or run the old F7 test as normal Workbench work. | Retired by Brian on 2026-05-22 because it is not worth current project time, similar routes exist outside this project, and the feature is expected to be handled by the base game. Reopen only if Brian explicitly asks for a fresh Friendly Fire review; any base-game feature claim still needs its own checked evidence before becoming a public compatibility fact. |
| `WR_FollowTheBall_v001` | Active merged loot-attraction lab. Use v002 for both the playful visual-target dropped-item pull lane and the former Magnetic Loot Radius `MagnetRadius` cockpit through `ball magnet-*` Workbench commands. | Actor fallbacks, broad movement/discovery paths, startup magnet writes, startup magnet reports, and static ability lookup stay off until safer target identity and radius proof exists. |
| `WR_MagneticLootRadius_v001` | Superseded historical evidence. Keep the folder for old `magloot` source/reference only; the current pickup-radius route is inside `WR_FollowTheBall_v001`. | Do not install standalone with the merged Follow the Ball build unless a later lab plan explicitly needs old-profile comparison. |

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
