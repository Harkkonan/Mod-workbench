# Pirate Treasure Delusion v0.75.1 Stale Root Surface Guard Hotfix Runtime

Date: 2026-05-24
Status: runtime-confirmed mixed proof
Evidence label: local-confirmed for PTD log markers and the paired performance capture; project-contributor-input for Brian's visible tooltip and player-feel notes.

## Setup

- Build loaded: `v0.75.1-stale-root-surface-guard-hotfix`.
- In-game session observed in the PTD log: `ptd_v075_surface_guard`.
- User report session label: `ptd_v075_surface`.
- Performance label: `ptd_v075_surface_guard`.
- Raw screenshots and raw performance CSVs remain local-only; tracked evidence records only labels, surfaces, visible/not-visible conclusions, and summary numbers.

## Result

v0.75.1 fixed the v0.75 helper-scope blocker. The copied PTD log did not show the previous `collect_text_values` nil-call failure, and delayed Piastre paint reached the UI scout and display-paint path.

Confirmed:

- Blocked/no-Rum Piastre stayed blocked.
- Ordinary inventory Rum Bottle tooltip did not start Rum Delusion.
- Active Rum Bottle long-effect/status tooltip started the PTD-local `Rum Delusion` timed buff.
- The Rum Delusion gate allowed Piastre paint from the local timed buff.
- Delayed Piastre cues reached `display-paint complete` with `icon_paints=0`.
- Stale-root counters appeared in the normal log through `skipped_already_painted_roots`.
- Both toolbelt and inventory Piastre eventually had screenshot-visible markers after repeated attempts.
- No inventory count, item, save, status, reward, map, icon-count, or slot-badge mutation was reported.
- No crash or Lua error was found in the PTD per-mod log for the v0.75.1 pass.

Mixed or unresolved:

- Toolbelt Piastre and inventory Piastre were both unreliable on first attempts.
- Brian needed repeated `ptd cue piastre 5` attempts before both surfaces became visibly convincing.
- The first visible-missed screenshot marker was timing-imperfect, but Brian reported the miss as real.
- Detailed `target-tooltip-root`, `root_id`, and `surface_hint` lines were not visible in the normal per-mod log even though summary counters proved stale roots were being skipped.
- Some scan passes remained expensive: `scanned=689`, `747`, `767`, `740`, `774`, and `816` TextBlocks.
- Several later passes reported `stopped_early=false`, which means the scan had to walk farther than desired before deciding what to paint.

## Key Log Evidence

- First active paint: `target=2`, `roots=2`, `display_paints=2`, `icon_paints=0`, `scanned=689`, `stopped_early=true`.
- Second active paint: `target=4`, `roots=2`, `display_paints=2`, `icon_paints=0`, `skipped_already_painted_roots=2`, `scanned=747`, `stopped_early=true`.
- Later visible-control attempts: `skipped_already_painted_roots=3..4` with `display_paints=1..2`.
- Final inventory-visible marker followed a pass with `target=4`, `roots=1`, `display_paints=1`, `icon_paints=0`, `skipped_already_painted_roots=3`, `scanned=816`, and `stopped_early=false`.
- Handoff reported `last_result=item=piastre_target=4_roots=1_display_paints=1_icon_paints=0`, `paint_gate=allowed`, and `last_mark=screenshot_inventory_visible`.

## Performance Summary

The latest performance capture covered the important cue window from `15:54:56` to `15:59:56` local time.

- Samples: `196`.
- Windrose process found: `196/196`.
- Not-responding samples: `0`.
- Process CPU max: about `49.91%`.
- Process CPU average: about `36.78%`.
- System CPU max: `100%`.
- Working set range: about `1874 MB` to `1965 MB`.
- Thread count range: `161` to `163`.

The process did not hang according to Windows. Brian still reported brief obvious stutter around the delayed cue window, and that subjective note is treated as real evidence. The likely next performance risk is the repeated TextBlock scan volume plus repeated cue attempts, not a hard freeze.

## Decision

Treat v0.75.1 as a useful mixed proof, not a failure and not a final default.

The hotfix worked and PTD remains display-only, but v0.75.1 does not solve first-attempt visible reliability or low-clunk scan cost. The next slice should not add new triggers, flavor modules, helmet detection, hotkeys, inventory mutation, or broader gameplay behavior.

Recommended next route:

1. Prepare v0.76 as a low-clunk visible-root trace and scan-budget slice.
2. Promote compact root evidence to normal log/cockpit/handoff output so `root_id`, `surface_hint`, stale skip count, and fresh root count are visible without debug logging.
3. Prevent stacked or overlapping delayed cues from adding confusing repeated attempts.
4. Reduce scan cost so successful passes stop earlier and do not regularly scan 700 to 800 TextBlocks.
5. Keep the v0.70 Rum surface guard, v0.72 delayed hover cue, v0.74/v0.75.1 two-root safety posture, console-only testing, `icon_paints=0`, and no inventory/save/status mutation.
