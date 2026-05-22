# Boarding Completion Scout v004 Whale Evidence Lane

Date: 2026-05-22

Purpose:
Record the companion-scout role for Whale v015 before the next boarding
completion test.

Change:

- Kept Boarding Completion Scout v004 as a separate read-only scout.
- Documented it as Whale v015's official boarding reward evidence lane.
- Added guidance to keep Whale `ENABLE_REWARD_GRANT_PATH=false` while using
  Boarding Scout `F9`.
- Added manifest safety metadata for runtime hooks, scan caps, and source trust.

Expected next route:

```text
Restart Windrose
Confirm Whale v015 has reward grants disabled
Start boarding
Press Boarding Scout F9 after boarding starts
Finish the crew quota
Record visible Piastre reward, ship label/level, and chest icon state
Copy + Prepare Analysis
```

Pass criteria:

- Boarding Scout loads as `v004-reward-hook-scout`.
- Hook registration markers appear.
- `boarding-hook fire` lines, and ideally `boarding-hook-param` lines, appear
  around boarding completion.
- No loot, currency, inventory, quest, or corruption mutation occurs.
- Whale does not arm or grant Piastre during this pass.

Result:

Prepared; pending gameplay test.
