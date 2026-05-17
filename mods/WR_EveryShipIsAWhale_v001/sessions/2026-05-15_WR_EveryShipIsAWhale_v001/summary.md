# Every ship is a Whale! v001 Session

Date: 2026-05-15

Status note, 2026-05-16: this is historical pak-attempt evidence only. The active mod is now the UE4SS Lua runtime build documented in the later v004 session. The old pak build script, pak source spec, `stage/R5`, and `files/pak` active artifacts were removed from the mod folder after proof tests showed the cooked loot-table path did not control live boarding payouts.

## Result

Created a cooked `pak-override` candidate that increases Piastre rows in ship boarding loot tables by `3x`.

Public mod name:

`Every ship is a Whale!`

## Evidence

- Source spec: `mods/WR_EveryShipIsAWhale_v001/source/every-ship-is-a-whale-overrides.json`
- Build script: `mods/WR_EveryShipIsAWhale_v001/build.ps1`
- Pak output: `mods/WR_EveryShipIsAWhale_v001/dist/WR_EveryShipIsAWhale_v001_P.pak`
- Workbench folder package pak: `mods/WR_EveryShipIsAWhale_v001/files/pak/WR_EveryShipIsAWhale_v001_P.pak`
- Workbench folder package manifest: `mods/WR_EveryShipIsAWhale_v001/mod.json`
- Release zip: `mods/WR_EveryShipIsAWhale_v001/dist/WR_EveryShipIsAWhale_v001.zip`

## Verification

- Build completed successfully after rename.
- Pak contains 31 boarding loot table overrides.
- Staged Piastre rows were verified after build:
  - Cutter regular boarding: `15-15`
  - Ketch regular boarding: `30-30`
  - Brig regular boarding: `45-45`
  - Frigate regular boarding: `60-60`
  - Frigate SW End big-loot: `1500-1800`
- Pak SHA256:
  `C787078BC0C14D8E54C9CCADA4E36069CE9C04B8320CFE30EF9A692CD58295EF`
- Pak size:
  `36930` bytes

## Future Design Captured

- Current implemented option: `basicMultiplier`.
- Future option: increased yield only during configured in-game time windows.
- Future corruption idea: boarding a ship during a configured time window sets corruption to `90%` of total possible corruption and starts regular corruption loss.
- Future potion idea: drinking a chosen potion during that time window adds `10%` of total possible corruption.

## In-Game Test Needed

Install only `WR_EveryShipIsAWhale_v001_P.pak` into `R5/Content/Paks/~mods`, start Windrose fresh, and confirm Piastre received from boarding matches the staged values.

Workbench install note:

Select the mod folder or release zip, not the raw pak, if using manifest-backed install.

Recommended first lab run:

- Remove unrelated test paks from `~mods`.
- Record Piastre before boarding.
- Board one Cutter or Ketch first.
- Record Piastre after boarding, ship type, and whether the payout was exactly `15` or `30`.
- If that works, test Brig, Frigate, and one big-loot mission.

## First Hauler Observation

User boarded chest-icon Haulers that were visually Ketch ships:

- Level 5 Hauler: `99` Piastre
- Level 3 Hauler: `50` Piastre
- Level 3 Ketch/Hauler: `43` Piastre

Interpretation:

- These values match vanilla Ketch big-loot ranges closely:
  - `DA_LT_Ships_Ketch_Boarding_BigLoot_CJMain`: `40-60`
  - `DA_LT_Ships_Ketch_Boarding_BigLoot_CJEnd`: `80-120`
- If the current `3x` pak had applied to those exact rows, expected values would be:
  - `120-180`
  - `240-360`
- Treat this as a negative/uncertain first lab result until we confirm whether the game was restarted after install and whether the pak override path is winning at runtime.

Next check:

- Restart Windrose fresh with the pak already in `~mods`.
- Board another chest-icon Ketch/Hauler.
- The additional `43` result strengthens the vanilla-range pattern.
- If the payout remains in vanilla range after a confirmed fresh restart, build a runtime checker or load-order/package variant to prove whether the staged `Boarding_BigLoot` values are loaded.
