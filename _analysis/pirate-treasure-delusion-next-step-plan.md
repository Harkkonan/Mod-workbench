# Pirate Treasure Delusion Gameplay-Impact Investigation Plan

Date: 2026-05-22
Last updated: 2026-05-24

## Current Status Banner

This note is historical investigation context, not the current PTD truth card.
The active current-truth file is
`mods/PirateTreasureDelusion/CURRENT-STATE.md`, and the regression ledger is
`mods/PirateTreasureDelusion/notes/known-working-paths.md`.

Current goal: test PTD v0.75.1 to isolate inventory-surface visibility after
the v0.75 helper-scope hotfix. v0.73 kept the v0.70 Rum surface guard and v0.72 delayed hover cue,
then proved visible delayed Piastre paint with `target=3`, `roots=3`,
`display_paints=3`, and `icon_paints=0`. v0.74 narrowed that route to
`MAX_TOOLTIP_ROOTS=2`, `MAX_DISPLAY_PAINTS=2`, and
`DISPLAY_PAINT_RETRY_MS=0,150,300,600`: toolbelt Piastre was visibly painted
and marked `screenshot_toolbelt_visible`, while inventory Piastre still logged
successful paint but was not visibly confirmed and was marked
`screenshot_visible_missed`. v0.75 keeps those paint limits, logs
`root_id`/`surface_hint`, skips already-painted stale tooltip roots, and adds a
`no-fresh-tooltip-root` result so the next pass can separate stale/offscreen
root selection from fresh inventory-root visibility. The first v0.75 pass proved
the setup and Rum guard, but delayed paint ticks failed with nil
`collect_text_values` before surface tracing could run. v0.75.1 fixes that
scope error and reruns the same route. The route still does not add automatic polling,
real treasure, map markers, rewards, inventory writes, save writes, or
status-effect mutation.
Brian's design direction is that the coins should give absurd dig directions
and keep encouraging the player to go one pace farther and deeper than a dog can
dig.
The `ptd_v063_rum_gate` pass proved that Piastre paint stays blocked after
reset with no Rum trigger, then becomes allowed after `ptd drunk` observes a
visible Rum Bottle long-effect tooltip. The `ptd_v064_ttl` pass proved the
other half: once the 60-second Rum evidence expires, Piastre paint blocks again
until Rum is observed again. Treat this like a food status effect: it is
runtime-only, expires after 60 seconds or when the game session/logged-in
character ends, and must never be restored from PTD logs, dashboard files,
manifests, or save data.

## Current State

PTD v0.75.1 is the current prepared display-only UE4SS tuning build. It fixes
the v0.75 helper-scope error and keeps the
runtime-confirmed v0.70 Rum surface guard, v0.72 delayed hover cue, 120-second
PTD-local Rum Delusion window, and `false_treasure_directions` message route,
keeps the v0.74 two-root/two-paint low-clunk limit, and adds stale tooltip-root
tracing/skip logic for the inventory Piastre visibility problem. v0.74 is
stable and visible on toolbelt Piastre, but not yet visibly reliable on
inventory Piastre. v0.73 remains the baseline proof
that the broader route can produce visible tooltip paint. Earlier v0.66.1 evidence remains the
message-pool proof, not the current route headline. The
v0.64 slice was a proof session using the v0.63 code, not a separate runtime
implementation. v0.65 turned the proven Rum timer into explicit local buff
state; v0.66 keeps that state and separates raw Rum evidence freshness from the
PTD-local buff duration while keeping the v0.56
stop-after-first-paint behavior, the v0.55 Conquistador status/effects trigger
gate, the v0.59 60-second trigger freshness rule, the old slot badge painter
disabled, and no inventory, save, item data, stack count, price, recipe, or
toolbar writes. The focused treasure watch stops after the first successful
tooltip paint by default, and the command surface now presents the current Rum
Bottle gate route before older lab scouts. Runtime hotkeys remain removed; use
only `ptd` console commands or the Workbench dashboard bridge while testing.

The v0.56.1 smoke pass confirmed one successful Piastre tooltip paint followed
by automatic disarm with `reason=painted`. The message disappeared after the
player moved away and returned to the tooltip, matching the live-UI-only design.
The v0.57 slice attempted `ptd helm` direct Conquistador helmet identity
detection on bounded local equipment evidence, but the test crashed Windrose
immediately after reaching the live `R5PlayerEquipment` object. v0.57.1 and
later keep `ptd helm` as a disabled crash marker only. The paint gate still uses
the proven status/effect UI signal. The v0.61 Rum Bottle scout found useful
long-effect tooltip evidence but scanned `1149` TextBlocks over about `4.8`
seconds, so v0.62 path-filters before reading text and logs `path_candidates`,
`text_reads`, and `stopped_early`.

The v0.62.1 runtime pass confirmed the narrow path. `ptd drunk` found the Rum
Bottle long-effect tooltip with `path_candidates=4`, `text_reads=4`,
`reports=2`, `stopped_early=true`, and `rum_long_effect=observed`. The same
pass kept `paint_gate=blocked` with `reason=trigger-not-observed`,
`display_paints=0`, `icon_paints=0`, and console-only `hotkeys=removed`.
The v0.63 code connects that same `rum_long_effect` evidence to the paint gate
as a 60-second runtime-only trigger. The 2026-05-23 pass confirmed
blocked/no-rum and allowed/rum gameplay proof: blocked first with
`display_paints=0` and `icon_paints=0`, then allowed from `source=rum_long_effect`
with `display_paints=2`, `icon_paints=0`, and Conquistador evidence still
reset/missing.

The v0.64 TTL pass confirmed the timer boundary. A second `ptd drunk` refreshed
the Rum timer at `09:15:15`. `ptd triggers` then showed fresh at
`age_seconds=17`, still fresh at `age_seconds=58` with `expires_in=2`, stale at
`age_seconds=76` with `expires_in=0`, and a later Piastre attempt blocked with
`reason=rum-long-effect-stale`, `display_paints=0`, and `icon_paints=0`.

The v0.65 `ptd_v065_buff` pass confirmed the named local timed buff. Reset/no
Rum Piastre blocked, `ptd drunk` observed Rum Bottle long-effect tooltip
evidence with `path_candidates=7`, `text_reads=7`, `reports=2`, and
`stopped_early=true`, the local `Rum Delusion` buff armed for 60 seconds,
active Piastre paint succeeded once with `display_paints=2` and `icon_paints=0`,
and expired-buff Piastre blocked with `reason=rum-delusion-buff-expired`. The
paired CPU/memory capture found the Windrose process through the active and
expired windows, recorded no not-responding samples, and Brian reported no
noticeable performance impact.

The v0.66 pass kept raw Rum Bottle evidence at 60 seconds, set the PTD-local
Rum Delusion buff to 90 seconds, and added a tracked `rum_delusion_default`
TimedBuff message theme. Gameplay proved the timer/gate behavior: blocked first,
Rum observed through `path_candidates=4` / `text_reads=4`, one active-buff
Piastre paint, and expired-buff blocking. It did not prove the message source:
the last lore pool was the fallback AmountTier pool. v0.66.1 fixes that by
only defaulting amount tiers for known amount-tier pool names. If a stale Whale
or Drowned Merchant direct message is present, record it through `ptd config` /
`ptd handoff` and clear or ignore that bridge state before judging whether the
v0.66.1 TimedBuff pool won the tooltip message.

The v0.66.1 `ptd_v0661_msg` pass proved the message source: active Piastre paint
logged `currency-lore timed-buff-message` with `id=rum_delusion_time_remaining`
and showed `Rum Delusion has 76 seconds left to lie.` The pass remained
display-only with `display_paints=2`, `icon_paints=0`,
`no_inventory_writes=true`, and stop-after-first disarm. The paired sampler
found the Windrose process for all `127` samples, Windows reported `0`
not-responding samples, and memory did not grow. Brian reported the pass worked
but felt laggy/clunky and hard to track.

The v0.67 `ptd_v067_clunk` pass runtime-confirmed the low-clunk tuning. The
reset/no-buff Piastre attempt blocked first. `ptd drunk` observed Rum Bottle
long-effect tooltip evidence with `path_candidates=4`, `text_reads=4`,
`reports=2`, and `stopped_early=true`, refreshing the PTD-local `Rum Delusion`
buff for 90 seconds. Active Piastre paint selected the
`rum_delusion_default` TimedBuff message, scanned `640` UI objects before
early-stop, painted one tooltip amount widget with `display_paints=1`, ran one
`display-repaint delay_ms=150`, kept `icon_paints=0`, and disarmed after paint.
The paired sampler found the Windrose process for all `177` samples, Windows
reported `0` not-responding samples, memory did not grow, and Brian reported no
noticeable lag.

v0.68 is prepared as a conservative follow-up, not a new detector pass. It keeps
`STOP_UI_SCAN_AFTER_TARGET_ROOTS=true`, `MAX_TOOLTIP_ROOTS=1`,
`MAX_DISPLAY_PAINTS=1`, and one `150ms` repaint, increases the PTD-local
`Rum Delusion` window to `120` seconds, and expands the tracked
`rum_delusion_default` TimedBuff pack to version `1.1.0` with opening,
mid-window, and late-window lines. The proof target is session `ptd_v068_feel`
with performance label `ptd_v068_feel_window`: blocked/no-buff first, active
Piastre paint once, wait about one minute without `ptd drunk`, then confirm the
same local buff is still active and paint Piastre once more with the same
low-clunk markers.

v0.69 builds directly on that prepared route. It adds
`false_treasure_directions` with higher priority than `rum_delusion_default` so
the active Rum Delusion window can show fake treasure directions instead of the
base Rum messages. The proof target is session `ptd_v069_treasure` with
performance label `ptd_v069_treasure_msgs`: blocked/no-buff first, active
Piastre paint from `false_treasure_directions`, wait about one minute without
`ptd drunk`, then paint Piastre again from the same active buff to sample a
mid-window line. A late-window Piastre command is optional for the "dig deeper"
flavor. Record performance feel and whether the jokes are readable/funny.

v0.70 runtime-confirmed the v0.69 message route plus the surface guard. The
code path-filters Rum evidence to long-effect/status tooltip paths such as
`WBP_LongEffectsPanel` / `WBP_LongEffectEntity` plus `WBP_Tooltip_Item`.
Session `ptd_v070_surface` showed blocked/no-buff first, an ordinary Rum Bottle
inventory item tooltip negative check, active Rum Bottle effect tooltip
`ptd drunk`, and active Piastre paints from `false_treasure_directions` with
the same one-root/one-paint/one-repaint behavior. PTD does not read the game's
real food-buff timer; `remaining_seconds` is the PTD-local timer.

v0.71 is prepared as a visibility-only tuning slice for that same route. It
keeps `STOP_UI_SCAN_AFTER_TARGET_ROOTS=true`, `MAX_TOOLTIP_ROOTS=1`,
`MAX_DISPLAY_PAINTS=1`, no icon-count paint, no automatic polling, and no new
detector. The only runtime tuning change is
`DISPLAY_PAINT_RETRY_MS=150,500,1000`, which reuses the same already-painted
tooltip amount widget rather than scanning another root or touching a slot.

## Key Investigation Rules

- Treat Piastre in the toolbelt as the normal player case.
- Keep the toolbelt as a display surface only, not a gameplay target.
- Confirm PTD never tries to move, count-edit, badge-edit, auto-transfer, or
  rewrite Piastre in the toolbar.
- Keep the current icon/toolbelt badge painter disabled.
- Prefer hover tooltip paint over any inventory-slot or toolbar-slot paint.
- Use the CPU/memory watcher during gameplay-impact tests so Codex can compare
  your "this felt laggy" notes against process samples and UE4SS/PTD markers.
- Rum Bottle trigger evidence must be volatile like food-buff state: no
  persistent PTD trigger file, no save write, no reload restoration, and no
  automatic carryover after logoff/game restart.

## CPU And Memory Watcher

Before a gameplay-impact pass, start a read-only sampler from the repo root:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_toolbelt_baseline -DurationSeconds 360
```

Use a more specific label for each run, for example:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_toolbelt_allowed_piastre -DurationSeconds 420
```

The sampler records one row per second for the Windrose process when it is
visible to Windows. It writes ignored local files under `scratch/ptd-perf/`:

- process found or missing
- local and UTC timestamps
- CPU percent over the last interval
- total system CPU percent
- cumulative process CPU seconds
- working/private/virtual memory
- available and total physical memory
- thread and handle counts
- process responding state when Windows exposes it

If the game stutters, input feels delayed, tooltips feel sticky, or the CPU
pegs, say the approximate clock time or describe when it happened. Codex can
then line up that moment with the sampler CSV and PTD log markers.

## Test Route

Historical prepared pass: v0.71 visibility repaint tuning

- Keep the v0.67/v0.68 low-clunk route as the normal paint path.
- Do not add automatic polling, background status/effects scanning, direct
  equipment walking, real treasure, map markers, rewards, or new detector types
  in this slice.
- Use the 120-second local `Rum Delusion` window and keep
  `false_treasure_directions` as the TimedBuff message source.
- Prove the ordinary Rum Bottle inventory item tooltip does not start the local
  buff by itself.
- Prove the active Rum Bottle effect tooltip in Inventory status buffs or the
  Character Status / effects page can start or refresh the local buff.
- Use manual `ptd piastre` commands to test whether the `150/500/1000ms`
  repaint window makes the first active message easier to see.
- Use CPU/memory capture and a player-feel plus humor/readability note.

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v071_visibility -DurationSeconds 300
```

Then in-game:

```text
ptd ping
ptd cockpit
ptd session ptd_v071_visibility reset
hover Piastre with no Rum buff and run ptd piastre
hover ordinary Rum Bottle inventory item tooltip and run ptd drunk
ptd buff
ptd triggers
drink/use Rum Bottle
hover active Rum Bottle effect tooltip in Inventory buffs or Character Status effects
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active and run ptd piastre
keep the mouse steady for about one second
optional: hover Piastre again while the same local_timed_buff is active and run ptd piastre
if the first active paint is logged but not visible, run ptd mark first_visibility_missed
ptd cockpit
ptd handoff
```

Expected result: first Piastre blocks with zero paints. The ordinary inventory
item tooltip check leaves `rum_long_effect=not-found`,
`inventory_item_tooltip_allowed=false`, and no active local buff. The active
effect tooltip `ptd drunk` starts a runtime-only local buff with
`ttl_seconds=120`, `required_surface=long-effect-tooltip`, and
`source=rum_long_effect`. Each active Piastre command paints one live tooltip
amount widget, logs `currency-lore timed-buff-message` from
`false_treasure_directions`, keeps `icon_paints=0`, runs `display-repaint` at
`150`, `500`, and `1000ms` on the same widget, and disarms after the first
successful paint. The module gives fake directions only; it should not spawn,
mark, reveal, reward, save, move, or edit treasure.

Runtime-confirmed pass: v0.70 Rum surface guard and message tuning

- Session `ptd_v070_surface` confirmed the ordinary Rum Bottle item tooltip
  negative check, the active Rum Bottle long-effect/status tooltip route, and
  visible `false_treasure_directions` Piastre paints with one `150ms` repaint.

Prepared pass: v0.69 false treasure directions

- Runtime-confirmed by session `ptd_v069_msg`.
- Kept the v0.67/v0.68 low-clunk route as the normal paint path.
- Proved `false_treasure_directions` won TimedBuff message selection while the
  PTD-local Rum Delusion buff was active.

Prepared pass: v0.68 timed-buff feel tuning

- Keep the v0.67 low-clunk route as the normal paint path.
- Do not add automatic polling, background status/effects scanning, direct
  equipment walking, or new detector types in this slice.
- Use a 120-second local `Rum Delusion` window so the player can feel whether
  messages remain useful after the first hover.
- Add more active-buff messages, but keep them in the tracked theme pack rather
  than hard-coding them in Lua.
- Use CPU/memory capture and a player-feel note again.

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v068_feel_window -DurationSeconds 360
```

Then in-game:

```text
ptd ping
ptd cockpit
ptd session ptd_v068_feel reset
hover Piastre with no Rum buff and run ptd piastre
drink/use Rum Bottle
hover Rum Bottle tooltip in Inventory buffs or Character Status effects
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active and run ptd piastre
wait about 60 seconds without ptd drunk
ptd buff
ptd triggers
hover Piastre again while the same local_timed_buff is active and run ptd piastre
ptd cockpit
ptd handoff
```

Expected result: first Piastre blocks with zero paints. `ptd drunk` starts a
runtime-only local buff with `ttl_seconds=120`. Both active Piastre commands
paint one live tooltip amount widget, log `currency-lore timed-buff-message`
from `rum_delusion_default`, keep `icon_paints=0`, run one `150ms` repaint, and
disarm after the first successful paint. Record whether the longer window feels
useful, too long, sticky, clunky, or invisible.

Completed pass: v0.67 low-clunk tooltip-paint tuning

- Keep the proven `ptd drunk` -> PTD-local `Rum Delusion` -> TimedBuff tooltip
  route.
- Do not add automatic polling, background status/effects scanning, or new
  detector types in this slice.
- Keep stop-after-first-paint, no icon-count paint, no inventory/save mutation,
  no real status-effect mutation, and no runtime hotkeys.
- Reduce or gate repeated tooltip repaints; the v0.66.1 pass scheduled repaints
  through `600ms` after the first successful paint.
- Investigate whether the paint scan can avoid unnecessary duplicate-root work
  or reuse narrower tooltip evidence.
- Use CPU/memory capture and a player-feel note again.

Result: passed. Keep the low-clunk defaults (`MAX_TOOLTIP_ROOTS=1`,
`MAX_DISPLAY_PAINTS=1`, and `DISPLAY_PAINT_RETRY_MS=150`) as the normal route.
If a future visible tooltip fails to show the message, test `MAX_TOOLTIP_ROOTS=2`
as a narrow fallback before returning to broad scans.

Completed direction: v0.66.1 message-pool proof

- Keep the proven `ptd drunk` -> PTD-local `Rum Delusion` -> tooltip-message
  route.
- Do not add automatic polling or background status/effects scanning.
- Keep `RUM_DELUSION_TIMED_BUFF_SECONDS=90` while keeping raw
  `RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS=60`.
- Make the active timed-buff message behavior easier to reason about:
  module/theme messages should be the normal source, with base sample messages
  only as fallback.
- Preserve stop-after-first-paint and expired-buff blocking as the default
  player-facing safety posture.
- Keep equipment detection as a separate static/UI-only investigation. Do not
  revive the live `R5PlayerEquipment` property walk.

Completed direction: v0.67 low-clunk paint tuning

- Keep the v0.66.1 message source intact.
- Tune tooltip paint cost before changing trigger behavior.
- Prefer fewer repeat writes over stronger tooltip persistence.
- Treat Brian's clunky-feel note as design evidence paired with the sampler and
  the `ui-class scanned=1062` / repaint-through-`600ms` markers.

Runtime-confirmed v0.67 implementation:

- `STOP_UI_SCAN_AFTER_TARGET_ROOTS=true`
- `MAX_TOOLTIP_ROOTS=1`
- `MAX_DISPLAY_PAINTS=1`
- `DISPLAY_PAINT_RETRY_MS=150`
- New log/status markers expose `scan_scanned`, `scan_stopped_early`,
  `stopped_early`, and `max_roots` during the active tooltip scan.
- Session `ptd_v067_clunk` proved those markers with `scan_scanned=640`,
  `scan_stopped_early=true`, `display_paints=1`, one `150ms` repaint, and no
  noticeable lag reported by Brian.

Completed v0.66.1 proof route:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v0661_msg_pool -DurationSeconds 300
```

Then in-game:

```text
ptd ping
ptd cockpit
ptd session ptd_v0661_msg reset
hover Piastre with no Rum buff and run ptd piastre
drink/use Rum Bottle
hover Rum Bottle tooltip in Inventory buffs or Character Status effects
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active and run ptd piastre
wait more than 90 seconds without ptd drunk
ptd buff
ptd triggers
ptd cockpit
ptd handoff
```

Baseline:

- Open inventory/toolbelt with Piastre visible.
- Hover Piastre without running a PTD paint command.
- Do not move, split, or transfer items during this first baseline.
- Record responsiveness, tooltip delay, stutter, and CPU/memory samples.

Blocked path:

- Start from `ptd session <current-test-label> reset`.
- Do not run `ptd effects` or `ptd drunk`.
- Hover Piastre and run `ptd piastre`.
- Expected result: `blocked-trigger-gate`, `display_paints=0`,
  `icon_paints=0`, no inventory/save mutation, and no meaningful extra
  CPU/memory pressure.

Retired direct helmet identity path:

- Equip the Conquistador helmet. If practical, avoid the full set so the
  status/effect signal stays separate.
- Open inventory/equipment.
- Run `ptd session ptd_helmet_identity_v057`.
- Run `ptd helm`.
- Observed result: Windrose crashed after PTD logged `helmet-identity-equipment`
  for the live `R5PlayerEquipment` object.
- v0.57.1 response: do not rerun this evidence path. `ptd helm` now logs
  `disabled-after-crash` only and keeps `gated_for_paint=false`.

Already-proven allowed paint path:

- Observe the Conquistador trigger signal.
- Hover Piastre in the toolbelt.
- Run `ptd piastre`.
- Expected result: tooltip text only, no slot badge, no item movement, no count
  changes, and only short bounded CPU spikes if any.

Reviewed result:

- The active Piastre watch did not show an obvious CPU or memory penalty, but
  `ptd effects` caused a visible UI freeze for about two seconds. The copied
  log measured the two effects scouts at about `1.98s` and `2.88s`.
- Treat `ptd effects` as a manual test-prep diagnostic only. Do not make it an
  automatic or normal gameplay-time trigger refresh.

Stress pass later:

- First test drag/split/container transfer behavior while PTD is inactive.
- Only after that decide whether an active-paint stress test is worth doing.

## Direction After Evidence

After the first gameplay-impact pass, the safer PTD direction is:

- prove "stop after first successful paint" as the normal player-facing
  behavior;
- keep repeated paint windows disabled by default;
- keep longer hunts as lab-only diagnostics;
- improve debug wording so status/effect evidence, future direct equipment
  identity evidence, and tooltip paint evidence are not conflated;
- avoid status/effects scans during normal play because `ptd effects` produced a
  noticeable UI stall;
- investigate direct single-item equipment detection separately, without
  scanning during inventory dragging or transfer actions.

Runtime code changes for v0.56 narrowed and shortened active behavior; v0.56.1
cleaned up the commands that guide the test. The latest smoke pass confirmed
one successful paint, automatic disarm, no inventory writes, no slot badge
paint, and live-UI-only tooltip behavior. v0.57 showed that direct live
equipment property walking is crash-prone; helmet-only evidence should move to
static or UI-only routes before any future trigger promotion. The prepared
v0.62.1 narrow Rum Bottle pass was a performance and safety boundary test: it
proved that drinking evidence can be found without repeating the broad v0.61
text-read cost. The 2026-05-23 v0.63 pass then proved the drinking signal can
act as a fresh, short-lived, manual, console-only alternate paint trigger while
keeping the route display-only. Use food-status semantics for that trigger:
fresh in the current live session, short-lived, cleared by `ptd reset` /
`ptd session <label> reset`, and naturally gone after logoff or game restart.

The v0.64 TTL expiry/stale blocking test passed. v0.65 now turns the raw
`rum_long_effect` evidence into a named PTD-local timed buff, and the
`ptd_v065_buff` pass confirms that route with no noticeable player-felt
performance impact.

## v0.65 Timed-Buff Direction

Brian's current preferred model:

- PTD notices visible Rum Bottle long-effect evidence through `ptd drunk`.
- PTD starts a short local timer, initially 60 seconds.
- While the timer is active, coin tooltip messages are allowed.
- When the timer expires, coin tooltip messages stop.
- After expiry, PTD may check again only through a deliberate bounded route and
  then start a new timer if Rum evidence is still visible or observed again.
- Timer duration and refresh method can change after gameplay-feel testing.

Keep this PTD-local at first. Do not create or mutate a real Windrose status
effect yet. The PTD-local buff now reports clear fields such as `name`,
`source`, `started_at`, `expires_at`, `remaining_seconds`, `state`,
`refresh_count`, and `last_refresh_reason` through `ptd buff`, `ptd triggers`,
`ptd cockpit`, `ptd status`, `ptd config`, `ptd safe`, and `ptd handoff`.

Performance requirement for v0.66.1 and later tuning:

- Run the CPU/memory watcher during any longer timed-buff or refresh-behavior
  test.
- Use a specific label, for example:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v0661_msg_pool -DurationSeconds 300
```

- Compare player feel against PTD markers: timer start, timer expiry, tooltip
  paint, refresh attempt, and any UI stutter or delayed input.

Message-module direction:

- The current sample/base messages are placeholders.
- Longer-term, module-provided message sets should replace or override the base
  sample messages.
- PTD should keep the base set only as a fallback for missing or invalid module
  message packs.
- The timed buff should choose from the active module messages, not from hard
  coded Lua strings.
