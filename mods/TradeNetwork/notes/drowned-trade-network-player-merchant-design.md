# Drowned Trade Network Player Merchant Design

Date: 2026-05-22

Status: design-only, blocked pending evidence

Evidence label: `project-contributor-input` for the gameplay goal from Brian. This is not `local-confirmed` game behavior.

## Intent

Fold the Drowned Merchant into TradeNetwork as more than a visual helper: a future optional module where a player-built drowned merchant can sell selected goods from boxes connected to the same campfire or base storage cluster.

The fantasy is a private/co-op trade network where each player can stock a local merchant, set prices, and let other trusted players buy those goods through the Drowned Trade Network. Prices can be fair, wildly inflated, or suspiciously low, but the buyer should get a visible warning before paying. The best current warning surface is Pirate Treasure Delusion's display-only coin-message route, because it can already paint Piastre or Guinea tooltip text without changing inventory.

## Non-Goals

- No hidden public-server trading.
- No item duplication, silent grants, or direct save editing.
- No automatic storage writes until ownership, authority, and save/reload behavior are proven.
- No cross-player sale path without host and participant consent.
- No release package that requires Pirate Treasure Delusion as a hard dependency until the integration route is proven and documented.

## Proposed Player Flow

1. Player places or enables a TradeNetwork Drowned Merchant at a campfire/trade outpost area.
2. Player chooses a connected box or storage group as the merchant's stock source.
3. Player marks individual item stacks as listed, chooses quantity, and chooses price.
4. Other trusted players can view those listings through the drowned merchant/trade network UI.
5. If a price is far above or below a baseline, the buyer sees a PTD coin-message warning before purchase.
6. A completed sale enters the Drowned Trade Network transfer queue.
7. The authoritative server processes no more than one Drowned Trade Network transfer operation per second, regardless of queue length.
8. A completed transfer removes the listed item exactly once, charges the buyer exactly once, and records or pays out the seller exactly once.

This is the desired design, not a proven implementation route.

## Transfer Queue Policy

Player Merchant Network transfers should be relatively rapid without being instant-burst. The design limit is one server-authoritative transfer operation per second, no matter how long the queue is.

A transfer operation can be one listed stack, one cargo crate or box, one equipment item, one delivered salvage entry, or one seller payout record. Failed operations should mark the listing stale and stop safely instead of retrying forever.

The queue needs fairness rules before implementation:

- Round-robin between campfires or market sources so one seller cannot clog the network.
- Require buyer reconfirmation if price, quantity, source box, ownership, or listing state changes while queued.
- Fail closed on missing source item, missing box, full destination inventory, disconnected player, or unclear authority.
- Keep direct sailing valuable for bulk, urgent, negotiated, or guaranteed cargo transfers.

## Evidence Gates

The feature remains blocked until each gate has local proof:

- Campfire and box relationship: prove which runtime objects link a campfire, placed boxes, storage ownership, and nearby trader booths.
- Read-only stock listing: prove the mod can list box contents without moving, reserving, granting, or changing items.
- Listing ownership: prove who owns a listing, who can cancel it, and whether the host or client owns the authoritative state.
- Item reservation: prove whether listed goods can be safely reserved, or whether the first release must avoid reservation and only support immediate local sales.
- Price source: define owner-set price fields, baseline comparator price, high/low warning thresholds, and currency type.
- Buyer warning: prove a TradeNetwork-supplied `CurrencyLoreMarketState.txt` direct message can trigger PTD display-only warning text without inventory writes.
- Transaction authority: prove buyer currency removal, seller payout, item removal, and delivered result are host/server authoritative or otherwise safe in private co-op.
- Transfer queue: prove the one-operation-per-second server cap, queue fairness, stale-entry handling, and safe failure behavior.
- Anti-dupe and loss: prove disconnect, cancel, insufficient funds, full inventory, box moved/destroyed, and duplicate-stack cases cannot duplicate or eat items.
- Save/reload: prove in-progress listings, sold listings, reserved items, payouts, and removed storage boxes survive save/reload or fail closed.
- Uninstall: prove disabling TradeNetwork leaves boxes, items, currency, and save state understandable and recoverable.

## PTD Warning Candidate

Pirate Treasure Delusion already has a connected-mod direct message route:

```text
provider=TradeNetwork
state=rareOffering
offeringName=Player Merchant Listing
directMessage=The coin smells a trap in this price.
timeRemaining=before you pay
```

Current status:

- `local-confirmed`: PTD can read `Scripts/CurrencyLoreMarketState.txt` and paint a direct message supplied by another mod during the Whale/PTD bridge proof.
- `unverified`: TradeNetwork has not written its own warning state file yet.
- `unverified`: The warning has not been tied to a TradeNetwork listing, price threshold, or buyer confirmation flow.

Suggested warning states:

- `price_high`: price is far above the baseline. Message should tell the buyer the price is swollen before purchase.
- `price_low`: price is far below the baseline. Message should warn that a too-good price may be strange, stale, or bait.
- `seller_unknown`: listing owner or storage authority is unclear. Sale should block, not merely warn.
- `listing_changed`: price, quantity, or source stack changed after the buyer opened the listing. Sale should refresh and require a new confirmation.

## First Test Ladder

1. Static search for campfire, box, container, storage, ownership, trader booth, and trade UI object names.
2. Read-only scout near a placed campfire with boxes: list object names, owner-like fields, storage component fields, and booth/campfire proximity only.
3. Preview-only listing proof: write log output for fake listings from a known storage object without item movement.
4. PTD fake-warning proof: TradeNetwork writes a direct-message market state file and PTD displays a warning on a coin tooltip.
5. Local-only transaction rehearsal with fake data and no real inventory writes.
6. Real transaction proof only after Clay comparator, currency stack, ship inventory, save/reload, and authority gates are already passed.

## Release Shape

This should ship, if ever, as an optional TradeNetwork module:

- Module name: Drowned Trade Network Player Merchant.
- Default: off until evidence proves it safe enough.
- Audience: single-player or trusted private/co-op only.
- Dependency posture: PTD warning support is optional and display-only; TradeNetwork must fail closed if PTD is absent or the warning route is unavailable.
- Player-facing description must say that the module touches player storage, prices, currency flow, multiplayer behavior, and save state.
