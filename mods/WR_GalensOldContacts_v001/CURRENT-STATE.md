# Galen's Old Contacts Current State

Created: 2026-06-23
Evidence label: `project-contributor-input` for the starting-situation goal;
`local-confirmed` only for existing repo docs and linked TradeNetwork session
summaries.

## Current Truth

- Current folder: `mods/WR_GalensOldContacts_v001`
- Display name: Galen's Old Contacts - Market Start
- Technical ID: `WR_GalensOldContacts_v001`
- Release state: `lab`
- Evidence confidence: `candidate`
- Installable now: no
- Package-ready now: no
- Current milestone: TradePost and ItemsCreator export review

This is a starting-situation mod concept. It should give the player a
story-backed way to start closer to sailing and market supply orders instead of
forcing several hours of basic material gathering.

## Desired Player Outcome

- Galen offers old contacts near the start.
- The player chooses a legitimate People of Tortuga market-start route.
- The route gets the player to People of Tortuga Level 2 if local evidence
  proves that this is the Food/Natural Resources merchant-contract gate.
- The balanced route gives `10x Letter of Favor` and `500` Piastre if local
  item/reward data proves those grants.
- A generous variant may give `10x Letter of Favor` and `2000` Piastre.
- The mod uses existing Bounty Agent, Provisioner, quest, dialogue, item, or
  reward systems if those systems can be proven.

## What Is Unknown

- Whether People of Tortuga Level 2 is the actual Food/Natural Resources
  merchant-contract gate.
- Whether the gate also needs a permit, quest flag, recipe unlock, TradeOutpost
  progression state, or some combination.
- Which exact ItemsCreator recipe lists sit behind the Civilians and Smugglers
  `PlayerBuys_02`, `PlayerSells`, and `PlayerSells_02` trade-post assets.
- Which exact Galen dialogue branch, subgraph node, or quest step should be
  changed.
- Which Letter of Favor item asset or row safely raises the right reputation.
- Whether a `500` or `2000` Piastre grant can be done through a normal
  quest/reward path.
- Which inventory stack receives Piastre and how duplicate stacks behave.
- Whether the route is client-only, host-owned, or dedicated-server authoritative.
- How save/reload and uninstall should behave.

## Current Safe Route

Start with read-only discovery and documentation.

Do not build a package, edit saves, grant currency, grant items, set reputation,
or alter quest state until the exact game systems are known and a throwaway-save
test plan exists.

## Next Safe Step

Find and record exact candidate assets for:

1. ItemsCreator assets for Civilians and Smugglers `PlayerBuys_02`,
   `PlayerSells`, and `PlayerSells_02`.
2. Trade contact buy-recipe data.
3. Faction sign sell-recipe data.
4. People of Tortuga or Smugglers faction/reputation records.
5. Food and Natural Resources merchant-contract unlock requirements.
6. Galen branch or subgraph insertion point for a one-time reward.
7. Piastre quest/reward grant path.

## Safety Position

This mod is save-risk and progression-risk by nature. It stays lab-only until a
controlled gameplay session proves the intended behavior and rollback story.
