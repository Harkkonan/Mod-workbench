# Pirate Treasure Delusion v0.67 Low-Clunk Tooltip Paint

Date: 2026-05-23
Status: runtime-confirmed low-clunk pass.
Evidence labels: `local-confirmed` for installed build, UE4SS/PTD markers, and sampler results; `project-contributor-input` for Brian's player-feel note.

## Goal

Prove that the v0.67 tooltip-paint tuning keeps the v0.66.1 Rum Delusion message
route while reducing the clunky feel reported in the v0.66.1 pass.

## Setup

- Installed build: `v0.67-low-clunk-tooltip-paint`.
- Session label: `ptd_v067_clunk`.
- Performance label: `ptd_v067_low_clunk`.
- Installed UE4SS mods reported by cockpit: `ConsoleEnablerMod`,
  `PirateTreasureDelusion`.
- Runtime hotkeys remained removed.

## Observed Route

1. `ptd session ptd_v067_clunk reset` cleared Conquistador, Rum, and local buff
   evidence.
2. Hovering Piastre with no Rum buff and running `ptd piastre` blocked with
   `blocked-trigger-gate`, `reason=trigger-not-observed`, zero display paints,
   and zero icon paints.
3. After Rum Bottle use, `ptd drunk` observed the visible long-effect tooltip
   with `path_candidates=4`, `text_reads=4`, `reports=2`, and
   `stopped_early=true`.
4. PTD refreshed `local_timed_buff name=Rum_Delusion` for `90` seconds from
   `source=rum_long_effect`.
5. `ptd triggers` reported `paint_gate allowed=true`,
   `reason=rum-delusion-buff-active`, and `source=local_timed_buff`.
6. Hovering Piastre and running `ptd piastre` painted one visible tooltip
   amount widget, then disarmed.

## Key Markers

```text
ui scout complete matches=1 context=0 target=1 roots=1 scanned=640 stopped_early=true max_roots=1
currency-lore timed-buff-message pool=TimedBuff:rum_delusion_default:1.0.0|drowned_merchant_default:1.0.0 id=rum_delusion_time_remaining buff_state=active buff_name=Rum_Delusion remaining_seconds=75
display-paint complete painted=1
icon-count-paint skipped reason=disabled
treasure-hunt tick result=painted remaining=14 target=piastre successes=1 item=piastre target=1 roots=1 display_paints=1 icon_paints=0
treasure-hunt disarmed reason=painted target=piastre successes=1
display-repaint complete delay_ms=150 count=1
```

No PTD Lua errors, fatal markers, or crash markers were found in the test
window.

## Performance

Performance capture file, local-only and ignored:

`scratch/ptd-perf/20260523_193020_ptd_v067_low_clunk_process-samples.csv`

Summary:

- Samples: `177`.
- Process found: `177/177`.
- Windows responding samples: `177/177`.
- Process CPU average: about `45%`.
- Process CPU peak: about `72%`.
- Total system CPU peak: `100%`.
- Working set decreased by about `690 MB` during the capture.
- Private memory changed by less than `1 MB`.
- Thread count stayed at `174`.

Around the blocked Piastre marker, `ptd drunk`, and active Piastre paint, process
CPU stayed inside the normal captured game range. Brian reported: no noticeable
lag.

## Result

The v0.67 low-clunk route passed. It preserved the runtime-confirmed
`rum_delusion_default` TimedBuff message source, kept the route display-only,
reduced active paint work to one tooltip root plus one 150ms repaint, and did
not produce noticeable player-felt lag in this pass.

## Design Consequence

Keep the v0.67 low-clunk defaults as the normal PTD tooltip-paint route before
adding new detector types. If a future visible tooltip fails to show the message,
test `MAX_TOOLTIP_ROOTS=2` as the next narrow fallback before broadening scans.
