# Galen's Old Contacts - Market Start

Galen's Old Contacts is a Windrose starting-situation mod concept.

Technical folder: `mods/WR_GalensOldContacts_v001`

This is not an installable mod yet. This folder is a lab planning and proof
workspace. It contains research targets, reports, and design notes only until
local asset paths and reward schemas are confirmed.

## Goal

Doctor Galen should offer the player a legitimate early-game route into the
normal People of Tortuga merchant-contract economy. The target is to skip the
worst starter gathering grind while preserving the visible Bounty Agent and
Provisioner gameplay loop.

Default target route:

1. Talk to Doctor Galen.
2. Receive faction-reputation paper and starter Piastre.
3. Turn the reputation paper in at a Bounty Agent.
4. Reach People of Tortuga Level 2.
5. Buy `Merchant Contract: Food` and/or `Merchant Contract: Natural Resources`
   from the People of Tortuga Provisioner.
6. Build the corresponding base merchant.
7. Start buying food or resource shipments with Piastre.

## Reward Targets

Balanced edition:

- `10x Letter of Favor`
- `500` Piastre

Optional generous edition:

- `10x Letter of Favor`
- `2000` Piastre

The project currently treats `Letter of Favor`, `Merchant Contract: Food`,
`Merchant Contract: Natural Resources`, and People of Tortuga Level 2 as
gameplay names. They are not valid Unreal asset paths until local dumps or
asset exports prove their exact paths or rows.

## Why Letters Instead Of Direct Reputation

The preferred route gives the player normal turn-in items and lets vanilla
systems perform the reputation change. That is safer and easier to explain than
hidden reputation edits, direct wallet mutation, or save patching.

Direct reputation, wallet, quest-state, or save mutation is blocked until exact
fields, thresholds, authority, save/reload behavior, and rollback behavior are
proven on a throwaway save.

## Current State

- Release state: `lab`
- Evidence confidence: `candidate`
- Installable now: no
- Package-ready now: no
- Current milestone: local discovery and proof targets
- Current implementation: none

## In Process

- Planning folder and manifest.
- Design route focused on Doctor Galen, People of Tortuga, Letters of Favor,
  merchant contracts, and Piastre.
- Local search script under `scripts/`.
- Local generated discovery reports under `reports/`. These reports are
  machine-local scratch output and are not committed.
- Local FModel export review for Galen's main dialogue graph and the
  Residents of Tortuga Galen subgraph.
- Mapping the proven trade-contact, faction-sign, and TradeOutpost recipe
  leads from the current UE4SS object dump.

## Planned

1. Export and inspect the trade contact, faction sign, and recipe data assets.
2. Confirm whether `DA_DID_Reputation_FactionSign_01` is the Letter of Favor
   item and what reputation each sell recipe grants.
3. Export and inspect the `ReputationTrader`, `PlayerSells`, and `PlayerBuys`
   trade-post assets that loaded during the bounty-agent interaction.
4. Confirm which faction route unlocks the desired merchant contracts:
   Residents of Tortuga, Smugglers, or another faction gate.
5. Identify exact People of Tortuga or Smugglers reputation thresholds,
   Provisioner sale rules, and any quest/recipe flags.
6. Identify the exact Galen branch or subgraph insertion point for a one-time
   old-contacts choice.
7. Decide whether a pak/IoStore data mod, Blueprint LogicMod, or UE4SS research
   helper is the safest prototype route.
8. Only after proof, create the smallest possible prototype plan.

## Exclusions

- No Animal Products by default. That belongs to a separate Rogue Buccaneers
  route unless local evidence proves otherwise.
- No Smugglers, Brethren, or Rogue Buccaneers rank acceleration in the default
  People of Tortuga starter route.
- No Quartermaster Reward Spawner or save patcher as the public v1 route.
- No broad vendor retuning.
- No guessed R5 class names, UFunction paths, DataAsset paths, quest assets, or
  dialogue assets.

## Related Files

- `DESIGN.md`
- `IMPLEMENTATION_NOTES.md`
- `PROOF_TARGETS.md`
- `reports/` local scratch output
- `scripts/run_market_start_searches.ps1`

## Uninstall

There is nothing to uninstall yet because this folder installs no files. Future
packages must list every installed file in `manifest/mod.json` before testing.
