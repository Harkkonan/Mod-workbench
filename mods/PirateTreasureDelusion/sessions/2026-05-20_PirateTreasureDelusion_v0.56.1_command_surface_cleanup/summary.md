# Pirate Treasure Delusion v0.56.1 Command Surface Cleanup

Date: 2026-05-20

Session label: `default`

Purpose:
Prove the current v0.56.1 smoke path after the command-surface cleanup: the
Conquistador status-effect UI gate should allow a focused Piastre tooltip
watch, the watch should stop after the first successful tooltip paint, and PTD
should remain display-only.

Setup:
- Throwaway character: Dandinn.
- Current trigger route used the proven Conquistador/Bulwark status-effect UI
  signal, not direct helmet-only equipment detection.
- PTD build loaded: `v0.56.1-command-surface-cleanup`.
- PTD remained display-only: no save, inventory, item data, stack count, price,
  recipe, toolbar, or slot badge mutation.

Command route observed:

```text
ptd effects
ptd triggers
ptd effects
hover Piastre
ptd piastre
Workbench Logs > Copy + Prepare Analysis
```

Notes:
- The second `ptd effects` command was extra/repeated, but harmless for this
  proof. It does mean the run performed one more shallow status scan than the
  ideal smoke path.
- No custom `ptd session` label was set before the pass, so the log kept the
  default session label.

Runtime evidence:
- PTD loaded as `v0.56.1-command-surface-cleanup`.
- `ptd effects` observed the Conquistador trigger from the status UI:
  `trigger-observed source=status-effect-ui target=conquistador_helmet
  observed=true`.
- `ptd triggers` reported `paint_gate required=true state=allowed allowed=true
  reason=trigger-observed target=conquistador_helmet`.
- `ptd piastre` armed the focused watch with `target=piastre`,
  `stop_after_paint=true`, and `paint_gate=allowed`.
- The live tooltip root was found as `WBP_Tooltip_Item_C` with Piastre as the
  target.
- The display paint succeeded once:
  `display-paint 01 result=ok method=SetText item=piastre ... old=5 ... new=5
  - Enough to jingle, not enough to boast.`
- The watch reported `display_paints=1`, `icon_paints=0`, and
  `no_inventory_writes=true`.
- The icon/slot badge path stayed disabled:
  `icon-count-paint skipped reason=disabled`.
- The watch stopped immediately after the first successful paint:
  `treasure-hunt disarmed reason=painted target=piastre successes=1`.
- The short repaint guard ran only against the same live tooltip text widget at
  75, 150, 300, and 600 ms.
- Player observation matched the design: after moving away and returning to the
  tooltip, the message was gone. That confirms the change was live UI text only,
  not persistent item or inventory state.

Result:
Pass. The v0.56/v0.56.1 stop-after-first-successful-tooltip-paint route is
runtime-confirmed for Piastre with the Conquistador status-effect UI gate
allowed. The test did not show inventory mutation, slot badge paint, or
persistent tooltip state.

Remaining proof gaps:
- The current allowed trigger is still the status-effect UI signal, which may
  require the full Conquistador set in normal gameplay. Helmet-only equipment
  identity detection remains the next design step.
- The ideal smoke path should include an explicit session label next time:
  `ptd session ptd_toolbelt_v056_stop_after_paint`.
- `ptd effects` should stay manual/test-only because previous performance
  evidence showed it can visibly stall the UI.
