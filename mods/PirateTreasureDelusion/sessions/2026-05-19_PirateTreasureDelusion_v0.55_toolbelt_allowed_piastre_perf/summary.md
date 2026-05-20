# Pirate Treasure Delusion v0.55 Toolbelt Piastre Gameplay-Impact Pass

Date: 2026-05-19

Session label: `ptd_toolbelt_allowed_piastre_restart`

Purpose:
Compare the normal Piastre-in-toolbelt route against the previous inventory
baseline while proving the gated Piastre watch can paint the hovered tooltip
without inventory, toolbar, or slot-count mutation.

Setup:
- PTD build loaded: `v0.55-trigger-gated-tooltip-paint`.
- Throwaway character: Dandinn.
- Piastre was visible in the toolbelt/inventory UI.
- CPU/memory capture label: `ptd_toolbelt_allowed_piastre_restart`.
- Raw performance CSV stayed local-only under ignored `scratch/ptd-perf/`.

Command route:

```text
ptd stop
ptd session ptd_toolbelt_allowed_piastre_restart
ptd mark allowed_setup_start
ptd effects
ptd triggers
ptd triggers
ptd effects
ptd triggers
ptd mark piastre_toolbelt_hover_start
ptd piastre
wait for the watch
ptd mark piastre_toolbelt_hover_done
ptd handoff
Workbench Logs > Copy + Prepare Analysis
```

Trigger observations:
- The first `ptd effects` pass completed while the desired trigger was not
  visible to PTD. It reported `effect_reports=2`, `rows=1`, and
  `trigger=not-found`; the only grouped row was Hunger.
- `ptd triggers` then correctly reported `paint_gate ... state=blocked`.
- After the player equipped all five Conquistador pieces and reran
  `ptd effects`, PTD reported `effect_reports=40`, `rows=14`, and
  `trigger=observed`.
- The observed trigger came from the status/effects UI:
  `status=Conquistador:` and
  `description=Increases Damage resistance by 15%`.
- The status/effects rows also included Bulwark rows.

Result:
Pass for the active Piastre/toolbelt tooltip watch. `ptd piastre` armed a
15-tick gated watch, stayed allowed for every tick, and expired normally:

```text
treasure-hunt armed ticks=15 target=piastre interval_ms=1000 paint_gate=allowed
treasure-hunt tick ... successes=15 item=piastre target=3 roots=3 display_paints=3 icon_paints=0
treasure-hunt disarmed reason=expired target=piastre successes=15
```

The final handoff reported:

```text
last_result=item=piastre_target=3_roots=3_display_paints=3_icon_paints=0 paint_gate=allowed
```

Safety evidence:
- `no_inventory_writes=true` appeared during the Piastre display path.
- `icon-count-paint skipped reason=disabled` appeared on every active tick.
- No Lua errors, fatal errors, unhandled exceptions, access violations, or crash
  markers were found in the copied UE4SS log.
- PTD did not report item movement, slot badge writes, count writes, stack
  normalization, merge/top-up, or ship inventory touch.

Performance evidence:
- Active Piastre watch window, 20:29:57-20:30:16:
  - game CPU average/max: `40.23%` / `44.20%`
  - system CPU average/max: `48.83%` / `65.00%`
  - available memory stayed roughly `2.9-3.0 GB`
- Previous inventory-open baseline, 20:03:49-20:04:54:
  - game CPU average/max: `49.57%` / `57.08%`
  - system CPU average/max: `62.64%` / `99.00%`
- This pass did not show an obvious CPU or memory penalty from the active PTD
  watch compared with the earlier inventory baseline.

Player feel evidence:
- The player reported a noticeable UI freeze for about two seconds immediately
  after running `ptd effects`.
- The log supports that timing. The first `ptd effects` scout ran from
  `20:27:01.776` to `20:27:03.759`, about `1.98` seconds. The later
  all-five-piece `ptd effects` scout ran from `20:29:04.743` to `20:29:07.621`,
  about `2.88` seconds.
- The process sampler did not show a matching large sustained CPU spike during
  those windows, so this is likely a UI/main-thread stall from the status/effects
  scout rather than broad system CPU pressure.

Design consequence:
The tooltip paint route is still viable, but the current status-effect trigger
is not the final single-item trigger. In this run the gate did not open from the
early two-piece setup and only became reliable after all five Conquistador
pieces were equipped. Future trigger work should prioritize direct equipment
identity or a custom item/status route instead of treating this status signal as
the final Conquistador helmet behavior. `ptd effects` should remain a manual
test-prep diagnostic, not a normal gameplay-time trigger refresh.
