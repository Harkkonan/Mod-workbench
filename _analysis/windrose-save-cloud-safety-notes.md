# Windrose Save And Steam Cloud Safety Notes

Created: 2026-05-16
Last updated: 2026-05-23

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
- Read-only Character Editor Agent commands such as `status`, `report`, `health`, `fleet`, `worlds`, `diff`, `preset-export`, `search-items`, and `catalog-summary` are allowed as evidence gathering. They do not remove the need for backups before any later write.
- Agent `health` and `diff` are preferred preflight evidence before a save/inventory lab test because they record parse status, lock state, backups, diagnostics, and whether a proposed before/after export actually changed inventory, facts, or recipes.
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
- Do not commit Agent raw exports, preset JSON, save UUIDs, account paths, backup inventories, or copied save folders. Promote only distilled conclusions and target paths.

## Mod Design Consequence

Prefer safer routes:

- pak/data overrides for recipes, CurveTables, loot tables, and balance changes
- UE4SS read-only scouts for discovering runtime state
- Character Editor Agent read-only reports for player/save/fleet evidence
- UI-only changes for display experiments
- Workbench install/session evidence rather than save edits

Only use save or inventory mutation when the actual mod goal cannot be reached by safer means.

## Sources

- `official-source`, checked 2026-05-23: Windrose FAQ, https://playwindrose.com/faq/ - save recovery, Steam Cloud sync, `SaveProfiles`, `RocksDB`, `RocksDB_v2`, and backup guidance.
- `community-claim`, checked 2026-05-23: Nexus Windrose Character Editor, https://www.nexusmods.com/windrose/mods/251 - Steam Cloud warning, editor safety notes, auto-backups, and inventory/bag preservation lessons.
- `community-claim`, checked 2026-05-23: Nexus/forum/Reddit reports - co-op/loading/corruption reports and recovery patterns; useful as cautionary leads, not proof of one cause.
