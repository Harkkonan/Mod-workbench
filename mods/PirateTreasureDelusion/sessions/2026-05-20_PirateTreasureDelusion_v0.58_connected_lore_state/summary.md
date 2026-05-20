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
Pass for the display-only Whale connected-lore bridge.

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
whale lore
hover Piastre
ptd piastre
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
- Whale later wrote the direct lore state:
  `currency-lore-state written ... state=rareOffering offering=Every ship is a Whale message=Every ship is a whale until sunrise.`
- `ptd piastre` then used the connected lore line with the trigger gate still
  allowed:
  `paint-gate allowed ... reason=trigger-observed target=piastre`.
- PTD found two Piastre tooltip roots and painted both visible amount TextBlocks:
  `target-tooltip-root 01 item=piastre`,
  `target-tooltip-root 02 item=piastre`, and
  `display-paint complete painted=2`.
- The painted text stayed readable and appended the Whale line:
  `9,999 - Every ship is a whale until sunrise.` and
  `1,948 - Every ship is a whale until sunrise.`
- PTD handoff reported:
  `last_result=item=piastre_target=2_roots=2_display_paints=2_icon_paints=0 paint_gate=allowed`.
- PTD status reported the connected-lore source:
  `pool=direct-market-state id=WR_EveryShipIsAWhale message=Every ship is a whale until sunrise.`
- The paint pass stayed display-only:
  `ui scout mode=guarded-display-and-slot-paint target=piastre no_inventory_writes=true`
  and `icon-count-paint skipped reason=disabled`.

Connected-lore result:
- Confirmed. Whale v011 wrote the state file, and PTD v0.58 consumed it through
  the `direct-market-state` pool during a trigger-gated Piastre tooltip paint.
- This did not arm Whale, track a reward, grant Piastre, edit saves, change
  prices, change item data, or paint inventory slot badges.
- The earlier Guinea result remains useful as a normal-theme control from the
  same loaded PTD build.

Outcome:
PTD v0.58 is runtime-confirmed for the first Whale/PTD display-only lore bridge:
Whale can hand PTD a short temporary lore line, and PTD can show it on the
Piastre tooltip through the existing status/effect gate without inventory or
save mutation. This still does not prove direct helmet identity or Whale's real
boarding reward grant path.

Follow-up validation:
- Time: 2026-05-20 12:17-12:23 local log time.
- Loaded builds: Whale `v013-ui-count-parser-guard`; PTD
  `v0.58-connected-lore-state`.
- Session label: `lore_retry`.
- Whale wrote the direct lore state through `whale lore`:
  `currency-lore-state written ... provider=WR_EveryShipIsAWhale ...
  message=Every ship is a whale until sunrise.`
- The first PTD attempt correctly stayed blocked because the trigger had not
  been refreshed:
  `paint-gate blocked ... reason=trigger-not-observed target=piastre`.
- After `ptd stop`, opening Character Info, and running `ptd effects`, PTD
  observed the status/effect trigger with `effects reports=32 rows=11` and
  `status=Conquistador:|Conquistador:` plus the 15% damage-resistance
  description.
- Final handoff reported:
  `last_result=item=piastre target=2 roots=2 display_paints=2 icon_paints=0`,
  `paint_gate required=true state=allowed allowed=true`, and
  `currency_lore=loaded ... pool=direct-market-state id=WR_EveryShipIsAWhale
  message=Every ship is a whale until sunrise.`
- The visible tooltip amount in this pass was `10`, and the display-only text
  became `10 - Every ship is a whale until sunrise.` on the live tooltip text.
- No `tonumber` Lua error, fatal, crash, reward grant, inventory write, save
  mutation, slot badge paint, or `whale arm` marker appeared in the copied log.
- This follow-up did not run `whale ui` or `whale ui 10`, so it revalidates
  the Whale-to-PTD lore bridge but does not prove the Whale v013 UI count
  parser guard.

v014 follow-up validation:
- Time: 2026-05-20 13:26-13:36 local log time.
- Loaded builds: Whale `v014-ui-scout-disabled-after-repeat-crash`; PTD
  `v0.58-connected-lore-state`.
- Whale v014 confirmed that `whale ui` is now a disabled crash-evidence marker:
  `ui-currency-scout skipped reason=disabled-after-repeat-crash` and
  `result=disabled-after-repeat-crash`.
- Post-pass checks found `0` occurrences of
  `ui-currency-class begin class=TextBlock` in both the Whale file log and the
  current UE4SS log, so the retired live TextBlock scan did not start.
- Whale `whale lore` wrote the direct PTD message
  `Every ship is a whale until sunrise.`
- PTD session `whale_v014` observed the existing status/effect gate through
  `ptd effects`: `effects reports=25 rows=7` and
  `trigger target=conquistador_helmet observed=true source=status-effect-ui`.
- PTD `ptd triggers` reported
  `paint_gate required=true state=allowed allowed=true reason=trigger-observed`.
- PTD `ptd piastre` painted one visible Piastre tooltip root:
  `item=piastre target=1 roots=1 display_paints=1 icon_paints=0`.
- The low-impact watch stopped after the first paint:
  `treasure-hunt disarmed reason=painted target=piastre successes=1`.
- PTD status reported the connected lore source:
  `pool=direct-market-state id=WR_EveryShipIsAWhale message=Every ship is a whale until sunrise.`
- The pass stayed display-only:
  `ui scout mode=guarded-display-and-slot-paint target=piastre no_inventory_writes=true`
  and `icon-count-paint skipped reason=disabled`.
- Player observation: in windowed mode, while the Piastre tooltip was showing
  the correct Whale line, Alt+Tab away and back left the tooltip visually
  attached to the mouse until `Esc` closed/refreshed the Windrose console UI.
  This is recorded as a window-focus/stale-hover UI observation, not as
  evidence that PTD persisted item text. It should be retested only if it
  survives `Esc`, paints the wrong item, causes lag/crash, or repeats after the
  stop-after-first-paint watch has disarmed.
