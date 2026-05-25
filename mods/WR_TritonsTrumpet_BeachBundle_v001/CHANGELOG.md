# Changelog

## 0.2.0 - 2026-05-25

- Added `WR_TritonsTrumpetLootScout`, a source-only read-only UE4SS scout for the Triton's Trumpet pickup params, loot table, and target item data paths.
- Documented prior precedent from `WR_DrownedBusinessRulesScout` and `TradeNetworkScout`.
- Updated the current route to hybrid lab source: pak/IoStore remains the intended gameplay implementation, while the UE4SS scout is only for runtime field research.
- Kept the mod not installable and not package-ready until runtime scout evidence, cooked export review, package build, pickup proof, save/reload proof, and uninstall proof exist.

## 0.1.0 - 2026-05-24

- Created source-only lab workspace for the Triton's Trumpet beach pickup bundle.
- Recorded local target evidence for the pickup params, pickup loot table, runtime collection actor shape, and four desired item data paths.
- Added a deterministic reward spec for `10` wood, `10` stone, `10` plant fiber, and `1` Triton's Trumpet.
- Marked the mod as not installable and not package-ready until a cooked asset export, package build, and in-game pickup test prove the change.
