TradeNetworkScout
=================

Lab-only UE4SS discovery helper for TradeNetwork.

Current source version: v006-console-only-progression-scout.

This is not an installable TradeNetwork gameplay package. It is a read-only
runtime scout for finding vendor/shop/recipe/price/quantity relationships and
authority signals before any pak override is built.

Console commands:

- `tns progress`: read-only progression scout. Use while the target merchant UI is open to
  snapshot static progression/unlock assets and live recipe/list/craft objects
  for fresh, normally progressed, and edited-save mismatch comparisons.
- `tns assets`: targeted asset scout for the current clay trade-outpost candidate chain,
  resource/food/animal trader assets, outpost trade UI, Piastre/Guinea currency
  item and buy-recipe leads, and progression/unlock assets.
- `tns objects`: trade UI/object scout for loaded buy/craft/list, market, contract,
  inventory, and vendor-like objects.
- `tns exact`: exact-field scout for already-confirmed Clay, resource-trader,
  Piastre/Guinea, recipe, loot, items-creator, and craft UI targets.
- `tns disable`: disable further scans for the current run.
- `tns status`, `tns session <label>`, `tns mark <label>`, and `tns handoff`:
  status and evidence-label helpers.

Expected evidence:

- Exact class and object names for the targeted assets.
- Readable property names that look like stock, price, cost, output, quantity,
  item, recipe, loot, currency, or vendor relationships.
- Exact `RecipeCost`, `RecipeResult`, `LootData`, `RecipesLists`,
  `CraftInventoriesData`, and output-inventory values where UE4SS can read
  them safely.
- Function names only if `ENABLE_AUTHORITY_COMMAND=true` is deliberately set in
  config. It is disabled by default because the v003 broad authority hunt could
  not enumerate classes usefully.
- Market, contract, permit, delivery, timer, unlock, boss flag, package, crate,
  container, localization, or building references that explain why existing
  market entries should be replaced instead of adding unproven entries.
- Trade Outpost/resource trader evidence, especially DA_BI_Employee_Trader_*,
  DA_CraftParams_Outpost, BP_HFSM_Trade_Outpost, WBP_CraftTrade_Outpost_*,
  RecipeOutpostProgression, and RecipeLootUnlock relationships.
- Progression/unlock mismatch evidence, especially whether a character that
  shows discovery completion in the character screen has the same live merchant
  recipe-list state as a normally progressed character.
- Currency cost evidence, especially whether Piastre/Guinea appear as normal
  inventory DID stack items, recipe costs, wallet/currency components, or trade
  UI values.
- Runtime authority vocabulary from the Character Editor research: `itemParams`,
  slot `count`, inventory modules/slots, reward rules, loot rules, chest rules,
  and server/authority validation names.

Safety:

- No gameplay values are changed.
- No inventory/save mutation is attempted.
- The Character Editor research is used only as target mapping vocabulary. This
  scout does not call the editor API and does not read or write private saves.
- The progression scout does not fire quest, boss, scenario, discovery, or
  recipe-unlock events. It only reads reflected assets and already-loaded UI or
  runtime objects.
- No automatic scan runs on startup except the load marker.
- Broad scans are capped and manual console-command only.
- The broad authority/function scout is not registered by default. Re-enable it
  only after reviewing the console-only exact-field output.
- Safe mode is on by default and lowers the broadest scan caps.
- No hotkeys are registered by this prerelease scout.
- Console scan bodies use begin/end/warning/skip markers.
- `tns disable` is the kill switch if the runtime starts behaving oddly.
- Method-style wrapper unwrapping is off by default through
  `ENABLE_PARAM_METHOD_UNWRAP=false`; the scout first tries direct reflected
  fields on `LocalUnrealParam`/`RemoteUnrealParam` values.
- A dedicated `Scripts/TradeNetworkScout.log` is written when file logging is
  enabled; use `UE4SS.log` as fallback if the scout fails before opening it.

After a run:

1. Copy `TradeNetworkScout.log` and the fresh UE4SS.log into the project evidence flow.
2. Search for `[TradeNetworkScout]`, `begin`, `end`, `progression-scout`,
   `progression-target`, `progression-prop`, `progression-array`, `warning`,
   `skip`, and `disabled scans`.
3. Record findings in `mods/TradeNetwork/notes/asset-name-relationship-targets.md`.
4. Keep TradeNetwork non-installable until one tiny build target is proven.
