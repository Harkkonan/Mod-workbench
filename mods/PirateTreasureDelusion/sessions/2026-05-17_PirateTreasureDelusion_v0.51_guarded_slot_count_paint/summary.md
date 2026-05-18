# Pirate Treasure Delusion v0.51 Guarded Slot Count Paint

## Why

The v0.50 Piastre pass proved the tooltip illusion, but the inventory slot badge
kept showing the true count while the tooltip showed 9999. v0.51 adds a guarded
slot badge paint so the same display-only illusion can appear in both places.

## Change

- Kept the existing live `WBP_Tooltip_Item_C` tooltip paint.
- Captured the pre-paint tooltip amount before setting it to 9999.
- Added a guarded inventory slot badge candidate pass that prefers one visible
  inventory count with that same pre-paint number.
- Paints at most one slot badge and logs/skips `reason=ambiguous` when multiple
  candidates match.
- Leaves the safety gate intact: no inventory slot writes, no stack-size writes,
  no save writes, no ship inventory touch.

## Runtime Smoke Route

Run this in the loaded game after installing v0.51:

```text
ptd cockpit
ptd currency
ptd session slot_badge_piastre
ptd piastre
hover Piastre during the watch window
ptd cockpit
ptd stop
ptd handoff
```

Pass if the tooltip and inventory slot badge both show `9999`, the cockpit or
handoff reports `display_paints>0` and `icon_paints>0`, and the log still shows
`no_inventory_writes=true`.

If the badge does not change, check for `icon-count-paint skipped
reason=ambiguous` or `reason=no-guarded-candidate`; those markers tell us which
selector needs the next tightening pass.

## Crash Result

The first Piastre smoke test crashed on 2026-05-17 at about 18:14 PDT after:

```text
ptd cockpit
ptd currency
ptd session slot_badge_piastre
ptd piastre
```

Evidence:

- Loaded build: `v0.51-guarded-slot-count-paint`.
- PTD dedicated log and UE4SS log both stopped at 18:14:35.
- New dump: `crash_2026_05_17_18_14_35.9025679.dmp`.
- Dump metadata: exception `0xc0000005` in `UE4SS.dll` at module offset `0x91517f`.
- Last PTD marker: `icon-count-paint armed reason=target-text target=2 roots=2`.
- Tooltip paint completed first: `display-paint complete painted=2`.
- Safety marker was present before the crash: `no_inventory_writes=true`.

Hotfix decision:

- Set `ENABLE_ICON_COUNT_PAINT=false` in source and stage config.
- Treat the guarded slot badge painter as retired/unsafe until a narrower v0.52 selector is designed.
- Next recovery test should prove tooltip-only Piastre paint still works without a crash.
