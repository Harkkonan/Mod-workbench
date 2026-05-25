# Triton's Trumpet Beach Bundle v002 Loot Scout Prepared

Date: 2026-05-25

## Result

Prepared source-only read-only UE4SS scout. No gameplay package was built or tested.

## What Changed

- Added `source/ue4ss/WR_TritonsTrumpetLootScout`.
- The scout is console-only with command prefix `tritonloot`.
- The scout targets exactly six known runtime paths: pickup params, pickup loot table, and four desired item data objects.
- The scout logs exact fields for `LootTableType`, `LootData`, and likely row/item fields where UE4SS can read them.

## Safety Posture

- No startup mutation.
- No inventory grants.
- No save writes.
- No broad object/class scans.
- No hotkeys.
- `tritonloot disable` disables further scans for the current run.

## Not Proved

- The scout has not been installed or run in Windrose yet.
- No `LootTableType` or `LootData` runtime values are proven by this prep slice.
- No cooked asset was exported into tracked source.
- No pak/IoStore package was created.
- No pickup reward test, save/reload test, or uninstall test exists.

## Next Test

Install or copy only `WR_TritonsTrumpetLootScout` into the local UE4SS Mods folder, restart Windrose, and run:

```text
tritonloot status
tritonloot report
tritonloot handoff
```

Review `WR_TritonsTrumpetLootScout.log` and `UE4SS.log` for `target-found`, `R5BLLootParams`, `LootTableType`, `LootData`, `exact-array`, and `field-probe-prop` markers.
