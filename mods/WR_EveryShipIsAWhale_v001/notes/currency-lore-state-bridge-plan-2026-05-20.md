# Whale Currency Lore State Bridge Plan

Date: 2026-05-20

Evidence label: `local-confirmed` for repo state, prior session summaries, and the 2026-05-20 v011 lore-bridge pass.

## Decision

Move the first integration slice toward a display-only shared currency lore state instead of a new real Piastre write path.

`whale lore` now writes a small Pirate Treasure Delusion-compatible `CurrencyLoreMarketState.txt` state file. PTD remains responsible for the actual tooltip paint, trigger gate, and no-inventory-write posture.

Default message:

```text
Every ship is a whale until sunrise.
```

## Why This Direction

- Cooked ship boarding loot-table patches did not control live boarding payouts.
- Whale's unsafe deep discovery and StaticFindObject routes already have crash history.
- PTD's guarded slot badge painter and direct equipment property walk also have crash history.
- PTD's current tooltip route is runtime-confirmed as display-only and stops after the first paint.
- Drowned Merchant / TradeNetwork already use the same state-file concept for market mood, so this gives Whale a compatible surface without claiming real loot authority.

## Current Boundaries

- This bridge does not change inventory, saves, prices, rewards, item data, vendors, or loot tables.
- `whale lore-clear` removes only a state file whose `provider` is `WR_EveryShipIsAWhale`.
- The real reward multiplier path remains blocked until a non-crashy tracked-slot evidence route exists. The old `whale ui` route is disabled after the repeat v013 live UI crash.
- Boarding reward authority research should move to narrow event/reward scouts such as Boarding Completion Scout, not broad inventory/property walking.

## Next Test

1. Install Whale v011 and PTD v0.58 or later.
2. Run `whale cockpit`.
3. Run `whale session v011`. Keep the label short because long session names can jam the in-game console entry field.
4. Run `whale lore`.
5. Run PTD's proven trigger route, then hover Piastre or Guinea and run `ptd piastre` or `ptd guinea`.
6. Confirm PTD logs `direct-market-state` and the tooltip displays the Whale line.
7. Run `whale lore-clear` after the test if normal Drowned Merchant market lore should resume.
8. Do not run `whale arm` unless the tracked Piastre slot evidence is separately clean.

## 2026-05-20 Result

`local-confirmed`: `whale lore` wrote the PTD-compatible
`CurrencyLoreMarketState.txt` file with `Every ship is a whale until sunrise.`,
and PTD v0.58 displayed that line on a Piastre tooltip through
`pool=direct-market-state`.

The pass stayed display-only: PTD logged `display_paints=2`, `icon_paints=0`,
and `no_inventory_writes=true`. Whale did not run `whale arm`, did not track a
boarding reward, and did not grant Piastre.

Follow-up:

`local-confirmed`: later v013 testing fixed the `tonumber` parser error, but
the first `whale ui` pass remained ambiguous and the second repeat pass crashed
mid `TextBlock` scan. v014 disables `whale ui` by default. The lore bridge
remains the safe Whale/PTD integration; reward grant work needs a new
non-crashy writable-slot route.
