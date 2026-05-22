# Pirate Treasure Delusion v0.61 Rum Long-Effect Scout

Date: 2026-05-21

Session label: `ptd_v061_rum_long`

Purpose:
Refine the v0.60 drunk/consumable scout so the Rum Bottle long-effect tooltip
surface observed in testing is recorded as an explicit candidate without
allowing paint.

Change:
- PTD now labels visible Rum Bottle long-effect tooltip evidence as
  `rum_long_effect`.
- `ptd drunk` emits `rum-long-effect-candidate` when it sees `Rum Bottle` under
  the long-effect tooltip path.
- The scout still leaves the Conquistador trigger gate untouched and reports
  `gated_for_paint=false`.
- The direct helmet scout remains disabled-after-crash.

Expected route:

```text
ptd ping
ptd cockpit
ptd session ptd_v061_rum_long reset
drink/use Rum Bottle in-game
open the long-effect tooltip/effects surface
ptd drunk
ptd triggers
ptd mark rum_long_effect_seen
or
ptd mark rum_long_effect_missing
ptd cockpit
ptd handoff
Workbench Logs > Copy + Prepare Analysis
```

Pass criteria:
- PTD loads as `v0.61-rum-long-effect-scout`.
- `ptd drunk` completes without crash.
- If the Rum Bottle long-effect tooltip is visible, the log records
  `rum-long-effect-candidate observed=true` and
  `rum_long_effect observed=true`.
- `ptd triggers` still reports paint blocked unless the proven Conquistador
  route was deliberately refreshed separately.
- No `display-paint`, `icon-count-paint`, inventory writes, save writes, item
  movement, or count changes occur from `ptd drunk`.

Stop conditions:
- `ptd drunk` allows paint, changes the Conquistador trigger gate, or starts a
  tooltip watch.
- Windrose crashes.
- The scout stalls badly enough that it should be narrowed before another pass.
- Any log line suggests inventory, save, currency, ownership, transfer, stack,
  or item data mutation.

Result:
Runtime-confirmed on 2026-05-22.

The early `ptd ping` / `ptd cockpit` markers happened before the player switched
characters to get Rum Bottle. That did not invalidate the pass: the named test
started afterward with `ptd session ptd_v061_rum_long reset`, which cleared
volatile trigger evidence before the meaningful scout commands.

Observed evidence:
- PTD loaded `v0.61-rum-long-effect-scout`.
- `ptd drunk` completed without crash and scanned `1149` TextBlocks over about
  `4.8` seconds.
- The long-effect tooltip path exposed Rum Bottle text under
  `WBP_LongEffectsPanel_C`, `WBP_LongEffectEntity_C`, and
  `WBP_Tooltip_Item_C`.
- The scout recorded `drunk_reports=2`, `rows=5`, `candidate=observed`,
  `rum_long_effect=observed`, and `last_seen=13:21:46`.
- The visible evidence included `Rum Bottle|Rum Bottle|Rum Bottle` and the
  Rum Bottle flavor line `Such a Day, rum all out... - Edward Teach`.
- The Character Info status-row candidate stayed missing:
  `drunk-status-candidate source=status-effect-ui observed=false rows=5`.
- The player marked `rum_long_effect_seen`.

Gate and safety evidence:
- The Conquistador trigger stayed reset/missing.
- `paint_gate required=true state=blocked allowed=false
  reason=trigger-not-observed` stayed true for the pass.
- `display_paints=0`, `icon_paints=0`, `tooltip_matches=0`, and
  `treasure_hunt=idle`.
- No PTD Lua error, crash marker, inventory write, save write, item movement, or
  count change was found in the focused log review.

Interpretation:
This is a pass for v0.61 as a scout. Rum Bottle long-effect tooltip evidence is
locally confirmed, but it is not the final drinking trigger. The broad
`ptd drunk` scan is still manual/lab-only because it walked `1149` TextBlocks
and took about `4.8` seconds. The next slice should narrow the long-effect
surface before connecting Rum Bottle evidence to any paint gate.
