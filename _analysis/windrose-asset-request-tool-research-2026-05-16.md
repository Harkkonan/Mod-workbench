# Windrose Asset Request Tool Research

Created: 2026-05-16

## Question

Can the Workbench provide a tool that gathers the game-file information a mod needs on request?

## Short Answer

Yes. The safe shape is a local research dossier generator, not a game-asset copier. Given a mod idea or research request, the Workbench can gather:

- matching FModel export paths and small snippets from readable JSON/TXT/MD files
- saved Asset search snapshots
- existing asset reference notes
- relevant tracked analysis notes and mod notes
- recent copied UE4SS log lines
- candidate relationship-record seeds with explicit confidence

The output should stay under `_analysis/WindroseAssetLibrary/requests/`, which is local-only and ignored by Git. Durable public notes should copy conclusions, paths, confidence, and next tests rather than extracted asset bodies.

## Confirmed Facts

- The active browser dashboard already searches local FModel exports, previews readable exports, saves searches, and attaches asset references.
- The FModel Asset Library guide defines the relationship-record fields and confidence vocabulary.
- `_analysis/WindroseAssetLibrary/` is intentionally ignored by Git for local game-file research output.
- UE4SS log handoff already provides runtime evidence after in-game tests.

## Implemented Slice

The dashboard now has an Asset tab `Research Request` panel. It accepts a natural-language request, topic, and optional extra terms. The backend creates both Markdown and JSON dossiers under:

```text
_analysis/WindroseAssetLibrary/requests/
```

The generated dossier includes static asset matches, relationship seeds, saved-search links, existing notes, local reference notes, recent log evidence, recommended next tests, and any search errors.

2026-05-17 hardening: the request backend now searches all request terms during one FModel tree walk instead of scanning the whole export root once per term. It also collects per-term matches before applying the global result cap and ranks path/path+content matches above generic content hits, so exact late-tree targets are not crowded out by broad words. Broad content terms such as `package`, `stock`, and `recipe` can still be noisy because Unreal JSON metadata repeats them, so mod dossiers should prefer exact asset-name fragments when possible.

## Likely Leads

- Add promotion controls for relationship confidence: `candidate`, `linked`, `runtime-confirmed`, `mod-proven`.
- Let a dossier attach selected matches directly to a named relationship record.
- Teach manifests to declare `researchTerms` or `targetDomains` so each mod can request its own evidence bundle quickly.
- Add a package/release check that warns when a mod claims a target without linked evidence.

## Unknowns

- Whether future Windrose updates will require a rebuild of all local FModel exports or just targeted re-exports.
- Which asset families need specialized parsers beyond generic JSON/text search.
- Whether Companion captures should be first-class dossier evidence in the browser dashboard.

## Recommended Next Tests

- Run a request for `Piastre, Loot, Reward, Boarding` and confirm it finds useful saved searches, notes, and log evidence.
- Run a request for `HeadSlot, Equipment, WBP_InventorySlot` and confirm it points back to Pirate Treasure Delusion research.
- Preview the top JSON matches and attach only the paths that are actually useful.
- Use Copy + Prepare Analysis after a runtime scout, then rerun the request to check whether log evidence appears in the dossier.
