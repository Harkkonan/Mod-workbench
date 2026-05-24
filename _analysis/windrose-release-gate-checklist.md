# Windrose Release Gate Checklist

Use this before sharing a Windrose mod, runtime tool, or Workbench-generated package.

## Identity

- Public display name is clear.
- Technical ID is stable and has no spaces.
- `mod.json` exists.
- `README.md` exists.
- `CHANGELOG.md` exists.
- README lists every in-game control, console/dashboard command, release-approved hotkey, scout route, or toggle, including the exact search/scan target and useful result markers.
- README lists every console or dashboard bridge command, including the console prefix, dashboard profile, command risk level, and whether each command is mobile-safe.
- README includes a plain-language `How It Works` or `Reviewer Notes` section for release-shaped mods, explaining the main behavior, main files to inspect, safety boundaries, and proof evidence.
- README or release notes include a short ethics/scope statement for save-risk, multiplayer, runtime-mutation, imported-source, or permission-sensitive mods, so the package can be understood without reading private project history.
- Release channel is set: `stable`, `scout`, or `lab`.
- Research, compatibility, and source claims use evidence labels from `_analysis/windrose-agent-research-and-standards-workflow-2026-05-19.md`.
- Imported or reviewed packages declare `sourceTrust.status` as Nexus, CurseForge, manually reviewed, untrusted, unknown, or Workbench-authored.

## Manifest

- Required manifest fields are filled.
- Every installed file is listed.
- File hashes and sizes are recorded when practical.
- Source assets or runtime targets are listed.
- Pak source container/provenance is listed for cooked asset overrides.
- Custom item, decor, recipe, build-menu, or UI-entry mods identify whether entries are replacements, hidden-entry reuse, new user-facing entries, or original new entries.
- Imported/community source status records URL, checked date, evidence label, notes, and permission boundaries when applicable.
- Known risks are written in plain language.
- Uninstall strategy is `remove-listed-files` unless there is a specific reason otherwise.

## Package Layout

- Archive has one top-level folder.
- No loose mod files live at zip root.
- Built `.zip` or `.7z` archive was selected for final validation, not only the workspace mod folder.
- Archive includes top-level `mod.json`, `README.md`, and `CHANGELOG.md` inside the mod folder.
- Manifest-listed release files use clear `files/pak` or `files/ue4ss` layout instead of development-only `source`, `stage`, `manifest`, `sessions`, or `notes` paths.
- Pak files use the `_P` convention when appropriate.
- `.pak`, `.ucas`, and `.utoc` sidecars stay together when required.
- Manifest file entries include current `sizeBytes` and SHA-256 hashes.
- Current Windrose engine/build evidence was checked before packaging.
- `_analysis/windrose-compatibility-matrix.md` was checked before choosing package tools or install instructions.
- Packaging tool path and version are recorded.
- UE 4.27 is not assumed; current local evidence showed UE 5.6.1 metadata.
- UE 5.7 tools are treated as unverified for Windrose 5.6.x unless a package-load session proves compatibility.
- Packaging route is evidence-labeled. The current community route is plain `.pak` sources with `repak` and IoStore `.utoc/.ucas` sources with `retoc`, but release claims still need package-load proof for the current Windrose build.
- UE4SS Lua mods use `Mods/<ModName>/Scripts/main.lua`.
- UE4SS Lua packages record the required Windrose UE4SS setup when relevant: `UE4SS.log` load proof, `[EngineVersionOverride]` `MajorVersion=5` / `MinorVersion=6`, and F10 as the community-reported direct console key unless local proof records a different route.
- UE4SS loader assumptions are labeled: current Workbench global `mods.txt` / global `enabled.txt` behavior is locally observed, while per-mod root `enabled.txt` remains a candidate until local loader proof exists.
- Generated archives live in `dist/`; hand-edited work stays in `source/`.
- Release notes draft names the mod ID, version, release channel, confidence, files, provenance, evidence, known risks, and uninstall strategy.
- Workbench Archive Helper plan was reviewed for the recommended top-level folder, `files/pak` or `files/ue4ss` layout, release-manifest preview, and provenance checklist before building the archive.
- Local-Only Sweep was run against the release boundary and found no dumps, logs, raw cooked assets, raw FModel exports, private evidence, nested generated archives, or unlisted pak/IoStore sidecars.

## Safety

- Ethical policy reviewed.
- Ethical north star reviewed: learn the letter, respect the purpose, document reasoning, and do not use ambiguity as camouflage for harm.
- If platform rules, game intent, server-authority boundaries, permissions, or safety impact are ambiguous, the release chooses the conservative interpretation and records the reason.
- Save impact is documented.
- Inventory, stack, storage, container, custom item, decoration, build-entry, and world-storage mods are marked as save-risk until proven otherwise.
- Steam Cloud state is documented for any save/inventory test.
- Full `SaveProfiles` backup exists before any save/inventory mutation.
- Character Editor Agent `health`/`diff` evidence is recorded when a save/inventory test depends on current save state.
- Multiplayer impact is documented.
- Client/server install requirement is proven or explicitly marked unknown.
- Install target is clear.
- Runtime mutation, if any, is clearly labeled.
- Risky switches default off.
- Inventory/save mutation is absent or explicitly marked as lab-only.
- Save/inventory tools preserve unknown fields, bags, slots, ship modules, item levels, and item data by default.
- Runtime tools avoid unbounded polling, broad repeated scans, and unsafe object/property access.
- Runtime tools avoid known Windrose UE4SS hazard patterns unless a newer local session proves them safe: `K2_SetActorLocation` with a `nil` out parameter, player `GetActorTransform()` fallbacks, `Pawn:PossessedBy`, canvas `ReceiveDrawHUD`, `PrintString`, and debug-draw screen text.
- Runtime tools log warnings with stable prefixes instead of silently failing.
- Runtime-shaped manifests include an explicit `runtimeSafety` block for safe mode, startup mutation, loops, broad discovery defaults, scan caps, protected calls, nil/missing-field guards, kill switch, stable markers, retired unsafe scans, and Mobile/LAN mutation status.
- Runtime source comments explain non-obvious or risky sections without restating every line.
- Large runtime scripts have a README code map or reviewer note rather than excessive inline commentary.
- Console/dashboard command and scout behavior in README matches config, script, manifest markers, and session notes, including what each route searches for.
- F12 is not bound as a runtime hotkey, fallback key, kill switch, scout key, or dashboard command alias; it stays free for Steam screenshots unless the user explicitly overrides that rule.
- Testing builds do not register runtime hotkeys unless the project owner has explicitly approved that test.
- Workbench file operations are manifest-listed and path-validated.
- Bridge-enabled mods document the full command allowlist, the mobile-safe subset, the command file, and the acknowledgement file.
- Bridge-enabled mods declare access tiers for commands: `read-only`, `scout`, `mutating-lab`, or `server-risk`.
- Risky, mutating, crash-prone, or broad discovery bridge commands are desktop-only unless a release note explicitly justifies otherwise.
- `mutating-lab` commands require desktop confirmation in the Workbench and are not part of public/stable packages.
- `server-risk` commands are absent from public packages and blocked from normal Workbench routing.
- Mobile/LAN dashboard use stays paired and limited. Full install, settings, file browsing, and arbitrary command APIs remain local-only.
- Mobile/LAN command lists contain only `read-only` commands plus explicitly mobile-safe bounded `scout` commands.

## Developer Change Safety

- Preflight scan completed for touched commands, hotkeys, profile IDs, log markers, manifest/runtime markers, and F12 reservation.
- No broad replacement was used, or broad replacement had an explicit allowlist, dry-run count, and reviewed diff.
- Workbench edit guard passes.
- Dashboard JS syntax checks pass for touched dashboard files.
- Runtime install verified after staging: installed files match staged/source version.
- Game log confirms the expected mod version loaded after reinstall.
- Git safety gate passes before commit.

## Runtime Performance

- Scan counts, output lines, and repeat intervals are capped.
- Heavy discovery scouts are lab-only and manual console/dashboard-command only.
- Performance-sensitive runtime behavior has a publishable summary in the
  README, changelog, release notes, or linked session summary.
- The performance summary records the tested scenario, player feel, relevant
  CPU/memory findings when captured, and the design consequence.
- Raw performance CSVs, full logs, dumps, private paths, and machine-specific
  captures are excluded from public packages unless deliberately sanitized.
- UE4SS crash protection pattern is documented for any runtime tool that scouts, reads live objects, touches UI widgets, changes gameplay values, or mutates state.
- Pak/IoStore mods explain changed cooked assets, rows, tables, sidecars, target choice, proof evidence, and removal expectations in README, notes, or release docs.
- Risky runtime work has kill switches, protected calls where practical, `nil`/missing-field checks, and stable begin/end/warning markers.
- Safe-by-default behavior is explicit: startup mutation is off, repeated loops are off, and a safe mode exists for first boot in new environments.
- A kill/stop command exists for any risky runtime features and prints a stable "disabled" marker when used. Hotkey kill switches are release-only unless explicitly approved.
- Gameplay-changing runtime passes are narrow and reversible where practical.
- Pak packages include only necessary files.
- IoStore sidecars are complete when used.

## Test Evidence

- Controlled install session exists.
- Installed mod/file snapshot exists.
- Gameplay test session exists before calling the mod working, stable, or publishable.
- Expected version/start/end markers were found in logs when applicable.
- The loaded game log version matches the intended staged/source build, not a stale installed runtime folder.
- Installed runtime folder match was checked after the latest source/stage edit when applicable.
- Latest linked session evidence is newer than the current source/stage/manifest surface, or the stale evidence warning is explicitly accepted as lab-only.
- Restart/no-restart reason is recorded.
- Release Gate's Before-test truth category is clear or explicitly reviewed for runtime install match, profile marker drift, pending command/ack state, and restart status.
- Dedicated per-mod log path and file-log startup marker are recorded when the mod writes its own log.
- Character Editor Agent report folder and distilled conclusions are recorded when Agent evidence was used.
- Dashboard bridge status was tested when applicable: watching marker, command-received marker, command-ack marker, command ID, acknowledgement status, and acknowledgement result.
- Pending-command overwrite and clear behavior were tested when applicable.
- Copy + Prepare Analysis captured bridge markers, command IDs, session labels, mobile/LAN mode, and mobile-safe status when applicable.
- Gameplay result was checked, not just package presence.
- Performance-impact result was checked for mods that scan, watch, poll, touch
  UI, affect inventory/toolbelt interactions, or run during normal play.
- Result confidence is recorded: `candidate`, `linked`, `runtime-confirmed`, or `mod-proven`.
- Uninstall or rollback was tested when practical.
- Crash logs and dump metadata are recorded if the result is crash/unsafe.
- Fatal-error support notes ask about DLSS, frame generation, and upscaler state before blaming the package alone; this is triage, not proof.
- Retired unsafe scan shapes from the test are recorded in the mod README/config/session notes before continuing.

## Conflict Check

- Same pak basename conflicts checked.
- Same cooked asset path conflicts checked.
- Same UE4SS mod folder conflicts checked.
- Last-load prefix conflicts checked.
- Known popular mod conflicts documented if relevant.
- Intentional compatibility acknowledgements have local evidence and plain overlap notes.
- Built release archive layout was compared against the workspace manifest before sharing.
- Dependencies, optional requirements, incompatible mods, and same-target conflicts are listed or explicitly empty/unknown.
- Community claims and volatile web counts are dated and not treated as release proof without local or official evidence.
- Raw Discord uploads, shortened links, masked links, and unexplained download buttons are marked untrusted unless manually reviewed.

## Publish Decision

- `stable`: proven behavior, removable, documented, and safe for intended audience.
- `scout`: read-only or diagnostic; not advertised as gameplay-changing.
- `lab`: private/local only; may mutate state or carry crash risk.

Do not publish a `candidate` as a working gameplay mod.

## Git Snapshot

- Dashboard Git safety gate passes before commit.
- Local-Only Sweep passes before commit.
- Staged files contain source, manifests, README, changelog, standards/session notes, and Workbench changes needed to understand the mod.
- Staged files do not contain generated packages, paks, IoStore sidecars, logs, dumps, installers, private FModel output, local asset-library output, backups, screenshots, or machine-specific settings.
- Staged files do not contain raw Character Editor Agent exports, preset JSON, save UUIDs, account paths, copied save folders, or backup inventories.
- Push only after the intended GitHub `origin` is configured.
