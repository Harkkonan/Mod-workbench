# Every ship is a Whale! v013 UI Count Parser Guard

Date: 2026-05-20

Session label: `v013`

Purpose:
Repair the v012 narrowed `whale ui` path after the Dandinn level 1 test hit a
`tonumber` range error while the character had only `10` Piastre.

Context:
- The user was testing on `Dandinn`, level 1, not the prior level 14 character.
- Dandinn had two stacks of `5` Piastre, then combined them into one stack of
  `10`.
- `whale ui` and `whale ui 10` should both be valid. `whale ui 1948` was only
  an example from an older character and was never intended to be hardcoded.

Change:
- Added guarded numeric parsing for visible UI amount text.
- Replaced direct `tonumber` use in the UI count path with a protected parser.
- Ignored numeric-looking UI strings that are too large for the configured
  currency range before conversion.
- Kept the v012 narrow scan shape: tooltip item-name/amount TextBlocks and
  inventory-slot amount TextBlocks only.

Expected next route:

```text
Restart Windrose
whale ping
whale cockpit
whale session v013
hover Piastre showing 10
whale ui
if needed, whale ui 10
whale handoff
Workbench Logs > Copy + Prepare Analysis
```

Pass criteria:
- Whale loads as `v013-ui-count-parser-guard`.
- `whale ui` does not crash or error on `tonumber`.
- `whale ui 10` is accepted as the focused visible amount.
- The scout logs `mode=narrow`.
- Result is either a single guarded candidate or a clear skip reason.
- No `whale arm`, `REWARD-DETECTED`, `grant-success`, inventory write, or save
  mutation occurs.

Result:
Prepared and installed for the next in-game test. Runtime result pending.

Outcome:
This fix is still read-only UI correlation evidence. It does not prove the
boarding reward grant path and should not be used to arm Whale until a writable
tracked Piastre slot is proven.
