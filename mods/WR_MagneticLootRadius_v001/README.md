# WR_MagneticLootRadius_v001

## Current Status Banner

This is historical evidence, not current install guidance. As of 2026-05-22, the active pickup-radius route is merged into `WR_FollowTheBall_v001` as the `ball magnet-*` cockpit.

Do not install this standalone UE4SS folder alongside the merged Follow the Ball build unless a later lab plan explicitly asks for an old-profile comparison.

First-party UE4SS runtime mod for Windrose pickup-radius testing.

The mod writes `MagnetRadius` on `GA_Loot_AutoPickup` / `R5Ability_Loot_AutoPickup`, using the
confirmed `800` value from the 2x pickup-range research as the default. It does not redistribute
or repackage any third-party mod package.

Current build: `v003-test-cockpit`. This build checks the pickup ability class default object
(`Default__GA_Loot_AutoPickup_C`) and adds an in-session test ladder so several radius values can
be tried without restarting Windrose.

The build also retries ability-hook registration after load because the first live v002 log showed
startup hooks could fail before the pickup ability was available.

## Install Shape

Install the staged folder:

`mods/WR_MagneticLootRadius_v001/stage/ue4ss/WR_MagneticLootRadius`

to:

`ue4ss/Mods/WR_MagneticLootRadius`

and enable `WR_MagneticLootRadius : 1` in `mods.txt` if the installer does not do that for you.

## Commands

- `F8`: apply the configured magnet radius again.
- `F7`: kill switch; disables runtime writes for this run.
- `F9`: step to the next configured test radius and apply it.
- `F10`: scan/report without changing values.
- `magloot status`: show counters.
- `magloot tests`: show the configured radius ladder.
- `magloot next`: step to the next radius and apply.
- `magloot prev`: step to the previous radius and apply.
- `magloot profile 3`: apply profile 3 from the ladder.
- `magloot test 1200`: apply the profile whose radius is `1200`.
- `magloot session label`: label this loaded-game test session in the log.
- `magloot mark label`: add a log marker after a visible pickup attempt.
- `magloot report`: scan target objects and log samples.
- `magloot apply`: write the configured radius.
- `magloot disable`: stop runtime writes for this run.
- `magloot enable`: allow writes again; use `magloot apply` to write.
- `magloot set 800`: change the in-memory radius and apply.
- `magloot handoff`: print the log markers to look for during testing.

Dashboard bridge:

- Prefix: `magloot`
- Dashboard profile: `magneticloot`
- Command file: `Scripts/dashboard-command.txt`
- Ack file: `Scripts/dashboard-command-ack.txt`
- Mobile-safe commands should stay read-only or log-label oriented: `magloot help`, `magloot ping`, `magloot cockpit`, `magloot status`, `magloot config`, `magloot safe`, `magloot tests`, `magloot report`, `magloot session`, `magloot mark`, and `magloot handoff`.
- Runtime write commands such as `magloot apply`, `magloot next`, `magloot prev`, `magloot profile`, `magloot test`, `magloot set`, `magloot radius`, `magloot interaction`, `magloot enable`, and `magloot disable` are lab controls for a deliberate desktop/in-game test.

## Expected In-Game Test

Safe mode is on by default. Load a world, run `magloot tests`, run `magloot session test1`, then
press `F9` or run `magloot next` for each radius in the ladder. After each visible pickup attempt,
run `magloot mark 400-pass`, `magloot mark 800-pass`, or a similar label. Watch the log for a
`pass-summary` line where `magnet_readable` is greater than `0` and either `magnet_changed` or
`magnet_already` is greater than `0`.

`PATCH_INTERACTION_DISTANCE` is off by default. Enable it only when separately testing prompt or
manual pickup reach.

Current evidence gate:

- No code change before v003 restart and in-game validation.
- First prove report mode after world load: `magnet_readable>0` and a class-default target if `Default__GA_Loot_AutoPickup_C` is reachable.
- Then run the radius ladder and record visible distance behavior with `magloot mark` after each attempt.
- Keep `StaticFindObject` disabled by default.
- Keep `CustomInteractDistance` separate from `MagnetRadius`; interaction prompt reach is not the auto-pickup magnet unless separately proven.
