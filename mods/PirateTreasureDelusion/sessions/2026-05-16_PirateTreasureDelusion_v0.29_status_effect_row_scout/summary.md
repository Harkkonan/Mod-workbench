# Pirate Treasure Delusion v0.29 Status Effect Row Scout

Date: 2026-05-16

## Setup

- Build tested: `v0.29-status-effect-row-scout`
- Screen: Character Info / effects
- Equipment state: two-piece Conquistador setup
- Action: pressed `F7`, then used Copy Log and Prepare for Analysis

## Result

The mod loaded and the F7 scout completed.

Important grouped row:

```text
status-effect-row 01 class=WBP_CharacterBuffDescription_C instance=WBP_CharacterBuffDescription_C_2147394951 name=Conquistador:|Conquistador:|Conquistador: description=Increases Damage resistance by 15%|Increases Damage resistance by 15%|Increases Damage resistance by 15% count=1|1|1 duration=<none> other=<none>
```

Other grouped rows included `Hunger` and a compact `WBP_CharacterBuff_C` Hunger row.

## Interpretation

The v0.29 grouping pass worked. With two Conquistador pieces equipped, the active grouped evidence points to the 2-piece damage-resistance bonus, not the full 4-piece Bulwark interruption-prevention bonus.

The useful next target is not the visible text itself, but the data behind the grouped row. The most promising read-only fields seen on the buff widgets were `StatusEffect`, `StatusEffectData`, `DataAsset`, `RowName`, `Row`, and `ID`.

## Next Step

Build a bounded v0.30 scout that inspects the userdata fields behind only the grouped visible rows, starting with the Conquistador row.
