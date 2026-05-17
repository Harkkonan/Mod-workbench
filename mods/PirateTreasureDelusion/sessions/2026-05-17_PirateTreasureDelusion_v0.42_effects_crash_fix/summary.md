# Pirate Treasure Delusion v0.42 Effects Crash Fix

Date: 2026-05-16 local / 2026-05-17 UTC

## Trigger

The in-game console accepted:

```text
ptd ping
ptd panel
ptd effects
```

`ptd ping` and `ptd panel` completed. `ptd effects` crashed Windrose while the Character Info status/effects screen was open.

## Evidence

- Loaded build at crash time: `v0.41-console-enabler-compatible`
- Crash dump: `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\crash_2026_05_16_19_43_28.7402555.dmp`
- Last safe PTD markers before the crash:

```text
status-effect-ui-scout start version=v0.41-console-enabler-compatible
status-effect-ui-class class=TextBlock scanned=589 matched=16 reports=16
status-buff-widget-scout start version=v0.41-console-enabler-compatible
struct-probe begin WBP_CharacterBuff_C#1 struct=UserDefinedStruct /Game/UI/HUD/StatusEffects/ST_CharacterBuff.ST_CharacterBuff
```

## Fix

`v0.42-effects-shallow-safe` keeps the visible Character Info text scan and grouped `status-effect-row` evidence, but disables the deeper status effects probes by default:

```text
ENABLE_STATUS_ROW_FIELD_SCOUT=false
ENABLE_STATUS_BUFF_WIDGET_SCOUT=false
ENABLE_STATUS_STRUCT_PROBE=false
```

The expected safe markers are now:

```text
status-row-field-scout skipped reason=disabled-after-crash
status-buff-widget-scout skipped reason=disabled-after-crash
```

## Retest Completed

Install `v0.42-effects-shallow-safe`, restart Windrose, open the Character Info status/effects screen, then run:

```text
ptd ping
ptd config
ptd effects
ptd handoff
```

The v0.42 retest passed in-game. The latest copied log showed:

```text
loaded v0.42-effects-shallow-safe
console-event kind=command-begin command=ping
console-event kind=command-end command=ping result=pong
console-event kind=action-end action=status-effects result=effect_reports=3_rows=2
status-row-field-scout skipped reason=disabled-after-crash
status-buff-widget-scout skipped reason=disabled-after-crash
console-event kind=handoff result=ready
```

Visible Character Info evidence included `Hunger` and `Bulwark`, with two grouped status-effect rows. No newer UE4SS crash dump appeared after the original `19:43:28` dump.
