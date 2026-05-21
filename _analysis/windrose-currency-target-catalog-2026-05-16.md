# Windrose Currency Targets (Save + Runtime) - Catalog

Date: 2026-05-16
Research chat: `[Research] Currency And Character Editor Targets`

## Current Status Banner

This is a research catalog, not save-edit or package guidance. Currency stack edits, inventory mutation, and boarding-reward changes stay lab-only until a backed-up local test session proves persistence, reload behavior, and authority boundaries.

This is a working catalog of currency-related targets we can safely map right now, using the Windrose Character Editor as a structured save dump and validator.

Scope:

- currencies as inventory items on the save surface
- currency reward routes on the runtime surface
- safe next tests for `9999` stack proof and boarding-reward research

## Research Output Summary

Confirmed facts:

- Piastre and Guinea are represented as standard inventory stack items in a real Character Editor dump.
- Their authoritative save-facing item target is `item.itemParams`.
- Stack quantity is represented by an integer `count` on each slot.
- Currency can appear in multiple locations, including player inventory and ship inventory.
- The Character Editor validates item paths and blocks known-dangerous equipment stack writes.

Likely leads:

- `9999` full-stack behavior is probably a `count` edit, but max-stack and server validation still need proof.
- Runtime boarding rewards are probably applied through scenario/business-rule reward calls, not the cooked ship loot-table rows already tested.
- For UI-only illusions, Pirate Treasure Delusion remains the safer lane because it changes display text rather than real currency.

Unknowns:

- Whether the game accepts `9999` as a real persisted Piastre or Guinea stack.
- Whether a reload, host/listen-host session, or dedicated-server authority clamps or repairs edited stacks.
- Whether there are additional currency item paths beyond Piastre and Guinea.
- Whether all ship inventory currency stacks should ever be touched by a tool. Default answer should be no until a use case proves otherwise.

Recommended next tests:

- Map one Piastre slot with baseline and +1 diff.
- Map one Guinea slot with baseline and +1 diff.
- Prove one `9999` Piastre stack on a throwaway local save.
- Reload and re-dump to check persistence/clamping.
- Only after local proof, test listen-host behavior with explicit backup and session notes.

## Confirmed Currency Items

| Currency | `itemParams` | Save surface | Confidence | Notes |
| --- | --- | --- | --- | --- |
| Guinea | `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03.DA_DID_Misc_CoinGuinea_T03` | `character.inventory.modules[].slots[]`, possibly `ships[].inventory.modules[].slots[]` | runtime-confirmed as present in dump | DID stack item; do not assume one canonical wallet slot. |
| Piastre | `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02` | `character.inventory.modules[].slots[]`, `ships[].inventory.modules[].slots[]` | runtime-confirmed as present in dump | DID stack item; observed in player and ship inventories. |

Practical meaning:

- These currencies are represented as normal inventory stack items.
- The slot `count` is the immediate quantity target.
- Full stacks of `9999` are plausible but unproven until an in-game reload accepts the value.
- Currency code must not assume there is one wallet or one canonical slot.

## Observed Locations

Coins appear inside:

```text
character.inventory.modules[].slots[]
ships[].inventory.modules[].slots[]
```

Observed from the captured dump:

- Player inventory:
  - Guinea appears in at least two slots.
  - Piastre appears as a large stack in one slot.
- Ship inventory:
  - Piastre appears in at least one ship slot.

Tooling consequence:

- The first safe `9999` proof should edit exactly one player slot.
- Do not normalize duplicate stacks.
- Do not merge stacks.
- Do not top up every matching slot by default.
- Do not touch ship inventory unless the test specifically targets ship inventory.

## Save-Mapping Workflow

Use this to turn the item paths above into stable JSON path targets:

1. Back up `%LOCALAPPDATA%\R5\Saved\SaveProfiles`.
2. Disable Steam Cloud for Windrose.
3. Start the Character Editor.
4. Call `GET /api/status` and identify the intended save path.
5. Call `GET /api/character?savePath=<dir>` and save the baseline dump in a private ignored folder.
6. Change exactly one currency slot by `+1` in the editor UI.
7. Dump again.
8. Diff the two dumps.
9. Record the exact changed JSON path in this catalog or a dated test note.

Evidence to record in tracked notes:

- currency name
- item path
- JSON path to changed slot
- old count and new count
- whether the edited save loaded in-game
- whether the value persisted after reload
- whether any clamp, repair, disconnect, crash, or warning occurred

Evidence to keep local-only:

- raw dumps
- save path with private player/account IDs
- backups
- screenshots
- editor extracts

## Known Validation Rules

The Character Editor backend enforces rules that matter for future Workbench tooling:

- Invalid `itemParams` paths are rejected.
- Equipment items, usually `EID`, are rejected if `count > 1`.
- Level/XP desync is rejected because it can cause infinite loading at character selection.
- Recipe-paper validation exists and should be treated cautiously.

For currencies:

- Piastre and Guinea are DID items, not EID equipment.
- Stacking is allowed in principle.
- The game may still enforce max stack size or authority checks at runtime.

## Runtime Reward Leads

Current context from the `Every ship is a Whale!` research:

- Multiple cooked loot-table proof paks did not change live boarding payouts.
- The live reward appears tied to boarding completion/scenario flow.
- The most promising runtime hook-scout candidates are:
  - `R5ScenarioEventComponent:CallEventByTag`
  - `R5ScenarioGraph:EndScenario`
  - `R5ScenarioNode:OnEnd`
  - `R5ScenarioGraphNodeTask:EndTask`
  - `R5BLInventory_ApplyRewardFromLootTableRule`
  - `R5BLInventory_AddItemsRule`
  - `R5BLChest_AddPersonalRewardRule`
  - `R5BLChest_AddSharedRewardRule`

Interpretation:

- For Whale-style mods, the likely target is a narrow runtime event/reward path.
- Further broad cooked boarding-table patching is lower value until a new asset route is proven.
- Any reward mutation remains `lab` until it is private-host tested, reversible, and consent-aware.

## Currency Design Routes

| Goal | Preferred route | Why |
| --- | --- | --- |
| Show Piastre/Guinea as `9999` temporarily | UE4SS UI-only display paint | Avoids save and economy mutation. |
| Make `9999` real in one local test save | Character Editor single-slot edit | Best for proving stack acceptance. |
| Change buy/sell/crafting currency behavior | Pak/data recipe or economy override | More inspectable than save mutation. |
| Increase boarding currency rewards | Narrow UE4SS runtime hook after scout proof | Cooked table route has negative evidence. |
| Publish currency-changing mod | Only after consent, rollback, and host/session proof | Economy and multiplayer impact are high risk. |

## Next Concrete Tests For `9999` Stack

Local save-only proof:

1. Use a throwaway character.
2. Back up the full save profile folder.
3. Disable Steam Cloud.
4. Set one player Piastre slot to `9999`.
5. Load the game offline or solo.
6. Confirm inventory shows `9999`.
7. Save, close the game, reopen, and re-dump.
8. Confirm the count remains `9999`.

Server authority proof:

1. Repeat only after save-only proof passes.
2. Host a private/listen-host session.
3. Watch for clamping, inventory errors, disconnects, asserts, crash dumps, or save repair behavior.
4. Record the result in a test session summary.

Stop conditions:

- The game repairs or clamps the value.
- Character select loops or fails.
- Inventory opens but loses unrelated bags/slots/items.
- A crash dump is created.
- Steam Cloud conflict appears.
