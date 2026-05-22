# WR_MagneticLootRadius Research Notes

## Current Status Banner

This is historical evidence, not current install guidance. As of 2026-05-22, the active pickup-radius route is the merged `WR_FollowTheBall_v001` v002 cockpit under `ball magnet-*` commands.

Do not treat the standalone `magloot` install/runtime instructions below as the current Workbench route unless a newer manifest, session summary, and Release Gate pass reopen this old folder.

Relevant workbench notes:

- `_analysis/windrose-loot-movement-pickup-radius-research-2026-05-17.md`
- `_analysis/windrose-third-party-radius-harvest-mods-review-2026-05-17.md`

Implementation decision:

- Runtime UE4SS patch first, not a PAK override, so we can validate whether hidden native
  `MagnetRadius` is reflected and writable on the installed game build.
- Default radius is `800`, which matches the third-party 2x package's exposed cooked value.
- v002 scans the class default object path implied by the research (`Default__GA_Loot_AutoPickup_C`)
  instead of relying only on loaded ability instances.
- v003 adds an in-session radius ladder so one loaded game can test the control-ish `400`, the
  confirmed `800`, and larger values without restarting or editing config.
- StaticFindObject remains disabled by default because another runtime experiment recorded a live
  crash after a static lookup; the safer default is class enumeration plus explicit report/apply.
- `CustomInteractDistance` remains optional because vanilla data shows it as prompt/manual pickup
  distance and the package that answered the auto-pickup question did not need it.

Current validation gate:

- Restart Windrose before expecting `v003-test-cockpit` to load.
- First run `magloot report` after world load and prove the report path can read `MagnetRadius`.
- Then run the in-session ladder with `magloot tests`, `magloot session <label>`, `magloot next`,
  and `magloot mark <radius-result>` after visible pickup attempts.
- Pass only when the log has `pass-summary` with `magnet_readable > 0` and either
  `magnet_changed > 0` or `magnet_already > 0`, plus visible in-game distance observations.
- Keep `StaticFindObject` disabled and keep `CustomInteractDistance` separate from auto-pickup
  radius proof.
