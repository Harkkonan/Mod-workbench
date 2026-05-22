Windrose Mod Workbench

This browser dashboard is governed by the current Workbench charter in
WINDROSE_MOD_WORKBENCH_REWRITE_PLAN.md. The filename is legacy; the document now
records current standards rather than an unfinished rewrite target.

Active app:
- The browser dashboard is now the only active Workbench.
- Canonical active workspace: `C:\Dev\WindroseModWorkbench`.
- The old OneDrive `Mod workbench` folder is archive-only reference storage, not the live editing workspace.
- Private local evidence folders such as `New project` and `Agent edit` may be referenced by ignored settings or research notes, but they are not Workbench roots and should not be edited through normal Workbench cleanup.
- The old PowerShell WinForms launcher, `App`, `Modules`, `Profiles`, and `Exports` folders were retired to `Retired\WinFormsWorkbench` for reference only.

Browser dashboard:
- Double-click `Launch Windrose Mod Workbench Dashboard.cmd`.
- Open `http://127.0.0.1:8788/` if the browser does not open automatically.
- Dashboard launchers run the Workbench edit guard before starting the server.
  If the guard blocks launch, fix the reported file before continuing.
- The browser page is only the dashboard. Local file work is handled by the local backend so it can still copy UE4SS logs, inspect mod packages, install runtime mods, and copy pak files.
- Use `Launch Windrose Mod Workbench Dashboard as Admin.cmd` when installing, disabling, or uninstalling mods inside `C:\Program Files (x86)\Steam\steamapps\common\Windrose`. The admin launcher opens `http://127.0.0.1:8789/` so it does not collide with a regular dashboard already running on port `8788`.
- Use `Launch Windrose Mod Workbench Dashboard Mobile LAN.cmd` when you want phone access on the same Wi-Fi. It opens the desktop dashboard on port `8790`, prints a phone URL and pairing PIN, and exposes only the paired mobile page plus limited mobile bridge/status endpoints to the LAN.
- Use `Scan Sources` to list packages found under the project `mods` folder and nearby archives.
- Use the source filter on the Mods page to focus the list on Lua checkers or pak packages.
- Use `Preview Install` before installing to see the exact copy/enable actions and any existing files that will be backed up.
- Install `ConsoleEnablerMod` when you need the visible in-game console. It is a Workbench utility for `Tilde`/`F10` direct typing and is separate from the dashboard command bridge.
- Use the Git tab when a mod is ready to snapshot. It can initialize the clean workspace repo, stage the selected mod, optionally include Workbench and standards docs, block local-only artifacts before commit, set a GitHub origin, commit staged files, and push deliberately.

Dashboard developer safety:
- After dashboard JavaScript edits, run the Workbench edit guard or Settings
  health check before launching.
- If bridge profiles or mobile-safe commands change, verify the desktop
  dashboard and Mobile/LAN command lists still agree.
- Launch success is not enough after syntax-sensitive edits; the guard, runtime
  mod list, and bridge status should all agree.

Active dashboard features:
- Validate workspace health from the Settings page, including standard mod folders, manifest readability, manifest-listed files, duplicate root/workspace manifests, settings template drift, and accidental generated/local-only files.
- Save Windrose, UE4SS, Pak, project log, and Companion endpoint paths.
- Save UnrealPak and IoStore utility paths for future pak/IoStore build tests, but treat tool paths as candidate until they match the observed Windrose build or a package-load session proves compatibility. Local evidence on 2026-05-18 showed Windrose UE 5.6.1 metadata, so UE 4.27 is not a blanket requirement and UE 5.7 packaging tools are unverified for release builds.
- List installed Pak files.
- Install, enable, disable, list, and uninstall UE4SS runtime mods such as PirateTreasureDelusion.
- Install Workbench utility UE4SS mods such as ConsoleEnablerMod when a test needs direct in-game console typing.
- Label read-only/scout UE4SS Lua tools as Lua checkers and mutating Lua tools as Lua runtime mods in the source picker.
- Show installed runtime mod versions, enabled/disabled/unlisted state, and exact `mods.txt`/`enabled.txt` flags in the installed mods list and install log.
- Compare workspace `source/ue4ss`, `stage/ue4ss`, and installed UE4SS runtime files before gameplay tests, including `Scripts/main.lua`, `Scripts/config.txt`, and reviewer README files.
- Show stale installed runtime warnings when the game may load code/config or reviewer notes that no longer match the selected source or stage folder.
- Prepare a gameplay test from the Debug page before launching or reviewing results. The prep report combines selected bridge profile, source/stage/installed runtime truth, enabled-mod state, risky command tiers, pending bridge commands, Windrose process/restart status, and expected log markers.
- Show a single before-test truth gate verdict in gameplay test prep, combining source/stage/installed truth, profile marker agreement, command risk tiers, pending command/ack state, restart status, and broad scan/crash-prone config warnings.
- Validate profile-owned marker truth from the Debug page. The check compares dashboard bridge profile IDs, manifest runtime markers, console prefixes, command and acknowledgement files, mobile-safe command subsets, script constants, README command claims, and Copy + Prepare Analysis handoff coverage.
- Keep dated runtime backup folders and shared helper folders out of the Installed Runtime Mods list; runtime backups belong under Workbench backups, not beside active UE4SS mods.
- Select a mod folder or `.7z`/`.zip` archive, inspect package details, and read README/install notes inside the Workbench before installing.
- Show a package manifest, basic health check, and dry-run install plan before installing.
- Validate whether the selected mod can be shared through a Release Gate. The gate combines release channel/confidence, README command and risk transparency, test evidence, runtime safety, before-test truth from selected runtime profiles, command risk tiers, community source trust, entry behavior, conflicts, intentional compatibility acknowledgements, built archive layout, pak/IoStore provenance, sidecars, hashes, generated/local evidence exclusion, manifest-listed files, and uninstall rules into one "can this be shared?" verdict, then drafts release notes from the checked metadata.
- Shape a shareable archive plan from the Mods page. The Archive Helper is non-destructive: it recommends the `dist` zip name, one-folder layout, `files/pak` or `files/ue4ss` paths, release-manifest preview, manual packaging outline, and pak/IoStore provenance checklist before you build and re-validate the archive.
- Run a Local-Only Sweep from the Git tab or CLI before commits and release checks. The sweep makes ignored/private evidence visible and blocks tracked or staged dumps, logs, paks, IoStore sidecars, raw cooked assets, raw FModel exports, generated packages, Workbench caches, and private save/Character Editor evidence.
- Suggest manifest backfills from the Mods page after the gates find missing facts. Safe apply is limited to locally provable fields such as current file hashes/sizes and Workbench-authored source trust; runtime safety promises, package provenance, entry behavior classifications, and asset confidence links are drafted for review before writing.
- Show a Decision Index / Retired Knowledge view on the Mods page so current routes, retired/historical routes, source/stage/dist lane counts, generated output warnings, retired lessons, and historical-note banner checks are visible before reviving old evidence.
- Show Retired Knowledge Cleanup Suggestions on the Mods page. This is suggestion-only: it points out live UE4SS backup folders, stale runtime list entries, retired installed routes, old generated dist snapshots, package caches, and backup pileups without deleting, moving, disabling, or editing anything automatically.
- Show a Community Research view on the Mods page so Nexus/CurseForge/manual-review source trust, entry behavior, Discord target leads, and fatal-error support triage stay visible without becoming local proof.
- Check Conflicts compares live workspace manifests and, when available, the built dist archive. Evidence-backed `compatibilityAcknowledgements` can downgrade compatible caution-level overlaps to info, while exact pak basename and UE4SS folder overwrite risks stay blockers.
- Back up existing runtime mod folders, UE4SS mod list files, or overwritten pak files before install when Backup is checked.
- Install inspected UE4SS runtime mods or pak packages from the Mods page.
- Copy the latest game output log from UE4SS into the project so it can be analyzed after in-game tool runs.
- Create a latest-log handoff note for analysis after copying the game output log.
- Include profile-owned marker drift warnings in the latest-log handoff so marker, command, pending-command, acknowledgement, and mobile-safe issues are visible before review.
- Load and search the copied log.
- Send profile-routed console/dashboard bridge commands from the Logs page through file-backed command bridges, with one durable pending command per bridge profile and an acknowledgement file from the game runtime.
- Bridge commands are tiered as read-only, scout, mutating-lab, or server-risk. The desktop dashboard asks for confirmation before mutating-lab commands, Mobile/LAN only receives read-only or explicitly mobile-safe scout commands, and server-risk commands are blocked from normal routing.
- Current dashboard bridge profiles include Pirate Treasure Delusion (profile `ptd`, command prefix `ptd`), Every ship is a Whale (profile `whale`, prefix `whale`), Alpha Goat Project (profile `alphagoat`, prefix `agp`), Follow the Ball (profile `followtheball`, prefix `ball`, including merged `ball magnet-*` pickup-radius commands), Magnetic Loot Radius (profile `magneticloot`, prefix `magloot`, historical standalone profile), and TradeNetwork Drowned Merchant Visual (profile `tradenetwork`, prefix `tn`).
- Console-only runtime profiles may own markers and commands without a file-backed dashboard command bridge. Current examples are Drowned BusinessRules Scout (profile `drownedbr`, prefix `drownedbr`) and Drowned Runtime Scout (profile `drownedrt`, prefix `drownedrt`).
- Show Mobile/LAN Companion connection details from the Logs page. The normal dashboard stays desktop-only; LAN mode serves a paired phone page that can refresh status, queue mobile-safe console bridge commands, clear pending bridge commands, and prepare the latest-log handoff.
- Search the local FModel export tree from the Assets page.
- Preview readable local asset JSON/TXT/MD exports in the browser dashboard.
- Attach selected local asset paths to ignored research notes under `_analysis\WindroseAssetLibrary`.
- Build a metadata-only Asset index for large FModel exports before opening individual JSON files.
- Save Asset search result snapshots and reload them later without rescanning the full FModel export tree.
- Create Asset research request dossiers from a mod question, gathering matching FModel paths, saved searches, local reference notes, tracked mod/research notes, recent UE4SS log evidence, and candidate relationship seeds.
- Track asset confidence as `candidate`, `linked`, `runtime-confirmed`, or `mod-proven` from the Assets page. Relationship records can be searched, filtered by topic/confidence/evidence state, and edited in place. Session summaries can suggest and apply local-only confidence records from named asset paths, while tracked manifest `sourceAssets` changes remain review-first.
- Initialize and manage the clean workspace Git repo from the Git tab, with a safety gate that refuses generated packages, logs, dumps, binaries, backups, local asset-library output, and machine settings before commit.
- Start a gameplay session from the Debug page that captures the gameplay test prep report, runtime install match report, runtime safety report, installed mod list, bridge status, copied logs, per-mod logs, and crash dump metadata.
- Finalize a gameplay session into a proof summary, optionally mirror the sanitized summary into the owning mod, and optionally apply local asset-confidence promotions from the named asset targets in that session.
- Reopen older proof from the Debug page Session History. It can preview local Workbench and mirrored mod `summary.md` files, filter by selected mod or evidence kind, and restore a local gameplay session into the proof form when its ignored `session.json` is still available.

Log-driven mod rule:
- When a mod adds or changes UE4SS log markers, scout blocks, hotkey diagnostics, or version/load lines, update the dashboard `Copy + Prepare Analysis` handoff patterns before testing that mod.
- After the in-game test, press `Copy + Prepare Analysis` and confirm the handoff file includes the lines Codex needs to review.
- For UE4SS debugging/logger work, prefer direct hook evidence, capped class/name reports, and dedicated per-mod log files. If a broad scan, static lookup, or field dump crashes, document it as retired and keep it disabled by default.

Character Editor Agent rule:
- `C:\Users\Brian\OneDrive\Documents\Agent edit` is a local read-only evidence source for save, inventory, fleet, world-storage, and diff reports. Use distilled Agent conclusions in Workbench notes; keep raw Agent exports, presets, save IDs, account paths, and backups local-only.
- Do not treat `Agent edit` as a Workbench repo or active mod source. It is evidence only unless the user starts a dedicated Agent review.

FModel asset-library rule:
- The FModel export tree is local reference material only, even when the configured path points into an older/private project folder. Keep extracted game-owned content ignored by Git and out of shared mod packages.
- Use the Asset page to find asset paths and property evidence, then pair those findings with UE4SS logs or in-game tests.
- Use `Attach Reference` for asset paths worth remembering. It writes local-only notes instead of copying bulk game assets into tracked docs.
- For large exports, use `Build Index` first. Review file counts, folder summaries, and recent paths before turning on JSON content search or previewing files.
- Use `Save Results` after an expensive Asset search. The saved search can be loaded later from the Saved searches list; it is a snapshot, so rerun and resave it after new FModel exports.
- Use `Create Dossier` when a mod needs "everything we know" for a target. The dossier is a local-only handoff under `_analysis\WindroseAssetLibrary\requests`; promote only conclusions, paths, evidence, and confidence into durable shared docs.
- Do not paste raw Asset Library dossier bodies, extracted JSON exports, save IDs, account paths, screenshots, logs, or crash dumps into tracked docs. Promote only distilled conclusions and exact asset paths needed for future work.

Retired WinForms-only ideas such as Companion capture sessions and export zips are preserved under `Retired\WinFormsWorkbench` until they are rebuilt for the browser dashboard. Browser-dashboard bridge profiles now exist for console command routing; old WinForms profile workflows remain retired.
