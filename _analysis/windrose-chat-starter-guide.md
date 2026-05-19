# Windrose Chat Starter Guide

Created: 2026-05-16

Purpose: keep Codex chats easy to find by giving each chat one job: Workbench, one mod, one research track, or one test pass.

Canonical workspace:

```text
C:\Dev\WindroseModWorkbench
```

Treat `C:\Dev\WindroseModWorkbench` as the active workspace. Treat the old OneDrive `Mod workbench` copy as archive-only reference storage. Treat `New project` and `Agent edit` as private local evidence sources, not active repos, unless the user explicitly starts a dedicated evidence-review task.

Before editing, staging, committing, or pushing, confirm the current repo root is `C:\Dev\WindroseModWorkbench`. Do not use the old OneDrive archive as the working tree.

## Chat Naming Pattern

Use a consistent prefix in the chat title:

- `[Workbench] ...` for the app, standards, dashboard, validation, release tooling, manifests, and workflow.
- `[Mod] ...` for one specific mod folder or mod idea.
- `[Publish] ...` for one release candidate, public package, store page, contest entry, or upload/review pass.
- `[Research] ...` for target discovery, Character Editor mapping, FModel/asset research, online standards, or theory.
- `[Test] ...` for one focused gameplay/install test pass and evidence review.

Recommended first chat:

```text
[Workbench] Mod Workbench Baseline And Standards Audit
```

## Current Shared Systems To Preserve

These are now part of the Workbench process, not just one mod's private notes:

- The dashboard command bridge is a shared Workbench surface. Bridge-enabled
  UE4SS mods should document their console prefix, command files, full
  allowlist, command access tiers, mobile-safe subset, ack markers, and handoff
  markers.
- ConsoleEnablerMod is the shared Workbench utility for the visible in-game
  console. It is useful for direct `Tilde`/`F10` typing, but it is not required
  for the dashboard command bridge.
- The Mobile/LAN companion is a paired, limited phone surface. Record whether a
  test used desktop-only mode or LAN/mobile mode. Keep `mutating-lab` commands
  desktop-confirmed, keep `server-risk` commands out of normal routing, and
  expose only `read-only` or explicitly mobile-safe `scout` commands to phones.
- Installed runtime mod lists should show active UE4SS mods, not backup folders
  or helper folders such as `shared`. Runtime backup folders belong under
  `WindroseModWorkbench/Backups/RuntimeModFolderBackups/`.
- Install sessions and gameplay sessions are different evidence. Install
  sessions prove files, hashes, backups, and enabled runtime entries; gameplay
  sessions prove in-game behavior, markers, crashes, and rollback.
- Runtime safety findings are durable knowledge. When a scan path, static lookup,
  struct probe, loop, or mutation route crashes or is retired, write down what
  must remain disabled by default.
- Character Editor Agent evidence is read-only by default. Use Agent `health`,
  `report`, `fleet`, `worlds`, and `diff` for save/fleet mapping, but keep raw
  dumps, presets, save IDs, account paths, and backups local-only.
- UE4SS logger/debugging lessons from the historical `New project` journal still
  matter: prefer direct hook payloads, capped class/name counts, dedicated file
  logs, and explicit begin/end markers; keep broad property dumps, static lookup
  experiments, and combat/mining-time broad scans retired unless a future plan
  accepts that risk.
- F12 is reserved for Steam screenshots. Do not use F12 for Workbench UE4SS
  hotkeys, kill switches, scout keys, fallback keys, or dashboard command
  aliases unless the user explicitly overrides this rule in that chat.
- Alpha Goat Project currently belongs on the pak/IoStore research route unless
  a future chat deliberately re-opens the older UE4SS bridge artifact. Do not
  treat an old bridge build as the active install route by accident.
- Every Ship Is A Whale currently belongs on the UE4SS guarded UI/currency
  correlation route. Its cooked-pak files are ignored local evidence from a
  negative/deferred experiment; do not force-add them or treat old pak install
  instructions as current guidance without a dedicated Whale review.

## Dashboard Bridge And Mobile Chat Starter

Use this when a chat is specifically about the shared dashboard command bridge,
bridge profiles, mobile phone access, LAN exposure, command access tiers, or
command handoff:

```text
I'm working in:

C:\Dev\WindroseModWorkbench

This chat is for the shared Workbench dashboard command bridge and Mobile/LAN
companion, not one mod's gameplay design.

Please read README.md, WindroseModWorkbench/README.txt,
_analysis/windrose-mod-workbench-doc-index.md, and
_analysis/windrose-chat-starter-guide.md.

Then inspect WindroseModWorkbench/Dashboard/server.js and the dashboard web
files for bridge profiles, command access tiers, mobile-safe command subsets,
LAN binding, pairing, runtime-mod scanning, and log handoff patterns.

Goal:
[describe the bridge/mobile/workflow change]

Keep full desktop install/settings/file APIs local-only. Treat the phone surface
as paired and limited. If a mod command becomes available from the dashboard,
make sure the mod README, config, manifest runtimeMarkers, dashboard profile,
command access tiers, mobile-safe subset, and Copy + Prepare Analysis handoff
patterns stay aligned.
```

## First Workbench Chat Starter

Copy this into the first Workbench baseline chat:

```text
I'm starting in my clean Windrose modding workspace:

C:\Dev\WindroseModWorkbench

This chat is for the Workbench itself, not a specific mod.

Please first read:

- README.md
- WINDROSE_MOD_WORKBENCH_REWRITE_PLAN.md (legacy filename; current Workbench charter)
- WindroseModWorkbench/README.txt
- _analysis/windrose-mod-workbench-doc-index.md
- _analysis/windrose-chat-starter-guide.md
- _analysis/windrose-community-mod-standard.md
- _analysis/windrose-mod-manifest-schema.md
- _analysis/windrose-mod-release-workflow.md
- _analysis/windrose-release-gate-checklist.md
- _analysis/windrose-session-review-template.md
- _analysis/windrose-mod-release-readiness-audit.md
- _analysis/windrose-ethical-modding-policy.md
- _analysis/windrose-save-cloud-safety-notes.md
- _analysis/windrose-fmodel-asset-library-guide.md
- _analysis/windrose-workbench-implementation-backlog.md

Then inspect the current workspace layout, active mods, and Workbench app source.

Goal for this chat:
Make sure the clean Mod Workbench workspace is ready to be the permanent home for my modding workflow.

Please check:
- whether the docs point to each other correctly
- whether the folder layout matches the standards
- whether anything local-only or generated accidentally migrated
- whether the active mods are classified correctly
- what the first Workbench improvement should be

Do not start changing individual mods yet unless I ask. Keep this chat focused on the Workbench, standards, release workflow, and workspace health.
```

## Standard Mod Chat Starter

Use this when starting a chat for exactly one mod or mod idea:

```text
I'm working in:

C:\Dev\WindroseModWorkbench

This chat is only for [mod name / mod idea].

Before designing or changing anything, read README.md, _analysis/windrose-mod-workbench-doc-index.md, and _analysis/windrose-mod-release-readiness-audit.md, then read the standards docs that apply to this mod.

Classify the idea as pak-override, pak-iostore, UE4SS Lua, UE4SS C++, WindrosePlus/server-script, tool-only, or hybrid.

If this is a UE4SS runtime mod, also inspect and preserve:

- the manifest `runtimeMarkers`
- the console prefix and command names
- the command access tiers (`read-only`, `scout`, `mutating-lab`, `server-risk`)
- `Scripts/config.txt`
- any `dashboard-command.txt` / `dashboard-command-ack.txt` bridge behavior
- the dashboard bridge profile and mobile-safe command subset
- Workbench `Copy + Prepare Analysis` handoff patterns
- runtime safety defaults, kill switches, loops, retired unsafe paths, and crash notes
- Character Editor Agent evidence if the mod depends on save, inventory, fleet,
  recipe, world-storage, or currency mapping
- UE4SS logger lessons for this mod: direct hooks to preserve, broad scans to
  avoid, dedicated log file names, and latest known crash markers
- the F12 reservation for Steam screenshots; choose another key for new in-game
  hotkeys and keep README/config/manifest/dashboard aliases aligned

Follow our standard mod layout:

mods/<ModName>/
  manifest/
  source/
  stage/
  dist/
  sessions/
  notes/

Use manifest/mod.json as the editable source manifest. Keep generated packages in dist/. Do not touch extracted assets, logs, zips, paks, installers, local settings, private save data, unrelated mods, or private local evidence folders such as New project or Agent edit unless I explicitly ask.

My mod idea is:
[describe the idea here]
```

## Standard Research Chat Starter

Use this when starting a chat for target discovery, theory, save mapping, FModel work, or online standards research:

```text
I'm working in:

C:\Dev\WindroseModWorkbench

This chat is for research only, not implementation.

Please read README.md, _analysis/windrose-mod-workbench-doc-index.md, and any relevant research notes before making recommendations.

Keep findings as distilled notes, target catalogs, or next-step plans under _analysis/. Do not copy extracted game assets, logs, screenshots, private save data, or generated packages into Git-tracked docs.

Research topic:
[describe the research topic here]

Please separate:
- confirmed facts
- likely leads
- unknowns
- recommended next tests
```

## Standard Test Chat Starter

Use this when one chat should focus on one install/gameplay test pass:

```text
I'm working in:

C:\Dev\WindroseModWorkbench

This chat is for one test pass only.

Please read README.md, _analysis/windrose-mod-workbench-doc-index.md, _analysis/windrose-session-review-template.md, and the mod's README/manifest/notes.

Test target:
[mod folder / package / runtime tool]

Expected behavior:
[what should happen]

Please help me prepare the test, define what evidence to collect, review the result, and write/update the session summary. Do not broaden this into unrelated mod design unless I ask.

For bridge-enabled runtime mods, include console/dashboard evidence:

- dashboard mode: desktop-only or Mobile/LAN
- installed runtime folder matches staged/source files
- expected version marker actually loaded in game
- restart or no-restart reason for this pass
- dedicated per-mod log path, if one exists
- Agent evidence folder/report used, if the test depends on save/fleet data
- bridge profile and console prefix
- command queued and command ID
- `dashboard-bridge watching`, `command-received`, and `command-ack`
- ack status/result and pending cleared yes/no
- `console-event`, `console-cockpit`, `console-route`, and `console-handoff`
- whether mobile used only the mobile-safe subset
- whether `Copy + Prepare Analysis` captured the important lines
- crash/no-crash state and newest dump/log timestamp check
- rollback or uninstall result
```

## Standard Publish Chat Starter

Use this when one chat should focus on preparing exactly one public package, CurseForge page, contest entry, or release update:

```text
I'm working in:

C:\Dev\WindroseModWorkbench

This chat is only for publishing [mod folder / package].

Please read README.md, _analysis/windrose-mod-workbench-doc-index.md,
_analysis/windrose-chat-starter-guide.md,
_analysis/windrose-community-mod-standard.md,
_analysis/windrose-mod-release-workflow.md,
_analysis/windrose-release-gate-checklist.md,
_analysis/windrose-mod-release-readiness-audit.md,
_analysis/windrose-ethical-modding-policy.md, and the mod's
README/manifest/changelog/latest session summary before changing anything.

If this is for the CurseForge May 18, 2026 Windrose contest, also read:

- _analysis/windrose-curseforge-may-18-contest-publishing-guide.md

Goal:
[describe the publication target, store page, contest submission, or release update]

Please identify release blockers first, then make only the smallest changes needed
to produce an honest public release candidate. Do not describe a lab, candidate,
or untested scout as a finished stable gameplay mod.
```

## Suggested First Batch Of Chats

1. `[Workbench] Mod Workbench Baseline And Standards Audit`
2. `[Mod] Every Ship Is A Whale`
3. `[Mod] Pirate Treasure Delusion`
4. `[Mod] TradeNetwork`
5. `[Research] Currency And Character Editor Targets`
6. `[Workbench] Release Validation And Tracking`
7. `[Publish] CurseForge May 18 Contest Candidate`

## Operating Defaults

- One chat, one purpose.
- Before editing Workbench, dashboard, or runtime mod files, use the safe edit
  loop: preflight scan, narrow patch, syntax/guard check, runtime install
  verification when installed files are involved.
- Prefer narrow `apply_patch` edits for hand changes. Broad regex or string
  replacements across dashboard/runtime files require an explicit file allowlist,
  a dry-run count, and a reviewed diff before treating the work as safe.
- After dashboard edits, run the Workbench edit guard or dashboard health check.
  At minimum, syntax-check touched dashboard JavaScript before launch.
- For runtime mods, verify `source/`, `stage/`, and the installed UE4SS mod
  folder agree before treating an in-game test as meaningful.
- For tests using Character Editor Agent evidence, cite only the distilled report
  folder and conclusions in tracked summaries; keep raw exports and presets
  local-only.
- For UE4SS logger/debugger work, prefer a narrow direct hook or report command
  before any class/function hunt, and retire crash-prone scan shapes in the mod
  README/config/session notes.
- Treat F12 reservation as a preflight check, not only a release check.
- A mod chat should stay inside one mod folder unless the user asks otherwise.
- A research chat should produce durable notes and target catalogs, not packages.
- A test chat should produce evidence and a session summary, not new feature design.
- Workbench chats own shared standards, release validation, dashboard features, bridge profiles, Mobile/LAN surface safety, runtime list hygiene, and workspace health.
- Workbench chats also own the dashboard Git tab, Git safety rules, `.gitignore`
  policy, and clean snapshot flow for staging a selected mod with the right
  Workbench/standards docs.
- Alpha Goat Project's active direction is pak/IoStore research; its older UE4SS bridge artifact is lab evidence unless a future chat intentionally reopens that route.
- Every Ship Is A Whale's active direction is the v010 guarded UE4SS UI/currency
  correlation path; its cooked-pak experiment remains ignored local evidence
  unless a future dedicated Whale review extracts safe source from conclusions.
- Active mod work starts in `mods/<ModName>/` and uses `manifest/`, `source/`, `stage/`, `dist/`, `sessions/`, and `notes/`.
- Save editing, inventory mutation, UE4SS probing, and DLL/native work stay lab-only until proven safe.
- If a mod adds or changes bridge commands, update its README/config/manifest,
  dashboard profile, command access tiers, mobile-safe subset, handoff markers,
  and session summary in the same work pass.
