# Every ship is a Whale! v011 Currency Lore State Bridge

Date: 2026-05-20

Session label: `v011`

Note:
The original long label `boarding_v011_lore_state_bridge` jammed the in-game
console entry field. Use `whale session v011` for cockpit guidance and live
tests.

Purpose:
Prepare and test the first safe Whale/PTD integration slice. Whale should write
a display-only currency lore state for Pirate Treasure Delusion, and PTD should
show the Whale boarding line on a Piastre or Guinea tooltip without changing
currency, inventory, prices, rewards, saves, or item data.

Change:
- Added `v011-currency-lore-state-bridge`.
- Added `whale lore`.
- Added `whale lore-clear`.
- Added a Whale-owned state-file guard so clear skips when another provider
  owns `CurrencyLoreMarketState.txt`.
- Kept the real reward multiplier behind the existing tracked Piastre slot gate.

Expected route:

```text
whale ping
whale cockpit
whale session v011
whale lore
ptd cockpit
ptd triggers
ptd effects only if deliberately refreshing the proven status/effect gate
hover Piastre or Guinea
ptd piastre or ptd guinea
whale lore-clear
whale handoff
ptd handoff
Workbench Logs > Copy + Prepare Analysis
```

Pass criteria:
- Whale logs `currency-lore-state written`.
- PTD logs `currency_lore_last pool=direct-market-state` or equivalent
  `currency-lore direct-message` evidence.
- Visible Piastre/Guinea tooltip keeps the real amount readable and appends:
  `Every ship is a whale until sunrise.`
- PTD still logs `no_inventory_writes=true`.
- No `REWARD-DETECTED`, `grant-success`, inventory write, save edit, crash, or
  slot badge paint occurs during this lore-only pass.

Stop conditions:
- PTD state-file path is missing or write fails.
- PTD displays the line without the intended trigger gate.
- Any inventory, save, price, reward, or slot badge mutation appears.
- Windrose crashes, stalls badly, or a new crash dump appears.

Result:
Partial in-game pass, bridge write not yet tested.

Observed route:

```text
whale ping
whale cockpit
whale session v011 via Workbench bridge
whale handoff
```

Evidence:
- Whale loaded as `v011-currency-lore-state-bridge`.
- The dashboard bridge was active and watching.
- The short session command succeeded through the Workbench bridge:
  `last=whale session v011 result=ok:session-set`.
- Whale handoff completed with `session=v011`.

Not proven:
- `whale lore` did not run in this copied log.
- Whale reported `Currency lore bridge: status=not-run result=<none>`.
- No `currency-lore-state written` marker appeared.
- No PTD `direct-market-state` or `currency-lore direct-message` marker
  appeared.
- No `whale discover`, `whale ui`, `whale arm`, reward tracking, or grant path
  was tested.

Outcome:
The v011 mod loaded and the short session label works. The actual PTD state-file
bridge remains pending. The next focused test should queue or enter
`whale lore`, confirm the state write, then run the PTD trigger/tooltip route.
