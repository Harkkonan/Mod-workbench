# WR Boarding Completion Scout v001 Session

Date: 2026-05-15

Purpose: collect runtime evidence for Every ship is a Whale! after cooked loot-table proof packages did not affect live boarding-completion Piastre payouts.

Build:

- Mod folder: `mods/WR_BoardingCompletionScout_v001`
- Type: `ue4ss-lua`
- Release channel: `scout`
- Confidence: `candidate`

Controls:

- F9: arm 45-second boarding-completion capture window
- F10: immediate snapshot
- F8: loaded class/function hunt

Expected test:

Press F9 after boarding starts and before the final crew quota kill. Complete the quota, record the visible Piastre payout, then inspect `UE4SS.log` for `boarding-completion-scout`, `boarding-snapshot`, `boarding-object`, `boarding-field`, `boarding-text`, and `boarding-class-func`.

Result: pending gameplay log capture.

## First Capture - 2026-05-16

User pressed `F9` at `2 of 5` boarding kills, finished the boarding event, and saw an `89` Piastre reward popup.

Copied log evidence:

- Scout loaded successfully.
- `F9` armed at `2026-05-16 10:06:00`.
- Snapshots present through the `20000ms` scheduled capture.
- Active boarding target evidence included `BP_AIShip_Ketch_BlackbeardLeader_C`.
- Runtime evidence included ship `R5ScenarioComponent_ForShip`, ship `R5ScenarioEventComponent`, Blackbeard crew actors/components, and player/ship `R5BLInventoryView` objects.

Result:

Runtime-confirmed as a useful read-only scout, but the exact reward grant function is not yet identified. Next recommended action is `F8` class/function hunt, followed by a narrower v002 hook scout if function names are found.

## F8 Hunt - 2026-05-16

User pressed `F8` while idle and copied/prepared the log.

Result:

- The scout produced `boarding-class-hunt begin run=1` and ended with `results=59`.
- Most results were false positives from generic engine classes, especially `Blackboard`, because the v001 pattern matched the substring `board`.
- No useful Windrose/R5 boarding reward function was identified from this F8 pass.

Action:

- Updated the scout to `v002-focused-f8-class-hunt`.
- Removed the broad `board` route from F8 matching while keeping normal snapshot/object matching unchanged.
- Increased `MAX_CLASS_HUNT_CLASSES` from `2500` to `20000`.

Next test:

Install the refreshed scout and run `F8` again while idle, then use `F9` during another boarding completion.

## v002 Boarding Crash - 2026-05-16

User installed v002, boarded a ship, pressed `F9` while on the enemy ship, and the game produced a crash dialog while combat continued behind it. User completed boarding before acknowledging the crash dialog.

Gameplay result:

- Level 10 Hauler ship.
- Chest icon / bonus loot visible.
- Reward popup: `183` Piastre.

Log/dump result:

- v002 loaded at `2026-05-16 11:01:22`.
- F9 armed at `2026-05-16 11:14:37`.
- First snapshot began at `2026-05-16 11:14:37`.
- Last scout log line was at `2026-05-16 11:14:42.496`.
- UE4SS dump path: `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\crash_2026_05_16_11_14_42.4992024.dmp`
- Dump size: `71016462`
- Dump SHA-256: `bbb00979d7a4b4afb35ae657566cb741987fb227bc73591eb0bd396e57b975bf`

Interpretation:

The crash timestamp is within milliseconds of the active F9 snapshot. Treat v002 F9 as too heavy for combat. The useful evidence before the crash included `BP_AIShip_Cutter_Blackbeard_C`, `BP_AIShip_Ketch_BlackbeardLeader_C`, `BP_AIShip_Ketch_Blackbeard_C`, `BP_AIShip_Brig_BlackbeardLeader_C`, Blackbeard crew actors, `R5ScenarioComponent`, `R5ScenarioEventComponent`, `R5DefaultInventoryVM`, and `R5BLInventoryView`.

Action:

- Updated scout to `v003-crash-safe-f9-snapshot`.
- Field and TextBlock probes now default off.
- Broad Pawn/PlayerController scans removed from default F9 snapshots.
- Snapshot schedule and object caps reduced.

## v003 F8 Candidate Hunt - 2026-05-16

User pressed `F8` on the ship being boarded before any kills, copied the log, then pressed `F9` afterward.

Result:

- v003 loaded and F8 completed.
- The class hunt reached R5 business/scenario layers and ended with `results=350`.
- Strong candidates identified:
  - `R5BLInventory_ApplyRewardFromLootTableRule`
  - `R5BLInventory_AddItemsRule`
  - `R5BLChest_AddPersonalRewardRule`
  - `R5BLChest_AddSharedRewardRule`
  - `R5BLScenario_ChangeScenarioCrewHeadcountRule`
  - `R5BLScenario_UpdateValueRule`
  - `R5ScenarioEventComponent:CallEventByTag`
  - `R5ScenarioGraph:EndScenario`
  - `R5ScenarioExecutor:OnScenarioEnd__DelegateSignature`
  - `R5ScenarioNode:OnEnd`
  - `R5ScenarioGraphNodeTask:EndTask`

Interpretation:

v003 F8 is useful. The next non-broad scout should be a small hook candidate logger around scenario end/event calls and inventory reward application.

## v003 F9 Crash-Safe Boarding Capture - 2026-05-16

User completed the follow-up v003 F9 boarding test after the F8 candidate hunt.

Gameplay result:

- Level 5 Hauler.
- Reward popup: `83` Piastre.

Log result:

- F9 armed at `2026-05-16 11:37:35`.
- All scheduled v003 snapshots completed, including the 25-second delayed snapshot.
- No new UE4SS crash dump appeared after the earlier v002 crash dump.
- Later snapshots stayed bounded at `36` reported objects.

Useful captured objects:

- `GA_PlayerControlledBoarding_C`
- `DA_Ketch_BoardingParams`
- `DA_Ketch_BoardingChests`
- `R5ScenarioComponent_ForShip`
- `R5ScenarioComponent_ForPlayer`
- `R5ScenarioComponent_ForIslandActor`
- `R5ScenarioEventComponent`
- `R5BLInventoryView`
- `BP_AIShip_Ketch_BlackbeardLeader_C`
- `BP_AIShip_Ketch_Blackbeard_C`
- `BP_AIShip_Cutter_Blackbeard_C`

Interpretation:

v003 is stable enough for scouting. The level 5 Hauler reward stayed vanilla-looking at `83` Piastre, and the live objects match the earlier hypothesis: boarding completion appears to route through scenario/event components and business-layer inventory views, not through the cooked direct Piastre tables already tested.

Next action:

Build v004 as a narrow read-only hook scout for scenario end/event calls and inventory reward business rules. Avoid reintroducing the broad field/text probing that caused the v002 combat crash.
