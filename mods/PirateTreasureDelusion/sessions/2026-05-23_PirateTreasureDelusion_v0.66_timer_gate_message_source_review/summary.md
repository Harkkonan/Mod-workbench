# Pirate Treasure Delusion v0.66 Timer Gate And Message Source Review

Date: 2026-05-23
Status: timer/gate proof passed; TimedBuff message-source proof failed; v0.66.1 fix prepared.
Evidence label: local-confirmed for the reviewed log markers.

## Scope

This review covers the copied `ptd_v066_msg` gameplay pass. The goal was to
prove the v0.66 90-second PTD-local `Rum Delusion` buff window, the
stop-after-first tooltip paint behavior, expired-buff blocking, and the intended
`rum_delusion_default` TimedBuff message source.

## Result

The timer/gate behavior worked:

- `ptd session ptd_v066_msg reset` cleared Conquistador, Rum, and local buff
  evidence.
- The first Piastre attempt blocked with `reason=trigger-not-observed`,
  `display-paint skipped`, and `icon-count-paint skipped`.
- `ptd drunk` observed the Rum Bottle long-effect tooltip with
  `path_candidates=4`, `text_reads=4`, `reports=2`, and `stopped_early=true`.
- The local `Rum Delusion` buff refreshed for 90 seconds with
  `source=rum_long_effect`.
- While active, the Piastre tooltip watch painted once with `display_paints=1`,
  kept `icon_paints=0`, and disarmed with `reason=painted`.
- After expiry, `ptd buff` / `ptd triggers` showed the local timed buff expired
  and the gate blocked with `reason=rum-delusion-buff-expired`.

The message-source proof did not pass. The handoff reported the last selected
lore as:

```text
pool=AmountTier:rum_delusion_default:1.0.0|drowned_merchant_default:1.0.0
id=drowned_merchant_default_wealthy_3
```

That means the displayed line came from fallback amount-tier lore, not from the
intended `rum_delusion_default` TimedBuff pool.

## Cause

Code review found the mismatch in message normalization. Non-tier pool names
such as `rumDelusion` were being canonicalized as amount-tier names and then
stored as default `amountTiers`. Because real context tiers are values such as
`wealthy`, the TimedBuff messages could not match the active tooltip context.

## Fix Prepared

v0.66.1 changes default amount-tier inference so only known amount-tier pool
names (`zero`, `low`, `modest`, `comfortable`, `wealthy`, and `absurd`) add
default `amountTiers`. The next test should use session `ptd_v0661_msg` and
perf label `ptd_v0661_msg_pool`.

Expected v0.66.1 proof:

- blocked/no-buff Piastre still blocks;
- `ptd drunk` still starts the 90-second local buff from visible Rum Bottle
  long-effect tooltip evidence;
- active Piastre paint still stops after the first tooltip paint;
- the log includes `currency-lore timed-buff-message` from
  `rum_delusion_default`;
- expired-buff paint still blocks.

## Performance Notes

The paired sampler file was
`scratch/ptd-perf/20260523_111933_ptd_v066_timed_buff_tuning_process-samples.csv`.
It captured the Windrose process throughout the pass with no Windows
not-responding samples. No player-felt lag note was provided with this copied
analysis.
