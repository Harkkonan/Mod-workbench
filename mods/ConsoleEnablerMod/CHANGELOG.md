# ConsoleEnablerMod Changelog

## v001-workbench-utility docs - 2026-05-19

- Clarified that visible console access is not a permission system for servers or public mod packs.
- Pointed community/hosted testing toward the Workbench bridge command tiers for safer routing.

## v001-workbench-utility - 2026-05-17

- Added ConsoleEnablerMod as a first-class Workbench utility package.
- Preserved the UE4SS console creation/remap behavior with `Tilde` and `F10`.
- Added a Workbench version marker and documentation that keeps `F12` reserved for Steam screenshots.
- Added manifest packaging so the utility appears in the Workbench install dropdown.
- Repaired the staged Lua file after an initial bad live install produced NUL bytes and UE4SS logged `unexpected symbol` on line 1.
