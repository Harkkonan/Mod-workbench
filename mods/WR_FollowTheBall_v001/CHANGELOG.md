# Follow the Ball Changelog

## Unreleased

- Removed the `K2_SetActorLocation(..., nil, ...)` movement fallback from source and stage after Brian's 2026-05-23 community UE4SS best-practices note identified it as a Windrose crash risk.

## v002-merged-magnet-cockpit-lab - 2026-05-22

- Merged the Magnetic Loot Radius runtime cockpit into Follow the Ball under `ball magnet-*` commands.
- Added explicit Workbench-friendly magnet commands for status/report/test ladder/apply/mark flows while keeping magnet writes and reports off at startup.
- Kept Follow the Ball hotkeys focused on visual-target pulling; the merged magnet lane has no hotkeys so desktop confirmation and session labels stay clear.
- Updated source and staged UE4SS files so `WR_FollowTheBall` now carries the `MagnetRadius` report/apply ladder, class-default scan, guarded ability hook retries, and handoff markers.
- Recorded Brian's 2026-05-22 autotarget idea as a proposed future investigation lane: help choose fun safe visual targets after the manual explicit-target proof, without arming movement automatically or touching inventory/save state.

## v001-goathorn-visual-target-lab - 2026-05-17

- Added research-backed goat horn item hints: `SM_Loot_T02_GoatHorn_01`, `DA_DID_Resource_GoatHorn_T02`, and goat-horn icon paths.
- Added `TARGET_MODE=actor` for visual target actors, starting with Galen/GalenSkelton, JohnDoe guesses, and boar actor classes.
- Added `ball targets` / `target-report` to report visual target candidates before arming.
- Added `REQUIRE_EXPLICIT_TARGET=true` so `ball targets` only previews matches and `F8`/`ball target` must choose a target before arming can pull the goat horn.
- Updated project-rules compliance: `F7` is the kill switch, `F12` is reserved for Steam screenshots, and README/manifest bridge docs now list mobile-safe and desktop-only commands.
- Kept actor fallbacks disabled by default and preserved marker/player target modes for controlled tests.

## v001-marker-target-lab - 2026-05-17

- Created the first UE4SS Lua lab build.
- Added manual marker target setting with `F8` and `ball target`.
- Added armed pull loop with `F9`/`ball arm` and `F7`/`ball disarm` kill switch.
- Added bounded candidate reporting and class hunting for dropped-item actor discovery.
- Added file logging, console command support, dashboard bridge support, README, manifest, and pending test session notes.
