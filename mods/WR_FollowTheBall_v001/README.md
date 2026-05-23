# Follow the Ball

Windrose UE4SS Lua lab mod.

Current workbench build: `v002-merged-magnet-cockpit-lab`

## Purpose

Pulls dropped-item or pickup-looking runtime actors toward a target point and now also carries the former Magnetic Loot Radius test cockpit. The current research pass is aimed at a player-dropped goat horn, while the merged magnet lane tests the native `GA_Loot_AutoPickup` / `R5Ability_Loot_AutoPickup` `MagnetRadius` route from the same runtime folder.

The default target mode is now a visual actor target: nearby Doctor Galen/GalenSkelton, JohnDoe if that actor is loaded, or boar actors. The mod scans likely dropped item and pickup actor classes, filters by goat-horn/drop/loot names, and nudges matching actors toward the selected visual target while armed. It will not pull anything until a target is explicitly chosen with `F8` or `ball target`.

This is a runtime candidate because the exact Windrose dropped-item actor class and the merged magnet-radius write path both still need in-game proof after the merge.

## Install Target

- Type: `ue4ss-lua`
- Runtime folder: `WR_FollowTheBall`
- Target: `R5/Binaries/Win64/ue4ss/Mods/WR_FollowTheBall`
- First test target: host/listen-host or solo local test
- Public release state: lab, candidate

## Controls

- `F8`: choose or refresh the attraction target. In `actor` mode this selects the nearest matching Galen, JohnDoe, or boar-looking visual actor. Marker: `target-set`.
- `F9`: arm or disarm the pull loop. If no target was chosen first, arming is blocked with `target-not-chosen`. Gameplay change after a target is chosen: candidate dropped-item actors may move. Markers: `ARMED`, `DISARMED`, `pull-tick`.
- `F10`: report pickup/drop-looking actor candidates without moving them. Search target: configured `SCAN_CLASSES`, item/drop/loot name filters. Markers: `candidate-report`, `candidate`.
- `F11`: search loaded classes/functions for drop, pickup, item, loot, collect, resource, and currency leads. Marker: `class-hunt`.
- `F7`: kill switch. Disarms the pull loop immediately. Marker: `DISARMED reason=kill-switch`.
- `F12`: intentionally unused and reserved for Steam screenshots by the Workbench project rules.
- Magnet-radius tests have no hotkeys in the merged build. Use explicit `ball magnet-*` console or dashboard commands so the Workbench can confirm and label each test step.

Console/dashboard bridge commands:

- Prefix: `ball`
- Dashboard profile: `followtheball`
- Command file: `Scripts/dashboard-command.txt`
- Ack file: `Scripts/dashboard-command-ack.txt`
- Ack marker: `BALL-DASHBOARD-ACK v1`
- Command IDs: dashboard-generated IDs are written to the ack file and `console-event` log lines.
- Mobile-safe subset: `ball help`, `ball ping`, `ball cockpit`, `ball goals`, `ball route`, `ball status`, `ball config`, `ball safe`, `ball target`, `ball targets`, `ball report`, `ball magnet-status`, `ball magnet-cockpit`, `ball magnet-config`, `ball magnet-safe`, `ball magnet-report`, `ball magnet-tests`, `ball magnet-session`, `ball magnet-mark`, `ball magnet-handoff`, `ball handoff`, `ball session`, `ball mark`.
- Desktop-only commands: `ball arm`, `ball disarm`, `ball pull`, `ball hunt`, `ball mode`, `ball magnet-apply`, `ball magnet-next`, `ball magnet-prev`, `ball magnet-previous`, `ball magnet-profile`, `ball magnet-test`, `ball magnet-step`, `ball magnet-control`, `ball magnet-set`, `ball magnet-radius`, `ball magnet-disable`, `ball magnet-enable`, `ball magnet-interaction`.
- Full allowlist: `help`, `ping`, `cockpit`, `now`, `next`, `goals`, `goal`, `todo`, `route`, `plan`, `session`, `mark`, `handoff`, `status`, `config`, `safe`, `safety`, `target`, `set-target`, `targets`, `target-report`, `visual-targets`, `f8`, `arm`, `f9`, `disarm`, `stop`, `kill`, `f7`, `report`, `scan`, `f10`, `pull`, `tick`, `hunt`, `classes`, `f11`, `mode`, `magnet-help`, `magnet-status`, `magnet-cockpit`, `magnet-config`, `magnet-safe`, `magnet-handoff`, `magnet-report`, `magnet-scan`, `magnet-tests`, `magnet-testplan`, `magnet-plan`, `magnet-session`, `magnet-mark`, `magnet-note`, `magnet-apply`, `magnet-next`, `magnet-prev`, `magnet-previous`, `magnet-profile`, `magnet-test`, `magnet-step`, `magnet-control`, `magnet-disable`, `magnet-enable`, `magnet-set`, `magnet-radius`, `magnet-interaction`.

Command risk:

- `ball cockpit`, `ball status`, `ball config`, `ball safe`, `ball route`, `ball handoff`: read/log only.
- `ball targets`: read-only visual target preview.
- `ball target`: chooses the target in mod state but does not move items.
- `ball report`: read-only candidate report.
- `ball magnet-status`, `ball magnet-report`, `ball magnet-tests`, `ball magnet-session`, `ball magnet-mark`, `ball magnet-handoff`: merged magnet-radius status, report, ladder, and evidence-marker commands. They do not move loot or write game values.
- `ball arm` and `ball pull`: gameplay-changing movement commands; desktop-only.
- `ball disarm`: stops movement; desktop-only because it controls a mutating runtime feature.
- `ball hunt`: broad class/function discovery; desktop-only lab diagnostic.
- `ball mode`: changes targeting mode in runtime config; desktop-only.
- `ball magnet-apply`, `ball magnet-next`, `ball magnet-prev`, `ball magnet-profile`, `ball magnet-test`, `ball magnet-set`, `ball magnet-radius`, `ball magnet-disable`, `ball magnet-enable`, `ball magnet-interaction`: runtime magnet controls. These can write in-memory pickup-radius or interaction-distance values and must stay desktop-confirmed lab commands.

## Settings

Edit `stage/ue4ss/WR_FollowTheBall/Scripts/config.txt` before install if needed.

- `TARGET_MODE=actor`: pull toward the explicitly chosen matching visual target actor. Change to `marker` for a static `F8` marker, or `player` to pull toward the current player location every tick.
- `SAFE_MODE=true`: enforces conservative project-rule defaults: explicit target required, actor fallbacks off, visual target fallback off, and lower scan/report caps.
- `REQUIRE_EXPLICIT_TARGET=true`: blocks `F9`/`ball arm` until `F8` or `ball target` has chosen a target.
- `VISUAL_TARGET_CLASSES=...`: starts with `BP_NPC_GalenSkelton_C`, JohnDoe actor guesses, boar actor classes, and broad NPC/AI base-class leads.
- `VISUAL_TARGET_PATTERNS=...`: starts with Galen/GalenSkelton, JohnDoe, and boar patterns.
- `ENABLE_ACTOR_FALLBACK=false`: avoids scanning all loaded actors by default. Turn on only for a controlled class-discovery test.
- `PULL_RADIUS=2500`: only candidates inside this radius move.
- `PULL_INTERVAL_MS=250`: pull cadence while armed.
- `MAX_ACTORS_PER_TICK=180`: cap for repeated scan work.
- `SCAN_CLASSES=...`: add the real Windrose dropped-item class after `F10` or `F11` proves it.
- `MAGNET_RADIUS=800`: merged pickup-radius test value from the old Magnetic Loot Radius route.
- `MAGNET_TEST_RADII=400,600,800,1200,1600,2000`: Workbench-friendly test ladder.
- `MAGNET_APPLY_ON_STARTUP=false` and `MAGNET_STARTUP_REPORT_IN_SAFE_MODE=false`: no automatic magnet write or startup scan in the merged build; use explicit Workbench commands after world load.
- `MAGNET_ENABLE_STATIC_ABILITY_LOOKUP=false`: keeps the retired static lookup route disabled by default.

## Test Flow

1. Install through the Workbench or copy `stage/ue4ss/WR_FollowTheBall` into the UE4SS `Mods` folder.
2. Start Windrose fresh and confirm the log contains `[WR_FollowTheBall] v002-merged-magnet-cockpit-lab loaded`.
3. Run `ball cockpit`, `ball magnet-status`, and `ball magnet-report` after world load. Look for `magnet-pass-summary` and `magnet_readable`.
4. Run `ball magnet-tests`, then desktop-confirm `ball magnet-apply`, `ball magnet-next`, or `ball magnet-test 1200`. After each visible pickup attempt, use `ball magnet-mark <label>`.
5. Stand near Doctor Galen or a boar and run `ball targets`. Look for `visual-target` lines. This is only a preview.
6. Press `F8` or queue `ball target`. Look for `target-set`; this is the required choice step.
7. Drop one goat horn near the player.
8. Press `F10` or queue `ball report`. Look for `candidate` lines and distances.
9. Press `F9` or queue `ball arm`. Watch whether the goat horn moves toward the chosen visual target.
10. Press `F7` or queue `ball disarm`; if a magnet write was applied, queue `ball magnet-disable`.
11. Queue `ball handoff`, then use Workbench `Copy + Prepare Analysis`.

Current evidence gate:

- Pass the first merged gate by proving the v002 load marker, dashboard ack, `ball magnet-report`, `magnet-pass-summary`, and `ball magnet-tests` without startup writes.
- Then test one explicit magnet write with `ball magnet-apply` or `ball magnet-next` and record visible pickup behavior with `ball magnet-mark`.
- After the magnet report/apply lane is labeled, prove `ball targets`, `ball target`, `target-set`, `ball report`, and `target-not-chosen` or `ARMED` markers behave as expected.
- Keep movement blocked until an explicit target is chosen.
- Keep actor fallback disabled by default. Do not broaden candidate scans until the real dropped-item actor class is proven.

## Autotarget Investigation Path

Evidence label: `project-contributor-input`, 2026-05-22. Role: project owner. Scope: design intent for this lab mod, not proof of runtime behavior. Permission note: recorded as durable project direction. Brian asked to consider autotarget functionality to improve the loot-to-target investigation path, with the mod staying playful and fun.

This is a proposed next lane, not implemented behavior in the current build. After the explicit-target test proves the manual target route, consider an autotarget helper that ranks safe visual targets and can choose one for the player before arming. Autotarget should make the "make the loot chase the chosen thing" loop easier to play with, but it should not arm movement by itself and should not grant, duplicate, collect, or edit loot.

Safe first shape:

- `ball targets` remains the read-only preview and ranking surface.
- A future autotarget pass should only choose from the same bounded visual target allowlist until runtime proof expands it.
- Arming should stay a separate local action through `F9` or `ball arm`.
- Safe mode should keep autotarget conservative: no broad actor fallback, no all-actor movement, no startup movement, and no Mobile/LAN mutation.
- Useful test evidence should record the ranked target, chosen target, dropped-item candidate, `pull-tick moved=`, and whether the result was actually fun to watch.

## Safety

- Startup movement is off.
- Startup magnet writes are off.
- Startup magnet reports are off by default in the merged build; the Workbench should trigger reports after world load.
- The pull loop only runs after `F8`/`ball target` chooses a target and `F9`/`ball arm` arms the mod.
- `F7` and `ball disarm` stop the loop.
- `ball magnet-disable` stops further magnet writes for the loaded run.
- `F12` is not bound by this mod.
- Actor fallback is off by default because broad actor movement can touch the wrong object.
- Movement uses guarded actor-location calls and avoids the known Windrose UE4SS `K2_SetActorLocation(..., nil, ...)` crash path.
- The mod does not edit saves, inventory contents, currency amounts, quests, or loot tables.
- The magnet lane writes only in-memory runtime pickup ability values after explicit desktop-confirmed commands; it is not a permanent cooked asset or save edit.
- This should stay lab-only until a gameplay test proves the real dropped-item class, movement method, and uninstall path.

Crash protection:

- Startup mutation: off.
- Safe mode default: on; it forces explicit target selection, disables actor fallbacks, and caps scan/report work.
- Loops/timers: off until manual `F9` or `ball arm`.
- Risky broad actor fallback: off by default.
- Kill switch: `F7` or `ball disarm`.
- Scan caps: `MAX_OBJECTS_PER_CLASS`, `MAX_ACTORS_PER_TICK`, `MAX_REPORT_LINES`, `MAX_CLASSES_PER_HUNT`, `MAX_HUNT_RESULTS`.
- Protected calls: object reads and movement calls use guarded Lua calls.
- Expected markers: `visual-target-report begin`, `target-set`, `ARMED`, `target-not-chosen`, `pull-tick`, `DISARMED`, `class-hunt`, `magnet-cockpit ready`, `magnet-pass-summary`, `magnet-test-step`, `magnet-test-mark`.

## Uninstall

Remove `WR_FollowTheBall` from the UE4SS `Mods` folder and remove or disable `WR_FollowTheBall : 1` from `mods.txt`. Do not also enable the old standalone `WR_MagneticLootRadius` folder during merged tests.
