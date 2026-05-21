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
Runtime tested on 2026-05-21.

- The Character Info / long-effects pass loaded
  `v0.60-drunk-status-scout` and ran session `ptd_v060_drunk_scout`.
- `ptd drunk` found visible Rum Bottle tooltip text under
  `WBP_LongEffectsPanel_C` / `WBP_LongEffectEntity_C` /
  `WBP_Tooltip_Item_C`, including `txt_ItemName` = `Rum Bottle` and
  Rum Bottle flavor text. The scout reported `drunk_reports=4 rows=1`.
- The scout still recorded `candidate=not-found` because v0.60 only treats
  grouped status/effect rows as a candidate. This means the test found a
  promising visible long-effect/tooltip surface, not a final drunk status row.
- Brian accidentally marked `drunk_candidate_seen`, then corrected the run
  with `drunk_candidate_missing` before handoff. Treat the corrected missing
  marker as the intended test note.
- The combat HUD food-buff pass used session `ptd_v060_foodbuff` after Brian
  observed the rum food item buff on the normal combat screen. `ptd drunk`
  reported `drunk_reports=0 rows=0 candidate=not-found`.
- No display paint, icon paint, inventory mutation, save mutation, crash, or
  paint-gate refresh was observed. The paint gate remained blocked with
  `reason=trigger-not-observed`.

Interpretation:

- Rum did not appear as a stable Character Info status/effect row in the shape
  v0.60 expected.
- Rum did appear as visible text in a long-effect item tooltip surface, which is
  safer and more promising than the old broad `ptd effects` path.
- The combat food-buff icon may not expose text to the current scout, or the
  console/HUD state may hide the text surface while the command runs. This is
  not proof that the internal food buff does not exist.

Recommended next slice:

- Build v0.61 as a scout-only refinement that promotes the observed
  `WBP_LongEffectsPanel_C` / `WBP_LongEffectEntity_C` Rum Bottle tooltip
  evidence into an explicit `rum_long_effect` candidate.
- Keep the candidate `gated_for_paint=false` until a follow-up pass proves it is
  stable and low-impact.
- Optionally add a narrower food-buff/HUD text scout, but do not connect it to
  paint or inventory behavior.
