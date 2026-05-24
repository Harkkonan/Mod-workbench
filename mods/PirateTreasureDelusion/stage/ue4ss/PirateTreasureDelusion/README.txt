Pirate Treasure Delusion

Current build:
v0.75.1-stale-root-surface-guard-hotfix

Purpose:
This is a tiny, separate UE4SS mod for finding whether Windrose exposes
inventory/currency display widgets in a way we can safely skin.

Important safety rule:
This build does not edit saves, inventory slots, item amounts, stack sizes,
costs, prices, recipes, or currency values. It only tries to change selected
visible UI text widgets for the current UI session after Piastre/Guinea text is
detected.

Currency lore:
CurrencyLoreTooltipFramework controls the lore text. Global settings live in
Scripts\Config\CurrencyLoreTooltip\settings.json. Active theme packs live in
Scripts\Config\CurrencyLoreTooltip\themes. Add/edit short messages there; the
Lua only chooses from configured pools. If settings or theme files are missing,
invalid, or empty, the tooltip falls back to the original visible amount.

Drowned Merchant integration:
This build does not depend on TradeNetwork or any market mod being loaded. If a
Drowned Merchant market provider exists, it can write
Scripts\CurrencyLoreMarketState.txt with key=value lines such as state=active,
offeringName=Black Salt Ledger, and timeRemaining=4m. Market messages take
priority only while that state is present or a configured market window is
active.

Connected mod integration:
The same state file may include message= or directMessage=. PTD will use that
short line as display-only tooltip lore while keeping the trigger gate and
no-inventory-write behavior. Whale v011/v012 uses this to provide:
Every ship is a whale until sunrise.

Fantasy:
The pirate does not understand money as accounting. Gold and silver are simply
treasure. Visible treasure counts can show a lore message without changing the
real amount, but only after a fresh trigger signal. Current accepted triggers
are the proven Conquistador status/effect route or PTD's local Rum Delusion
timed buff. The buff starts or refreshes only when `ptd drunk` sees a visible
Rum Bottle long-effect tooltip. The raw Rum evidence remains fresh for 60
seconds, while the PTD-local Rum Delusion buff lasts 120 seconds in v0.75.1 unless
deliberately refreshed.

Drunk/consumable route:
v0.75.1 keeps `ptd drunk` / `ptd alcohol` / `ptd drink` manual, but connects
fresh Rum Bottle long-effect evidence to a PTD-local timed buff named Rum
Delusion.
After using Rum Bottle, open Inventory status buffs or the Character Status /
effects page, hover the Rum Bottle effect so its mouse tooltip is visible, and
run the command to label visible Rum Bottle long-effect tooltip evidence as
`rum_long_effect`. The combat HUD icon is useful context but does not expose
enough tooltip text for this scout. The ordinary Rum Bottle inventory item
tooltip is also context only; by itself, it should not start the local buff.
This build path-filters to the active long-effect/status tooltip surface before
reading text, logs `required_surface=long-effect-tooltip` and
`inventory_item_tooltip_allowed=false`, and starts or refreshes a runtime-only
120-second local buff only when that active effect tooltip is observed. PTD does
not read the game's real food-buff timer; `remaining_seconds` is PTD's own
local timer. While that local buff is active, the `false_treasure_directions`
TimedBuff message pool is preferred over the base Rum Delusion pack and base
sample messages. The v0.66.1 pool matcher fix remains active so non-tier pools
such as `rumDelusion` do not inherit fake amount-tier filters. It does not run
automatically during normal play, and it does not create or mutate a real
Windrose status effect.

Visibility tuning:
v0.75.1 keeps the v0.72 delayed in-game hover cue and the v0.74 two-root/two-paint
coverage, then reruns the v0.75 inventory-surface visibility route after fixing
the helper-scope regression that made delayed paint ticks fail before tooltip
root tracing could run. It logs target tooltip `root_id`, `surface_hint`,
name/amount widget state, and amount text before painting. If a candidate
tooltip root already contains a PTD-appended message, it logs
`target-tooltip-root-skip reason=already-painted` and looks for a fresh root
instead. The goal is to avoid silently repainting stale/offscreen tooltip roots
when switching from toolbelt Piastre to inventory Piastre. It still does not
touch inventory slots, item counts, saves, real status effects, rewards, or map
markers.

Current controls:
PTD v0.75.1 registers no runtime hotkeys. Use the Windrose/UE console or the
Workbench dashboard command bridge only. Older F-key notes are historical and
should not be followed for current testing.

In-game console:
Open the Windrose/UE console and type:

ptd help

Current smoke-test commands:
ptd ping      - prove the console path is alive and log a command event
ptd cockpit   - show loaded state, safety, evidence, and next commands
ptd session X - label this test run; add reset to clear trigger/buff evidence
ptd reset     - clear volatile Conquistador, Rum, and local buff evidence; paint blocks until refreshed
ptd triggers  - show trigger targets, Rum/Conquistador freshness, local buff state, paint gate, and last status signal
ptd helm      - disabled after the v0.57 crash; logs disabled-after-crash only
ptd effects   - manual trigger prep; safe shallow Character Info effects scout
ptd drunk     - active Rum Bottle long-effect/status tooltip scout; starts/refreshes the Rum Delusion buff
ptd buff      - show the PTD-local timed buff state and remaining seconds
ptd piastre   - diagnostic Piastre tooltip watch; skips stale painted roots and stops after first successful paint
ptd guinea    - matching Guinea control watch; stops after first successful paint
ptd cue piastre 5 - delayed hover cue; close console and hover Piastre before it fires
ptd piastre 5 - shorthand delayed Piastre cue for hover testing without hotkeys
ptd handoff   - print compact status and Workbench handoff markers

Reference and evidence helpers:
ptd status    - show current mod state, last scan, paint result, and log path
ptd goals     - show goals for this loaded build and known loaded companions
ptd route     - show the recommended evidence route
ptd mark X    - add a timestamped marker before or after an in-game action
ptd currency  - show promoted Piastre/Guinea item paths and safety gates
ptd research  - show static research targets behind tooltip/equipment/status routes
ptd config    - show key safety/config toggles plus currency lore status
ptd safe      - show mutation/safety switches
ptd stop      - stop the treasure hunt watch

Lab-only or legacy-compatible commands:
ptd paint     - requires fresh Conquistador trigger or active Rum buff by default
ptd hunt      - broad Piastre/Guinea watch; prefer ptd piastre for current smoke
ptd equipment - focused equipment marker
ptd panel     - equipment panel scout
ptd classes   - deep diagnostic class/function hunt
ptd now/next/awesome - cockpit aliases kept for older notes and quick typing

PTD command bridge allowlist still accepts the old command names for compatibility,
but the Workbench and README should prefer the current smoke path first.
`ptd helm` is accepted only to record that the v0.57 direct equipment property
walk is disabled after a crash. It does not read helmet fields and does not
change paint gating.

Previous runtime proof:
The v0.62.1 console-only route passed with `ptd_v062_rum_narrow`.
`ptd drunk` found the Rum Bottle long-effect tooltip with
`mode=long-effect-focused`, `path_candidates=4`, `text_reads=4`, `reports=2`,
and `stopped_early=true`. Paint stayed blocked because the Conquistador trigger
was not refreshed, and no display/icon paint occurred.

Design requirement:
The Rum Bottle trigger should behave like a food status effect. It is
runtime-only, short-lived, cleared by reset/session reset, and naturally gone
after logoff or game restart. PTD must not restore that trigger from logs,
dashboard files, manifests, or save data.

Current implementation:
v0.75.1 keeps the v0.70 Rum surface guard, the v0.72 delayed hover cue, the funny
`false_treasure_directions` message module, and the v0.69 proof baseline. `ptd
drunk` can start or refresh the `local_timed_buff` for 120 seconds only when it
sees the active Rum Bottle long-effect/status tooltip. The ordinary Rum Bottle
inventory item tooltip and the combat HUD icon should not start the local buff.
This tuning pass keeps the v0.74 two-root/two-paint route but adds stale-root
trace and skip evidence so the inventory Piastre pass can be judged separately
from old/offscreen tooltip roots.
The underlying Rum tooltip
evidence still has its own 60-second freshness window, so the local buff is the
only thing that carries the delusion forward after the original visible effect
scan. Paint is allowed from Rum only while that local buff is active; after
expiry it blocks with an expired-buff reason. While active, the treasure module
can give fake dig directions on Piastre or Guinea tooltips, but it does not
spawn treasure, reveal map markers, create dig spots, grant rewards, or write
saves. `ptd reset` and
`ptd session <label> reset` clear Rum, Conquistador, and local buff evidence
together. This is still display-only tooltip paint; it does not edit real
status effects, inventory, saves, toolbar slots, or item counts.

Current v0.65 runtime proof:
Session `ptd_v065_buff` confirmed the PTD-local timed-buff path. The first
Piastre attempt before Rum evidence blocked with `reason=trigger-not-observed`,
`display_paint skipped`, and `icon-count-paint skipped`. Then `ptd drunk`
observed the Rum Bottle long-effect tooltip with `path_candidates=7`,
`text_reads=7`, `reports=2`, and `stopped_early=true`, refreshing
`local_timed_buff` from `10:12:29` to `10:13:29`. While active, `ptd triggers`
reported `reason=rum-delusion-buff-active`, and `ptd piastre` painted the live
tooltip with `display_paints=2`, `icon_paints=0`, then disarmed after paint.
After expiry, `ptd buff` showed `state=expired`, and Piastre blocked with
`reason=rum-delusion-buff-expired`. The perf capture found the Windrose process
through the active and expired windows, recorded no not-responding samples, no
memory growth, stable thread counts, and Brian reported no noticeable
performance impact during the v0.65 timed-buff test.

Supporting v0.63/v0.64 runtime proof:
Session `ptd_v063_rum_gate` confirmed the drinking route. After
`ptd session ptd_v063_rum_gate reset`, hovering Piastre and running
`ptd piastre` blocked with `blocked-trigger-gate`, `display_paints=0`, and
`icon_paints=0`. Then `ptd drunk` observed the visible Rum Bottle long-effect
tooltip with `mode=long-effect-focused`, `path_candidates=4`, `text_reads=4`,
`reports=2`, and `stopped_early=true`. The Rum trigger armed with
`source=rum_long_effect`, `reason=rum-long-effect-fresh`, `expires_in=60`, and
`food_status_runtime_only=true`. The allowed Piastre pass painted the live
tooltip only, stopped after the first paint window, and ended with
`display_paints=2`, `icon_paints=0`, while the Conquistador trigger stayed
reset/missing.

Historical v0.63 repro route:

ptd ping
ptd cockpit
ptd session ptd_v063_rum_gate reset
hover Piastre with no Rum trigger and run ptd piastre
drink/use Rum Bottle in-game
open Inventory status buffs or Character Status effects, hover the Rum Bottle tooltip
ptd drunk
ptd triggers
ptd mark rum_long_effect_seen
or
ptd mark rum_long_effect_missing
ptd cockpit
ptd handoff

Expected result: the first Piastre attempt blocks with zero paints. Then
`ptd drunk` reports `mode=long-effect-focused`, `path_candidates`,
`text_reads`, `rum-long-effect-candidate observed=true`, and `rum_long_effect
observed=true` if the Rum Bottle long-effect tooltip is visible. The paint gate
should show `source=rum_long_effect`, `reason=rum-long-effect-fresh`,
`food_status_runtime_only=true`, and a 60-second TTL before the second Piastre
attempt paints exactly one visible tooltip.
The combat HUD Rum Bottle icon alone does not count as the tooltip-text surface;
record Inventory-buff tooltip or Character-Status tooltip as the tested surface.
`ptd helm` stays disabled-after-crash if run separately; it is not part of the
trigger gate.

Confirmed TTL proof:
Session `ptd_v064_ttl` confirmed the 60-second expiry boundary. The final timer
started from a second `ptd drunk` at `09:15:15`. `ptd triggers` then showed Rum
fresh at `age_seconds=17`, nearly expired at `age_seconds=58`, stale at
`age_seconds=76` with `expires_in=0`, and a later Piastre attempt blocked with
`reason=rum-long-effect-stale`, `display_paints=0`, and `icon_paints=0`.

Verified session label:

ptd session ptd_v064_ttl reset

Running `ptd drunk` again refreshes the timer. That is useful for the future
timed-buff direction, but a TTL proof should measure expiry from the most recent
Rum observation.

Completed v0.66.1 test route:
Start the CPU/memory watcher from the repo root before the gameplay pass:

powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v0661_msg_pool -DurationSeconds 300

Then run:

ptd ping
ptd cockpit
ptd session ptd_v0661_msg reset
hover Piastre with no Rum buff and run ptd piastre
drink/use Rum Bottle in-game
open Inventory status buffs or Character Status effects, hover the Rum Bottle tooltip
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active and run ptd piastre
wait more than 90 seconds without ptd drunk
ptd buff
ptd triggers
ptd cockpit
ptd handoff

Expected result: the first Piastre attempt blocks with zero paints. `ptd drunk`
prints `local_timed_buff state=active`, `ttl_seconds=90`, `remaining_seconds`
near 90, `source=rum_long_effect`, and `food_status_runtime_only=true`. The
active-buff Piastre attempt paints the live tooltip, logs a TimedBuff
`rum_delusion_default` message selection with `currency-lore
timed-buff-message`, and stops after the first successful paint. After more
than 90 seconds, `ptd buff` / `ptd triggers` should show the
local buff expired and Rum-based paint should block until `ptd drunk` observes a
visible Rum Bottle tooltip again.

If a connected-mod `CurrencyLoreMarketState.txt` direct message is still
present from Whale or another provider, record it in `ptd config` / `ptd
handoff` and clear or ignore that bridge state before judging whether the
`rum_delusion_default` TimedBuff pool won the v0.66.1 route.

Observed v0.66 result: session `ptd_v066_msg` proved the 90-second local timer,
blocked/no-buff path, one stop-after-first Piastre tooltip paint, and
expired-buff block. It did not prove the intended message source because the
painted message came from the fallback AmountTier pool. v0.66.1 fixes that
message-pool matching bug; the follow-up route below passed.

Observed v0.66.1 result: session `ptd_v0661_msg` proved the fixed message
source. The blocked/no-buff Piastre attempt stayed blocked. `ptd drunk` found
the visible Rum Bottle long-effect tooltip with `path_candidates=4`,
`text_reads=4`, `reports=2`, and `stopped_early=true`. Active Piastre paint
logged `currency-lore timed-buff-message` with
`id=rum_delusion_time_remaining`, `buff_name=Rum_Delusion`, and
`remaining_seconds=76`; the visible tooltip showed "Rum Delusion has 76 seconds
left to lie." The pass remained display-only with `display_paints=2`,
`icon_paints=0`, `no_inventory_writes=true`, and stop-after-first disarm.
The paired sampler reported no Windows not-responding samples and no memory
growth, but Brian reported lag that was hard to track and a clunky feel. Next
direction: tune tooltip-paint clunk before adding new trigger types.

Runtime-confirmed v0.67 low-clunk route:
v0.67 keeps the proven Rum Delusion message source and changes only the active
tooltip-paint workload. It stops the UI scan after the first target tooltip root
by default, caps display paint to one tooltip amount widget, and performs only
one delayed display repaint at 150ms. Session `ptd_v067_clunk` proved
`ui scout complete ... scanned=640 stopped_early=true max_roots=1`,
`display_paints=1`, one `display-repaint delay_ms=150`, `icon_paints=0`, and
disarm after paint. Brian reported no noticeable lag.

powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v067_low_clunk -DurationSeconds 300

ptd ping
ptd cockpit
ptd session ptd_v067_clunk reset
hover Piastre with no Rum buff and run ptd piastre
drink/use Rum Bottle in-game
open Inventory status buffs or Character Status effects, hover the Rum Bottle tooltip
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active and run ptd piastre
record feel immediately: tooltip delay, input freeze, stutter, or no noticeable change
ptd cockpit
ptd handoff

Observed result: the reset/no-buff Piastre attempt blocked with
`blocked-trigger-gate`, zero display paints, and zero icon paints. `ptd drunk`
then observed the visible Rum Bottle long-effect tooltip with
`path_candidates=4`, `text_reads=4`, `reports=2`, and `stopped_early=true`,
refreshing the PTD-local `Rum Delusion` buff for 90 seconds. Active Piastre
paint selected the `rum_delusion_default` TimedBuff message
`rum_delusion_time_remaining`, painted one tooltip amount widget, performed one
150ms repaint, and stayed display-only. The paired performance capture found
the Windrose process for all 177 samples, Windows reported 0 not-responding
samples, memory did not grow, and Brian reported no noticeable lag.

Prepared v0.75.1 inventory-surface visibility route:

powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v075_surface_guard -DurationSeconds 300

ptd ping
ptd cockpit
ptd session ptd_v075_surface reset
hover Piastre with no Rum buff and run ptd piastre
hover the ordinary Rum Bottle inventory item tooltip and run ptd drunk
ptd buff
ptd triggers
drink/use Rum Bottle in-game
open Inventory status buffs or Character Status effects, hover the active Rum Bottle effect tooltip
ptd drunk
ptd buff
ptd triggers
toolbelt pass: run ptd cue piastre 5, close the console, hover toolbelt Piastre, and keep Windrose focused
if visible, take a screenshot and then run ptd mark screenshot_toolbelt_visible
inventory pass: run ptd cue piastre 5 again, close the console, hover inventory Piastre, and keep Windrose focused
if visible, take a screenshot and then run ptd mark screenshot_inventory_visible
if not visible, run ptd mark screenshot_visible_missed
record whether the message was visible on each surface plus feel/readability
ptd cockpit
ptd handoff

Expected v0.75.1 result: the blocked/no-buff path still blocks, the ordinary Rum
Bottle inventory tooltip still does not start Rum Delusion, and the active Rum
Bottle status/effect tooltip still starts the PTD-local 120-second buff. The
toolbelt Piastre control should remain visibly painted. The inventory Piastre
pass should either visibly paint or log why it did not: `target-tooltip-root`
with `root_id`/`surface_hint`, `target-tooltip-root-skip
reason=already-painted`, or `display-paint skipped reason=no-fresh-tooltip-root`.
The route remains display-only with `icon_paints=0`, no hotkeys, no inventory
mutation, no save writes, and no status-effect mutation.

Historical v0.74 visible-paint narrowing route:

powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v074_paint_tuning -DurationSeconds 300

ptd ping
ptd cockpit
ptd session ptd_v074_tune reset
hover Piastre with no Rum buff and run ptd piastre
hover the ordinary Rum Bottle inventory item tooltip and run ptd drunk
ptd buff
ptd triggers
drink/use Rum Bottle in-game
open Inventory status buffs or Character Status effects, hover the active Rum Bottle effect tooltip
ptd drunk
ptd buff
ptd triggers
run ptd cue piastre 5, close the console, hover Piastre, and keep Windrose focused
optional shorthand: ptd piastre 5
if the painted tooltip is visible, take a screenshot while it is open
after the hover test, run ptd mark screenshot_toolbelt_visible, ptd mark screenshot_inventory_visible, or ptd mark screenshot_visible_missed
record whether the message was visible plus feel/readability
ptd cockpit
ptd handoff

Screenshot evidence:
Use the screenshot only to prove what was visible to the player. Raw images stay
local-only, normally in the Steam screenshot folder or a local Workbench session
screenshots folder, and should not be committed with the mod. The useful
tracked evidence is the screenshot label, tested surface, visible/not-visible
result, and matching `ptd mark screenshot_*` log marker.

Expected result: the first Piastre attempt blocks. The ordinary Rum Bottle item
tooltip negative check should leave `rum_long_effect=not-found`,
`inventory_item_tooltip_allowed=false`, and no active local buff. After Rum is
used, `ptd drunk` should accept only the active effect tooltip and print
`local_timed_buff state=active`, `ttl_seconds=120`, `source=rum_long_effect`,
`required_surface=long-effect-tooltip`, and `food_status_runtime_only=true`.
Each active-buff Piastre command may paint up to two live tooltip amount widgets, logs a
TimedBuff `false_treasure_directions` message, logs `delayed-paint armed` and
`delayed-paint firing` for the cue path, runs repaints at 0, 150, 300, and
600ms, keeps `icon_paints=0`, and stops after the first successful paint tick.
The module gives fake treasure directions only; it does not spawn treasure,
reveal map markers, grant rewards, or write save data.

Observed v0.69 result: session `ptd_v069_msg` proved the blocked/no-buff Piastre
path first, then active Rum Delusion Piastre paint from
`false_treasure_directions` with `display_paints=1`, `icon_paints=0`, one 150ms
repaint, and handoff while `paint_gate=allowed`.

Prepared v0.68 feel-window route:

powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v068_feel_window -DurationSeconds 360

ptd ping
ptd cockpit
ptd session ptd_v068_feel reset
hover Piastre with no Rum buff and run ptd piastre
drink/use Rum Bottle in-game
open Inventory status buffs or Character Status effects, hover the Rum Bottle tooltip
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active and run ptd piastre
wait about 60 seconds without ptd drunk
ptd buff
ptd triggers
hover Piastre again while the same local_timed_buff is active and run ptd piastre
record feel immediately: tooltip delay, input freeze, stutter, or no noticeable change
ptd cockpit
ptd handoff

Expected result: the first Piastre attempt blocks. `ptd drunk` prints
`local_timed_buff state=active`, `ttl_seconds=120`, `source=rum_long_effect`,
and `food_status_runtime_only=true`. Each active-buff Piastre command paints
one live tooltip amount widget, logs a TimedBuff `rum_delusion_default`
message, runs one 150ms repaint, keeps `icon_paints=0`, and stops after the
first successful paint. The second active-buff Piastre command proves the
longer player-feel window without refreshing Rum evidence.

Runtime-confirmed v0.65 test route:

powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v065_timed_buff -DurationSeconds 420

ptd ping
ptd cockpit
ptd session ptd_v065_buff reset
hover Piastre with no Rum buff and run ptd piastre
drink/use Rum Bottle in-game
open Inventory status buffs or Character Status effects, hover the Rum Bottle tooltip
ptd drunk
ptd buff
ptd triggers
hover Piastre while local_timed_buff is active and run ptd piastre
wait more than 60 seconds without ptd drunk
ptd buff
ptd triggers
ptd cockpit
ptd handoff

Observed result: session `ptd_v065_buff` matched this route. The no-buff Piastre
attempt blocked, Rum Bottle tooltip evidence started the 60-second
`local_timed_buff`, active-buff Piastre painted the visible tooltip only, and
expired-buff Piastre blocked. CPU/memory capture showed no not-responding
samples and no memory growth, and the player-feel note was: "No noticeable
performance impact felt during v0.65 timed-buff test."

Long inventory/equipment screen observation:
If you stay in inventory/equipment for a long time, then return to normal play,
world time may catch up quickly. Day/night brightness and weather indicators
can change rapidly. Treat that as environment evidence, not proof that PTD
changed gameplay state. For long UI evidence passes, run
`ptd mark before_inventory_hold` before waiting and
`ptd mark after_inventory_exit` after returning to play, then record the
approximate UI duration plus time-of-day/brightness/weather before and after.

Historical v0.20 behavior before v0.62.1 removed runtime hotkeys:
1. Registered one hotkey, F4 by default.
2. When pressed, scans TextBlock UI widgets only.
3. Checks only live tooltip item-name text for Piastre or Guinea.
4. Avoids the old broad context logging by default.
5. Gives Piastre and Guinea text matches their own target budget.
6. If Piastre/Guinea text is found in a live tooltip, tries to set that same
   tooltip's sibling amount text widget to the configured lore tooltip string,
   or the old full-stack display number when lore is disabled.
7. Repaints the same tooltip amount a few times over 600 ms in case the game
   redrew the count immediately after F4.
8. Replaces the old broad icon-count painter with a guarded slot badge painter
   that only arms after a live matching tooltip is found and skips ambiguous
   badge candidates.
9. Optionally prints a tiny property-name catalog only if explicitly enabled in
   Scripts\config.txt.

What v0.71 includes:

1. Keeps the runtime-confirmed v0.70 Rum surface guard.
2. Keeps one target tooltip root and one display paint.
3. Changes the delayed repaint list from one 150ms repaint to 150, 500, and
   1000ms on the same already-painted tooltip widget.
4. Does not add scans, automatic polling, hotkeys, inventory writes, save
   writes, real status effects, real treasure, map markers, or rewards.
5. The test question is player-facing: does the message become easier to see on
   the first active Piastre command?

What v0.70 includes:

1. Keeps the runtime-confirmed v0.69 false treasure directions module and the
   v0.67/v0.68 low-clunk tooltip-paint defaults.
2. Makes the Rum route explicit: `ptd drunk` should start or refresh Rum
   Delusion only from the active Rum Bottle long-effect/status tooltip.
3. Records `required_surface=long-effect-tooltip` and
   `inventory_item_tooltip_allowed=false` in logs, cockpit, triggers, handoff,
   and route output.
4. Adds a negative test step for the ordinary Rum Bottle inventory item tooltip,
   which should not start the local buff by itself.
5. Adds more false-treasure message variety while keeping the module
   display-only. It gives fake directions and never spawns, marks, reveals,
   rewards, saves, moves, or edits treasure.

What v0.69 includes:

1. Adds the `false_treasure_directions` theme pack as the first funny
   treasure-directions module.
2. Gives that theme higher priority than `rum_delusion_default` while Rum
   Delusion is active so the test can prove the module wins selection.
3. Keeps the v0.67/v0.68 low-clunk defaults: one target tooltip root, one
   display paint, and one 150ms repaint.
4. Keeps the PTD-local Rum Delusion buff at 120 seconds and uses manual
   `ptd piastre` commands to sample opening, mid-window, and late-window
   messages without adding automatic repaint loops.
5. Keeps the module display-only. It gives fake directions and never spawns,
   marks, reveals, rewards, saves, moves, or edits treasure.

What v0.68 includes:

1. Keeps the v0.67 low-clunk defaults: one target tooltip root, one display
   paint, and one 150ms repaint.
2. Sets RUM_DELUSION_TIMED_BUFF_SECONDS=120 for a longer player-feel window.
3. Expands the rum_delusion_default TimedBuff message pack with opening,
   mid-window, and late-window lines.
4. Keeps all trigger detection manual and bounded; no new detector type,
   hotkey, automatic polling, save mutation, inventory mutation, or real
   status-effect mutation is added.

What v0.67 included:

1. Keeps the v0.66.1 message-pool fix and Rum Delusion timed-buff route.
2. Sets MAX_TOOLTIP_ROOTS=1 and STOP_UI_SCAN_AFTER_TARGET_ROOTS=true.
3. Sets MAX_DISPLAY_PAINTS=1.
4. Sets DISPLAY_PAINT_RETRY_MS=150.
5. Adds status/cockpit/config/log markers for scan count and early-stop state.

What v0.66.1 included:
1. No runtime hotkeys are registered. Testing uses `ptd` console commands or
   Workbench dashboard bridge commands only.
2. The raw Rum Bottle long-effect evidence stays on its proven 60-second
   freshness window, but `RUM_DELUSION_TIMED_BUFF_SECONDS=90` gives the
   PTD-local Rum Delusion buff a longer player-feel window.
3. The tracked `rum_delusion_default` theme adds short TimedBuff Piastre and
   Guinea messages for the active Rum Delusion window.
4. Currency lore now recognizes `TimedBuff` priority, the `rumDelusion` pool,
   `localTimedBuffState` conditions, and `{buffName}` / `{remainingSeconds}`
   placeholders.
5. Non-tier message pools such as `rumDelusion` no longer inherit fake
   amount-tier filters during normalization.
6. `ptd route`, `ptd goals`, `ptd config`, startup safety markers, and handoff
   output report the 90-second local buff window for the v0.66.1 test.
7. The test route is still manual, bounded, display-only, and
   stop-after-first-paint. It does not add automatic scans, hotkeys, inventory
   mutation, status-effect mutation, save writes, item-count writes, or badge
   painting.

What v0.65 included:
1. No runtime hotkeys are registered. Testing uses `ptd` console commands or
   Workbench dashboard bridge commands only.
2. `ptd drunk`, `ptd alcohol`, and `ptd drink` still run only when manually
   called.
3. The scout now path-filters to the long-effect tooltip surface before reading
   live text, reducing the broad text-read cost seen in v0.61.
4. The scout still promotes the observed `WBP_LongEffectsPanel_C` /
   `WBP_LongEffectEntity_C` / `WBP_Tooltip_Item_C` Rum Bottle text into a
   `rum_long_effect` candidate.
5. It records `rum-long-effect-candidate`, `rum_long_effect`, `mode`,
   `path_candidates`, `text_reads`, `stopped_early`, and existing
   `drunk-status-*` markers for Workbench Copy + Prepare Analysis.
6. Fresh `rum_long_effect` evidence is wired to the paint gate as an alternate
   PTD-local timed buff source for 60 seconds.
7. `ptd reset` and `ptd session <label> reset` clear Rum and Conquistador
   trigger evidence plus the local timed buff together.
8. `ptd buff`, `ptd triggers`, `ptd cockpit`, `ptd status`, `ptd config`,
   `ptd safe`, and `ptd handoff` report the local timed buff fields:
   name, state, source, started_at, expires_at, remaining_seconds, ttl_seconds,
   refresh_count, and last_refresh_reason.
9. Session `ptd_v065_buff` runtime-confirmed the no-buff block, active-buff
   display-only Piastre paint, expired-buff block, no not-responding samples,
   and no noticeable player-felt performance impact.

What v0.62.1 included:
1. No runtime hotkeys are registered. Testing uses `ptd` console commands or
   Workbench dashboard bridge commands only.
2. `ptd drunk`, `ptd alcohol`, and `ptd drink` still scout visible
   alcohol/drunk surfaces only when manually run.
3. The scout path-filters to the long-effect tooltip surface before reading
   live text, reducing the broad text-read cost seen in v0.61.
4. The scout promotes the observed Rum Bottle tooltip text into a
   `rum_long_effect` candidate.
5. It records `rum-long-effect-candidate`, `rum_long_effect`, `mode`,
   `path_candidates`, `text_reads`, `stopped_early`, and existing
   `drunk-status-*` markers for Workbench Copy + Prepare Analysis.
6. The rum long-effect scout was not wired to the paint gate yet. It logged
   `gated_for_paint=false` and left Conquistador trigger evidence unchanged.

What v0.62 included:
1. `ptd drunk`, `ptd alcohol`, and `ptd drink` still scout visible
   alcohol/drunk surfaces only when manually run.
2. The scout now path-filters to the long-effect tooltip surface before reading
   live text, reducing the broad text-read cost seen in v0.61.
3. The scout still promotes the observed `WBP_LongEffectsPanel_C` /
   `WBP_LongEffectEntity_C` / `WBP_Tooltip_Item_C` Rum Bottle text into a
   `rum_long_effect` candidate.
4. It records `rum-long-effect-candidate`, `rum_long_effect`, `mode`,
   `path_candidates`, `text_reads`, `stopped_early`, and existing
   `drunk-status-*` markers for Workbench Copy + Prepare Analysis.
5. The rum long-effect scout is not wired to the paint gate. It logs
   `gated_for_paint=false` and leaves Conquistador trigger evidence unchanged.
6. The current test route is `ptd_v062_rum_narrow`; use `ptd effects` only as a
   separate Conquistador comparison route.

What v0.59 includes:
1. Trigger observations expire after 60 seconds. `ptd reset` and
   `ptd trigger reset` clear volatile trigger evidence, and
   `ptd session <label> reset` starts a labeled test with a clean gate.
2. `ptd cockpit`, `ptd triggers`, `ptd status`, and `ptd handoff` report
   trigger freshness, age_seconds, expires_in, and ttl_seconds.
3. Connected mods can provide message= or directMessage= through
   CurrencyLoreMarketState.txt for display-only currency tooltip lore.
4. `ptd equipment` is now a marker-only read-only equipment check after v0.20 froze during
   deep equipment probing.
3. It follows the local player to R5PlayerEquipment and prints only short
   controller, pawn, equipment, and array summary markers.
3. `ptd panel` reports equipment panel presence and custom slot/widget class counts after
   v0.21 froze during widget text/candidate probing.
4. `ptd panel` separately finds live WBP_PlayerEquipment_Panel_C objects and scans child
   widgets whose full paths live under those equipment panel instances.
5. `ptd panel` includes custom slot widgets such as WBP_InventorySlot_Default_C,
   WBP_InventorySlot_Base_C, WBP_VirtualSlot_C, and WBP_Inventory_Item_C.
6. `ptd panel` also prints a capped head/tail global sample plus the likely equipment
   index window because the screenshot plus v0.25 class_total=56 suggests armor
   starts around index 41.
7. `ptd effects` is a bounded read-only Character Info effects/stat text scout for visible
   statuses such as Hunger, Conquistador, and Bulwark.
8. `ptd effects` groups name/description/count/duration text under the same parent
   WBP_CharacterBuff_C or WBP_CharacterBuffDescription_C instance and prints
   `status-effect-row` lines.
9. `ptd effects` no longer inspects grouped row identity fields by default after a crash
   during the deeper status/effects path.
10. `ptd effects` no longer runs the focused buff-widget pass by default after a crash
    during ST_CharacterBuff probing.
11. `ptd classes` remains a read-only deep diagnostic class/function hunt for equipment,
    head slot, slot, and item names. It is not part of normal smoke tests.
12. The v0.57 `ptd helm` direct equipment property walk is disabled after it
    crashed Windrose immediately after reaching the live R5PlayerEquipment
    object. Keep helmet-only trigger work out of live equipment property reads
    until a safer static/UI route exists.
12. `ptd panel` no longer runs the noisy broad UI/view-model scan after the panel scan.
13. `ptd equipment` no longer recursively walks the full 267-entry EquipmentSlotsView array
   or prints nested focused-value/equipment-value blocks.
14. `ptd panel` no longer reads widget text values or nested candidate fields.
15. `ptd effects` disables the ST_CharacterBuff struct field probe by default.
16. The old deep probes remain config-gated for lab-only work, not normal tests.
17. File logging writes PirateTreasureDelusion.log next to main.lua using the
    script directory path and prints a file-log enabled/failed startup marker.
18. The `ptd` console interface exposes the current smoke path first, then
    keeps status/config/reference commands and bounded scout commands available
    for manual lab work through the in-game console.
19. `ptd status` prints a compact status summary to the UE4SS console/log.
20. `ptd ping`, `ptd route`, `ptd session`, `ptd mark`, and `ptd handoff`
    emit stable console-event/console-mark/console-handoff markers for
    Workbench log review.
21. `ptd goals` prints the current loaded build's testing goals and emits
    console-goals markers so the Workbench handoff preserves why the run exists.
22. `ptd goals` also reads the enabled UE4SS mod list and adds known Workbench
    companion goals for loaded mods such as Every ship is a Whale, Boarding
    Completion Scout, and TradeNetworkScout.
23. Runtime hotkeys are removed in v0.62.1; no no-console fallback key is
    registered in testing builds.
24. ConsoleEnablerMod owns visible console access; PTD uses only the `ptd`
    command surface.
25. `ptd effects` is shallow by default and should not touch struct fields.
26. `ptd cockpit`, `ptd now`, `ptd awesome`, and `ptd next` print the loaded
    build, enabled mod list, safety posture, last evidence, and the next best
    in-game commands for the current run.
27. `ptd handoff` now preserves `console-cockpit` lines for Workbench analysis.
28. The cockpit safety line reports `effects_mode=shallow-safe` when the
    crash-prone row-field, buff-widget, and struct effects probes are disabled.
29. The dashboard can send allowlisted console commands through
    Scripts\dashboard-command.txt. PTD polls that file, executes only the
    allowlisted commands, and writes Scripts\dashboard-command-ack.txt.
30. The dashboard bridge still includes the bounded live UI scan/action
    commands `paint`, `equipment`, `panel`, `effects`, and `classes` for
    compatibility, but current smoke tests should prefer `drunk`, `triggers`,
    manual `effects`, and the focused `piastre`/`guinea` watch commands.
31. The Workbench dashboard keeps one pending bridge command at a time. It will
    not replace an unacknowledged command unless the user deliberately clears it.
32. The Workbench Asset Research Request dossier confirmed the main inventory
    tooltip target as WBP_Tooltip_Item_C with txt_ItemName and txt_Amount.
33. `ptd paint` focus/paint filters now include WBP_Tooltip_Item, WBP_Currency_Item,
    txt_ItemName, and txt_Amount so tooltip paint evidence follows the static
    UI asset names more directly.
34. `ptd research` prints the current local research dossier path plus the
    static tooltip, currency, equipment, and status UI targets to the console
    and log as `console-research` markers.
35. The Workbench dashboard command list now puts the current
    `ptd_v062_rum_narrow` route first and keeps older scout
    commands as lab-only compatibility choices.
36. `ptd hunt` arms a short safe treasure watch that repeats the same guarded
    display-paint scan while you hover Piastre or Guinea.
37. `ptd stop` disarms the treasure watch. The watch logs `treasure-hunt`
    armed/tick/disarmed markers and keeps all treasure changes UI-text only.
38. `ptd piastre` arms the same watch with a Piastre-only tooltip-root filter,
    so the next smoke pass cannot accidentally count a Guinea hover as a
    Piastre pass.
39. `ptd guinea` keeps a matching Guinea-only control command after the v0.48
    Guinea proof.
40. `ptd currency` prints the promoted currency target dossier: exact Piastre
    and Guinea `itemParams`, the `count` quantity field, player/ship inventory
    surfaces, recipe leads, and the no-mutation safety gate.
41. `ptd handoff` now preserves `console-currency` lines so Workbench analysis
    sees the strengthened currency context without needing raw save dumps.
42. Agent Edit read-only collection enriched both Piastre and Guinea with
    `maxStackSize=9999`, so the display paint value matches researched item
    max-stack metadata.
43. The v0.50 Piastre-focused watch is runtime-confirmed: the `piastre_hunt`
    pass painted all 15 ticks, ended with `item=piastre target=4 roots=4
    display_paints=4`, preserved `console-currency`, kept `icon_paints=0`,
    and logged `no_inventory_writes=true`.
44. v0.51 adds guarded slot badge painting. It reads the pre-paint tooltip
    amount, looks for one visible inventory slot count with the same number,
    paints that badge to 9999, and skips with an `ambiguous` marker if more
    than one candidate matches. After the first Piastre smoke crash, this path
    remains disabled by default.
45. v0.53 upgrades the tooltip paint into CurrencyLoreTooltipFramework. It
    loads settings plus theme packs from Config\CurrencyLoreTooltip, supports
    message objects, weights, cooldowns, market/timing conditions, placeholders,
    activeThemeIds, and the Harbor Ledger community example. The old
    CurrencyLoreTooltipMessages.json file remains a legacy fallback.
46. v0.54 added a trigger registry. The active target is
    Conquistador's Helmet with its item path, item tag, head slot tag, and
    proven Conquistador/Bulwark Character Info status-row signal.
47. `ptd effects` records whether that shallow status-row signal is currently
    observed, and `ptd triggers` prints the registry plus the latest result.
48. v0.55 gates Piastre/Guinea tooltip paint on that observed trigger by
    default. If the trigger is missing, `ptd paint` and the treasure watches
    log `blocked-trigger-gate` instead of scanning or painting.
49. Trigger-gated paint still does not touch saves, inventory slots, stack
    counts, item data, prices, or recipes.
50. Route/docs now call out long inventory/equipment holds: mark before and
    after the hold, then record rapid day/night brightness or weather catch-up
    as environment evidence separate from PTD behavior.
51. v0.56 makes the treasure watch low-impact by default:
    `TREASURE_HUNT_STOP_AFTER_PAINT=true`, so `ptd piastre`, `ptd guinea`, and
    `ptd hunt` disarm after the first successful tooltip paint. Longer repeated
    watch behavior stays available only as deliberate lab config.
52. `ptd effects` remains manual test prep. The v0.55 toolbelt performance pass
    showed it can visibly freeze the UI for about two seconds, so it should not
    become a normal gameplay-time trigger refresh. The v0.65 local timed-buff
    route avoided that broad status scan during normal paint and had no
    noticeable player-felt performance impact in the timed-buff proof.
53. v0.56.1 is command-surface cleanup only: command handlers stay available,
    while `ptd help`, `ptd route`, cockpit next steps, README docs, and the
    Workbench dropdown point at the current low-impact smoke path first.
54. v0.57 attempted `ptd helm`, a read-only direct helmet identity scout, but
    the live equipment property walk crashed Windrose immediately after reaching
    R5PlayerEquipment. v0.57.1 through v0.62 keep `ptd helm` as a
    disabled-after-crash marker only. Helmet-only trigger work must move to
    static, UI-only, or save/editor evidence before any future promotion.

What v0.20 does not do:
- No inventory mutation.
- No stack-count mutation.
- No save mutation.
- No hooks.
- No startup scanning.
- No broad actor scan.
- No inventory/save mutation; guarded slot badge display text stays disabled by
  default after the v0.51 Piastre crash.

Install:
1. Copy this folder to:
   Windrose\R5\Binaries\Win64\ue4ss\Mods\PirateTreasureDelusion

2. Edit:
   Windrose\R5\Binaries\Win64\ue4ss\Mods\mods.txt

3. Add:
   PirateTreasureDelusion : 1

4. Start Windrose and load your world.

5. Open inventory, trade, chest, or another screen where money/treasure counts
   are visible.

6. For the next direct-helmet proof, run `ptd session ptd_helmet_identity_v057`,
   equip the Conquistador helmet, open inventory/equipment, and run `ptd helm`.
   Use `ptd effects` only as a comparison against the older status/effect route.

7. Copy/export UE4SS.log and search for:
   [PirateTreasureDelusion]

Head equipment scout:
1. Start Windrose and load your world.
2. Run `ptd session ptd_helmet_identity_v057`.
3. Equip the Conquistador helmet. If practical, avoid the full set so helmet
   identity stays separate from the set-bonus status effect.
4. Open inventory/equipment and run `ptd helm`.
5. Run `ptd triggers` to compare direct helmet identity with the older
   status/effect observation.
6. Use `ptd effects` only as an optional comparison pass from the Character Info
   screen. It can visibly stall the UI.
7. Rerun `ptd equipment`/`ptd panel` only if the direct helm scout needs extra
   equipment screen context.
8. Update/copy UE4SS.log and search for:
   helmet-identity
   helmet-identity-candidate
   head-trigger-candidate
   trigger-observed
   console-triggers
   focused equipment scout
   equipment panel widget-tree scout
   equipment-widget-global
   status/effects ui scout
   status-effect-ui-text
   status-effect-row
   status-row-field-scout skipped
   status-buff-widget-scout skipped

Deep diagnostic:
`ptd classes` is no longer a normal smoke-test step. Use it only when a new
class/function search is explicitly needed. The current Conquistador/effects
route is covered by `ptd triggers` and `ptd effects`; the new direct identity
route is covered by `ptd helm`. Item and currency context is supplied by FModel
exports, Character Editor catalogs, and currency research.

Stack-size display text:
The visible number is controlled in Scripts\config.txt:

PIASTRE_FULL_STACK_TEXT=9999
GUINEA_FULL_STACK_TEXT=9999

These are UI-only display numbers. The local WindrosePlus item catalog lists
both Piastre and Guinea with `maxStackSize=9999`.

Activation:
The current test is console-command-driven and trigger-gated. The Conquistador trigger
must be observed before painting treasure counts unless
`TRIGGER_REQUIRE_FOR_PAINT=false` is set for a deliberate lab pass.
Focused treasure watches also stop after the first successful paint unless
`TREASURE_HUNT_STOP_AFTER_PAINT=false` is set for a deliberate lab pass.

Removal:
Remove or disable:

PirateTreasureDelusion : 1

or delete the PirateTreasureDelusion mod folder, then restart the game. Since
this build only changes live UI text, it leaves no persistent changes behind.

Expected result:
If the visible tooltip amount widget is detected after the trigger is observed,
the tooltip should show the configured lore/full-stack text until the UI
refreshes or the game session ends. A focused watch should log one successful
paint and then disarm with `reason=painted`. The retired slot badge path remains
disabled by default.
