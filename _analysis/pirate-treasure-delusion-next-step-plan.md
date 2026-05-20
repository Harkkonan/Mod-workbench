# Pirate Treasure Delusion Gameplay-Impact Investigation Plan

Date: 2026-05-20

Current goal: use the now-confirmed v0.56/v0.56.1 stop-after-first-paint route
as the safe baseline while PTD investigates direct helmet-only trigger
detection.

## Current State

PTD v0.56.1 is a display-only UE4SS scout. It keeps the v0.56
stop-after-first-paint behavior, the v0.55 Conquistador status/effects trigger
gate, the old slot badge painter disabled, and no inventory, save, item data,
stack count, price, recipe, or toolbar writes. The focused treasure watch stops
after the first successful tooltip paint by default, and the command surface now
presents the current smoke path before older lab scouts.

The v0.56.1 smoke pass confirmed one successful Piastre tooltip paint followed
by automatic disarm with `reason=painted`. The message disappeared after the
player moved away and returned to the tooltip, matching the live-UI-only design.
The next concern is making the trigger more useful without adding gameplay
cost: direct helmet-only equipment identity should replace the current
status-effect UI gate before this becomes a normal player-facing fantasy.

## Key Investigation Rules

- Treat Piastre in the toolbelt as the normal player case.
- Keep the toolbelt as a display surface only, not a gameplay target.
- Confirm PTD never tries to move, count-edit, badge-edit, auto-transfer, or
  rewrite Piastre in the toolbar.
- Keep the current icon/toolbelt badge painter disabled.
- Prefer hover tooltip paint over any inventory-slot or toolbar-slot paint.
- Use the CPU/memory watcher during gameplay-impact tests so Codex can compare
  your "this felt laggy" notes against process samples and UE4SS/PTD markers.

## CPU And Memory Watcher

Before a gameplay-impact pass, start a read-only sampler from the repo root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_toolbelt_baseline -DurationSeconds 360
```

Use a more specific label for each run, for example:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_toolbelt_allowed_piastre -DurationSeconds 420
```

The sampler records one row per second for the Windrose process when it is
visible to Windows. It writes ignored local files under `scratch/ptd-perf/`:

- process found or missing
- local and UTC timestamps
- CPU percent over the last interval
- total system CPU percent
- cumulative process CPU seconds
- working/private/virtual memory
- available and total physical memory
- thread and handle counts
- process responding state when Windows exposes it

If the game stutters, input feels delayed, tooltips feel sticky, or the CPU
pegs, say the approximate clock time or describe when it happened. Codex can
then line up that moment with the sampler CSV and PTD log markers.

## Test Route

Baseline:

- Open inventory/toolbelt with Piastre visible.
- Hover Piastre without running a PTD paint command.
- Do not move, split, or transfer items during this first baseline.
- Record responsiveness, tooltip delay, stutter, and CPU/memory samples.

Blocked path:

- Remove the Conquistador trigger signal.
- Run `ptd effects`, `ptd triggers`, and the Piastre or Guinea paint command.
- Expected result: `blocked-trigger-gate`, `display_paints=0`,
  `icon_paints=0`, and no meaningful extra CPU/memory pressure.

Allowed path:

- Observe the Conquistador trigger signal.
- Hover Piastre in the toolbelt.
- Run `ptd piastre`.
- Expected result: tooltip text only, no slot badge, no item movement, no count
  changes, and only short bounded CPU spikes if any.

Reviewed result:

- The active Piastre watch did not show an obvious CPU or memory penalty, but
  `ptd effects` caused a visible UI freeze for about two seconds. The copied
  log measured the two effects scouts at about `1.98s` and `2.88s`.
- Treat `ptd effects` as a manual test-prep diagnostic only. Do not make it an
  automatic or normal gameplay-time trigger refresh.

Stress pass later:

- First test drag/split/container transfer behavior while PTD is inactive.
- Only after that decide whether an active-paint stress test is worth doing.

## Direction After Evidence

After the first gameplay-impact pass, the safer PTD direction is:

- prove "stop after first successful paint" as the normal player-facing
  behavior;
- keep repeated paint windows disabled by default;
- keep longer hunts as lab-only diagnostics;
- improve debug wording so status/effect evidence, future direct equipment
  identity evidence, and tooltip paint evidence are not conflated;
- avoid status/effects scans during normal play because `ptd effects` produced a
  noticeable UI stall;
- investigate direct single-item equipment detection separately, without
  scanning during inventory dragging or transfer actions.

Runtime code changes for v0.56 narrowed and shortened active behavior; v0.56.1
cleaned up the commands that guide the test. The latest smoke pass confirmed
one successful paint, automatic disarm, no inventory writes, no slot badge
paint, and live-UI-only tooltip behavior. The next test/design step is direct
helmet-only trigger evidence.
