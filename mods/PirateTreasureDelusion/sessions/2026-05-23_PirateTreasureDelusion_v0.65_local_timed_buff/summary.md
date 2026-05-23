# Pirate Treasure Delusion v0.65 Local Timed Buff

Date: 2026-05-23

Session label: `ptd_v065_buff`

Runtime build: `v0.65-local-timed-buff`

Result: runtime-confirmed PTD-local Rum Delusion timed buff, active-buff paint,
expired-buff block, and no noticeable player-felt performance impact.

## Purpose

Prove that visible Rum Bottle long-effect tooltip evidence can start a
runtime-only PTD-local `Rum Delusion` timed buff, allow display-only coin
tooltip lore while active, and block again after expiry without creating or
mutating a real Windrose status effect.

## Timeline

- `10:07:02`: PTD loaded as `v0.65-local-timed-buff` with
  `runtime-hotkeys disabled`, `hotkeys=removed`, `local_timed_buff_enabled=true`,
  and `food_status_runtime_only=true`.
- `10:11:12`: `ptd session ptd_v065_buff reset` cleared Conquistador trigger
  evidence, Rum evidence, and the local timed buff.
- `10:11:39`: hovering Piastre and running `ptd piastre` before Rum evidence
  blocked with `reason=trigger-not-observed`, `display-paint skipped`, and
  `icon-count-paint skipped`.
- `10:12:05`: CPU/memory capture started with label `ptd_v065_timed_buff`.
  This missed the first blocked Piastre command but captured the Rum scout,
  allowed paint, expiry, and handoff windows.
- `10:12:29`: `ptd drunk` observed the visible Rum Bottle long-effect tooltip
  with `path_candidates=7`, `text_reads=7`, `reports=2`, and
  `stopped_early=true`.
- `10:12:29`: PTD refreshed `local_timed_buff name=Rum_Delusion` from
  `source=rum_long_effect`, with `started_at=10:12:29`,
  `expires_at=10:13:29`, `remaining_seconds=60`, and
  `reason=ptd-drunk-rum-long-effect-observed`.
- `10:12:34`: `ptd buff` showed `state=active`, `age_seconds=5`, and
  `remaining_seconds=55`.
- `10:12:38`: `ptd triggers` showed Rum fresh at `age_seconds=9`,
  `expires_in=51`, local timed buff active, and
  `paint_gate state=allowed reason=rum-delusion-buff-active
  source=local_timed_buff`.
- `10:12:48`: hovering Piastre and running `ptd piastre` while the buff was
  active painted live tooltip text only, ended with `display_paints=2`,
  `icon_paints=0`, and disarmed with `reason=painted`.
- `10:16:16`: `ptd buff` showed `state=expired`, `remaining_seconds=0`, and
  `age_seconds=227`.
- `10:16:31`: hovering Piastre and running `ptd piastre` after expiry blocked
  with `reason=rum-delusion-buff-expired` and `display-paint skipped`.
- `10:16:46` to `10:16:48`: `ptd cockpit` and `ptd handoff` preserved the
  expired-buff block, stale Rum evidence, and ready handoff markers.

## Performance Evidence

Raw capture stayed local-only under ignored `scratch/ptd-perf/`:
`20260523_101204_ptd_v065_timed_buff_process-samples.csv`.

Summary:

- Capture ran from `10:12:05` to `10:19:03` and found
  `Windrose-Win64-Shipping` for all `254` samples.
- Windows reported `0` not-responding samples.
- Windrose CPU during the `ptd drunk` tooltip scout window averaged about
  `43%`, close to the capture baseline before `ptd drunk`.
- Windrose CPU during the allowed Piastre paint window averaged about `43%`,
  also close to the surrounding samples.
- Working set did not grow during the pass; it drifted down from about `4.6 GB`
  toward about `4.3 GB`.
- Thread count stayed stable at roughly `175-178`.

Brian's player-feel note, recorded as project-contributor input paired with the
local log and perf capture: no noticeable performance impact was felt during
the v0.65 timed-buff test.

## Safety

- No inventory, save, item count, toolbar, price, recipe, currency, or real
  status-effect mutation was requested or observed.
- `ptd effects` was not used in this pass, so the older Conquistador
  status/effects route did not refresh the gate.
- `ptd helm` stayed disabled-after-crash and was not part of the proof.
- Icon/toolbelt badge painting stayed disabled, with `icon_paints=0`.
- The local buff expired in runtime state and blocked paint after expiry.

## Decision

v0.65 proves the current Rum route works as the intended PTD-local timed buff:
blocked before Rum, allowed while `Rum Delusion` is active, and blocked after
expiry. The player-felt performance result and captured process samples support
continuing this route.

The next PTD slice should keep this route and tune product behavior rather than
adding a risky new detector: refine default timer/refresh expectations, connect
module-specific message packs more deliberately, and keep equipment detection
as a separate static/UI-only investigation. Do not revive the direct live
equipment property walk.
