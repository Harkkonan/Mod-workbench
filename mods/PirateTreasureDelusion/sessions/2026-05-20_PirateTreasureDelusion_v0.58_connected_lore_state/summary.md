# Pirate Treasure Delusion v0.58 Connected Lore State

Date: 2026-05-20

Session label: `ptd_v058_connected_lore_state`

Purpose:
Prepare PTD to consume a direct display-only lore line from a connected mod's
`CurrencyLoreMarketState.txt` file. The first intended provider is Every ship
is a Whale! v011.

Change:
- PTD now reads `provider=`, `message=`, `directMessage=`, `loreMessage=`, or
  `currencyLoreMessage=` from the market state file.
- When a direct message is present and the market state is not inactive, PTD
  uses it as the tooltip lore line.
- The normal PTD trigger gate, live-tooltip-only paint route,
  stop-after-first-paint behavior, and no-inventory-write posture remain intact.

Expected route:

```text
whale lore
ptd ping
ptd cockpit
ptd session ptd_v058_connected_lore_state
ptd triggers
ptd effects only if deliberately refreshing the proven status/effect gate
hover Piastre or Guinea
ptd piastre or ptd guinea
ptd config
ptd handoff
```

Pass criteria:
- PTD loads as `v0.58-connected-lore-state`.
- The tooltip amount remains readable.
- The tooltip appends `Every ship is a whale until sunrise.`
- PTD reports `currency_lore_last pool=direct-market-state` or logs
  `currency-lore direct-message`.
- PTD still reports `no_inventory_writes=true`.

Stop conditions:
- Direct message appears without the intended trigger gate.
- Any inventory, save, reward, price, item-data, or slot badge mutation appears.
- The line persists after the provider state is cleared and the tooltip is
  reopened.
- Windrose crashes or stalls badly.

Result:
Partial in-game pass, not a full connected-lore pass.

Observed route:

```text
ptd ping
ptd cockpit
ptd session ptd_v058_connected_lore_state
whale ping
whale cockpit
whale session v011 via Workbench bridge after the long session label jammed console input
ptd effects
ptd triggers
hover Guinea
ptd guinea
ptd handoff
whale handoff
Workbench Logs > Copy + Prepare Analysis
```

Evidence:
- PTD loaded as `v0.58-connected-lore-state`.
- The connected currency lore framework loaded with one valid theme:
  `currency_lore=loaded themes=1`.
- `ptd effects` found the current Conquistador status-effect UI signal:
  `effects reports=17 rows=5`.
- `ptd triggers` reported the current gate as allowed:
  `paint_gate required=true state=allowed allowed=true reason=trigger-observed`.
- The trigger evidence was status/effect UI text, not helmet identity:
  `source=status-effect-ui`, `status=Conquistador:|Conquistador:|Conquistador:`,
  and `helmet_identity observed=false source=not-run`.
- `ptd guinea` produced one display-only tooltip paint:
  `item=guinea target=1 roots=1 display_paints=1 icon_paints=0`.
- The treasure watch stopped after the first paint:
  `treasure_hunt=idle ... successes=1 last=painted-stop`.

Connected-lore result:
- The Whale-owned direct lore state was not proven in this run.
- Whale's handoff reported `Currency lore bridge: status=not-run`, so
  `whale lore` did not write `CurrencyLoreMarketState.txt`.
- PTD used a normal theme message instead of the Whale line:
  `pool=AmountTier:drowned_merchant_default:1.0.0` and
  `message=Kings have sailed for less.`
- No `direct-market-state` or `currency-lore direct-message` marker appeared
  in the copied log.

Outcome:
PTD v0.58 preserved the v0.56/v0.55 low-impact behavior: trigger-gated,
display-only, stop-after-first-paint tooltip painting still works with Guinea.
The specific Whale direct-message bridge remains pending until a run queues or
enters `whale lore` before the PTD tooltip paint.
