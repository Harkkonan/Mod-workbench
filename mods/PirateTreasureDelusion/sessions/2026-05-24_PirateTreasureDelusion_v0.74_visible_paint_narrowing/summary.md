# Pirate Treasure Delusion v0.74 Visible-Paint Narrowing

Date: 2026-05-24
Session label: `ptd_v074_tune`
Build: `v0.74-visible-paint-narrowing`
Performance label: `ptd_v074_paint_tuning`
Evidence labels: `local-confirmed` for UE4SS/PTD markers and perf capture; `project-contributor-input` for Brian's visual, screenshot, and player-feel notes.

## Result

Mixed runtime proof.

v0.74 preserved the safety and trigger route, and the narrowed paint settings
worked visibly on toolbelt Piastre. Inventory Piastre still logged successful
paint calls without visible confirmation.

This means the next PTD problem is not triggers, Rum detection, performance, or
basic tooltip painting. The next problem is inventory-surface visibility.

## Player Report

Brian reported:

- Windrose was restarted after install.
- Cockpit showed `v0.74-visible-paint-narrowing`.
- Session was `ptd_v074_tune`.
- Perf capture ran with label `ptd_v074_paint_tuning`.
- Blocked/no-Rum Piastre stayed blocked.
- Ordinary inventory Rum Bottle tooltip did not start Rum Delusion.
- Active Rum status/effect tooltip did start Rum Delusion.
- Toolbelt and inventory Piastre were both tested.
- Piastre tooltip visibility was unreliable overall.
- Toolbelt Piastre visibly changed and was marked
  `ptd mark screenshot_toolbelt_visible`.
- Inventory Piastre did not visibly change; Brian forgot
  `ptd mark screenshot_inventory_visible` before the second inventory attempt
  and then marked `ptd mark screenshot_visible_missed`.
- No noticeable lag, freeze, delay, clunk, crash, error, inventory/count/status,
  or save behavior change was observed.

## Runtime Evidence

Startup markers confirm:

- `loaded v0.74-visible-paint-narrowing`
- `hotkeys=removed`
- `visible_paint_tuning=true`
- `narrowed_from_v073=true`
- `max_tooltip_roots=2`
- `max_display_paints=2`
- `display_paint_retry_ms=0,150,300,600`
- `icon_count_paint=false`

The session reset marker confirmed volatile state was cleared:

```text
console-event kind=session session=ptd_v074_tune ... local_timed_buff_reset=true ... trigger_reset=true
```

The blocked/no-Rum Piastre attempt stayed blocked:

```text
paint-gate blocked ... reason=trigger-not-observed ...
display-paint skipped reason=trigger-gate-blocked
console-event kind=treasure-hunt ... result=blocked-trigger-gate
```

The ordinary Rum Bottle inventory tooltip guard stayed negative:

```text
drunk-status-scout complete reports=0 rows=0 candidate=not-found rum_long_effect=not-found ... local_timed_buff=missing ... paint_gate=blocked
```

The active Rum Bottle long-effect/status tooltip was accepted:

```text
drunk-status-candidate source=long-effect-tooltip observed=true ... gated_for_paint=local_timed_buff_only
local-timed-buff refreshed name=Rum_Delusion ... remaining_seconds=120 ttl_seconds=120
drunk-status-scout complete reports=2 rows=0 candidate=observed rum_long_effect=observed ... path_candidates=4 text_reads=4 stopped_early=true
```

The first delayed Piastre paint fired after the cue, painted two tooltip amount
widgets, and was visibly confirmed on toolbelt Piastre:

```text
delayed-paint armed target=piastre delay_seconds=5 paint_gate=allowed source=local_timed_buff
delayed-paint firing target=piastre delay_seconds=5
display-paint armed reason=target-text target=2 roots=2
display-paint complete painted=2
display-repaint complete delay_ms=150 count=2
display-repaint complete delay_ms=300 count=2
display-repaint complete delay_ms=600 count=2
console-mark session=ptd_v074_tune label=screenshot_toolbelt_visible
```

The second delayed Piastre paint also logged successful paint against two
tooltip roots, but Brian did not see the inventory tooltip change:

```text
delayed-paint armed target=piastre delay_seconds=5 paint_gate=allowed source=local_timed_buff
delayed-paint firing target=piastre delay_seconds=5
display-paint armed reason=target-text target=2 roots=2
display-paint complete painted=2
display-repaint complete delay_ms=150 count=2
display-repaint complete delay_ms=300 count=2
display-repaint complete delay_ms=600 count=2
console-mark session=ptd_v074_tune label=screenshot_visible_missed
```

The handoff confirmed the final state:

```text
console-handoff session=ptd_v074_tune ... last_action=tooltip-paint last_result=item=piastre_target=2_roots=2_display_paints=2_icon_paints=0 paint_gate=allowed last_mark=screenshot_visible_missed
```

## Performance Evidence

Perf capture file:

`scratch/ptd-perf/20260524_135126_ptd_v074_paint_tuning_process-samples.csv`

Raw perf files are ignored local evidence and are not committed.

Summary:

- Samples: `173`
- Process found for all samples.
- Not responding samples: `0`
- Windrose CPU average: about `48.57%`
- Windrose CPU max: about `76.96%`
- System CPU average: about `71.68%`
- System CPU reached `100%` during the broader test window, but paint-window
  samples stayed responsive.
- Working set moved from about `5107 MB` at capture start to about `4144 MB` at
  capture end.
- Thread count stayed between `176` and `178`.
- Around the second delayed paint (`13:53:34` to `13:53:45`), responding stayed
  `True`, Windrose CPU ranged about `32.62%` to `57.20%`, and working set stayed
  near `4986-4999 MB`.

Brian reported no noticeable lag, freeze, delay, or clunk.

## Interpretation

v0.74 is a stable and useful narrowing step, but not a complete visible
reliability fix.

Use v0.74 as proof that:

- two roots/two display paints can be visible on toolbelt Piastre;
- the Rum surface guard still works;
- screenshot markers are useful;
- the path remains display-only and low-impact;
- the inventory miss is a surface/visibility issue, not proof that the paint
  route is broken.

Do not respond by adding new triggers, reviving hotkeys, touching inventory
data, reviving icon-count paint, or using direct equipment property walks.

## Next Direction

The next slice should isolate inventory-surface visibility:

- determine whether PTD is painting a stale/offscreen tooltip root, duplicated
  tooltip root, or the wrong visible root when inventory Piastre is hovered;
- keep the v0.74 toolbelt route as the working control;
- compare against the v0.73 broad diagnostic only as a baseline;
- preserve all safety gates and the local-only screenshot evidence model.
