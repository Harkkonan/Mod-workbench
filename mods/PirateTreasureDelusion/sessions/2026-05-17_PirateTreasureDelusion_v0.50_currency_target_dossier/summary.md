# Pirate Treasure Delusion v0.50 Currency Target Dossier

Reason:
Agent Edit produced a read-only Character Editor collection with enriched
inventory rows. The result strengthens PTD because the `9999` display value now
matches the researched max-stack metadata for both coin items.

Promoted evidence:
- Source collection: Agent Edit `windrose-collection-20260517-005007`.
- Collection scope: 3 saves, 3 characters, 424 inventory rows, 3 ships, 56
  progression rows, 596 fact rows, 3360 recipe rows, and 25 catalog files.
- Piastre appears as `DA_DID_Misc_CoinPiastre_T02`.
- Guinea appears as `DA_DID_Misc_CoinGuinea_T03`.
- Piastre item path:
  `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02`
- Guinea item path:
  `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03.DA_DID_Misc_CoinGuinea_T03`
- Both Piastre and Guinea were enriched with `maxStackSize=9999`.
- Coin rows appeared under player inventory modules, and Piastre also appeared
  under ship inventory.

Changes:
- Added `ptd currency`, which prints the promoted currency dossier in-game.
- Added `console-currency` markers and included them in `ptd handoff`.
- Added local config keys for the promoted item paths, confirmed max-stack
  values, and source research labels.
- Kept the no-console fallback on `F11`; `F12` remains reserved for Steam
  screenshots.
- Did not add save, inventory, stack, price, recipe, or ship-inventory mutation.

Safety:
PTD remains display-only. The Agent Edit result supports the visible `9999`
illusion, but it does not authorize writing real slot counts. Any real-stack
proof belongs in a separate throwaway-save test with Steam Cloud disabled and a
full SaveProfiles backup.

Next smoke test:

```text
ptd cockpit
ptd currency
ptd session piastre_hunt
ptd piastre
hover Piastre
ptd cockpit
ptd handoff
```

Pass if the log shows `v0.50-currency-target-dossier`, `console-currency`
lines with both item paths and `maxStackSize=9999`, then a Piastre-focused
display-only paint result with `target=piastre`, `display_paints > 0`,
`icon-count-paint skipped reason=disabled`, and `no_inventory_writes=true`.

Runtime result:
Pass. On 2026-05-17, Windrose loaded `v0.50-currency-target-dossier` with
`console_goals_key=F11` and the PTD bridge allowlist including `currency`,
`hunt`, `piastre`, `guinea`, `stop`, and the bounded scout commands. The
`piastre_hunt` run printed `console-currency` lines with the Agent Edit export
label, both coin `itemParams`, and `Piastre maxStackSize=9999 Guinea
maxStackSize=9999`.

The Piastre watch ran 15 successful display-only ticks and expired normally:
`treasure-hunt tick result=painted remaining=0 target=piastre successes=15
item=piastre target=4 roots=4 display_paints=4`. The final cockpit and handoff
confirmed `last_result=item=piastre target=4 roots=4 display_paints=4`,
`icon_paints=0`, `icon-count-paint skipped reason=disabled`, and repeated
`no_inventory_writes=true` guarded-display-paint mode. This proves the v0.50
Piastre tooltip route and currency dossier in a live runtime session, while
still proving no real inventory or save mutation.
