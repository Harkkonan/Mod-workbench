WR Boarding Completion Scout

Build: v004-reward-hook-scout

Purpose

This is a read-only UE4SS scout for Every ship is a Whale! It captures loaded
boarding, scenario, inventory, reward, and UI-object evidence around the moment
the boarding crew quota completes.

Whale v015 treats this scout as the official boarding reward evidence lane. If
Whale is installed at the same time, keep Whale's ENABLE_REWARD_GRANT_PATH=false
so this scout can use F9 without arming Whale reward grants.

v004 adds narrow RegisterHook calls on 11 scenario end/event and inventory
reward business rule candidates. Hooks log whenever they fire, and during the
armed F9 window they also log safe parameter summaries.

It does not grant currency, change loot tables, change inventory, or touch
corruption.

Controls

- F9: arm a 45-second boarding completion capture window. Reward hooks log
  detailed params during this window.
- F10: take one immediate snapshot
- F8: run a focused loaded class/function hunt for boarding, reward, scenario,
  and inventory candidates

Recommended Test Flow

1. Install and enable this UE4SS mod through Workbench.
2. Restart Windrose (required for v004 hook registration).
3. Start boarding a chest-icon ship or any ship with an easy crew quota.
4. When the boarding objective is active, press F9 before the final quota kill.
5. Complete the quota, note the Piastre reward, ship level, ship label, and
   whether a chest icon was visible.
6. Do not run or enable Whale arming during this pass.
7. After the reward appears, stop playing or alt-tab and inspect UE4SS.log.

Useful log searches

- boarding-completion-scout
- boarding-snapshot
- boarding-object
- boarding-field
- boarding-text
- boarding-class-func
- boarding-hook (v004)
- boarding-hook-param (v004)
- boarding-hook-window (v004)

Interpretation

v004 hooks tell us which scenario end/event or inventory reward functions fire
during boarding completion and what their parameters look like. This identifies
the reward grant path for future mutation.

This scout intentionally prints more than a normal release mod. Use it only in
the lab while gathering evidence.

v003 note:

The first v002 boarding capture crashed while the game continued behind the
crash dialog. v003 makes F9 safer by default:

- no broad Pawn/PlayerController scan
- fewer scheduled snapshots
- lower object/report caps
- field probing off by default
- TextBlock probing off by default

Only turn `ENABLE_FIELD_PROBE` or `ENABLE_TEXT_PROBE` on for an idle lab test,
not during combat.
