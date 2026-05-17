# Pirate Treasure Delusion v0.47 Dashboard Command Surface

Reason:
The dashboard dropdown did not expose `ptd paint` or the research smoke session
label, so the test route required the custom command box. In-game feedback also
showed `ptd paint` was not accepted cleanly through the dashboard bridge.

Changes:
- Added dashboard dropdown choices for `ptd paint`, `ptd equipment`,
  `ptd panel`, `ptd effects`, `ptd classes`, and
  `ptd session research_targets`.
- Added the same bounded commands to the Workbench server PTD bridge allowlist.
- Added the same bounded commands to PTD's in-game dashboard bridge allowlist.
- Fixed Clear Pending so it clears the profile for the selected dashboard
  command, which matters when both PTD and Every ship is a Whale are installed.
- Updated `ptd help`, README notes, and changelog to match the actual command
  surface.

Safety:
The added commands are the same bounded F4-F8 actions already available through
the in-game console and hotkeys. Arguments remain limited to `session` and
`mark`.

Next smoke test:

```text
ptd cockpit
ptd research
ptd session research_targets
hover Piastre or Guinea
ptd paint
ptd cockpit
ptd handoff
```

Result:
Passed in game on the Guinea hover route. The dashboard command surface showed
the PTD commands, `ptd session research_targets` worked, and `ptd paint` changed
the visible Guinea display while the mouse was over the inventory item/tooltip.

Log evidence:
- loaded build: `v0.47-dashboard-command-surface`
- session: `research_targets`
- command: `paint`
- target text matches: `2`
- tooltip roots: `2`
- display paints: `2`
- item reported by handoff/status: `guinea`
- `icon-count-paint skipped reason=disabled`
- `no_inventory_writes=true`

Conclusion:
The dashboard bridge can now drive the PTD paint route, and the guarded display
paint path works for Guinea without enabling the old icon-count painter or
writing inventory data. The visual inventory-slot change observed during hover
is still from display text painting; the risky icon count path remained off.
