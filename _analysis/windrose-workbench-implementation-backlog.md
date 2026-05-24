# Windrose Workbench Implementation Backlog

This backlog turns the critique recommendations into buildable Workbench features.

## Priority 1: Manifest Enforcement

- Add a manifest reader for `mod.json`.
- Validate required fields before install.
- Show mod type, install target, release channel, confidence, and known risks in the UI.
- Warn when `releaseChannel` is `lab`.
- Refuse release packaging when required files are missing.

Status: first slice implemented in the dashboard package inspector and installer.

## Priority 2: File And Sidecar Validation

- Detect `.pak`, `.ucas`, and `.utoc` files with the same basename.
- Warn when an IoStore package is missing a sidecar.
- Record pak package provenance: original container type, original basename, packaging tool, and output sidecars.
- Record observed game engine/build evidence and packaging tool version/path for pak and IoStore experiments.
- Validate the community rule that plain `.pak` sources use `repak`, while IoStore `.utoc/.ucas` sources use `retoc`.
- Warn when the configured UnrealPak or IoStore tool path points to an unmatched newer engine branch, such as UE 5.7 against observed Windrose UE 5.6.x metadata.
- Remove any hard-coded assumption that Windrose requires UE 4.27 unless a future current-build test proves it.
- Record file size and SHA-256 in `mod.json`.
- Uninstall only files listed in the manifest.

Status: fourth slice implemented. Preview/install validation and installed-file snapshots already check basic sidecars and hashes. Release Gate now adds a dedicated archive/provenance pass that warns when no built `.zip`/`.7z` was selected, validates one-folder archive shape, checks top-level release docs, flags workspace-shaped release file paths, checks manifest size/SHA-256 coverage, verifies pak/IoStore sidecar families, and validates `packageProvenance` source container, original basename, tool, tool version/path, output sidecars, and engine evidence. The Mods page Manifest Backfill helper can safely apply current SHA-256 and byte-size values for existing manifest-listed files, and drafts package provenance for human review. The Mods page Archive Helper now drafts the recommended `dist` archive name, one-folder release shape, `files/pak` or `files/ue4ss` layout, release-manifest preview with current hashes/sizes, manual packaging outline, and pak/IoStore provenance checklist without creating, moving, deleting, or publishing files. Remaining work: optional user-approved archive build/copy actions and deeper provenance apply only after package-load evidence is available.

## Priority 3: Conflict Detection

- Compare pak basenames.
- Compare staged cooked asset paths from `sourceAssets`.
- Compare UE4SS mod folder names.
- Compare load-order prefixes.
- Compare gameplay targets and manifest-declared conflict patterns.
- Show conflict severity from manifest metadata.

Status: second conflict-detection slice implemented on the Mods page and `/api/mod/conflicts`. The Workbench compares pak/IoStore basenames, cooked asset paths from `sourceAssets`, UE4SS runtime folder claims, load-order prefixes/bands/hints, gameplay target vocabulary, and manifest-declared conflicts. Exact pak basename and UE4SS folder collisions are blockers; cooked asset, load-order, and gameplay overlaps are release cautions; unmatched declared conflict patterns stay informational unless a concrete workspace mod is matched. Conflict Detection v2 adds `compatibilityAcknowledgements`/`compatibility.acknowledgedOverlaps` support, evidence-backed overlap notes, caution downgrades only when the acknowledgement is intentional and the local evidence path exists, and built archive layout comparison against the workspace manifest conflict surface. Exact install overwrite risks remain blockers even when acknowledged. The Release Gate includes these conflict verdicts. Remaining work: one-click acknowledgement drafts and deeper third-party archive import comparison.

## Priority 4: Session Summary Generation

- Create session folders from the Workbench.
- Generate `session.json`.
- Generate `summary.md` from the session template.
- Save installed mod snapshot.
- Copy `UE4SS.log`.
- Save Companion captures when available.
- Record pass/fail/inconclusive/crash.

Status: second full-use slice implemented. Install actions now generate polished install-only summaries with `session.json`, `installed-files.json`, `installed-mods.json`, `installed-paks.json`, backup notes, hashes/sizes, and a clear statement that install evidence is not gameplay proof. Gameplay sessions now capture a local evidence folder with log, crash metadata, runtime install match, runtime safety, profile marker, installed mod/pak, conflict, and command-ladder artifacts; the Debug page has a Session Proof form for goal, expected/observed behavior, result, confidence, decision, proof claim, markers, limits, and next action. Finalizing a gameplay session rewrites a readable `summary.md` and can mirror only that sanitized summary into the owning mod's `sessions/` folder so the Release Gate can count it without committing raw logs or local captures. The Debug page now also has Session History backed by `/api/gameplay/session-history`: it lists local Workbench sessions and mirrored mod `summary.md` evidence, filters by selected mod/kind/search, previews summary-only evidence, and reopens local gameplay sessions into the proof form when `session.json` is still available. Remaining work: copy structured Companion captures when that surface produces durable event/map files, and add richer sorting/grouping once session volume grows further.

## Priority 5: Profile-Owned Log Markers

- Add `runtimeMarkers` support from `mod.json` or profile JSON.
- Let profiles define version, start, end, important, and error markers.
- Let profiles define console prefix, bridge profile ID, command file, acknowledgement file, full command allowlist, and mobile-safe command subset.
- Validate that script/config/README/manifest/dashboard profile details match before testing.
- Add a handoff coverage check.
- Include missing marker, bridge command, pending-command, acknowledgement, and mobile-safe warnings in the handoff file.

Status: second validation slice implemented. The dashboard now exposes a Profile Marker Check on the Debug page and `/api/profiles/markers`, and Copy + Prepare Analysis includes the same drift warnings in the handoff. The check compares dashboard bridge profile IDs, manifest `runtimeMarkers`, console prefixes, command/ack files when the profile uses the file-backed dashboard bridge, mobile-safe subsets, script constants, README command claims, pending command state, acknowledgement failures, and handoff marker coverage. Drowned scout ownership was split into two console-only runtime profiles (`drownedbr` and `drownedrt`) so the Workbench no longer treats them as one mixed dashboard bridge. Remaining work: keep growing marker coverage as new mods become testable.

## Priority 6: Release Gate

- Add a "Validate Release" action.
- Check archive layout.
- Check manifest fields.
- Check README and CHANGELOG.
- Check uninstall rules.
- Check known risks.
- Check test sessions.
- Block stable release when confidence is below `mod-proven`.

Status: sixth slice implemented on the Mods page and `/api/mod/release-gate`. The gate now produces one "can this be shared?" verdict across release channel/confidence, README command and risk transparency, test evidence summaries, evidence age/drift, selected runtime before-test truth, command access tiers, conflict detection, release archive shape, pak/IoStore provenance, sidecars, file hashes/sizes, generated/local evidence exclusion, manifest-listed files, and uninstall rules. It blocks `lab`, `workbench-only`, not-package-ready, missing-test-evidence, undocumented command/risk, stable-without-`mod-proven`, server-risk, mutating-outside-lab, exact install conflicts, local/generated artifact cases, bad archive roots, missing IoStore sidecars, missing/contradictory cooked-package provenance, and release-shaped profile/runtime truth failures. Validate Release also cross-links source/stage/installed match, profile marker drift, stale installed files, pending command/ack state, Windrose restart state, latest session summary date, current runtime hash mismatches, and asset-confidence proof age, then generates a release notes draft from manifest metadata, package files, provenance, known risks, uninstall rules, and linked test evidence. The Manifest Backfill helper now turns several Release Gate findings into safe applies or review drafts for `sourceTrust`, `entryBehavior`, `runtimeSafety`, file hashes/sizes, package provenance, and source asset confidence links. The Archive Helper adds a convenience layer before the gate by showing the clean archive shape and provenance checklist to use before manually building and revalidating a `.zip`/`.7z`. Remaining work: one-click compatibility acknowledgement drafts and more automated provenance writes only when source container/tool evidence is proven.

## Priority 7: Asset Confidence Tracking

- Add confidence to asset-library records.
- Support values: `candidate`, `linked`, `runtime-confirmed`, and `mod-proven`.
- Show confidence beside asset targets in the UI.
- Require a linked session before promoting to `mod-proven`.

Status: seventh slice implemented. The Asset page can create local research dossiers with candidate relationship seeds, matching FModel paths/snippets, saved searches, tracked notes, local references, and recent UE4SS log evidence. It now starts with a Research This Mod guide that answers what is being researched, which terms to use, what the latest dossier found, and the next safe evidence step; Drowned first proof, PTD, TradeNetwork, Whale, AlphaGoat, and general presets provide curated terms without changing manifests. Dossier leads can be loaded into the existing Asset Confidence form as `candidate` records for human review. The page still has an Asset Confidence panel backed by local-only `_analysis/WindroseAssetLibrary/relationships/asset-relationships.json`, shows confidence beside asset search results, supports `candidate`, `linked`, `runtime-confirmed`, and `mod-proven`, and blocks `mod-proven` promotion unless an existing Workbench/mod session summary or session folder is linked. Session summaries can suggest and apply local-only relationship records from named asset paths, so Drowned-style scout evidence can promote paths from `candidate` to `linked` or `runtime-confirmed` without editing tracked manifests by hand. Gameplay session finalization can optionally apply the same distilled promotions when the session is mirrored. The Manifest Backfill helper can draft `sourceAssets` confidence/evidence links from local relationship records for human review. Relationship rows now show whether linked proof is current or stale against the owning mod's source/stage/manifest surface, and Release Gate warns when runtime-confirmed/mod-proven asset proof is older than current mod files. Asset Confidence records can be searched, filtered by topic/confidence/evidence state, and opened into the edit form with stable record keys so Drowned asset proof can be corrected without duplicate bookkeeping. Remaining work: batch edits, richer group-by views, and optional per-mod manifest `researchTerms` only after the guided UI proves which terms are durable.

## Priority 8: Runtime Safety Validation

- Detect runtime tools that declare startup mutation, repeated scans, or broad object discovery.
- Show warnings when a manifest marks inventory/save mutation or crash-prone scouts.
- Show save-risk warnings for inventory, stack, storage, container, custom item, decoration, build-entry, and world-storage mods until session evidence proves safety.
- Default client/server requirement to unknown for save, ship, quest, stack, storage, build, and custom-item mods until session evidence proves otherwise.
- Require explicit `lab` release channel for risky probes.
- Require bridge commands to declare risk level and mobile-safe status.
- Warn when a risky or mutating bridge command is exposed through the Mobile/LAN companion.
- Add checklist fields for scan caps, cooldowns, and stable log prefixes.
- Add checklist fields for the UE4SS crash protection pattern: kill switches, protected calls, nil/missing-field checks, begin/end markers, and retired unsafe scan shapes.
- Add checklist fields for "safe by default": safe mode present, loops off by default, startup mutation off by default.
- Add a release validation warning when a runtime tool has risky features but no documented kill switch hotkey.
- Include runtime safety warnings in release validation output.
- Add a specific warning when a runtime tool exposes `StaticFindObject`, broad `FindAllOf`/`ForEachUObject` hunts, broad widget/property dumps, or combat/mining-time field scans without an explicit `lab` gate and retired-scan note.
- Validate that bridge/handoff profiles include dedicated per-mod log markers and loaded-version markers for active runtime scouts.

Status: runtime safety plus first backfill helper slice is implemented. The gate adds a "Runtime safety and crash guards" verdict for selected UE4SS/runtime-shaped mods, inspecting source/stage/files `Scripts/main.lua`, adjacent `config.txt`, runtime README text, manifest safety/risk fields, command tiers, and session summaries. It warns or blocks on safe mode off by default, startup mutation, broad scan/dump/discovery toggles enabled by default, high-risk `DumpAllActors`/`FindAllOf("Class")`/`ForEachUObject`/`FindObjects`/widget/property discovery without lab/retired notes, missing caps, missing protected-call/guard patterns, missing kill switches, missing stable markers, and selected pre-test runtime-safety findings. It also recognizes documented disabled-after-crash/retired scan routes, visible caps, protected calls, safe-mode language, and disable/kill-switch commands as positive evidence. A structured `runtimeSafety` manifest promise block is now documented and checked across top-level manifests and variant safety records: safe mode default, startup mutation, startup loops, manual activation, broad discovery defaults, scan caps, protected calls, nil guards, kill switches, stable markers, retired unsafe scans, and Mobile/LAN mutation posture. The Manifest Backfill helper now drafts missing top-level `runtimeSafety` blocks from source/config/marker evidence, but keeps them review-only because they are behavioral promises. Release Gate still checks source/config contradictions and now includes profile-marker and pending-command truth through the Before Test cross-link, so the manifest promise cannot hide unsafe defaults. Remaining work: keep expanding runtime-safety pattern recognition as new crash routes are retired.

## Priority 9: Path And Input Hardening

- Validate all dashboard paths against configured project/game roots.
- Refuse path traversal and unsupported manifest target folders.
- Keep extracted game assets, dumps, logs, and private local research ignored by Git.
- Add a pre-commit/release check for accidental `.dmp`, `.pak`, `.ucas`, `.utoc`, `.uasset`, and extracted FModel files.

Status: second slice implemented. Migration safety hardening already protects local-only secrets, saves, Steam userdata, extracted assets, FModel exports, generated packages, staged install output, and the current Whale cooked-pak experiment files. The Workbench now also has a visible Local-Only Sweep in the Git tab, `/api/workspace/local-only-sweep`, and `node WindroseModWorkbench\Tools\local-only-sweep.js`. It scans for staged/tracked or release-boundary dumps, logs, paks, IoStore sidecars, raw cooked assets, raw FModel exports, generated packages, private save/Character Editor evidence, Workbench caches, local scratch folders, and ignored evidence folders; Git commit actions now require the sweep to have no blockers, and Release Gate includes the selected package boundary result. Remaining work: add one-click cleanup/move guidance for safe cases without deleting anything automatically.

## Priority 10: Retired Knowledge And Cleanup

- Link retired folders to salvage notes before deletion.
- Mark retired runtime tools as non-installable by default.
- Keep stable checker/runtime tools separate from lab builds.
- Keep old generated package snapshots out of release views.
- Keep runtime backup folders out of the live UE4SS Mods list and move dated backup folders into Workbench backups instead of leaving them beside active runtime mods.

Status: third slice implemented. AlphaGoatProject v003 runtime artifacts and Whale cooked-pak artifacts are explicitly marked as lab/local evidence rather than current install routes, and `_analysis/windrose-mod-decision-index.md` now records the active route plus retired/deferred lessons for each migrated mod. The Mods page Decision Index / Retired Knowledge panel also exposes manifest-derived retired lessons, generated output warnings, and historical-note banner checks. The Mods page now has suggestion-only Retired Knowledge cleanup helpers backed by `/api/mod/retired-cleanup`; they flag live UE4SS backup folders, stale runtime mod-list entries, retired routes still present in the live install, older generated `dist` snapshots, package-cache snapshots, and Workbench backup pileups without deleting, moving, disabling, or editing anything automatically. Remaining work: add optional user-approved move/archive actions only after Brian reviews the suggested targets.

## Priority 11: Git Snapshot Flow

- Keep the dashboard Git tab aligned with the whitelist-style `.gitignore`.
- Stage selected mods without forcing generated archives, paks, logs, dumps, private asset-library output, Workbench backups, or machine settings.
- Keep push as an explicit action after a GitHub `origin` is deliberately configured.
- Add future per-mod commit message suggestions from manifest ID, version, release channel, and latest session summary.

Status: first slice implemented in the browser dashboard. It can initialize the clean workspace repo, stage a selected mod, stage mod plus Workbench/standards docs, safety-check staged files, commit, set origin, and push. The first private GitHub baseline was pushed from `C:\Dev\WindroseModWorkbench` after migration safety hardening and Stage 4/5 standards decisions.

## Priority 12: Character Editor Agent Evidence

- Add a Workbench read-only evidence panel for the local `Agent edit` project.
- Detect latest Agent `report`, `health`, `fleet`, `worlds`, and `diff` export folders.
- Import only distilled CSV/summary facts into the dashboard view; keep raw JSON, presets, save UUIDs, account paths, and backup inventories local-only.
- Let a session summary reference the Agent command/report folder and selected distilled conclusions.
- Add release/session warnings when a mod claims save, inventory, fleet, recipe, currency, or world-storage evidence without a linked Agent/FModel/UE4SS source.

Status: first slice implemented. The Assets page now has a Character Editor Agent Evidence panel backed by `/api/character-editor/evidence`; it detects latest local `Agent edit` `report`, `health`, `fleet`, `worlds`, and `diff` exports, shows only distilled CSV/TXT facts, and marks raw JSON, presets, save UUIDs, account paths, copied saves, and backup inventories as excluded. Gameplay session snapshots now write `character-editor-evidence.json` locally and include sanitized Agent folder/fact references in generated summaries. The Release Gate now warns when save, inventory, fleet, recipe, currency, or world-storage claims lack a linked Character Editor Agent, FModel/source asset, or UE4SS/session-log source.

## Priority 13: Runtime Install Match Verification

- Compare intended `source/`, `stage/`, and installed UE4SS `Scripts/main.lua`, `Scripts/config.txt`, and README files before a gameplay test.
- Show stale installed version warnings when copied runtime files do not match the selected mod's current workbench build.
- Record restart/no-restart reason in generated gameplay session summaries.
- Surface retired unsafe scan shapes and crash-prone config toggles in the dashboard test prep checklist.

Status: fifth slice implemented. The Debug page can check source/stage/installed UE4SS runtime file hashes, show stale or missing installed runtime warnings, and include `runtime-install-match.json` in gameplay session folders. It also has a per-selected-profile gameplay test prep report that records source/stage/installed truth, enabled state, command ladder risk, process/restart advice, log-proof expectations, a combined before-test truth gate verdict, and writes `test-prep.json` into gameplay session folders. Validate Release now reuses the selected mod's runtime profile truth so stale installed files, profile marker drift, pending command/ack state, restart status, current runtime hash mismatches, and latest-linked-session age are visible in the shareability verdict. Remaining work: keep tightening install-match messages as new runtime shapes appear.

## Priority 14: Documentation Polish And Decision Index

- Keep the root README, document index, chat starter guide, release-readiness audit, and implementation backlog in agreement after each standards batch.
- Add a lightweight per-mod decision index that distinguishes active source, lab evidence, generated output, ignored local evidence, and historical research.
- Add historical-note banners when an older research note contains install commands or package references that are no longer current guidance.
- Keep current status docs short enough for future Codex chats to read before touching mod folders.

Status: second slice implemented. The durable read path now includes `_analysis/windrose-mod-decision-index.md`, root/project docs point future chats at it, and the Mods page exposes a Decision Index / Retired Knowledge view. The first historical-note banners were added to the AlphaGoatProject pak-target note and the Whale cooked-pak experiment review so old install/package evidence stays useful without looking current. Remaining work: continue reducing duplicate prose and add banners when future retired routes are discovered.

## Priority 15: Community Research Integration

- Surface trusted-source status for imported mods: Nexus, CurseForge, manually reviewed, or untrusted.
- Add entry-behavior metadata for item/decor/recipe/build-menu/UI mods: replacement, hidden-entry reuse, new user-facing entry, original new entry, or unknown.
- Add a package support triage hint for fatal-error reports that asks about DLSS/frame generation/upscaler state before blaming the mod package alone.
- Add candidate target records from Discord research, starting with terraform tool blueprint names:
  - `BP_TerraformTool_Flatten`
  - `BP_TerraformTool_Decrease`
  - `BP_TerraformTool_Increase`
- Link `_analysis/windrose-discord-modding-research-2026-05-18.md` from relevant Workbench screens or generated prompts where community context is useful.

Status: second slice implemented. The dashboard now exposes a Mods page Community Research view backed by `/api/community-research`, showing per-mod source trust, entry behavior, Discord target leads, and fatal-error support triage. Release Gate now includes a "Community source and entry behavior" category, validates `sourceTrust` and `entryBehavior`, warns on untrusted/raw Discord source routes, and adds DLSS/frame-generation/upscaler triage language to release notes drafts. `_analysis/windrose-community-research-index.md` records the source-trust vocabulary, entry-behavior vocabulary, Terraform candidate names, and support-triage boundary. The Manifest Backfill helper can safely apply `sourceTrust.status=workbench-authored` for local Workbench-authored mods and `entryBehavior.kind=not-applicable` when no entry-like surface is detected; imported/community source trust and entry-like behavior remain review-first drafts. Remaining work: deeper imported-archive inspection for third-party packages.

## Priority 16: Artist-Guided UI Direction

- Use `_analysis/windrose-workbench-ui-design-consultant-brief-2026-05-20.md` as the starting brief for graphite-led Workbench UI concept work.
- Record invited artist, consultant, playtester, and collaborator feedback as `project-contributor-input` with role, date, scope, and permission notes.
- Translate sketches and critique into UI requirements, layout decisions, labels, accessibility/readability notes, and implementation tasks instead of committing raw private artwork by default.
- Preserve the Workbench's core functional categories in the design: Mod Shelf, Build And Package Bench, Install And Rollback, Live Test Console, Logs And Crash Notes, Discovery Tools, Release Readiness, and Documentation / Truth Notes.
- Use the first artist-guided concept from `_analysis/windrose-workbench-ui-artist-input-2026-05-21.md` as the starting visual direction: mods as books, selected next tests as charms, a workbench/table management surface, and period-appropriate goggles/eyeglasses as the hideable direct-navigation affordance.
- Add a charm catalog and per-mod quest charm selection so each mod can choose a theme/status charm from original Workbench art, artist variants, placeholders, or permission-cleared game-inspired references. Keep text labels and source/permission metadata with every charm.
- Let critical safety warnings alter the goggles/eyeglasses affordance into an attention state. Drive it from Release Gate, Before Test, local-only sweep, stale install, pending command/ack, crash-prone scan, and save/server-risk blockers; include text, tooltip, keyboard access, and reduced-motion fallback.

Status: Workshop Curation v2 plus first IA slices implemented. The dashboard now opens on a Workshop tab with a curated one-book-per-current-mod shelf, hides source/archive/generated-package duplicates and retired/historical mod sources behind the goggles dashboard, uses a simplified open-book summary instead of high-detail path/command fields, renders plain-language voyage/release/conflict/install charms, and keeps safety/blocker goggles wired to the existing proof systems. `_analysis/windrose-workbench-information-architecture-review-2026-05-22.md` now inventories every tab from daily decisions down to expert evidence/tools and records a first per-mod Workbench-function audit. The Mods tab top area now starts with selected source actions, selected-mod status, next-test route, live UE4SS runtime enabled/disabled state, installed pak files, and safe enable/disable/uninstall visibility before advanced release, evidence, research, and maintenance drawers. The Assets tab now starts with Research This Mod, curated suggested terms, dossier counts, top leads, and next-step guidance before raw search/confidence/private-evidence drawers. The raw PNG remains untracked by default. Remaining work: critique with Brian and the design consultant, refine the charm catalog and per-mod art/permission metadata, improve book/opening motion, sharpen the shelf's "testable route" definition once more real gameplay routes are proven, and continue applying the IA pattern to Logs, Debug, Git, and Settings.

## Priority 17: Selected Mod Next Test Instructions

- Add a compact "Next Test" view for the selected mod so the Workbench user can quickly see what to do before launching or resuming a gameplay test.
- Prefer canonical project evidence over local helper pages or cached suggestions:
  - latest current-version `sessions/*/summary.md` with a prepared, pending, or next-action test route
  - manifest-declared test/session instructions when present
  - top `CHANGELOG.md` section for the current version
  - old local helper or localhost tracker suggestions should be ignored, because the Workbench project evidence is now the source of truth
- Show the instruction source, mod version, last evidence date, command list, setup steps, stop conditions, and whether the directions are stale against current source/stage/manifest files.
- Warn when selected project evidence is stale or falls back to older/non-route evidence, such as PTD v0.60 previously showing the older Whale lore display route instead of the drunk/alcohol status scout.
- Keep this as a Workbench visibility feature first; do not make the localhost tracker a durable project source of truth.

Status: first slice implemented. The Mods and Debug pages now show a selected-mod Next Test route from current session summaries, manifest guidance, or changelog evidence; the old `local/mod-change-sync` localhost tracker is explicitly ignored. `Use In Debug` copies the route into session proof fields without sending a command, and the PTD v0.60 route now points at the drunk/alcohol status scout instead of stale Whale lore directions.
