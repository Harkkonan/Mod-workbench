WR Boarding Completion Scout

Build: v003-crash-safe-f9-snapshot

Purpose

This is a read-only UE4SS scout for Every ship is a Whale! It captures loaded
boarding, scenario, inventory, reward, and UI-object evidence around the moment
the boarding crew quota completes.

It does not grant currency, change loot tables, change inventory, or touch
corruption.

Controls

- F9: arm a 45-second boarding completion capture window
- F10: take one immediate snapshot
- F8: run a focused loaded class/function hunt for boarding, reward, scenario,
  and inventory candidates

Recommended Test Flow

1. Install and enable this UE4SS mod through Workbench.
2. Restart Windrose.
3. Start boarding a chest-icon ship or any ship with an easy crew quota.
4. When the boarding objective is active, press F9 before the final quota kill.
5. Complete the quota, note the Piastre reward, ship level, ship label, and
   whether a chest icon was visible.
6. After the reward appears, stop playing or alt-tab and inspect UE4SS.log.

Useful log searches

- boarding-completion-scout
- boarding-snapshot
- boarding-object
- boarding-field
- boarding-text
- boarding-class-func

Interpretation

If we see a class or function around the completion moment that references
reward, loot, grant, inventory, scenario completion, or boarding victory, that
becomes the next candidate for a targeted runtime hook or a cooked asset search.

This scout intentionally prints more than a normal release mod. Use it only in
the lab while gathering evidence.

v002 note:

The first F8 run proved the original hunt was too broad because it matched
generic engine "Blackboard" classes. v002 removes that false-positive route and
looks farther through the loaded class list for Windrose/R5 reward candidates.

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
