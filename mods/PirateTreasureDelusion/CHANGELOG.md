# Changelog

## Host-only feasibility track - 2026-05-25

- Added a PTD host/server-first feasibility track separate from the current
  client-side UE4SS tooltip-paint scout.
- Recorded the current research answer: Rum exposes a real visible
  long-effect/status UI locally, WindrosePlus provides `Food_RumBottle`,
  `CT_Food_GE_Values`, and `CT_Consumable_GE_Values` leads, but exact
  Rum/status text ownership and host-to-client visibility are still unverified.
- Added a source-only proof spec for `WR_PTD_RumStatusTextProof_v001` using the
  marker `PTD_HOST_PROOF_RUM_TEXT`.
- Kept v0.75.1 as lab/scout evidence and paused expansion of live widget
  painting while host-only feasibility is being proven.
- No runtime code, staged install files, packages, inventory behavior, save
  behavior, status duration, stats, rewards, maps, item ownership, or currency
  data changed in this slice.

## v0.75.1-stale-root-surface-guard-hotfix - 2026-05-24

- Reviewed Brian's v0.75 gameplay report and copied log. The blocked/no-buff
  path stayed blocked, the ordinary Rum Bottle inventory tooltip stayed
  negative, and the active Rum Bottle long-effect tooltip started the local Rum
  Delusion buff.
- Found the actual v0.75 blocker: after `ptd cue piastre 5`, every delayed
  paint tick failed with `attempt to call a nil value (global
  'collect_text_values')`, so the test could not reach `target-tooltip-root`,
  stale-root skip, or display-paint evidence.
- Fixed the Lua helper scope by forward-declaring `collect_text_values` before
  the v0.75 tooltip-root helpers and assigning the implementation into that
  scope.
- Kept the same v0.75 route, recommended session label `ptd_v075_surface`,
  perf label `ptd_v075_surface_guard`, two-root/two-paint limits, Rum surface
  guard, console-only testing, no icon-count paint, and
  display-only/no-inventory-write safety posture.
- Runtime-confirmed mixed proof in session `ptd_v075_surface_guard`: the
  helper-scope error was gone, blocked/no-Rum Piastre stayed blocked, ordinary
  Rum Bottle inventory tooltip stayed negative, active Rum long-effect/status
  tooltip started the PTD-local buff, and delayed Piastre paint reached
  `display-paint complete` with `icon_paints=0`.
- Toolbelt and inventory Piastre both eventually had screenshot-visible markers
  after repeated delayed cues, but first-attempt visibility remained unreliable
  on both surfaces. Treat this as useful mixed proof, not a final default.
- Stale-root counters appeared through `skipped_already_painted_roots`, but the
  detailed `root_id` / `surface_hint` lines were not visible in the normal log
  level. The next slice should promote compact root evidence to normal
  log/cockpit/handoff output.
- Performance capture `ptd_v075_surface_guard` covered the main cue window with
  `196` samples, `0` not-responding samples, and no hard hang. Brian reported
  brief obvious stutter around the delayed cue window, and the log showed
  repeated `689` to `816` TextBlock scans with some `stopped_early=false`
  passes. Next work should reduce scan cost before adding triggers or flavor.

## v0.75-stale-root-surface-guard - 2026-05-24

- Prepared the inventory-surface visibility slice after the v0.74 mixed proof:
  toolbelt Piastre was visibly painted, while inventory Piastre logged
  successful paint without visible confirmation.
- Kept the v0.70 Rum surface guard, v0.72 delayed hover cue, v0.74 two-root /
  two-paint coverage, `DISPLAY_PAINT_RETRY_MS=0,150,300,600`, console-only
  testing, and display-only/no-inventory-write safety posture.
- Added target tooltip trace markers for `root_id`, `surface_hint`, name-widget
  state, amount-widget state, and pre-paint amount text.
- Added stale-root protection: candidate tooltip roots whose amount text already
  contains a prior PTD-appended message are logged as
  `target-tooltip-root-skip reason=already-painted` and skipped before paint.
- Added the `no-fresh-tooltip-root` result so an inventory miss can be separated
  from trigger failure, Rum detection failure, basic paint failure, or
  performance trouble.
- Updated the recommended session to `ptd_v075_surface` and optional perf label
  to `ptd_v075_surface_guard`.

## v0.74-visible-paint-narrowing - 2026-05-24

- Prepared the next reliability tuning slice after the runtime-confirmed v0.73
  broad-paint diagnostic.
- Kept the v0.70 Rum surface guard, v0.72 delayed hover cue,
  `false_treasure_directions` TimedBuff messages, console-only testing, and
  display-only/no-inventory-write safety posture.
- Narrowed active coin tooltip paint from `MAX_TOOLTIP_ROOTS=3`,
  `MAX_DISPLAY_PAINTS=3`, and `DISPLAY_PAINT_RETRY_MS=0,75,150,300,600` to
  `MAX_TOOLTIP_ROOTS=2`, `MAX_DISPLAY_PAINTS=2`, and
  `DISPLAY_PAINT_RETRY_MS=0,150,300,600`.
- Updated the recommended session to `ptd_v074_tune` and perf label to
  `ptd_v074_paint_tuning`.
- Added screenshot evidence instructions for visible tooltip proof: raw images
  stay local-only, while the tracked evidence should record the screenshot
  label, tested surface, visible/not-visible result, and matching
  `ptd mark screenshot_*` marker.
- Prepared expectation before runtime proof: blocked/no-buff Piastre stays
  blocked, ordinary Rum Bottle item tooltip stays negative, active Rum Bottle
  long-effect/status tooltip starts the local Rum Delusion window, delayed
  Piastre paint is visible on toolbelt and inventory surfaces with
  `display_paints=1..2`, `icon_paints=0`, no inventory/save/status mutation,
  and no noticeable clunk.
- Runtime-confirmed session `ptd_v074_tune`: blocked/no-buff Piastre stayed
  blocked, ordinary Rum Bottle inventory item tooltip stayed negative, active
  Rum Bottle long-effect/status tooltip started the PTD-local Rum Delusion
  window, delayed toolbelt Piastre paint was visible and marked
  `screenshot_toolbelt_visible`, and delayed inventory Piastre paint logged
  successful `target=2`, `roots=2`, `display_paints=2`, `icon_paints=0` but
  was not visibly observed and was marked `screenshot_visible_missed`.
- Performance capture label `ptd_v074_paint_tuning` recorded `173` Windrose
  samples with `0` not-responding samples, stable thread count, no memory
  growth pattern during the paint windows, and Brian reported no noticeable
  lag, freeze, delay, or clunk. Next work should isolate inventory-surface
  visibility rather than add triggers, hotkeys, or broader gameplay behavior.

## v0.73-broad-paint-diagnostic - 2026-05-24

- Prepared a focused reliability diagnostic for the logged-but-not-visible
  tooltip problem without adding hotkeys, automatic polling, new trigger types,
  inventory mutation, save mutation, real status-effect mutation, slot badge
  paint, real treasure, map markers, or rewards.
- Kept the v0.70 Rum surface guard and v0.72 delayed hover cue, but
  temporarily broadened active coin paint coverage to compare against the older
  reliable route: `MAX_TOOLTIP_ROOTS=3`, `MAX_DISPLAY_PAINTS=3`, and
  `DISPLAY_PAINT_RETRY_MS=0,75,150,300,600`.
- Updated the recommended session to `ptd_v073_broad` and perf label to
  `ptd_v073_broad_paint`.
- Decision target: if visible inventory/toolbelt paint becomes reliable again
  without noticeable clunk, the v0.67 one-root/one-paint cap was likely too
  narrow; if it still logs paint but remains invisible, the next slice should
  inspect tooltip identity/readback rather than add more timing retries.
- Runtime-confirmed session `ptd_v073_broad`: blocked/no-buff Piastre stayed
  blocked, active Rum Bottle long-effect evidence started the local Rum
  Delusion buff, delayed Piastre paint fired with `target=3`, `roots=3`,
  `display_paints=3`, and `icon_paints=0`, and Copy + Prepare Analysis captured
  the handoff markers.
- Brian reported the pass worked with no noticeable lag. He may have felt a
  tiny stutter during painting only because he was watching closely, so the
  next tuning step should keep v0.73 as a reliability proof and narrow toward
  the smallest visible, low-clunk limits.

## v0.72-delayed-hover-cue - 2026-05-24

- Prepared a delayed in-game hover cue for the runtime-confirmed Rum Delusion
  tooltip route without adding hotkeys, automatic polling, new detector types,
  inventory mutation, save mutation, real status-effect mutation, slot badge
  paint, real treasure, map markers, or rewards.
- Added `ptd cue piastre 5` / `ptd cue guinea 5` and shorthand
  `ptd piastre 5` / `ptd guinea 5`. These commands arm the normal low-clunk
  treasure watch after a short countdown so the player can close the console,
  keep Windrose focused, and hover the coin before PTD fires.
- Kept the v0.71 visibility repaint list (`150/500/1000ms`) on the same
  already-painted tooltip amount widget, with one target tooltip root and one
  display paint by default.
- Added `delayed-paint armed`, `delayed-paint firing`, `delayed_paint_seconds`,
  and `console-delayed-paint` markers so Workbench analysis can distinguish
  delayed hover cue timing from direct console/dashboard paint attempts.
- Updated `ptd help`, `ptd goals`, `ptd cockpit`, `ptd route`,
  `ptd config`, `ptd safe`, README guidance, installed notes, manifest,
  Workbench Copy + Prepare Analysis wording, and dashboard dropdown command for
  session `ptd_v072_cue` and performance label `ptd_v072_delayed_hover`.
- Gameplay proof is pending. The expected pass is blocked/no-buff first,
  ordinary Rum Bottle inventory item tooltip negative check, active Rum Bottle
  long-effect/status tooltip `ptd drunk`, active `ptd cue piastre 5`, visible
  Piastre paint from `false_treasure_directions`, `display_paints=1`,
  `display-repaint` at `150/500/1000ms`, `icon_paints=0`, no
  inventory/save/status mutation, and a player note on whether keeping Windrose
  focused makes the message visible.

## v0.71-visibility-repaint-tuning - 2026-05-24

- Prepared a narrow visibility tuning pass for the runtime-confirmed Rum
  Delusion route without adding new detector types, automatic polling,
  inventory mutation, save mutation, real status-effect mutation, slot badge
  paint, or runtime hotkeys.
- Kept the v0.70 surface guard: `ptd drunk` should start or refresh the local
  buff only from the active Rum Bottle long-effect/status tooltip, not the
  ordinary Rum Bottle inventory item tooltip or combat HUD icon.
- Kept the v0.67 low-clunk active scan caps: one target tooltip root, one
  display paint, `MAX_DISPLAY_PAINTS=1`, and `MAX_TOOLTIP_ROOTS=1`.
- Changed only the delayed repaint list from one `150ms` repaint to `150`,
  `500`, and `1000ms` repaints on the same already-painted tooltip amount
  widget so the first active Piastre message is easier to see after console
  entry.
- Updated `ptd goals`, `ptd route`, `ptd cockpit`, README guidance, installed
  notes, Workbench Copy + Prepare Analysis markers, and dashboard dropdown
  command for session `ptd_v071_visibility` and performance label
  `ptd_v071_visibility`.
- Gameplay proof is pending. The expected pass is blocked/no-buff first,
  ordinary Rum Bottle inventory item tooltip negative check, active Rum Bottle
  long-effect/status tooltip `ptd drunk`, active Piastre paint from
  `false_treasure_directions`, `display_paints=1`, `display-repaint` at
  `150/500/1000ms`, `icon_paints=0`, no inventory/save/status mutation, and a
  player note on whether the first visible paint is easier to catch.

## v0.70-rum-surface-guard - 2026-05-24

- Prepared a small Rum surface guard pass without adding new detector types,
  automatic polling, inventory mutation, save mutation, real status-effect
  mutation, slot badge paint, or runtime hotkeys.
- Kept the runtime-confirmed v0.69 `false_treasure_directions` module and the
  v0.67/v0.68 low-clunk tooltip defaults: one target tooltip root, one display
  paint, and one `150ms` repaint.
- Clarified that `ptd drunk` should start or refresh the PTD-local `Rum
  Delusion` buff only from the active Rum Bottle long-effect/status tooltip in
  Inventory status buffs or the Character Status / effects page.
- Added explicit log/cockpit/handoff markers:
  `required_surface=long-effect-tooltip` and
  `inventory_item_tooltip_allowed=false`.
- Updated `ptd help`, `ptd goals`, `ptd research`, `ptd route`, README guidance,
  installed notes, Workbench Copy + Prepare Analysis markers, and dashboard
  dropdown command for session `ptd_v070_surface` and performance label
  `ptd_v070_surface_guard`.
- Expanded `false_treasure_directions` to version `1.1.0` with more opening,
  mid-window, and late-window fake treasure directions while keeping the module
  display-only.
- Runtime-confirmed the v0.70 route: the ordinary Rum Bottle inventory item
  tooltip did not start the local buff, the active Rum Bottle long-effect/status
  tooltip started the 120-second PTD-local Rum Delusion buff, and repeated
  active Piastre paints visibly showed `false_treasure_directions` messages
  while keeping one target tooltip root, one display paint, one `150ms` repaint,
  `icon_paints=0`, and no real treasure, map marker, reward, inventory, save,
  or status-effect mutation. The first active paint was logged but not visually
  noticed, so future work should improve player-facing timing/readability.

## v0.69-false-treasure-directions - 2026-05-23

- Prepared the funny false-treasure message module without adding new trigger
  types, automatic polling, real treasure spawns, map markers, rewards,
  inventory mutation, save mutation, real status-effect mutation, slot badge
  paint, or runtime hotkeys.
- Added `false_treasure_directions` theme pack with active Rum Delusion
  TimedBuff messages that give absurd dig directions and keep encouraging the
  player one pace farther and deeper.
- Labeled the module "Life of a Drunken saylur! Rum cycle." while keeping the
  internal `false_treasure_directions` ID stable for logs, config, and tests.
- Gave the module a higher theme priority than the base
  `rum_delusion_default` pack so the v0.69 test can prove the new module wins
  TimedBuff message selection.
- Kept the v0.67/v0.68 low-clunk tooltip defaults:
  `STOP_UI_SCAN_AFTER_TARGET_ROOTS=true`, `MAX_TOOLTIP_ROOTS=1`,
  `MAX_DISPLAY_PAINTS=1`, and `DISPLAY_PAINT_RETRY_MS=150`.
- Updated `ptd goals`, `ptd route`, README guidance, installed notes,
  Workbench Copy + Prepare Analysis markers, and dashboard dropdown command for
  session `ptd_v069_treasure` and performance label `ptd_v069_treasure_msgs`.
- Runtime-confirmed session `ptd_v069_msg`: the blocked/no-buff Piastre path
  blocked first, `ptd drunk` observed the visible Rum Bottle long-effect
  tooltip and refreshed the 120-second local `Rum Delusion` buff, then active
  Piastre paint selected `false_treasure_directions` message
  `false_treasure_sideways_excuse`.
- Confirmed the visible proof line: `At the bottom, dig sideways into a better
  excuse.` The pass stayed display-only with `display_paints=1`,
  `icon_paints=0`, one `display-repaint delay_ms=150`, and stop-after-first
  disarm.
- Recorded paired performance evidence from the latest capture: Windows reported
  `0` not-responding samples, the game process stayed inside the captured CPU
  range around `ptd drunk` and `ptd piastre`, and no memory growth was observed.

## v0.68-timed-buff-feel-tuning - 2026-05-23

- Prepared the next PTD player-feel slice without adding new trigger types,
  automatic polling, background status/effects scanning, inventory mutation,
  save mutation, real status-effect mutation, slot badge paint, or runtime
  hotkeys.
- Kept the v0.67 low-clunk tooltip defaults:
  `STOP_UI_SCAN_AFTER_TARGET_ROOTS=true`, `MAX_TOOLTIP_ROOTS=1`,
  `MAX_DISPLAY_PAINTS=1`, and `DISPLAY_PAINT_RETRY_MS=150`.
- Increased the PTD-local `Rum Delusion` timed buff from `90` seconds to `120`
  seconds while keeping raw Rum Bottle long-effect evidence on its proven
  `60`-second freshness window.
- Expanded `rum_delusion_default` to version `1.1.0` with opening,
  mid-window, and late-window TimedBuff messages for Piastre/Guinea.
- Updated `ptd goals`, `ptd route`, README guidance, installed notes, and
  Workbench Copy + Prepare Analysis markers for session `ptd_v068_feel` and
  performance label `ptd_v068_feel_window`.
- Gameplay proof is pending. The expected pass is blocked/no-buff first,
  active-buff Piastre paint once, wait about one minute without refreshing
  `ptd drunk`, then a second active-buff Piastre paint from the same local
  120-second window with the same one-root/one-paint/one-repaint behavior.

## v0.67-low-clunk-tooltip-paint - 2026-05-23

- Prepared the low-clunk follow-up to the v0.66.1 message proof without adding
  new trigger types, automatic polling, inventory mutation, save mutation,
  status mutation, slot badge paint, or runtime hotkeys.
- Kept the proven Rum Bottle -> PTD-local Rum Delusion -> `rum_delusion_default`
  TimedBuff tooltip route.
- Added low-clunk tooltip scan caps: `STOP_UI_SCAN_AFTER_TARGET_ROOTS=true` and
  `MAX_TOOLTIP_ROOTS=1`, so the active UI scan can stop after the first target
  tooltip root instead of continuing through the full TextBlock list.
- Lowered tooltip amount work from `MAX_DISPLAY_PAINTS=8` to `1`.
- Lowered delayed display repaint work from `0,75,150,300,600` to a single
  `150ms` repaint.
- Added cockpit/status/config/log markers for UI scan count, early-stop state,
  max tooltip roots, max display paints, and repaint timing.
- Updated the next test route to `ptd_v067_clunk` with performance label
  `ptd_v067_low_clunk`.
- Runtime-confirmed session `ptd_v067_clunk`: the reset/no-buff Piastre path
  blocked first, `ptd drunk` observed the visible Rum Bottle long-effect tooltip
  with `path_candidates=4`, `text_reads=4`, `reports=2`, and
  `stopped_early=true`, and active Piastre paint selected the
  `rum_delusion_default` TimedBuff message `rum_delusion_time_remaining`.
- Confirmed the low-clunk paint markers: `ui scout complete ... scanned=640
  stopped_early=true max_roots=1`, `display_paints=1`, one
  `display-repaint delay_ms=150`, `icon_paints=0`, and stop-after-first disarm.
- Recorded paired performance evidence: the sampler found the Windrose process
  for all `177` samples, Windows reported `0` not-responding samples, memory
  did not grow, and Brian reported no noticeable lag.

## v0.66.1-timed-buff-message-pool-fix - 2026-05-23

- Runtime-reviewed session `ptd_v066_msg`: the 90-second local timed buff,
  blocked/no-buff path, one stop-after-first Piastre tooltip paint, and
  expired-buff block all worked.
- Found that the active tooltip message still came from the fallback AmountTier
  pool because non-tier pools such as `rumDelusion` inherited a fake
  amount-tier filter during message normalization.
- Fixed default amount-tier inference so only known tier pool names (`zero`,
  `low`, `modest`, `comfortable`, `wealthy`, and `absurd`) add default
  `amountTiers`.
- Updated the next smoke route to `ptd_v0661_msg` with perf label
  `ptd_v0661_msg_pool`; expected proof is a `currency-lore
  timed-buff-message` marker from `rum_delusion_default`.
- Runtime-confirmed session `ptd_v0661_msg`: the blocked/no-buff Piastre path
  still blocked, `ptd drunk` observed the visible Rum Bottle long-effect tooltip
  with `path_candidates=4`, `text_reads=4`, `reports=2`, and
  `stopped_early=true`, and the active Piastre tooltip selected the
  `rum_delusion_default` TimedBuff message `rum_delusion_time_remaining`.
- Confirmed the visible text proof: `Rum Delusion has 76 seconds left to lie.`
  appeared on the Piastre tooltip while the local buff was active. The paint
  stayed display-only with `display_paints=2`, `icon_paints=0`,
  `no_inventory_writes=true`, and `treasure-hunt disarmed reason=painted`.
- Recorded paired performance evidence: the sampler found the Windrose process
  for all `127` samples, Windows reported `0` not-responding samples, memory
  did not grow, but system CPU reached `100%` and Brian reported the pass worked
  with lag that was hard to track and a clunky feel.
- Promoted the next direction to v0.67 low-clunk tooltip-paint tuning before
  adding new trigger types.

## v0.66-timed-buff-message-tuning - 2026-05-23

- Prepared the next Rum Delusion tuning pass without adding automatic scans,
  runtime hotkeys, inventory mutation, save mutation, real status-effect
  mutation, or slot badge paint.
- Added `RUM_DELUSION_TIMED_BUFF_SECONDS=90` so raw Rum Bottle long-effect
  evidence can keep its proven 60-second freshness window while the PTD-local
  Rum Delusion buff gets a separate 90-second player-feel window.
- Added the `rum_delusion_default` CurrencyLoreTooltipFramework theme with
  `TimedBuff` Piastre/Guinea message objects and local timed-buff conditions.
- Added currency lore support for `TimedBuff` priority, `rumDelusion` pools,
  `localTimedBuffState` conditions, and `{buffName}` / `{remainingSeconds}`
  placeholders.
- Updated `ptd route`, `ptd goals`, `ptd config`, startup markers, README
  guidance, and dashboard log-analysis markers for the v0.66 test label
  `ptd_v066_msg` and performance capture label
  `ptd_v066_timed_buff_tuning`.
- Gameplay proof is pending. The expected pass is blocked/no-buff first,
  active-buff TimedBuff tooltip paint while `local_timed_buff` is active, then
  expired-buff blocking after more than 90 seconds.

## v0.65-local-timed-buff - 2026-05-23

- Added a PTD-local `Rum Delusion` timed buff that starts or refreshes for 60
  seconds when `ptd drunk` observes the visible Rum Bottle long-effect tooltip.
- Added `ptd buff` plus cockpit/triggers/status/config/safe/handoff output for
  buff name, state, source, start time, expiry time, remaining seconds, TTL,
  refresh count, and refresh reason.
- Changed Rum-based paint gating to require the local timed buff to be active.
  Expired buff state blocks Rum-based coin messages until a bounded Rum
  observation starts a new local timer.
- Kept the route display-only and runtime-only: no real Windrose status effect,
  inventory, save, toolbar, item count, price, recipe, or currency value is
  created or mutated.
- Updated the Workbench command bridge/dropdown and Copy + Prepare Analysis
  markers for `ptd buff`, `local_timed_buff`, `console-local-timed-buff`,
  `rum-delusion-buff-active`, and `rum-delusion-buff-expired`.
- Prepared the v0.65 test route with required CPU/memory capture label
  `ptd_v065_timed_buff`.
- Runtime-confirmed session `ptd_v065_buff`: reset/no-buff Piastre blocked,
  `ptd drunk` observed Rum Bottle long-effect evidence with
  `path_candidates=7`, `text_reads=7`, `reports=2`, and `stopped_early=true`,
  the local `Rum Delusion` buff armed for 60 seconds, active-buff Piastre paint
  completed with `display_paints=2` and `icon_paints=0`, and expired-buff
  Piastre blocked with `reason=rum-delusion-buff-expired`.
- Recorded the paired performance result: the CPU/memory watcher captured the
  Windrose process through the active-buff and expiry windows, Windows reported
  no not-responding samples, memory did not grow, and Brian reported no
  noticeable performance impact during the timed-buff test.

## v0.64-ttl-proof - 2026-05-23

- Runtime-confirmed the Rum trigger expiry path using the installed
  `v0.63-food-status-rum-trigger` build and session `ptd_v064_ttl`.
- Confirmed a second `ptd drunk` refreshes the 60-second Rum evidence window:
  the final timer started at `09:15:15`, showed fresh at `age_seconds=17`, and
  was still fresh at `age_seconds=58` with `expires_in=2`.
- Confirmed the same Rum evidence became stale after expiry:
  `age_seconds=76`, `expires_in=0`, and `paint_gate=blocked` with
  `reason=rum-long-effect-stale`.
- Confirmed a Piastre attempt after expiry stayed blocked and display-only:
  `blocked-trigger-gate`, `reason=rum-long-effect-stale`,
  `display_paints=0`, `icon_paints=0`, and Conquistador evidence stayed reset /
  missing.
- Promoted the next implementation direction to a PTD-local timed buff for
  v0.65, with CPU/memory capture required during timed-buff testing.

## v0.63-food-status-rum-trigger - 2026-05-22

- Connected the focused Rum Bottle long-effect evidence from `ptd drunk` to the
  paint gate as an alternate 60-second trigger source.
- Kept the Rum route food-status-style: runtime-only, resettable by `ptd reset`
  or `ptd session <label> reset`, expired by TTL, and naturally gone after game
  restart/logoff because it only lives in Lua runtime state.
- Updated cockpit, triggers, route, config, safety, startup, and handoff wording
  to show Rum freshness, `expires_in`, paint-gate source, and
  `food_status_runtime_only=true`.
- Preserved the existing safety posture: no runtime hotkeys, no inventory/save
  mutation, no icon-count paint, `ptd effects` remains manual, and `ptd helm`
  remains disabled after the v0.57 crash.
- Runtime-confirmed the v0.63 gate on 2026-05-23 with session
  `ptd_v063_rum_gate`: after `ptd session ptd_v063_rum_gate reset`, a Piastre
  hover/run blocked with `blocked-trigger-gate`, `display_paints=0`, and
  `icon_paints=0`.
- Confirmed the Rum route armed from the visible long-effect tooltip:
  `path_candidates=4`, `text_reads=4`, `reports=2`, `stopped_early=true`,
  `food_status_runtime_only=true`, and `paint_gate=allowed` from
  `source=rum_long_effect` / `reason=rum-long-effect-fresh`.
- Confirmed the allowed Piastre pass stayed display-only and stopped after the
  first live tooltip paint: `display_paints=2`, `icon_paints=0`,
  `treasure_hunt=idle`, and the older Conquistador trigger remained reset /
  missing during the Rum-triggered paint.

## v0.62.1-console-only-rum-scout - 2026-05-22

- Removed PTD runtime hotkey registration entirely for testing builds.
- Kept all active actions reachable through explicit `ptd` console commands and
  the Workbench dashboard command bridge.
- Updated current README, installed notes, manifest, config comments, and route
  text so F-key notes are historical only.
- Added a `runtime-hotkeys disabled` startup marker and `hotkeys=removed` loaded
  marker for log analysis.
- Runtime-confirmed the console-only narrow Rum Bottle route: `ptd drunk`
  observed `rum_long_effect` with `path_candidates=4`, `text_reads=4`,
  `reports=2`, and `stopped_early=true`.
- Confirmed the Rum Bottle scout stayed scout-only in this build:
  `paint_gate=blocked`, `display_paints=0`, `icon_paints=0`, and no
  inventory/save mutation evidence.

## v0.62-narrow-rum-long-effect-scout - 2026-05-22

- Narrowed `ptd drunk` from the v0.61 broad text-read scout to a
  `long-effect-focused` scout that checks object path first and reads live text
  only on long-effect tooltip candidates.
- Added scan-impact markers for the next test: `mode`, `path_candidates`,
  `text_reads`, and `stopped_early`.
- Capped the focused Rum Bottle text reads at `80` and stop early after the Rum
  Bottle name plus description are found.
- Kept the route scout-only: it still does not refresh Conquistador trigger
  evidence, allow tooltip paint, start a treasure watch, mutate inventory, or
  touch saves.
- Updated the PTD route to `ptd_v062_rum_narrow` so the next pass can compare
  the new focused scan against the v0.61 `1149` TextBlock / about `4.8s`
  baseline.

## v0.61-rum-long-effect-scout - 2026-05-21

- Promoted the observed Rum Bottle long-effect tooltip surface into an explicit
  scout signal: `rum-long-effect-candidate` / `rum_long_effect`.
- Kept `ptd drunk`, `ptd alcohol`, and `ptd drink` manual and scout-only; they
  still do not refresh Conquistador trigger evidence, allow tooltip paint, or
  mutate inventory/save state.
- Updated cockpit, status, config, safety, route, goals, handoff, Workbench
  handoff patterns, and dashboard command lists so the v0.61 Rum Bottle route is
  visible before testing.
- Preserved the v0.59 60-second Conquistador trigger lifecycle, v0.56
  stop-after-first-paint behavior, v0.58 connected lore state support, disabled
  direct helmet scout, disabled icon-count badge painter, and no-inventory-write
  posture.
- Runtime-confirmed the scout on 2026-05-22: after a post-character-switch
  `ptd session ptd_v061_rum_long reset`, `ptd drunk` found Rum Bottle
  long-effect tooltip evidence and ended with `drunk_reports=2`, `rows=5`,
  `rum_long_effect=observed`, and `last_seen=13:21:46`.
- Confirmed the scout did not refresh the Conquistador gate or allow paint:
  `paint_gate` stayed blocked with `reason=trigger-not-observed`,
  `display_paints=0`, `icon_paints=0`, and no inventory/save mutation evidence.
- Recorded the performance caveat: this is still a manual lab scout because the
  pass scanned `1149` TextBlocks over about `4.8` seconds; narrow the
  long-effect path before using Rum Bottle evidence as a gameplay trigger.

## v0.60-drunk-status-scout - 2026-05-21

- Added `ptd drunk` / `ptd alcohol` / `ptd drink` as a manual scout for
  alcohol, drunk, intoxication, dizziness, blur, and hallucination status UI
  evidence after using an in-game drink candidate.
- Kept the drunk/consumable route scout-only: it records `drunk-status-*`
  markers, does not refresh trigger evidence, and does not allow tooltip paint.
- Updated cockpit, status, config, safety, route, goals, handoff, Workbench
  handoff patterns, and dashboard command lists so the v0.60 alcohol route is
  visible before testing.
- Preserved the v0.59 60-second Conquistador trigger lifecycle, v0.56
  stop-after-first-paint behavior, v0.58 connected lore state support, disabled
  direct helmet scout, disabled icon-count badge painter, and no-inventory-write
  posture.

## v0.59-trigger-lifecycle - 2026-05-21

- Added trigger lifecycle safety before new worn-item or consumable trigger work.
- Added `TRIGGER_OBSERVATION_TTL_SECONDS=60`; a positive status/effect
  observation now becomes stale after 60 seconds and paint blocks with
  `reason=trigger-stale`.
- Added `ptd reset` and `ptd trigger reset` to clear volatile trigger evidence
  without restarting Windrose.
- Added `ptd session <label> reset` so a labeled test can start from a clean
  trigger gate; plain `ptd session <label>` now warns that trigger evidence is
  unchanged.
- Updated `ptd cockpit`, `ptd triggers`, `ptd status`, and handoff output to
  report trigger freshness, `age_seconds`, `expires_in`, and `ttl_seconds`.
- Kept `ptd helm` disabled-after-crash; no direct equipment property walk was
  reenabled.

## Test evidence - 2026-05-20

- Revalidated the Whale-to-PTD direct lore bridge with Whale
  `v014-ui-scout-disabled-after-repeat-crash` loaded.
- Confirmed Whale `whale ui` stayed disabled before the PTD pass: no retired
  `ui-currency-class begin class=TextBlock` scan marker appeared.
- PTD session `whale_v014` painted one hovered Piastre tooltip with
  `Every ship is a whale until sunrise.`, then stopped after the first paint:
  `display_paints=1`, `icon_paints=0`, `no_inventory_writes=true`, and
  `pool=direct-market-state`.
- Recorded the windowed-mode Alt+Tab stale-hover tooltip observation as UI focus
  behavior, not PTD item persistence.

## Test preparation - 2026-05-20

- Prepared `ptd_v058_helmet_only_blocked_no_effects` as the next PTD boundary
  pass: fresh restart, only Conquistador helmet if practical, no `ptd effects`,
  `ptd helm` as disabled-after-crash marker only, then hovered Piastre with
  `ptd piastre` expected to stay blocked.
- Updated Workbench command dropdown and Copy + Prepare Analysis wording so the
  next PTD pass is grouped separately from the already-confirmed v0.58 Whale
  connected-lore paint route.

## v0.58-connected-lore-state - 2026-05-20

- Added connected-mod direct lore state support for `CurrencyLoreMarketState.txt`.
- PTD now accepts `message=`, `directMessage=`, `loreMessage=`, or `currencyLoreMessage=` from the market state file and uses it as the display-only tooltip lore line while preserving the normal trigger gate and paint route.
- This is intended for Whale and Drowned Merchant integration: Whale can provide `Every ship is a whale until sunrise.` without PTD changing real currency, prices, saves, rewards, item data, or inventory.
- Preserved the v0.57.1 disabled helmet scout, v0.56.1 stop-after-first-paint tooltip watch, disabled slot badge painter, and no-inventory-write posture.
- Runtime-confirmed the Whale bridge: after `whale lore`, PTD used `pool=direct-market-state` and painted Piastre tooltip text with `Every ship is a whale until sunrise.`, ending at `display_paints=2`, `icon_paints=0`, and `no_inventory_writes=true`.

## v0.57.1-helmet-scout-disabled - 2026-05-20

- Disabled the v0.57 direct helmet identity property walk after the
  `ptd_helmet_identity_v057` test crashed Windrose immediately after
  `ptd helm` reached the live `R5PlayerEquipment` object.
- Kept `ptd helm` / `ptd helmet` as accepted commands, but they now log a
  `disabled-after-crash` marker instead of reading equipment fields.
- Runtime-confirmed the recovery command route: `ptd ping`, `ptd cockpit`,
  `ptd session ptd_v0571_helm_crash_recovery`, `ptd triggers`, and
  `ptd handoff` completed on the loaded v0.57.1 build.
- Preserved the proven v0.55 status/effect paint gate, v0.56.1
  stop-after-first-paint tooltip route, disabled slot badge painter, and no
  inventory/save mutation posture.
- Moved helmet-only trigger work back to static/UI evidence until a safer
  low-impact route is designed.

## v0.57-helmet-identity-scout - 2026-05-20

- Added `ptd helm` / `ptd helmet` as a read-only direct helmet identity scout.
- Kept the existing v0.55 status/effect paint gate in place; the new helmet
  identity result is `gated_for_paint=false` until an in-game test proves it is
  stable enough to promote.
- The scout samples the local player equipment object, a small list of likely
  head/equipment fields, and bounded equipment-array entries for the active
  Conquistador helmet item path and tags.
- Added `helmet-identity`, `helmet-identity-candidate`,
  `helmet-identity-array`, and `console-helmet` markers so Copy + Prepare
  Analysis can separate direct equipment evidence from status-effect UI
  evidence.
- Updated the next evidence route to `ptd session ptd_helmet_identity_v057`,
  `ptd helm`, `ptd triggers`, optional `ptd effects` comparison, and `ptd
  handoff`.
- Preserved the v0.56.1 stop-after-first-paint Piastre route, disabled slot
  badge painter, and no inventory/save mutation posture.

## v0.56.1-command-surface-cleanup - 2026-05-20

- Kept the existing console command handlers for compatibility with older
  Workbench sessions and notes, but reorganized `ptd help` and README command
  docs around the current low-impact smoke path.
- Promoted `ptd ping`, `ptd cockpit`, `ptd session`, `ptd triggers`,
  manual `ptd effects`, `ptd piastre`/`ptd guinea`, and `ptd handoff` as the
  normal current route.
- Demoted `ptd paint`, `ptd hunt`, `ptd equipment`, `ptd panel`, and
  `ptd classes` to lab-only/manual scout wording.
- Updated `ptd route`, cockpit next-step wording, and the Workbench dropdown so
  future tests start from the v0.56 stop-after-first-paint route instead of
  older history-first command lists.
- Runtime-confirmed the focused Piastre path after install: `paint_gate`
  allowed, `display_paints=1`, `icon_paints=0`, `no_inventory_writes=true`,
  and the treasure watch disarmed with `reason=painted` after one successful
  tooltip paint.

## v0.56-low-impact-tooltip-watch - 2026-05-20

- Changed `TREASURE_HUNT_STOP_AFTER_PAINT` to `true` by default so
  `ptd piastre`, `ptd guinea`, and `ptd hunt` disarm after the first successful
  tooltip paint.
- Kept long repeated treasure watches available only as deliberate lab behavior
  by setting `TREASURE_HUNT_STOP_AFTER_PAINT=false`.
- Updated console help, cockpit/goals/route wording, README, staged README, and
  manifest metadata so v0.56 is visible in the Workbench.
- Preserved the v0.55 Conquistador trigger gate, display-only tooltip path,
  disabled slot badge painter, and no inventory/save mutation safety posture.
- Kept `ptd effects` as manual test prep because the toolbelt performance pass
  showed it can visibly freeze the UI for about two seconds.

## Test support - 2026-05-20

- Added a gameplay-impact investigation route for the common Piastre-in-toolbelt
  case, keeping PTD tooltip-only and display-only before any new runtime change.
- Added a read-only CPU/memory capture helper in `scripts/Start-PTDPerfCapture.ps1`
  so player feel notes can be compared with process samples and PTD log markers.
- Recorded that toolbelt Piastre safety now includes responsiveness, CPU
  pressure, memory growth, and no toolbar/inventory mutation evidence.
- Runtime-confirmed the active Piastre/toolbelt watch with the Conquistador
  trigger allowed: `ptd piastre` completed 15/15 ticks with
  `target=3`, `roots=3`, `display_paints=3`, `icon_paints=0`, and
  `no_inventory_writes=true`.
- Recorded that the status-effect trigger is not a final single-item trigger:
  in this pass the gate did not open from the early two-piece setup and only
  became reliable after all five Conquistador pieces exposed the status rows.
- Recorded player-feel evidence that `ptd effects` froze the UI for about two
  seconds; future normal-use trigger work should avoid gameplay-time
  status/effects scans.
- Added the narrative backlog idea "The Conquistador's Curse": once the helm is
  worn, money talks through tooltip lore; a possible cure stays future-only
  until trigger detection and save safety are proven.
- Recorded the publication standard for PTD performance evidence: publish a
  cleaned player-facing summary with the mod, while raw sampler CSVs and full
  copied logs stay local-only unless sanitized for support.

## v0.55-trigger-gated-tooltip-paint - 2026-05-18

- Changed the Conquistador trigger from report-only evidence to the default
  tooltip paint gate with `TRIGGER_REQUIRE_FOR_PAINT=true`.
- F4/`ptd paint` now blocks before scanning or painting when the trigger has
  not been observed, logging `paint-gate blocked` and `blocked-trigger-gate`.
- `ptd piastre`, `ptd guinea`, and `ptd hunt` refuse to arm the treasure watch
  while the trigger is missing; after `ptd effects` observes the Conquistador
  status row, they use the same display-only paint path as v0.54.
- Cockpit/status/config/safe/triggers/handoff output now reports paint gate
  state alongside the trigger observation.
- Declared PTD bridge command access tiers so Workbench routing treats status
  commands as read-only and the gated display-paint commands as scout commands.
- Runtime-confirmed the allowed Guinea path on Dandinn:
  `ptd effects` observed the Conquistador status-row trigger, `ptd guinea`
  armed a 15-tick gated watch, and the hunt completed with `item=guinea`,
  `target=1`, `roots=1`, `display_paints=1`, and `icon_paints=0` on each tick.
- Preserved the safety posture: no save, inventory, item data, stack count,
  price, recipe, or slot badge mutation.

## v0.54-conquistador-trigger-registry - 2026-05-18

- Added a report-only trigger registry with Conquistador's Helmet as the active
  target and Ancient Peoples' Mask as catalog-only backlog evidence.
- Added `ptd triggers` plus bridge allowlist support for trigger reports.
- `ptd effects` now records whether the shallow Character Info status rows show
  the proven Conquistador/Bulwark signal and logs `trigger-observed` markers.
- Updated cockpit/status/config/safe/route/handoff output so the trigger signal
  is visible without repeating old helmet/no-helmet equipment tests.
- Demoted F8 / `ptd classes` in docs to deep diagnostic only after the v0.54
  Conquistador run proved the trigger/effects route without a class hunt.
- Added a long-inventory-screen troubleshooting note to the route/docs: mark
  long UI holds and record rapid day/night or weather catch-up as environment
  evidence, separate from PTD behavior.
- Kept tooltip paint ungated and display-only; no save, inventory, item data,
  stack count, price, or recipe mutation was added.

## v0.53-currency-lore-framework - 2026-05-18

- Added `CurrencyLoreTooltipFramework`, loading global settings from
  `Config/CurrencyLoreTooltip/settings.json` and active theme packs from
  `Config/CurrencyLoreTooltip/themes`.
- Added `drowned_merchant_default.json` as the built-in saltwater market theme
  and `harbor_ledger.json` as a practical community-theme example.
- Added support for message objects, active theme ids, theme priority, weighted
  random selection, per-message cooldowns/max uses, placeholders, market/timing
  conditions, and debug-only invalid-theme logging.
- Preserved the loose Drowned Merchant state-file/window provider and the
  legacy `CurrencyLoreTooltipMessages.json` fallback while keeping the tooltip
  paint display-only.
- Preserved the v0.51 safety decision: `ENABLE_ICON_COUNT_PAINT` remains
  disabled by default in both Lua and config after the Piastre badge-paint
  crash.

## v0.51-guarded-slot-count-paint - 2026-05-17

- Added guarded inventory slot badge painting for the user's observed case
  where the tooltip showed the illusion but the inventory slot badge kept the
  true count.
- The badge painter only runs after a live Piastre/Guinea tooltip target is
  found, prefers a slot badge with the same pre-paint tooltip number, paints at
  most one candidate, and logs/skips `reason=ambiguous` instead of guessing.
- `ptd cockpit` and scan results now report both `display_paints` and
  `icon_paints` so the next smoke test can prove tooltip plus slot badge.
- Updated config/docs for the new `slot_badge_piastre` route while preserving
  the no-save, no-inventory-write safety gate.
- First Piastre smoke test crashed immediately after `icon-count-paint armed`;
  `ENABLE_ICON_COUNT_PAINT` now defaults to `false` and the badge path is
  retired until a narrower v0.52 selector is designed.

## v0.50-currency-target-dossier - 2026-05-17

- Promoted the currency/Character Editor research into PTD without adding any
  save or inventory mutation.
- Added `ptd currency`, which prints the exact Piastre and Guinea `itemParams`,
  the `count` quantity field, observed player/ship inventory surfaces, economy
  recipe leads, and the display-only safety gate.
- Added `console-currency` markers and preserved them in `ptd handoff` so
  Workbench log analysis sees the strengthened currency context.
- Added PTD bridge allowlist support for `ptd currency`. The repaired
  Workbench dashboard now exposes `ptd currency` and
  `ptd session currency_dossier`, and its handoff profile tracks v0.50
  currency dossier markers.
- Fixed stale console help text that had drifted from `F4/F5/F6/F8` into bad
  numeric labels.
- Folded in the Agent Edit read-only collection result: Piastre and Guinea both
  enriched with `maxStackSize=9999`, making PTD's display target match researched
  item max-stack metadata.
- Runtime-confirmed the v0.50 Piastre path: `ptd piastre` painted all 15 watch
  ticks, ended with `item=piastre target=4 roots=4 display_paints=4`, preserved
  `console-currency`, and kept `icon_paints=0` with `no_inventory_writes=true`.
- Moved the no-console goals fallback to `F11` so `F12` stays reserved for
  Steam screenshots across the Workbench.

## v0.49-piastre-hunt-focus - 2026-05-17

- Added `ptd piastre`, a Piastre-only treasure watch that reuses the same
  guarded display-only paint path as `ptd hunt` but only counts Piastre tooltip
  roots.
- Added `ptd guinea` as a matching focused control path for the already-proven
  Guinea hover route.
- Added `ptd hunt piastre` / `ptd hunt guinea` argument support for the same
  focused watch behavior.
- Reset per-scan paint counters at the start of each tooltip scan so a missed
  focused hunt tick cannot inherit the previous tick's paint count.
- Added dashboard dropdown and bridge allowlist support for `ptd piastre`,
  `ptd guinea`, and `ptd session piastre_hunt`.
- Kept the v0.48 runtime proof intact: the general hunt passed on hovered
  Guinea with 15/15 display-only painted ticks and no inventory writes.

## v0.48-treasure-hunt-watch - 2026-05-16

- Added `ptd hunt`, a short safe treasure watch that repeats the proven guarded
  display-paint scan while the player hovers Piastre or Guinea.
- Added `ptd stop` to cancel the watch.
- Added dashboard dropdown and bridge allowlist support for `ptd hunt`,
  `ptd stop`, and the `ptd session treasure_hunt` smoke label.
- Added `treasure-hunt` status/log markers and cockpit/status lines for watch
  state, remaining ticks, successes, and last result.
- Kept inventory icon count painting disabled; the watch only reuses the
  v0.47-confirmed UI display text path.
- In-game smoke result: `ptd hunt` passed on a hovered Guinea with 15/15
  painted ticks, ending at `target=6`, `roots=6`, `display_paints=6`,
  `icon_paints=0`, and `no_inventory_writes=true`.

## v0.47-dashboard-command-surface - 2026-05-16

- Added `ptd paint`, `ptd equipment`, `ptd panel`, `ptd effects`,
  `ptd classes`, and `ptd session research_targets` to the dashboard dropdown
  so the research smoke route no longer depends on the custom command box.
- Extended the Workbench server PTD bridge allowlist and the in-game PTD bridge
  allowlist to accept the same bounded commands.
- Fixed the dashboard Clear Pending button so it clears the bridge profile for
  the selected command instead of the currently preferred/default profile.
- Updated `ptd help` and README bridge notes so the command list matches what
  the dashboard can actually send.
- In-game smoke result: `ptd paint` passed on a hovered Guinea inventory
  item/tooltip with `target=2`, `roots=2`, `display_paints=2`, and
  `icon-count-paint skipped reason=disabled`.

## v0.46-research-targets - 2026-05-16

- Ran a Workbench Asset Research Request for PTD tooltip, equipment, and status
  targets:
  `_analysis/WindroseAssetLibrary/requests/20260517-035004-Pirate_Treasure_Delusion_tooltip_equipment_status_research.md`.
- Promoted only the useful local conclusions into the mod: the main inventory
  tooltip is `WBP_Tooltip_Item_C`, with `txt_ItemName` and `txt_Amount`, and the
  currency UI path includes `WBP_Currency_Item_C`.
- Tightened F4 focus/paint filters around `WBP_Tooltip_Item`,
  `WBP_Currency_Item`, `txt_ItemName`, and `txt_Amount`.
- Added `ptd research` / `ptd targets` / `ptd evidence`, plus
  `console-research` markers, so the in-game console and dashboard bridge can
  show the static target map during a test run.
- Preserved the v0.45 dashboard bridge. v0.47 later promoted the bounded live
  UI action commands into that bridge after the dashboard command surface was
  tested in game.
- Hardened the Workbench side of the bridge so a pending dashboard command is
  not overwritten before PTD acknowledges it or the user clears it deliberately.

## v0.45-dashboard-bridge - 2026-05-16

- Added a file-backed dashboard command bridge for safe, durable communication
  from Windrose Mod Workbench to the loaded PTD runtime.
- PTD now watches `Scripts\dashboard-command.txt`, executes only allowlisted
  non-mutating console commands, and writes `Scripts\dashboard-command-ack.txt`
  with status plus captured output lines.
- Added `dashboard-bridge` log markers and cockpit/status bridge state.
- The default bridge rejects live UI action commands such as `paint`,
  `equipment`, `panel`, `effects`, and `classes`.

## v0.44-cockpit-safety-truth - 2026-05-16

- Fixed the `ptd cockpit` safety line so disabled string config values are
  interpreted as booleans before reporting effects probe posture.
- The cockpit now reports `effects_mode=shallow-safe` when row-field,
  buff-widget, and struct probes are all disabled, instead of the misleading
  `effects_deep_probes=true` wording seen in the v0.43 smoke test.
- Kept the v0.43 console cockpit workflow, shallow `ptd effects` path, and
  crash-prone deep effects probes disabled by default.

## v0.43-test-cockpit - 2026-05-16

- Added `ptd cockpit`, with `ptd now`, `ptd awesome`, and `ptd next` aliases.
- The cockpit command prints the loaded build, enabled UE4SS mods, safety
  posture, last captured evidence, companion-mod context, and the next best
  commands for the current in-game test.
- Added stable `console-cockpit` markers and made `ptd handoff` preserve them
  for Workbench log analysis.
- Updated `ptd route` and `ptd help` so the cockpit is the first normal testing
  surface after `ptd ping`.

## v0.42-effects-shallow-safe - 2026-05-16

- Disabled the default deep `ptd effects` status row-field scout, buff-widget
  scout, and `ST_CharacterBuff` struct probe after a crash dump showed the
  struct probe can crash Windrose on the Character Info status screen.
- Kept the shallow visible text scan and grouped `status-effect-row` output.
- Added explicit skip markers:
  - `status-row-field-scout skipped reason=disabled-after-crash`
  - `status-buff-widget-scout skipped reason=disabled-after-crash`
- Left the deeper probes config-gated for lab-only work.

## v0.41-console-enabler-compatible - 2026-05-16

- Moved the no-console goals fallback off `F10` so UE4SS console access stayed
  available.
- Reserved `F10` for UE4SS `ConsoleEnablerMod`, which uses `Tilde` and `F10`
  for the actual in-game console.

## v0.40-no-console-hotkey - 2026-05-16

- Added `F10` as a no-console fallback for `ptd goals`.
- F10 writes `console-status`, `console-goals`, and `console-goals-hotkey`
  markers to the log so testing can continue even when Windrose will not show an
  in-game console.
- Enabled next-launch console keys in the local Windrose input config and
  enabled the UE4SS debug console in `UE4SS-settings.ini`.

## v0.39-loaded-goals - 2026-05-16

- Made `ptd goals` read the live UE4SS enabled-mod list from `mods.txt` /
  `enabled.txt` when available.
- When known Workbench companion mods are enabled, `ptd goals` now includes their
  current testing goal:
  Every ship is a Whale, Boarding Completion Scout, and TradeNetworkScout.
- Kept the command read-only and log-only; it reports goals but does not change
  gameplay or mod state.

## v0.38-console-goals - 2026-05-16

- Added `ptd goals` / `ptd todo` / `ptd next` to print the current testing goals
  for the loaded Pirate Treasure Delusion build from inside the Windrose console.
- Added `console-goals` log markers so Workbench handoff captures not only what
  happened, but why the run exists.
- Updated `ptd route` and `ptd handoff` so goals are part of the normal evidence
  workflow before log analysis.

## v0.37-console-workflow - 2026-05-16

- Turned the `ptd` in-game console into a repeatable evidence workflow:
  - `ptd ping`
  - `ptd route`
  - `ptd session <short-test-name>`
  - `ptd mark <label>`
  - `ptd handoff`
  - `ptd safe`
- Added stable log markers for Workbench handoff:
  - `console-event`
  - `console-mark`
  - `console-route`
  - `console-handoff`
- Added command IDs and session labels so a copied log can reconstruct which
  command produced which result.
- Kept all console actions bounded to the existing F4-F8 scout paths.

## v0.36-console-interface - 2026-05-16

- Added the `ptd` in-game console command interface:
  - `ptd help`
  - `ptd status`
  - `ptd config`
  - `ptd paint`
  - `ptd equipment`
  - `ptd panel`
  - `ptd effects`
  - `ptd classes`
- Added `F9` as a status-summary hotkey for the UE4SS console/log.
- Added runtime state tracking for last scan/action, tooltip target matches,
  display paint count, equipment marker result, panel reports, effect reports,
  effect rows, file-log path, and console registration status.
- Kept all existing safety boundaries: no inventory mutation, no save mutation,
  no startup scan, and no icon-count painting by default.

## v0.35-source-stage-log-sync - 2026-05-16

- Normalized the active workspace copies so `source`, `stage`, and `files`
  carry the same `main.lua`, `config.txt`, and UE4SS `README.txt`.
- Updated the script startup version marker from the stale v0.31 marker to
  `v0.35-source-stage-log-sync`.
- Reworked file logging to use the existing cross-platform `script_dir()`
  helper and print a stable `file-log enabled` or `file-log failed` marker.
- Updated README, manifest, hashes, and install helper text so the current
  staged build is no longer mislabeled as v0.30/v0.31.

## v0.34-file-log-fix-v2 - 2026-05-16

- Fixed file logging to use script directory instead of `GetGameDirectory()`.
  - `GetGameDirectory()` function doesn't exist in current UE4SS version.
  - Now uses `debug.getinfo(1).source` to get script path.
  - Falls back to current directory if script path unavailable.

## v0.33-crash-fix - 2026-05-16

- Fixed crash during F7 struct probe deep property checks.
  - Wrapped `describe_value` calls in pcall to prevent game crash when userdata objects don't support certain method calls.
  - Crash occurred when probing drowning status effect in v0.31.
  - Deep property checks now safely skip values that cannot be described.

## v0.32-file-log-fix - 2026-05-16

- Fixed file logging to use game directory (`GetGameDirectory()`) instead of Scripts folder.
  - UE4SS sandbox may not allow writing to Scripts directory.
  - Added error logging when log file fails to open.
  - Log file will now be created in the game root directory as `PirateTreasureDelusion.log`.

## v0.31-struct-field-probe - 2026-05-16

- Added `ST_CharacterBuff` struct field probing to F7 status buff widget scout.
  - Uses `ForEachProperty` on the struct definition to list all reflected fields.
  - Reads each field from both the widget and the struct reference.
  - Probes 30+ deep property names (BuffName, GameplayEffectClass, SourceEquipment, etc.).
  - Also attempts `ForEachProperty` on the `Data` value itself for nested struct access.
- Fixed `find_status_row_widget` — was using exact fullname match which always failed.
  Now matches by instance ID substring, so status row field scout can find its parent widget.
- Added per-mod file logging (`PirateTreasureDelusion.log`) with timestamps.
  Controlled by `ENABLE_FILE_LOG=true` in config.txt.
- Goal: discover the GameplayEffect class name behind each active buff, which is the
  identifier needed for head-slot equipment trigger → max-stack Piastre/Guinea display.

## v0.30-status-row-field-scout - 2026-05-16

- Kept F4/F5/F6/F8 behavior unchanged from v0.29.
- Kept F7 as the Character Info status/effects button.
- Added a bounded `status row field scout` pass after `status-effect-row`
  grouping.
- New read-only markers:
  - `status-row-object`
  - `status-row-field`
  - `status-row-field-prop`
- The new pass only inspects grouped visible rows and only checks configured
  field names such as `StatusEffect`, `StatusEffectData`, `DataAsset`,
  `RowName`, `Row`, and `ID`.
- Goal: discover the internal status/set-bonus identifier behind the visible
  Conquistador 2-piece row without broad class/function hunting.

## v0.29-status-effect-row-scout - 2026-05-16

- Kept F4/F5/F6/F8 behavior unchanged from v0.28.
- Kept F7 as the Character Info status/effects button.
- Added `status-effect-row` output that groups name, description, count, and
  duration text by the same parent `WBP_CharacterBuff_C` or
  `WBP_CharacterBuffDescription_C` instance.
- Rethought Conquistador armor evidence around Windrose's tiered set bonuses:
  2-piece Conquistador gives 15% damage resistance, while 4-piece grants
  Bulwark. v29 should compare label and description together instead of trusting
  a loose `Bulwark` text hit.

## v0.28-status-buff-widget-scout - 2026-05-16

- Kept F4/F5/F6 behavior unchanged from v0.27.
- Kept F7 as the Character Info status/effects button.
- Added a second F7 pass that focuses on live `WBP_CharacterBuff_C` and
  `WBP_CharacterBuffDescription_C` objects.
- New read-only markers:
  `status-buff-widget-scout`, `status-buff-widget`,
  `status-buff-widget-value`, `status-buff-widget-prop`, and
  `status-buff-widget-class`.
- Goal: identify hidden data/source/icon/equipment/set-bonus fields behind
  visible effects such as Hunger, Conquistador, and Bulwark.

## v0.27-status-effects-ui-scout - 2026-05-15

- Kept F4 tooltip painting, F5 marker-only equipment check, and F6 equipment index window scout unchanged.
- Added a bounded `F7` Character Info effects/stat UI scout for visible status text such as `Hunger`, `Conquistador`, and `Bulwark`.
- Moved the broad equipment/status class-function hunt from `F7` to `F8`.
- Added `status/effects ui scout`, `status-effect-ui-text`, and `status-effect-ui-class` log markers for Workbench handoff analysis.

## v0.26-f6-equipment-index-window - 2026-05-15

- Used the v0.25 `class_total=56` result with the inventory screenshot to infer likely slot order.
- Kept F5 marker-only and F4 tooltip painting unchanged.
- Kept F6 away from widget text reads and nested candidate probing.
- Added `EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW=37-50` so F6 prints the likely transition from backpack slots into armor/accessory/ammo slots, with `index_window` shown in each global widget line.

## v0.25-f6-head-tail-widget-sample - 2026-05-15

- Used the Steam screenshot to reinterpret the v0.23/v0.24 widget order.
- Kept F5 marker-only and F4 tooltip painting unchanged.
- Kept F6 away from widget text reads and nested candidate probing.
- Changed F6 global widget output to sample the head and tail of each class and print `class_index` / `class_total`, because the first default slots appear to be left-side action/backpack slots while armor/accessory/ammo slots sit farther right.

## v0.24-f6-per-class-widget-sample - 2026-05-15

- Kept F5 marker-only and F4 tooltip painting unchanged.
- Kept F6 away from widget text reads and nested candidate probing.
- Changed F6 global slot-widget sampling to cap per class, so `WBP_InventorySlot_Default_C` cannot consume the whole sample budget before `WBP_InventorySlot_Base_C`, `WBP_VirtualSlot_C`, and `WBP_Inventory_Item_C` are represented.

## v0.23-f6-global-slot-sample - 2026-05-15

- Kept F5 marker-only and F4 tooltip painting unchanged.
- Kept F6 away from widget text reads and nested candidate probing.
- Added a capped `equipment-widget-global` sample to F6 so we can see live custom slot widget names/paths even when they are not nested under `WBP_PlayerEquipment_Panel_C`.
- Updated F6 class count output to separate panel matches from global sample reports.

## v0.22-f6-safe-panel-counts - 2026-05-15

- Reworked F6 after v0.21 froze/crashed during the equipment panel widget-tree scan.
- F6 now reports equipment panel presence and custom slot/widget class counts only.
- F6 no longer reads widget text values.
- F6 no longer runs `head-trigger-candidate` recursion on panels or widgets.
- Kept F5 marker-only and F4 tooltip painting unchanged.

## v0.21-f5-marker-only-f6-widget-scout - 2026-05-15

- Replaced F5's deep equipment scout with a marker-only check after v0.20 froze again.
- F5 now prints controller, pawn, equipment, and array summary markers only.
- Removed F5 nested `focused-value` / `equipment-value` probing.
- Kept F6 as the custom equipment panel/widget scout.
- Kept F4 Piastre/Guinea tooltip painting unchanged.

## v0.20-freeze-safe-head-trigger-candidate - 2026-05-15

- Hotfixed the v0.20 F5 freeze.
- Stopped F5 from recursively walking the full `EquipmentSlotsView` array for head-trigger candidates.
- Reduced F5 equipment array samples from 18 entries to 4 entries.
- Kept the F6 custom widget scout and F4 tooltip painter intact.

## v0.20-head-trigger-candidate-scout - 2026-05-15

- Kept the working F4 Piastre/Guinea tooltip painter unchanged.
- Added small `head-trigger-candidate` lines to F5/F6 so one chosen head item can be compared before and after equipping.
- Added FModel-guided custom UI slot classes to F6, including `WBP_InventorySlot_Default_C`, `WBP_InventorySlot_Base_C`, `WBP_VirtualSlot_C`, and `WBP_Inventory_Item_C`.
- Removed the noisy v0.19 per-widget deep head/equipment probing from F6.
- Stopped the old broad UI/view-model scan from running after the F6 equipment panel scan.

## v0.19-equipment-panel-widget-tree-scout - 2026-05-15

- Kept the working F4 Piastre/Guinea tooltip painter.
- Kept F5 focused on local player equipment and head-slot fields.
- Reworked F6 to find live `WBP_PlayerEquipment_Panel_C` panels and scan child widgets whose full paths live under those equipment panel instances.
- Added F6 output for equipment panel widget names, classes, paths, and readable text values.
- Kept the broader equipment/status class and function hunt on F7.

## v0.18-split-equipment-ui-scout - 2026-05-15

- Kept the working F4 Piastre/Guinea tooltip painter.
- Split the v0.17 equipment research into two cleaner tests.
- Kept F5 focused on local player equipment and head-slot fields.
- Added F6 as a separate inventory/equipment UI view-model scout to run while the equipment screen is open.
- Moved the broader equipment/status class and function hunt to F7.

## v0.17-head-equipment-ui-scout - 2026-05-15

- Kept the working F4 Piastre/Guinea tooltip painter.
- Treated "eyepatch" as a future concept, not a shipped Windrose asset name.
- Reworked F5 to deep-inspect real head equipment fields such as HeadSlot, HeadItem, Hat, Helmet, Mask, Item, and ItemDef.
- Added read-only scanning for equipment UI/view-model classes found in FModel, including BP_InventoryEquipmentManager_SC, WBP_PlayerEquipment_Panel, BP_HFSM_InventoryAndEquipment, R5DefaultInventoryVM, and long-effect panels.
- Reduced generic EquipmentSlotsView sampling from 90 entries to 18 entries.

## v0.16-focused-equipment-slot-scout - 2026-05-15

- Kept the working F4 Piastre/Guinea tooltip painter.
- Reworked F5 into a focused R5PlayerEquipment scout.
- Added read-only sampling for EquipmentItems and EquipmentSlotsView so the next log can show the head-slot/eyepatch path.
- Removed the broad AbilitySystem/status scan from the default F5 flow.

## v0.15-eyepatch-equipment-scout - 2026-05-15

- Moved active source into the standard `mods/PirateTreasureDelusion/source/ue4ss` layout.
- Kept the stable F4 Piastre/Guinea tooltip painter.
- Retargeted F5 from rum/status scouting to equipment/head-slot/status scouting.
- Retargeted F6 to equipment, head slot, eyepatch, status/effect, ability, tag, and gameplay class/function names.
- Kept inventory icon count painting disabled by default.

## v0.14-rum-status-scout - 2026-05-14

- Added read-only rum/status scouting hotkeys while exploring a temporary consumable-triggered delusion idea.

## v0.13-tooltip-stable-icon-disabled - 2026-05-14

- Disabled inventory icon count painting after v0.12 touched unrelated item counts and crashed.
- Kept the proven tooltip amount painter.
