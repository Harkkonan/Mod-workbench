# TradeNetwork Market Reference And Research Request

Date: 2026-05-17

Purpose: keep the public-reference lessons and Workbench research-request outcome in one durable TradeNetwork note.

## Workbench Research Request

Initial blocked request:

```text
_analysis/WindroseAssetLibrary/requests/20260517-031620-TradeNetwork_vendor_markets.md
_analysis/WindroseAssetLibrary/requests/20260517-031620-TradeNetwork_vendor_markets.json
```

Request goal:

- Find vendor market, contract market, trade permit, resource package, price, stock, quantity, recipe, loot table, delivery, unlock, and authority targets for TradeNetwork.

Initial result:

- The request tool ran and gathered existing TradeNetwork notes, Workbench standards, recent log evidence, and related local research.
- It found no static FModel asset matches because the configured export root was missing:

```text
C:\Users\Brian\OneDrive\Documents\Mod workbench\FModel\Output\Exports\R5
```

Corrected request:

```text
_analysis/WindroseAssetLibrary/requests/20260517-034424-TradeNetwork_vendor_markets.md
_analysis/WindroseAssetLibrary/requests/20260517-034424-TradeNetwork_vendor_markets.json
_analysis/WindroseAssetLibrary/requests/20260517-035745-TradeNetwork_outpost_trader_route.md
_analysis/WindroseAssetLibrary/requests/20260517-035745-TradeNetwork_outpost_trader_route.json
localEvidenceFModelRoot: C:\Users\Brian\OneDrive\Documents\New project\FModel\Output\Exports\R5
```

Corrected result:

- The ignored Workbench FModel setting was updated to the private local evidence export root.
- The request was rerun and produced static asset matches.
- Useful exact hits include `TradeOutpost`, `TradeContact`, `ClayT01`, `CraftTrade`, `DA_CraftParams_Trade`, `R5BLLootParams`, `contract`, `unlock`, and `vendor`.
- The strongest current route is the Trade Outpost/resource trader path, with linked outpost UI, trader building item, progression, and unlock assets.
- Broad terms such as `package`, `stock`, and `recipe` are noisy in Unreal JSON content searches. Follow-up searches should use exact asset-name fragments.
- The refined route request ranks exact Trade Outpost/trader route files above generic content matches and should be treated as the primary dossier.

Conclusion:

- TradeNetwork should not build from guesses. It now has a stronger route, but still needs exact R5BusinessRules fields and authority proof before staging files.
- The next proof should inspect or re-export the trade-outpost item, recipe, items-creator, build-recipe, and loot-table assets, then run the bounded runtime scout.

## Public Reference

Reference:

- `Enhanced Merchant` by christianwidjaya
- `https://www.nexusmods.com/windrose/mods/119`
- Observed public page state on 2026-05-17: version 3, last updated 2026-05-11.

Use:

- Behavior and risk inspiration only.
- Do not copy, unpack, redistribute, or derive files from the reference package.
- Credit the source if publishing related research or release notes.

Lessons to apply:

- Search the permit/base market and contract market route, not only generic merchant NPCs.
- Prefer replacing one existing market/contract row for the first proof. Do not add new rows until save and uninstall behavior are proven.
- Treat delivery timers, package/container items, opened outputs, and output quantities as separate relationship records.
- Treat boss/progression/recipe/discovery flags as first-class fields, especially for higher-tier resources.
- Treat unopened package/container stacks as update-sensitive. A test should record what happens before and after opening, updating, and uninstalling.
- Treat merchant-listing, building-name, localization, recipe, package/container, and loot-table overrides as likely conflict families.

## First Proof Shape

The first proof should answer this exact chain before any package:

```text
visible market route: strongest current candidate is Trade Outpost/resource trader
owning permit or contract:
default baseline row: Clay, because the project owner reports merchants already sell it by default
original sold item: Clay
baseline purchase cost:
baseline purchase quantity:
order size options:
delivery timer:
current state / en-route cargo panel:
take-from-trader step:
delivered box item:
opened box output and stack split:
Piastre/Guinea/wallet/recipe cost source:
duplicate currency stack behavior:
ship inventory before/after:
purchase authority evidence:
existing row to replace after baseline:
replacement sold item:
price field:
quantity or package output field:
delivery or restock timing field:
progression or unlock field:
rollback behavior:
```

The first economy test after v005 visual proof can be a no-mod Clay baseline. The first gameplay package should still change one tiny existing row and be reversible by removing only listed files. Because the Natural Resources route uses timed orders and delivered boxes, future tests must record both the order row and the post-timer cargo/container behavior.
