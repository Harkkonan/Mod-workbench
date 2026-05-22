# Whale Boarding Scout Evidence Lane

Date: 2026-05-22

Evidence label: `project-contributor-input` for direction; future hook and payout proof still requires `local-confirmed` gameplay evidence.

## Decision

Do not literally merge Boarding Completion Scout into Whale yet. Treat
`WR_BoardingCompletionScout_v001` v004 as Whale's official boarding reward
evidence lane.

Whale v015 is a cleanup/safety build:

- `ENABLE_REWARD_GRANT_PATH=false` by default.
- `F9`, `whale arm`, and `whale poll` log `reward-grant-path disabled` unless
  the grant path is deliberately enabled.
- `whale lore` remains the safe display-only PTD bridge.
- `whale ui` remains a disabled crash-evidence command only.
- Boarding Completion Scout remains the read-only hook logger for boarding
  completion evidence.

## Next Test

1. Install Whale v015 and Boarding Completion Scout v004.
2. Restart Windrose.
3. Do not enable Whale arming.
4. During boarding completion, use Boarding Scout `F9` for the hook window.
5. Record visible Piastre reward, ship label/level, and chest icon state.
6. Compare `boarding-hook fire`, `boarding-hook-param`, visible payout, and
   later Character Editor/Workbench evidence.
7. Only after that, design a Whale v016 hook-aware grant path.

## Boundary

This note does not prove that any hook is authoritative for currency rewards.
It records the next safest test lane after the v013 UI scout crash and the v014
disabled-UI marker pass.
