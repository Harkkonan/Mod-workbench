# Rumrunner Trade Network Current State

Created: 2026-06-21
Evidence label: `project-contributor-input` for Brian's merge direction;
`local-confirmed` only for source repo docs and linked session summaries read
from the existing mod folders.

## Current Truth

- Current folder: `mods/WR_RumrunnerTradeNetwork_v001`
- Display name: Rumrunner Trade Network
- Technical ID: `WR_RumrunnerTradeNetwork_v001`
- Release state: `lab`
- Evidence confidence: `candidate`
- Installable now: no
- Package-ready now: no
- Current milestone: merged planning and evidence ownership

Rumrunner Trade Network combines the Pirate Treasure Delusion warning/flavor
surface with the TradeNetwork economy, Drowned merchant, player-market, and
salvage concepts.

This folder does not contain gameplay code yet. It is the new umbrella planning
folder. The old PTD and TradeNetwork folders remain the source evidence until a
separate migration deliberately moves code or retires old routes.

## What Is In Process

- Combined identity and status docs are being established here.
- PTD is still proving whether the Rum/status text route can work as a
  host/server-first display-text package. The proof marker is
  `PTD_HOST_PROOF_RUM_TEXT`.
- PTD has display-only client-side coin-message scout evidence, but first
  visible attempt reliability and TextBlock scan cost are still unresolved.
- TradeNetwork is still an evidence-first TradeOutpost pipeline. Clay is the
  vanilla comparator for exact fields, packaging behavior, stacks, save/reload,
  and authority.
- TradeNetwork's Drowned Merchant visual route remains a lab harness. It is not
  a final public module and has not proven a visible body change yet.
- Player Merchant Network and Immersive Salvage Network are design-only optional
  modes blocked behind evidence gates.

## What Is Planned

- Fake TradeNetwork-to-PTD warning bridge proof with no real sale, no inventory
  write, and no price mutation.
- PTD host-only Rum/status solo proof, followed later by a two-client proof if
  solo proof succeeds.
- Console-only TradeNetworkScout progression/unlock comparison.
- Exact-field expansion for TradeOutpost cost/result/loot/list/output fields.
- Duplicate Piastre stack, ship inventory, and save/reload baselines before any
  economy package.
- Read-only campfire, box, storage, ownership, and trader-booth discovery for
  player merchant listings.
- Fake listing preview and fake transfer queue tests before real item movement.
- Read-only sunk-ship event, cargo/loot/part, and world-time discovery for
  immersive salvage.
- Fake in-memory 100-entry/28-day salvage list and one-operation-per-second
  queue proof before persistent listings or real inventory writes.

## Current Blockers

- No combined runtime module exists.
- No combined pak/IoStore package exists.
- No exact TradeOutpost editable struct entries are proven.
- No duplicate currency stack, save/reload, or host/client authority proof
  exists for the economy route.
- No read-only campfire/storage relationship proof exists for player merchant
  listings.
- No server-confirmed sunk-ship event or tally proof exists for salvage.
- No TradeNetwork-authored PTD warning state proof exists.
- PTD host-only viability is unverified until solo and later two-client package
  proof succeed.

## Safety Position

Treat this whole combined mod as lab-only. Do not create live listings, move
items, charge buyers, pay sellers, write saves, edit currency stacks, or create
salvage entries until the relevant read-only evidence and fake-data proofs pass.

PTD warning text is a warning layer, not authority. If the trade, ownership,
price, storage, or salvage authority check is unclear, the combined mod should
block the action rather than merely show a funny warning.

## Next Safe Step

The safest first merged proof is the fake warning bridge:

1. TradeNetwork writes a display-only warning state file with fake listing data.
2. PTD reads that warning and paints a Piastre or Guinea tooltip message.
3. The test confirms no item, currency, price, save, reward, map, storage, or
   real transaction behavior changed.

This proves the combined voice before touching the economy.
