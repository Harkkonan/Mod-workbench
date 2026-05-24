# Pirate Treasure Delusion v0.69 False Treasure Directions

Date: 2026-05-23
Status: runtime-confirmed false treasure directions pass.
Evidence labels: `local-confirmed` for installed build, UE4SS/PTD markers, handoff, and sampler results; `project-contributor-input` for Brian's "it worked" playtest report.

## Goal

Prove that the `false_treasure_directions` message module can win TimedBuff
message selection while PTD keeps the v0.67/v0.68 low-clunk tooltip route:
one target tooltip root, one display paint, one `150ms` repaint, no icon badge
paint, no automatic polling, and no inventory/save/status mutation.

## Setup

- Installed build: `v0.69-false-treasure-directions`.
- Session label used in the successful pass: `ptd_v069_msg`.
- Intended v0.69 performance label: `ptd_v069_treasure_msgs`.
- Actual latest capture label: `ptd_v068_feel_window`; the label was legacy,
  but the loaded build and session markers were v0.69.
- Installed UE4SS mods reported by cockpit: `ConsoleEnablerMod`,
  `PirateTreasureDelusion`.
- Runtime hotkeys remained removed.

## Observed Route

1. `ptd session ptd_v069_msg reset` cleared Conquistador, Rum, and local buff
   evidence.
2. Hovering Piastre before Rum and running `ptd piastre` blocked with
   `reason=trigger-not-observed`, `display_paints=0`, and `icon_paints=0`.
3. `ptd drunk` observed the visible Rum Bottle long-effect tooltip and refreshed
   the PTD-local `Rum Delusion` buff for `120` seconds.
4. `ptd buff` showed `remaining_seconds=117`.
5. `ptd triggers` showed `paint_gate allowed=true`,
   `reason=rum-delusion-buff-active`, and `source=local_timed_buff`.
6. Hovering Piastre and running `ptd piastre` painted one visible tooltip amount
   widget from the `false_treasure_directions` TimedBuff pool, then disarmed.
7. `ptd handoff` ran while the buff was still active and recorded
   `last_result=item=piastre_target=1_roots=1_display_paints=1_icon_paints=0`.

## Key Markers

```text
local-timed-buff refreshed name=Rum_Delusion source=rum_long_effect started_at=23:34:09 expires_at=23:36:09 remaining_seconds=120 ttl_seconds=120
console-local-timed-buff local_timed_buff name=Rum_Delusion state=active source=rum_long_effect age_seconds=3 remaining_seconds=117 ttl_seconds=120
paint-gate allowed action=tooltip-paint state=allowed reason=rum-delusion-buff-active source=local_timed_buff target=piastre
currency-lore timed-buff-message pool=TimedBuff:false_treasure_directions:1.0.0|rum_delusion_default:1.1.0|drowned_merchant_default:1.0.0 id=false_treasure_sideways_excuse buff_state=active buff_name=Rum_Delusion remaining_seconds=107
display-paint 01 result=ok method=SetText item=piastre name=txt_Amount new=1,004 - At the bottom, dig sideways into a better excuse.
display-paint complete painted=1
icon-count-paint skipped reason=disabled
treasure-hunt disarmed reason=painted target=piastre successes=1
display-repaint complete delay_ms=150 count=1
console-handoff session=ptd_v069_msg last_action=tooltip-paint last_result=item=piastre_target=1_roots=1_display_paints=1_icon_paints=0 paint_gate=allowed
```

No PTD Lua errors, fatal markers, or crash markers were found in the
`23:33`-`23:35` test window.

## Performance

Performance capture file, local-only and ignored:

`scratch/ptd-perf/20260523_233306_ptd_v068_feel_window_process-samples.csv`

Summary:

- Samples: `100`.
- Capture window: `23:33:06` to `23:35:44`.
- Windows responding samples: `100/100`.
- Game process CPU average: about `45%`.
- Game process CPU peak: about `56%`.
- Total system CPU peak: `100%`.
- Working set decreased from about `4778 MB` to about `4728 MB`; max observed
  was about `4807 MB`.
- Private memory decreased from about `14246 MB` to about `14209 MB`.
- Thread count stayed between `179` and `180`.

Around `ptd drunk` at `23:34:09` and the successful Piastre paint/handoff window
at `23:34:22` to `23:34:32`, process CPU stayed inside the captured game range
and Windows never reported the game as not responding.

## Result

The v0.69 false treasure directions route passed. The new message module won
TimedBuff selection, the visible Piastre tooltip displayed a false treasure
direction, and the route stayed display-only with one target root, one paint,
one repaint, `icon_paints=0`, and stop-after-first disarm.

## Design Consequence

The false treasure message-pack direction is viable. Keep it as tooltip-only
humor inside the runtime-only Rum Delusion window, then tune message variety and
readability before returning to direct equipment detection. The current module
still does not create real treasure, dig spots, map markers, rewards,
inventory changes, save changes, or a real Windrose status effect.
