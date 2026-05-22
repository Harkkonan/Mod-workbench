# Every ship is a Whale! Research

## Current Status Banner

This is a living research history, not current package guidance. The active Whale route is the guarded UE4SS runtime/lore bridge; the cooked-pak boarding loot-table route, generated stage output, and live UI TextBlock scan are retired or disabled unless a future review creates fresh source.

## Current Direction

The active mod is now a host-side UE4SS Lua runtime candidate, not a cooked pak override.

The player-facing goal is unchanged: make ship boarding feel like hitting a money target by multiplying Piastre rewards. The technical route changed because cooked loot-table proof builds did not affect live boarding payouts.

Current candidate:

- Mod type: `ue4ss-lua`
- Build: `v015-reward-grant-path-disabled`
- Reward mode: `runtimeInventoryMonitor`
- Multiplier: configurable, default `10x`
- Control: `F9` logs `reward-grant-path disabled` by default. The old arm/poll
  grant path remains present only behind `ENABLE_REWARD_GRANT_PATH=true`.
- Diagnostic: `F11` or `whale discover` scans inventory structure and logs Piastre slot candidates
- Bridge: dashboard queues `whale cockpit`, `whale status`, `whale discover`,
  `whale lore`, `whale lore-clear`, `whale arm`, `whale poll`,
  `whale disarm`, `whale route`, and `whale handoff`. `whale arm` and
  `whale poll` are disabled evidence markers unless the reward grant path is
  deliberately enabled.

Current evidence gate:

- Test `v015-reward-grant-path-disabled` before changing code.
- Keep `ENABLE_REWARD_GRANT_PATH=false`. Boarding Completion Scout v004 is now
  the official companion lane for boarding reward hook evidence.
- Keep `ENABLE_DEEP_DISCOVERY=false` and `ENABLE_STATIC_PIASTRE_LOOKUP=false`.
- Keep `ENABLE_UI_CURRENCY_SCOUT=false`. `whale ui` is retained only as a disabled crash-evidence command after the repeat v013 live TextBlock scan crashed.
- Treat Character Editor Agent data as mapping evidence only; it proves item paths, stack shape, and likely slots, not that a live runtime grant is safe.
- Do not rely on `whale arm` until Boarding Completion Scout hook evidence,
  visible Piastre reward, and later Workbench/Agent evidence agree on a
  non-crashy reward path.

## Cooked Pak Attempt

Initial theory:

Boarding loot looked like a good cooked `pak-override` target because Piastre rows existed in static ship boarding loot tables.

Private local repak slice:

`_local_repak_businessrules/R5/Plugins/R5BusinessRules/Content/LootTables/Ships`

Piastre item row:

`DA_DID_Misc_CoinPiastre_T02`

Target count:

31 ship boarding loot tables with exactly one direct Piastre row each.

Candidate cooked change:

- Cutter regular boarding: `5-5` -> `15-15`
- Ketch regular boarding: `10-10` -> `30-30`
- Brig regular boarding: `15-15` -> `45-45`
- Frigate regular boarding: `20-20` -> `60-60`
- Frigate SW End big-loot: `500-600` -> `1500-1800`

Negative evidence:

- Chest-icon Hauler payouts of `99`, `50`, and `43` stayed in vanilla-looking Ketch/Hauler ranges.
- Ketch-only `777` proof package did not prove control.
- All-boarding-table `777` proof package did not prove control.
- Reusable ship Piastre RSS `777` proof package did not prove control.

Conclusion:

The live boarding-completion reward appears to come from a runtime scenario/business-rule path, not directly from the cooked tables patched by the first package.

Stage 5 cooked-pak review:

- Current ignored files stay local evidence: `build.ps1`, `source/every-ship-is-a-whale-overrides.json`, and `stage/R5`.
- `stage/R5` is generated/extracted cooked-data output and must not be tracked.
- The override spec can inform a future clean lab spec, but the current ignored file should not be force-added.
- Full decision record: `mods/WR_EveryShipIsAWhale_v001/notes/cooked-pak-experiment-review-2026-05-17.md`.

## Runtime Evidence

The Boarding Completion Scout line found the most relevant runtime neighborhood:

- `GA_PlayerControlledBoarding_C`
- `R5BoardingParams`
- `R5BoardingChestParams`
- `R5ScenarioComponent_ForShip`
- `R5ScenarioComponent_ForPlayer`
- `R5ScenarioEventComponent`
- `R5BLInventoryView`
- `R5DefaultInventoryVM`

Focused class hunt candidates included:

- `/Script/R5BusinessRules.R5BLInventory_ApplyRewardFromLootTableRule`
- `/Script/R5BusinessRules.R5BLInventory_AddItemsRule`
- `/Script/R5BusinessRules.R5BLChest_AddPersonalRewardRule`
- `/Script/R5BusinessRules.R5BLChest_AddSharedRewardRule`
- `/Script/R5Scenario.R5ScenarioEventComponent:CallEventByTag`
- `/Script/R5Scenario.R5ScenarioGraph:EndScenario`

Earlier Whale runtime builds avoided hooks by manually arming before completion,
watching the player Piastre count, and writing the bonus to the discovered
Piastre slot after the game's own reward landed.

v015 changes that direction: the old manually armed grant path is disabled by
default with `ENABLE_REWARD_GRANT_PATH=false`, and Boarding Completion Scout
v004 becomes the official companion evidence lane. The next proof target is not
a Whale grant. It is a clean boarding completion pass that compares
`boarding-hook fire` / `boarding-hook-param` lines, visible Piastre reward, and
later Character Editor/Workbench evidence. Only after that should Whale v016
design a hook-aware grant path.

## v004 Hardening

`v009-character-editor-currency-map` folds in the Agent Edit / Character Editor export from `C:\Users\Brian\OneDrive\Documents\Agent edit\exports\windrose-collection-20260517-005007`. Confirmed Piastre target:

- item key: `DA_DID_Misc_CoinPiastre_T02`
- slug: `did_misc_coinpiastre_t02`
- item tag: `ItemData.Misc.CoinPiastre.T02`
- asset path: `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02`
- stack: `9999`
- save shape: `inventory.modules[].slots[].count` with nested `item.itemParams`

The export shows multiple Piastre locations: player default inventory slot `0`, player action module, and ship inventory. Runtime tracking should prefer player/default Piastre and downrank action/ship/chest copies.

`v008-ui-currency-scout` keeps the safe-shallow discovery path and adds `whale ui`, a read-only TextBlock scout for visible Piastre/Guinea/currency widgets. This was added because `whale discover` completed with inventory open but still reported `piastre-slots-found: 0`; the visible UI may expose the next route even when writable inventory arrays are empty.

`v010-guarded-ui-currency-correlation` borrows the PTD v0.51 guarded slot-badge pattern. It does not write UI or inventory values. Instead, when the player hovers Piastre or Guinea and runs `whale ui`, it logs the live tooltip root, tooltip amount text, matching inventory slot amount candidates, and skips if no single guarded candidate exists. The immediate goal is to distinguish a believable Piastre-visible slot from unrelated `txt_ItemAmount` widgets before any `whale arm` test.

`v014-ui-scout-disabled-after-repeat-crash` retires that route from normal
testing. The first v013 `whale ui` pass found two visible Piastre tooltip roots
with count `10` and two matching slot amount candidates, then skipped as
ambiguous. The second v013 pass crashed after `ui-currency-class begin
class=TextBlock`, before an end marker or Lua traceback. The parser guard fixed
the earlier `tonumber` error, but live UI scanning remains unsafe to repeat.

`v007-no-static-lookup` keeps the safe-shallow discovery path and disables StaticFindObject Piastre lookup by default. The v006 route got through safe class scans, then crashed immediately after logging the first `StaticFindObject piastre` line, so static Piastre lookup is now skipped unless explicitly re-enabled with `ENABLE_STATIC_PIASTRE_LOOKUP=true`.

`v006-safe-discover` made `whale discover` safe-shallow by default. The previous v005 route crashed at sea immediately after logging a `BP_Ship_Frigate_Brethren_C` pawn and before any pawn inventory property line, so direct Pawn/PlayerState property probes are now skipped unless explicitly re-enabled with `ENABLE_DEEP_DISCOVERY=true`.

`v005-dashboard-console-bridge` added the same file-backed dashboard command bridge pattern proven useful in Pirate Treasure Delusion testing.

`v004-runtime-inventory-scan-hardening` tightened the discovery and tracking path.

Changes:

- UE4SS live UObject reads and writes should happen on the game thread.
- Boarding-window expiration should use elapsed real time, not process CPU time.
- Piastre references should be matched from reflected UObject names such as `GetFullName`, `GetFName`, and `ToString`, not only Lua `tostring`.
- Duplicate views of the same Piastre slot should not be counted multiple times.
- The mod should track one best player-looking Piastre slot rather than summing every matching ship/player/inventory view.
- Inventory-like array scans should be capped.

## Option Model

Implemented now:

- `currencyLoreStateBridge`: display-only Whale message for Pirate Treasure
  Delusion.
- `runtimeInventoryMonitor`: present but disabled by default in v015. It should
  not multiply detected Piastre increases unless `ENABLE_REWARD_GRANT_PATH=true`
  is deliberately enabled for an isolated lab test.
- `boardingRewardEvidenceLane`: Boarding Completion Scout v004 captures hook
  evidence for the next Whale grant design.

Planned hybrid modes:

- `timeWindowMultiplier`: only apply increased yield during configured in-game time windows.
- `timeWindowCorruption`: boarding a ship during a configured time window sets the player to `90%` of total possible corruption and starts the normal corruption-loss timer.
- `timeWindowPotionCorruption`: drinking a chosen potion during that same window adds `10%` of total possible corruption.

The timed and corruption modes need fresh runtime scouting for real world-time fields, corruption value fields, maximum corruption, potion-use events, and timer functions before mutation is attempted.

## Risks

- Windrose is Early Access, so inventory and scenario class names may change.
- Host/listen-host is the only intended target for this build.
- Client-only multiplayer cannot authoritatively grant the bonus.
- In v015, the reward grant path is disabled by default. If it is deliberately
  enabled in a future isolated lab test, any Piastre increase while armed can
  trigger the bonus, so avoid trading, looting, or other currency changes during
  the armed window.
- Multiple Piastre-granting mods can stack.
- Keep release channel as `lab` and confidence as `candidate` until a gameplay test records `REWARD-DETECTED`, `grant-success`, visible payout, and uninstall behavior.
