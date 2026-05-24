# Windrose Agent Research And Standards Workflow

Last updated: 2026-05-23

Purpose: make research and standards review repeatable for Codex chats, future assistants, and human collaborators without creating background bots or scraping workflows.

This document turns the 2026-05-19 research plan into manual-run roles and review passes. It complements the community standard, release gate, manifest schema, compatibility matrix, and release-readiness audit.

## Evidence Labels

Use one of these labels whenever a claim affects tool choice, packaging, install instructions, compatibility, safety, publishing, or release state:

| Label | Meaning | Use For |
| --- | --- | --- |
| `local-confirmed` | Verified from this machine, repo, installed game files, logs, or controlled test sessions. | Engine metadata, loaded mod markers, package-load tests, saved session summaries. |
| `official-source` | Verified from official project, vendor, platform, or tool documentation. | Tool docs, store pages, platform rules, official troubleshooting. |
| `community-claim` | Reported by Discord, Nexus, CurseForge, GitHub issues, forums, or another modder, but not locally proven. | Modding-chat guidance, author notes, compatibility tips. |
| `project-contributor-input` | Direct input from Brian or an invited private project contributor/consultant, recorded with role, date, scope, and permission notes. | UI design feedback, playtest observations, author intent, accessibility/readability concerns, private collaborator review. |
| `volatile-web-count` | A live count or status that can change quickly. | Current mod counts, contest status, active project counts, store/news data. |
| `unverified` | Plausible but not backed by local proof or a checked source. | ChatGPT answers, remembered facts, tool compatibility guesses. |

Each durable research note should include the check date, source path or URL when available, and whether the evidence is enough to change a project rule.
Treat `project-contributor-input` as design, intent, review, or playtest evidence, not proof of runtime behavior unless a controlled local test also supports the claim.

## Five-Pass Standards Review

Use this pass order when reviewing standards, adding new research, or reconciling a ChatGPT answer with the repo:

1. Inventory pass: list the relevant docs, active mod folders, release states, local evidence folders, and toolchain files before proposing changes.
2. Contradiction pass: compare claims against the doc index, release-readiness audit, manifest schema, release gate, current game/tool evidence, and current mod notes.
3. Windrose gap pass: look specifically for missing compatibility facts, package provenance, dependencies, conflicts, save risk, source policy, install target, and multiplayer authority notes.
4. Agent-readiness pass: check whether a future assistant can find the rule from `AGENTS.md`, the doc index, and the relevant mod README without chat history.
5. Rewrite pass: patch the smallest set of durable docs, preserve unrelated worktree changes, and mark any unproven claims as `unverified`, `community-claim`, or `project-contributor-input` as appropriate.

## Current-Truth And Regression Pass

Use this pass for long-running experimental mods before changing a route that has worked before:

1. Read the mod's `CURRENT-STATE.md` when present.
2. Read the mod's `notes/known-working-paths.md` when present.
3. Compare manifest, README, latest session summary, release-readiness audit, decision index, and current next-step note.
4. If those sources disagree, treat the mismatch as a Standards Reviewer trigger. Reconcile the current route before editing behavior.
5. For live UI behavior, separate log proof from Brian's visual/player-feel confirmation. Logs can show `SetText`; they cannot prove the tooltip was seen, readable, funny, or non-clunky.

## Manual-Run Roles

These are roles for a focused chat or task, not installed agents or scheduled automation.

| Role | Job | Primary Docs |
| --- | --- | --- |
| Standards Reviewer | Finds contradictions, missing release rules, and duplicated guidance. | `AGENTS.md`, doc index, community standard, release gate. |
| Windrose Researcher | Distills local evidence and community claims into dated notes. | Discord research note, FModel guide, compatibility matrix. |
| Compatibility Analyst | Maintains engine, package format, tool, dependency, and conflict facts. | compatibility matrix, manifest schema, release gate. |
| Release Gatekeeper | Decides whether a package can be called stable, scout, lab, or historical. | release-readiness audit, release workflow, release gate. |
| Log Triage | Reads UE4SS/game logs, crash notes, and session evidence before runtime changes. | session template, community standard, mod sessions. |
| Source Policy Reviewer | Checks whether a source, asset, platform, or research method is allowed. | ethical policy, save/cloud safety notes, FModel guide. |

## Reviewer Hat Trigger Rules

When a task clearly matches one of these triggers, Codex should briefly name the reviewer hat it is taking and why. Keep the note short, then continue with the work. If the review would be larger than the current task, recommend a separate reviewer pass.

| Trigger | Reviewer Hat |
| --- | --- |
| New mod idea, new mod folder, manifest shape, standards impact, or release-state decision. | Standards Reviewer, Release Gatekeeper |
| UE version, UnrealPak, `repak`, `retoc`, UE4SS, FModel, IoStore, install path, dependencies, or conflicts. | Compatibility Analyst |
| Discord, ChatGPT output, web research, mod counts, community claims, or converting outside research into project rules. | Windrose Researcher |
| Nexus/CurseForge import, third-party mod review, private contributor input, raw artwork/design files, asset permissions, source trust, private data, save data, anti-cheat, or public-server boundary. | Source Policy Reviewer |
| Crash, fatal error, UE4SS log, game log, dump file, dashboard command marker, or test-session evidence. | Log Triage |
| Publishing, stable/scout/lab promotion, release archive, package validation, uninstall proof, or sharing with other players. | Release Gatekeeper |
| Contradictory docs, stale guidance, duplicated standards, or future-chat discoverability. | Standards Reviewer |

Suggested phrasing:

```text
Reviewer hat: Compatibility Analyst, because this task depends on engine/tool/package compatibility.
```

Do not turn every tiny command into ceremony. Use the hat when it changes the quality of the decision or prevents a likely mistake.

## Source Policy

- Manual reading of user-provided Discord context is allowed when the user asks for it, but do not scrape, bot, or archive Discord channels.
- Prefer Nexus Mods and CurseForge for public Windrose mod source review, but still record source links, author notes, permissions, and check dates.
- Treat invited contributor feedback, private sketches, and consultant notes as `project-contributor-input`, separate from public internet research. Record contributor role, date, scope, and permission before turning the input into durable project requirements.
- Do not commit raw private artwork, personal notes, photos, or design source files unless Brian explicitly says they are meant to be tracked.
- Treat raw Discord uploads, shortened links, masked links, unexplained download buttons, and rehosted mod files as untrusted until manually reviewed.
- Keep third-party author files, extracted game assets, save data, raw logs, private account paths, and generated package binaries out of tracked docs.
- Do not help bypass anti-cheat, public-server restrictions, platform protections, or another author's permissions.
- When terms, permissions, server boundaries, or safety impact are ambiguous, choose the conservative interpretation, document the reasoning, and do not use ambiguity as a path to affect other players or publish risky work.
- Do not write durable web counts or active-project counts unless they are dated and labeled `volatile-web-count`.

## Compatibility Review Fields

When a claim touches toolchain or release compatibility, capture these fields in `_analysis/windrose-compatibility-matrix.md` or the relevant mod manifest/session:

- Windrose build or date checked.
- Observed engine metadata.
- Package format: plain pak, IoStore, UE4SS runtime, server script, tool-only, or hybrid.
- Source container type and basename.
- Packaging or runtime tool name, version, and path.
- Install target and whether all players, host only, or server install is required.
- Dependencies, optional requirements, incompatible mods, and same-target conflicts.
- Tested session, result confidence, and rollback/uninstall proof.
- Source links and evidence label.

## Current Toolchain Baseline

- `local-confirmed`: Windrose executable metadata observed on 2026-05-18 reported UE `5.6.1`.
- `local-confirmed`: the shipped package layout includes `.pak`, `.utoc`, and `.ucas` IoStore sidecars.
- `unverified`: UE `4.27` is not currently supported as a Windrose requirement by local evidence.
- `unverified`: UE `5.7.x` packaging tools remain unproven against Windrose `5.6.x` unless a package-load test records success.
- `community-claim`: Discord guidance favors `repak` for original plain `.pak` sources and `retoc` for original IoStore `.utoc/.ucas` sources; keep this paired with local package-load evidence before release.

## Output Shape For Research Updates

Use this compact shape in future notes:

```text
Claim:
Evidence label:
Checked date:
Source:
Contributor role and permission, if `project-contributor-input`:
Local evidence:
Impact on standards:
Impact on active mods:
Next proof needed:
```

Rule of thumb: a future assistant should be able to tell which statements are proven, which are community advice, and which are still only leads.
