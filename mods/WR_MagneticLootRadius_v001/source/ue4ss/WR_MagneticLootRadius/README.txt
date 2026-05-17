WR_MagneticLootRadius

Runtime Windrose UE4SS mod that increases the player auto-pickup magnet radius by writing
MagnetRadius on GA_Loot_AutoPickup / R5Ability_Loot_AutoPickup.

Build: v003-test-cockpit

Default behavior
- Safe mode is on by default, so startup passes report only.
- Press F8 or run magloot apply once you are ready to write the current MagnetRadius.
- Press F9 or run magloot next to step through 400, 600, 800, 1200, 1600, and 2000
  without restarting the game.
- Checks loaded ability instances and class defaults such as Default__GA_Loot_AutoPickup_C.
- Retries pickup ability hook registration at 10s, 30s, and 60s after load.
- Reapplies after pickup ability activation hooks only after an explicit apply in this run.
- Leaves CustomInteractDistance disabled by default because that controls prompt/manual reach,
  not the item flying-to-player magnet found in research.

Controls
- F8: apply the configured radius again.
- F7: kill switch; disable runtime writes for this run.
- F9: step to the next configured test radius and apply it.
- F10: report target objects without changing values.
- UE4SS console command: magloot

Useful console commands
- magloot status
- magloot tests
- magloot next
- magloot prev
- magloot profile 3
- magloot test 1200
- magloot session label
- magloot mark label
- magloot report
- magloot apply
- magloot disable
- magloot enable
- magloot set 800
- magloot interaction on
- magloot interaction off
- magloot handoff

Test signal
Look for "pass-summary" lines in WR_MagneticLootRadius.log. A good pass has
magnet_readable greater than 0 and either magnet_changed greater than 0 or magnet_already
greater than 0. Status should also show class default matches when the pickup ability default
object is the live target. Use magloot mark after each visible pickup attempt so the log has
clean separators for comparing several radii in one loaded session.

This package does not include third-party mod files or extracted game assets.
