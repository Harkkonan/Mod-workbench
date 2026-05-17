# WR_MagneticLootRadius v001 Session

Date: 2026-05-17

Status: v003 installed locally, pending game restart and in-game validation.

v003 update:

- Added an in-session radius ladder: `400,600,800,1200,1600,2000`.
- Added `F9` / `magloot next` to step through the ladder without restarting.
- Added `magloot prev`, `magloot profile`, and `magloot test <radius>` for targeted repeats.
- Added `magloot session` and `magloot mark` so each visible attempt can be separated in the log.
- Added delayed ability-hook retries after the live v002 log showed startup hook registration failed and startup scans saw no pickup ability objects yet.
- Updated the Workbench dashboard bridge and log handoff patterns for the new `magloot` test commands.
- Installed files were updated while Windrose was already running, so restart Windrose before expecting `v003-test-cockpit` to load.
- Previous installed folder backup: `C:\Users\Brian\OneDrive\Documents\Mod workbench\WindroseModWorkbench\Backups\RuntimeModFolderBackups\20260517-082542-WR_MagneticLootRadius-before-v003`.
- Latest installed folder backup after delayed-hook retry update: `C:\Users\Brian\OneDrive\Documents\Mod workbench\WindroseModWorkbench\Backups\RuntimeModFolderBackups\20260517-083007-WR_MagneticLootRadius-before-v003-hookretry`.

v002 update:

- Added class default object scanning for `Default__GA_Loot_AutoPickup_C`.
- Added safe first-boot behavior: startup passes report only, then `F8` or `magloot apply` writes.
- Added `F7` / `magloot disable` as the runtime write kill switch.
- Added Workbench dashboard bridge routing for `magloot`.
- Installed folder was updated at `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\Mods\WR_MagneticLootRadius`.
- Previous installed folder backup: `C:\Users\Brian\OneDrive\Documents\Mod workbench\WindroseModWorkbench\Backups\RuntimeModFolderBackups\20260517-034556-WR_MagneticLootRadius-before-v002`.

Validation checklist:

- Confirm the installed UE4SS folder exists at `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\Mods\WR_MagneticLootRadius`.
- Confirm `WR_MagneticLootRadius : 1` remains enabled in `mods.txt` and `enabled.txt`.
- Start Windrose and load into a world.
- Confirm `WR_MagneticLootRadius.log` contains a load line.
- Run `magloot report` after world load or press `F10`.
- Look for `magnet_readable > 0` and class default matches in `magloot status`.
- Run `magloot tests`, then `magloot session test1`.
- Press `F9` or run `magloot next` to apply each radius.
- After each visible pickup attempt, run `magloot mark <label>`.
- Compare pickup behavior around roughly `400`, `600`, `800`, `1200`, `1600`, and `2000` unreal units.

Expected success marker:

`pass-summary ... magnet_readable=1 ... magnet_changed=1`

or:

`pass-summary ... magnet_readable=1 ... magnet_already=1`
