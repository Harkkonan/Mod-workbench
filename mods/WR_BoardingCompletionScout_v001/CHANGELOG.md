# Boarding Completion Scout Changelog

## 0.1.5 - Whale companion safety metadata - 2026-05-22

- Documented Boarding Completion Scout v004 as Whale v015's official boarding
  reward evidence lane.
- Added guidance to keep Whale's `ENABLE_REWARD_GRANT_PATH=false` when both mods
  are installed so Boarding Scout `F9` does not arm Whale reward grants.
- Added runtime safety/source trust manifest metadata.
- Fixed the startup log wording so it names `F9`, `F10`, and `F8` directly.

## 0.1.4 - source-stage-alignment - 2026-05-17

- Synced the source UE4SS files to the staged v004 reward-hook scout so future edits start from the same code that the manifest packages.
- Kept the read-only narrow hook model unchanged; broad combat text/property scans remain retired.

## 0.1.3 - v004-reward-hook-scout - 2026-05-16

- Kept v003's stable F9/F10/F8 behavior unchanged.
- Added narrow `RegisterHook` calls for 11 scenario end/event and inventory
  reward business rule candidates discovered by v003 F8.
- Hooks register at startup and log compact `boarding-hook` lines whenever they
  fire.
- During the armed F9 window, hooks also log safe `boarding-hook-param`
  summaries for each parameter.
- Outside the armed window, hooks log only the fire event (one line) to avoid
  log noise.
- Added `ENABLE_REWARD_HOOKS` and `MAX_HOOK_PARAMS` config options.
- All param reads are wrapped in `pcall` for crash safety.
- No mutation, no field/text probing, no broad scans reintroduced.

## 0.1.2 - v003-crash-safe-f9-snapshot - 2026-05-16

- Made F9 capture crash-safer after a v002 boarding-combat crash.
- Removed broad Pawn/PlayerController scanning from default F9 snapshots.
- Reduced snapshot frequency and object/report caps.
- Added `ENABLE_FIELD_PROBE=false` and `ENABLE_TEXT_PROBE=false` defaults.
- Kept the scout read-only.

## 0.1.1 - v002-focused-f8-class-hunt - 2026-05-16

- Tightened F8 class/function hunt after the first run matched generic Blackboard classes too early.
- Increased F8 class scan cap so the scout can reach more loaded Windrose/R5 classes.
- No gameplay, inventory, currency, quest, or corruption mutation added.

## 0.1.0 - 2026-05-15

- Added read-only UE4SS scout for boarding-completion reward evidence.
- Added F9 capture window, F10 manual snapshot, and F8 class/function hunt.
- Packaged with Workbench-compatible root and manifest metadata.
