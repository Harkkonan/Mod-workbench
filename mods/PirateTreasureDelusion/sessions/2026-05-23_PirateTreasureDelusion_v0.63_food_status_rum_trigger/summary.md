# Pirate Treasure Delusion v0.63 Food-Status Rum Trigger

Date: 2026-05-23

Session label: `ptd_v063_rum_gate`

Result: runtime-confirmed blocked/no-rum gate and allowed/rum display-only
Piastre tooltip paint.

## Purpose

Prove that the v0.63 Rum Bottle route can behave like a food status effect:
runtime-only, manually observed, resettable, TTL-limited, and display-only. The
test needed to show that paint stays blocked without fresh Rum evidence, then
becomes allowed only after `ptd drunk` observes the visible Rum Bottle
long-effect tooltip.

## Commands And Observations

- PTD loaded as `v0.63-food-status-rum-trigger` with `runtime-hotkeys disabled`
  and `food_status_runtime_only=true`.
- `ptd session ptd_v063_rum_gate reset` cleared both Rum and Conquistador
  trigger evidence.
- With no Rum trigger, hovering Piastre and running `ptd piastre` logged
  `blocked-trigger-gate`, `paint_gate=blocked`, `reason=trigger-not-observed`,
  `display_paints=0`, and `icon_paints=0`.
- `ptd drunk` on the visible Rum Bottle long-effect tooltip logged
  `mode=long-effect-focused`, `path_candidates=4`, `text_reads=4`,
  `reports=2`, and `stopped_early=true`.
- The same scout armed `rum_long_effect` with `freshness=fresh`,
  `expires_in=60`, `ttl_seconds=60`, `allow_for_paint=true`,
  `food_status_runtime_only=true`, and `paint_gate=allowed`.
- While the Rum trigger was fresh, hovering Piastre and running `ptd piastre`
  painted the live tooltip with `display_paints=2`, `icon_paints=0`, and
  `last=painted-stop:item=piastre target=2 roots=2 display_paints=2
  icon_paints=0`.
- Final cockpit/handoff kept the Conquistador trigger at `observed=false`,
  `source=reset`, and `freshness=missing`, proving this pass used the Rum
  trigger path rather than the older status/effects route.

## Safety Notes

- No inventory, save, item count, toolbar, recipe, price, or currency value
  mutation was requested or observed.
- The icon-count painter stayed disabled: `icon_paints=0`.
- `ptd helm` stayed disabled-after-crash and was not part of this trigger
  proof.
- `ptd effects` was not needed for the successful Rum route and remains
  manual/test-only because earlier evidence showed it can visibly stall the UI.
- The copied handoff did not show a PTD Lua crash or fatal marker in the v0.63
  test window. Some copied handoff maintenance warnings are about dashboard
  profile coverage, not this runtime paint pass.

## Decision

Promote PTD v0.63 from candidate to runtime-confirmed for the drinking route.
The mod now has a proven way for using Rum Bottle to make Piastre tooltip lore
appear without persistent curse state or inventory changes.

The next useful proof is narrower: let the Rum trigger age past 60 seconds,
confirm `ptd triggers` reports it stale/expired with `expires_in=0`, then
confirm a new `ptd piastre` blocks until `ptd drunk` observes Rum again.
