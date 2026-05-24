# Pirate Treasure Delusion

Pirate Treasure Delusion is a UE4SS Lua runtime tool for Windrose.

Current workbench build: `v0.73-broad-paint-diagnostic`

## Purpose

This tool makes Piastre and Guinea tooltips display a short rotating lore message beside the visible amount for the current UI session only. It does not change real inventory counts, stack sizes, prices, saves, or item data.

`v0.53` adds `CurrencyLoreTooltipFramework`: settings live in
`Scripts/Config/CurrencyLoreTooltip/settings.json`, active theme packs live
under `Scripts/Config/CurrencyLoreTooltip/themes`, and community authors can add
new packs without changing Lua. The old `CurrencyLoreTooltipMessages.json` file
is still understood as a legacy fallback.

`v0.55` gates tooltip paint on the proven Conquistador's Helmet path by
default. `ptd effects` records whether the shallow Character Info scan sees
the known `Conquistador`/`Bulwark` status-row signal, and `ptd triggers`
prints the current target registry plus the latest paint gate state. If the
trigger is not observed, `ptd paint` and the treasure watches log a blocked
gate result instead of painting.

`v0.56` keeps that gate and changes the focused treasure watch to low-impact
behavior by default. `ptd piastre`, `ptd guinea`, and `ptd hunt` now stop after
the first successful tooltip paint unless `TREASURE_HUNT_STOP_AFTER_PAINT=false`
is set for a deliberate lab long-watch pass.

`v0.57` attempted a read-only direct helmet identity scout through `ptd helm`.
The `ptd_helmet_identity_v057` test crashed Windrose immediately after the
command reached the live `R5PlayerEquipment` object, so `v0.57.1` disables that
property walk. The command name remains accepted, but it only logs
`disabled-after-crash` evidence. The active paint gate stays on the proven
status/effects UI signal.

`v0.58` adds connected-mod direct lore state support. If another installed mod
writes `Scripts\CurrencyLoreMarketState.txt` with `message=` or
`directMessage=`, PTD can use that short line as the display-only tooltip lore
message while preserving the current trigger gate, no-inventory-write posture,
and stop-after-first-paint behavior. The first intended provider is Every ship
is a Whale!, which can write `Every ship is a whale until sunrise.` through
`whale lore`.

`v0.59` adds trigger lifecycle safety before new trigger types. Status/effect
observations expire after `60` seconds, `ptd reset` / `ptd trigger reset` clear
volatile trigger evidence without restarting Windrose, and `ptd cockpit` /
`ptd triggers` now report whether the trigger is fresh or stale with
`age_seconds` and `expires_in`. `ptd session <label> reset` labels a run and
starts from a clean trigger gate.

`v0.61` refines the drunk/consumable route as a scout only. `ptd drunk`,
`ptd alcohol`, and `ptd drink` now promote the observed Rum Bottle long-effect
tooltip surface into explicit `rum_long_effect` evidence when it is visible.
This command does not refresh trigger evidence, does not allow coin paint, and
does not run automatically during normal play.

`v0.62` narrows that Rum Bottle scout. `ptd drunk` now path-filters to the
long-effect tooltip surface before reading live text, stops once useful Rum
Bottle evidence is complete, and reports `mode`, `path_candidates`,
`text_reads`, and `stopped_early` so the next test can compare it against the
v0.61 broad `1149` TextBlock pass.

`v0.62.1` runtime-confirmed the console-only, path-filtered route. With
`ptd_v062_rum_narrow`, `ptd drunk` found the Rum Bottle long-effect tooltip,
reported `path_candidates=4`, `text_reads=4`, `reports=2`, and
`stopped_early=true`, and kept the paint gate blocked because the Conquistador
trigger was not refreshed. That makes Rum Bottle a good candidate for the next
alternate trigger slice.

The drinking route should behave like a food status effect, not a saved curse.
Any future Rum Bottle trigger must be runtime-only, short-lived, cleared by
reset/session reset, and naturally gone after logoff or game restart. PTD must
not restore that trigger from logs, dashboard files, manifests, or save data.

`v0.63` implements that food-status-style Rum Bottle trigger. `ptd drunk`
still runs only when manually called, but a visible Rum Bottle long-effect
tooltip now arms a fresh `rum_long_effect` paint gate for 60 seconds. `ptd
reset` and `ptd session <label> reset` clear the Rum trigger and the older
Conquistador status trigger together. The route is still tooltip-only and
display-only: no inventory, save, item count, toolbar, or status data is
written.

`v0.63` is now runtime-confirmed for the drinking route. Session
`ptd_v063_rum_gate` proved that Piastre paint stays blocked after reset with no
Rum trigger, then becomes allowed after `ptd drunk` observes a visible Rum
Bottle long-effect tooltip. The successful paint used `source=rum_long_effect`,
`reason=rum-long-effect-fresh`, stopped after the first live tooltip paint, and
kept `icon_paints=0` while the Conquistador trigger remained reset/missing.

`v0.64` runtime-confirmed the TTL boundary without changing the Lua build. In
session `ptd_v064_ttl`, a second `ptd drunk` refreshed the Rum timer, `ptd
triggers` showed it fresh at `age_seconds=17`, nearly expired at
`age_seconds=58`, stale at `age_seconds=76` with `expires_in=0`, and a later
Piastre attempt blocked with `reason=rum-long-effect-stale`,
`display_paints=0`, and `icon_paints=0`.

`v0.65` turns that raw Rum evidence into an explicit PTD-local timed buff named
`Rum Delusion`. `ptd drunk` starts or refreshes the local buff for 60 seconds
when the visible Rum Bottle long-effect tooltip is observed. `ptd buff`,
`ptd triggers`, `ptd cockpit`, `ptd status`, `ptd config`, `ptd safe`, and
`ptd handoff` report buff name, state, source, start time, expiry time,
remaining seconds, TTL, refresh count, and refresh reason. Coin tooltip messages
are allowed from Rum only while the local buff is active; after expiry, Rum-based
paint blocks until a bounded Rum observation starts a new local timer. PTD does
not create or mutate a real Windrose status effect.

`v0.65` is now runtime-confirmed for the local timed-buff route. Session
`ptd_v065_buff` proved blocked/no-buff Piastre first, then `ptd drunk` observed
the Rum Bottle long-effect tooltip with `path_candidates=7`, `text_reads=7`,
`reports=2`, and `stopped_early=true`. The local buff became active with
`remaining_seconds=60`, allowed one live Piastre tooltip paint with
`display_paints=2` and `icon_paints=0`, then expired and blocked a later
Piastre attempt with `reason=rum-delusion-buff-expired`. The matching
CPU/memory capture found the Windrose process throughout the active-buff and
expiry windows, recorded no not-responding samples, and Brian reported no
noticeable performance impact during the timed-buff test.

`v0.66` prepared the next tuning pass without adding new scans or mutation
paths. Raw Rum Bottle long-effect evidence still has its proven 60-second
freshness window, but `RUM_DELUSION_TIMED_BUFF_SECONDS=90` gives the PTD-local
Rum Delusion buff a longer player-feel window. A tracked
`rum_delusion_default` theme adds TimedBuff Piastre/Guinea messages, and the
currency lore picker prefers that pool while the local buff is active. Base
sample messages remain fallback only.

`v0.66` runtime-confirmed the timer/gate behavior but not the intended message
source. Session `ptd_v066_msg` proved blocked/no-buff first, Rum Bottle
long-effect evidence with `path_candidates=4`, `text_reads=4`, `reports=2`,
and `stopped_early=true`, a 90-second `Rum Delusion` local buff, one
stop-after-first Piastre tooltip paint, and expired-buff blocking. The painted
line came from the fallback amount-tier pool because the `rumDelusion` message
pool inherited a fake amount tier during normalization. `v0.66.1` fixed that
pool matching bug, and the follow-up proof showed `currency-lore
timed-buff-message` from `rum_delusion_default` while the local buff was active.

`v0.66.1` runtime-confirmed that message-source fix. Session `ptd_v0661_msg`
proved the blocked/no-buff path still blocks, `ptd drunk` observes the visible
Rum Bottle long-effect tooltip, and active Piastre paint uses the
`rum_delusion_default` TimedBuff message `rum_delusion_time_remaining`. The
visible proof line was `Rum Delusion has 76 seconds left to lie.` The pass
remained display-only with `display_paints=2`, `icon_paints=0`,
`no_inventory_writes=true`, and stop-after-first disarm. The paired sampler
found no Windows not-responding samples and no memory growth, but Brian reported
the pass worked with lag that was hard to track and a clunky feel. The next
slice should tune tooltip-paint clunk before adding new trigger types.

`v0.67` runtime-confirmed that low-clunk tuning slice. It keeps the proven Rum
Delusion route and changes only the active tooltip-paint workload: the UI scan
stops after the first target tooltip root by default, tooltip amount paint is
capped to one visible amount widget, and delayed repaint drops from four passes
(`75/150/300/600ms`) to one pass at `150ms`. Session `ptd_v067_clunk` proved the
same display-only/no-inventory-write behavior with `display_paints=1`,
`ui_stopped_early=true`, one `display-repaint delay_ms=150`, and Brian reported
no noticeable lag.

`v0.68` keeps those low-clunk defaults and tunes only the timed-buff/player-feel
side before adding any new trigger type. The PTD-local `Rum Delusion` buff now
lasts `120` seconds after `ptd drunk` observes the visible Rum Bottle
long-effect tooltip, and the tracked `rum_delusion_default` theme adds more
opening, mid-window, and late-window TimedBuff lines. The next proof should
compare feel against the v0.67 baseline and verify that a second `ptd piastre`
command around one minute into the same buff still paints once, stays
display-only, and keeps the one-root/one-paint/one-repaint behavior.

`v0.69` adds the first funny treasure-directions message module, labeled
"Life of a Drunken saylur! Rum cycle." While Rum Delusion is active,
`false_treasure_directions` can make Piastre or Guinea
tooltips give fake dig directions like going one pace farther or digging deeper
than sensible treasure would require. This is still only live tooltip text:
PTD does not spawn treasure, reveal map markers, create dig spots, grant
rewards, or write saves.

`v0.70` runtime-confirmed that surface guard. `ptd drunk` starts or refreshes
Rum Delusion only when the active Rum Bottle long-effect/status tooltip is
visible through Inventory status buffs or the Character Status / effects page.
The ordinary Rum Bottle inventory item tooltip and the combat HUD icon are
useful context, but they do not start the local buff by themselves. Active
Piastre paints from `false_treasure_directions` were visibly confirmed in-game,
with one target tooltip root, one display paint, one `150ms` repaint, and
`icon_paints=0`. PTD does not read the game's real food-buff timer;
`remaining_seconds` is PTD's local runtime timer.

`v0.71` prepares a narrow visibility repaint tuning pass for that same route.
It keeps one target tooltip root, one display paint, no automatic polling, no
hotkeys, and no new detector type. The only runtime tuning change is that the
same already-painted tooltip amount widget is repainted at `150`, `500`, and
`1000` ms so the first active Piastre message is easier to notice after console
entry.

`v0.72` responds to the v0.71 visibility problem: logs showed PTD successfully
called `SetText`, but the tooltip was not visibly changing for the player
because the console/dashboard focus flow could hide or dismiss the hover
surface. `ptd cue piastre 5` and shorthand `ptd piastre 5` now arm a delayed
in-game hover cue. Type the command, close the console, hover Piastre while
Windrose keeps focus, and the normal low-clunk tooltip watch fires after the
countdown. This adds no hotkeys, automatic polling, new detector type,
inventory/save/status mutation, real treasure, map marker, reward, or slot
badge paint.

`v0.73` responds to the follow-up evidence: even with delayed focus, Piastre
paint is still unreliable on the visible inventory tooltip while logs report
successful paint. This diagnostic keeps the Rum surface guard and delayed cue
but temporarily broadens active coin tooltip coverage to compare against the
older reliable route: up to three target tooltip roots, up to three display
paints, and repaint timing `0/75/150/300/600ms`. The goal is to prove whether
the v0.67 one-root/one-paint low-clunk cap caused logged-but-not-visible paints
before we add any new trigger type or another timing workaround.

`v0.73` is now runtime-confirmed for the broad-paint diagnostic route. Session
`ptd_v073_broad` proved blocked/no-buff Piastre stayed blocked, `ptd drunk`
promoted active Rum Bottle long-effect evidence into the local Rum Delusion
buff, and the delayed Piastre cue painted with `target=3`, `roots=3`,
`display_paints=3`, and `icon_paints=0`. Brian reported the test worked with
no noticeable lag; he may have felt a tiny stutter during painting only because
he was watching closely. This confirms broader coverage can restore visible
paint in the tested route, but it remains diagnostic rather than the final
release default.

The active trigger target is Conquistador's Helmet. Ancient Peoples' Mask is
listed as catalog-only backlog evidence, and Mask of the First Navigator is
still a backlog item until it is found in exported item data.

Current narrative idea: The Conquistador's Curse. Once the helm of a
Conquistador is worn, money begins to talk to the player through PTD's
display-only tooltip lore. A cure is a future story hook only; no persistent
curse, quest, item consumption, save change, or inventory mutation is planned
until the trigger route is low-impact and explicitly save-safe.

## Install Target

- Type: `ue4ss-lua`
- Target: `ue4ss-runtime`
- Tested install requirement: client-only local runtime tool, multiplayer requirement unverified
- Current helper: install the staged UE4SS folder through the Workbench Mods page

## Controls

PTD v0.73 registers no runtime hotkeys. Use the in-game console or Workbench
dashboard bridge commands only while testing. Older builds used F-key scouts;
those notes are historical and should not be followed for current tests.

## In-Game Console

Open the Windrose/UE console and type `ptd help`.

Current smoke-test commands:

- `ptd ping`: prove the console path is alive and log a stable command event.
- `ptd cockpit`: show loaded state, safety posture, evidence already captured, and the next best commands.
- `ptd session <short-test-name>`: label the current test run in log markers; add `reset` to clear volatile trigger and local buff evidence.
- `ptd reset`: clear volatile Conquistador trigger evidence, Rum evidence, and the PTD-local timed buff; paint stays blocked until a fresh observation.
- `ptd triggers`: show the trigger registry, Rum/Conquistador freshness, local buff state, paint gate state, and last observed trigger signal.
- `ptd helm`: disabled after the v0.57 crash; logs a `disabled-after-crash` marker only.
- `ptd effects`: manual trigger prep; safe shallow Character Info effects scout. Use once when trigger evidence needs refreshing.
- `ptd drunk`: active Rum Bottle long-effect/status tooltip scout after using a drink; starts or refreshes the 120-second Rum Delusion local timed buff only when that effect tooltip is visible.
- `ptd buff`: show the Rum Delusion local timed buff state and remaining seconds.
- `ptd piastre`: current diagnostic Piastre tooltip watch. It should stop after the first successful tooltip paint.
- `ptd guinea`: matching Guinea control watch. It should also stop after the first successful tooltip paint.
- `ptd cue piastre 5`: delayed hover cue; close the console and hover Piastre before the countdown fires.
- `ptd piastre 5`: shorthand delayed Piastre cue for hover testing without hotkeys or dashboard focus loss.
- `ptd handoff`: print compact status and Workbench handoff markers after a test.

Reference and evidence helpers:

- `ptd status`: show current mod state, last scan, tooltip paint result, equipment status, and log path.
- `ptd goals`: show the current testing goals for the build and known Workbench companion mods loaded in-game.
- `ptd route`: print the recommended evidence route for this scout.
- `ptd mark <label>`: add a timestamped marker before or after an in-game action.
- `ptd currency`: show promoted Piastre/Guinea `itemParams`, save-facing slot fields, recipe leads, and safety gates.
- `ptd research`: show the current local research dossier path and the static tooltip, currency, equipment, and status UI targets behind the test route.
- `ptd config`: show currency lore status, active theme count, Drowned Merchant integration, and the important safety/config toggles.
- `ptd safe`: show mutation/safety switches.
- `ptd stop`: stop the treasure hunt watch if one is still armed.

Lab-only or legacy-compatible commands:

- `ptd paint`: a single hover paint attempt that requires a fresh Conquistador trigger or active Rum Delusion local buff by default.
- `ptd hunt`: broad Piastre/Guinea watch. Prefer `ptd piastre` for the current smoke test.
- `ptd equipment`: focused equipment marker.
- `ptd panel`: equipment panel scout.
- `ptd classes`: deep diagnostic class/function hunt.
- `ptd now`, `ptd awesome`, `ptd next`: cockpit aliases kept for older notes and quick typing.

The PTD command bridge can execute allowlisted commands once a Workbench bridge
profile queues them. The current in-game PTD bridge allowlist accepts `ping`,
`status`, `cockpit`, `goals`, `research`, `currency`, `triggers`, `reset`, `helm`,
`helmet`, `cue`, `delay`, `delayed`, `hunt`, `piastre`, `guinea`, `stop`, `paint`, `equipment`, `panel`,
`effects`, `drunk`, `alcohol`, `drink`, `buff`, `timer`, `classes`, `route`, `session`, `mark`, `handoff`, `config`, and
`safe`. The shared Workbench dashboard command list keeps the current safe
status/effect and tooltip route first; the old v0.57 direct helmet command is
kept only as a disabled crash-evidence marker.

Bridge profile summary:

- Workbench profile ID: `ptd`
- In-game console prefix: `ptd`
- Command file: `Scripts/dashboard-command.txt`
- Ack file: `Scripts/dashboard-command-ack.txt`
- Access tiers: `read-only` for status/session/mark/handoff/config/safe, `scout` for bounded reports and gated display-only tooltip paint, and no `server-risk` commands.
- Mobile-safe commands: status/cockpit/goals/research/currency/route/session/mark/handoff/config/safe plus bounded read-only scout reports.
- Current watched smoke actions: `ptd session ptd_v073_broad reset`, `ptd piastre` blocked after a reset/no-buff path, optional ordinary Rum Bottle inventory item tooltip negative check with `ptd drunk`, then `ptd drunk` on the active Rum Bottle long-effect/status tooltip, `ptd buff`, and `ptd cue piastre 5` while the local timed buff is active. After arming the cue, close the console and hover Piastre before the countdown fires. Expected v0.73 markers are `delayed-paint armed`, `delayed-paint firing`, `required_surface=long-effect-tooltip`, `inventory_item_tooltip_allowed=false`, `local_timed_buff_ttl_seconds=120`, the `false_treasure_directions` TimedBuff pool, `display_paints=1..3`, `display-repaint` at `0`, `75`, `150`, `300`, and `600ms`, `display_paint_retry_ms=0,75,150,300,600`, `max_roots=3`, and `ui scout ... stopped_early=true`. Use `ptd effects` only when deliberately refreshing the older Conquistador comparison route.
- Desktop-only or in-game-only lab actions: `ptd paint`, `ptd hunt`, `ptd equipment`, `ptd panel`, and `ptd classes` when you are actively watching the game. These remain console/dashboard commands only.

Current evidence focus: v0.73 confirmed the cap-regression theory is worth
following. v0.72 moved hover timing fully inside Windrose focus without
expanding the v0.70 Rum surface guard, but Brian still saw unreliable visible
paint: toolbelt Piastre could display, inventory Piastre often did not, and logs
reported successful paint even when the tooltip did not visibly change. The
controlled v0.73 question was whether temporarily broadening
roots/paints/repaints restores the older reliability without bringing back
noticeable clunk. The `ptd_v073_broad` pass restored visible paint in the tested
route with `display_paints=3`, `icon_paints=0`, and Brian reported no
noticeable lag, with only a possible tiny watched-for stutter during painting.
The v0.71/v0.72 passes showed useful diagnostic evidence: the log reported
successful tooltip `SetText` and repaint markers, but the visible tooltip did
not reliably change.
The successful
`ptd_v070_surface` pass proved blocked/no-buff Piastre first, ordinary Rum
Bottle inventory item tooltip did not start the local buff, active Rum Bottle
long-effect/status tooltip did start the 120-second PTD-local Rum Delusion
buff, and repeated active Piastre tooltip paints from
`false_treasure_directions` were visibly observed with `display_paints=1`,
`icon_paints=0`, one `150ms` repaint, and no real treasure or
inventory/save/status mutation. v0.73 keeps the delayed in-game cue so Windrose
keeps mouse focus while the tooltip is open, but temporarily restores broader
coverage: `MAX_TOOLTIP_ROOTS=3`, `MAX_DISPLAY_PAINTS=3`, and
`DISPLAY_PAINT_RETRY_MS=0,75,150,300,600`. v0.67 proved lower-clunk
tooltip paint while
preserving the v0.66.1 `rum_delusion_default` TimedBuff message source. The
v0.66.1 pass worked but felt laggy/clunky; v0.67 reduced tooltip-root and
repaint work and Brian reported no noticeable lag. v0.65 is locally confirmed as
a named PTD-local timed buff with performance monitoring. v0.63 Rum Bottle
gating is locally confirmed for blocked/no-rum and allowed/rum Piastre tooltip
paint, v0.64 confirms the 60-second stale/expired block, and v0.65 confirms the
named local buff with no noticeable player-felt performance impact in the
captured test.
Use `ptd effects` only in a separate deliberate Conquistador comparison route,
because it can visibly stall the UI.

Status surface note: the combat HUD can show a Rum Bottle icon, but that icon
does not expose enough tooltip text for this scout. The ordinary Rum Bottle
inventory item tooltip can also show a tooltip, but it is not the active
food/status effect surface and should not start Rum Delusion by itself. For
`ptd drunk`, open a surface where you can mouse over the active Rum Bottle
effect and see its tooltip: Inventory status buffs or the Character Status /
effects page. Record which surface you used. PTD path-filters by UI surface,
not by reading the real in-game food timer.

## Test Flow

Runtime-confirmed v0.73 broad-paint diagnostic route:

1. Confirm the staged v0.73 build is installed and restart Windrose if needed.
2. Start CPU/memory capture from the repo root:
   `powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v073_broad_paint -DurationSeconds 300`.
3. Run `ptd ping`, then `ptd cockpit`.
4. Run `ptd session ptd_v073_broad reset`.
5. Hover Piastre before any Rum observation and run `ptd piastre`. Expected:
   blocked gate, zero display paints, zero icon paints.
6. Optional negative check: hover the ordinary Rum Bottle inventory item tooltip
   and run `ptd drunk`. Expected: no local buff starts, `rum_long_effect` stays
   missing/not-found, and the log says
   `inventory_item_tooltip_allowed=false`.
7. Use Rum Bottle in-game.
8. Open Inventory status buffs or the Character Status / effects page, hover
   the Rum Bottle effect tooltip, and run `ptd drunk`.
9. Run `ptd buff`, then `ptd triggers`, and confirm the local buff is active
   with `ttl_seconds=120`.
10. Run `ptd cue piastre 5`, immediately close the console, hover Piastre, and
    keep Windrose focused until the delayed cue fires. Expected:
    `delayed-paint armed`, `delayed-paint firing`,
    `currency-lore timed-buff-message` from `false_treasure_directions`,
    `display_paints=1..3`, `display-repaint` at `0`, `75`, `150`, `300`, and
    `600ms`, `ui scout ... stopped_early=true`, `max_roots=3`,
    `icon_paints=0`, and
    disarm after paint.
11. Shorthand alternative: `ptd piastre 5` arms the same delayed Piastre cue.
12. If the delayed paint is logged but not visible, run
    `ptd mark broad_visibility_missed`.
13. Record feel and readability immediately: tooltip delay, input freeze,
    stutter, no noticeable change, easier to see, still too fast, too silly,
    not silly enough, or nicely deranged.
14. Run `ptd cockpit` and `ptd handoff`, then use Workbench Logs > Copy + Prepare Analysis.

Runtime-confirmed v0.70 Rum surface guard and message tuning retest route:

1. Use `ptd session ptd_v070_surface reset` only when deliberately rechecking
   the completed v0.70 proof.
2. Expected v0.70 markers are the same surface guard and low-clunk markers, but
   with one `display-repaint` at `150ms` instead of the v0.71
   `150/500/1000ms` visibility window.

Prepared v0.68 timed-buff feel tuning:

1. Confirm the staged v0.68 build is installed and restart Windrose if needed.
2. Start CPU/memory capture from the repo root:
   `powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v068_feel_window -DurationSeconds 360`.
3. Run `ptd ping`, then `ptd cockpit`.
4. Run `ptd session ptd_v068_feel reset`.
5. Hover Piastre before any Rum observation and run `ptd piastre`. Expected:
   blocked gate, zero display paints, zero icon paints.
6. Use Rum Bottle in-game.
7. Open Inventory status buffs or the Character Status / effects page, hover
   the Rum Bottle effect tooltip, and run `ptd drunk`.
8. Run `ptd buff`, then `ptd triggers`, and confirm the local buff is active
   with `ttl_seconds=120`.
9. Hover Piastre and run `ptd piastre` while the local timed buff is active.
   Expected: `currency-lore timed-buff-message`, `display_paints=1`, one
   `display-repaint` at `150ms`, `ui scout ... stopped_early=true`,
   `max_roots=1`, `icon_paints=0`, and disarm after paint.
10. Wait about 60 seconds without running `ptd drunk`.
11. Run `ptd buff`, then `ptd triggers`. Expected: the same local buff is still
    active with roughly one minute remaining.
12. Hover Piastre again and run `ptd piastre`. Expected: another single
    low-clunk tooltip paint from the active buff, still display-only and still
    stop-after-first.
13. Record feel immediately: tooltip delay, input freeze, stutter, or no
    noticeable change.
14. Run `ptd cockpit` and `ptd handoff`, then use Workbench Logs > Copy + Prepare Analysis.

Runtime-confirmed v0.66.1 timed-buff message pool proof:

1. Confirm the current staged build is installed and restart Windrose if needed.
2. Start CPU/memory capture from the repo root:
   `powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v0661_msg_pool -DurationSeconds 300`.
3. Run `ptd ping`, then `ptd cockpit`.
4. Run `ptd session ptd_v0661_msg reset`.
5. Hover Piastre and run `ptd piastre` before any Rum observation. Expected:
   blocked gate, zero display paints, zero icon paints.
6. Use Rum Bottle in-game.
7. Open Inventory status buffs or the Character Status / effects page, hover
   the Rum Bottle effect so its mouse tooltip is visible, and run `ptd drunk`.
8. Run `ptd buff`, then `ptd triggers`, and confirm `local_timed_buff
   state=active`, `ttl_seconds=90`, `remaining_seconds` near `90`,
   `source=rum_long_effect`, `food_status_runtime_only=true`, and paint gate
   source/reason for the local buff.
9. Hover Piastre and run `ptd piastre` while the local timed buff is active.
   Expected: live tooltip text only from the `rum_delusion_default` TimedBuff
   pool, `currency-lore timed-buff-message` in the log, stop after first
   successful paint, zero icon paints, and no inventory/save mutation.
10. Wait longer than 90 seconds without running `ptd drunk`, `ptd effects`, or
   any command that could refresh trigger evidence.
11. Run `ptd buff`, then `ptd triggers` again. Expected: local timed buff
   expired, `remaining_seconds=0`, and paint gate blocked or not allowed from
   Rum.
12. Hover Piastre and run `ptd piastre`. Expected: blocked gate,
   `display_paints=0`, `icon_paints=0`, and no inventory/save mutation.
13. Optional: hover the visible Rum Bottle tooltip again, run `ptd drunk`, then
   hover Piastre and run `ptd piastre` to prove a fresh Rum observation starts a
   new allowed window.
14. Run `ptd cockpit` and `ptd handoff`, then use Workbench Logs > Copy + Prepare Analysis.

If `ptd config` or `ptd handoff` shows `direct_message=yes` from Whale or
another connected mod, record that bridge state and clear or ignore it before
judging whether the v0.66.1 `rum_delusion_default` TimedBuff pool is winning.

Observed result from `ptd_v066_msg`: the timer/gate route passed, but the
message-source proof did not. The active-buff Piastre attempt painted once and
stopped after painting with `display_paints=1` and `icon_paints=0`; after
expiry, `ptd buff` / `ptd triggers` showed expired local buff state and the gate
blocked with `reason=rum-delusion-buff-expired`. The handoff still reported
`pool=AmountTier:rum_delusion_default:1.0.0|drowned_merchant_default:1.0.0` and
`id=drowned_merchant_default_wealthy_3`, so v0.66.1 fixes pool matching before
retesting TimedBuff messages.

Observed result from `ptd_v0661_msg`: the fixed message source passed. The
blocked/no-buff Piastre attempt stayed blocked, `ptd drunk` found the visible
Rum Bottle long-effect tooltip with `path_candidates=4`, `text_reads=4`,
`reports=2`, and `stopped_early=true`, and active Piastre paint logged
`currency-lore timed-buff-message` with `id=rum_delusion_time_remaining` and
`remaining_seconds=76`. The visible tooltip showed `Rum Delusion has 76 seconds
left to lie.`, then the treasure watch disarmed after paint. The pass remained
display-only with `display_paints=2`, `icon_paints=0`, and
`no_inventory_writes=true`. The paired sampler found the Windrose process for
all `127` samples and Windows reported `0` not-responding samples, but Brian
reported lag that was hard to track and a clunky feel. Next direction: v0.67
low-clunk tooltip-paint tuning.

Runtime-confirmed v0.67 low-clunk tooltip-paint proof:

1. Confirm the staged v0.67 build is installed and restart Windrose if needed.
2. Start CPU/memory capture from the repo root:
   `powershell -ExecutionPolicy Bypass -File .\scripts\Start-PTDPerfCapture.ps1 -Label ptd_v067_low_clunk -DurationSeconds 300`.
3. Run `ptd ping`, then `ptd cockpit`.
4. Run `ptd session ptd_v067_clunk reset`.
5. Hover Piastre before any Rum observation and run `ptd piastre`. Expected:
   blocked gate, zero display paints, zero icon paints.
6. Use Rum Bottle in-game.
7. Open Inventory status buffs or the Character Status / effects page, hover
   the Rum Bottle effect tooltip, and run `ptd drunk`.
8. Run `ptd buff`, then `ptd triggers`, and confirm the local buff is active.
9. Hover Piastre and run `ptd piastre` while the local timed buff is active.
   Expected: `currency-lore timed-buff-message`, `display_paints=1`, one
   `display-repaint` at `150ms`, `ui scout ... stopped_early=true`,
   `max_roots=1`, `icon_paints=0`, and disarm after paint.
10. Record feel immediately: tooltip delay, input freeze, stutter, or no
    noticeable change.
11. Run `ptd cockpit` and `ptd handoff`, then use Workbench Logs > Copy + Prepare Analysis.

Observed result from `ptd_v067_clunk`: the reset/no-buff Piastre attempt
blocked with `blocked-trigger-gate`, zero display paints, and zero icon paints.
`ptd drunk` then observed the visible Rum Bottle long-effect tooltip with
`path_candidates=4`, `text_reads=4`, `reports=2`, and `stopped_early=true`,
refreshing the PTD-local `Rum Delusion` buff for 90 seconds. Active Piastre
paint selected the `rum_delusion_default` TimedBuff message
`rum_delusion_time_remaining`, scanned `640` UI objects before early stop,
painted one tooltip amount widget with `display_paints=1`, performed one
`display-repaint delay_ms=150`, kept `icon_paints=0`, and disarmed after paint.
The paired performance capture found the Windrose process for all `177`
samples, Windows reported `0` not-responding samples, memory did not grow, and
Brian reported no noticeable lag.

Runtime-confirmed v0.65 local timed-buff proof: use the same shape with
`ptd_v065_buff`, the `ptd_v065_timed_buff` performance label, and a 60-second
wait. That route is already proven and is retained as evidence, not the next
test target.

Observed result from `ptd_v064_ttl`: the final valid timer started from the
second `ptd drunk` at `09:15:15`. `ptd triggers` showed fresh Rum at
`age_seconds=17`, nearly expired at `age_seconds=58` with `expires_in=2`, stale
at `age_seconds=76` with `expires_in=0`, and the later Piastre attempt blocked
with `reason=rum-long-effect-stale`, `display_paints=0`, and `icon_paints=0`.

Observed result from `ptd_v065_buff`: the first Piastre attempt after reset
blocked with no Rum buff, then `ptd drunk` observed the Rum Bottle long-effect
tooltip and started `local_timed_buff name=Rum_Delusion` for 60 seconds. While
active, Piastre tooltip paint succeeded once with `display_paints=2`,
`icon_paints=0`, and stopped after painting. After expiry, `ptd buff` showed
`state=expired`, `remaining_seconds=0`, and a later Piastre attempt blocked with
`reason=rum-delusion-buff-expired`. The paired perf capture recorded no Windows
not-responding samples, no memory growth, no distinct CPU spike during the
`ptd drunk` or Piastre paint windows, and Brian reported no noticeable
performance impact.

v0.63 runtime proof from `ptd_v063_rum_gate`:

- The reset/no-rum Piastre attempt blocked with `blocked-trigger-gate`,
  `display_paints=0`, and `icon_paints=0`.
- `ptd drunk` observed the visible Rum Bottle long-effect tooltip with
  `mode=long-effect-focused`, `path_candidates=4`, `text_reads=4`,
  `reports=2`, and `stopped_early=true`.
- The Rum trigger armed with `freshness=fresh`, `expires_in=60`,
  `food_status_runtime_only=true`, `source=rum_long_effect`, and
  `reason=rum-long-effect-fresh`.
- The allowed Piastre pass painted the live tooltip only, ended at
  `display_paints=2`, `icon_paints=0`, and `treasure_hunt=idle`, and kept the
  Conquistador trigger reset/missing.

Current evidence gate:

- v0.55 trigger gating is active by default through `TRIGGER_REQUIRE_FOR_PAINT=true`.
- The `dandinn_v055_gate_allowed_guinea` allowed pass completed with the
  Conquistador trigger observed and Guinea tooltip paint working through the
  display-only route. A copied handoff has also shown the blocked no-trigger
  route refusing to paint; promote that into a dedicated session note before
  using it as release-ready evidence.
- The `ptd_toolbelt_allowed_piastre_restart` pass completed the active
  Piastre-in-toolbelt watch with `target=3`, `roots=3`, `display_paints=3`,
  `icon_paints=0`, and `no_inventory_writes=true`. The performance capture did
  not show an obvious CPU or memory penalty from the active watch compared with
  the earlier inventory-open baseline.
- The v0.56.1 command-surface smoke pass completed the current focused Piastre
  route with `paint_gate allowed`, `stop_after_paint=true`, `display_paints=1`,
  `icon_paints=0`, `no_inventory_writes=true`, and
  `treasure-hunt disarmed reason=painted`. Player observation matched the
  design: after moving away and returning to the tooltip, the message was gone,
  proving live UI text only rather than persistent item state.
- Player-feel evidence from the same pass says `ptd effects` caused a visible
  UI freeze for about two seconds. The log supports that timing: the two effects
  scouts took about `1.98s` and `2.88s`. Keep `ptd effects` manual/test-only and
  do not use it as a normal gameplay-time trigger refresh.
- v0.53 lore tooltip paint is the safe path; the guarded slot badge painter crashed during the first Piastre smoke test and remains disabled by default.
- Pass the recovery smoke test when the Conquistador trigger is observed, the Piastre or Guinea tooltip keeps the visible amount readable, appends a lore message, `ptd cockpit` reports `currency_lore=loaded themes=1` or higher, `icon-count-paint skipped reason=disabled` appears, the game does not crash, and the log still includes `no_inventory_writes=true`. Pass the blocked smoke test when the trigger is not observed and paint logs `blocked-trigger-gate`.
- Do not re-enable the guarded badge path until a new narrow v0.52-style selector is written and tested from a throwaway plan.
- Next design direction: keep Piastre-in-toolbelt testing tooltip-only and
  move trigger work toward direct helmet-only equipment identity detection.
- v0.57.1 implementation note: `ptd helm` is disabled after the v0.57 crash.
  It logs `disabled-after-crash` and keeps `gated_for_paint=false`; do not use
  direct equipment property walking as a trigger route.
- v0.57.1 recovery proof: `ptd ping`, `ptd cockpit`,
  `ptd session ptd_v0571_helm_crash_recovery`, `ptd triggers`, and
  `ptd handoff` completed on the loaded patched build. The route did not run
  direct helmet evidence and kept the paint gate blocked until the proven
  status/effect trigger is deliberately refreshed.
- Trigger direction note: the current status/effects gate is not a final
  single-item equipment trigger. `Conquistador` is a set-bonus status that can
  appear with at least two Conquistador pieces, while `Bulwark` appears at four
  or more pieces; neither row proves PTD found the equipped helmet itself.
- v0.56 implementation note: focused treasure watches now use
  `TREASURE_HUNT_STOP_AFTER_PAINT=true` by default. Longer repeated watches are
  lab-only by changing that config deliberately.
- v0.58 implementation note: connected-mod direct lore state is display-only.
  Whale or Drowned Merchant can provide a message, but PTD still owns the
  tooltip paint, trigger gate, and no-inventory-write posture.
- v0.59 implementation note: the status/effect trigger is volatile. A positive
  observation expires after 60 seconds, `ptd reset` clears it immediately, and
  stale observations block paint with `reason=trigger-stale`.
- v0.61 implementation note: `ptd drunk` is a scout-only Rum Bottle long-effect
  route. It records `rum-long-effect-candidate`, `rum_long_effect`, and
  `drunk-status-*` evidence, leaves the paint gate untouched, and remains manual
  until the signal is proven stable and low-impact.
- v0.62 implementation note: `ptd drunk` now uses
  `DRUNK_STATUS_SCAN_MODE=long-effect-focused`, path-filters to the long-effect
  tooltip surface before reading text, caps long-effect text reads at `80`, and
  stops early once the Rum Bottle name plus description have been found. It
  reports `mode`, `path_candidates`, `text_reads`, and `stopped_early` for
  gameplay-impact comparison.
- v0.61 runtime proof: after a character switch to get Rum Bottle, the named
  session `ptd_v061_rum_long` started with `reset`, so the earlier default
  `ptd ping` marker did not contaminate trigger evidence. `ptd drunk` found
  Rum Bottle long-effect tooltip text under `WBP_LongEffectsPanel_C` /
  `WBP_LongEffectEntity_C` / `WBP_Tooltip_Item_C`, reported
  `drunk_reports=2`, `rows=5`, `rum_long_effect=observed`, and
  `last_seen=13:21:46`, while the status-row candidate stayed missing.
- The same v0.61 pass kept paint blocked with
  `reason=trigger-not-observed`, `display_paints=0`, `icon_paints=0`,
  `tooltip_matches=0`, and no inventory/save mutation evidence. It scanned
  `1149` TextBlocks over about `4.8` seconds, so the Rum Bottle route remains a
  manual lab scout until the long-effect path is narrowed.
- v0.58 test note: the connected Whale direct-message bridge is now
  runtime-confirmed. Whale v011 wrote `CurrencyLoreMarketState.txt`; PTD used
  `pool=direct-market-state` to paint the Piastre tooltip with
  `Every ship is a whale until sunrise.`, ending at `display_paints=2`,
  `icon_paints=0`, and `no_inventory_writes=true`. The same copied log also
  preserves the earlier normal status-gated Guinea control with
  `display_paints=1` and `icon_paints=0`.
- v0.58 follow-up note: a later `lore_retry` pass with Whale
  `v013-ui-count-parser-guard` loaded repeated the bridge on Dandinn's visible
  `10` Piastre tooltip. It correctly blocked before `ptd effects`, then after
  the Character Info trigger refresh painted `10 - Every ship is a whale until
  sunrise.` with `display_paints=2`, `icon_paints=0`, and no Lua error. That
  pass did not run `whale ui`/`whale ui 10`, so Whale v013 UI-count parsing
  still needs its own focused proof.
- v0.58/v014 follow-up note: Whale `v014-ui-scout-disabled-after-repeat-crash`
  proved `whale ui` now logs `disabled-after-repeat-crash` without starting the
  retired `TextBlock` scan, then `whale lore` again handed PTD the direct Whale
  line. PTD session `whale_v014` painted one hovered Piastre tooltip with
  `Every ship is a whale until sunrise.`, stopped after the first paint, and
  reported `display_paints=1`, `icon_paints=0`, `no_inventory_writes=true`, and
  `pool=direct-market-state`. A windowed-mode Alt+Tab left the live tooltip
  visually attached to the mouse until `Esc` refreshed the Windrose UI; record
  this as a stale-hover/window-focus observation, not as item persistence.
- v0.62.1 runtime proof: after `ptd session ptd_v062_rum_narrow reset`,
  `ptd drunk` found the Rum Bottle long-effect tooltip with
  `mode=long-effect-focused`, `path_candidates=4`, `text_reads=4`, `reports=2`,
  and `stopped_early=true`. This is a major reduction from the v0.61 broad pass
  that scanned `1149` TextBlocks over about `4.8` seconds. The same pass kept
  `paint_gate=blocked` with `reason=trigger-not-observed`, ended with
  `display_paints=0`, `icon_paints=0`, and preserved the console-only
  `hotkeys=removed` posture.
- v0.63 implementation note: `rum_long_effect` is now an alternate fresh
  trigger source for tooltip paint. It uses food-status semantics: fresh only in
  the current live session, cleared by reset/session reset, expired after 60
  seconds, and gone after logoff or game restart. Keep `ptd effects`
  separate/manual, and keep `ptd helm` disabled-after-crash.
- v0.63 runtime proof: session `ptd_v063_rum_gate` confirmed both halves of the
  drinking route. The first Piastre attempt after reset blocked with
  `display_paints=0` and `icon_paints=0`. `ptd drunk` then observed the visible
  Rum Bottle long-effect tooltip with `path_candidates=4`, `text_reads=4`,
  `reports=2`, and `stopped_early=true`, armed `rum_long_effect` for the
  60-second food-status gate, and allowed one display-only Piastre tooltip
  paint while the Conquistador trigger remained reset/missing.
- v0.64 runtime proof: session `ptd_v064_ttl` confirmed the expiry boundary.
  After the second `ptd drunk`, Rum evidence was fresh at `age_seconds=17`,
  nearly expired at `age_seconds=58`, stale at `age_seconds=76` with
  `expires_in=0`, and a later Piastre attempt blocked with
  `reason=rum-long-effect-stale`, `display_paints=0`, and `icon_paints=0`.

Published performance evidence to keep with PTD:

- The active Piastre-in-toolbelt watch completed without an obvious CPU or
  memory penalty compared with the earlier inventory-open baseline.
- The same pass proved `ptd effects` can visibly freeze the UI for about two
  seconds, so it stays manual/test-only and is not part of normal gameplay-time
  trigger refresh.
- PTD public notes should summarize these findings in player-facing language.
  Raw sampler CSVs and full copied logs stay local-only unless deliberately
  sanitized for support.
- The v0.61 Rum Bottle pass adds a new performance caveat: `ptd drunk` found
  useful long-effect evidence but scanned `1149` TextBlocks over about `4.8`
  seconds. Keep it manual/lab-only and narrow it before using it as a normal
  trigger route.
- The v0.62 build responded by path-filtering before text reads. The v0.63 pass
  reused that narrow path: `path_candidates=4`, `text_reads=4`, `reports=2`,
  and `stopped_early=true` while proving blocked/no-rum and allowed/rum
  behavior. No new broad scan was needed for the successful drinking route.
- v0.65 timed-buff testing used the CPU/memory watcher and found no noticeable
  player-felt impact. Future longer timer/refresh tests should keep using the
  watcher with a specific label, then compare player feel against PTD timer,
  refresh, expiry, and paint markers.

Timed-buff direction:

- v0.64 proves the existing 60-second TTL blocks after expiry.
- v0.65 promotes the Rum route into a named PTD-local timed buff, not a
  real Windrose status-effect mutation.
- v0.66 separates the raw Rum evidence freshness window from the local buff
  duration and tests a 90-second player-feel/message window.
- The first buff model starts a local timer after `ptd drunk` observes Rum
  evidence, allow coin messages only while that timer is active, expire cleanly,
  and start a new timer only after another bounded Rum observation.
- The timer length and refresh method are gameplay-feel variables to tune after
  testing.
- Base/sample messages are placeholders. Module-provided message sets should
  become the normal source, with base messages kept only as a fallback.

Troubleshooting observation for long UI routes:

- If the player stays in the inventory/equipment screen for a long time and then returns to normal play, world time may appear to catch up rapidly. Visible day/night brightness and weather indicators can change quickly after leaving the UI.
- Treat this as environmental timing evidence, not proof that PTD changed gameplay state.
- For long inventory/equipment evidence passes, use `ptd mark before_inventory_hold` before waiting, `ptd mark after_inventory_exit` after returning to play, and record the approximate UI duration plus time-of-day/brightness/weather before and after.

## Currency Lore Tooltip Framework

The lore tooltip framework uses this priority:

1. TimedBuff messages while PTD's local Rum Delusion buff is active
2. rare Drowned Merchant offering messages
3. Drowned Merchant active/opening/ending messages
4. amount-tier messages such as `zero`, `low`, `wealthy`, or `absurd`
5. currency-specific messages such as `piastre` or `guinea`
6. generic idle messages
7. the original visible amount text

Optional Drowned Merchant integration is intentionally loose. If another mod
writes `Scripts/CurrencyLoreMarketState.txt` with `state=openingSoon`,
`state=active`, `state=rareOffering`, or `state=endingSoon`, PTD will use the
matching market pool. If that file is missing, disabled, or empty, normal
currency lore continues.

Connected mods may also provide one direct display-only line:

```text
provider=WR_EveryShipIsAWhale
state=rareOffering
offeringName=Every ship is a Whale
message=Every ship is a whale until sunrise.
timeRemaining=until sunrise
```

PTD still only paints live tooltip text through the normal trigger-gated route.
The state file does not grant currency, alter prices, edit saves, or change
item data.

Theme authoring documentation and examples are packaged in
`Scripts/Config/CurrencyLoreTooltip/README.md`. The built-in active theme is
`drowned_merchant_default`; `harbor_ledger` is included as a practical community
example and can be enabled by adding it to `activeThemeIds`.

## Safety

Runtime hotkeys are removed in v0.62.1. The same bounded actions are still
available through explicit `ptd` console/dashboard commands. `ptd equipment`,
`ptd panel`, `ptd effects`, and `ptd classes` are read-only scout commands.
`ptd paint` only changes live tooltip text widgets after the Conquistador
trigger is observed and a Piastre/Guinea tooltip is detected. The slot badge
painter is disabled by default after the v0.51 Piastre smoke crash; treat it as
a retired unsafe path until a narrower selector replaces it.

The v0.56 build kept the equipment scout marker-only and kept the panel scout
from reading widget text or nested candidate fields. The effects scout stays
shallow by default after a crash during `ST_CharacterBuff` struct probing: it
keeps the bounded effects/stat UI text scout and `status-effect-row` grouping
for name/description/count/duration text under the same parent buff widget, but
disables row-field scouting, buff-widget scouting, and struct probing unless
deliberately re-enabled in config for a lab pass. The trigger registry gates
tooltip paint by default through `TRIGGER_REQUIRE_FOR_PAINT=true`, and focused
treasure watches stop after the first successful tooltip paint through
`TREASURE_HUNT_STOP_AFTER_PAINT=true`. File logging writes
`PirateTreasureDelusion.log` next to `main.lua` and prints a `file-log enabled`
or `file-log failed` startup marker. The `ptd` console interface does not add
inventory, save, or gameplay mutation. It emits stable `console-event`,
`console-goals`, `console-cockpit`, `console-research`, `console-currency`,
`console-triggers`, `console-mark`, `console-route`, `console-handoff`,
`trigger-observed`, `paint-gate`, `treasure-hunt`, `currency-lore`,
`CurrencyLoreTooltipFramework`, and `dashboard-bridge` markers so Workbench log
handoff can reconstruct the test sequence, current evidence, next actions, and
the reason for the test. `ptd cockpit` reports `effects_mode=shallow-safe` when
all crash-prone deep effects probes are disabled.

The latest Workbench Asset Research Request dossier is local-only:
`_analysis/WindroseAssetLibrary/requests/20260517-035004-Pirate_Treasure_Delusion_tooltip_equipment_status_research.md`.
It confirms the primary static tooltip target as
`/Game/UI/META/Inventory/WBP_Tooltip_Item.WBP_Tooltip_Item_C`, with
`txt_ItemName` and `txt_Amount`. PTD v0.49 aligns its F4 focus and paint
filters with those names, and `ptd research` prints the current static targets
from inside the game.

## Latest Finding

`v0.48-treasure-hunt-watch` is runtime-confirmed. The in-game console/dashboard
path accepted `ptd hunt`, ran a 15-tick watch while Guinea was hovered, painted
all 15 ticks, and ended at `target=6`, `roots=6`, `display_paints=6`, and
`icon_paints=0`. The log kept `no_inventory_writes=true`, so this remains a
display-only treasure proof.

`v0.49-piastre-hunt-focus` adds the Piastre-specific proof path. `ptd piastre`
uses the same guarded display-only watch as `ptd hunt`, but filters the detected
tooltip roots to Piastre before painting or counting a successful tick. `ptd
guinea` keeps a matching control command for the already-proven Guinea path.

`v0.50-currency-target-dossier` promotes the latest currency research into the
mod. `ptd currency` now prints the exact Piastre and Guinea `itemParams`, the
`count` quantity field, player/ship inventory surfaces, recipe leads, and the
rule that PTD remains display-only unless a separate throwaway-save proof is
deliberately run. The Agent Edit read-only collection also enriched both coin
items with `maxStackSize=9999`, so PTD's `9999` display target now matches the
coin item data's own max-stack value.

Character Editor Agent evidence is mapping evidence only for PTD. Raw Agent
exports and presets stay local-only, and PTD must remain display-only until a
separate throwaway-save lab plan explicitly approves save/inventory mutation.

`v0.50-currency-target-dossier` is now runtime-confirmed for Piastre as a
display-only route. The `piastre_hunt` run loaded v0.50, printed
`console-currency`, painted all 15 watch ticks, and ended with
`item=piastre`, `target=4`, `roots=4`, `display_paints=4`, `icon_paints=0`, and
`no_inventory_writes=true`.

`v0.51-guarded-slot-count-paint` responded to the observed split between the
tooltip illusion and the inventory-slot badge, but the first Piastre smoke test
crashed immediately after `icon-count-paint armed`. The tooltip paint completed
first, and the log still recorded `no_inventory_writes=true`. The slot badge
path is now disabled by default; the next recovery pass should prove the
tooltip-only route still works and no longer crashes.

`v0.53-currency-lore-framework` expands the tooltip paint into a theme-pack
framework. It loads global settings and active theme packs from
`Config/CurrencyLoreTooltip`, supports weighted messages, message objects,
cooldowns, market/timing conditions, placeholders, and the included Harbor
Ledger community example while keeping the crashed slot badge path disabled.

`v0.55-trigger-gated-tooltip-paint` turns the proven Conquistador trigger into
the default paint gate. The registry stores the item path, item tag, head slot
tag, and proven status-row signal. `ptd effects` records whether the current
Character Info screen shows the `Conquistador`/`Bulwark` signal, `ptd triggers`
prints the gate state, and paint/watch commands block with `blocked-trigger-gate`
when the signal is missing.

The `dandinn_v055_gate_allowed_guinea` run confirmed the allowed gate path for
Guinea. After `ptd effects` observed the Conquistador status row,
`ptd triggers` reported `paint_gate required=true state=allowed`, `ptd guinea`
completed all 15 ticks through the display-only tooltip route, and the final
cockpit/handoff markers reported `item=guinea`, `target=1`, `roots=1`,
`display_paints=1`, and `icon_paints=0`.

The `ptd_toolbelt_allowed_piastre_restart` run confirmed the active
Piastre-in-toolbelt path. After the Conquistador status signal finally observed
true, `ptd piastre` completed all 15 watch ticks with `item=piastre`,
`target=3`, `roots=3`, `display_paints=3`, `icon_paints=0`, and
`no_inventory_writes=true`. The performance capture did not show an obvious
CPU or memory penalty from the active watch compared with the earlier
inventory-open baseline. The same run also strengthened the trigger-design
warning: this status/effects gate behaved like an all-set status signal, not a
single Conquistador's Helmet identity check. The player also reported a
noticeable UI freeze immediately after `ptd effects`; the log showed the two
effects scouts lasting about `1.98s` and `2.88s`. Treat that as a real
gameplay-impact finding: `ptd effects` stays manual/test-only, and future
normal-use triggers should avoid this status-screen scan.

The current narrative backlog name is The Conquistador's Curse: once the helm is
worn, money starts talking. Keep this as tooltip-only flavor for now, with a
possible cure route reserved for later after direct equipment detection and save
safety are proven.

`v0.56-low-impact-tooltip-watch` responds to that performance pass by changing
the normal watch behavior before expanding the trigger system. Focused Piastre
and Guinea watches now stop after the first successful tooltip paint, while
long repeated watches stay lab-only through config. `v0.56.1` keeps that
behavior and cleans up the command surface so future tests start with the
current route instead of older scout history.

`v0.27-status-effects-ui-scout` confirmed that the Character Info effects screen
is readable through live UI text. Useful widget classes found so far:

- `WBP_CharacterStats_ScreenBig_C`
- `WBP_CharacterBuff_C`
- `WBP_CharacterBuffDescription_C`

Visible text captured from the current character included `Hunger`,
`Conquistador:`, `Increases Damage resistance by 15%`, and `Bulwark`.

`v0.28-status-buff-widget-scout` builds on that result without adding mutation.
The goal is to discover which hidden object or data field sits behind those
visible effect names.

`v0.29-status-effect-row-scout` rethinks Conquistador set bonuses as tiered
2-piece and 4-piece effects. The goal is to compare a row's visible label and
description together, because the 2-piece `Increases Damage resistance by 15%`
bonus and the 4-piece `Bulwark` bonus should not be inferred from a loose label
alone.

`v0.30-status-row-field-scout` built on the successful two-piece test. It keeps
the visible row grouping and adds a read-only look behind the grouped rows at
fields such as `StatusEffect`, `StatusEffectData`, `DataAsset`, `RowName`,
`Row`, and `ID`.

`v0.35-source-stage-log-sync` makes the workspace consistent again: the editable
`source`, installable `stage`, and archive-shaped `files` copies now carry the
same script/config/README, and the docs/manifest/install helpers point at the
same current build.

`v0.36-console-interface` adds the `ptd` in-game console interface and F9 status
summary so the scout can be operated and inspected from inside Windrose instead
of relying only on exported logs.

`v0.37-console-workflow` turns the console into a reusable evidence workflow:
`ptd ping`, `ptd route`, `ptd session`, `ptd mark`, and `ptd handoff` emit
stable log markers for future Workbench analysis.

`v0.38-console-goals` adds `ptd goals`, which prints the current loaded build,
the testing objectives, and the decision gate before automatic equipment/status
gating should be added.

`v0.39-loaded-goals` makes `ptd goals` read the enabled UE4SS mod list and add
known Workbench companion goals when mods such as Every ship is a Whale,
Boarding Completion Scout, or TradeNetworkScout are loaded.

`v0.40-no-console-hotkey` adds an `F10` fallback that writes the same goal
summary to the log when Windrose will not open a console.

`v0.41-console-enabler-compatible` moves the fallback to `F11` so the Workbench
`ConsoleEnablerMod` utility can use `F10` or `Tilde` to open the visible
in-game console.

`v0.42-effects-shallow-safe` disables the default deep status row/buff/struct
probes after `ptd effects` crashed during `ST_CharacterBuff` probing on the
Character Info status screen. Use the shallow `ptd effects` path for now.

`v0.43-test-cockpit` adds `ptd cockpit` plus `ptd now`, `ptd awesome`, and
`ptd next` aliases. The command summarizes the loaded build, enabled mods,
safety settings, latest evidence counts, companion-mod context, and the next
commands to run.

`v0.44-cockpit-safety-truth` keeps the same cockpit workflow and fixes the
cockpit safety line so it reports `effects_mode=shallow-safe` when row-field,
buff-widget, and struct probes are all disabled.

`v0.45-dashboard-bridge` adds a durable file-backed command bridge from the
Workbench dashboard to the loaded PTD runtime. The bridge uses
`dashboard-command.txt` for one pending command and `dashboard-command-ack.txt`
for acknowledgement/output. The dashboard refuses to replace an unacknowledged
pending command; refresh for the game acknowledgement or use Clear Pending when
you deliberately want to discard the waiting command.

`v0.47-dashboard-command-surface` fixed the dashboard command surface so the
visible dropdown matched PTD's workflow at the time. Current testing uses
console/dashboard commands only; runtime hotkeys remain removed in v0.63.

The v0.47 in-game Guinea smoke test passed: while hovering a Guinea inventory
item/tooltip, `ptd paint` reported `target=2`, `roots=2`, and
`display_paints=2`. The old icon-count path stayed disabled
(`icon-count-paint skipped reason=disabled`), so the proof is still UI display
text only rather than an inventory value write.

`v0.48-treasure-hunt-watch` adds `ptd hunt`, a short watch window that repeats
the same proven guarded display-paint scan while you hover Piastre or Guinea.
Use `ptd stop` to cancel it. v0.51 replaces the old broad icon-count painter
with a guarded slot badge painter that skips ambiguous matches.

## Uninstall

Remove the `PirateTreasureDelusion` folder from the UE4SS `Mods` folder and remove or disable `PirateTreasureDelusion : 1` from `mods.txt`.
