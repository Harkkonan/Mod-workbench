# Galen's Old Contacts Implementation Notes

## Current Readiness

Implementation is not safe yet. This folder is planning/proof-only until local
assets prove the required item paths, reward schema, Galen route, and merchant
contract gates.

## Required Answers

1. Can Galen dialogue be safely extended as data or Blueprint?
   - Partly proven. Local FModel exports now confirm Galen's main dialogue
     graph and a Residents of Tortuga subgraph. They do not yet prove a safe
     editable branch insertion point or packaging route.
2. Can a Galen-adjacent quest reward safely grant item stacks?
   - Partly proven. Galen's main dialogue graph contains a `Reward` array with
     an item-stack shape, and current UE4SS dumps confirm
     `R5ScenarioTask_AddReward`. It is not yet proven that we can safely add the
     old-contacts reward to Galen without breaking dialogue flow or repeat
     gating.
3. Are Letter of Favor and Piastre locally identified as item assets or rows?
   - Piastre is locally identified as
     `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02`,
     class `R5BLInventoryItem`.
   - Letter of Favor is not locally proven.
4. Is the reward stack schema locally identified?
   - Partly. The exported Galen main dialogue graph shows a stack with
     `Item.ItemParams.AssetPathName`, empty `Attributes`, empty `ItemId`, empty
     `Effects`, and `Count`. More examples are still needed before patching.
5. Is People of Tortuga Level 2, Provisioner, and merchant-contract gating
   locally identifiable?
   - Not enough yet. The object dump now confirms Food, Resources, and Animals
     trade-contact items plus buy recipes and TradeOutpost quest params. It does
     not yet prove People of Tortuga Level 2, Bounty Agent turn-ins, or
     Provisioner sale requirements.
6. Is a pak/IoStore data mod or Blueprint LogicMod feasible from the found
   assets?
   - Not yet. A data/pak route remains preferred, but the exact editable Galen
     branch, faction-sign behavior, and merchant-contract gate are still
     missing.
7. Is any direct runtime hook being considered?
   - No. Treat runtime hooks as unsafe until SDK/object dumps prove a safe,
     non-public-server route. Current dumps are useful for discovery, not a
     direct grant implementation.

## Preferred Implementation Route

Use a data/pak/Blueprint route only if local assets prove that Galen dialogue,
quest rewards, item stacks, and vendor unlocks are data-driven or
Blueprint-driven.

Preferred reward:

- `10x Letter of Favor`
- `500` Piastre

Optional variant:

- `10x Letter of Favor`
- `2000` Piastre

## Blocked Routes

- Direct save editing.
- Direct hidden reputation mutation.
- Direct wallet mutation.
- UE4SS Lua calls to unconfirmed Windrose UFunctions.
- Quartermaster Reward Spawner or save patcher as the public v1 route.
- Broad vendor inventory retuning.

## Local Discovery

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\mods\WR_GalensOldContacts_v001\scripts\run_market_start_searches.ps1
```

Then read `reports/REPORT_INDEX.txt` and update `PROOF_TARGETS.md` with only
locally proven assets or schemas.

## Discovery Results From 2026-06-23

- Search reports were generated under `reports/`.
- Current UE4SS dumps and FModel exports are stored under `.research/`.
- Piastre, trade-contact items, faction-sign item leads, Galen dialogue graph
  paths, Residents of Tortuga subquest references, and a generic Galen reward
  stack shape now have local evidence.
- Letter of Favor display identity, Bounty Agent turn-in behavior, People of
  Tortuga reputation thresholds, People of Tortuga Level 2, Provisioner sale
  rules, and the exact old-contacts reward branch remain unproven.
- TradeNetwork gives useful evidence for Natural Resources/Food trader
  families, but it does not prove the faction route or a safe starter grant.

## Readiness Decision

Do not implement gameplay changes yet.

The exact next step is an asset export pass for trade-contact recipes,
faction-sign sell recipes, faction/reputation params, Bounty Agent turn-in data,
and Provisioner vendor data.
