ConsoleEnablerMod

Workbench build: v001-workbench-utility

Purpose:
Creates/enables the visible Unreal console through UE4SS and registers Tilde
and F10 as console keys.

Required helper:
shared/UEHelpers/UEHelpers.lua

Controls:
- Tilde: open the visible in-game console
- F10: open the visible in-game console
- F12: intentionally unused; reserved for Steam screenshots

This utility is separate from the Workbench dashboard command bridge. The
dashboard bridge can send commands through files without a visible console.
Do not treat this utility as a permission system for servers or public mod
packs; it only opens the local visible console. Use the Workbench bridge tiers
for read-only, scout, mutating-lab, and server-risk command routing.

Expected log markers:
- [ConsoleEnablerMod] v001-workbench-utility loaded
- [ConsoleEnabler] ConsoleKey

Source attribution:
Based on the ConsoleEnablerMod shipped with local RE-UE4SS assets. RE-UE4SS is
MIT licensed; see THIRD_PARTY_NOTICE.txt in this package.
