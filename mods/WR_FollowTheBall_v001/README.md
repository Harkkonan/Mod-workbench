# Follow the Ball

Windrose UE4SS Lua lab mod.

Current workbench build: `v001-goathorn-visual-target-lab`

## Purpose

Pulls dropped-item or pickup-looking runtime actors toward a target point. The current research pass is aimed at a player-dropped goat horn, using the in-game loot mesh and item data hints found in the exported assets.

The default target mode is now a visual actor target: nearby Doctor Galen/GalenSkelton, JohnDoe if that actor is loaded, or boar actors. The mod scans likely dropped item and pickup actor classes, filters by goat-horn/drop/loot names, and nudges matching actors toward the selected visual target while armed. It will not pull anything until a target is explicitly chosen with `F8` or `ball target`.

This is a runtime candidate because the exact Windrose dropped-item actor class still needs in-game proof.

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

Console/dashboard bridge commands:

- Prefix: `ball`
- Dashboard profile: `followtheball`
- Command file: `Scripts/dashboard-command.txt`
- Ack file: `Scripts/dashboard-command-ack.txt`
- Ack marker: `BALL-DASHBOARD-ACK v1`
- Command IDs: dashboard-generated IDs are written to the ack file and `console-event` log lines.
- Mobile-safe subset: `ball help`, `ball ping`, `ball cockpit`, `ball goals`, `ball route`, `ball status`, `ball config`, `ball safe`, `ball target`, `ball targets`, `ball report`, `ball handoff`, `ball session`, `ball mark`.
- Desktop-only commands: `ball arm`, `ball disarm`, `ball pull`, `ball hunt`, `ball mode`.
- Full allowlist: `help`, `ping`, `cockpit`, `now`, `next`, `goals`, `goal`, `todo`, `route`, `plan`, `session`, `mark`, `handoff`, `status`, `config`, `safe`, `safety`, `target`, `set-target`, `targets`, `target-report`, `visual-targets`, `f8`, `arm`, `f9`, `disarm`, `stop`, `kill`, `f7`, `report`, `scan`, `f10`, `pull`, `tick`, `hunt`, `classes`, `f11`, `mode`.

Command risk:

- `ball cockpit`, `ball status`, `ball config`, `ball safe`, `ball route`, `ball handoff`: read/log only.
- `ball targets`: read-only visual target preview.
- `ball target`: chooses the target in mod state but does not move items.
- `ball report`: read-only candidate report.
- `ball arm` and `ball pull`: gameplay-changing movement commands; desktop-only.
- `ball disarm`: stops movement; desktop-only because it controls a mutating runtime feature.
- `ball hunt`: broad class/function discovery; desktop-only lab diagnostic.
- `ball mode`: changes targeting mode in runtime config; desktop-only.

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

## Test Flow

1. Install through the Workbench or copy `stage/ue4ss/WR_FollowTheBall` into the UE4SS `Mods` folder.
2. Start Windrose fresh and confirm the log contains `[WR_FollowTheBall] v001-goathorn-visual-target-lab loaded`.
3. Stand near Doctor Galen or a boar and run `ball targets`. Look for `visual-target` lines. This is only a preview.
4. Press `F8` or queue `ball target`. Look for `target-set`; this is the required choice step.
5. Drop one goat horn near the player.
6. Press `F10` or queue `ball report`. Look for `candidate` lines and distances.
7. Press `F9` or queue `ball arm`. Watch whether the goat horn moves toward the chosen visual target.
8. Press `F7` or queue `ball disarm`.
9. Queue `ball handoff`, then use Workbench `Copy + Prepare Analysis`.

Current evidence gate:

- Do not change code before the first explicit-target gameplay test.
- Pass the first gate by proving `ball targets`, `ball target`, `target-set`, `ball report`, and `target-not-chosen` or `ARMED` markers behave as expected.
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
- The pull loop only runs after `F8`/`ball target` chooses a target and `F9`/`ball arm` arms the mod.
- `F7` and `ball disarm` stop the loop.
- `F12` is not bound by this mod.
- Actor fallback is off by default because broad actor movement can touch the wrong object.
- The mod does not edit saves, inventory contents, currency amounts, quests, or loot tables.
- This should stay lab-only until a gameplay test proves the real dropped-item class, movement method, and uninstall path.

Crash protection:

- Startup mutation: off.
- Safe mode default: on; it forces explicit target selection, disables actor fallbacks, and caps scan/report work.
- Loops/timers: off until manual `F9` or `ball arm`.
- Risky broad actor fallback: off by default.
- Kill switch: `F7` or `ball disarm`.
- Scan caps: `MAX_OBJECTS_PER_CLASS`, `MAX_ACTORS_PER_TICK`, `MAX_REPORT_LINES`, `MAX_CLASSES_PER_HUNT`, `MAX_HUNT_RESULTS`.
- Protected calls: object reads and movement calls use guarded Lua calls.
- Expected markers: `visual-target-report begin`, `target-set`, `ARMED`, `target-not-chosen`, `pull-tick`, `DISARMED`, `class-hunt`.

## Uninstall

Remove `WR_FollowTheBall` from the UE4SS `Mods` folder and remove or disable `WR_FollowTheBall : 1` from `mods.txt`.
