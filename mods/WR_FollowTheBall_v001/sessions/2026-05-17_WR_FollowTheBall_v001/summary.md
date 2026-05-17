# Follow the Ball v001 Session

Date: 2026-05-17

## Goal

Create a safe UE4SS Lua build that can pull a player-dropped goat horn toward a visual actor target and capture enough log evidence to prove the real runtime item class.

## Build

- Mod folder: `mods/WR_FollowTheBall_v001`
- Workbench build: `v001-goathorn-visual-target-lab`
- Runtime folder: `WR_FollowTheBall`
- Console command: `ball`
- Type: `ue4ss-lua`
- Release channel: `lab`
- Confidence: `candidate`

## Expected Evidence

- `[WR_FollowTheBall] v001-goathorn-visual-target-lab loaded`
- `console-interface registered command=ball`
- `dashboard-bridge watching`
- `safe-mode applied explicit_target=true actor_fallback=false visual_target_fallback=false capped_scans=true`
- `visual-target` and report-only `visual-target-selected selected=false` after `ball targets`
- `target-set` after `F8` or `ball target`
- `ARMED blocked reason=target-not-chosen` if arming is tried before choosing a target
- `candidate-report begin` and `candidate-report end` after `F10` or `ball report`
- `candidate class=...` if a dropped item or pickup actor is found
- `ARMED` after `F9` or `ball arm`
- `pull-tick ... moved=...` while armed
- `DISARMED` after `F7` or `ball disarm`
- `console-handoff focus=follow_the_ball ...` after `ball handoff`

## Research Findings

- Goat horn visual mesh: `/Game/TMP/ResourcesTEMP/Loot/SM_Loot_T02_GoatHorn_01`
- Goat horn item data: `/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_GoatHorn_T02`
- Galen target actor: `BP_NPC_GalenSkelton_C`
- Boar target actors: `BP_Mob_Boar_C`, `BP_Mob_Boar_Mega_C`
- JohnDoe actor class remains unproven; only bark/audio assets were found in exports.

## Result

Prepared and pending in-game test.
