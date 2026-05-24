# Windrose Community Mod Standard

Last updated: 2026-05-23

Purpose: define stable rules and workflows for Windrose mods so files made by Windrose Mod Workbench can be understood by other modders, server hosts, mod managers, and future chats.

This standard complements `WINDROSE_MOD_WORKBENCH_REWRITE_PLAN.md`. That legacy-named file is the current Workbench charter and process guide. This document defines how mods should be named, packaged, described, tested, installed, and released.

## Core Principles

- Prefer stable community nouns: mod, pak, profile, runtime tool, session, export, manifest, backup, install target.
- Keep experiment names out of public-facing package identity unless the experiment becomes the actual mod.
- Every mod should be understandable from its files, manifest, README, and release notes without needing chat history.
- Every installed mod should be removable without guessing what it changed.
- Every shared mod should record what game version, install target, and test workflow it was validated against.
- Every toolchain, source, compatibility, dependency, and conflict claim should be traceable to local evidence, an official source, a dated community claim, or an explicit `unverified` label.

## Transparency And Reviewer Notes

Windrose mods should be understandable to curious players and newer modders, not only to expert reviewers reading Git diffs.

Before sharing a release-shaped mod, add a plain-language `How It Works` or `Reviewer Notes` section to the mod README. It should explain:

- what the mod changes and what it deliberately does not change
- the main files or packages a reviewer should inspect first
- the main flow of the Lua tool or cooked-data override
- safety boundaries, risky commands, disabled features, and rollback expectations
- the proof or test evidence behind any claim that the mod works

For UE4SS Lua mods, keep code comments kind rather than noisy:

- Comment the non-obvious or risky sections: broad searches, mutation, UI writes, dashboard bridge handling, crash guards, caps, fallbacks, and rollback behavior.
- Explain why a section exists or why it is constrained.
- Do not comment every assignment, every helper, or self-explanatory control flow.
- If the script is large, prefer a README code map over heavy inline commentary.

For pak or IoStore mods, the README or notes should explain the changed cooked assets, rows, tables, or sidecar groups; why those targets were chosen; what evidence proves the route; and how removal restores vanilla behavior.

Truthfulness matters more than polish. Mark unproven behavior as `unverified`, keep lab work labeled as lab, and do not write around uncertainty to make a mod sound more complete than it is.

## Request Reflection Rule

When the user describes a new mod idea, reports a crash, asks for a workflow change, or uses uncertain technical language, Codex should sometimes restate the request in plain language before acting.

Use this especially when the next step could create files, change a manifest, install a mod, delete/retire work, interpret a crash, or turn a gameplay idea into technical mod architecture.

The restatement should briefly include:

- what the user appears to want
- the likely gameplay purpose
- what kind of mod or workflow this sounds like
- any risky assumption being made
- what Codex is about to change, investigate, or build

Keep it lightweight. Do not turn every tiny command into paperwork. The purpose is to prevent terminology drift, accidental scope creep, and confidently building the wrong thing.

Context for future chats:

- The project owner is an experienced gamer and mod user, including heavy Skyrim load-order experience, but does not have formal computer science or Unreal modding training.
- Prefer plain-language confirmation when translating player-facing ideas into pak overrides, UE4SS runtime tools, manifests, release states, or test sessions.
- Treat the user's gameplay intuition as important evidence, then map it carefully to the technical system.

## Mod Type Vocabulary

Use one of these values in manifests, UI labels, filters, and package validation:

- `pak-override`: cooked asset override distributed as `.pak`.
- `pak-iostore`: cooked asset override distributed as `.pak`, `.ucas`, and `.utoc`.
- `ue4ss-lua`: UE4SS Lua mod with `Scripts/main.lua`.
- `ue4ss-cpp`: UE4SS native mod with `dlls/main.dll`.
- `windroseplus-server-script`: server-side WindrosePlus script or configuration.
- `tool-only`: external helper app that does not install game content.
- `hybrid`: package containing more than one mod type.

Avoid vague type names such as `tuner`, `checker`, `test thing`, or `misc` in public metadata.

For pak-style mods, record package provenance before choosing `pak-override` or `pak-iostore`. A `.pak` can be only part of an IoStore group, so the Workbench should know whether the original asset came from plain `.pak` content or `.utoc/.ucas` IoStore content.

## Install Target Vocabulary

Use one or more of these values:

- `client`: player game install.
- `listen-host`: player-hosted session from the normal game client.
- `dedicated-server`: Windrose dedicated server install.
- `ue4ss-runtime`: UE4SS `Mods` folder.
- `workbench-only`: files used only by the workbench.

The workbench should always show whether a mod must be installed by:

- host only
- all players
- dedicated server only
- client plus dedicated server
- unknown or unverified

Default to `unknown or unverified` for mods that touch inventory, stacks, storage, ships, quests, build ownership, fast travel, custom items, or save data until a test session proves the client/server requirement. Community research indicates Windrose is heavily client-authoritative, so server-only claims need direct evidence.

## Runtime Hotkey Rules

Testing builds should not register runtime hotkeys by default. Use in-game
console commands and Workbench dashboard bridge commands for scout routes,
diagnostics, status reports, handoff markers, and kill/stop actions. Hotkeys can
be reconsidered for a release build only after an explicit design decision and a
conflict review.

F12 is reserved for Steam screenshots across the Workbench. UE4SS runtime mods,
dashboard bridge aliases, fallback keys, scout keys, and kill switches must not
bind F12 unless the user explicitly asks to override the reservation.

When a runtime mod exposes hotkeys:

- State why console/dashboard commands are not enough for the release use case.
- Choose keys that do not conflict with Steam, UE4SS console access, or the
  mod's existing controls.
- Keep `Scripts/config.txt`, `Scripts/main.lua`, README controls, manifest
  runtime markers, dashboard bridge allowlists, and Copy + Prepare Analysis
  text in sync.
- If an old build used F12, move the action to another key and leave historical
  session notes intact as history rather than current instructions.

## Public Naming Rules

Use readable names that tell a player what the mod does:

```text
More Clay - 10x Yield - 1h Respawn
Fast Crafting - 10x Output
Longer Lanterns - 2x Duration
```

Use technical IDs that sort and diff well:

```text
WR_ResourceClay_Yield10_Respawn1h_v001
WR_Crafting_Output10_Instant_v001
WR_Lantern_Duration2_v001
```

Rules:

- Use `WR_` for workbench-generated package IDs unless the author chooses a brand prefix.
- Use PascalCase or clear alphanumeric tokens.
- Avoid spaces in technical IDs and pak basenames.
- Use lowercase file extensions.
- Use `v001`, `v002`, etc. for workbench build iterations.
- Use semantic release versions separately, for example `1.0.0`, when publishing.
- Keep variants as metadata, not only filename text.

## Pak Naming Rules

Pak-style files should end in `_P` before the extension when following the common Unreal/Windrose convention:

```text
WR_ResourceClay_Yield10_Respawn1h_v001_P.pak
WR_ResourceClay_Yield10_Respawn1h_v001_P.ucas
WR_ResourceClay_Yield10_Respawn1h_v001_P.utoc
```

If a mod uses multiple pak groups, each group must be listed in `mod.json`.

## Pak And IoStore Provenance Rules

Community Discord research from 2026-05-18 recorded a practical packaging claim:

- If the original asset came from plain `.pak` content, repack it as `.pak` with `repak`.
- If the original asset came from IoStore content, repack it with `retoc` and preserve the `.pak`, `.utoc`, and `.ucas` sidecar group.
- Do not assume `.pak` alone is complete when the original content path was represented by `.utoc/.ucas`.
- Treat missing IoStore sidecars as a release blocker, not a harmless warning.
- Record the original container type, original basename, packaging tool, and package type in the manifest or mod notes.

Rule of thumb:

- Original `.pak` source -> `pak-override`, `repak`, `.pak` output.
- Original `.utoc/.ucas` source -> `pak-iostore`, `retoc`, `.pak/.utoc/.ucas` output.
- Treat the `repak` / `retoc` split as community guidance until a local package-load test or official tool source proves the exact package route for the current Windrose build.

Engine-version rule:

- Verify the current Windrose build before choosing UnrealPak or IoStore tools.
- Check `_analysis/windrose-compatibility-matrix.md` before recommending Unreal Engine installs, UnrealPak, `repak`, `retoc`, UE4SS versions, FModel settings, install paths, or package layouts.
- Local evidence on 2026-05-18 showed Windrose reporting UE 5.6.1 metadata, not UE 4.27.
- Do not require UE 4.27 for Windrose unless a specific future test proves the current target needs a UE 4.27 tool.
- Treat UE 5.7 packaging tools as unverified for Windrose 5.6.x until a package-load test proves compatibility.
- Record the game build, observed engine metadata, packaging tool path, and packaging tool version in pak/IoStore test notes.

## Research Evidence Rules

Use the evidence labels defined in `_analysis/windrose-agent-research-and-standards-workflow-2026-05-19.md`:

- `local-confirmed`
- `official-source`
- `community-claim`
- `project-contributor-input`
- `volatile-web-count`
- `unverified`

Rules:

- Treat ChatGPT answers, Discord messages, forum posts, and remembered facts as leads until they are checked and labeled.
- When platform rules, game intent, server-authority boundaries, permissions, or safety impact are ambiguous, choose the conservative interpretation, document the reasoning, and do not treat ambiguity as permission to publish, automate, or affect other players.
- Treat invited contributor feedback as `project-contributor-input`, not as a public web/community claim. Record contributor role, date, scope, and permission before turning it into durable requirements.
- Do not publish or commit raw private artwork, personal notes, photos, or source files from contributors unless Brian explicitly approves that artifact for the repo.
- Do not use `project-contributor-input` as proof that a mod works, a package loads, or a runtime scan is safe unless paired with `local-confirmed` test evidence.
- Do not write live mod counts, active project counts, contest status, or store/news status as durable facts unless they have a checked date and `volatile-web-count` label.
- Do not convert a community packaging tip into a release rule until it is backed by local package-load evidence or a clearly documented official source.
- Keep source links, checked dates, and evidence labels close to the claim they support.
- If evidence changes, update the compatibility matrix before changing manifests, install instructions, or release status.

## Decision Index And Retired Knowledge Rules

Use `_analysis/windrose-mod-decision-index.md` before reviving an old package, runtime scout, install path, cooked-data route, or crash-recovery idea.

Rules:

- Keep each mod's current route visible in its manifest, README/notes, release-readiness audit, and decision index.
- For complex experimental mods, keep a small `CURRENT-STATE.md` in the mod root. Treat it as the first current-truth card to read, not as release proof by itself.
- If a route has a `notes/known-working-paths.md` ledger, read it before changing behavior that used to work.
- Preserve retired or deferred routes as lessons, not install instructions.
- If an older note contains install commands, package references, pak/IoStore references, UE4SS runtime instructions, or generated-file paths that are no longer current guidance, add a top-of-file `Current Status Banner`.
- Do not promote generated `stage/` or `dist/` files, raw FModel exports, crash logs, private saves, or local tool output because an old note mentions them.
- If the decision index, manifest, release audit, current-state card, and notes disagree, run a Standards Reviewer reconciliation before editing or packaging. The decision index is a map and review trigger, not proof and not a permanent blocker.

## Regression Review Rule

Before changing a behavior that has worked in an earlier build, record the regression review in the mod README, current-state card, note, or session summary:

- the known-working path or proof session;
- what changed after that proof;
- whether the older evidence is fresh, stale, superseded, or still current;
- the smallest test that can prove the regression or fix.

For live UI mods, logs alone do not prove player-visible behavior. Tooltip paint, hover behavior, readability, humor, and player feel need a human observation note before they can be promoted as visible proof.

## Unreal Asset Naming Compatibility

Use Unreal-style asset naming when creating, cataloging, or documenting Windrose asset targets.

Adopted guidance from Epic's recommended Unreal asset naming conventions, with Allar/Gamemakin and ProjectRules used as supporting references:

- Treat naming conventions as a practical search and maintenance tool.
- Prefer identifiers made from ASCII letters, numbers, and underscores.
- Avoid spaces, unicode, slashes, and punctuation in technical identifiers.
- Prefer Epic-style asset names shaped as:

```text
AssetTypePrefix_AssetName_Descriptor_OptionalVariant
```

- Prefer recognizable Unreal prefixes when classifying asset names, such as `BP_`, `WBP_`, `AC_`, `BI_`, `DA_`, `DT_`, `CT_`, `E_`, `F_`, `GE_`, `GA_`, `M_`, `MI_`, `PM_`, `PHYS_`, `PPM_`, `T_`, `SK_`, `SKEL_`, `SM_`, `S_`, `FXE_`, `FXS_`, `FXF_`, `ABP_`, `AM_`, `AS_`, `BS_`, `LS_`, `MS_`, `MP_`, `MPR_`, `MO_`, `SNAP_`, and `RCP_`.
- When the project creates an original cooked asset or original Unreal-side content, prefer the Epic-style pattern above.
- When the project overrides an existing Windrose cooked asset, preserve the exact original cooked asset path and filename. Do not rename game-owned assets just to satisfy our style guide.
- When Epic, Allar, ProjectRules, and the shipped game differ, use this priority:
  1. exact shipped Windrose cooked path for overrides
  2. Epic's official naming convention for original assets and catalog metadata
  3. Allar/Gamemakin or ProjectRules conventions as supporting fallback

For relationship-library records, split names into searchable parts when possible:

```text
assetPrefix:
baseAssetName:
descriptor:
variant:
suffix:
originalCookedPath:
windroseDisplayName:
runtimeClass:
confidence:
```

Examples:

- `WBP_PlayerEquipment_Panel` should be searchable as widget/UI, equipment, player equipment, and `WBP_`.
- `DA_Mineral_Clay_T01_Params` should be searchable as data asset, mineral, clay, tier 01, params, and `DA_`.
- `GE_Wpn_Shared_Bleed_StatusEffect` should be searchable as gameplay effect, weapon, bleed, status effect, and `GE_`.
- `SM_Table_Oak_A` should be searchable as static mesh, table, oak descriptor, variant A, and `SM_`.

Rule of thumb:

- Use Unreal naming style for our created/cataloged metadata.
- Use exact Windrose names for actual override paths.
- Store both in `mod.json`, session summaries, and Asset Library relationship records when they differ.

## Archive Layout Rules

Do not put loose mod files at the zip root.

Preferred archive shape:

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

UE4SS Lua archive shape:

```text
WR_ClayRuntimeInspector/
  mod.json
  README.md
  CHANGELOG.md
  files/
    ue4ss/
      WR_ClayRuntimeInspector/
        Scripts/
          main.lua
          config.txt
```

The workbench may generate installer scripts, but the mod archive itself should remain understandable without them.

Installer helper rule:

- Primary install route should be the Workbench Mods page or a validated release archive.
- A mod may keep one local-only, version-neutral fallback installer when it is genuinely useful for administrator-rights installs.
- Do not keep build-numbered installer piles such as `Install-<Mod>-v001-Admin.ps1` or `Run-Install-<Mod>-v001-Admin.cmd` in a mod root after the build moves on.
- Future generated installers should be temporary local files under `local/` or another ignored scratch folder, or not generated at all.
- Versioned admin installers are not release evidence and should be flagged by cleanup tooling as retired local installer clutter.

Before sharing, validate the built archive rather than only the workspace mod folder. The Release Gate should check that the `.zip` or `.7z` has one top-level folder, top-level `mod.json`/`README.md`/`CHANGELOG.md`, manifest-listed files under clear `files/pak` or `files/ue4ss` layout, complete IoStore sidecars, recorded sizes, recorded SHA-256 hashes, and package provenance. Workspace folders can be inspected during development, but the final upload/archive should get its own release-gate pass.

Release notes should be generated from checked metadata when possible. The draft should name the mod ID, version, release channel, confidence, install targets, package files, pak/IoStore provenance, linked test evidence, known risks, and uninstall strategy. Treat the draft as a truthfulness aid: polish wording by hand if needed, but do not remove uncertainty or missing proof.

## Manifest Rule

Every generated or imported mod should have a `mod.json` manifest.

Manifest location depends on context:

- Workspace source: `mods/<ModName>/manifest/mod.json` is the canonical editable manifest.
- Built archive/package: `mod.json` should be copied to the package's top-level folder.
- Generated `dist/` package folders may contain top-level `mod.json` copies, but those are build outputs and should not replace the workspace source manifest.

The manifest is the source of truth for:

- mod identity
- version
- author
- mod type
- install targets
- files
- dependencies
- conflicts
- source assets touched
- game version tested
- test sessions
- uninstall rules
- known risks

See `_analysis/windrose-mod-manifest-schema.md`.

## README Controls, Hotkeys, Console, And Dashboard Bridge Rule

Every mod README should include an in-game controls, hotkeys, console, or dashboard bridge section when the mod exposes player actions, debug keys, scouts, toggles, runtime tools, or Workbench-routed commands.

Minimum contents:

- key or shortcut
- function in plain language
- exact search or scan target, such as object class, asset family, widget tree, inventory slot, loot table, recipe family, status effect, or runtime field
- important terms, class names, field names, widget names, asset paths, or log prefixes the key is looking for
- whether it changes gameplay, reads data only, or opens a diagnostic/scout
- when to press it, such as main menu, loaded world, inventory screen open, after boarding, or after a crash
- expected log marker or visible result, if any
- what counts as a useful hit, miss, inconclusive result, or crash/unsafe result
- risk level for the key, especially if it is lab-only or crash-prone
- console prefix and command name when the action is callable from the in-game console
- dashboard bridge command file and acknowledgement file when the action is callable from the Workbench
- whether the command is desktop-only or allowed from the Mobile/LAN companion
- pending-command behavior, ack/result markers, and command ID format

Command access tiers:

- `read-only`: reports status, writes a log marker, prints config/safety state, or prepares handoff evidence without scanning broadly or changing live state.
- `scout`: bounded discovery, UI-only diagnostics, or display-only checks with caps, crash markers, and no inventory/economy/world writes.
- `mutating-lab`: changes runtime gameplay, actor fields, visual state, loops, timers, pickup range, AI/spawner behavior, or starts/stops an armed pass. These commands are desktop-only and require explicit Workbench confirmation.
- `server-risk`: inventory, currency, save, economy, progression, ownership, spawning, duplication, server authority, or other commands that could affect other players or a shared world. These stay blocked in the normal Workbench bridge and must not ship in public packages.

Bridge-enabled manifests should declare `bridgeCommandAccess` or `commandAccess`
for every non-trivial command. Mobile/LAN may expose `read-only` commands and
only explicitly mobile-safe `scout` commands. Mobile/LAN must never expose
`mutating-lab` or `server-risk` commands.

For UE4SS mods, the README hotkey list should agree with:

- `Scripts/config.txt`
- `Scripts/main.lua`
- `mod.json` `runtimeMarkers` or profile marker definitions
- the Workbench dashboard bridge profile and mobile-safe subset
- latest test session summary
- Workbench `Copy + Prepare Analysis` handoff patterns

## Workbench Mod Folder Layout

All active mods should live under `mods/`. Root-level mod folders should be treated as temporary and moved into the standard layout.

For UE4SS mods:

```text
mods/
  PirateTreasureDelusion/
    manifest/
      mod.json
    README.md
    CHANGELOG.md
    source/
      ue4ss/
        PirateTreasureDelusion/
          README.txt
          Scripts/
            main.lua
            config.txt
    stage/
      ue4ss/
        PirateTreasureDelusion/
          Scripts/
            main.lua
            config.txt
    dist/
    sessions/
    notes/
```

For pak mods:

```text
mods/
  WR_ResourceClay_Respawn60_v001/
    manifest/
      mod.json
    README.md
    CHANGELOG.md
    source/
    stage/
      R5/
        Content/
          Paks/
            ~mods/
              WR_ResourceClay_Respawn60_v001_P.pak
    dist/
    sessions/
    notes/
```

Folder meanings:

- `source`: editable source files and working inputs.
- `stage`: install-ready folder layout used for local testing.
- `dist`: generated archives or release packages only.
- `sessions`: test evidence tied to this mod.
- `notes`: mod-specific research notes that are too narrow for the main journal.
- `manifest`: machine-readable metadata such as `mod.json`.

Rule:

- Edit in `source`.
- Assemble or copy to `stage` for installation tests.
- Generate archives in `dist`.
- Do not hand-edit `dist`.
- Do not keep active mod folders at the workspace root.

## Load Order Rules

The workbench should detect and record load-order intent. Avoid using random `zzz` prefixes unless a compatibility patch truly needs to load late.

Recommended ranges:

```text
000-099 frameworks and libraries
100-299 balance/gameplay data
300-499 quality-of-life and UI
500-699 cosmetic/audio
700-899 compatibility patches
900-999 last-load emergency overrides
```

If a package depends on load order, explain it in `mod.json` and `README.md`.

## Conflict Rules

The workbench should warn when two mods:

- contain the same pak basename
- stage the same cooked asset path
- edit the same known gameplay target
- share a UE4SS mod folder name
- both claim a last-load prefix
- both modify the same install target with unknown compatibility

Conflict severity:

- `info`: overlap is probably harmless.
- `warning`: overlap may make one mod override another.
- `blocker`: installing both is likely broken or unsafe.

## Backup And Rollback Rules

Before installing or removing mods, the workbench should create or update:

- `installed-mods.json`
- `install-history.jsonl`
- a backup of replaced files
- a restore point description

Rollback should not depend on remembering a chat conversation.

## Community Source Rules

Discord modding-info guidance from 2026-04-28 named Nexus Mods and CurseForge as the trusted Windrose mod platforms.

Workbench publishing and import rules:

- Prefer Nexus or CurseForge project pages for public sharing.
- Do not treat raw Discord file uploads, shortened links, masked links, or unexplained download buttons as safe sources.
- When importing from outside Nexus or CurseForge, mark the source as untrusted or manually verified until a review proves otherwise.
- Record imported or reviewed package trust in `mod.json` `sourceTrust.status`: `nexus`, `curseforge`, `manual-review`, `untrusted`, `unknown`, or `workbench-authored`.
- Pair `sourceTrust` with `sourceUrl`, `checkedDate`, `evidenceLabel`, notes, and permission boundaries when available.
- Treat `sourceTrust` as source-policy evidence only. It does not prove a mod works, loads, or is safe.
- Public posts should include a real project link, install requirements, compatibility notes, optional requirements, and rollback notes.
- Keep third-party mod author assets, cooked content, and file dumps out of Workbench packages unless permission and redistribution rights are clear.

Entry behavior rule:

- For item, decor, recipe, build-menu, or UI-entry mods, record `entryBehavior.kind` as `replacement`, `hidden-entry-reuse`, `new-user-facing-entry`, `original-new-entry`, `not-applicable`, or `unknown`.
- Do not claim "new item", "new recipe", "new decor", or "new build entry" publicly unless the route is documented and test evidence supports it.
- When a mod reuses hidden, unreleased, or existing game entries, say that plainly in the README so players and reviewers understand the real route.

## Testing Rules

Every release candidate should have at least one test session folder.

Session types:

- Install session: records Workbench install actions, backups, enabled runtime mods, file hashes/sizes, and installed-file snapshots.
- Gameplay test session: records an in-game run, expected and observed behavior, log markers, crash status, conflicts, confidence, and rollback/uninstall result.

Install sessions are required evidence for install safety. Gameplay test sessions are required before a mod can be called working or stable.

Recommended session contents:

```text
session.json
installed-mods.json
installed-files.json
ue4ss.log
companion-events.jsonl
companion-map.json
summary.md
screenshots/
```

Minimum `summary.md` contents:

- mod ID and version
- game version or build date if known
- install target
- test world/session type
- expected behavior
- observed behavior
- pass/fail result
- known risks

## Performance Evidence Publication Rule

When a mod has gameplay-impact risk, its published README, changelog, or
release notes should include a concise performance evidence summary. This is
especially important for UE4SS runtime mods, UI scans, repeated watches, actor
scouts, inventory/toolbelt interactions, or anything the player can feel while
menus, combat, dragging, splitting, trading, looting, or storage are active.

The publishable summary should include:

- the tested scenario, such as normal play, inventory open, toolbelt hover,
  combat, container UI, trade UI, or long menu hold;
- the tested game version or test date;
- whether the mod was idle, scanning, armed, painting, or actively changing
  behavior;
- plain-language player feel, including tooltip delay, input delay, stutter,
  UI freeze, menu responsiveness, or no noticeable change;
- summarized CPU, memory, thread, or sample-window findings when captured;
- the design consequence, such as "kept manual only", "shortened watch",
  "disabled by default", "no obvious added pressure", or "not release-ready".

Raw performance CSVs, full UE4SS logs, crash dumps, screenshots with private
details, save paths, and machine-specific captures stay local-only unless they
are deliberately sanitized for support. The published product should carry the
human-readable conclusion and enough test context to be honest, not bulky local
evidence files.

## Log Handoff Rules

If a mod uses `UE4SS.log` as part of its test, scout, debug, verification, install, or support workflow, the Workbench log handoff must be kept current with that mod.

Required when adding or changing mod log output:

- Define stable log prefixes in the mod, such as `[ModId]` plus a version/load line.
- Record the important hotkey or feature markers in the mod README and test session summary.
- Update the Workbench `Copy + Prepare Analysis` handoff patterns and prompt text so it captures the new markers.
- Include the mod version marker, success markers, skip markers, warning/error markers, and any new scout block names.
- For bridge-enabled mods, include `dashboard-bridge watching`, `dashboard-bridge command-received`, `dashboard-bridge command-ack`, command IDs, session labels, ack status/result, and `console-handoff` output.
- If the Mobile/LAN companion is used, record that the command came from the mobile-safe subset and that full desktop APIs remained local-only.
- Test the button after an in-game run and confirm `_analysis/WindroseModWorkbench/latest-log-handoff.md` includes the lines needed for analysis.
- Do not ship or commit a log-driven test mod if its key markers are invisible to the handoff workflow.

Rule of thumb:

- If Codex will be asked to analyze the log after pressing an in-game tool hotkey, the Workbench handoff must know the marker names before the test starts.

## Per-Mod File Logging

Scout mods and runtime tools should write their own dedicated log file alongside `main.lua`. This avoids searching the entire `UE4SS.log` for mod-specific output.

Standard implementation:

- Add `ENABLE_FILE_LOG=true` to `config.txt` (on by default for scouts, off for stable release mods).
- Open the log file in append mode after `load_config()`:
  ```lua
  local log_path = script_dir() .. MOD_NAME .. ".log"
  local handle = io.open(log_path, "a")
  ```
- Write a session header with mod name, version, and timestamp on startup.
- Every `log_info` call writes to both `print()` (UE4SS.log) and the dedicated file with `[HH:MM:SS]` timestamps.
- Flush after every write so evidence survives a crash.
- The file lives at `Scripts/<ModName>.log` inside the installed mod folder.

Rule of thumb:

- If the mod uses hotkeys to capture data, it should have its own log file.
- Stable release mods that only print a startup line do not need file logging.
- The dedicated log file is the primary analysis source; `UE4SS.log` is the fallback when the mod fails to load.

## Crash Handling Rules

When a mod crashes Windrose, preserve enough evidence to debug without keeping large crash dumps in the repo by default.

Future chat trigger:

- If the user says "it crashed", "the game crashed", or similar during Windrose mod testing, treat that as a request to inspect the latest crash evidence.
- First check the live UE4SS game folder for the newest `UE4SS.log` and newest `crash_*.dmp`.
- Default game-folder crash evidence path:

```text
C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss
```

- Read or parse the newest `.dmp` for useful crash metadata when available: exception code, crashing module, address or module offset, dump timestamp, and whether the dump matches the newest log.
- Compare the dump timestamp to the latest `UE4SS.log` timestamp before assuming they belong to the same crash.
- Use the log as the primary mod-behavior evidence and the dump as supporting runtime evidence. A `.dmp` usually identifies the crashing module or access violation, but may not identify the exact Lua line without symbols or a debugger stack.

Default rule:

- Copy text evidence into the project.
- Record crash dump filenames and paths.
- Do not commit `.dmp` files.
- Do not upload `.dmp` files publicly unless there is a specific debugging reason.

Community support note:

- If a mod install report says "fatal error", check graphics/upscaler state before assuming the mod package is the only cause. Recent Discord support suggested switching from DLSS to TSR or FSR and removing the relevant DLSS DLLs from the game/plugins folder as a possible workaround. Treat this as triage guidance, not a guaranteed fix.

Crash evidence to collect:

```text
session.json
installed-mods.json
ue4ss.log
summary.md
crash-notes.md
```

`crash-notes.md` should include:

- date and local time
- mod ID and version
- game version or test date
- install target
- what the player was doing
- hotkey pressed, if any
- last visible result before crash
- latest `UE4SS.log` path copied into the session
- crash dump filename, timestamp, and original game-folder path
- whether a new dump appeared or no new dump appeared

Keep the actual `.dmp` file only when:

- the crash is new and not understood
- the dump is needed for debugger inspection
- a tool author asks for it privately
- the dump is tied to a release-blocking bug

If a dump must be retained, keep it outside Git or in an ignored local crash folder such as:

```text
_local_crash_dumps/
```

Crash dump cleanup rule:

- Once the journal/session notes record the important facts, old `.dmp` files can be deleted.
- The repo should keep the explanation, not the bulky binary dump.

## Game Name Discovery Rules

When a mod needs to discover what something is called in Windrose, use a layered evidence workflow instead of guessing from the display name.

Core idea:

- The player-facing name, cooked asset path, Blueprint class, data asset, row name, runtime object name, UI widget name, and save/Companion name may all be different.
- Do not assume the visible label is the authoritative mod target.
- Build a small association map that links the names together before changing behavior.
- For item, decor, recipe, build-menu, and UI-entry work, distinguish `replacement`, `hidden-entry-reuse`, `new-user-facing-entry`, and `original-new-entry`. Do not claim "adds new items" publicly until the route is proven and documented.
- Treat build-menu additions as candidate research until a session proves they can be added without hijacking hidden or unreleased slots.

Preferred discovery order:

1. Search local FModel exports for likely display text, item names, class names, and asset paths.
2. Inspect readable JSON exports for references to related assets, data tables, row names, soft object paths, widget names, loot tables, recipes, equipment data, POIs, or spawners.
3. Search mappings or USMAP output for class, struct, enum, function, and property names that match the topic.
4. Use Companion captures when available to identify live world actor classes, IDs, kinds, and positions.
5. Use UE4SS read-only probes to confirm which classes and objects are actually loaded at runtime.
6. Only after static and runtime evidence agree, decide whether the target should be a pak override, UE4SS runtime mod, or both.

For each discovered target, record the association in the mod notes or session summary:

```text
Visible name:
Search terms used:
Cooked asset path:
Asset class:
Runtime class:
Runtime object path/name:
Related data table or row:
Related UI/widget path:
Related loot/recipe/equipment/spawner/POI:
Evidence source:
Confidence:
Next test:
```

Useful evidence sources:

- FModel export tree: best for asset paths, cooked DataAssets, Blueprints, data tables, UI assets, and static relationships.
- Mappings/USMAP: best for class, struct, enum, function, and property names.
- UE4SS logs: best for confirming loaded runtime objects, reflected properties, callable functions, and crash-safe access patterns.
- Companion captures: best for live world actor classes, positions, POI/resource identity, and before/after state checks.
- Character Editor Agent reports: best for read-only player inventory, ship/fleet, completion, recipe, discovery, health, backup, and before/after diff evidence.
- Save/profile data: best for player/world state clues, not usually authoritative for asset relationships. Raw save dumps and private IDs stay local-only.

Safety rule:

- Prefer path/name searches, class counts, and narrow known-field reads.
- Avoid broad all-object property dumps or broad function calls unless the mod is explicitly an investigation tool and the crash risk is accepted.
- If a discovery pass crashes, record the last log marker and retire or narrow that scan before continuing.

UE4SS logger/debugging lessons from the Workbench clay, boarding, currency, and pickup-radius investigations:

- Direct hook payloads are usually safer and more useful than nearby actor field dumps during active gameplay. Example pattern: hook a known function, log argument count/type/path, then only inspect one small hand-picked field list if the first pass stays stable.
- Treat visual payload hooks as timing/route evidence unless another source proves amount or authority. For example, `R5PickupVisualComponent:MulticastSpawnVisualItems` can prove a pickup visual path without proving inventory yield.
- Prefer staged known-class scanning over global class/function hunts. Global `FindObjects`, `FindAllOf("Class")`, or `ForEachUObject` passes must have class caps, result caps, exclusion filters, and a reason recorded in the session.
- Keep `StaticFindObject` and similar direct lookup experiments disabled by default when a prior runtime experiment crashed on that route.
- Broad property catalogs, recursive widget dumps, mining/combat-time nearby actor field scans, and inventory bridge snapshots stay retired until a future plan names the exact target, cap, risk, and rollback path.
- If a scan fails because UE4SS returns wrapped userdata or unexpected `UObject` values, narrow and unwrap the exact value shape; do not respond by broadening the scan.
- Dedicated per-mod logs are preferred for active scouts. The shared `UE4SS.log` is the fallback when the mod fails to load.

## Safety Rules

- Default new runtime tools to read/check mode.
- Keep mutation switches explicit and visible.
- Avoid broad live-object mutation unless a narrow target has been proven.
- Never make forced visual respawn or risky runtime pokes part of a default public profile.
- For server or multiplayer use, clearly state whether the mod was tested as listen-host, dedicated-server, client-only, or unverified.

## Save And Steam Cloud Safety Rules

Save and inventory mutation are high-risk and should be treated separately from ordinary pak installs or read-only UE4SS scouts.

Default rules:

- Treat mods that change inventory, stacks, backpack capacity, containers, custom items, decorations, build entries, or world storage as save-risk mods until proven otherwise.
- Keep Steam Cloud disabled during save-editing, inventory-mutation, recovery, or risky lab testing.
- Close Windrose before touching save files.
- Back up the full `%localappdata%\R5\Saved\SaveProfiles` folder before any save/inventory mutation test.
- Record Steam Cloud state and backup path in the session summary.
- Prefer throwaway characters/worlds for risky inventory or save tests.
- Do not re-enable Steam Cloud after recovery unless the verified local save is intentionally chosen over cloud state.

Do not publish normal mods that rely on:

- silent item grants
- direct save editing
- item duplication
- hidden currency/progression edits
- inventory/container rewriting without strong preservation and rollback proof

If a lab tool must touch inventory or saves:

- mark `releaseChannel` as `lab`
- mark `confidence` as `candidate`
- preserve unknown fields, bags, slots, ship modules, item levels, and item data by default
- refuse to write if unchanged save data cannot be round-tripped cleanly
- keep the game closed while writing
- require a restore test before promotion

See `_analysis/windrose-save-cloud-safety-notes.md`.

## Runtime Robustness Rules

Runtime robustness means a mod is bounded, observable, reversible where practical, and honest about what has not been proven yet. The edit-safety, crash-protection, performance, and test-evidence sections below are the checkable parts of that rule.

## Workbench And Codex Edit Safety Rules

Use this loop for Workbench, dashboard, and UE4SS runtime edits:

```text
preflight scan -> narrow patch -> syntax/guard check -> runtime install verification
```

- Before changing a command, hotkey, profile ID, log marker, or manifest marker,
  scan README, manifest, config, Lua/JS source, dashboard bridge profiles, handoff
  patterns, and active session notes for the current references.
- Use narrow patches over broad rewrites.
- Broad replacements require an explicit file allowlist, exact match pattern,
  dry-run count, and reviewed diff.
- Never normalize hotkeys, bridge command names, log markers, profile IDs, or
  version strings globally unless every reference is checked afterward.
- Any edit touching dashboard command routing must preserve console prefix,
  dashboard profile ID, command allowlist, mobile-safe subset, ack file behavior,
  and handoff markers.
- After dashboard edits, run the Workbench edit guard and JavaScript syntax
  checks before launching or committing.
- After runtime source/stage edits, reinstall or copy the runtime mod deliberately
  and verify the installed `Scripts/main.lua` and `Scripts/config.txt` match the
  intended build.
- After a meaningful completed edit slice, Codex should decide whether the work
  is checkpoint-worthy. If the diff is coherent, checks pass, and the relevant
  reviewer hat says the slice is proper, Codex may stage only the completed task
  files and create a local checkpoint commit. Codex must still never push, pull,
  reset, clean, or rewrite history unless the user explicitly asks for that
  specific action.
- When describing Git status, use plain language: `dirty` means local uncommitted
  changes, `ahead` means local commits not pushed, and `behind` means remote
  commits not pulled.
- If the user asks Codex to commit, stage only files that belong to the completed
  task, list unrelated dirty files left alone, and use a concise message that
  names the actual change.
- If a mistake causes broad corruption, stop feature work, scan for known damage
  patterns, repair only exact evidence-backed hits, then update the guard so the
  mistake is harder to repeat.

Use ProjectRules-style Unreal safety guidance in a Windrose modding form.

For UE4SS/runtime tools:

- Prefer explicit console/dashboard commands, events, timers, or explicitly
  bounded passes over constant polling. Avoid runtime hotkeys in testing builds.
- Avoid expensive work in repeated loops. If a scan must run repeatedly, cap object counts, cap output lines, and add cooldowns.
- Check every object, property, function, widget, and array access before reading or writing it.
- Treat `nil`, stale userdata, unloaded assets, and changed class names as normal Early Access conditions, not rare edge cases.
- Log warnings in stable, searchable prefixes instead of crashing or silently skipping.
- Log the loaded build/version and a dedicated file-log success/failure marker on startup.
- Record retired unsafe scan shapes in the README, config, or latest session notes so later chats do not accidentally re-enable them.
- Keep risky probes behind config flags or lab-only console/dashboard commands.
- Separate discovery scouts from gameplay-changing mods whenever possible.

For cooked/pak mods:

- Package only necessary files.
- Keep `.pak`, `.ucas`, and `.utoc` sidecars together.
- Use `repak` for original plain `.pak` sources and `retoc` for original IoStore `.utoc/.ucas` sources.
- Keep the source container and packaging tool visible in notes or manifest metadata.
- Prefer data/CurveTable/asset overrides for gameplay tuning when runtime mutation is fragile.
- Record which source assets are touched so conflicts can be detected before install.

For Workbench tools:

- Validate all paths and user input before file operations.
- Refuse path traversal outside the project, game install, configured UE4SS folder, or configured pak folder.
- Record file size and SHA-256 when practical.
- Do not store secrets, tokens, or private account data in manifests or session summaries.
- Keep local extracted game assets out of shared packages.

## UE4SS Crash Protection Pattern

Crash protection does not mean a mod can guarantee Windrose will never crash. It means risky runtime work is guarded, bounded, logged, and easy to disable.

Every UE4SS runtime mod that scouts, reads live objects, touches UI widgets, changes gameplay values, or mutates runtime state should document and use a crash protection pattern.

Required defaults (what "safe by default" means):

- startup mutation: off (explicit user action required)
- repeated loops/timers: off (manual console/dashboard command first)
- safe mode: on for first boot in any new environment (new game version, new mod list, new save, or first install)
- kill switch: present and documented (instant disable of risky features without editing files)
- discovery scope: narrow-by-default (single target class/name/path; no "scan everything" defaults)
- logging: capped and rate-limited (no infinite spam; no per-tick prints)

Minimum pattern:

- read-only discovery before mutation
- startup mutation off by default unless already proven safe
- manual console/dashboard commands for scouts and risky diagnostics
- config kill switches for risky features
- `nil`, stale userdata, unloaded asset, missing function, and missing field checks
- protected-call wrappers around risky Lua reads/calls when practical
- capped object scans, capped array reads, capped recursion depth, and capped output lines
- cooldowns or one-shot guards for repeated scans
- no broad all-object, all-property, or recursive widget dumps in stable/scout builds
- stable `begin`, `end`, `warning`, `skip`, and `error` log markers around risky blocks
- stable `loaded`, `file-log enabled` or `file-log failed`, `disabled`, `handoff`, and version markers
- last-marker logging before entering a risky block so a crash leaves evidence
- crash-prone scan families retired, narrowed, or marked `lab`

Practical implementation guidance:

- Safe mode should be a single config switch (for example `safeMode=true`) that forces conservative behavior:
  - disables loops/timers and startup mutation
  - reduces scan/output caps
  - disables any "dump UI tree" / "dump all properties" style scouts
- The kill switch should be usable while the game is running:
  - a console/dashboard command that disables risky features and prints a stable "disabled" marker
  - and/or a config toggle that is read at startup
- Avoid "work every tick" logic. If repeated work is necessary, prefer:
  - manual console/dashboard command, or
  - a cooldowned interval (seconds, not frames), with strict caps and early exits
- If a scout is useful but crash-prone, keep it `lab` and require an explicit
  console/dashboard command; do not hide it behind a normal gameplay key.

Native/DLL escalation policy (UE4SS C++ mods):

- Treat native/DLL mods as an escalation, not a default.
- `ue4ss-cpp` should be `lab` unless it is widely proven, version-pinned, and has a clear rollback story.
- Require explicit version checks (game build + UE4SS build) and fail closed (do nothing) on mismatch.
- Keep hooks minimal, narrow, and reversible; avoid broad detours and spam logging.
- If Lua can achieve the goal safely, prefer Lua.

Recommended README entry:

```text
Crash protection:
- startup mutation: off
- safe mode default: on (first boot)
- loops/timers: off (manual console/dashboard command first)
- risky features: config-gated
- scouts: manual console/dashboard commands only
- kill switch command:
- scan caps:
- recursion/depth caps:
- protected calls:
- expected begin/end markers:
- known retired unsafe scan shapes:
```

Recommended `mod.json` `runtimeSafety` entry:

```json
{
  "safeModeDefault": true,
  "startupMutation": false,
  "startupLoops": false,
  "manualActivationOnly": true,
  "broadDiscoveryDefault": false,
  "scanCaps": {
    "objectLimit": 200,
    "outputLimit": 80,
    "recursionDepth": 2,
    "cooldownMs": 1000
  },
  "protectedCalls": true,
  "nilGuards": true,
  "killSwitch": {
    "command": "mod safe",
    "marker": "disabled"
  },
  "stableMarkers": ["loaded", "begin", "end", "warning", "disabled"],
  "retiredUnsafeScans": ["DumpAllActors"],
  "mobileMutationAllowed": false
}
```

The manifest block is a checkable promise, not proof by itself. Release Gate should still inspect source/config and session evidence, and it should warn when code or config contradicts the declared safety posture.

Recommended Lua shape:

```lua
local function safe_call(label, fn)
    print("[ModId] begin " .. label)
    local ok, result = pcall(fn)
    if not ok then
        print("[ModId] warning " .. label .. " failed: " .. tostring(result))
        return nil
    end
    print("[ModId] end " .. label)
    return result
end
```

## Windrose UE4SS Runtime Best Practices

Brian's 2026-05-23 downloaded community note is summarized in `_analysis/windrose-ue4ss-best-practices-review-2026-05-23.md`. Treat the note as `community-claim` evidence unless a local setting, log, repo scan, or controlled session proves the claim on this machine.

Current Windrose-specific runtime rules:

- UE4SS installs under `R5/Binaries/Win64` and active scripts live under `ue4ss/Mods/<ModName>/Scripts/main.lua`.
- Local settings checked on 2026-05-23 use `[EngineVersionOverride]` with `MajorVersion = 5` and `MinorVersion = 6`. Keep this with the UE 5.6 compatibility baseline; do not turn it into a UE 4.27 requirement.
- Check `ue4ss/UE4SS.log` for runtime load proof, console registration, and file-log markers before trusting an installed runtime mod.
- Use F10 as the community-reported direct Windrose UE4SS console key unless local proof records a different route. F9 can remain a mod/test hotkey only when a mod's README, config, and conflict review explicitly allow it. F12 stays reserved for Steam screenshots.
- Prefer a guarded player lookup order of `BP_R5Character_C`, then `PlayerController:GetPawn()`, then `UEHelpers.GetPlayer`. Do not reject a valid player object only because a later location read failed.
- Prefer `K2_GetActorLocation()` for actor world location, with guarded `RootComponent.RelativeLocation` as a fallback. Validate vector fields numerically before using them.
- Do not use `GetActorTransform()` as a player-location fallback unless a later local session proves it safe.
- When moving actors with `K2_SetActorLocation`, pass an empty table `{}` for the `SweepHitResult` out parameter. Do not pass `nil` there; the community note reports this as a Windrose crash path.
- Update X, Y, and Z together when repositioning loot or pickup actors so items are not left below the usable pickup sphere.
- Prefer `PlayerController:ClientRestart` plus a short `ExecuteWithDelay` for world-ready startup logic when a runtime mod needs an automatic start marker.
- Do not use `Pawn:PossessedBy` or `ReceiveDrawHUD` hooks in Windrose runtime mods unless a newer local session proves those exact hooks safe. Treat canvas HUD drawing, `PrintString`, `DrawDebugString`, and `NativePaint` routes as retired or unverified for Windrose's UMG/HFSM UI stack.
- Start recurring runtime work from a hook, console command, or dashboard command. Chain `ExecuteWithDelay` at the end of the tick/pass, keep caps and stop conditions visible, and avoid persistent top-level module-load loops.
- `RegisterConsoleCommandHandler` handlers should return `true` after handling a command so the command is consumed predictably.

Loader note:

- The community note recommends per-mod root `enabled.txt` and says `mods.txt` is not needed. Local logs on 2026-05-23 also show the current Workbench environment using global `mods.txt` and global `enabled.txt` modes. Keep Workbench global-list behavior until a dedicated local test proves per-mod root `enabled.txt` is sufficient for this UE4SS build.

## Publishing Rules

Before publishing:

- Validate archive layout.
- Validate `mod.json`.
- Generate README and changelog.
- Confirm install and uninstall.
- Record game version tested.
- Record client/server install requirement.
- Attach or retain a test session summary.
- Make known conflicts visible.
- Mark Early Access/update risk clearly.
- Confirm runtime tools do not rely on unbounded polling or broad unsafe object scans.
- Confirm Workbench-generated packages install only listed files.

## Test Organization Rules

Every serious mod line should have at least these test levels:

- package validation: manifest, layout, sidecars, hashes, install targets
- install smoke test: package installs and expected files appear
- runtime/load proof: expected log version markers or pak evidence appears
- behavior proof: the intended gameplay/UI/server behavior is observed
- uninstall or rollback proof: listed files can be removed and prior state restored

Record test confidence as:

- `candidate`: found by search or built as an unproven package
- `linked`: static references connect the target to related assets
- `runtime-confirmed`: UE4SS, Companion, or in-game evidence confirmed the target
- `mod-proven`: a mod or package changed the expected behavior in game

Do not promote a mod to `stable` unless behavior proof and rollback proof exist for the intended install target.

## Source References Used For This Standard

- Epic Unreal Engine documentation: recommended asset naming convention and official asset-prefix list.
- Allar/Gamemakin UE style guide: Unreal identifier, asset naming, and content-structure conventions.
- ProjectRules Unreal Engine rules: project organization, component/runtime safety, validation, performance, packaging, security, testing, and debugging guidance.
- CurseForge Windrose upload guide: archive shape and Windrose mod type upload expectations.
- Nexus Windrose mod pages: current community package naming, install paths, variant naming, and manager features.
- UE4SS documentation: Lua and C++ mod folder structure.
- Brian's 2026-05-23 downloaded Discord community UE4SS best-practices note, summarized in `_analysis/windrose-ue4ss-best-practices-review-2026-05-23.md`.
- WindrosePlus GitHub: structured JSONL logging and server-side scripting patterns.
- Local project notes: `windrose-modding-journal.md`, `windrose-asset-and-test-index.md`, and `uploaded-mods/mod-comparison-notes.md`.
