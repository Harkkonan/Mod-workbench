# Pirate Treasure Delusion v0.75.1 Stale Root Surface Guard Hotfix Prepared

Date: 2026-05-24
Status: prepared, pending gameplay proof
Evidence label: local-confirmed for v0.75 log triage and repository fix; project-contributor-input for Brian's visible paint and player-feel report; v0.75.1 gameplay proof pending until session `ptd_v075_surface`.

## Why This Hotfix Exists

Brian's v0.75 report is valid evidence, but it is not a clean inventory-surface proof. The route setup worked, yet the delayed Piastre paint loop failed before the new surface tracing could run.

Useful v0.75 findings:

- Blocked/no-Rum Piastre stayed blocked.
- Ordinary inventory Rum Bottle tooltip did not start Rum Delusion.
- Active Rum Bottle long-effect/status tooltip did start the PTD-local Rum Delusion buff.
- `ptd buff` and `ptd triggers` showed the local buff active before the delayed paint tests.
- Brian reported both toolbelt and inventory Piastre did not visibly change.
- Brian reported brief obvious stutter around the delayed cue window.
- No crash, icon/count/slot badge change, inventory mutation, save mutation, status mutation, reward, or map behavior was reported.

The actual blocker in the copied UE4SS log was:

```text
treasure-hunt tick failed error=...PirateTreasureDelusion\Scripts\main.lua:822: attempt to call a nil value (global 'collect_text_values')
```

That means v0.75 could not reach `target-tooltip-root`, stale-root skip, `root_id`, `surface_hint`, or `display-paint` evidence. The failed visual result should not be treated as proof that the toolbelt or inventory tooltip surface selection failed.

## Fix

- Build: `v0.75.1-stale-root-surface-guard-hotfix`.
- Session label remains: `ptd_v075_surface`.
- Optional performance label remains: `ptd_v075_surface_guard`.
- Forward-declared `collect_text_values` before the v0.75 tooltip-root helpers.
- Assigned the later helper implementation into that local scope instead of defining a later local that earlier helpers could not see.
- Kept the same v0.75 route, two-root/two-paint limits, Rum surface guard, delayed hover cue, console-only testing, no icon-count paint, and display-only/no-inventory-write posture.

## Rerun Route

```text
ptd ping
ptd cockpit
confirm build v0.75.1-stale-root-surface-guard-hotfix
ptd session ptd_v075_surface reset
hover Piastre with no Rum buff and run ptd piastre
hover the ordinary Rum Bottle inventory item tooltip and run ptd drunk
drink/use Rum Bottle in-game
open Inventory status buffs or Character Status effects
hover the active Rum Bottle effect tooltip
ptd drunk
ptd buff
ptd triggers
toolbelt pass: ptd cue piastre 5, close console, hover toolbelt Piastre
if visible: ptd mark screenshot_toolbelt_visible
inventory pass: ptd cue piastre 5, close console, hover inventory Piastre
if visible: ptd mark screenshot_inventory_visible
if not visible: ptd mark screenshot_visible_missed
ptd cockpit
ptd handoff
```

Optional perf capture from repo root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v075_surface_guard -DurationSeconds 300
```

## Expected Markers

- `loaded v0.75.1-stale-root-surface-guard-hotfix`
- No `attempt to call a nil value (global 'collect_text_values')`
- `stale_root_surface_guard=true`
- `trace_tooltip_surfaces=true`
- `skip_already_painted_tooltip_roots=true`
- `target-tooltip-root ... root_id=... surface_hint=...`
- `target-tooltip-root-skip reason=already-painted` when old painted roots remain
- `display-paint ... root_id=... surface_hint=...`
- `display-repaint ... root_id=... surface_hint=...`
- `display-paint skipped reason=no-fresh-tooltip-root` if stale roots consume all candidates
- `icon_paints=0`

## Decision

If v0.75.1 reaches surface markers, use those markers plus Brian's visual result to decide whether the next issue is stale/offscreen roots, fresh-root visibility/focus, or paint coverage. If the helper-scope error appears again, stop and fix code before spending another game restart on surface testing.
