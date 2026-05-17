# Drowning Status Effect Session - PTD v0.31

**Date:** 2026-05-16 15:04:58 UTC
**Mod Version:** v0.31-struct-field-probe
**Test Condition:** F7 pressed while drowning with status screen open

## Session Summary

The F7 struct probe was executed during an active drowning status effect. The results show that drowning uses the same `ST_CharacterBuff` struct as other status effects, with identical obfuscated field names.

## Key Findings

### Status Row Field Scout
- Found **5 rows** in the status effect list
- All field properties returned `<userdata>` (no readable values)

### Status Buff Widget Scout
- Found **1 WBP_CharacterBuff_C widget** instance
- Widget path: `WBP_CharacterBuff_C_2147397399`
- All 24 widget properties returned `<userdata>` except:
  - **Data**: `UserDefinedStruct /Game/UI/HUD/StatusEffects/ST_CharacterBuff.ST_CharacterBuff`

### Struct Probe Results
- **Target Struct:** `ST_CharacterBuff`
- **Fields Found:** 2 (same as other status effects)
  1. `bNegative_1_1FFC9BBD47352F8A94B20A95F12B4C5C` (type: bool, widget: <userdata>, struct: true)
  2. `Icon_13_00583F5544526FD832FDCC83DC4EDF28` (type: unknown, widget: <userdata>, struct: <userdata>)

## Conclusion

**No drowning-specific identifiers found.** The drowning status effect uses the same struct structure and obfuscated field names as other status effects (Hunger, Conquistador, Bulwark). The struct probe did not reveal any readable GameplayEffect class names or drowning-specific properties.

This suggests that:
1. The drowning status is represented identically to other status effects at the struct level
2. The distinction between status effects (including drowning) is likely handled at a higher level in the gameplay system, not in the `ST_CharacterBuff` struct itself
3. Alternative approaches may be needed to identify specific status effects (e.g., checking widget hierarchy, GameplayEffect tags, or runtime effect identifiers)

## Next Steps

- Consider investigating the GameplayEffect system directly
- Explore widget reflection methods to find effect identifiers
- Test with PTD v0.32 to verify file logging captures this session data
