# Windrose Mod Release Readiness Audit

Created: 2026-05-16
Last updated: 2026-05-17

Purpose: make each current `mods/` folder's release state visible without reading the whole journal.

Legend:

- `stable`: proven behavior, documented, removable, and suitable for intended audience.
- `scout`: read-only or diagnostic; not advertised as a gameplay-changing public release.
- `lab`: private/local test; may be unproven, mutating, crash-prone, or pending evidence.
- `historical`: preserved from earlier work, not release-shaped under the current standard.

| Mod folder | Canonical manifest | README | Changelog | Release channel | Confidence | Latest result | Publishable | Notes |
|---|---:|---:|---:|---|---|---|---|---|
| `AlphaGoatProject` | yes | yes | yes | lab | candidate | v004 research-tool-pak-targets | no | Current intended route is pak/IoStore target research. A prior v003 UE4SS dashboard bridge artifact exists as lab evidence only and should not be treated as the active install route without a fresh decision. |
| `PirateTreasureDelusion` | yes | yes | yes | scout | candidate | v0.48 treasure-hunt watch | no | Active read-only/UI scout line with dashboard command bridge and mobile-safe commands now proven for workflow use. Root `mod.json` mirrors `manifest/mod.json`; keep the manifest copy canonical. Needs gameplay proof and rollback evidence before public release. |
| `TradeNetwork` | yes | yes | yes | lab | candidate | planning | no | Planning workspace only. Classified as a future `pak-override`, but current install target is `workbench-only` and the manifest marks it not installable. Keep in discovery until exact vendor/shop/price cooked paths and one tiny test target are proven. |
| `WR_BoardingCompletionScout_v001` | yes | yes | yes | scout | candidate | v004 pending gameplay test | no | Active read-only boarding reward scout. Root `mod.json` mirrors `manifest/mod.json`; keep the manifest copy canonical. Needs current gameplay session summary before promotion. |
| `WR_EveryShipIsAWhale_v001` | yes | yes | yes | lab | candidate | v007 no-static-lookup | no | UE4SS runtime inventory-monitor candidate with dashboard bridge profile. Unsafe static lookup path is disabled; pak route remains historical/research context only. Root `mod.json` mirrors `manifest/mod.json`; keep the manifest copy canonical. |
| `WR_FullFriendlyFire_v001` | yes | yes | yes | lab | candidate | pending | no | Runtime mutation candidate. Manifest now points at staged UE4SS files, but it still requires in-game damage proof, rollback evidence, and stronger safety documentation before promotion. |
| `WR_FollowTheBall_v001` | yes | yes | yes | lab | candidate | v001 goat-horn visual-target lab | no | UE4SS runtime movement candidate for pulling player-dropped goat horn loot toward explicitly chosen visual actor targets such as Galen and boars. `ball targets` previews matches; `F8`/`ball target` must choose before arming. Project-rules pass keeps `F12` free, uses `F7` as kill switch, and documents bridge/mobile command scope. Actor fallbacks are off by default until the true dropped-item and JohnDoe actor classes are proven. |

## Review Notes

- The current clean workspace has seven active mod folders under `mods/`.
- No listed mod should be considered public/stable from this audit alone.
- `manifest/mod.json` is the canonical editable manifest. Root `mod.json` copies are package mirrors and should be synced or removed before packaging if they drift.
- `dist/` folders are intentionally generated-output space and may be absent until a package is built.
- Bridge readiness is now release evidence. Update this audit with bridge profile, console prefix, command allowlist, mobile-safe subset, and latest acknowledgement/handoff status when a mod gains or changes dashboard commands.
- Re-run this audit after each batch of mod promotions, retirements, or manifest backfills.
