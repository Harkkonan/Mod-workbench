# Pirate Treasure Delusion v0.64 TTL Proof

Date: 2026-05-23

Session label: `ptd_v064_ttl`

Runtime build: `v0.63-food-status-rum-trigger`

Result: runtime-confirmed Rum trigger expiry and stale-gate blocking.

## Purpose

Prove that the Rum Bottle trigger behaves like a short-lived food-status-style
PTD state: it can be refreshed by a bounded Rum observation, it expires after
the 60-second TTL, and expired Rum evidence blocks coin tooltip paint until Rum
is observed again.

## Timeline

- `09:13:57`: `ptd cockpit` showed a clean startup/default state with
  `rum_long_effect freshness=missing` and paint gate blocked.
- `09:14:08`: `ptd session ptd_v064_ttl reset` cleared Rum and Conquistador
  evidence.
- `09:14:30`: first `ptd drunk` observed the visible Rum Bottle long-effect
  tooltip and armed the Rum gate with `expires_in=60`.
- `09:14:42`: `ptd triggers` showed the first Rum observation fresh at
  `age_seconds=12`, `expires_in=48`, and paint gate allowed from
  `source=rum_long_effect`.
- `09:15:15`: second `ptd drunk` ran before the wait and refreshed the Rum
  evidence. This became the timer used for the final proof.
- `09:15:32`: `ptd triggers` showed the refreshed Rum observation fresh at
  `age_seconds=17`, `expires_in=43`.
- `09:16:13`: `ptd triggers` showed the Rum observation still fresh at
  `age_seconds=58`, `expires_in=2`.
- `09:16:31`: `ptd triggers` showed the Rum observation stale at
  `age_seconds=76`, `expires_in=0`, and paint gate blocked with
  `reason=rum-long-effect-stale`.
- `09:16:58`: hovering Piastre and running `ptd piastre` logged
  `blocked-trigger-gate`, `reason=rum-long-effect-stale`, and
  `display-paint skipped reason=trigger-gate-blocked`.
- `09:17:07`: final `ptd handoff` preserved `age_seconds=112`, `expires_in=0`,
  `paint_gate=blocked`, `display_paints=0`, `icon_paints=0`, and
  Conquistador trigger evidence still reset/missing.

## Notes

Brian intentionally noted that he used subjective time at first and ran
`ptd drunk` a second time. That did not invalidate the proof; it simply reset
the timer. The valid TTL proof is measured from the second Rum observation at
`09:15:15`.

## Safety

- No inventory, save, item count, toolbar, recipe, price, or currency mutation
  was requested or observed.
- `ptd effects` was not used during the TTL wait, so the older Conquistador
  status/effects route did not refresh the paint gate.
- `ptd helm` stayed disabled-after-crash and was not part of the proof.
- No PTD Lua crash or fatal marker was observed in the copied test window.

## Decision

v0.64 proves the current Rum route has the needed timer boundary for a future
buff-like design: fresh Rum evidence allows coin messages, expired Rum evidence
blocks them, and another bounded Rum observation can start a new window.

The next slice should be v0.65: promote this raw `rum_long_effect` evidence into
a named PTD-local timed buff with clear timer fields and CPU/memory monitoring
during tests. Do not mutate a real Windrose status effect yet.
