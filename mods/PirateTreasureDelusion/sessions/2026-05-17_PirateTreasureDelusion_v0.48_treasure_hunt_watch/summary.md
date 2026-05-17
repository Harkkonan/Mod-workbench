# Pirate Treasure Delusion v0.48 Treasure Hunt Watch

Reason:
The v0.47 Guinea hover test proved the guarded display-paint path works from
the dashboard bridge. v0.48 turns that proof into a smoother hunt workflow.

Changes:
- Added `ptd hunt`, which arms a short watch window and repeats the same safe
  F4 display-paint scan while the player hovers Piastre or Guinea.
- Added `ptd stop`, which disarms the watch.
- Added dashboard dropdown choices and bridge allowlist support for both
  commands, plus a visible `ptd session treasure_hunt` smoke label.
- Added cockpit/status/handoff visibility for watch state, remaining ticks,
  successes, and last result.

Safety:
The watch only calls the existing guarded display-paint scan. It does not enable
inventory icon count painting, does not write inventory values, and does not
touch saves.

Runtime smoke result:

```text
ptd cockpit
ptd session research_targets
ptd hunt
hover Guinea
ptd cockpit
ptd stop
ptd handoff
```

Pass. The game loaded `v0.48-treasure-hunt-watch`, accepted `ptd hunt` through
the dashboard bridge/console path, armed a 15-tick watch, and painted on all 15
ticks while Guinea was hovered. The final scan reported `target=6`, `roots=6`,
and `display_paints=6`. Inventory icon count painting stayed disabled with
`icon-count-paint skipped reason=disabled`, and the guarded scout continued to
log `no_inventory_writes=true`. `ptd cockpit`, `ptd stop`, and `ptd handoff`
then reported the hunt idle with `successes=15` and `last=stopped`.
