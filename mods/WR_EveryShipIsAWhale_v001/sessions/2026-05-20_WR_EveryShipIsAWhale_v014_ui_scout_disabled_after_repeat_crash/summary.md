# Every ship is a Whale! v014 UI Scout Disabled After Repeat Crash

Date: 2026-05-20

Session label: `v014`

Purpose:
Retire the normal `whale ui` live TextBlock scan after the v013 repeat run
crashed mid scan.

Crash evidence:
- Evidence label: `local-confirmed`.
- v013 loaded and the first `whale ui` pass completed.
- First v013 pass found two Piastre tooltip roots with visible count `10` and
  two matching slot amount candidates, then skipped as ambiguous.
- Second v013 `whale ui` pass wrote `UI CURRENCY SCOUT BEGIN
  mode=narrow focus_count=<none>` and `ui-currency-class begin
  class=TextBlock`, then the game crashed before an end marker, Lua traceback,
  or `tonumber` error.
- UE4SS minidump:
  `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\crash_2026_05_20_12_29_19.0217529.dmp`.
  Parsed metadata: exception code `0xC0000005`, exception address
  `UE4SS.dll+0x922cd9`, access-violation parameters `0x0` and
  `0xffffffffffffffff`. This confirms a native access violation in UE4SS, not
  the earlier Lua `tonumber` parser error.

Change:
- Bumped runtime marker to `v014-ui-scout-disabled-after-repeat-crash`.
- Set `ENABLE_UI_CURRENCY_SCOUT=false` by default.
- Kept the `whale ui` command name so old dashboard entries and handoff text do
  not break, but with the default config it now logs
  `ui-currency-scout skipped reason=disabled-after-repeat-crash` and does not
  touch live UI objects.
- Updated cockpit, route, config, safety, README, manifest, and dashboard
  wording so normal tests use `whale lore` plus PTD display proof, not the
  retired UI scanner.

Expected next route:

```text
Restart Windrose
whale ping
whale cockpit
whale session v014
whale ui
whale lore
use PTD's proven trigger route and currency tooltip paint
whale handoff
Workbench Logs > Copy + Prepare Analysis
```

Pass criteria:
- Whale loads as `v014-ui-scout-disabled-after-repeat-crash`.
- `whale ui` prints/logs the disabled-after-repeat-crash marker and does not
  scan `TextBlock`.
- No `ui-currency-class begin` marker appears from v014 default config.
- `whale lore` still writes the PTD display-only state file.
- No `whale arm`, `REWARD-DETECTED`, `grant-success`, inventory write, or save
  mutation occurs.

Observed route:

```text
whale ping
whale cockpit
whale session v014
whale ui
whale lore
whale handoff
Workbench Logs > Copy + Prepare Analysis
```

Runtime result:
Pass.

Evidence:
- Whale loaded as `v014-ui-scout-disabled-after-repeat-crash`.
- `whale cockpit` reported `guarded=disabled-after-repeat-crash` after the
  disabled marker pass.
- `whale ui` logged
  `ui-currency-scout skipped reason=disabled-after-repeat-crash` and ended with
  `result=disabled-after-repeat-crash`.
- Exact phrase check after the pass found `0` matches for
  `ui-currency-class begin class=TextBlock` in both the Whale file log and the
  current UE4SS log, so v014 did not start the retired live TextBlock scan.
- `whale lore` wrote the PTD display-only state file with
  `message=Every ship is a whale until sunrise.`
- `whale handoff` completed with `armed=-`, `piastre=0`, and `grants=0`.
- No `whale arm`, `REWARD-DETECTED`, `grant-success`, inventory write, save
  mutation, Lua error, or crash marker appeared in this pass.

Outcome:
Whale stays `lab`. The display-only PTD lore bridge remains usable; the reward
grant path is blocked until a non-crashy writable Piastre-slot route is found.
