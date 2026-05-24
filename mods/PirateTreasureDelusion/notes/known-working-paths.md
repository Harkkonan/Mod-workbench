# PTD Known Working Paths

Last updated: 2026-05-24

Purpose: keep proven PTD routes visible so future work does not rediscover old fixes or treat a current regression as if the whole feature is unknown.

## Regression Review Rule

Before changing behavior that used to work, cite:

- the known-working path below;
- the proof session or changelog entry;
- what changed after that proof;
- whether the evidence is fresh, stale, superseded, or still current;
- what smallest test will prove the regression or fix.

## Ledger

| Behavior | Proof session or build | Latest status | Regression warning | Search before editing |
| --- | --- | --- | --- | --- |
| Guinea tooltip display paint | v0.47 in-game Guinea smoke test | Proven display-only; older proof | Do not use this alone to claim current v0.73 visibility, but do remember that tooltip paint worked. | `v0.47`, `ptd paint`, `Guinea`, `display_paints=2` |
| Piastre focused tooltip paint | v0.50 Piastre-focused hunt | Proven display-only; older proof | Paint was not new in v0.70+. The current issue is visible reliability under newer caps/focus flow. | `v0.50`, `piastre_hunt`, `target=piastre`, `display_paints=4` |
| Conquistador status/effects paint gate | v0.55/v0.56.1 | Proven as status/effects UI signal, not direct single-helmet identity | Conquistador/Bulwark rows can come from set-bonus status signals. Do not call this direct helmet proof. | `v0.55`, `ptd effects`, `Conquistador`, `Bulwark`, `blocked-trigger-gate` |
| Stop-after-first focused watch | v0.56/v0.56.1 | Proven low-impact behavior | Repeated hunts are lab-only. Normal player route should stop after first successful tooltip paint. | `v0.56`, `TREASURE_HUNT_STOP_AFTER_PAINT`, `disarmed reason=painted` |
| Direct helmet equipment walk | v0.57 crash, v0.57.1 disabled | Retired unsafe path | Do not revive live `R5PlayerEquipment` property walking without a separate static/UI-only plan and crash review. | `ptd helm`, `R5PlayerEquipment`, `disabled-after-crash` |
| Whale direct-message bridge into PTD | v0.58 connected lore state | Proven display-only provider line | Provider lore is not economy, loot, or inventory proof. Clear stale provider state before message-source tests. | `CurrencyLoreMarketState`, `direct-market-state`, `Every ship is a whale until sunrise.` |
| Rum long-effect focused scout | v0.62.1 | Proven narrow scout; basis for Rum trigger | v0.61 broad pass scanned `1149` TextBlocks and is historical. Use the focused path. | `ptd_v062_rum_narrow`, `path_candidates=4`, `text_reads=4`, `stopped_early=true` |
| Rum trigger gate | v0.63 | Runtime-confirmed | Rum evidence is runtime-only, resettable, short-lived, and not restored from files or saves. | `ptd_v063_rum_gate`, `source=rum_long_effect`, `reason=rum-long-effect-fresh` |
| Rum TTL expiry boundary | v0.64 | Runtime-confirmed | Expired Rum evidence should block paint until another bounded Rum observation. | `ptd_v064_ttl`, `age_seconds=76`, `reason=rum-long-effect-stale` |
| PTD-local Rum Delusion timed buff | v0.65 | Runtime-confirmed | This is not a real Windrose status effect. It is Lua runtime state only. | `ptd_v065_buff`, `local_timed_buff`, `rum-delusion-buff-active`, `rum-delusion-buff-expired` |
| TimedBuff message source | v0.66.1 | Runtime-confirmed | v0.66 proved timer/gate but not message source. Use v0.66.1 for pool matching proof. | `ptd_v0661_msg`, `currency-lore timed-buff-message`, `rum_delusion_default` |
| Low-clunk one-root paint | v0.67 | Runtime-confirmed; suspected too narrow for current visibility | If visible paint fails, test broader roots/paints before adding detectors. | `ptd_v067_clunk`, `MAX_TOOLTIP_ROOTS=1`, `MAX_DISPLAY_PAINTS=1`, `DISPLAY_PAINT_RETRY_MS=150` |
| 120-second Rum Delusion feel window | v0.68 prepared; v0.69/v0.70 used it | Current route uses 120 seconds | Keep it runtime-only and local; do not read or mutate the game's real food-buff timer. | `local_timed_buff_ttl_seconds=120`, `RUM_DELUSION_TIMED_BUFF_SECONDS=120` |
| False treasure direction messages | v0.69 | Runtime-confirmed | Fake directions are tooltip humor only: no treasure, map marker, reward, inventory, save, or status mutation. | `ptd_v069_msg`, `false_treasure_directions`, `false_treasure_sideways_excuse` |
| Rum surface guard | v0.70 | Runtime-confirmed | Ordinary Rum Bottle item tooltip must stay negative; active long-effect/status tooltip is the allowed surface. | `ptd_v070_surface`, `required_surface=long-effect-tooltip`, `inventory_item_tooltip_allowed=false` |
| Delayed hover cue | v0.72 | Useful diagnostic, not complete fix | Focus timing helped some cases but did not fully solve logged-success/visible-failure. | `ptd_v072_cue`, `delayed-paint armed`, `delayed-paint firing` |
| Broad-paint diagnostic | v0.73 | Runtime-confirmed diagnostic | Keep as reliability proof, then tune down. Do not treat broad coverage as final release default yet. | `ptd_v073_broad`, `MAX_TOOLTIP_ROOTS=3`, `MAX_DISPLAY_PAINTS=3`, `DISPLAY_PAINT_RETRY_MS=0,75,150,300,600` |
| Visible-paint narrowing | v0.74 `ptd_v074_tune` | Runtime-confirmed mixed result | Two roots/two display paints stayed stable and visible on toolbelt Piastre, with no noticeable lag. Inventory Piastre still logged successful paint without visible confirmation. Next fix should isolate inventory tooltip surface selection/focus, not add triggers or revive unsafe paths. | `ptd_v074_tune`, `MAX_TOOLTIP_ROOTS=2`, `MAX_DISPLAY_PAINTS=2`, `DISPLAY_PAINT_RETRY_MS=0,150,300,600`, `screenshot_toolbelt_visible`, `screenshot_visible_missed` |
| Stale tooltip root guard | v0.75.1 `ptd_v075_surface_guard` | Runtime-confirmed mixed proof | The helper-scope hotfix worked and both toolbelt and inventory Piastre eventually had screenshot-visible markers after repeated cues. First-attempt visibility is still unreliable, normal logs show stale-root counts but not detailed `root_id`/`surface_hint`, and scans still reached `689` to `816` TextBlocks. Next work should improve normal root evidence and scan cost before adding triggers or flavor. | `ptd_v075_surface_guard`, `skipped_already_painted_roots`, `display_paints=1`, `display_paints=2`, `screenshot_toolbelt_visible`, `screenshot_inventory_visible`, `screenshot_visible_missed` |
| Manual `ptd effects` status scan | v0.55/v0.56 gameplay-impact note | Manual/test-only | It can visibly stall UI for about two seconds. Do not make it an automatic gameplay trigger. | `ptd effects`, `effects_mode=shallow-safe`, `gameplay-impact` |
| Slot badge/icon count paint | v0.51 crash | Retired unsafe path | Keep slot badge painting disabled. Tooltip paint only unless a separate throwaway-save lab plan approves more. | `icon-count-paint`, `ENABLE_ICON_COUNT_PAINT=false`, `slot_badge_piastre` |

## Human Confirmation Gate

Log markers can prove that PTD called a function or found a widget. They cannot prove that Brian saw the tooltip change, that the joke landed, or that the interaction felt acceptable. Any claim about visible paint, readability, player feel, or humor needs Brian's observation recorded beside the log/session evidence.
