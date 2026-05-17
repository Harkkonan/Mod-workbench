# ConsoleEnablerMod Notes

Source found in local UE4SS extracts:

- `C:\Users\Brian\OneDrive\Documents\New project\windrosemod\_extracted\UE4SS\ue4ss\Mods\ConsoleEnablerMod`
- `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\RE-UE4SS-main\assets\Mods\ConsoleEnablerMod`

Current purpose:

- Keep this as a Workbench utility package, not a gameplay mod.
- It enables direct in-game console typing with `Tilde` and `F10`.
- It does not replace the dashboard command bridge.

Safety notes:

- Do not bind `F12`.
- Do not add gameplay mutation here.
- Keep `shared/UEHelpers` as an explicit dependency.
