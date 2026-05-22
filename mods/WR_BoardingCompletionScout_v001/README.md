# Boarding Completion Scout

Read-only UE4SS scout for the Every ship is a Whale! boarding reward investigation.

Current workbench build: `v004-reward-hook-scout`

Whale v015 treats this as the official boarding reward evidence lane. If Whale
is installed with this scout, keep Whale's `ENABLE_REWARD_GRANT_PATH=false` so
Boarding Scout `F9` captures hook evidence without arming Whale reward grants.

- Install through Workbench.
- Restart Windrose.
- Press `F9` after boarding starts and before the last crew quota kill.
- Finish boarding, note the Piastre reward, then inspect `UE4SS.log`.
- Do not run Whale arming during this pass.

Hotkeys:

- `F9`: arms the boarding-completion capture window. Reward hooks log detailed params during this window.
- `F10`: takes one immediate snapshot right now, useful if the reward just fired or you forgot to arm `F9`.
- `F8`: runs a focused loaded class/function hunt for boarding, reward, loot, inventory, scenario, quest, and completion candidates. Use it while idle or paused if possible because it can print a lot.

The mod does not change payouts, loot, inventory, quests, or corruption.

Current evidence gate:

- v004 should stay a narrow read-only hook logger.
- Do not restore broad combat TextBlock scans, broad property dumps, or recursive field probing from earlier crash-prone builds.
- If a hook fires during the armed window, log compact parameters and preserve the route as evidence for Whale; do not infer payout authority until a visible reward and Agent/Workbench evidence agree.
- Pair with Whale v015+ or otherwise confirm Whale reward grants are disabled
  before using Boarding Scout `F9`.

## v004 Reward Hooks

v004 registers narrow `RegisterHook` calls at startup for 11 scenario end/event and inventory reward business rule candidates discovered by v003 F8:

- `R5ScenarioEventComponent:CallEventByTag`
- `R5ScenarioGraph:EndScenario`
- `R5ScenarioExecutor:OnScenarioEnd__DelegateSignature`
- `R5ScenarioNode:OnEnd`
- `R5ScenarioGraphNodeTask:EndTask`
- `R5BLScenario_ChangeScenarioCrewHeadcountRule:ExecuteRule`
- `R5BLScenario_UpdateValueRule:ExecuteRule`
- `R5BLInventory_ApplyRewardFromLootTableRule:ExecuteRule`
- `R5BLInventory_AddItemsRule:ExecuteRule`
- `R5BLChest_AddPersonalRewardRule:ExecuteRule`
- `R5BLChest_AddSharedRewardRule:ExecuteRule`

Hooks always log a compact one-line `boarding-hook fire` event. During the armed F9 window, they also log safe `boarding-hook-param` summaries. Outside the window, only the fire line is logged.

Set `ENABLE_REWARD_HOOKS=false` in config to disable all hooks.

## Previous Versions

v003 makes `F9` safer after a boarding-combat crash: it lowers scan caps, removes broad Pawn scanning, and turns field/TextBlock probing off by default.

v002 tightened `F8` so it avoids generic engine Blackboard matches and searches farther for Windrose/R5 candidates.
