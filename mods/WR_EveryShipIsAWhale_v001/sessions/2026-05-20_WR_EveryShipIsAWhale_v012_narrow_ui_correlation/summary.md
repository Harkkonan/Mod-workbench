# Every ship is a Whale! v012 Narrow UI Correlation

Date: 2026-05-20

Session label: `v012`

Purpose:
Prepare a lower-impact `whale ui` pass after the first v011 Piastre hover test
felt laggy and ended ambiguous.

Change:
- Updated Whale to `v012-narrow-ui-correlation`.
- `whale ui` now reads only tooltip item-name/amount TextBlocks and inventory
  slot amount TextBlocks instead of sampling broad TextBlock text.
- Tooltip amount parsing accepts PTD-painted text such as
  `9,999 - Every ship is a whale until sunrise.` by using the leading number.
- `whale ui <amount>` can focus the correlation when multiple tooltip counts
  are alive, for example `whale ui 1948`.
- Cockpit/status wording keeps `whale arm` blocked unless a writable tracked
  Piastre slot is proven.

Expected route:

```text
Install v012 and restart Windrose
whale ping
whale cockpit
whale session v012
hover Piastre
whale ui
if multiple tooltip counts are reported, rerun whale ui <visible amount>
whale handoff
Workbench Logs > Copy + Prepare Analysis
```

Pass criteria:
- Whale logs `v012-narrow-ui-correlation`.
- `whale ui` logs `mode=narrow`.
- The TextBlock scan reports far fewer relevant reads than the v011 broad pass.
- If one visible count is focused, the guarded result either finds one candidate
  or gives a precise skip reason without a noticeable UI stall.
- No `whale arm`, `REWARD-DETECTED`, `grant-success`, inventory write, save edit,
  or crash occurs during this UI-only pass.

Stop conditions:
- The UI visibly freezes or stalls badly.
- The narrowed pass still scans/logs broadly enough to feel like v011.
- The result tries to guess among ambiguous amount candidates.
- Windrose crashes or a new crash dump appears.

Result:
Prepared and installed for the next in-game test. The live UE4SS install has
`WR_EveryShipIsAWhale : 1` in `mods.txt`, and the installed `main.lua`,
`config.txt`, and `README.txt` hashes match the staged v012 files. Runtime
result pending after Windrose restart.

Outcome:
Do not run `whale arm` from v012 package presence alone. The next proof is a
hovered Piastre/Guinea `whale ui` pass that is narrow, low-impact, and either
unambiguous or explicitly skipped for a clear reason.
