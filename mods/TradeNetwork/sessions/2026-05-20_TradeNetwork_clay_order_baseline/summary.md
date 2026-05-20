# TradeNetwork Clay Order Baseline

Date: 2026-05-20

Reviewer hat: Log Triage / Release Gatekeeper

## Scope

Controlled vanilla Clay order baseline for the Natural Resources trader. This was not a TradeNetwork economy package test and did not install or change any cooked-data vendor, price, stock, inventory, or save files.

The `TradeNetworkDrownedMerchantVisual` helper was used only for log markers and handoff boundaries. No visual apply, restore, rebuild, or inventory-writing command was used for this baseline.

## Environment

- Marker helper: `TradeNetworkDrownedMerchantVisual`
- Build observed in log: `v005-apply-crash-guard`
- Install target: UE4SS runtime helper
- Primary order session label: `clay_order_baseline_v001`
- Cargo/open-box markers after restart: `default`
- Dedicated log inspected: `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\Mods\TradeNetworkDrownedMerchantVisual\Scripts\TradeNetworkDrownedMerchantVisual.log`
- UE4SS log inspected: `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\UE4SS.log`
- Steam screenshot evidence was project-owner captured but not copied into the repo.
- Raw logs and screenshots were not copied into the repo.

## Commands And Markers

Part 1, order and timer:

- `tn cockpit` at 11:19:24.
- `tn session clay_order_baseline_v001` at 11:19:35.
- `tn mark before_open_trader` at 11:19:47.
- `tn mark after_take_cargo` at 11:21:32 was used early by mistake and should be read as the after-order marker for this first segment.
- `tn handoff` at 11:25:47.
- `tn mark waiting_for_delivery_70min` at 11:25:58.
- `tn handoff` at 11:26:02.

Part 2, cargo and box:

- The game/helper restarted before the cargo segment, so the `tn` session label reset to `default`.
- `tn mark beforecargo` at 13:52:14.
- `tn mark aftercargo` at 13:52:34.
- `tn mark openbox` at 13:52:46.
- `tn handoff` at 13:52:54.

## Player-Observed Results

- Clay order was placed successfully through the Natural Resources trader.
- Piastre was consumed from the player character inventory.
- Ship inventory currency was not consumed for this order.
- Timer/current-state panel was visible after ordering.
- The order waited on the trader delivery timer rather than delivering directly to inventory.
- After the timer finished, cargo was taken from the trader UI.
- A Clay box was opened successfully after cargo pickup.
- The project owner reported no problems during the TN cargo and box test.

Earlier project-owner evidence for the same vanilla Clay flow says Clay arrives as boxes and each opened Clay box gives 50 Clay, displayed as a 40 stack plus a 10 stack. This session proves the order/timer/cargo/open-box flow completed, but the helper log does not record item quantities or stack counts.

## Log-Backed Results

- The `tn` console command and dashboard bridge were loaded during the order segment.
- The primary order segment used session label `clay_order_baseline_v001`.
- The `waiting_for_delivery_70min` marker was recorded before the second handoff.
- The cargo segment recorded `beforecargo`, `aftercargo`, `openbox`, and handoff markers.
- The cargo segment ran after a fresh `TradeNetworkDrownedMerchantVisual` load at 13:19:14.
- No TradeNetwork command failure, warning, fatal, or crash marker was found in the TN cargo marker sequence.
- A UE4SS crash dump existed from 12:29 before the 13:19 TN cargo run. It is not treated as Clay cargo evidence.

## Interpretation

The default Natural Resources Clay sale is a useful vanilla comparator. It now has controlled local evidence for:

- character Piastre consumption
- ship inventory not being used for this purchase
- timed delivery rather than instant inventory delivery
- delivered cargo pickup from the trader UI
- box opening after pickup

This does not yet prove the exact cooked recipe fields or server authority route. The helper markers do not expose visible price fields, exact cost item path, duplicate currency stack selection, output inventory group, delivered box asset path, opened-box item path, or save/reload behavior.

## Open Questions

- What exact recipe/cost field sets the Clay price?
- Is the consumed currency always Piastre, and what exact item path or view-model field is used at runtime?
- If duplicate character Piastre stacks exist, which stack is consumed first?
- Does the same behavior hold with Piastre in ship inventory, duplicate stacks, or insufficient character inventory?
- What asset path names the delivered Clay box?
- What exact loot/output table creates the opened Clay output?
- Is purchase validation host/server authoritative in co-op?
- Does save/reload preserve in-progress orders, delivered boxes, and opened Clay stacks cleanly?

## Next Step

Keep the economy package blocked. The next TradeNetwork step should be a field/authority discovery pass, not a package build:

1. Inspect or re-export the Clay recipe, Clay trade-outpost item, Resources trade contact, items creator, and Clay loot/output table.
2. Run `TradeNetworkScout` read-only runtime scans while the Natural Resources trade UI is open if static fields remain incomplete.
3. Add a duplicate-Piastre-stack baseline before changing any stock or price data.
4. Add a save/reload baseline for in-progress order, delivered cargo, unopened box, and opened Clay output.
