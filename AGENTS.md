# Windrose Mod Workbench Agent Instructions

Purpose: give Codex and other AI coding assistants the durable project rules before they touch Windrose mod files, Workbench code, or research notes.

## Read First

Before editing, read these files in order:

1. `README.md`
2. `_analysis/windrose-mod-workbench-doc-index.md`
3. `_analysis/windrose-mod-release-readiness-audit.md`
4. `_analysis/windrose-mod-decision-index.md`
5. `_analysis/windrose-community-research-index.md`
6. `_analysis/windrose-community-mod-standard.md`
7. `_analysis/windrose-agent-research-and-standards-workflow-2026-05-19.md`
8. `_analysis/windrose-compatibility-matrix.md`
9. `_analysis/windrose-mod-manifest-schema.md`
10. `_analysis/windrose-mod-release-workflow.md`
11. `_analysis/windrose-release-gate-checklist.md`
12. `_analysis/windrose-ethical-modding-policy.md`
13. `_analysis/windrose-save-cloud-safety-notes.md`
14. `_analysis/windrose-fmodel-asset-library-guide.md`

For a specific mod, also read its `CURRENT-STATE.md` first when present, then its `README.md`, `CHANGELOG.md`, `manifest/mod.json`, latest `notes/` entry, and latest `sessions/` summary before changing it.

## Workspace Rules

- `C:\Dev\WindroseModWorkbench` is the active repo. The old OneDrive copy is archive-only.
- Do not edit, stage, commit, or push from archive folders.
- Keep extracted game assets, raw FModel exports, saves, crash dumps, logs, generated packages, installers, and local machine settings out of Git.
- Preserve unrelated worktree changes. If the tree is dirty, inspect first and patch narrowly.
- Use `mods/<ModName>/source/` for hand-authored source, `stage/` for install-ready layout, and `dist/` only for generated packages.

## Git Checkpoint Rules

- At the end of a meaningful documentation, Workbench, or mod-edit slice, decide whether the completed work is ready for a checkpoint commit.
- Codex has standing permission to create local checkpoint commits for completed, meaningful Windrose work when the relevant reviewer hat says it is proper and the required safety checks pass.
- Do not merely recommend that the project owner ask for a commit again. If the safe next step is a local checkpoint commit, stage and commit the completed slice.
- Explain Git state in plain language when relevant:
  - `dirty`: there are local file changes not yet committed.
  - `ahead`: local commits exist that have not been pushed.
  - `behind`: remote commits exist that have not been pulled.
- Stage only the files that belong to the completed task. List unrelated dirty files that were left alone.
- Never push automatically. Do not pull, reset, clean, or rewrite history unless the user explicitly asks for that action.
- Do not auto-commit generated packages, local settings, logs, crash dumps, extracted game assets, private saves, secrets, unclear WIP, failed checks, or changes whose ownership is unclear.
- If a commit is not safe, explain the blocker plainly and suggest the next safe action.
- Before committing or deciding not to commit, run or report the appropriate checks for the change type and use a concise commit message.

## Windrose Modding Rules

- Treat every mod as unpublishable until release-readiness evidence says otherwise.
- Do not claim a mod works until a test session proves the intended behavior, not just package presence.
- Use the ethical north star from `_analysis/windrose-ethical-modding-policy.md`: learn the letter, respect the purpose, document reasoning, and do not use ambiguity as camouflage for harm.
- When platform rules, game intent, server authority, permissions, or safety boundaries are ambiguous, choose the conservative interpretation and record why.
- Keep save, inventory, economy, progression, spawning, ownership, and server-authority work lab-only until backed by backups and explicit proof.
- For pak or IoStore work, record package provenance before packaging or publishing.
- For release-shaped mods, keep the work transparent: add README `How It Works` or `Reviewer Notes` sections and use concise code comments for non-obvious or risky Lua/pak behavior.
- Current local evidence says Windrose reported Unreal Engine `5.6.1` metadata on 2026-05-18. Do not require UE `4.27` for Windrose unless a later test proves that exact need.
- Treat UE `5.7.x` packaging tools as unverified for Windrose `5.6.x` until a package-load session proves compatibility.
- Keep F12 free for Steam screenshots unless the project owner explicitly overrides that rule.

## Evidence Rules

Use these labels in research notes, compatibility entries, and release decisions:

- `local-confirmed`: verified from this machine, repo, installed game files, logs, or controlled test sessions.
- `official-source`: verified from official project, vendor, platform, or tool documentation.
- `community-claim`: reported by Discord, Nexus, CurseForge, GitHub issues, forums, or another modder, but not locally proven.
- `project-contributor-input`: direct input from Brian or an invited private project contributor/consultant, recorded with role, date, scope, and permission notes.
- `volatile-web-count`: a live count or status that can change, such as mod counts, active projects, or store metadata.
- `unverified`: plausible but not yet backed by local proof or a checked source.

Do not turn ChatGPT output, Discord messages, or web counts into durable project facts without a source link, check date, and evidence label.
Treat `project-contributor-input` as design, intent, review, or playtest evidence, not proof of game behavior unless paired with a `local-confirmed` test.

## Manual-Run Agent Workflows

This repo does not currently define repo-scoped skills, subagents, `.codex/config.toml`, or background automations. Treat role names such as Standards Reviewer, Windrose Researcher, Compatibility Analyst, Release Gatekeeper, Log Triage, and Source Policy Reviewer as manual-run workflows described in `_analysis/windrose-agent-research-and-standards-workflow-2026-05-19.md`.

## Reviewer Hat Trigger Rules

When a task clearly matches a reviewer role, briefly name the reviewer hat you are taking and why, then continue. If the review would be larger than the current task, recommend a separate reviewer pass instead of burying it inside implementation.

- New mod idea, folder creation, manifest shape, or release-state decision: use Standards Reviewer and Release Gatekeeper.
- UE version, UnrealPak, `repak`, `retoc`, UE4SS, FModel, IoStore, install path, dependencies, or conflicts: use Compatibility Analyst.
- Discord, ChatGPT, web research, mod counts, community claims, or changing a project rule from outside evidence: use Windrose Researcher.
- Nexus/CurseForge imports, third-party mods, private contributor input, raw artwork/design files, asset permissions, source trust, save data, or anti-cheat/server-boundary questions: use Source Policy Reviewer.
- Crash, fatal error, UE4SS log, game log, dump file, dashboard command marker, or test-session evidence: use Log Triage.
- Publishing, calling something stable, promoting from lab/scout, or packaging for other players: use Release Gatekeeper.
- Contradictory docs, old guidance, duplicated standards, or future-chat discoverability: use Standards Reviewer.

## Verification

For documentation-only changes, run `git diff --check` and targeted `rg` checks. For dashboard or runtime source changes, also run the Workbench edit guard and the syntax/runtime checks named in the community standard and release workflow.
