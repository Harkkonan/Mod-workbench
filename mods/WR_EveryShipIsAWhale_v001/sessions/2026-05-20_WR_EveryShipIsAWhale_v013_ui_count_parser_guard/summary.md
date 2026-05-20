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
Failed repeat UI-scan safety test.

Observed runtime evidence:
- First `whale ui` run loaded as `v013-ui-count-parser-guard`, scanned
  `596` TextBlocks, found `117` relevant widgets and `38` amount candidates,
  then found two Piastre tooltip roots with visible count `10`.
- Guarded correlation skipped with `reason=ambiguous candidates=2
  tooltip_counts=10`. The two guarded candidates were both
  `txt_ItemAmount` widgets under `WBP_InventorySlot_Default_C`, so the scout
  did not prove one writable Piastre slot.
- The first run completed with `ui-currency-scout complete mode=narrow
  matches=2 reports=2 elapsed_ms=557` and `console-action-complete
  action=ui-currency result=ok`.
- The second `whale ui` run began at `12:29:18`, wrote `UI CURRENCY SCOUT
  BEGIN mode=narrow focus_count=<none>` and `ui-currency-class begin
  class=TextBlock`, then the game crashed before `ui-currency-class end`,
  `ui-currency-scout complete`, or a Lua `console-action-failed` marker.
- No `tonumber` error appeared in the v013 crash window, so the v013 parser
  guard fixed the Lua conversion failure but did not make the live UI scan
  safe to repeat.
- UE4SS wrote a matching minidump beside the runtime folder:
  `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\crash_2026_05_20_12_29_19.0217529.dmp`.
  The minidump metadata shows exception code `0xC0000005` at
  `UE4SS.dll+0x922cd9`, with access-violation parameters `0x0` and
  `0xffffffffffffffff`. That supports native invalid memory access inside
  UE4SS during the live UI scan, not a catchable Lua error.

Outcome:
This route remains unsafe even though it is read-only. The likely failure shape
is native UE4SS/live-widget access during the `TextBlock` scan, not an intended
inventory or save mutation. Move to v014 by disabling `whale ui` by default and
keep `whale lore` as the safe display-only PTD bridge path. Do not use `whale
arm` until a non-crashy writable Piastre-slot route is proven.
