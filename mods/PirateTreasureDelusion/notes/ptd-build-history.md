# PTD Build History Notes

Last updated: 2026-05-24

Purpose: keep the older PTD build story findable without making the README carry every experiment as active instructions.

For the exact long-form record, use `mods/PirateTreasureDelusion/CHANGELOG.md`, the tracked session summaries, and `mods/PirateTreasureDelusion/notes/gameplay-impact-investigation-2026-05-20.md`. This note is the compact history map.

## Route History

| Era | What changed | Current lesson |
| --- | --- | --- |
| v0.47-v0.50 | Dashboard/console command surface and focused Guinea/Piastre tooltip paint became usable. | Tooltip paint is a known working path. The current issue is reliability under newer UI caps/focus, not total ignorance of tooltip painting. |
| v0.51 | Slot badge/icon-count paint crashed after `icon-count-paint armed`. | Keep slot badge paint disabled; PTD's safe surface is live tooltip text. |
| v0.53 | CurrencyLoreTooltipFramework moved messages into settings/theme packs. | Prefer theme/message data over hard-coded lore strings. |
| v0.55-v0.56.1 | Conquistador status/effects gate and stop-after-first focused watches were proven. | The status/effects signal is useful but not direct single-helmet identity proof. Normal watches should stop after first paint. |
| v0.57-v0.57.1 | Direct `R5PlayerEquipment` helmet identity walk crashed and was disabled. | Do not revive live equipment property walking casually. Use static/UI/save evidence first. |
| v0.58 | Connected Whale lore state could feed PTD a display-only line. | Connected mod text is presentation evidence, not economy or reward proof. |
| v0.59-v0.64 | Trigger lifecycle, focused Rum long-effect scout, Rum trigger gate, and TTL expiry were proven. | Rum evidence is runtime-only, resettable, short-lived, and never restored from files or saves. |
| v0.65-v0.66.1 | Rum Delusion became a PTD-local timed buff; message-source proof fixed the TimedBuff pool matcher. | Local buff state and message pool selection are known routes; v0.66.1 also exposed clunky feel. |
| v0.67 | One-root/one-paint/one-repaint low-clunk paint was proven. | Low-clunk route is good, but later evidence suggests it may be too narrow for visible reliability. |
| v0.68-v0.70 | 120-second feel window, false-treasure direction messages, and Rum surface guard were proven. | Ordinary Rum Bottle item tooltip stays negative; active long-effect/status tooltip starts the local window. |
| v0.71-v0.72 | Logs reported successful paint, but Brian did not consistently see visible tooltip changes. Delayed cue moved hover timing back inside Windrose focus. | This is a visible reliability problem, not proof that tooltip paint cannot work. |
| v0.73 | Broad-paint diagnostic restored visible delayed Piastre paint with `roots=3`, `display_paints=3`, and no noticeable lag. | Tune down from v0.73 to the smallest reliable visible-paint coverage. |
| v0.74 | Proved the first narrowing pass as a mixed result: `MAX_TOOLTIP_ROOTS=2`, `MAX_DISPLAY_PAINTS=2`, and `DISPLAY_PAINT_RETRY_MS=0,150,300,600` were stable, low-impact, and visible on toolbelt Piastre, but inventory Piastre still logged paint without visible confirmation. | Keep the v0.74 toolbelt proof and investigate inventory-surface visibility before adding more flavor, connections, or triggers. |
| v0.75 | Prepared a stale-root surface guard: keep v0.74 limits, trace `root_id`/`surface_hint`, and skip candidate tooltip roots whose amount already contains a PTD message. | The next proof should tell us whether the inventory miss is stale/offscreen duplicate roots or a fresh inventory-root visibility problem. |

## Current Story Thread

The story idea remains "The Conquistador's Curse": after the right trigger, money starts talking to the player with absurd false treasure directions. That story is still presentation-only. No persistent curse, quest, cure, item consumption, reward grant, map marker, save write, inventory mutation, or real Windrose status effect belongs in the current route.

## Where To Look First

- Current truth: `mods/PirateTreasureDelusion/CURRENT-STATE.md`
- Regression ledger: `mods/PirateTreasureDelusion/notes/known-working-paths.md`
- Detailed change history: `mods/PirateTreasureDelusion/CHANGELOG.md`
- Latest runtime proof: `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.74_visible_paint_narrowing/summary.md`
- Latest prepared slice: `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.75_stale_root_surface_guard_prepared/summary.md`
- Current baseline proof: `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.73_broad_paint_diagnostic/summary.md`
