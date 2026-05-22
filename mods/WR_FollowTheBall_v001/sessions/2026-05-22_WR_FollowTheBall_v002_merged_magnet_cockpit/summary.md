# WR_FollowTheBall v002 Merged Magnet Cockpit Session Summary

Date: 2026-05-22

Evidence label: `local-confirmed` for repo/source preparation only. Runtime behavior remains `unverified` until an in-game test proves the markers and visible loot behavior.

## Result

- Status: prepared, pending fresh Windrose restart and in-game validation.
- Build: `v002-merged-magnet-cockpit-lab`.
- Scope: Follow the Ball now carries both the visual-target dropped-item pull lane and the former Magnetic Loot Radius `MagnetRadius` report/apply/test ladder.
- Public release state: lab/candidate; not publishable.

## What Changed

- Merged the old `WR_MagneticLootRadius` cockpit into `WR_FollowTheBall` under `ball magnet-*` commands.
- Kept startup movement, startup magnet writes, and startup magnet reports off by default.
- Left Follow the Ball hotkeys focused on target/pull controls. Magnet-radius tests use explicit console or dashboard commands only.
- Added magnet markers for Workbench log handoff: `magnet-cockpit ready`, `magnet-pass-summary`, `magnet-cdo-scan`, `magnet-ability-hook`, `magnet-test-step`, and `magnet-test-mark`.

## First Test Route

1. Install the staged `WR_FollowTheBall` folder and restart Windrose.
2. Confirm `[WR_FollowTheBall] v002-merged-magnet-cockpit-lab loaded`.
3. Run `ball cockpit`, `ball magnet-status`, `ball magnet-report`, and `ball magnet-tests` after world load.
4. Confirm no startup magnet write happened.
5. Desktop-confirm one mutating magnet step: `ball magnet-apply`, `ball magnet-next`, or `ball magnet-test 1200`.
6. Mark visible pickup-distance observations with `ball magnet-mark <label>`.
7. Test the playful target lane separately: `ball targets`, `ball target`, drop one goat horn, `ball report`, brief `ball arm`, then `ball disarm`.

## Gates Before Promotion

- `magnet-pass-summary` must show `magnet_readable > 0` and either `magnet_changed > 0` or `magnet_already > 0`.
- Visible pickup distance must be recorded with test labels.
- The visual-target lane must still require explicit target selection before arming.
- Actor fallback and static ability lookup must remain off unless a later controlled lab plan reopens them.
