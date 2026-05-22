# Pirate Treasure Delusion v0.62 Narrow Rum Long-Effect Scout

Date: 2026-05-22

Session label: `ptd_v062_rum_narrow`

Purpose:
Reduce the gameplay-impact risk from the v0.61 Rum Bottle scout before any
drinking route can influence coin tooltip paint.

Change:
- `ptd drunk` now uses `DRUNK_STATUS_SCAN_MODE=long-effect-focused` by default.
- The scout checks the live TextBlock path first and reads text only when the
  object appears to belong to the long-effect tooltip surface.
- The focused scan records `mode`, `path_candidates`, `text_reads`, and
  `stopped_early`.
- Focused long-effect text reads are capped at `80`.
- The scout stops early once the Rum Bottle name plus description are found.
- The scout still leaves Conquistador trigger evidence untouched and reports
  `gated_for_paint=false`.

Expected route:

```text
ptd ping
ptd cockpit
ptd session ptd_v062_rum_narrow reset
drink/use Rum Bottle in-game
open Inventory status buffs or Character Status effects, hover the Rum Bottle tooltip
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
- PTD loads as `v0.62-narrow-rum-long-effect-scout`.
- `ptd drunk` completes without crash.
- The log reports `mode=long-effect-focused`.
- `text_reads` is far below the v0.61 broad `1149` TextBlock pass.
- If the Rum Bottle long-effect tooltip is visible, the log records
  `rum-long-effect-candidate observed=true` and
  `rum_long_effect observed=true`.
- The test notes identify whether the visible tooltip surface was Inventory
  status buffs or the Character Status / effects page. The combat HUD icon alone
  is context only, not the target surface for this text-read scout.
- `ptd triggers` still reports paint blocked unless the proven Conquistador
  route was deliberately refreshed separately.
- No `display-paint`, `icon-count-paint`, inventory writes, save writes, item
  movement, or count changes occur from `ptd drunk`.

Stop conditions:
- `ptd drunk` allows paint, changes the Conquistador trigger gate, or starts a
  tooltip watch.
- Windrose crashes.
- The focused scout still visibly freezes the UI for multiple seconds.
- `text_reads` remains close to the v0.61 broad scan count.
- Any log line suggests inventory, save, currency, ownership, transfer, stack,
  or item data mutation.

Result:
Prepared for runtime testing.

Interpretation:
This is still not the final drinking trigger. It is the smaller comb pass:
prove the Rum Bottle evidence can be found with far less live text reading
before deciding whether drinking can safely become one way to make money talk.
