# Windrose Save And Steam Cloud Safety Notes

Created: 2026-05-16

Purpose: record current community lessons about Windrose save safety, Steam Cloud sync, inventory editing, and mod testing risk.

## Short Version

For Windrose mod development, keep Steam Cloud disabled unless deliberately testing cloud recovery or sync.

Save editing, direct inventory mutation, item injection, stack-size manipulation, equipped-bag changes, and ship/inventory structure edits are high-risk workflows. They require explicit backups, closed game client, clear lab labeling, and rollback proof.

## Research Summary

Online sources show a consistent pattern:

- Official Windrose support documents Steam Cloud/corrupted-save recovery and tells players to disable Steam Cloud before recovery work, back up the full `SaveProfiles` folder, and choose local files during cloud conflicts after restoration.
- Windrose uses `RocksDB`, `RocksDB_v2`, and backup folders under `%localappdata%\R5\Saved\SaveProfiles`; official guidance warns that `RocksDB_v2` is a runtime folder and should not be touched casually.
- Nexus save/editor tools warn that Steam Cloud can silently revert edited saves on the next launch.
- Nexus character editor changelogs show inventory-structure lessons: unknown or modded bag capacity must be preserved, not normalized to vanilla limits, or large inventory loss can occur.
- Community reports connect corrupted/loading-bounce states with mods, save folders, character folders, cloud restore loops, and post-update migration problems. These reports are useful warnings, even when they do not prove one exact cause.

## Workspace Rules

- Do not make direct save editing part of the normal Windrose Mod Workbench release path.
- Do not build item-duplication, silent item-grant, or hidden inventory mutation tools as normal mods.
- If a lab tool touches saves or inventory, mark it `releaseChannel=lab` and `confidence=candidate` until proven safe.
- Before any save/inventory mutation test:
  - close Windrose
  - disable Steam Cloud for Windrose
  - copy the entire `%localappdata%\R5\Saved\SaveProfiles` folder somewhere outside the live save tree
  - record the backup path in the session summary
  - test on a throwaway character/world when practical
- Never normalize unknown inventory containers, bag sizes, slot counts, ship modules, item levels, or unknown item data to vanilla defaults.
- Preserve unknown fields by default. If a tool cannot round-trip unchanged save data cleanly, it should refuse to write.
- Do not re-enable Steam Cloud after a recovery unless the local save has been verified and the user understands that Steam conflict dialogs must choose local files to avoid restoring bad cloud state.

## Mod Design Consequence

Prefer safer routes:

- pak/data overrides for recipes, CurveTables, loot tables, and balance changes
- UE4SS read-only scouts for discovering runtime state
- UI-only changes for display experiments
- Workbench install/session evidence rather than save edits

Only use save or inventory mutation when the actual mod goal cannot be reached by safer means.

## Sources

- Official Windrose FAQ: save recovery, Steam Cloud sync, `SaveProfiles`, `RocksDB`, `RocksDB_v2`, and backup guidance.
- Nexus Windrose Character Editor: Steam Cloud warning, auto-backups, round-trip self-check, and inventory/bag preservation lessons.
- Nexus forum and Reddit community reports: co-op/loading/corruption reports and recovery patterns.
