# PTD Gameplay-Impact Investigation

Date: 2026-05-20

Status: current investigation note.

## Why This Note Exists

Players will often keep Piastre in a toolbelt slot because toolbar items do not
auto-transfer like ordinary container items. That means PTD should treat the
toolbelt as the normal currency display surface, not as a special edge case.

The safety target is bigger than "no crash." PTD should also avoid making
inventory use feel worse, especially on a machine where Windrose can already
push CPU near 95-100%.

## Investigation Standard

- PTD must stay tooltip-only and display-only for this route.
- The toolbelt is a display surface only.
- PTD must not move, merge, split, transfer, count-edit, badge-edit, or rewrite
  Piastre in the toolbar.
- The retired slot badge painter remains disabled.
- Any normal player-facing watch should become shorter and narrower after proof,
  ideally stopping after the first successful tooltip paint.

## Evidence To Collect

Pair three evidence types:

- PTD/UE4SS log markers such as `paint-gate`, `treasure-hunt`,
  `target-tooltip-root`, `display-paint`, `icon-count-paint skipped`, and
  `no_inventory_writes=true`.
- Read-only Windows process samples from
  `scripts/Start-PTDPerfCapture.ps1`, written to ignored
  `scratch/ptd-perf/` CSV files. These include Windrose process CPU/memory,
  total system CPU, available memory, thread count, and handle count.
- Player feel notes: menu responsiveness, tooltip delay, drag/split feel,
  stutter, CPU pegging, memory growth, and time/weather catch-up after long UI
  holds.

When the player reports a bad-feeling moment, compare the approximate clock time
to both PTD log markers and the CPU/memory sample row for that moment.

## First Reviewed Result

The active Piastre-in-toolbelt watch itself did not show an obvious CPU or
memory penalty in the first allowed pass, but `ptd effects` caused a noticeable
UI freeze for about two seconds. The copied log supports the report: the two
effects scouts lasted about `1.98s` and `2.88s`.

Design consequence: keep `ptd effects` as a manual test-prep diagnostic only.
Do not make the status/effects scan an automatic or normal gameplay-time trigger
refresh. Future trigger work should prefer direct equipment identity or a custom
item/status route that does not require freezing the UI during play.

## v0.65 Timed-Buff Result

Session `ptd_v065_buff` tested the named PTD-local `Rum Delusion` timed buff
with a matching CPU/memory capture. The first Piastre attempt after reset
blocked with no Rum buff. `ptd drunk` then observed the visible Rum Bottle
long-effect tooltip and started the local 60-second buff. While active, Piastre
tooltip paint succeeded once and stopped after painting. After expiry, a later
Piastre attempt blocked with `reason=rum-delusion-buff-expired`.

Performance summary:

- The capture found `Windrose-Win64-Shipping` for all `254` samples from
  `10:12:05` to `10:19:03`.
- Windows reported `0` not-responding samples.
- The `ptd drunk` and active Piastre paint windows stayed close to the nearby
  baseline game CPU range.
- Working set did not grow during the pass.
- Brian's player-feel note: no noticeable performance impact was felt during
  the v0.65 timed-buff test.

Design consequence: continue the Rum Delusion route. The next PTD work should
tune timer/refresh behavior and message-module behavior before adding any risky
new detector. Keep `ptd effects` manual and keep direct equipment property
walking retired.

## v0.66 Prepared Performance Requirement

The next prepared pass is `ptd_v066_msg` with performance label
`ptd_v066_timed_buff_tuning`. It keeps the raw Rum Bottle evidence freshness at
60 seconds, sets the PTD-local Rum Delusion buff window to 90 seconds, and
expects active coin tooltip messages to come from the tracked
`rum_delusion_default` TimedBuff pool. Run the CPU/memory watcher during the
pass and record player feel again, especially tooltip delay, input freeze,
stutter, and whether the longer window has any noticeable cost.

If `ptd config` or `ptd handoff` shows a connected-mod direct message from
Whale or another provider, record that bridge state separately before judging
the v0.66 TimedBuff message source. Connected lore is valid evidence for its
own route, but it can make the Rum Delusion message-source proof ambiguous.

## v0.66 Reviewed Result And v0.66.1 Follow-Up

Session `ptd_v066_msg` runtime-confirmed the 90-second timer/gate route. The
no-buff Piastre attempt blocked first. `ptd drunk` then observed the Rum Bottle
long-effect tooltip with `path_candidates=4`, `text_reads=4`, `reports=2`, and
`stopped_early=true`, refreshing the local `Rum Delusion` buff for 90 seconds.
While active, Piastre tooltip paint succeeded once, stopped after painting, and
kept `icon_paints=0`. After expiry, the gate blocked again with
`reason=rum-delusion-buff-expired`.

The pass did not prove the intended `rum_delusion_default` TimedBuff message
source. The handoff showed the last lore pool as AmountTier fallback
(`drowned_merchant_default_wealthy_3`). Code review found the cause: non-tier
message pools such as `rumDelusion` inherited a fake amount-tier filter during
normalization, so their messages could not match real amount tiers such as
`wealthy`.

v0.66.1 fixes the pool matcher and should be tested with performance label
`ptd_v0661_msg_pool` and session label `ptd_v0661_msg`. The expected proof is
the same low-impact route plus a `currency-lore timed-buff-message` marker from
`rum_delusion_default` while the local buff is active.

## v0.66.1 Message Source And Clunk Result

Session `ptd_v0661_msg` runtime-confirmed the message-pool fix. The reset/no
Rum Piastre attempt blocked first. `ptd drunk` then observed the visible Rum
Bottle long-effect tooltip with `path_candidates=4`, `text_reads=4`,
`reports=2`, and `stopped_early=true`, refreshing the local `Rum Delusion` buff
for 90 seconds. While active, Piastre tooltip paint selected
`currency-lore timed-buff-message` with `id=rum_delusion_time_remaining` and
showed `Rum Delusion has 76 seconds left to lie.` The pass remained
display-only with `display_paints=2`, `icon_paints=0`,
`no_inventory_writes=true`, and stop-after-first disarm.

Performance summary:

- The capture found `Windrose-Win64-Shipping` for all `127` samples from
  `12:13:46` to `12:17:41`.
- Windows reported `0` not-responding samples.
- The game process averaged about `47%` CPU and peaked around `72%` during the
  capture.
- Total system CPU reached `100%`, including around the active Piastre paint
  window.
- Working set did not grow during the pass.
- Brian's player-feel note: the test worked, but there was lag that was hard to
  track and the interaction felt clunky.

Design consequence: v0.67 should be low-clunk tooltip-paint tuning before any
new detector type. Keep the proven Rum Delusion route, but reduce or gate
repeated tooltip repaints and investigate whether the paint scan can avoid
unnecessary duplicate-root work.

## v0.67 Low-Clunk Preparation

v0.67 implements the first tuning response to the v0.66.1 clunky-feel note. It
does not add new trigger types or new gameplay behavior. It keeps the proven Rum
Delusion route and lowers active tooltip work:

- stop the UI scan after the first target tooltip root by default;
- cap target tooltip roots at `1`;
- cap display paint writes at `1`;
- reduce delayed display repaint from `75/150/300/600ms` to one `150ms`
  repaint;
- log scan count and early-stop state so the next performance pass can compare
  the reduction against v0.66.1.

The next test should use session `ptd_v067_clunk` and performance label
`ptd_v067_low_clunk`.

## v0.67 Low-Clunk Result

Session `ptd_v067_clunk` runtime-confirmed the low-clunk pass. The reset/no-buff
Piastre attempt blocked first. `ptd drunk` then observed the visible Rum Bottle
long-effect tooltip with `path_candidates=4`, `text_reads=4`, `reports=2`, and
`stopped_early=true`, refreshing the PTD-local `Rum Delusion` buff for 90
seconds.

Active Piastre paint selected `currency-lore timed-buff-message` from
`rum_delusion_default`, scanned `640` UI objects before early stop, painted one
tooltip amount widget with `display_paints=1`, ran one
`display-repaint delay_ms=150`, kept `icon_paints=0`, and disarmed after paint.

Performance summary:

- The capture found `Windrose-Win64-Shipping` for all `177` samples from
  `19:30:20` to `19:35:20`.
- Windows reported `0` not-responding samples.
- Around the blocked Piastre, `ptd drunk`, and active Piastre paint markers,
  process CPU stayed within the normal captured game range.
- Private memory did not grow during the pass.
- Brian's player-feel note: no noticeable lag was felt during the v0.67
  low-clunk tooltip-paint test.

Design consequence: keep the low-clunk defaults as the normal PTD paint route
before adding new detectors. If a future visible tooltip fails to show the
message, try `MAX_TOOLTIP_ROOTS=2` as a narrow fallback before broadening scans.

## v0.69 False Treasure Directions Result

Session `ptd_v069_msg` runtime-confirmed the first funny false-treasure message
module. The reset/no-buff Piastre attempt blocked first. `ptd drunk` then
observed the visible Rum Bottle long-effect tooltip, refreshed the PTD-local
`Rum Delusion` buff for `120` seconds, and `ptd triggers` reported
`paint_gate allowed=true` from `source=local_timed_buff`.

Active Piastre paint selected `currency-lore timed-buff-message` from
`false_treasure_directions` with `id=false_treasure_sideways_excuse` and showed
`At the bottom, dig sideways into a better excuse.` The pass stayed
display-only with one target tooltip root, `display_paints=1`,
`icon_paints=0`, one `display-repaint delay_ms=150`, and stop-after-first
disarm.

Performance summary:

- The latest capture found `Windrose-Win64-Shipping` for all `100` samples from
  `23:33:06` to `23:35:44`.
- Windows reported `0` not-responding samples.
- Around `ptd drunk` and active Piastre paint, process CPU stayed inside the
  normal captured game range.
- Working set and private memory did not grow during the pass.
- Brian's player-feel note: the test worked; no separate lag complaint was
  recorded for this pass.

Design consequence: the fake treasure-directions module is viable as tooltip
humor inside the runtime-only Rum Delusion window. Tune message variety and
readability before returning to direct equipment detection or any new trigger
type.

## v0.70 Rum Surface Guard Result

v0.70 kept the v0.69 message-module route and added a safety/readability proof
around which Rum tooltip is allowed to start the PTD-local buff. The active
effect tooltip can be reached from Inventory status buffs or the Character
Status / effects page. The ordinary Rum Bottle inventory item tooltip can also
be visible, but it does not start Rum Delusion by itself.

The route remains manual and display-only. `ptd drunk` path-filters to the
active long-effect/status tooltip surface, logs
`required_surface=long-effect-tooltip` and
`inventory_item_tooltip_allowed=false`, and starts or refreshes the 120-second
local timer only when that active effect tooltip is observed. PTD does not read
the real game food-buff timer; `remaining_seconds` is PTD's local runtime timer.

Runtime result:

- Session label: `ptd_v070_surface`.
- Performance label: `ptd_v070_surface_guard`.
- Negative check: ordinary Rum Bottle inventory item tooltip plus `ptd drunk`
  left the local buff missing/expired and paint blocked.
- Positive check: active Rum Bottle effect tooltip plus `ptd drunk` started Rum
  Delusion, then Piastre paints from `false_treasure_directions` were visibly
  observed with the v0.67 low-clunk one-root/one-paint/one `150ms` repaint
  route.
- Performance follow-up: the first active paint was logged but not visually
  noticed; process samples did not show an obvious performance cause. Treat
  this as a player-facing timing/readability issue before widening scans.

## v0.71 Visibility Repaint Tuning Preparation

v0.71 keeps the v0.70 surface guard, the v0.67 low-clunk scan caps, and the
fake-treasure message module. The only runtime tuning change is
`DISPLAY_PAINT_RETRY_MS=150,500,1000`, which repaints the same already-painted
tooltip amount widget over a one-second window after the manual `ptd piastre`
command. This is meant to make the first active message easier to see after
console entry without scanning more tooltip roots or touching inventory slots.

Next performance pass:

- Session label: `ptd_v071_visibility`.
- Performance label: `ptd_v071_visibility`.
- Expected negative check: ordinary Rum Bottle inventory item tooltip plus
  `ptd drunk` still leaves the local buff missing/expired and paint blocked.
- Expected positive check: active Rum Bottle effect tooltip plus `ptd drunk`
  starts Rum Delusion, then Piastre paints once from
  `false_treasure_directions` with one target tooltip root, one display paint,
  and `display-repaint` at `150`, `500`, and `1000ms`.
- Record player feel and readability: whether the first message is easier to
  see, whether the one-second repaint window feels clunky, and whether any
  tooltip delay/input freeze/stutter is noticed.

## Publication Form

Keep a cleaned performance summary with PTD's published README, changelog, or
release notes when this mod is packaged for other players. The summary should
say what was tested, what the player felt, what CPU/memory evidence showed, and
what changed in the design because of it.

For the first reviewed pass, the publishable version is:

- Piastre in the toolbelt was tested as a normal player case.
- The active tooltip watch completed 15/15 ticks, remained display-only, and
  did not show an obvious CPU or memory penalty compared with the earlier
  inventory-open baseline.
- The status/effects scout caused a noticeable UI freeze of about two seconds,
  so that command remains manual/test-only and should not be used as a normal
  gameplay-time trigger refresh.
- The v0.65 local timed-buff pass found no noticeable player-felt impact and no
  Windows not-responding samples while proving blocked/no-buff, active-buff
  paint, and expired-buff blocking.
- The v0.66.1 pass proved the longer 90-second window and TimedBuff message
  source, with no Windows not-responding samples and no memory growth. Brian
  reported lag that was hard to track and a clunky feel, so the next design
  consequence is low-clunk tooltip-paint tuning before adding new triggers.
- The v0.67 pass proved that low-clunk tuning route: one target tooltip root,
  one display paint, one 150ms repaint, no Windows not-responding samples, no
  memory growth, and no noticeable lag reported by Brian.
- The v0.69 pass proved the false-treasure message module can win TimedBuff
  message selection while keeping the same low-clunk route: one target tooltip
  root, one display paint, one 150ms repaint, no Windows not-responding samples,
  no memory growth, and no real treasure, reward, inventory, save, or status
  mutation.
- The v0.70 pass keeps those performance boundaries and runtime-confirmed the
  publishable surface rule: Rum Delusion starts from the active Rum
  long-effect/status tooltip, not from the ordinary Rum Bottle inventory item
  tooltip. Repeated active Piastre paints were visibly observed; the first
  active paint can still be easy to miss, so future work should tune
  player-facing timing and readability before expanding trigger types.
- The v0.71 prepared pass keeps the same one-root/one-paint route and tests only
  a `150/500/1000ms` repaint window on the same tooltip widget. Treat its result
  as player-feel evidence, not proof of a new trigger or detector.

Keep raw sampler CSVs, copied full logs, local file paths, and machine-specific
captures out of public packages unless a support case specifically needs a
sanitized excerpt.

## First Test Shape

1. Baseline with Piastre visible in the toolbelt, no PTD paint command.
2. Blocked gate with no Conquistador trigger observed.
3. Allowed gate with Conquistador observed and Piastre hovered in the toolbelt.
4. Later, a separate inactive-PTD drag/split/container-transfer stress pass.

Do not run an active-paint drag/split stress test until the baseline and
ordinary tooltip passes are reviewed.
