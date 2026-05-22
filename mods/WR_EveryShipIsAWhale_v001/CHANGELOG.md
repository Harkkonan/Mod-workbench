# Every ship is a Whale! Changelog

## 0.2.13 - 2026-05-22

- Added `v015-reward-grant-path-disabled`.
- Added `ENABLE_REWARD_GRANT_PATH=false` as the default safety gate for the old
  runtime grant path.
- Made `F9`, `whale arm`, and `whale poll` log
  `reward-grant-path disabled` unless the grant path is deliberately enabled.
- Kept `whale lore` as the proven display-only Pirate Treasure Delusion bridge.
- Kept `whale ui` as a disabled crash-evidence command only.
- Documented Boarding Completion Scout v004 as Whale's official companion
  boarding reward evidence lane before any hook-aware v016 grant design.
- Added manifest safety metadata for runtime behavior, retired scans, and the
  optional Boarding Completion Scout relationship.

## Test evidence - 2026-05-20

- Runtime-confirmed v014's disabled UI scout marker: `whale ui` logged
  `disabled-after-repeat-crash`, no `ui-currency-class begin class=TextBlock`
  marker appeared after the pass, and no crash occurred.
- Confirmed the safe bridge path still works: `whale lore` wrote the PTD
  direct lore state and PTD v0.58 displayed `Every ship is a whale until
  sunrise.` on a hovered Piastre tooltip.

## 0.2.12 - 2026-05-20

- Added `v014-ui-scout-disabled-after-repeat-crash`.
- Recorded that the first v013 `whale ui` pass found two Piastre tooltip roots
  and two matching `10`-count slot amount candidates, then skipped as
  ambiguous.
- Disabled `whale ui` by default after a second v013 run crashed mid live
  `TextBlock` scan, with no Lua `tonumber` error or normal action-failed
  marker.
- Updated route/cockpit/help text so `whale lore` remains the safe PTD bridge
  path while reward arming waits for a non-crashy writable-slot route.

## 0.2.11 - 2026-05-20

- Added `v013-ui-count-parser-guard`.
- Guarded Whale's visible-count parser after the v012 `whale ui` pass hit a
  `tonumber` range error while testing a level 1 Dandinn character with `10`
  Piastre.
- Clarified that `whale ui 1948` was only an example; focused UI correlation
  should use the visible tooltip amount, such as `whale ui 10`.

## 0.2.10 - 2026-05-20

- Added `v012-narrow-ui-correlation`.
- Narrowed `whale ui` so it reads tooltip item-name/amount TextBlocks and inventory-slot amount TextBlocks instead of collecting text from the broad TextBlock population.
- Added leading-number parsing for PTD-painted tooltip amounts such as `9,999 - Every ship is a whale until sunrise.`
- Added optional focused amount syntax such as `whale ui 1948` for cases where several Piastre/Guinea tooltip counts are alive in the UI.
- Updated cockpit/status output so ambiguous UI evidence does not point directly to `whale arm`; reward grants still require a proven writable tracked Piastre slot.

## 0.2.9 - 2026-05-20

- Added `v011-currency-lore-state-bridge`.
- Added `whale lore`, which writes a small Pirate Treasure Delusion-compatible `CurrencyLoreMarketState.txt` file so PTD can show the display-only line `Every ship is a whale until sunrise.` on Piastre/Guinea tooltips.
- Added `whale lore-clear`, which removes only a Whale-owned state file and skips if another provider owns the file.
- Kept the actual reward multiplier path gated behind the existing `whale ui` / tracked-slot evidence rules; this build does not add new inventory writes.
- Runtime-confirmed the lore bridge: `whale lore` wrote the state file, and PTD v0.58 displayed the Whale line on a Piastre tooltip with no inventory write, reward tracking, or grant path.
- Runtime-tested `whale ui` while hovering Piastre; it found currency tooltip targets but skipped as ambiguous after scanning `701` TextBlocks and matching `525`, with player-reported UI lag of about one second. Keep reward grants blocked until this scout is narrowed.

## Stage 5 cooked-pak review - 2026-05-17

- Decided the current cooked-pak experiment stays ignored as local evidence.
- Kept `build.ps1`, `source/every-ship-is-a-whale-overrides.json`, and `stage/R5` out of Git.
- Added a tracked decision note explaining that safe source can be extracted later only as a fresh reviewed spec, not by promoting generated/extracted files.

## 0.2.8 - 2026-05-17

- Added `v010-guarded-ui-currency-correlation`.
- Borrowed the Pirate Treasure Delusion v0.51 safety pattern for Whale's read-only UI scout: `whale ui` now looks for a hovered Piastre/Guinea tooltip, captures tooltip amount text, then reports matching slot amount badges.
- The guarded UI pass skips instead of guessing when no target tooltip is visible, no tooltip amount is readable, no slot amount matches, or multiple slot candidates match.
- This is still scout evidence only; `whale arm` remains blocked by policy until a real tracked Piastre slot is found.

## 0.2.7 - 2026-05-17

- Added `v009-character-editor-currency-map`.
- Folded in Agent Edit / Character Editor currency evidence: Piastre key `DA_DID_Misc_CoinPiastre_T02`, slug `did_misc_coinpiastre_t02`, tag `ItemData.Misc.CoinPiastre.T02`, max stack `9999`, zero weight, and asset path `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02`.
- Updated runtime discovery to recognize lowercase `count`, nested `item.itemParams`, and exact Piastre identifiers from the editor export.
- Strengthened slot scoring so player default inventory Piastre outranks player action-module and ship/chest Piastre copies.

## 0.2.6 - 2026-05-17

- Added `v008-ui-currency-scout`.
- Added `whale ui`, a safe read-only TextBlock scout for visible Piastre/Guinea/currency widgets.
- Added `whale discovery` as an alias for `whale discover`.
- Updated dashboard allowlist and command dropdown for the UI currency scout.

## 0.2.5 - 2026-05-17

- Added `v007-no-static-lookup`.
- Disabled StaticFindObject Piastre asset lookup by default after v006 crashed immediately after the first static lookup line during live `whale discover`.
- Added `ENABLE_STATIC_PIASTRE_LOOKUP=false`.
- Kept static lookup behind explicit opt-in markers for later isolated testing.

## 0.2.4 - 2026-05-17

- Added `v006-safe-discover`.
- Changed `whale discover` to safe-shallow mode by default after an at-sea crash immediately after logging a ship pawn.
- Skipped live Pawn and PlayerState property probes unless `ENABLE_DEEP_DISCOVERY=true`.
- Limited default discovery and arm scans to safer inventory/view/state classes.
- Added per-class begin/end markers so future crashes identify the exact scan boundary.

## 0.2.3 - 2026-05-17

- Added `v005-dashboard-console-bridge`.
- Registered the `whale` in-game console command with cockpit, status, goals, route, session, mark, config, safe, discover, arm, disarm, poll, and handoff commands.
- Added a Workbench dashboard command bridge using `dashboard-command.txt` and `dashboard-command-ack.txt`.
- Updated the Workbench bridge panel so it can target Whale commands as well as Pirate Treasure Delusion commands.
- Added Whale bridge markers to the log handoff profile.

## 0.2.2 - 2026-05-16

- Hardened the runtime candidate as `v004-runtime-inventory-scan-hardening`.
- Removed stale active cooked-pak build artifacts from this mod folder: old pak build script, pak source spec, `stage/R5`, and `files/pak`.
- Improved Piastre reference detection by checking reflected UObject names instead of only Lua `tostring`.
- Deduplicated repeated views of the same Piastre slot.
- Changed reward tracking to use one best player-looking Piastre slot rather than summing every matching inventory view.
- Added a scan cap for inventory-like arrays.

## 0.2.1 - 2026-05-16

- Hardened the runtime candidate as `v003-runtime-game-thread-polling`.
- Moved repeated Piastre polling onto the game thread before reading/writing live inventory UObjects.
- Switched the armed boarding window timeout from CPU time to wall-clock time.
- Updated README and research notes to reflect the current UE4SS runtime approach instead of the older cooked pak approach.

## 0.2.0 - 2026-05-16

- **Major approach change**: switched from cooked pak-override to UE4SS runtime mod.
- Cooked loot table overrides (31 boarding tables + 3 RSS tables, all tested at 777 Piastre) were proven NOT to control the live boarding reward.
- New approach: monitors player Piastre inventory count at runtime and grants bonus when a boarding reward is detected.
- 10x multiplier (configurable via `config.txt`).
- F9 arms/disarms the boarding bonus window (120s default).
- F11 runs full inventory diagnostic for debugging.
- Dedicated file logging (`WR_EveryShipIsAWhale.log`) with timestamps.
- Host/listen-host only.

## 0.1.0 - 2026-05-15

- Created first lab/candidate cooked pak build under the public name `Every ship is a Whale!`.
- Scales Piastre rows in 31 ship boarding loot tables by `3x`.
- Leaves non-Piastre loot rows unchanged.
- Documents future timed reward and corruption-window modes as hybrid runtime work.
