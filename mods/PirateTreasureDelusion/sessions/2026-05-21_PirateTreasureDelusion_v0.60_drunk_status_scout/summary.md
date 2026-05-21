# Pirate Treasure Delusion v0.60 Drunk Status Scout

Date: 2026-05-21

Session label: `ptd_v060_drunk_scout`

Purpose:
Scout whether in-game alcohol creates a stable visible status/effect row that
can later become the low-impact "money talks after drinking" trigger. This is a
diagnostic pass only; it must not allow tooltip paint or run automatically.

Change:
- Added `ptd drunk`, `ptd alcohol`, and `ptd drink`.
- The scout searches visible Character Info status/effect rows for alcohol,
  drunk, intoxication, dizziness, blur, or hallucination text.
- The scout records `drunk-status-ui-*`, `drunk-status-row`, and
  `drunk-status-candidate` markers.
- The scout keeps `gated_for_paint=false` and leaves Conquistador trigger
  evidence unchanged.
- `ptd effects` remains manual Conquistador trigger prep only and should not be
  used as normal gameplay behavior.

Expected route:

```text
ptd ping
ptd cockpit
ptd session ptd_v060_drunk_scout reset
drink/use one alcohol candidate in-game
open Character Info effects/status
ptd drunk
ptd triggers
ptd mark drunk_candidate_seen
or
ptd mark drunk_candidate_missing
ptd cockpit
ptd handoff
Workbench Logs > Copy + Prepare Analysis
```

Pass criteria:
- PTD loads as `v0.60-drunk-status-scout`.
- `ptd drunk` completes without crash or long freeze beyond known shallow status
  scan risk.
- If the drink creates visible status/effect text, the log records a
  `drunk-status-candidate observed=true` marker and candidate row details.
- If no status row appears, the log records `drunk-status-candidate
  observed=false`.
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
Prepared for in-game test. Runtime result pending.
