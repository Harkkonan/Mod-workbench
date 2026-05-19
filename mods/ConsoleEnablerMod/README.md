# ConsoleEnablerMod

Workbench-managed UE4SS utility mod.

Current workbench build: `v001-workbench-utility`

## Purpose

Enables the visible Unreal in-game console for Windrose through UE4SS.

This is different from the Workbench dashboard command bridge:

- ConsoleEnablerMod lets you press an in-game key and type commands directly.
- The dashboard command bridge lets the Workbench send allowlisted commands through files.

Use ConsoleEnablerMod when a test specifically needs the visible in-game console. Use the dashboard bridge for repeatable Workbench testing and phone/mobile-safe command sending.

## Install Target

- Type: `ue4ss-lua`
- Runtime folder: `ConsoleEnablerMod`
- Target: `R5/Binaries/Win64/ue4ss/Mods/ConsoleEnablerMod`
- Required helper: `shared/UEHelpers/UEHelpers.lua` in the UE4SS `Mods` folder
- Public release state: utility, linked to UE4SS source assets

## Controls

Console keys registered by this utility:

- `Tilde`
- `F10`

Project rule:

- `F12` is intentionally unused and reserved for Steam screenshots.

## Test Flow

1. Install `ConsoleEnablerMod` from the Workbench Mods page.
2. Confirm `shared/UEHelpers` exists in the UE4SS `Mods` folder.
3. Restart Windrose.
4. Press `Tilde` or `F10`.
5. Confirm a visible console opens.
6. Type a safe command from an installed bridge-enabled mod, for example `ptd ping` or `whale ping`.
7. Copy the UE4SS log and confirm it contains `[ConsoleEnabler] ConsoleKey` lines and the mod command response.

## Safety

- Does not edit saves, inventory, quests, economy data, assets, or gameplay values.
- Only creates/remaps the visible Unreal console object and adds console keys.
- Is not an access-control boundary. A visible console lets the local player type any console command that installed mods register, so do not bundle this utility into public/server mod packs as a permission system.
- For community or hosted play, prefer the Workbench dashboard bridge because it enforces command tiers, desktop confirmation for lab mutations, and a read-only/mobile-safe LAN subset.
- Requires a game restart after install or uninstall.
- If the visible console is not needed, the dashboard command bridge can still send commands without this utility.

## Attribution

The Lua implementation is based on the `ConsoleEnablerMod` included with the local RE-UE4SS assets. RE-UE4SS is MIT licensed; see `THIRD_PARTY_NOTICE.txt`.

## Uninstall

Remove `ConsoleEnablerMod` from the UE4SS `Mods` folder and remove or disable `ConsoleEnablerMod : 1` from `mods.txt`.
