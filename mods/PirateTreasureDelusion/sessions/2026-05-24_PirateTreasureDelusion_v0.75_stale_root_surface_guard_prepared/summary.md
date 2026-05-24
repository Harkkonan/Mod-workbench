# Pirate Treasure Delusion v0.75 Stale Root Surface Guard Prepared

Date: 2026-05-24
Status: prepared, pending gameplay proof
Evidence label: local-confirmed for repo/source/stage preparation; gameplay proof pending until session `ptd_v075_surface`.

## Goal

Isolate inventory-surface visibility after the v0.74 mixed proof. This slice is not about triggers, Rum detection, performance, or basic tooltip painting. The question is whether the inventory Piastre pass is hitting stale/offscreen tooltip roots instead of the fresh visible inventory tooltip.

## Change

- Build: `v0.75-stale-root-surface-guard`.
- Session label: `ptd_v075_surface`.
- Optional performance label: `ptd_v075_surface_guard`.
- Keeps the v0.70 Rum surface guard and v0.72 delayed hover cue.
- Keeps v0.74 paint limits: `MAX_TOOLTIP_ROOTS=2`, `MAX_DISPLAY_PAINTS=2`, and `DISPLAY_PAINT_RETRY_MS=0,150,300,600`.
- Adds target root trace markers: `root_id`, `surface_hint`, name-widget state, amount-widget state, and pre-paint amount text.
- Skips candidate tooltip roots whose amount text already contains a prior PTD-appended message and logs `target-tooltip-root-skip reason=already-painted`.
- Adds `no-fresh-tooltip-root` when target item roots were found but all usable roots were stale/skipped.

## Test Route

```text
ptd ping
ptd cockpit
ptd session ptd_v075_surface reset
hover Piastre with no Rum buff and run ptd piastre
hover the ordinary Rum Bottle inventory item tooltip and run ptd drunk
ptd buff
ptd triggers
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

- `loaded v0.75-stale-root-surface-guard`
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

If inventory Piastre becomes visible, keep the stale-root guard and continue tuning readability. If inventory Piastre remains invisible but the log shows stale roots skipped or no fresh root, investigate inventory tooltip root discovery. If inventory Piastre paints a fresh root and is still not visible, the next issue is fresh-root visibility/focus rather than stale-root selection.
