# Every ship is a Whale!

Host-side Windrose UE4SS Lua mod.

Current workbench build: `v015-reward-grant-path-disabled`

## Purpose

Researches and prepares host-side Piastre reward evidence for ship boarding while keeping the proven Pirate Treasure Delusion lore bridge available.

The first cooked pak attempt changed 31 ship boarding loot tables, but repeated proof builds showed live boarding payouts stayed in vanilla ranges. Later Whale builds carried a runtime inventory monitor that could grant extra Piastre after a detected live reward increase. v015 keeps that code path for future lab reference but disables it by default with `ENABLE_REWARD_GRANT_PATH=false`.

Current implemented mode:

- `currencyLoreStateBridge`: display-only integration with Pirate Treasure Delusion. `whale lore` writes a small `CurrencyLoreMarketState.txt` state file for PTD so Piastre/Guinea tooltips can show a Whale boarding line without changing real currency.
- `runtimeInventoryMonitor`: present but disabled by default. `F9`, `whale arm`, and `whale poll` log `reward-grant-path disabled` unless `ENABLE_REWARD_GRANT_PATH=true` is deliberately set for an isolated lab test.
- `boardingRewardEvidenceLane`: Boarding Completion Scout v004 is the official companion scout for reward-path proof. Use it to capture hook fires during boarding completion before designing a Whale v016 hook-aware grant path.

Planned future modes:

- `timeWindowMultiplier`: increased yield only during configured in-game time windows.
- `timeWindowCorruption`: boarding during a configured time window pushes the player to `90%` of total possible corruption and starts regular corruption loss behavior.
- `timeWindowPotionCorruption`: drinking a chosen potion during that window adds `10%` of total possible corruption.

The future timed/corruption modes need fresh runtime scouting for world time, boarding completion, potion-use events, and corruption state. They are not part of this build.

## Controls

- `F9`: logs `reward-grant-path disabled` with the default v015 config. It does not arm or write Piastre unless `ENABLE_REWARD_GRANT_PATH=true` is deliberately enabled.
- `F10`: print the current Whale status block to the log.
- `F11`: run safe-shallow inventory discovery.
- Console/dashboard bridge: `whale cockpit`, `whale status`, `whale discover`, `whale ui` (disabled crash-evidence marker), `whale lore`, `whale lore-clear`, `whale arm`, `whale disarm`, `whale route`, `whale handoff`.

Bridge profile summary:

- Workbench profile ID: `whale`
- In-game console prefix: `whale`
- Command file: `Scripts/dashboard-command.txt`
- Ack file: `Scripts/dashboard-command-ack.txt`
- Mobile-safe commands: help/ping/cockpit/goals/route/status/config/safe/session/mark/handoff. `whale ui` is no longer a normal test command.
- Desktop-only or in-game-only lab actions: `whale discover`, `whale lore`, `whale lore-clear`, `whale arm`, `whale disarm`, and `whale poll`, because they can affect runtime discovery, cross-mod display state, or the reward-grant window. In v015, `whale arm` and `whale poll` are disabled evidence markers unless `ENABLE_REWARD_GRANT_PATH=true`.

## Settings

Edit `stage/ue4ss/WR_EveryShipIsAWhale/Scripts/config.txt` before install if needed:

- `MULTIPLIER=10`: a `50` Piastre boarding reward becomes `500` total.
- `POLL_MS=500`: how often the armed window checks Piastre.
- `ENABLE_REWARD_GRANT_PATH=false`: disables the old runtime grant path. With the default setting, `F9`, `whale arm`, and `whale poll` log `reward-grant-path disabled` and do not read/write Piastre.
- `BOARDING_WINDOW_SECONDS=120`: auto-disarm timer.
- `MAX_SCAN_ITEMS=250`: maximum item entries inspected per inventory-like array.
- `ENABLE_FILE_LOG=true`: writes `WR_EveryShipIsAWhale.log` beside `main.lua`.
- `ENABLE_CONSOLE_INTERFACE=true`: registers the `whale` in-game console command.
- `ENABLE_DASHBOARD_COMMAND_BRIDGE=true`: lets the Workbench queue allowlisted Whale test commands.
- `ENABLE_DEEP_DISCOVERY=false`: keeps `whale discover` on the safe-shallow path. Leave this off while piloting.
- `ENABLE_STATIC_PIASTRE_LOOKUP=false`: keeps StaticFindObject Piastre lookup out of live tests after a crash.
- `ENABLE_UI_CURRENCY_SCOUT=false`: keeps `whale ui` disabled after the repeat v013 live-UI crash. With the default setting, `whale ui` logs `disabled-after-repeat-crash` and does not touch live TextBlocks.
- `ENABLE_GUARDED_UI_CURRENCY_CORRELATION=true`: historical/lab-only setting for the disabled hover-tooltip-to-slot correlation route. Do not use it for normal testing until a safer route is designed.
- `ENABLE_CHARACTER_EDITOR_CURRENCY_HINTS=true`: uses the Character Editor Piastre identifiers (`DA_DID_Misc_CoinPiastre_T02`, `did_misc_coinpiastre_t02`, `ItemData.Misc.CoinPiastre.T02`) during runtime discovery.
- `ENABLE_CURRENCY_LORE_STATE_BRIDGE=true`: enables `whale lore`, a display-only state-file bridge for Pirate Treasure Delusion.
- `CURRENCY_LORE_MESSAGE=Every ship is a whale until sunrise.`: the PTD tooltip line Whale writes for the integrated lore smoke test.

## Pirate Treasure Delusion Integration

`whale lore` writes a small key/value file into the installed Pirate Treasure Delusion `Scripts` folder:

```text
CurrencyLoreMarketState.txt
```

PTD remains responsible for detecting and repainting the visible Piastre/Guinea tooltip. Whale only provides the temporary lore state and message:

```text
Every ship is a whale until sunrise.
```

Use `whale lore-clear` to remove a Whale-owned state file. It refuses to clear the file if another provider wrote it, so a future Drowned Merchant market state is not wiped accidentally.

## Boarding Completion Scout Evidence Lane

Do not merge Boarding Completion Scout into Whale yet. For v015, it is the official companion scout for reward-path proof.

Next gameplay test:

1. Install Whale v015 and Boarding Completion Scout v004.
2. Do not enable `ENABLE_REWARD_GRANT_PATH`.
3. During boarding, press Boarding Scout `F9` after boarding starts and before the final crew quota kill.
4. Finish boarding, note the visible Piastre reward, then compare `boarding-hook fire`, `boarding-hook-param`, visible payout, and later Character Editor/Workbench evidence.
5. Use that evidence to design a Whale v016 hook-aware grant path.

## Install Target

- Type: `ue4ss-lua`
- Target: `ue4ss/Mods/WR_EveryShipIsAWhale` inside the Windrose install
- First test target: host/listen-host
- Client-only multiplayer behavior: not supported

## Test Flow

1. Install this mod through the Workbench or copy the staged `stage/ue4ss/WR_EveryShipIsAWhale` folder into the UE4SS `Mods` folder.
2. Start Windrose fresh as host.
3. Confirm the log contains `v015-reward-grant-path-disabled loaded`.
4. From the Workbench bridge, queue `whale cockpit`, then `whale discover`.
5. Do not run `whale ui` for slot proof; it is disabled after the repeat v013 live-UI crash.
6. Queue `whale lore`.
7. With Pirate Treasure Delusion installed, use the proven PTD trigger route and hover Piastre/Guinea to confirm the display-only Whale line.
8. Run Boarding Completion Scout v004 for hook evidence during boarding completion.
9. Do not enable Whale arming. With default v015 config, `whale arm` and `whale poll` should only log `reward-grant-path disabled`.
10. Queue `whale status` and `whale handoff`.
11. Check `WR_EveryShipIsAWhale.log` for `currency-lore-state written`, `dashboard-bridge command-ack`, `reward-grant-path disabled`, and any disabled/crash markers.

Current evidence gate:

- The `whale lore` bridge is runtime-confirmed: Whale wrote the PTD state file
  and PTD v0.58 displayed `Every ship is a whale until sunrise.` on a Piastre
  tooltip with `display_paints=2`, `icon_paints=0`, and no inventory writes.
- The first `whale ui` pass while hovering Piastre was useful but not clean:
  it found Piastre tooltip targets, then skipped the guarded correlation because
  three slot amount candidates matched the visible tooltip counts. It scanned
  `701` TextBlocks, matched `525`, produced `reports=40`, and the player felt
  about a one-second UI lag.
- v013 keeps the narrowed `whale ui` route and fixes the count parser after a
  `tonumber` range error occurred on a level 1 Dandinn test with only `10`
  Piastre. `whale ui <visible amount>` should use the current tooltip count,
  not a hardcoded example value.
- The repeat v013 `whale ui` pass crashed after `ui-currency-class begin
  class=TextBlock`, with no Lua `tonumber` error or normal `console-action`
  failure marker. v014 disables `whale ui` by default and records
  `disabled-after-repeat-crash` instead of scanning live UI objects.
- v014 is runtime-confirmed for the disabled UI scout safety marker:
  `whale ui` logged `ui-currency-scout skipped reason=disabled-after-repeat-crash`,
  exact log checks found zero `ui-currency-class begin class=TextBlock` lines
  after the pass, no crash occurred, and `whale lore` still wrote the PTD
  display-only state file.
- v015 is a cleanup/safety build prepared for the Boarding Completion Scout
  evidence lane. It disables the Whale reward grant path by default and makes
  `F9`, `whale arm`, and `whale poll` emit `reward-grant-path disabled` unless
  `ENABLE_REWARD_GRANT_PATH=true`.
- Keep `ENABLE_DEEP_DISCOVERY=false` and `ENABLE_STATIC_PIASTRE_LOOKUP=false`.
- Keep `ENABLE_REWARD_GRANT_PATH=false` until Boarding Completion Scout v004
  proves the relevant hook path during boarding completion.
- Treat Character Editor Agent Piastre evidence as target mapping, not proof that a live grant is safe.
- Do not arm or rely on reward grants until the log proves a real tracked
  Piastre slot, not just visible UI amount text.

## Cooked-Pak Experiment Decision

Stage 5 review keeps the old cooked-pak experiment as ignored local evidence.
Do not force-add `build.ps1`, `source/every-ship-is-a-whale-overrides.json`, or
`stage/R5`. The staged `R5` tree contains generated/extracted loot-table JSON
and is unsafe to track. A safe tracked cooked-data lab spec may be created later
only from reviewed conclusions, not by promoting the current ignored files.

Decision record:

- `notes/cooked-pak-experiment-review-2026-05-17.md`

## Compatibility

The default v015 Whale path does not grant Piastre. If the reward grant path is deliberately enabled in a future isolated lab test, it can stack with other mods that grant Piastre or change inventory values. Disable one mod if rewards become larger than intended.

## Safety And Limitations

- No save files are edited directly.
- Reward grants are disabled by default in v015. `F9`, `whale arm`, and
  `whale poll` log `reward-grant-path disabled` unless deliberately enabled.
- If `ENABLE_REWARD_GRANT_PATH=true` is enabled for a future isolated lab test,
  any Piastre increase while armed can trigger the bonus, not only boarding rewards.
- Inventory field names are discovered at runtime, so a Windrose update may require another diagnostic pass.
- Character Editor evidence says Piastre is a stack item, not a single wallet: player default inventory slot `0`, player action module, and ship inventory can all contain Piastre. Whale now prefers the player default target and downranks ship/action copies.
- `whale ui` is disabled by default after the repeat v013 live-UI crash. Read-only UE4SS UI scans can still crash if they touch stale or unsafe widget objects.
- Keep this in `lab` until Boarding Completion Scout evidence supports a hook-aware grant design and a later in-game test proves the grant and uninstall paths.

## Uninstall

Remove `WR_EveryShipIsAWhale` from `R5/Binaries/Win64/ue4ss/Mods/` and remove or disable its UE4SS mods entry if the installer created one.
