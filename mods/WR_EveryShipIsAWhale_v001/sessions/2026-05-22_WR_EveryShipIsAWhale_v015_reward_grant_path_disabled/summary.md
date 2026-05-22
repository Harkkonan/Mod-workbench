# Every ship is a Whale! v015 Reward Grant Path Disabled

Date: 2026-05-22

Session label: `v015`

Purpose:
Prepare a cleanup/safety build before the next Boarding Completion Scout reward
hook test.

Change:

- Bumped runtime marker to `v015-reward-grant-path-disabled`.
- Added `ENABLE_REWARD_GRANT_PATH=false` as the default reward-grant safety gate.
- Made `F9`, `whale arm`, and `whale poll` log `reward-grant-path disabled`
  unless the grant path is deliberately enabled.
- Kept `whale lore` as the proven display-only Pirate Treasure Delusion bridge.
- Kept `whale ui` disabled after the repeat v013 live TextBlock scan crash.
- Documented Boarding Completion Scout v004 as the companion evidence lane for
  boarding reward hook proof.

Expected next route:

```text
Restart Windrose
whale ping
whale cockpit
whale session v015
whale lore
run Boarding Completion Scout v004 during boarding completion
do not enable Whale arming
whale arm
whale poll
whale handoff
Workbench Logs > Copy + Prepare Analysis
```

Pass criteria:

- Whale loads as `v015-reward-grant-path-disabled`.
- `whale lore` still writes the PTD display-only state file.
- `whale ui` still logs `disabled-after-repeat-crash` and does not scan live
  `TextBlock` objects.
- `F9`, `whale arm`, and `whale poll` log `reward-grant-path disabled` with
  default config.
- No `REWARD-DETECTED`, `grant-success`, inventory write, or save mutation
  occurs.
- Boarding Completion Scout v004 remains responsible for boarding hook evidence.

Result:

Prepared; pending restart and in-game test.
