# Pirate Treasure Delusion v0.73 Broad-Paint Diagnostic

Date: 2026-05-24
Status: runtime-confirmed diagnostic pass.
Evidence labels: `local-confirmed` for Workbench-installed gameplay proof from
session `ptd_v073_broad`; `project-contributor-input` for Brian's player-feel
note.

## Goal

Test whether the v0.67 low-clunk cap of one tooltip root, one display paint,
and one repaint caused the later logged-success/visible-failure behavior.
v0.73 kept the Rum surface guard and delayed hover cue, but temporarily
broadened coin tooltip paint to three roots, three display paints, and repaint
timing at `0/75/150/300/600ms`.

## Runtime Proof

- Build loaded as `v0.73-broad-paint-diagnostic`.
- Session label: `ptd_v073_broad`.
- Runtime config markers showed `broad_paint_diagnostic=true`,
  `max_tooltip_roots=3`, `max_display_paints=3`, and
  `display_paint_retry_ms=0,75,150,300,600`.
- No-buff Piastre remained blocked with
  `display-paint skipped reason=trigger-gate-blocked`,
  `icon-count-paint skipped reason=trigger-gate-blocked`, and
  `result=blocked-trigger-gate`.
- `ptd drunk` observed the active Rum Bottle long-effect/status tooltip and
  started the PTD-local Rum Delusion buff with `ttl_seconds=120`.
- The delayed Piastre cue fired inside Windrose focus and completed with
  `target=3`, `roots=3`, `display_paints=3`, and `icon_paints=0`.
- Copy + Prepare Analysis captured `ptd cockpit` and handoff markers after the
  successful paint.

## Player Feel

Brian reported that the test worked and he did not notice lag. He may have felt
a tiny stutter during painting only because he was watching closely.

## Decision

v0.73 supports the regression theory: broader roots/display paints can restore
visible tooltip paint in the tested route. Keep this as diagnostic evidence, not
the final release default. The next tuning step should narrow from v0.73 toward
the smallest reliable visible-paint limits while preserving the Rum surface
guard, console-only testing, display-only behavior, and no inventory/save/status
mutation.
