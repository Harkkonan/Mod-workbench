# Windrose External Memory Structures Review

Date: 2026-05-24
Status: review report, not a standards change yet.
Reviewer hats: Standards Reviewer, Log Triage, Release Gatekeeper, Source Policy Reviewer.

## Purpose

Review the external memory structures the Workbench already uses to keep Codex,
future chats, and human collaborators from relying on chat memory alone.

This report focuses on the behavior Brian observed during Pirate Treasure
Delusion work: README-style mod documents help keep testing and troubleshooting
consistent, but Codex can still lose or underuse a known working path from an
earlier version when a mod has many versions, many session notes, and a long
experimental history.

This is not a claim that Codex lacks basic coding knowledge. The general best
practice is familiar software discipline: read the docs, check prior versions,
look for known working paths, avoid stale assumptions, and prove regressions
with tests. The Windrose-specific issue is that long live-game experiments need
small, explicit external memory structures because model attention is not the
same thing as durable project memory.

## Sources Reviewed

- `AGENTS.md`
- `README.md`
- `_analysis/windrose-mod-workbench-doc-index.md`
- `_analysis/windrose-mod-release-readiness-audit.md`
- `_analysis/windrose-mod-decision-index.md`
- `_analysis/windrose-community-research-index.md`
- `_analysis/windrose-community-mod-standard.md`
- `_analysis/windrose-agent-research-and-standards-workflow-2026-05-19.md`
- `_analysis/windrose-compatibility-matrix.md`
- `_analysis/windrose-mod-manifest-schema.md`
- `_analysis/windrose-mod-release-workflow.md`
- `_analysis/windrose-release-gate-checklist.md`
- `_analysis/windrose-ethical-modding-policy.md`
- `_analysis/windrose-save-cloud-safety-notes.md`
- `_analysis/windrose-fmodel-asset-library-guide.md`
- `_analysis/pirate-treasure-delusion-next-step-plan.md`
- `mods/PirateTreasureDelusion/README.md`
- `mods/PirateTreasureDelusion/CHANGELOG.md`
- `mods/PirateTreasureDelusion/manifest/mod.json`
- latest PTD notes and session summaries, especially:
  - `mods/PirateTreasureDelusion/notes/gameplay-impact-investigation-2026-05-20.md`
  - `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.73_broad_paint_diagnostic_prepared/summary.md`
  - `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.72_delayed_hover_cue_prepared/summary.md`
  - `mods/PirateTreasureDelusion/sessions/2026-05-24_PirateTreasureDelusion_v0.70_rum_surface_guard/summary.md`

## What We Already Have

| Memory structure | Where it lives | How it helps |
| --- | --- | --- |
| Root assistant rules | `AGENTS.md` | Forces future chats to read the durable standards, preserve unrelated changes, use evidence labels, and inspect mod README/changelog/manifest/latest notes before mod edits. |
| Workspace overview | `README.md` | Explains active workspace, old OneDrive archive boundary, local-only evidence, Workbench pages, Git safety, and dashboard evidence surfaces. |
| Doc index | `_analysis/windrose-mod-workbench-doc-index.md` | Gives future chats a map to current standards, route decisions, research notes, and local-only evidence locations. |
| Release-readiness audit | `_analysis/windrose-mod-release-readiness-audit.md` | Shows mod state at a glance: lab/scout/stable/historical, publishability, latest result, and key evidence. |
| Decision index | `_analysis/windrose-mod-decision-index.md` | Separates current route from retired/deferred routes so old experiments do not become accidental guidance. |
| Community standard | `_analysis/windrose-community-mod-standard.md` | Defines naming, packaging, evidence, runtime hotkey, retired knowledge, and transparency rules. |
| Agent workflow | `_analysis/windrose-agent-research-and-standards-workflow-2026-05-19.md` | Gives manual reviewer hats, five-pass review, evidence labels, and output shapes for research updates. |
| Compatibility matrix | `_analysis/windrose-compatibility-matrix.md` | Keeps engine/tool/package facts from being scattered across mod notes. |
| Manifest schema | `_analysis/windrose-mod-manifest-schema.md` | Makes each mod machine-readable: release channel, confidence, runtime safety, source trust, commands, dependencies, conflicts, and evidence links. |
| Release workflow and gate | `_analysis/windrose-mod-release-workflow.md`, `_analysis/windrose-release-gate-checklist.md` | Define how install proof, gameplay proof, rollback, package layout, and session summaries become release evidence. |
| Per-mod README/changelog/manifest | `mods/<Mod>/README.md`, `CHANGELOG.md`, `manifest/mod.json` | Keep mod purpose, current controls, change history, install target, command surface, and safety boundaries near the mod. |
| Per-mod notes | `mods/<Mod>/notes/` | Hold design investigations, target research, performance notes, and longer context that should not live in the README forever. |
| Per-mod sessions | `mods/<Mod>/sessions/*/summary.md` | Preserve install/gameplay/test proof in small summaries that can be linked by Release Gate and future chats. |
| Workbench session workflow | Debug page plus ignored `_analysis/WindroseModWorkbench/sessions/` local evidence | Captures local logs and private artifacts, then promotes only sanitized `summary.md` into tracked mod sessions. |
| Asset library and dossiers | `_analysis/windrose-fmodel-asset-library-guide.md` plus ignored `_analysis/WindroseAssetLibrary/` | Stores local relationship/search evidence without committing raw FModel exports or game-owned asset bodies. |
| Runtime markers and handoff | Per-mod console/dashboard commands such as `ptd cockpit`, `ptd handoff`, `Copy + Prepare Analysis` | Let logs reconstruct test sequence, command IDs, loaded build, safety state, and current evidence after a live session. |
| Git checkpoints | Normal Git history plus Workbench Git safety gates | Creates durable project snapshots and keeps generated/private/local evidence out of commits. |

## How The Intended System Works

The existing system is layered:

1. `AGENTS.md` and the doc index tell a future chat what to read first.
2. The release audit says what each mod is allowed to be called today.
3. The decision index says which route is current and which routes are retired.
4. The mod README and manifest say what the current build does, exposes, and
   promises.
5. The changelog explains how the current build got there.
6. Session summaries prove what actually happened in-game or during install.
7. Local-only evidence stores logs, raw exports, and private data outside Git.
8. The Workbench UI surfaces route status, release gate warnings, stale evidence,
   asset confidence, runtime install truth, and command bridge state.

In plain language: current truth should be discoverable without chat history,
and proof should be newer than the behavior being claimed.

## What Is Working Well

- The project has unusually strong external memory for a solo modding workflow.
- Each migrated mod has a README, changelog, manifest, source folder, stage
  folder, and at least one tracked session summary.
- PTD has rich evidence: 49 tracked session summaries, a current README, a
  manifest with runtime safety markers, and a changelog that records each
  important v0.47-v0.73 shift.
- The system already distinguishes `local-confirmed`, `community-claim`,
  `project-contributor-input`, and `unverified` evidence.
- The repo already has a rule to read the mod README, changelog, manifest,
  latest note, and latest session before changing a specific mod.
- Workbench evidence tools already understand stale evidence as a real problem,
  especially asset confidence and release-gate checks.
- PTD has the exact kind of proof that should help a future agent: v0.47 proved
  Guinea display paint, v0.56/v0.56.1 proved one successful paint and disarm,
  v0.66.1 proved visible TimedBuff message paint, v0.67 proved the low-clunk
  one-root route, v0.70 proved visible false-treasure Piastre paints after the
  Rum surface guard, and v0.73 names the current logged-but-not-visible
  regression theory.

## Where The System Is Weak

### 1. Current Truth Is Spread Across Too Many Files

PTD currently requires reading several large surfaces to answer a simple
question: "What is the current route?"

Observed on 2026-05-24:

- `mods/PirateTreasureDelusion/README.md` says current build is
  `v0.73-broad-paint-diagnostic`.
- `mods/PirateTreasureDelusion/manifest/mod.json` says version `0.73` and
  workbench build `v0.73-broad-paint-diagnostic`.
- The latest tracked PTD session summary is
  `2026-05-24_PirateTreasureDelusion_v0.73_broad_paint_diagnostic_prepared`.
- `_analysis/windrose-mod-release-readiness-audit.md` still lists the PTD
  latest result as `v0.71 visibility repaint tuning prepared; v0.70 Rum surface
  guard runtime-confirmed`.
- `_analysis/windrose-mod-decision-index.md` still says v0.71 is the current
  prepared route.
- `_analysis/pirate-treasure-delusion-next-step-plan.md` still opens with
  v0.71 as the current goal, even though newer README/changelog/session files
  point to v0.73.

This does not mean the older docs are useless. It means they are not all
converging on the same current-state headline. That is exactly the shape of
external memory drift that can cause Codex to act as if a known path is unknown.

### 2. PTD Has Too Much Good History In The README

The PTD README is valuable, but it is also long enough that it competes with the
current route. It contains the story from v0.53 through v0.73, old Conquistador
paths, retired crash paths, old hotkey history, current bridge commands, current
smoke route, and old test routes.

That helps a human reviewer who is reading carefully. It is harder for an agent
under context pressure because old, current, prepared, proven, and retired
routes are all in one document.

### 3. Known Working Paths Are Present But Not Pinned

The project has proof of successful Piastre and Guinea tooltip painting, but the
proof is distributed across changelog entries, README paragraphs, and session
summaries.

For regression work, the first thing Codex needs is a compact answer:

```text
Feature: Piastre/Guinea tooltip text paint
Known working: v0.47 Guinea, v0.56 one-paint/disarm, v0.66.1 visible TimedBuff,
v0.67 low-clunk, v0.70 visible false-treasure Piastre after Rum guard
Current regression: v0.71-v0.73 logged SetText but visible paint unreliable
Next diagnostic: v0.73 broaden roots/paints/repaints, then inspect readback if
still invisible
```

That answer exists in pieces, but not as a single pinned working-path row.

### 4. Large Manifest Marker Lists Help Machines More Than Humans

PTD's manifest has a very detailed `runtimeSafety.stableMarkers` list. That is
useful for Workbench validation and log matching, but it is not a good thinking
surface for Codex or Brian. It is too broad to answer "what matters now?"

### 5. Prepared, Runtime-Confirmed, And Historical Evidence Need Stronger Visual Separation

The docs use evidence labels well, but a future chat still has to parse several
phrases:

- prepared
- pending gameplay proof
- runtime-confirmed
- visually observed
- local-configured
- lab-only
- retired
- disabled-after-crash

These are correct, but they should be summarized in a small current-state card
before an agent attempts a fix.

## What Is Likely To Help

### Highest Value: Per-Mod Current Truth Card

Add a small per-mod current truth file for complex mods, especially PTD.

Suggested path:

```text
mods/PirateTreasureDelusion/CURRENT-STATE.md
```

Suggested size: one to two pages.

Suggested fields:

```text
# Pirate Treasure Delusion Current State

Updated:
Current build:
Release state:
Confidence:
Last runtime-confirmed behavior:
Current prepared route:
Current regression/question:
Known working paths:
Retired or banned paths:
Fresh evidence:
Stale or superseded evidence:
Human-only confirmation needed:
Next safe test:
Do not change until you have searched:
```

Why this helps: it gives Codex a small first memory target before it opens the
long README, changelog, manifest, and sessions.

### High Value: Known Working Path Ledger

Add either a section in `CURRENT-STATE.md` or a separate compact file:

```text
mods/PirateTreasureDelusion/notes/known-working-paths.md
```

Example row shape:

| Behavior | First proof | Latest proof | Current status | Regression warning |
| --- | --- | --- | --- | --- |
| Guinea tooltip display paint | v0.47 smoke | Later PTD currency routes | Proven as display-only | Do not claim current v0.73 visibility from old proof alone. |
| Piastre Rum Delusion paint | v0.63/v0.65 | v0.70 visible false-treasure pass | Proven route, current visibility regression under v0.71-v0.73 diagnostics | Search v0.70 before inventing a new paint route. |
| Low-clunk one-root paint | v0.67 | v0.67 performance pass | Proven low-clunk, suspected too narrow for current visible reliability | v0.73 tests whether cap caused hidden paints. |
| Direct helmet equipment walk | v0.57 crash | disabled in v0.57.1+ | Retired | Do not rerun live `R5PlayerEquipment` property walk. |

Why this helps: it turns regression memory into a structured lookup instead of
a story hunt.

### High Value: Regression Review Rule

Before changing a behavior that used to work, require the agent to answer:

```text
What is the known working path for this behavior?
Which version/session proved it?
What changed after that?
Is this a regression, a new route, or a test-visibility problem?
What evidence is fresh, stale, or superseded?
```

This is normal programming practice, but Codex needs it as an explicit task
when the project is long and experimental.

### Medium Value: Staleness Checker For Current-State Disagreement

Workbench could add or extend a check that compares:

- README current build
- manifest version/workbenchBuild
- latest session summary folder
- release-readiness audit latest result
- decision index current route
- next-step plan headline

If they disagree, show a "current truth drift" warning before a mod edit or
release decision.

This would have flagged the PTD v0.71/v0.73 split immediately.

### Medium Value: Split README History From Current Use

Keep the README, but move some deep old-version narrative into notes when the
mod stabilizes:

- README: purpose, current build, install target, current controls, current test
  route, safety promises, latest proof, uninstall.
- `CHANGELOG.md`: chronological changes.
- `notes/history.md` or existing notes: old investigations, abandoned paths,
  detailed research trails.
- `CURRENT-STATE.md`: small current truth for Codex and Brian.

Do not delete old history. The point is to stop old and current routes from
having equal visual weight.

### Medium Value: Human-Confirmation Gate For Live UI Mods

For PTD-like mods, mark the task as not suitable for fully unsupervised agent
work when the proof depends on:

- Brian visually seeing a tooltip change.
- Hovering while the console/dashboard steals focus.
- Subjective player feel such as lag, clunk, readability, or humor.
- Fullscreen/windowed constraints.
- One-off game state timing such as Rum buff visibility.

An agent can prepare, instrument, and analyze. It cannot replace the human
visual/play-feel confirmation.

## What Is Less Likely To Help

- Adding more long standards prose without a small current-state surface.
- Expanding PTD's manifest marker list as the main memory solution.
- Requiring every future chat to read every historical session in full.
- Deleting old sessions or notes. They are useful evidence; they just need a
  better index and status layer.
- Treating Workbench README/docs as proof that the mod works. They are memory
  and guidance. Runtime/gameplay sessions are still proof.

## Recommended Next Steps

1. Create `mods/PirateTreasureDelusion/CURRENT-STATE.md` before the next PTD
   behavior edit.
2. Add a compact `Known Working Paths` table for PTD tooltip paint, Rum trigger,
   low-clunk tuning, delayed cue, broad-paint diagnostic, retired helmet walk,
   and retired icon-count paint.
3. Update or retire `_analysis/pirate-treasure-delusion-next-step-plan.md`
   because its headline still points at v0.71 while the active prepared route
   is v0.73.
4. Refresh the PTD rows in `_analysis/windrose-mod-release-readiness-audit.md`
   and `_analysis/windrose-mod-decision-index.md` so they match README,
   manifest, changelog, and latest session summaries.
5. Add a small standards rule later, only after the PTD current-state card
   proves useful:

   ```text
   For complex experimental mods, read the per-mod CURRENT-STATE.md first. If a
   behavior used to work, identify the known working path and the proof session
   before proposing a new fix.
   ```

6. Consider a Workbench "current truth drift" check after the manual workflow is
   clear.

## Suggested PTD Current Truth Draft

This is a draft shape, not yet a committed PTD state file.

```text
Current build: v0.73-broad-paint-diagnostic
Release state: scout, not publishable
Confidence: linked; v0.73 gameplay proof pending

Last runtime-confirmed behavior:
- v0.70 proved the Rum surface guard.
- Ordinary Rum Bottle inventory tooltip did not start Rum Delusion.
- Active Rum Bottle long-effect/status tooltip did start the PTD-local
  120-second buff.
- Active Piastre false-treasure messages were visibly observed with one root,
  one display paint, one 150ms repaint, icon_paints=0, and no inventory/save/
  status mutation.

Current problem:
- v0.71/v0.72 reported successful SetText/repaint markers, but Brian did not
  reliably see the tooltip change.
- The issue appeared across characters, so treat it as a tooltip visibility /
  target identity / paint cap diagnostic, not a save-specific problem.

Current prepared test:
- v0.73 keeps Rum surface guard and delayed hover cue.
- Temporarily broadens active paint coverage to MAX_TOOLTIP_ROOTS=3,
  MAX_DISPLAY_PAINTS=3, DISPLAY_PAINT_RETRY_MS=0,75,150,300,600.

Decision:
- If visible paint becomes reliable without clunk, tune down toward the smallest
  reliable limits.
- If logs still show paint but the tooltip remains invisible, stop adding timing
  retries and inspect tooltip identity/readback.

Do not revive:
- v0.57 direct live R5PlayerEquipment walk.
- v0.51 icon/toolbelt badge paint.
- broad automatic status/effects scanning during normal play.
- runtime hotkeys in testing builds.
```

## Bottom Line

The Workbench already has strong external memory. The missing layer is not
"more docs." The missing layer is a small, current, regression-aware memory
surface that future Codex chats must read before they interpret long history.

README documents help. Changelogs help. Session summaries help. But PTD shows
that for complex live-UI experiments, Codex needs a pinned current truth plus a
known-working-path ledger to keep earlier proof from getting buried.
