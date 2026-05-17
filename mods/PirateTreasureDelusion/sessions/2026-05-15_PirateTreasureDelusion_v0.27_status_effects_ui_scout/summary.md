# Pirate Treasure Delusion v0.27 Status Effects UI Scout

Date: 2026-05-15

Build: `v0.27-status-effects-ui-scout`

## Result

Success. The mod loaded and F7 completed without a freeze or crash in the
copied UE4SS log.

## Test Action

User opened the Character Info screen showing active effects and used Copy Log
and Prepare for Analysis after pressing F7.

## Key Evidence

- Load line:
  `loaded v0.27-status-effects-ui-scout`
- F7 start:
  `status-effect-ui-scout start version=v0.27-status-effects-ui-scout`
- F7 end:
  `status-effect-ui-class class=TextBlock scanned=778 matched=24 reports=24`
- Screen widget:
  `WBP_CharacterStats_ScreenBig_C`
- Effect entry widgets:
  `WBP_CharacterBuff_C`
  `WBP_CharacterBuffDescription_C`
- Captured visible/effect text:
  `Hunger`
  `Conquistador:`
  `Increases Damage resistance by 15%`
  `Bulwark`
  `Effects`
  `Stat bonuses`

## Interpretation

The Character Info effect list is visible to UE4SS as live UI text. This proves
the status/effect display route is a useful next research surface for Pirate
Treasure Delusion.

The current scout can identify names/descriptions, but it does not yet identify
the underlying data object, icon brush, buff source, or equipment/set-bonus
trigger object.

## Next Step

Build a narrower follow-up scout that focuses on the live
`WBP_CharacterBuff_C` and `WBP_CharacterBuffDescription_C` objects. It should
stay read-only and try to report nearby object/class/property names, especially
anything that looks like a buff data asset, gameplay effect, icon, count/stack,
source equipment, or set-bonus identifier.
