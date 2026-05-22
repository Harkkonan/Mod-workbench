# Changelog

## 0.1.3 - 2026-05-22

- Marked the standalone Magnetic Loot Radius folder as historical evidence after merging its cockpit into `WR_FollowTheBall_v001` under `ball magnet-*` commands.
- Kept the old staged source intact for comparison, but the active Workbench test route is now the merged Follow the Ball v002 build.

## 0.1.2 - 2026-05-17

- Added the `v003-test-cockpit` in-session radius ladder.
- Added `F9` / `magloot next`, `magloot prev`, `magloot profile`, and `magloot test <radius>` so several radius values can be tested without restarting Windrose.
- Added `magloot session` and `magloot mark` log markers for cleaner evidence review.
- Added delayed ability-hook registration retries after the first live v002 log showed startup hook registration could fail.
- Updated the dashboard bridge allowlist, mobile-safe commands, and log handoff patterns for the new test commands.

## 0.1.1 - 2026-05-17

- Added class default object scanning for `Default__GA_Loot_AutoPickup_C`.
- Hardened ability hook registration with the two-argument UE4SS hook form and short-path fallback.
- Added safe first-boot behavior: startup passes report only, `F8`/`magloot apply` performs the write, and `F7`/`magloot disable` is the kill switch.
- Added a Workbench dashboard bridge profile and handoff markers for `magloot`.

## 0.1.0 - 2026-05-17

- Added first runtime candidate for player auto-pickup radius.
- Targets `GA_Loot_AutoPickup` / `R5Ability_Loot_AutoPickup` `MagnetRadius`.
- Defaults to `800`, matching the confirmed 2x pickup-range research signal.
- Added console, dashboard bridge, startup retries, ability-hook retries, and report mode.
