# Changelog

## v018-console-only-progression-scout - 2026-05-24

- Corrected `TradeNetworkScout` to `v006-console-only-progression-scout` and removed prerelease `RegisterKeyBind` controls from the scout.
- Replaced the F-key route with allowlisted console commands: `tns progress`, `tns assets`, `tns objects`, `tns exact`, `tns status`, `tns session`, `tns mark`, `tns handoff`, `tns disable`, and `tns enable`.
- Updated the README, manifest next-test route, evidence matrix, and scout notes so current instructions use the console-only route; older F-key references remain only as historical evidence for prior sessions.

## v017-read-only-progression-scout - 2026-05-24

- Updated `TradeNetworkScout` to `v005-read-only-progression-scout` with a new `F4` progression scout for comparing fresh/low-progress, normally progressed Dandin, and edited Dandinn merchant recognition while the same stall UI is open.
- Kept the route read-only: no Character Editor calls, no quest/boss/scenario firing, no inventory writes, no save edits, and no economy changes.
- Added progression markers such as `progression-scout`, `progression-target`, `progression-prop`, `progression-array`, `outpost_progression_giver`, `recipe_loot_unlock_researcher`, and `progression_live_R5ItemGroupRecipeListVM`.
- Updated the README, manifest next-test route, evidence matrix, asset relationship note, and Workbench log handoff patterns for the new comparison pass.

## v016-next-test-surface - 2026-05-22

- Added a Workbench-facing `nextTest` route to the manifest so the Mods/Workshop Next Test panel can show the Clay exact-field scout steps directly.
- Added a README `Workbench Next Test` section with the `TradeNetworkScout` v004 setup, `F5`/`F6`/`F7`/`F8` route, evidence terms, and stop conditions.

## v016-two-mode-drowned-network - 2026-05-22

- Framed Drowned Trade Network as a two-mode release concept: Player Merchant Network for intentional campfire-to-campfire trade, and Immersive Salvage Network for finite timed salvage from server-confirmed sunken ships.
- Added `notes/drowned-trade-network-two-mode-concept.md` with shared transfer queue policy, one server-authoritative transfer operation per second, the 100-entry salvage cap, 28 in-game day expiry, and sunk-ship refill rule.
- Updated the player-merchant design note with the transfer queue and stale-listing safety rules.
- Updated the README, manifest, and evidence matrix to keep both modes design-only until storage, ship-sink, queue, authority, save/reload, uninstall, and consent proof exist.

## v015-player-merchant-lane - 2026-05-22

- Folded the requested Drowned Trade Network player-merchant idea into TradeNetwork as a design-only optional module lane.
- Added `notes/drowned-trade-network-player-merchant-design.md` with the campfire-connected box listing concept, PTD coin-message warning candidate, non-goals, evidence gates, and test ladder.
- Updated the TradeOutpost evidence matrix, README, and manifest to block any player-storage listing or transaction work until read-only storage, ownership, reservation, currency, authority, save/reload, and uninstall proof exists.
- Kept PTD as a soft display-only warning integration candidate rather than a hard dependency or live runtime change.

## v014-fold-drowned-visual-module - 2026-05-21

- Folded the Drowned Merchant visual work into TradeNetwork as an optional module, not a separate public mod identity.
- Kept the current `TradeNetworkDrownedMerchantVisual` UE4SS folder as a lab test harness so it can still be tested, enabled, disabled, and removed independently while the release package shape is unproven.
- Added `ENABLE_DROWNED_VISUAL_MODULE` to the visual harness config; when false, report/status/handoff/restore stay available but visual apply passes and `tn enable` stay blocked until restart.
- Updated TradeNetwork manifest, README, notes, release audit, decision index, and dashboard profile language around the new module policy.

## v013-evidence-pipeline - 2026-05-21

- Reframed TradeNetwork around the `TradeOutpost Evidence Pipeline`: Clay is the vanilla comparator, not the first feature to add.
- Added `notes/tradeoutpost-evidence-matrix.md` to track public leads, local proof, package proof, stack/save/authority risks, and the next test order per Trade Outpost target.
- Added the progression-baseline rule for TradeNetwork testing: use normally progressed Dandin for current merchant baselines, treat edited Dandinn only as edited-save mismatch evidence, and keep console-trigger testing deferred until progression authority actually needs a lab proof.
- Updated `TradeNetworkScout` source to `v004-exact-field-expansion`: `F7` now runs a narrow exact-field pass for known Clay/resource/currency recipe, loot, items-creator, and craft UI targets.
- Left the broad authority class hunt disabled by default through `AUTHORITY_SCAN_KEY=none`; it should not be re-enabled until exact-field output is reviewed.
- Kept `packageReady=false`, `releaseChannel=lab`, and the staged Drowned merchant visual helper separate from the economy lane.

## v012-scout-runtime-asset-pass - 2026-05-20

- Recorded a clean read-only `TradeNetworkScout` runtime pass after the Clay order baseline.
- Runtime-confirmed the Clay recipe, Clay trade-outpost item, Clay loot/output table, Resources trade contact, Resources build recipe, Resources items creator, Piastre/Guinea items, and Piastre/Guinea buy recipes with their reflected classes.
- Confirmed top-level recipe, loot, items-creator, craft UI, recipe-list VM, craft VM, craft queue, and craft handler fields are readable at runtime.
- Kept exact cost/result/loot entries unresolved because array entries still appeared as `LocalUnrealParam` or `RemoteUnrealParam` handles.
- Recorded that the broad F7 authority scan ended cleanly but did not produce authority data because class enumeration was unavailable.
- Added a dedicated session summary under `sessions/2026-05-20_TradeNetworkScout_runtime_asset_pass/`.

## v011-clay-order-baseline - 2026-05-20

- Recorded a controlled vanilla Natural Resources Clay order baseline using `tn` markers only.
- Confirmed by project-owner observation that the Clay order consumed Piastre from character inventory and did not consume ship inventory currency.
- Recorded the timed delivery flow: 70-minute order wait, current-state/timer panel, cargo pickup from the trader UI, and Clay box opening after pickup.
- Kept exact price fields, duplicate-stack behavior, box/output asset paths, authority, and save/reload behavior unresolved until a read-only discovery pass proves them.
- Added a dedicated session summary under `sessions/2026-05-20_TradeNetwork_clay_order_baseline/`.

## v010-resources-mesh-baseline - 2026-05-20

- Recorded the v005 Resources booth visual test: `SetSkeletalMesh` completed with `changed=0`, no crash, no visible drowned body change, and booth interaction still worked.
- Recorded that default Clay purchase consumed Piastre as player-observed baseline evidence, while keeping duplicate stacks, ship inventory, and purchase authority unresolved.
- Recorded the Natural Resources trader order flow from the user-provided screenshot: available orders, order-size buttons, delivery timer/current state, delayed cargo pickup, and Clay boxes that open into 50 Clay split as 40 plus 10.
- Added a session summary under `sessions/2026-05-20_TradeNetwork_v005_resources_mesh_baseline/`.

## v009-clay-baseline-note - 2026-05-20

- Reframed Clay 01 as an existing default-sale baseline for observing purchase mechanics, not as the first item TradeNetwork needs to add.
- Added the next post-v005 economy test focus: Piastre/Guinea consumption, duplicate currency stacks, ship inventory behavior, and purchase authority.
- Kept the economy package blocked until a controlled baseline session and exact R5BusinessRules field proof exist.

## v008-polish-scope-marker - 2026-05-17

- Clarified that `isInstallable=true` currently applies only to the staged drowned-merchant visual lab helper.
- Added an explicit manifest scope marker so the Workbench does not make the unfinished economy package look release-ready.

## v007-apply-crash-guard - 2026-05-17

- Updated `TradeNetworkDrownedMerchantVisual` to `v005-apply-crash-guard` after the 08:32 crash dump from `tn apply-animals`.
- Changed apply order to mesh first and added `mesh-step-begin/end` breadcrumbs around the live mesh setter.
- Disabled composite param writes, direct mesh property writes, material override, render refresh, and rebuild/native refresh methods by default.
- Updated docs, manifest, and dashboard log handoff markers so the next test captures v005 crash-guard evidence.

## v006-mesh-direct-and-ui-scout - 2026-05-17

- Updated `TradeNetworkDrownedMerchantVisual` to `v004-mesh-direct-and-ui-scout`.
- Fixed the Animal Products proof path by detecting the visible native buyer `Mesh` component directly, then applying drowned mesh/skinned asset/material fields after composite params.
- Added guarded `tn rebuild-*` refresh commands and read-only `tn portrait` / `tn ui` trade-window scout commands.
- Updated manifest, notes, README, dashboard command allowlists, and Workbench log handoff markers for v004 direct-mesh evidence.
- Re-staged and re-installed the helper, refreshed manifest hashes, and cleared a stale pending dashboard command before the next restart test.

## v005-project-rules-compliance - 2026-05-17

- Updated `TradeNetworkDrownedMerchantVisual` to `v003-project-rules-compliance`.
- Staged the lab visual helper under `stage/ue4ss/TradeNetworkDrownedMerchantVisual` and listed those files in the manifest with hashes and sizes.
- Kept `F12` free for Steam screenshots and standardized the visual helper disable key on `F7`.
- Documented the `tradenetwork` dashboard bridge profile, command and acknowledgement files, pending-command behavior, command ID formats, and Mobile/LAN-safe command subset.
- Marked visual mutation commands such as `tn apply-*`, `tn restore`, `tn disable`, and `tn enable` as desktop-only lab actions.
- Updated Workbench log handoff markers so copied logs recognize the new TradeNetwork visual helper version.

## v004-currency-character-editor-targets - 2026-05-17

- Folded the Currency and Character Editor research into TradeNetwork as mapping evidence and release gates, not as a save-edit route.
- Added Piastre and Guinea item targets plus Piastre/Guinea buy recipe leads to the manifest, docs, and `TradeNetworkScout` target set.
- Updated `TradeNetworkScout` to v003 with `itemParams`, `count`, slot/module/stack, reward, loot, chest, Piastre, and Guinea vocabulary.
- Added `notes/currency-and-character-editor-targets.md` with currency stack rules, Character Editor safety constraints, and the strengthened test gate.
- Strengthened the build gate around exact cost item, cost quantity field, source inventory group, output inventory group, duplicate currency stacks, ship inventory, save/reload, and uninstall proof.
- Documented that raw save dumps, private save paths, character IDs, and screenshots must stay out of tracked TradeNetwork docs.

## v003-dashboard-console-bridge - 2026-05-17

- Added the `tn` in-game console command to `TradeNetworkDrownedMerchantVisual`.
- Added a Workbench dashboard bridge using `dashboard-command.txt` and `dashboard-command-ack.txt`.
- Added targeted visual test commands for Resources, Food, and Animals booths: `tn report-*` and `tn apply-*`.
- Added cockpit, goals, route, session, mark, status, assets, config, safe, restore, disable, enable, and handoff commands for repeatable test capture.
- Updated Workbench dashboard bridge routing and log handoff markers for TradeNetwork visual tests.

## v002-drowned-merchant-visual-proof - 2026-05-17

- Added `TradeNetworkDrownedMerchantVisual`, a source-only lab UE4SS helper for proving drowned visuals on the three player-built trader booth buyer actors.
- Scoped the visual pass to Resources `BP_AnimatedActor_Buyer_03`, Food `BP_AnimatedActor_Buyer_02`, and Animals `BP_AnimatedActor_Buyer_01`.
- Kept the full drowned enemy Blueprint out of the booth child actor path; it is visual donor evidence only.
- Added manual safety controls: `F9` apply, `F10` report, `F11` restore current-run visual fields, and `F7` disable further apply passes.
- Defaulted the visual proof to preserve the passive buyer idle, with `ABP_Drowned` present in config but disabled until tested.
- Updated the manifest, README, and asset relationship notes with drowned mesh/material/composite targets and the booth visual test plan.

## v001-planning - 2026-05-16

- Created the standard Windrose mod workspace for TradeNetwork.
- Classified the first implementation route as `pak-override`.
- Added a lab/candidate manifest with no installable files yet.
- Added discovery, safety, and test planning notes before implementation.
- Marked the current planning workspace as `workbench-only` and explicitly not installable.
- Added a Discovery Pass 1 gate before any build work.
- Added `TradeNetworkScout`, a source-only lab UE4SS helper for read-only runtime discovery of vendor, recipe, price, quantity, and authority signals.
- Hardened `TradeNetworkScout` with safe-mode caps, guarded begin/end/warning markers, F8 scan disable, and a dedicated `TradeNetworkScout.log` evidence file.
- Ran the Workbench Asset Research Request tool for TradeNetwork vendor markets and linked the local dossier.
- Added Enhanced Merchant-inspired research lessons: permit/base market route, contract market route, replacement-row-first rule, delivery/package/progression checks, and merchant/localization conflict risk.
- Expanded `TradeNetworkScout` search vocabulary and targets for market, contract, permit, delivery, unlock, package/container, localization, and trade buy UI evidence.
- Corrected the local FModel evidence path to `C:\Users\Brian\OneDrive\Documents\New project\FModel\Output\Exports\R5` and reran the TradeNetwork asset research request.
- Reran a refined outpost-trader route request after the backend ranking fix and linked `_analysis/WindroseAssetLibrary/requests/20260517-035745-TradeNetwork_outpost_trader_route.md`.
- Promoted the Trade Outpost/resource trader route as the strongest current target chain, with linked resource/food/animal trader building items, outpost trade UI, progression, and unlock assets.
- Expanded `TradeNetworkScout` targets to include resource/food/animal trader assets, `DA_CraftParams_Outpost`, `BP_HFSM_Trade_Outpost`, outpost recipe-list UI, and recipe progression/unlock scenario assets.
- Updated the Workbench asset request backend to search all request terms in one FModel tree walk, avoiding timeout-prone repeated full-library scans.
