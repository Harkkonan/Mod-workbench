# CurrencyLoreTooltipFramework

This folder controls the optional lore line shown beside the visible Piastre or Guinea tooltip amount.

The Lua hook still edits only the live tooltip text. It does not change inventory, save data, exchange rates, prices, or item definitions.

## Files

- `settings.json` controls the framework and active theme list.
- `themes/false_treasure_directions.json` is the built-in funny treasure-directions module, labeled "Life of a Drunken saylur! Rum cycle."
- `themes/rum_delusion_default.json` is the base Rum Delusion timed-buff theme.
- `themes/drowned_merchant_default.json` is the built-in saltwater market theme.
- `themes/harbor_ledger.json` is a practical community-theme example.
- `CurrencyLoreMarketState.txt`, if used, lives beside `main.lua` in the `Scripts` folder.

The older `CurrencyLoreTooltipMessages.json` file is still understood as a legacy fallback if `settings.json` is missing.

## Enable Or Disable

Set `"enabled": false` in `settings.json`, or set `ENABLE_CURRENCY_LORE_MESSAGES=false` in `config.txt`.

`config.txt` is the hard safety switch. If either file disables the framework, the tooltip falls back to the original visible amount text.

## Add A Theme

1. Copy `themes/harbor_ledger.json`.
2. Rename the file to a safe id, such as `my_harbor_theme.json`.
3. Set `"themeId": "my_harbor_theme"`.
4. Put your name or handle in `"author"`.
5. Add the id to `settings.json`:

```json
"activeThemeIds": [
  "false_treasure_directions",
  "rum_delusion_default",
  "drowned_merchant_default",
  "my_harbor_theme"
]
```

Theme ids may use letters, numbers, hyphens, and underscores. Do not use slashes or `..`.

PTD v0.69 also sets `CURRENCY_LORE_ACTIVE_THEME_IDS` in `config.txt` so the
current Rum Delusion test does not depend on a local ignored `settings.json`.
Clear that config value only when deliberately testing a custom local theme list.

`false_treasure_directions` has a higher theme priority than the base Rum
Delusion pack so the v0.69 test can prove the new module wins message
selection. Its lines are fake directions only; they do not create treasure,
map markers, dig spots, rewards, or save data.

## Message Pools

Supported pools:

- `generic`
- `rumDelusion`
- `piastre`
- `guinea`
- `mixed`
- `zero`
- `low`
- `modest`
- `comfortable`
- `wealthy`
- `absurd`
- `marketOpeningSoon`
- `marketActive`
- `rareOffering`
- `marketEndingSoon`

`rumDelusion` messages are preferred while PTD's local Rum Delusion timed buff
is active. Those messages should use `"priority": "TimedBuff"` and may require
`"localTimedBuffState": ["Active"]`. Outside the local timed-buff window, normal
currency, amount-tier, and market messages remain the fallback.

v0.66.1 also keeps non-tier pools such as `rumDelusion` from inheriting default
amount-tier filters. If a TimedBuff message has no explicit `amountTiers`, it
can match any amount tier while its other currency and buff conditions match.

Pools can contain plain strings or message objects. Plain strings are easiest:

```json
"piastre": [
  "Silver pays the day."
]
```

Message objects allow weighting, cooldowns, tags, and conditions:

```json
{
  "id": "dockside_gold_warning",
  "text": "Gold changes the room.",
  "weight": 2,
  "priority": "CurrencySpecific",
  "currencyTypes": ["Guinea"],
  "cooldownSeconds": 45,
  "tags": ["gold", "merchant"]
}
```

Timed-buff message example:

```json
{
  "id": "rum_delusion_coin_whisper",
  "text": "The coin whispers from inside the rum.",
  "weight": 3,
  "priority": "TimedBuff",
  "currencyTypes": ["Piastre", "Guinea"],
  "conditions": {
    "localTimedBuffState": ["Active"]
  },
  "tags": ["rum_delusion", "talking_money"]
}
```

Timed-buff messages can also use an `activeWhen` block to target a part of the
local buff window, such as opening, middle, or late messages:

```json
"activeWhen": {
  "type": "localTimedBuff",
  "state": "Active",
  "remainingSecondsMin": 31,
  "remainingSecondsMax": 90
}
```

## Timing And Markets

Drowned Merchant integration is optional. If no market state is available, normal currency and amount-tier messages still work.

To force a market state for testing or for another mod, create `Scripts/CurrencyLoreMarketState.txt`:

```text
state=rareOffering
offeringName=Wreck-Born Compass
timeRemaining=01:30
```

Connected mods may provide one direct display-only line:

```text
provider=WR_EveryShipIsAWhale
state=rareOffering
offeringName=Every ship is a Whale
message=Every ship is a whale until sunrise.
timeRemaining=until sunrise
```

PTD still only changes live tooltip text through the normal trigger-gated paint
route. This file does not change real currency, prices, rewards, saves, item
data, or inventory.

Supported states:

- `inactive`
- `openingSoon`
- `active`
- `rareOffering`
- `endingSoon`

You can also add simple local-time windows to `settings.json` or a theme:

```json
"marketWindows": [
  {
    "state": "openingSoon",
    "startLocal": "19:55",
    "endLocal": "20:00",
    "offeringName": "Night Tide"
  }
]
```

Unsupported future conditions, such as game region or game time-of-day, are ignored safely unless a message explicitly requires them.

## Placeholders

Supported placeholders:

- `{currency}`
- `{amount}`
- `{piastre}`
- `{guinea}`
- `{offering}`
- `{timeRemaining}`
- `{merchant}`
- `{marketState}`
- `{buff}`
- `{buffName}`
- `{remaining}`
- `{remainingSeconds}`

Broken or unknown placeholders are removed instead of shown raw.

## Tone Guide

Keep messages short. The default maximum is 80 characters.

Good tone:

- salt, tide, trade, debts, wrecks, ledgers, old coin, superstition
- dangerous bargains and dockside rumor
- practical merchant speech

Avoid:

- modern slang
- jokes about UI or mods
- long explanations
- exact currency exchange-rate claims unless another system provides that data

Community themes should credit their author in `"author"` and keep `"description"` clear enough that players understand the intended tone.
