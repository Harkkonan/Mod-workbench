# Rumrunner Trade Network

Rumrunner Trade Network is the new umbrella workspace for combining Pirate
Treasure Delusion and TradeNetwork into one Windrose mod concept.

Technical folder: `mods/WR_RumrunnerTradeNetwork_v001`

This is not an installable gameplay mod yet. It is a planning and evidence
folder that says what the merged mod is supposed to become, what is already in
process, and what still needs proof before any source, staged files, or package
work should happen.

## Purpose

The combined idea is a pirate-flavored private trade network:

- TradeNetwork provides the merchant, trade outpost, player listing, currency,
  and salvage economy direction.
- Pirate Treasure Delusion provides the display-only Rum/coin warning voice:
  money can talk, lie, warn, or smell a trap without changing real inventory,
  prices, saves, rewards, or map state.

The combined player fantasy is not "spawn free treasure." It is a strange
Rumrunner network where Drowned merchants, trader booths, campfire storage, and
sunken-ship salvage can eventually be tied together with visible buyer warnings
and strict safety gates.

## Current State

- Release state: `lab`
- Evidence confidence: `candidate`
- Installable now: no
- Package-ready now: no
- Current milestone: merged planning and evidence ownership
- Old source evidence folders:
  - `mods/PirateTreasureDelusion`
  - `mods/TradeNetwork`

The old folders are still important evidence. Do not delete or rewrite them as
part of this merge. Treat this folder as the new umbrella plan until a later
dedicated migration moves code, manifests, bridge commands, or runtime modules.

## In Process

- Combined mod framing: this folder now owns the merged concept, name, scope,
  safety posture, and planned/in-process list.
- PTD Rum/status warning research: PTD is pursuing a host/server-first
  feasibility route for `PTD_HOST_PROOF_RUM_TEXT` on the active Rum Bottle
  long-effect/status tooltip.
- PTD display-only coin warnings: PTD has lab/scout evidence for display-only
  Piastre tooltip messages gated by Rum Delusion, but first-attempt reliability
  and scan cost remain unresolved.
- TradeOutpost evidence pipeline: TradeNetwork has runtime-confirmed Clay,
  outpost, and currency classes plus top-level fields, but exact struct entries,
  duplicate-stack behavior, save/reload, and authority are unresolved.
- Clay vanilla comparator: TradeNetwork has local baseline evidence for the
  Natural Resources Clay order flow, including timed delivery and character
  Piastre consumption by project-owner observation.
- Drowned Merchant visual module: TradeNetwork has a lab harness for booth
  buyer visuals. The v005 Resources pass did not crash, but it also did not
  visibly change the buyer body, so it is not a visual success yet.
- Drowned Trade Network mode design: Player Merchant Network and Immersive
  Salvage Network are defined as design-only optional modes blocked behind
  storage, ship-sink, queue, authority, save/reload, uninstall, and consent
  proof.

## Planned

1. Prove the fake warning bridge inside the combined concept: TradeNetwork
   writes a display-only market warning state and PTD shows a coin warning with
   no item, currency, save, or price mutation.
2. Continue the PTD host-only Rum/status proof: find the exact display-text
   owner, build a tiny display-text-only proof package, run solo proof first,
   and only later run a two-client host-only proof.
3. Run the TradeNetwork progression/unlock comparison scout with console-only
   `tns` commands and no save edits or economy changes.
4. Expand exact fields for Clay, TradeOutpost, Piastre, Guinea, loot, recipe,
   items-creator, craft inventory, and output inventory targets.
5. Run duplicate Piastre stack, ship inventory, and save/reload baselines with
   no economy package installed.
6. Build one throwaway Clay override proof only after exact fields are known.
   That proof is packaging evidence, not a player-facing feature.
7. For Player Merchant Network, prove campfire, box/storage, ownership, and
   trader-booth relationships with read-only scouts before any listing or
   transaction work.
8. For Player Merchant Network, build a preview-only listing proof that logs
   fake listings without moving, reserving, granting, deleting, or changing
   items.
9. For Immersive Salvage Network, identify server-confirmed sunk-ship events,
   cargo/loot/part sources, and world-time/day counters before any salvage
   list exists.
10. Test the one-operation-per-second transfer queue using fake data before any
    real buyer currency, seller payout, item movement, or persistent listing
    state.
11. Keep all economy modes default-off until authority, save/reload, uninstall,
    failure, and private/co-op consent behavior are proven.

## Safety Boundaries

- No direct save editing.
- No hidden public-server trade or advantage.
- No item duplication, silent grants, or direct inventory writes.
- No live player-storage listing or transaction writes until read-only storage
  proof, authority proof, failure handling, save/reload, and uninstall proof
  exist.
- No sunk-ship salvage listings until server-side ship-sink evidence and
  consent policy are proven.
- No Rum duration, stat, health, inventory, currency, status ownership, reward,
  or map changes for the PTD host-only text proof.
- PTD warning text is optional and display-only. TradeNetwork must fail closed
  if a warning, ownership, or authority check is missing.

## How It Works Today

It does not change the game today.

This folder currently contains only documentation and manifest metadata. The
`source`, `stage`, and `dist` folders are placeholders. No runtime module or
pak/IoStore package has been created for this combined mod yet.

## Evidence Sources

Start with:

- `mods/WR_RumrunnerTradeNetwork_v001/CURRENT-STATE.md`
- `mods/WR_RumrunnerTradeNetwork_v001/notes/merged-planning-and-status-2026-06-21.md`
- `mods/PirateTreasureDelusion/CURRENT-STATE.md`
- `mods/PirateTreasureDelusion/notes/host-only-route-research-2026-05-25.md`
- `mods/PirateTreasureDelusion/notes/known-working-paths.md`
- `mods/TradeNetwork/README.md`
- `mods/TradeNetwork/notes/tradeoutpost-evidence-matrix.md`
- `mods/TradeNetwork/notes/drowned-trade-network-two-mode-concept.md`
- `mods/TradeNetwork/notes/drowned-trade-network-player-merchant-design.md`

## Uninstall

There is nothing to uninstall from this combined folder yet because it installs
no files. Future uninstall rules must list every installed file in
`manifest/mod.json` before any test package is built.
