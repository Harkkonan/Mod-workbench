# Drowned Enemy Director Changelog

## v0.2.1 - 2026-05-21

- Split the Drowned scout command ownership into two explicit console-only runtime profiles: `drownedbr` for `WR_DrownedBusinessRulesScout` and `drownedrt` for `WR_DrownedRuntimeScout`.
- Marked both scout profiles as intentionally not using the Workbench file-backed dashboard command/ack bridge.
- Added README command/profile notes so reviewers can see the console prefixes, version markers, Mobile/LAN-safe status command boundary, and read-only safety limits.

## v0.2.0 - 2026-05-19

- Added the first cooked-data proof spec for a tiny local-only Naked Drowned health change.
- Added `WR_DrownedRuntimeScout`, a source-only read-only UE4SS scout for capped known Drowned and spawner class checks.
- Recorded the 2026-05-20 Drowned scout report: BusinessRules scout found 19/19 configured targets, while the runtime class scout found 0/10 configured classes.
- Recorded the UE4SS 06474186 discovery result: `.usmap`, Object Dump, and SDK generation are useful; `Dump All Actors` crashed and is unsafe for normal workflow.
- Kept generated cooked-data packages, extracted FModel asset bodies, and installable files out of Git.

## v0.1.0 - 2026-05-19

- Created the source-only Drowned Enemy Director workspace.
- Classified the project as a `hybrid` authoring workflow with future generated `pak-iostore` gameplay packages.
- Recorded the dedicated-server-first public release goal, safe first proof, and quest/spawner exclusions.
- Added initial Drowned visual/composite evidence from prior TradeNetwork research.
- Added `WR_DrownedBusinessRulesScout`, a source-only read-only UE4SS runtime load scout for hidden Drowned BusinessRules customization and loot-table paths.
