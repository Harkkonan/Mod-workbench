# Galen's Old Contacts Design

## Story Premise

Doctor Galen remembers useful contacts from before the player's current
troubles. Instead of handing the player a cheat menu, he gives them letters of
introduction and a small purse of Piastre so they can establish a legitimate
supply line through People of Tortuga.

## Player-Facing Route

1. Talk to Doctor Galen.
2. Receive Letters of Favor and Piastre.
3. Visit a Bounty Agent.
4. Turn in the Letters toward People of Tortuga reputation.
5. Reach People of Tortuga Level 2.
6. Buy `Merchant Contract: Food` and/or `Merchant Contract: Natural Resources`
   from the People of Tortuga Provisioner.
7. Build the chosen merchant at the base.
8. Use Piastre to buy food or resource shipments.

## Balance Rationale

Balanced edition:

- `10x Letter of Favor`
- `500` Piastre

This is intended to reach the first useful People of Tortuga merchant-contract
gate if local data confirms that each Letter of Favor is worth `10` reputation
and Level 2 requires `100` reputation.

Optional generous edition:

- `10x Letter of Favor`
- `2000` Piastre

The generous version is for players who want the original larger starter purse.
It should remain a separate variant so the default route does not overfund the
opening economy.

## Why People of Tortuga

The default design targets People of Tortuga because the intended payoff is the
Food and Natural Resources merchant-contract economy. Smugglers, Brethren, and
Rogue Buccaneers should not be accelerated unless local evidence proves one of
them is required for this specific market-start path.

## Exclusions

- No Animal Products in the default route. Treat that as a separate Rogue
  Buccaneers Level 2 contract unless local data proves otherwise.
- No hidden market permit unless local assets prove that a permit exists and is
  required.
- No direct reputation edits.
- No direct wallet edits.
- No direct save edits.
- No public implementation through unproven UE4SS hooks.

## Player Tone

The route should feel like Galen calling in old contacts. Good text should sound
like a grounded favor, not a debug command.

Example tone:

```text
I remember a few people in Tortuga who still owe me a courtesy.
These letters should get you taken seriously at the Bounty Agent's desk.
Use the coin carefully; it should be enough to start a proper supply line.
```
