# Pirate Treasure Delusion v0.49 Piastre Hunt Focus

Reason:
The v0.48 treasure watch passed on hovered Guinea. v0.49 adds a focused
Piastre proof route so the next smoke test cannot accidentally count the
already-proven Guinea path.

Changes:
- Added `ptd piastre`, which arms the same safe treasure watch but filters
  tooltip roots to Piastre before painting or counting a successful tick.
- Added `ptd guinea`, a matching focused control command for the v0.48 Guinea
  route.
- Added `ptd hunt piastre` and `ptd hunt guinea` argument support.
- Reset per-scan paint counters at the start of each tooltip scan so misses in
  a focused watch cannot inherit an earlier paint count.
- Added dashboard dropdown and bridge allowlist support for `ptd piastre`,
  `ptd guinea`, and `ptd session piastre_hunt`.

Safety:
The focused watches still call only the guarded display-paint scan. They do not
enable inventory icon count painting, do not write inventory values, and do not
touch saves.

Next smoke test:

```text
ptd cockpit
ptd session piastre_hunt
ptd piastre
hover Piastre
ptd cockpit
ptd stop
ptd handoff
```

Pass if the log shows `v0.49-piastre-hunt-focus`,
`treasure-hunt armed target=piastre`, at least one
`treasure-hunt tick result=painted target=piastre`, a final tooltip result with
`item=piastre` and `display_paints > 0`, plus
`icon-count-paint skipped reason=disabled` and `no_inventory_writes=true`.
