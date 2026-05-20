# PTD Gameplay-Impact Investigation

Date: 2026-05-20

Status: current investigation note.

## Why This Note Exists

Players will often keep Piastre in a toolbelt slot because toolbar items do not
auto-transfer like ordinary container items. That means PTD should treat the
toolbelt as the normal currency display surface, not as a special edge case.

The safety target is bigger than "no crash." PTD should also avoid making
inventory use feel worse, especially on a machine where Windrose can already
push CPU near 95-100%.

## Investigation Standard

- PTD must stay tooltip-only and display-only for this route.
- The toolbelt is a display surface only.
- PTD must not move, merge, split, transfer, count-edit, badge-edit, or rewrite
  Piastre in the toolbar.
- The retired slot badge painter remains disabled.
- Any normal player-facing watch should become shorter and narrower after proof,
  ideally stopping after the first successful tooltip paint.

## Evidence To Collect

Pair three evidence types:

- PTD/UE4SS log markers such as `paint-gate`, `treasure-hunt`,
  `target-tooltip-root`, `display-paint`, `icon-count-paint skipped`, and
  `no_inventory_writes=true`.
- Read-only Windows process samples from
  `scripts/Start-PTDPerfCapture.ps1`, written to ignored
  `scratch/ptd-perf/` CSV files. These include Windrose process CPU/memory,
  total system CPU, available memory, thread count, and handle count.
- Player feel notes: menu responsiveness, tooltip delay, drag/split feel,
  stutter, CPU pegging, memory growth, and time/weather catch-up after long UI
  holds.

When the player reports a bad-feeling moment, compare the approximate clock time
to both PTD log markers and the CPU/memory sample row for that moment.

## First Test Shape

1. Baseline with Piastre visible in the toolbelt, no PTD paint command.
2. Blocked gate with no Conquistador trigger observed.
3. Allowed gate with Conquistador observed and Piastre hovered in the toolbelt.
4. Later, a separate inactive-PTD drag/split/container-transfer stress pass.

Do not run an active-paint drag/split stress test until the baseline and
ordinary tooltip passes are reviewed.
