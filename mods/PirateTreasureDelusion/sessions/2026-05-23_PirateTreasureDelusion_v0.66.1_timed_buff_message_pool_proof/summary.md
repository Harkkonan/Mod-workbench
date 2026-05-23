# Pirate Treasure Delusion v0.66.1 Timed-Buff Message Pool Proof

Date: 2026-05-23
Status: message-source proof passed; gameplay feel needs low-clunk tuning.
Evidence labels: `local-confirmed` for log and performance markers; `project-contributor-input` for Brian's player-feel note.

## Scope

This pass tested whether v0.66.1 fixed the v0.66 message-pool bug. The expected
behavior was: blocked Piastre before any Rum evidence, manual Rum Bottle
long-effect observation, active PTD-local `Rum Delusion` buff, Piastre tooltip
paint from the `rum_delusion_default` TimedBuff pool, stop after the first
successful paint, and no inventory/save/status mutation.

## Runtime Result

The proof passed.

- PTD loaded `v0.66.1-timed-buff-message-pool-fix`.
- `ptd session ptd_v0661_msg reset` cleared Conquistador, Rum, and local buff
  evidence.
- The first hovered Piastre attempt blocked with `reason=trigger-not-observed`,
  `display-paint skipped`, and `icon-count-paint skipped`.
- `ptd drunk` observed the Rum Bottle long-effect tooltip with
  `path_candidates=4`, `text_reads=4`, `reports=2`, and `stopped_early=true`.
- The local timed buff refreshed as `name=Rum_Delusion`, `source=rum_long_effect`,
  `ttl_seconds=90`, and `expires_at=12:17:06`.
- `ptd triggers` showed `paint_gate state=allowed`, `reason=rum-delusion-buff-active`,
  and `source=local_timed_buff`.
- The active Piastre paint logged `currency-lore timed-buff-message` with
  `id=rum_delusion_time_remaining`, `buff_state=active`,
  `buff_name=Rum_Delusion`, and `remaining_seconds=76`.
- The visible tooltip text became `1,304 - Rum Delusion has 76 seconds left to lie.`
- The paint stayed display-only: `no_inventory_writes=true`, `display_paints=2`,
  `icon_paints=0`, and `treasure-hunt disarmed reason=painted`.

This proves the intended TimedBuff message source can win while the local Rum
Delusion buff is active. It does not create, mutate, save, or restore a real
Windrose status effect.

## Performance And Feel

Paired sampler:

```text
scratch/ptd-perf/20260523_121346_ptd_v0661_msg_pool_process-samples.csv
```

Sampler summary:

- Captured `127` Windrose process samples from `12:13:46.994` to `12:17:41.899`.
- Found `Windrose-Win64-Shipping` for every sample.
- Windows reported `0` not-responding samples.
- Game CPU averaged about `47%` and peaked at about `72%` across the capture.
- System CPU reached `100%`; during the active Piastre paint window it was also
  sampled at `100%`.
- Working set did not grow during the pass; it started around `6067 MB` and
  ended around `3533 MB`.

Brian's player-feel note: the pass worked, but there was lag that was hard to
track and the interaction felt clunky.

Likely tuning target from the log: the active Piastre paint scanned `1062`
TextBlocks, found two tooltip roots, painted both, then scheduled repeated
repaints through `600ms`. That is bounded and did not crash or leak, but it is a
credible source of short UI clunk on a machine already near CPU saturation.

## Design Consequence

Do not add new trigger types in the next slice. The next PTD step should be a
v0.67 low-clunk tooltip-paint tuning pass:

- keep the proven `ptd drunk` -> `Rum Delusion` -> TimedBuff tooltip route;
- keep stop-after-first-paint, no icon-count paint, no inventory/save mutation,
  and no runtime hotkeys;
- reduce or gate repeated tooltip repaints;
- investigate whether the paint scan can reuse narrower tooltip evidence or
  avoid touching duplicate roots unnecessarily;
- keep performance capture and player-feel notes required for the next pass.
