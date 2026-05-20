# Windrose Mod Release Readiness Audit

Created: 2026-05-16
Last updated: 2026-05-20

Purpose: make each current `mods/` folder's release state visible without reading the whole journal.

Legend:

- `stable`: proven behavior, documented, removable, and suitable for intended audience.
- `scout`: read-only or diagnostic; not advertised as a gameplay-changing public release.
- `lab`: private/local test; may be unproven, mutating, crash-prone, or pending evidence.
- `historical`: preserved from earlier work, not release-shaped under the current standard.

| Mod folder | Canonical manifest | README | Changelog | Release channel | Confidence | Latest result | Publishable | Notes |
|---|---:|---:|---:|---|---|---|---|---|
| `ConsoleEnablerMod` | yes | yes | yes | scout | linked | v001 Workbench utility packaged, pending restart proof | no | Shared UE4SS utility for direct visible-console typing with `Tilde` and `F10`. Does not replace the dashboard command bridge. Requires `shared/UEHelpers`; keeps `F12` reserved for Steam screenshots. |
| `AlphaGoatProject` | yes | yes | yes | lab | candidate | v0.4.1 standards metadata aligned | no | Current intended route is pak/IoStore target research. `isInstallable=false` and `packageReady=false` are intentional because no current Workbench-installable v004 package exists. The old v003 UE4SS runtime remains local lab evidence only, with startup apply off by default. Root `mod.json` mirrors `manifest/mod.json`; keep the manifest copy canonical. |
| `PirateTreasureDelusion` | yes | yes | yes | scout | runtime-confirmed | v0.51 guarded slot badge path crashed; icon paint disabled | no | Active display-only UI scout with dashboard command bridge. Runtime evidence proves console/dashboard workflow and Piastre/Guinea tooltip display; v0.51 crashed after `icon-count-paint armed`, so `ENABLE_ICON_COUNT_PAINT=false` is the recovery default until a narrower selector is designed. Root `mod.json` mirrors `manifest/mod.json`; keep the manifest copy canonical. |
| `TradeNetwork` | yes | yes | yes | lab | candidate | v007 apply crash guard / v005 visual helper route | no | Economy mod is still planning/discovery. `isInstallable=true` applies only to the staged `TradeNetworkDrownedMerchantVisual` lab helper; `packageReady=false` means no release-ready economy package. Keep vendor/economy work in evidence mode until exact stock, price, authority, and currency source paths are proven. |
| `WR_DrownedEnemyDirector_v001` | yes | yes | yes | lab | candidate | v0.2.0 BusinessRules scout found 19/19; runtime class scout found 0/10 | no | Drowned enemy authoring workflow. Current classification is `hybrid`: future Workbench UI/editor plus generated `pak-iostore` gameplay packages. No installable files exist. Combat/stat targets are linked from local FModel evidence, the first Naked Drowned health proof is source-spec-only, BusinessRules customization/loot paths are runtime-confirmed as loadable objects, and live Drowned/spawner class presence is still inconclusive. Full actor dumping crashed during the 2026-05-19 UE4SS 06474186 test and remains unsafe. |
| `WR_BoardingCompletionScout_v001` | yes | yes | yes | scout | candidate | v004 pending gameplay test | no | Active read-only boarding reward scout. Root `mod.json` mirrors `manifest/mod.json`; keep the manifest copy canonical. Needs current gameplay session summary before promotion. |
| `WR_EveryShipIsAWhale_v001` | yes | yes | yes | lab | candidate | v010 guarded UI currency correlation pending test / Stage 5 cooked-pak decision recorded | no | UE4SS runtime inventory-monitor candidate with dashboard bridge profile. Unsafe static lookup and deep discovery stay disabled; the next gate is proving `whale ui` can correlate visible Piastre/Guinea without ambiguous matches before relying on grants. The old cooked-pak files stay ignored local evidence and must not be force-added. Root `mod.json` mirrors `manifest/mod.json`; keep the manifest copy canonical. |
| `WR_FullFriendlyFire_v001` | yes | yes | yes | lab | candidate | pending throwaway-world F7 test | no | Runtime mutation candidate. Startup apply, loop, and damage hooks are off by default after the safety review. Requires manual F7 proof, rollback evidence, and stronger target documentation before promotion. |
| `WR_FollowTheBall_v001` | yes | yes | yes | lab | candidate | v001 goat-horn visual-target lab | no | UE4SS runtime movement candidate for pulling player-dropped goat horn loot toward explicitly chosen visual actor targets such as Galen and boars. `ball targets` previews matches; `F8`/`ball target` must choose before arming. Project-rules pass keeps `F12` free, uses `F7` as kill switch, and documents bridge/mobile command scope. Actor fallbacks are off by default until the true dropped-item and JohnDoe actor classes are proven. |
| `WR_MagneticLootRadius_v001` | yes | yes | yes | lab | candidate | v003 test cockpit installed locally, pending restart/test | no | UE4SS runtime pickup-radius validation tool. Safe mode is on by default; startup writes are off; dashboard profile is `magneticloot` with command prefix `magloot`. Needs restart/gameplay proof for report/apply ladder and visible pickup distance before promotion. |

## Review Notes

- The current clean workspace has eight active gameplay/lab mod folders plus one shared utility folder under `mods/`.
- No listed mod should be considered public/stable from this audit alone.
- `manifest/mod.json` is the canonical editable manifest. Root `mod.json` copies are package mirrors and should be synced or removed before packaging if they drift.
- `dist/` folders are intentionally generated-output space. `dist/.gitkeep` placeholders may be tracked so the expected folder shape survives checkout; actual packages remain local-only generated output.
- Bridge readiness is now release evidence. Update this audit with bridge profile, console prefix, command allowlist, mobile-safe subset, and latest acknowledgement/handoff status when a mod gains or changes dashboard commands.
- Command access tiers are now release evidence. `read-only` and bounded `scout` commands may be shared when documented; `mutating-lab` commands stay desktop-confirmed and local; `server-risk` commands stay out of public packages and normal Workbench routing.
- Post-migration safety baseline is pushed through the Stage 5 decision work. Continue to treat ignored local evidence, generated packages, FModel exports, Steam paths, save data, and the old OneDrive workspace as outside the tracked release surface.
- AlphaGoatProject and WR_EveryShipIsAWhale_v001 now have explicit standards decisions that prevent accidental promotion of older lab artifacts. Revisit those decisions only in dedicated mod-review work.
- WR_DrownedEnemyDirector_v001 was reconciled against its current v0.2.0 README, changelog, manifest, source files, target catalog, and 2026-05-20 Drowned scout report summary. It remains lab/candidate: source-only first proof spec plus read-only scouts, no installable package, no behavior proof, and no publishable gameplay change.
- Re-run this audit after each batch of mod promotions, retirements, or manifest backfills.
