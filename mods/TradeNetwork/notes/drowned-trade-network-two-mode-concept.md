# Drowned Trade Network Two-Mode Concept

Date: 2026-05-22

Status: design-only, blocked pending evidence

Evidence label: `project-contributor-input` for Brian's design direction. This is not `local-confirmed` game behavior.

## Concept

Drowned Trade Network is the umbrella release concept for TradeNetwork's Drowned Merchant features. It should support two clear optional modes:

1. Player Merchant Network: deliberate campfire-to-campfire trade from player-owned boxes.
2. Immersive Salvage Network: finite timed salvage listings created only from server-confirmed sunken NPC and player ships.

The two modes solve different problems. Player Merchant Network is for intentional trade. Immersive Salvage Network is for world-driven, limited, strange market stock. Both must stay private/co-op, transparent, and server-authoritative before any release.

The Drowned Merchant visual module is the presentation layer for these modes, not a third economy mode by itself.

## Shared Transfer Rule

Transfers should feel relatively rapid, but never burst all at once.

Design rule:

```text
No more than one Drowned Trade Network transfer operation may be processed per second by the authoritative server, regardless of queue length.
```

A transfer operation should mean one meaningful marketplace action, not necessarily one single item:

- one listed stack
- one cargo crate or box
- one equipment item
- one salvage entry
- one seller payout record

This cap is meant to reduce duplicate-item risk, save churn, co-op desync, and queue abuse. It also gives the Drowned Network a believable rhythm: fast enough to be useful, but still a routed service.

Suggested fairness rules:

- Round-robin between campfires or market sources when more than one source has queued transfers.
- Failed transfers should mark the listing stale and stop, not retry forever.
- If a listing changes while queued, the buyer must reconfirm.
- Full inventory, missing source box, missing item stack, disconnected player, or changed ownership should fail closed.

## Mode 1: Player Merchant Network

Purpose: let a player-built Drowned Merchant sell selected goods from boxes connected to the same campfire or storage cluster.

Design shape:

- Seller chooses a campfire market.
- Seller chooses connected boxes or storage groups.
- Seller lists item stacks, quantities, and prices.
- Buyer purchases through the Drowned Merchant network.
- PTD coin messages warn about suspicious prices or changed listings.
- Transfer queue moves the bought item to the buyer's campfire, merchant pickup point, or proven output inventory.
- Seller payout is queued or recorded after buyer currency is charged.

Balance role:

- Best for intentional player-to-player trade.
- Useful for small or medium transfers.
- Should not silently move entire bases worth of storage.
- Should not replace direct shipping for bulk, urgent, negotiated, or guaranteed cargo.

## Mode 2: Immersive Salvage Network

Purpose: make the Drowned Network feel like a haunted salvage market fed by the sea, not an infinite store.

Design shape:

- Only server-confirmed sunken NPC ships and eligible player ships can add salvage.
- Each sunk ship can add a finite number of salvage entries based on proven loot/cargo/ship-part evidence.
- The market list has a maximum of `100` active salvage entries.
- If the list is already at `100`, adding a new entry removes the oldest active entry first.
- Each salvage entry expires after `28` in-game days.
- Purchased entries are removed from the list.
- If all entries are bought, the market stays empty until the server records more sunken ships.

Balance role:

- Best for opportunistic finds and world flavor.
- Stock is finite, timed, and world-earned.
- Buyers cannot force a refill except by playing the world and sinking ships.
- Direct sailing remains the better route for planned trade, bulk transfer, and guaranteed delivery.

## Required Server Evidence

Both modes depend on server or host authority evidence before implementation:

- Identify the authoritative server-side event or state change when an NPC ship sinks.
- Identify the authoritative server-side event or state change when a player ship sinks.
- Determine whether player-ship salvage should be opt-in, host-only, faction-only, or disabled by default.
- Identify ship cargo/loot/part data that can safely become salvage entries.
- Identify world time or in-game day counters for the `28` day expiry rule.
- Identify a safe state store for the active network list, queue, expiry timestamps, seller payouts, and stale entries.
- Prove save/reload persistence and uninstall behavior.

## PTD Warning Role

Pirate Treasure Delusion remains the preferred display-only warning layer:

- Player Merchant high price: warn before purchase.
- Player Merchant low price: warn before purchase.
- Listing changed: warn and require reconfirmation.
- Salvage about to expire: warn that the tide is taking it.
- Salvage source uncertain: block, not warn.
- Queue busy: warn that the network is backed up.

PTD does not own the market, item transfer, or currency logic. It is only the coin-message voice for warnings when the TradeNetwork authority checks already allow the buyer to proceed.

## Release Posture

Drowned Trade Network should release, if ever, with clear module choices:

- Drowned Merchant Visual: optional presentation layer.
- Player Merchant Network: optional intentional trade mode.
- Immersive Salvage Network: optional world-fed salvage mode.

The release package must make these choices obvious and removable. Both economy modes stay default-off until local evidence proves storage, transaction, queue, authority, save/reload, uninstall, and consent behavior.
