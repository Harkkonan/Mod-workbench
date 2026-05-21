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
Prepared for runtime testing.

Interpretation:
This is still not the final drinking trigger. It separates one more visible
fiber of evidence: Rum Bottle appears in a long-effect tooltip surface. A later
slice can decide whether that signal is stable enough to become a real
trigger, and only then whether it should allow money to talk after drinking.
