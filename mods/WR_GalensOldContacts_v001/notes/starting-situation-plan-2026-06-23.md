# Galen's Old Contacts Starting Situation Plan

Date: 2026-06-23

Evidence labels:

- `project-contributor-input`: contributor gameplay direction.
- `local-confirmed`: current repo docs and TradeNetwork evidence already read.
- `unverified`: exact faction, reputation, quest, dialogue, reward, inventory,
  and authority behavior.

## Plain-English Goal

The player should be able to start Windrose with a legitimate market-start
situation instead of spending hours doing basic gathering before the sailing and
trade game opens up.

The mod should feel like Galen using old contacts, not like a raw cheat menu.

## Proposed Story Shape

Galen says he remembers some of the player's old contacts. He can provide
letters of introduction and enough Piastre to help the player start a legitimate
People of Tortuga supply line.

The intended reward is:

- `10x Letter of Favor`;
- `500` Piastre in the balanced edition;
- optional `2000` Piastre in a generous edition;
- enough reputation paper to unlock People of Tortuga merchant-contract
  purchases if local data proves the Level 2 gate;
- no direct hidden save edits if a normal quest, reward, or turn-in route can do
  the same thing.

## Starting Options To Consider

### Option A - Letter Turn-In Pack

Galen gives existing Letter of Favor items. The player physically turns them in
to a Bounty Agent for People of Tortuga reputation.

Preferred if proven because it uses visible vanilla behavior.

Needs proof:

- exact item paths;
- exact People of Tortuga reputation result;
- exact amount needed to unlock Food and Natural Resources contracts;
- whether the turn-in is repeatable or can break progression.

### Option B - Galen Quest Reward

Galen gives a one-time quest reward that includes Letters of Favor and Piastre.

Good if the game already supports quest reward packages.

Needs proof:

- Galen dialogue/quest asset path;
- quest reward data path;
- Piastre grant route;
- Letter of Favor grant route;
- save/reload and one-time-only behavior.

### Option C - Direct Starter Situation

The mod directly sets the needed reputation or market unlock flag and grants
Piastre.

This is the riskiest route. Use only if the cleaner routes are impossible and
only after throwaway-save proof.

Needs proof:

- exact field;
- threshold;
- authority;
- duplicate-stack behavior;
- save/reload;
- uninstall and rollback story.

## Evidence Gates

Do not build until these are known:

1. Whether People of Tortuga Level 2 unlocks the markets the player needs.
2. The exact reputation threshold, permit, quest flag, recipe unlock, or
   progression state.
3. Galen dialogue, quest, or interaction asset path.
4. Existing Letter of Favor turn-in item paths.
5. Piastre grant path and stack behavior.
6. Whether the route works in single-player, listen-host, and dedicated-server
   contexts.
7. Whether the route can be one-time-only or player-selected without looping
   rewards.
8. Save/reload behavior after choosing the starting situation.
9. Uninstall or rollback expectations.

## In Process

- Mod workspace and planning docs.
- Safe design framing around Galen instead of direct mutation.
- Reuse of existing TradeNetwork Piastre and merchant evidence as context only.
- Galen main dialogue and Residents of Tortuga subgraph export review.
- Trade-contact, faction-sign, and TradeOutpost recipe lead mapping from current
  local dumps.

## Planned Next Research Pass

Export and inspect:

- trade-contact item data for Food, Resources, and Animals;
- faction-sign item data;
- faction-sign sell recipes for Civilians and Smugglers;
- trade-post `ReputationTrader`, `PlayerSells`, and `PlayerBuys` assets loaded
  while interacting with the player-facing bounty-agent route;
- trade-contact buy recipes;
- TradeOutpost recipe-unlock quest params;
- Residents of Tortuga and Smugglers faction quest params;
- any Provisioner or Bounty Agent data that references those assets.

Record every candidate as `candidate` until a local asset path, runtime object,
or gameplay session proves it.

## First Safe Test Shape

The first real test should be read-only:

1. Open a fresh or early character.
2. Record current reputation, market access, inventory, and Piastre state.
3. Inspect Galen and market UI routes without granting anything.
4. Confirm whether the desired merchant access is blocked by faction reputation,
   permit, quest, recipe, or progression state.
5. Save a session summary with exact names and unresolved gaps.

Only after that should a throwaway package or runtime helper be considered.

## Do Not Do Yet

- Do not set reputation directly.
- Do not grant Piastre directly.
- Do not fill the inventory with trophies or Letters of Favor.
- Do not edit saves.
- Do not fire quest or boss progression commands.
- Do not publish as a working mod.
- Do not claim People of Tortuga Level 2 is the right gate until proven.

## Player-Facing Balance Notes

The mod should skip the part that feels like repeated starter gathering, not all
of Windrose progression.

Good start:

- enough reputation paper to buy Food or Natural Resources merchant contracts;
- enough Piastre for early contracts and first supply orders;
- still has to sail, choose orders, manage cargo, and discover the world.

Too much:

- max reputation;
- unlimited money;
- all markets unlocked with no visible story;
- free bulk resources delivered directly into inventory.
