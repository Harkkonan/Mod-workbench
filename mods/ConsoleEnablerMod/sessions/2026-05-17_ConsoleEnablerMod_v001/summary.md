# ConsoleEnablerMod v001 Workbench Package

Date: 2026-05-17

## Setup

- Build prepared: `v001-workbench-utility`
- Runtime folder: `ConsoleEnablerMod`
- Console keys: `Tilde`, `F10`
- Required helper: `shared/UEHelpers`

## Result

Workbench package prepared. First live install failed because `Scripts/main.lua`
was copied as NUL bytes; UE4SS logged `unexpected symbol` on line 1. The staged
Workbench package has been repaired and passes the Lua checker. The live game
folder still needs an admin reinstall or repair copy, followed by a Windrose
restart.

## Manual Test

1. Install `ConsoleEnablerMod`.
2. Restart Windrose.
3. Press `Tilde` or `F10`.
4. Confirm the visible console opens.
5. Run a safe command from an installed mod, such as `ptd ping`.
6. Copy the UE4SS log and confirm ConsoleEnabler plus command-response markers.

## Safety

`F12` remains reserved for Steam screenshots.
