# Pirate Treasure Delusion v0.59 Trigger Lifecycle

Date: 2026-05-21

Session label: `ptd_v059_trigger_lifecycle`

Purpose:
Prepare PTD to finish its trigger system safely before adding worn-item or
drunk-consumable triggers. This pass verifies that old status/effect
observations cannot keep coin tooltip messages enabled indefinitely.

Change:
- Added `TRIGGER_OBSERVATION_TTL_SECONDS=60`.
- Added `ptd reset` and `ptd trigger reset` to clear volatile trigger evidence.
- Added `ptd session <label> reset` for labeled tests that need a clean gate.
- `ptd cockpit`, `ptd triggers`, `ptd status`, and handoff output now report
  trigger freshness, `age_seconds`, `expires_in`, and `ttl_seconds`.
- `ptd helm` remains disabled-after-crash and is not connected to paint gating.

Expected route:

```text
ptd ping
ptd cockpit
ptd session ptd_v059_trigger_lifecycle reset
ptd triggers
hover Piastre
ptd piastre
open Character Info only for the allowed route
ptd effects
ptd triggers
wait more than 60 seconds
ptd triggers
hover Piastre
ptd piastre
ptd reset
ptd triggers
ptd handoff
Workbench Logs > Copy + Prepare Analysis
```

Pass criteria:
- PTD loads as `v0.59-trigger-lifecycle`.
- After `ptd session ... reset`, `ptd triggers` shows the trigger as missing
  or reset and `ptd piastre` blocks.
- After `ptd effects` observes the status/effect signal, `ptd triggers` shows
  freshness as `fresh` with `expires_in` near 60 seconds.
- After more than 60 seconds, `ptd triggers` shows freshness as `stale`, and
  `ptd piastre` blocks with `reason=trigger-stale`.
- `ptd reset` clears the observation again.
- `ptd helm` remains disabled-after-crash if run separately.
- The pass keeps `display_paints=0` for blocked/stale checks,
  `icon_paints=0`, and `no_inventory_writes=true`.

Stop conditions:
- A stale trigger still allows Piastre or Guinea tooltip paint.
- `ptd reset` fails to clear the observed trigger.
- `ptd session <label> reset` fails to start from a blocked gate.
- `ptd helm` resumes direct equipment property walking.
- Windrose crashes or stalls badly outside the known manual `ptd effects`
  cost.

Result:
Runtime-confirmed pass.

Workbench analysis:
- Workbench copied the live UE4SS log and regenerated the latest handoff after
  the pass.
- Runtime load proof showed `v0.59-trigger-lifecycle`,
  `trigger_observation_ttl_seconds=60`, and only `ConsoleEnablerMod` plus
  `PirateTreasureDelusion` loaded.
- `ptd session ptd_v059_lifecycle reset` cleared volatile trigger evidence and
  logged `trigger_reset=true`.
- With reset or missing evidence, `ptd triggers` and `ptd piastre` blocked with
  `reason=trigger-not-observed`.
- After `ptd effects` observed the Conquistador status/effect UI signal,
  `ptd triggers` showed `fresh`, `age_seconds=5`, `expires_in=55`, and
  `ttl_seconds=60`.
- While the trigger evidence was fresh, `ptd piastre` painted one Piastre
  tooltip line with `display_paints=1`, `icon_paints=0`, and
  `no_inventory_writes=true`, then disarmed after the successful paint.
- Workbench dashboard bridge later ran `ptd cockpit` and `ptd piastre` after
  the 60-second TTL had expired. The cockpit showed `freshness=stale`,
  `age_seconds=165`, `expires_in=0`, and the paint gate blocked with
  `reason=trigger-stale`.
- The stale Piastre attempt also blocked with `display-paint skipped
  reason=trigger-gate-blocked` and `icon-count-paint skipped
  reason=trigger-gate-blocked`.

Conclusion:
v0.59 behaves as intended for the trigger lifecycle slice: reset clears the
gate, missing evidence blocks paint, fresh status/effect UI evidence allows one
display-only coin tooltip paint, and stale evidence expires after 60 seconds and
blocks later paint. Direct helmet identity remains disabled-after-crash and was
not proven by this pass; the current working trigger is still the status/effect
UI signal.

Follow-up:
- Use this lifecycle as the base before adding worn-item or drunk-consumable
  triggers.
- Keep `ptd effects` manual/test-only because it can visibly stall the UI during
  large status/effect scans.
- Investigate a safer single-item trigger path separately from normal player
  behavior.
