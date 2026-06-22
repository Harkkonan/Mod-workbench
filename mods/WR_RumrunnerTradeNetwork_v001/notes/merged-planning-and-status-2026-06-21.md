# Rumrunner Trade Network Merged Planning And Status

Date: 2026-06-21

Reviewer hat: Standards Reviewer / Release Gatekeeper

Evidence labels:

- `project-contributor-input`: Brian's direction that Pirate Treasure Delusion
  and TradeNetwork should become one mod.
- `local-confirmed`: repo docs, manifests, notes, and linked session summaries
  read from the existing folders.
- `unverified`: any future gameplay, package, authority, host-only, or
  transaction behavior not yet proven in a controlled session.

## Naming Decision

New folder:

```text
mods/WR_RumrunnerTradeNetwork_v001
```

Display name:

```text
Rumrunner Trade Network
```

Reason:

The name carries both halves of the merge. `Rumrunner` keeps the Pirate Treasure
Delusion Rum/false-treasure warning fantasy. `Trade Network` keeps the
TradeNetwork economy, Drowned merchant, player-market, and salvage direction.
The `WR_..._v001` technical ID follows the Workbench naming standard for a new
Workbench-owned route.

## Merge Interpretation

This merge does not mean the old folders are deleted, packaged, or code-moved
today.

For now:

- `mods/WR_RumrunnerTradeNetwork_v001` is the umbrella planning owner.
- `mods/PirateTreasureDelusion` remains the source evidence for display-only
  warning text, Rum Delusion, and host-only Rum/status feasibility.
- `mods/TradeNetwork` remains the source evidence for TradeOutpost, Clay,
  currency, Drowned merchant visuals, player merchant, and salvage design.

A later migration can move code or retire old route ownership after a dedicated
standards pass.

## In Process

### Combined Umbrella

- Status: in process.
- Current work: folder, README, current-state card, changelog, manifest, and
  merged planning note.
- Current risk: future chats may still find the old source folders first, so
  this folder points back to the old evidence paths instead of pretending the
  merge is complete.

### PTD Warning Voice

- Status: in process through `mods/PirateTreasureDelusion`.
- Current evidence: PTD v0.75.1 fixed the helper-scope blocker and preserved
  display-only safety, but visible paint still needed repeated cues and scans
  reached about 689 to 816 TextBlocks.
- Current host-only route: identify the active Rum long-effect/status
  display-text owner and prove `PTD_HOST_PROOF_RUM_TEXT` through a tiny
  display-text-only package.
- Current blocker: exact text owner, package route, solo proof, and two-client
  host-only proof are unverified.

### TradeOutpost Evidence Pipeline

- Status: in process through `mods/TradeNetwork`.
- Current evidence: TradeNetworkScout runtime-confirmed Clay, outpost, Piastre,
  Guinea, recipe, loot, and items-creator classes plus top-level fields.
- Current comparator: vanilla Natural Resources Clay order flow, including
  timed delivery and character Piastre consumption by project-owner observation.
- Current blocker: exact struct entries, package override behavior, duplicate
  currency stack behavior, ship inventory behavior, save/reload, and authority.

### Drowned Merchant Visual

- Status: in process as a lab harness through `mods/TradeNetwork`.
- Current evidence: v005 Resources mesh path completed without a new crash.
- Current blocker: the visible buyer body did not change, and the route remains
  a lab harness rather than an optional release module.

### Player Merchant Network

- Status: design-only, blocked pending evidence.
- Current concept: player-built Drowned Merchant listings from boxes connected
  to the same campfire or storage cluster.
- Current warning candidate: PTD coin messages for suspicious prices, changed
  listings, or stale listings.
- Current blocker: campfire/storage ownership, read-only listing preview, item
  reservation, buyer currency, seller payout, host/client authority, transfer
  queue, disconnect/failure handling, save/reload, uninstall, and consent.

### Immersive Salvage Network

- Status: design-only, blocked pending evidence.
- Current concept: finite timed listings from server-confirmed sunken NPC ships
  and eligible player ships.
- Current design limits: maximum 100 active entries, oldest entry removed on
  overflow, each entry expires after 28 in-game days, and refills only when the
  sunk-ship tally updates.
- Current blocker: server-side sunk-ship evidence, cargo/loot/part source,
  player-ship consent policy, world-time source, persistence, queue behavior,
  save/reload, and uninstall.

## Planned Work

1. Fake warning bridge proof:
   TradeNetwork writes a fake display-only warning state and PTD shows it on a
   coin tooltip. No real listing, price, item, currency, save, map, reward, or
   storage behavior changes.

2. PTD host-only Rum/status proof:
   Find the exact Rum/status display-text owner, record package provenance, run
   solo proof, then run two-client proof only if solo proof succeeds.

3. TradeNetwork progression scout:
   Use console-only `tns progress` with the same merchant UI open on comparison
   characters. Do not use Character Editor writes, progression triggers,
   inventory edits, save edits, or economy changes.

4. Exact-field expansion:
   Expand `RecipeCost`, `RecipeResult`, `LootData`, `RecipesLists`,
   `CraftInventoriesData`, and `OutputInventoryParams` for already-confirmed
   TradeOutpost targets.

5. Economy baselines:
   Run duplicate Piastre stack, ship inventory, delivered cargo, opened box, and
   save/reload baselines before changing stock or price data.

6. Throwaway package proof:
   Build one tiny Clay override proof only after exact fields are known. Treat
   it as package evidence, not a player-facing feature.

7. Player Merchant read-only discovery:
   Identify campfire, box/storage, ownership, and trader-booth relationships
   without listing, reserving, moving, granting, deleting, or changing items.

8. Player Merchant fake listing proof:
   Log fake listings from a known storage relationship and test price warning
   language before any real sale.

9. Fake transfer queue proof:
   Prove one operation per second, fairness, stale-entry handling, and safe
   failure with fake data before real buyer currency or seller payout exists.

10. Immersive Salvage read-only discovery:
    Identify ship-sink events, sunk-ship tally/state, cargo/loot/part data, and
    world-time/day counters before creating any salvage list.

11. Fake salvage list proof:
    Test a fake in-memory 100-entry list, oldest-entry overflow removal,
    28-day expiry, empty-list behavior, and queue handoff before persistent
    listings or inventory writes.

## Do Not Do Yet

- Do not move source code from PTD or TradeNetwork into this folder.
- Do not delete or retire the old folders.
- Do not create a combined runtime module.
- Do not create a combined pak or IoStore package.
- Do not create live player listings.
- Do not move, reserve, grant, delete, or change storage items.
- Do not charge buyers, pay sellers, merge stacks, top up stacks, or edit saves.
- Do not create salvage entries from real sunk ships.
- Do not use PTD warning text as a substitute for authority or ownership proof.

## First Safe Combined Test

The first safe combined test should prove the voice, not the economy:

```text
TradeNetwork fake warning state -> PTD display-only coin warning -> no mutation
```

Pass condition:

- A visible or locally logged PTD warning appears from TradeNetwork-supplied fake
  state.
- The test records no item, currency, save, price, storage, reward, map, listing,
  seller payout, buyer charge, or salvage mutation.
- If PTD is absent or the warning cannot be shown, the combined route fails
  closed rather than allowing a trade.
