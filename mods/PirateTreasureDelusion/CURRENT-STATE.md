# Pirate Treasure Delusion Current State

Last updated: 2026-05-25
Evidence label: local-confirmed for linked session summaries; project-contributor-input for Brian's visual/player-feel notes.

## Current Truth

- Current build: `v0.75.1-stale-root-surface-guard-hotfix`
- Current route: start the host/server-first feasibility track before expanding live UE4SS tooltip painting. Keep v0.75.1 as the current client-side lab/scout proof and pause v0.76 live-paint tuning unless it is needed as comparison evidence.
- Release state: `scout`
- Evidence confidence: `linked`
- Human confirmation required: yes
- Human proof type: visual-tooltip, player-feel, humor-readability
- Install guidance: use the Workbench Mods page. Local versioned admin installers
  such as `Install-PirateTreasureDelusion-v0.51-Admin.ps1` are historical
  helpers, not current test guidance; the local version-neutral helper copies
  the whole staged UE4SS folder if a manual install helper is needed.

PTD is a display-only UE4SS Lua scout. It changes live Piastre and Guinea tooltip text during bounded manual test windows. It must not change real inventory counts, item data, prices, saves, rewards, map markers, status effects, or toolbar slots.

## Host-Only Feasibility Track

Brian chose the host-only route first. The first target is vanilla Rum/status UI text, not coin tooltip text, because Rum already exposes a real visible long-effect/status surface after drinking and PTD has locally proven that surface can be distinguished from the ordinary Rum inventory item tooltip.

Current host-only research answer:

- `local-confirmed`: Rum exposes a visible active long-effect/status tooltip after drinking.
- `community-claim`: WindrosePlus identifies `Food_RumBottle`, `CT_Food_GE_Values`, `Potion_RumBottle_Duration`, and `Potion_RumBottle_MaxHealth` as Rum food-tuning leads, and identifies `CT_Consumable_GE_Values` as a consumable tuning lead.
- `local-confirmed`: the simple local FModel export searched so far does not expose `CT_Food_GE_Values` or `CT_Consumable_GE_Values` cleanly.
- `local-confirmed`: local asset-library evidence links the active long-effect/status surface to `WBP_LongEffectEntity`, `ST_LongEffectEntity_Data`, and `WBP_Tooltip_Item`.
- `unverified`: exact Rum/status display text ownership, pak editability, and host-to-client visibility are not proven.

Source-only proof spec: `mods/PirateTreasureDelusion/source/host-only/rum-status-text-proof-v001.json`

Research note: `mods/PirateTreasureDelusion/notes/host-only-route-research-2026-05-25.md`

Proof marker: `PTD_HOST_PROOF_RUM_TEXT`

Do not call PTD host-only viable until a solo package proof and later a two-client host-only proof succeed. No live widget painting, hotkeys, inventory writes, save edits, status-duration changes, stat changes, or currency mutation belong in the host-only proof.

## Latest Confirmed Behavior

- v0.70 runtime-confirmed the Rum surface guard: the ordinary Rum Bottle inventory item tooltip did not start Rum Delusion, while the active Rum Bottle long-effect/status tooltip did.
- v0.70 visibly confirmed active Piastre false-treasure tooltip paint in game with one target tooltip root, one display paint, one `150ms` repaint, and `icon_paints=0`.
- v0.72 moved the hover timing back inside Windrose focus, but the visible inventory-tooltip paint remained unreliable even when logs reported successful `SetText`/repaint markers.
- v0.73 runtime-confirmed the broad-paint diagnostic: delayed Piastre paint worked with `target=3`, `roots=3`, `display_paints=3`, and `icon_paints=0`, with no noticeable lag reported by Brian aside from a possible tiny watched-for stutter.
- v0.74 runtime-confirmed the narrowed two-root/two-paint route as stable and display-only. Blocked/no-Rum Piastre stayed blocked, ordinary Rum Bottle inventory tooltip stayed negative, active Rum Bottle long-effect/status tooltip started the PTD-local Rum Delusion buff, toolbelt Piastre visibly painted with `screenshot_toolbelt_visible`, and inventory Piastre logged `target=2`, `roots=2`, `display_paints=2`, `icon_paints=0` but Brian did not see the inventory tooltip change and marked `screenshot_visible_missed`.
- v0.74 performance evidence found `173` process samples, `0` not-responding samples, stable thread count, no memory growth pattern during the paint windows, and Brian reported no noticeable lag, freeze, delay, or clunk.
- v0.75.1 hotfixed the v0.75 test blocker where the delayed paint loop could call `collect_text_values` before the helper was in local scope. Runtime session `ptd_v075_surface_guard` confirmed the nil-call error was gone, blocked/no-Rum stayed blocked, ordinary Rum inventory tooltip stayed negative, active Rum long-effect/status tooltip started the local buff, both toolbelt and inventory Piastre eventually had screenshot-visible markers after repeated cues, and `icon_paints=0` with no inventory/save/status mutation held.
- v0.75.1 remains a mixed proof: first-attempt visibility was unreliable on both surfaces, repeated cues were needed, normal logs showed stale-root counts but not detailed `root_id`/`surface_hint` lines, and the UI scout still scanned roughly `689` to `816` TextBlocks with some `stopped_early=false` passes. The paired perf capture had `196` samples, `0` not-responding samples, no hard hang, and Brian reported brief obvious stutter around the delayed cue window.

## Current Problem

For the client-side lab route, the current problem is no longer "we do not know how to paint coin tooltips." Earlier PTD versions painted Guinea and Piastre repeatedly, and v0.75.1 can eventually paint both toolbelt and inventory Piastre. The client-side problem is first-attempt visible reliability and scan cost: PTD can log successful paint while Brian does not always see it, and the current scout can still scan hundreds of TextBlocks before it decides what to paint.

For the host-only release-direction route, the current problem is different: we have not proven the exact Rum/status display-text owner, pak editability, or host-to-client visibility.

Do not respond to this by inventing a new trigger, reviving direct equipment walking, adding hotkeys, or touching inventory data. Use the known-working paths first, then tune the smallest visible paint coverage that preserves the v0.70 Rum surface guard and display-only safety.

## Next Test

Recommended next route:

1. Prove the host-only vanilla UI feasibility path before expanding live UE4SS tooltip painting.
2. Identify the exact Rum long-effect/status display-text owner: data table, localization row, widget data field, or other asset path.
3. Confirm package provenance and the proper tool route. `retoc`/`repak` were not available locally during the 2026-05-25 check.
4. Build a tiny display-text-only proof package with marker `PTD_HOST_PROOF_RUM_TEXT`.
5. Run solo proof first: install only the proof package, drink Rum, and check Inventory status buffs plus Character Status/effects.
6. Run multiplayer proof later: host has the proof package, joining client has no PTD/client proof files, and the client checks whether the marker appears.
7. Keep v0.75.1/v0.76 client-side tooltip work only as lab comparison while this route is being proven.

Expected invariant markers: `required_surface=long-effect-tooltip`, `inventory_item_tooltip_allowed=false`, `local_timed_buff_ttl_seconds=120`, `false_treasure_directions`, `icon_paints=0`, `stale_root_surface_guard=true`, `skip_already_painted_tooltip_roots=true`, no inventory/save/status mutation, and no real treasure/reward/map marker.

Raw screenshots are local-only evidence. Track only the screenshot label, tested
surface, and visible/not-visible conclusion in summaries or notes.

## Known Working Path First

Before changing tooltip paint, trigger gates, Rum timing, message pools, or PTD command flow, read:

- `mods/PirateTreasureDelusion/notes/known-working-paths.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.75.1_stale_root_surface_guard_hotfix_runtime/summary.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.74_visible_paint_narrowing/summary.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.73_broad_paint_diagnostic/summary.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.70_rum_surface_guard/summary.md`
- `mods/PirateTreasureDelusion/sessions/2026-05-23_PirateTreasureDelusion_v0.67_low_clunk_tooltip_paint/summary.md`

## Retired Or Banned Paths

- Direct `R5PlayerEquipment` helmet identity walk is retired after the v0.57 crash. `ptd helm` should only log `disabled-after-crash`.
- Slot/icon/toolbelt badge paint is retired after the v0.51 crash. Keep `ENABLE_ICON_COUNT_PAINT=false`.
- Broad automatic status/effects scanning is not a normal gameplay trigger. `ptd effects` stays manual/test-only because it visibly stalled the UI in earlier testing.
- Runtime hotkeys are removed for PTD testing builds. Use only `ptd` console/dashboard commands.
- Logs alone cannot prove visible UI paint. If the question is whether Brian can see the tooltip change, Brian's visual confirmation is required.
