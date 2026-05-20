# Pirate Treasure Delusion v0.58 Helmet-Only Blocked No-Effects Plan

Date: 2026-05-20

Session label: `ptd_v058_helmet_only_blocked_no_effects`

Purpose:
Prepare the next PTD in-game pass after the v0.57 direct helmet scout crash and
the v0.58 Whale connected-lore success. This pass deliberately does not refresh
the status/effect trigger with `ptd effects`. It checks that a fresh session
with only the Conquistador helmet does not accidentally open the paint gate.

Setup:
- Fresh Windrose restart.
- Wear only the Conquistador helmet if practical, not the full Conquistador set.
- Do not open Character Effects before this pass. The project owner observed
  that armor-set statuses may appear only after the Character Effects page is
  opened and has had a couple seconds to populate.
- Do not run `ptd effects` before or during this pass.
- Optional: `whale lore` may already have written a direct lore state. PTD
  should still refuse to paint if the trigger gate is blocked.

Expected route:

```text
ptd ping
ptd cockpit
ptd session ptd_v058_helmet_only_blocked_no_effects
ptd triggers
ptd helm
hover Piastre
ptd piastre
ptd handoff
Workbench Logs > Copy + Prepare Analysis
```

Pass criteria:
- PTD loads as `v0.58-connected-lore-state`.
- `ptd helm` logs only the disabled-after-crash marker and does not read live
  equipment fields.
- `ptd triggers` shows the paint gate blocked because no status/effect trigger
  was observed in this fresh run.
- `ptd piastre` logs `blocked-trigger-gate`.
- `display_paints=0`, `icon_paints=0`, and `no_inventory_writes=true`.
- No crash, inventory mutation, save mutation, count edit, slot badge paint, or
  tooltip text persistence occurs.

Stop conditions:
- `ptd helm` appears to resume live equipment property walking.
- The paint gate becomes allowed without a deliberate status/effect refresh.
- PTD paints a tooltip during this blocked pass.
- Windrose crashes or stalls badly.

Result:
Prepared for the next in-game test. Runtime result pending.

Outcome:
If this pass succeeds, the next design move is not to keep using the set-bonus
status/effect signal as a helmet trigger. It is to investigate a safer
helmet-only route from static/UI/save-editor evidence without walking live
equipment properties during gameplay.
