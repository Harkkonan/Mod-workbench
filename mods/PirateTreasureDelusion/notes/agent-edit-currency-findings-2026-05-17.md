# Agent Edit Currency Findings

Date: 2026-05-17

Source:
- Agent Edit read-only collection `windrose-collection-20260517-005007`
- Files reviewed: `run-summary.json` and `inventory.csv`

Scope:
This note promotes only distilled facts. Raw Character Editor JSON dumps, save
paths, private player/account IDs, and screenshots remain local-only and are not
copied into PTD.

Confirmed facts:
- The Agent Edit collector is read-only. It uses Character Editor GET endpoints
  and does not call save or edit endpoints.
- The run collected 3 saves, 3 characters, 424 inventory rows, 3 ships, 56
  progression rows, 596 fact rows, 3360 recipe rows, and 25 catalog files.
- Piastre appears as `DA_DID_Misc_CoinPiastre_T02`.
- Guinea appears as `DA_DID_Misc_CoinGuinea_T03`.
- Piastre item path:
  `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02`
- Guinea item path:
  `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03.DA_DID_Misc_CoinGuinea_T03`
- Both Piastre and Guinea were enriched with `maxStackSize=9999`.
- Observed coin rows were found under player inventory modules; Piastre also
  appeared under ship inventory.
- Observed module tags included `Inventory.Module.Default` and
  `Inventory.Module.Action`.
- Both coin items reported `weight=0`, `rarity=Rare`, and `itemSource=pak-synth`.

PTD consequences:
- PTD's display target `9999` is now research-backed by enriched item max-stack
  metadata, not just a fantasy number.
- PTD should remain display-only: do not write slot counts, merge stacks,
  normalize duplicate coin rows, top up every matching slot, or touch ship
  inventory.
- Any real-stack proof belongs in a separate save-safety test on a throwaway
  local character with Steam Cloud disabled and full SaveProfiles backup.

Next PTD test:
- Run `ptd currency` in-game and confirm `console-currency` prints the item
  paths, `maxStackSize=9999`, and the display-only safety gate.
- Then run `ptd session piastre_hunt`, `ptd piastre`, hover Piastre, and confirm
  the display-only paint path still works.
