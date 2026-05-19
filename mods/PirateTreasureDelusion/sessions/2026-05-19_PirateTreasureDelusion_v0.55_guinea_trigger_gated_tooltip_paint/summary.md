# Pirate Treasure Delusion v0.55 Guinea Trigger-Gated Tooltip Paint

Date: 2026-05-19

Session label: `dandinn_v055_gate_allowed_guinea`

Purpose:
Prove that the v0.55 Conquistador trigger gate allows the Guinea tooltip lore
paint path only after the shallow Character Info status scan observes the
Conquistador signal.

Setup:
- Throwaway character: Dandinn.
- Guinea was added with the Character Editor before launch.
- Conquistador's Helmet was equipped.
- PTD build loaded: `v0.55-trigger-gated-tooltip-paint`.
- PTD remained display-only: no save, inventory, item data, stack count, price,
  recipe, or slot badge mutation.

Command route:

```text
ptd stop
ptd ping
ptd now
ptd session dandinn_v055_gate_allowed_guinea
ptd effects
ptd triggers
hover Guinea
ptd guinea
wait for the watch
ptd now
ptd handoff
Workbench Logs > Copy + Prepare Analysis
```

Runtime evidence:
- `ptd ping` returned `pong`, proving the console path was live.
- The initial cockpit showed `paint_gate required=true state=blocked
  allowed=false reason=trigger-not-observed`.
- `ptd effects` captured 16 text reports and 5 status rows from the Character
  Info screen.
- The trigger was observed from the status UI:
  `source=status-effect-ui target=conquistador_helmet observed=true`.
- `ptd triggers` reported `paint_gate required=true state=allowed allowed=true
  reason=trigger-observed target=conquistador_helmet`.
- `ptd guinea` armed a 15-tick watch with `paint_gate=allowed`.
- The Guinea tooltip root was found as `WBP_Tooltip_Item_C`, using
  `txt_ItemName` = `Guinea` and `txt_Amount` as the display paint target.
- All 15 watch ticks reported `target=1`, `roots=1`, `display_paints=1`, and
  `icon_paints=0`.
- The final cockpit/handoff markers reported
  `item=guinea target=1 roots=1 display_paints=1 icon_paints=0`.
- `icon-count-paint skipped reason=disabled` stayed in force.

Result:
Pass. The v0.55 allowed gate path is runtime-confirmed for Guinea after the
Conquistador trigger is observed. The test did not show Lua errors, fatal
errors, unhandled exceptions, or a crash.

Next proof gap:
Run the blocked pass after removing or hiding the Conquistador trigger signal,
then confirm `ptd guinea`, `ptd piastre`, or `ptd paint` reports
`blocked-trigger-gate` without scanning or painting.
