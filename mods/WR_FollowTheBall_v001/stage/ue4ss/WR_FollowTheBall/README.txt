Follow the Ball

UE4SS Lua lab mod folder.

Install this folder as:

R5/Binaries/Win64/ue4ss/Mods/WR_FollowTheBall

Then enable:

WR_FollowTheBall : 1

Controls:

F8 chooses or refreshes the pull target. In actor mode this searches for Galen,
JohnDoe, and boar-looking visual actors and must be pressed before arming.
F9 arms or disarms the dropped-item pull loop.
F10 reports pickup/drop-looking actor candidates without moving them.
F11 searches loaded classes/functions for drop, pickup, item, loot, and collect leads.
F7 is the kill switch and disarms the pull loop.
F12 is intentionally unused and reserved for Steam screenshots.

Console/bridge commands:

ball cockpit
ball target
ball targets  (preview only; it does not choose the target)
ball report
ball magnet-status
ball magnet-report
ball magnet-tests
ball magnet-apply
ball magnet-next
ball magnet-mark label
ball arm
ball disarm
ball hunt
ball handoff

Dashboard bridge:

Command file: Scripts/dashboard-command.txt
Ack file: Scripts/dashboard-command-ack.txt
Mobile-safe commands: ball help, ping, cockpit, goals, route, status, config,
safe, target, targets, report, magnet-status, magnet-report, magnet-tests,
magnet-mark, handoff, session, mark.
Desktop-only mutating/risky commands: ball arm, disarm, pull, hunt, mode,
magnet-apply, magnet-next, magnet-prev, magnet-test, magnet-profile,
magnet-set, magnet-radius, magnet-disable, magnet-enable, magnet-interaction.

This is a lab candidate aimed at player-dropped goat horn loot. It only moves
candidate runtime actors after a target has been chosen and the mod is armed.
The merged magnet cockpit tests GA_Loot_AutoPickup / R5Ability_Loot_AutoPickup
MagnetRadius from the same runtime folder, but it writes only after explicit
desktop-confirmed ball magnet commands. The old standalone Magnetic Loot Radius
folder is historical evidence after this merge.
SAFE_MODE=true enforces the conservative project-rule defaults: explicit target
required, broad actor fallbacks off, and capped scans. All evidence is logged
under [WR_FollowTheBall].
