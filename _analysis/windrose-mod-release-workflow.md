# Windrose Mod Release Workflow

Last updated: 2026-05-18

Purpose: provide a repeatable workflow for creating, testing, packaging, publishing, updating, and retiring Windrose mods in a community-standard way.

## 1. Define The Mod

Before creating folders or files, restate the request in plain language when the idea is new, ambiguous, risky, or release-shaped.

Confirm:

- the gameplay fantasy or player-facing goal
- what the mod should change or observe
- whether it sounds like a pak override, UE4SS runtime tool, tool-only workflow, or hybrid
- what assumptions need proof
- what the first safe test should be

Create or confirm:

- public display name
- technical ID
- mod type
- install target
- player/server requirement
- intended behavior
- source assets or runtime targets
- known conflicts
- rollback plan

Example:

```text
Display name: More Clay - 10x Yield - 1h Respawn
ID: WR_ResourceClay_Yield10_Respawn1h
Type: pak-iostore
Install target: listen-host/client
Expected behavior: clay resource behavior changes in hosted sessions
```

## 2. Create A Workspace Folder

Recommended structure:

```text
mods/
  WR_ResourceClay_Yield10_Respawn1h/
    manifest/
      mod.json
    source/
    stage/
    dist/
    sessions/
    notes/
```

Keep generated public packages in `dist/`.

## 3. Make Or Import The Mod Files

For pak mods:

- keep pak basenames stable
- preserve `_P` convention when used
- keep `.pak`, `.ucas`, and `.utoc` together when the mod requires IoStore files
- verify the current game engine/build evidence before choosing tools; local Windrose evidence on 2026-05-18 showed UE 5.6.1 metadata, not UE 4.27
- identify the original source container before packing:
  - original plain `.pak` source: use `repak` and classify as `pak-override`
  - original `.utoc/.ucas` IoStore source: use `retoc` and classify as `pak-iostore`
- record original container type, original basename, packaging tool, and output sidecars in notes or `mod.json`
- mark UE 5.7 packaging tools as unverified for Windrose 5.6.x until a package-load test proves compatibility
- do not publish a package that is missing required IoStore sidecars
- record source cooked asset paths in `mod.json`

For UE4SS Lua mods:

- use `Mods/<ModName>/Scripts/main.lua`
- write `mods.txt` / `enabled.txt` as plain ASCII when the workbench controls them
- include the mod ID in log output
- keep F12 free for Steam screenshots; do not use it for hotkeys, fallback keys, kill switches, scout keys, or dashboard aliases unless the user explicitly overrides the reservation
- keep risky mutation switches off by default
- document and use the UE4SS crash protection pattern: guarded reads, protected calls where practical, capped scans, kill switches, and begin/end/warning markers

## 4. Validate The Package

Check:

- archive has one top-level folder
- no loose root mod files
- `mod.json` exists
- `README.md` exists
- `CHANGELOG.md` exists
- README lists every in-game control, hotkey, scout key, or toggle the mod exposes, including what each key searches for or changes
- README lists every console/dashboard bridge command the mod exposes, including console prefix, dashboard profile, command risk level, and whether it is mobile-safe
- install files are listed in `mod.json`
- pak provenance is documented for cooked asset overrides
- package provenance records source container type, original basename, packaging tool, tool version/path, output sidecars, and checked engine/build evidence
- IoStore families include complete `.pak`, `.ucas`, and `.utoc` sidecars
- file sizes and SHA-256 hashes are recorded before sharing
- release notes draft has been generated and checked against the actual evidence
- uninstall strategy is clear
- conflicts are declared

## 5. Install Into A Controlled Test

Before installing:

- create or update a backup
- snapshot installed mods
- record install target
- record current game version or date
- for inventory, stack, storage, container, custom item, decoration, build-entry, or world-storage mods, record save-risk status and backup location before testing

For pak tests:

- install into the expected `~mods` folder
- remove unrelated test paks unless the session is explicitly a compatibility test
- start the game fresh when testing cooked asset load behavior

For UE4SS tests:

- install/update the runtime tool
- confirm the mod is enabled
- verify the installed UE4SS `Scripts/main.lua`, `Scripts/config.txt`, and README match the intended `stage/` or source build after the latest edit
- confirm log output proves the expected version loaded
- record the restart or no-restart reason for this pass; restart for runtime code/config/package changes, installed-pak changes, or recovery from a bad/crashed state
- start with safe mode enabled (if the mod provides it), then graduate to normal mode after basic proof
- avoid enabling loops/timers until the hotkey-driven scout path behaves safely
- prefer direct hooks and report-only commands before any broad class/function hunt
- keep retired broad scans, static lookups, and field dumps disabled unless the session plan explicitly re-opens them
- if the mod uses log-based scouts, hotkeys, verification markers, or support diagnostics, update the Workbench `Copy + Prepare Analysis` handoff patterns before testing
- if the mod uses the dashboard command bridge, verify the console prefix, bridge profile, `dashboard-command.txt`, `dashboard-command-ack.txt`, full allowlist, and mobile-safe subset before testing
- queue one safe dashboard command, verify the game writes an `ok` acknowledgement, confirm the dashboard refuses to overwrite a pending command, and clear pending only when deliberate
- if using Mobile/LAN, record the LAN mode, paired PIN use, command sent, and that the command belongs to the mobile-safe subset
- run `Copy + Prepare Analysis` after the in-game test and confirm the handoff file includes the mod's important markers

## 6. Create A Test Session

Use session language carefully:

- Install session: proves files were copied, runtime mods were enabled, backups/snapshots were recorded, and installed files are known.
- Gameplay test session: proves the game loaded the mod and the expected behavior, log markers, conflicts, crash result, or rollback result were observed.

An install session is useful evidence, but it is not by itself gameplay proof.
For bridge-enabled runtime mods, save or summarize the latest bridge ack details
and command IDs in the gameplay session. Include whether the test used desktop
dashboard commands, the Mobile/LAN companion, or both.

For Character Editor Agent evidence, record only the export/report folder name,
command used, and distilled conclusion. Do not copy raw Agent JSON dumps,
presets, save UUIDs, account paths, or backup inventories into tracked session
summaries.

Recommended local evidence folder:

```text
_analysis/WindroseModWorkbench/sessions/
  2026-05-15_WR_ResourceClay_Yield10_Respawn1h_v001/
```

This folder is ignored by Git because it may contain copied logs, screenshots,
Companion data, local paths, and other private evidence. Promote only a short
tracked summary into the relevant mod folder:

```text
mods/<ModFolder>/sessions/
  2026-05-15_WR_ResourceClay_Yield10_Respawn1h_v001/summary.md
```

Recommended local-only evidence contents:

```text
session.json
installed-mods.json
ue4ss.log
companion-events.jsonl
companion-map.json
summary.md
screenshots/
```

## 7. Run The Test

Minimum test questions:

- Did the game load the expected files?
- Did UE4SS or the checker confirm expected values?
- Did the dedicated per-mod log and `UE4SS.log` agree on loaded version and command markers?
- Did any Character Editor Agent `health`, `fleet`, `worlds`, or `diff` evidence support the test, and did it stay read-only?
- Did gameplay match the expected behavior?
- Did uninstall restore the previous state?
- Did the mod interact badly with known popular mods?
- Did the Workbench analysis handoff capture the new log markers that Codex needs to review?

For resource mods, record:

- location or world context
- baseline count/yield if known
- modded count/yield
- single-hit behavior
- multi-hit behavior
- respawn timing if relevant

## 8. Write The Summary

`summary.md` should include:

- mod ID and version
- date
- game version or test date
- install target
- installed version actually loaded in the game log
- whether installed files matched staged/source files
- restart or no-restart reason
- files installed
- dedicated per-mod log path and file-log status when applicable
- Character Editor Agent evidence command/report folder when applicable
- in-game controls, hotkeys, scouts, or toggles tested
- exact search targets and useful/missing result markers for each tested key
- expected behavior
- observed behavior
- pass/fail
- crash/no-crash state and newest relevant dump/log timestamp if crash was possible
- uninstall or rollback result
- known risks
- retired unsafe scan shapes or config defaults that must stay disabled
- next action
- whether `Copy + Prepare Analysis` was updated and verified for any new log markers

Use plain language so it can be pasted into Nexus, CurseForge, GitHub, or a Discord support answer.

## 9. Build The Release Archive

Recommended public archive:

```text
WR_ResourceClay_Yield10_Respawn1h/
  mod.json
  README.md
  CHANGELOG.md
  files/
    pak/
      WR_ResourceClay_Yield10_Respawn1h_v001_P.pak
      WR_ResourceClay_Yield10_Respawn1h_v001_P.ucas
      WR_ResourceClay_Yield10_Respawn1h_v001_P.utoc
```

The workbench can also generate convenience installers, but the archive should remain understandable without them. Keep generated installers local-only. Prefer the Workbench Mods page as the normal install route; if a fallback installer is needed, keep one version-neutral helper for that mod. Do not leave old build-numbered `Install-*-v*-Admin.*` or `Run-Install-*-v*-Admin.*` helpers in the mod root after they are obsolete. Future temporary installers belong under ignored `local/` scratch space or should not be generated.

Before publishing or uploading, select the built `.zip` or `.7z` in the Workbench Release Gate. The workspace mod folder is useful for development checks, but the built archive needs its own pass so loose root files, workspace-shaped paths, missing sidecars, stale hashes, and missing provenance are visible before sharing.

Workspace versus archive manifest rule:

- In the source workspace, the canonical editable manifest lives at `mods/<ModName>/manifest/mod.json`.
- In a built/shareable archive, `mod.json` should live at the archive's top-level folder so players and mod managers can find it immediately.
- A generated package folder under `dist/` may contain a copied top-level `mod.json`, but it should be treated as build output, not the editable source manifest.

## 10. Publish

Before publishing, confirm:

- title and description match the mod's actual behavior
- install instructions mention client/server target
- conflicts are listed
- tested game version/date is visible
- Early Access update risk is visible
- changelog is included
- uninstall instructions are included

## 11. Update

For updates:

- before changing an existing runtime/dashboard feature, scan for all current
  references to the command, hotkey, profile ID, version marker, and log marker
- increment public `version`
- increment workbench build if files changed
- copy updated source files to `stage/` so the dashboard installs the correct version
- update `sha256` and `sizeBytes` in `mod.json` for every changed file
- keep `manifest/mod.json` as the canonical editable manifest; if a tracked root `mod.json` package mirror exists for this mod, sync that mirror from the canonical manifest so both match
- keep old release archives
- add changelog entry
- rebuild the dist zip with the updated `mod.json`, `README.md`, `CHANGELOG.md`, and `stage/` contents
- if the Workbench dashboard has cached an old extraction in `PackageCache/`, delete the stale cache folder before re-inspecting
- run the Workbench edit guard before launch, staging, or commit
- after dashboard code edits, run syntax checks for touched dashboard JavaScript:
  `server.js`, `web/app.js`, and `web/mobile.js`
- after runtime source/stage edits, reinstall the runtime mod and verify the
  installed UE4SS `Scripts/main.lua` and `Scripts/config.txt`
- confirm the latest `UE4SS.log` load marker reports the expected version/build,
  not a stale installed copy
- re-run validation (health check should show no errors)
- re-run at least one smoke test
- mark older versions as obsolete only after replacement is verified

## 12. Retire

Retire a mod when:

- the game update breaks it and no fix is planned
- a safer replacement exists
- it was an experiment and should not be public

Retirement notes should include:

- reason
- last known working game version or date
- replacement mod if any
- uninstall instructions
