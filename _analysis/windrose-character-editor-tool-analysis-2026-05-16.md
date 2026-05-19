# Windrose Character Editor (Local Save Tool) - Target Mapping Notes

Date: 2026-05-16
Research chat: `[Research] Currency And Character Editor Targets`

This note documents what we can reliably extract from the Windrose Character Editor tool, and how to use it as a mapping engine for save fields, item paths, inventory structure, and validation constraints.

This is not a mod. It is analysis support for future mods and Workbench practices.

2026-05-18 local workspace update:

- A local copy of Windrose Character Editor now exists at `C:\Dev\WindroseModWorkbench\tools\Windrose Character Editor`.
- The user has used it to edit a character and make backups. Treat those edited-character results and backups as private research evidence only.
- The tool folder, backups, raw saves, exports, account-specific paths, screenshots, and logs must stay out of Git. Promote only distilled conclusions such as item paths, JSON field names, counts, validation behavior, and reload/diff outcomes.

## Research Output Summary

Confirmed facts:

- The Character Editor is a packaged Electron app with a local HTTP server.
- The server listens on `127.0.0.1:9100`.
- It reads/writes Windrose character saves under `%LOCALAPPDATA%\R5\Saved\SaveProfiles`.
- It exposes JSON endpoints that can be used for structured dumps without copying private save data into the workspace.
- A real dump confirms that player and ship inventories use nested `inventory.modules[].slots[]` structures.
- The editor backend validates several dangerous save edits before writing.

Likely leads:

- Any field surfaced in `GET /api/character` is a practical candidate for save-edit target mapping, as long as round-trip behavior is proven.
- Currency stacks can be mapped by changing one slot at a time in the editor UI and diffing before/after JSON dumps.
- Editor validation rules should become Workbench release-gate rules for any future save/inventory tooling.

Unknowns:

- Whether the live game accepts `9999` Piastre/Guinea stacks without clamping or repair.
- Whether listen-host or dedicated-server authority applies stricter inventory validation than the local editor.
- Whether every currency-like value is represented as an inventory item; Piastre and Guinea are confirmed, other currencies are not.
- Whether all writable fields are safe to change. Writable does not mean stable, multiplayer-safe, or release-safe.

Recommended next tests:

- Baseline and +1 diff for one Piastre stack.
- Baseline and +1 diff for one Guinea stack.
- Save-only `9999` Piastre proof on a throwaway character.
- Reload proof after closing and reopening the game.
- Host/listen-host proof only after local save-only proof passes.

## What The Tool Is

- Packaged Electron app with a local HTTP server.
- Server listens on `127.0.0.1:9100`.
- It reads/writes Windrose character saves under the canonical Windows save location, `%LOCALAPPDATA%\R5\Saved\SaveProfiles`.
- It exposes a JSON API used by the UI.

We can query the API locally to obtain structured dumps without directly reading the save files from this workspace.

## Useful API Endpoints

From the extracted `server.js`:

- `GET /api/status`
  - Shows saves the tool detected, including Steam ID, game version, player UUID, and the save directory it will operate on.
- `GET /api/character?savePath=<dir>`
  - Returns `{ savePath, character, ships }`.
  - `character` is the player record.
  - `ships` is the owned ship list with inventories.
- `PUT /api/character?savePath=<dir>`
  - Applies edits.
  - The server validates edits before writing.

Do not use `PUT` as a casual mapping shortcut. Use the UI for single-field edits until the exact write behavior is understood, and only after following the save-safety rules.

## Character Editor Agent Workflow

The `Agent edit` project at:

```text
C:\Users\Brian\OneDrive\Documents\Agent edit
```

wraps the Character Editor API as a read-only evidence collector for normal Workbench research. Treat this as a local support tool, not as a mod and not as a save editor.

Useful read-only commands:

- `status`: find the running Character Editor API and detected saves.
- `collect`: export structured character, inventory, recipe, fact, and ship CSVs plus local raw JSON.
- `report`: create summary CSVs for completion, missing recipes/papers, discoveries, quests, adventure state, fleet, and ship loadouts.
- `health`: check save parse status, lock state, backup counts, game zip backups, and diagnostics.
- `fleet`: summarize owned ships, modules, cargo slots, and slot compatibility candidates.
- `worlds`: inventory world-save storage files. The Character Editor API does not decode world containers yet.
- `diff`: compare two export folders and report inventory, fact, and recipe deltas.
- `preset-export`: write reviewable preset JSON files. This is still an export/review action; it does not apply changes back to the save.
- `search-items` and `catalog-summary`: use the bundled/local catalogs to find item and recipe targets without touching saves.
- `asset-request`: create a local Workbench research dossier from Agent evidence and asset-library searches.

Default Agent evidence rule:

- `status`, `collect`, `report`, `health`, `fleet`, `worlds`, `diff`, `preset-export`, `search-items`, and `catalog-summary` are safe evidence commands when used read-only.
- Raw JSON dumps, presets, save UUIDs, private account paths, backup lists, and copied save folders remain local-only.
- Only distilled conclusions, item paths, JSON field names, counts, and validation outcomes belong in tracked Workbench docs.
- No Character Editor write endpoint, preset apply, inventory injection, item normalization, or save mutation is part of the normal Workbench route without a separate lab plan.

Latest Agent evidence from 2026-05-17:

- The Agent reached the Character Editor API on port `9100`.
- `health` reported three saves parseable with backups present and no held lock in the captured report.
- `report` produced completion, missing recipe paper, discovery, quest, adventure, fleet, and ship-loadout summaries.
- `diff` compared the selected export folders and reported zero inventory, fact, and recipe changes, proving the diff command can confirm no-change baselines.
- `fleet` found three owned ships and exported ship slot/loadout compatibility evidence.
- `worlds` confirmed world storage can be inventoried, but not decoded through the Character Editor API yet.

## Safe Target-Mapping Protocol

Before any write:

- Close Windrose.
- Disable Steam Cloud for Windrose.
- Back up the full `%LOCALAPPDATA%\R5\Saved\SaveProfiles` folder outside the live save tree.
- Prefer a throwaway character/world.
- Keep private dumps under `_analysis/_private/character-editor/` or another ignored local-only location.

Mapping workflow:

1. Start the Character Editor.
2. Call `GET /api/status` and identify the intended save path.
3. Capture a baseline with `GET /api/character?savePath=<dir>`.
4. Change exactly one field in the editor UI.
5. Capture a second dump.
6. Diff the JSON.
7. Record only the conclusion, JSON path, item path, and validation outcome in tracked notes.

Do not commit raw dumps, save folders, editor binaries, logs, screenshots, or generated packages.

## High-Signal Target Surfaces

The character dump captured during this research has this useful top-level shape:

- `character`
  - `progression`
  - `inventory`
  - `characterCustomization`
  - `recipes` / `recipePapers`
  - `discoveries`
  - `quests` / `adventure`
  - `ship` (active/current ship summary)
  - `crew`
  - `wharfCatalog`
  - `_meta`
- `ships[]`
  - `shipParams`
  - `progression`
  - `inventory`
  - `worldLocation`
  - `healthPercent`
  - `_meta`

Practical target schema:

```text
character.inventory.modules[].slots[]
ships[].inventory.modules[].slots[]
```

Inventory slot fields worth mapping:

- `item.itemParams`
- `count`
- any item-level or module-level fields present in the exact slot

This is a modifiable target map at a practical level: anything the editor surfaces as a field is a candidate, but it remains `candidate` confidence until a before/after diff and in-game reload prove it.

## Currency Evidence: Piastre And Guinea

In the captured dump, coins appear as standard inventory items with `item.itemParams` paths and an integer `count` on the slot.

Guinea coin item path:

```text
/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03.DA_DID_Misc_CoinGuinea_T03
```

Piastre coin item path:

```text
/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02
```

This strongly suggests that `9999` stack behavior for these coins is, at minimum, a save/inventory `count` question. It may also be constrained by item stack rules, server authority, or save repair behavior.

Also observed in the dump as recipe/data references, not inventory items:

```text
/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy.DA_RD_Piastre_Buy
/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy.DA_RD_Guinea_Buy
```

Those recipe paths are leads for pak/data override research that changes how currencies are granted or consumed. They are not proof of wallet storage.

## Validation Rules Worth Promoting

From `server.js`, the tool enforces or warns about several safety rules that align with our crash-prevention standards:

- Refuses to save if an edited `itemParams` path is not present in the game's asset manifest.
- Refuses to save if an equipment item, usually `EID`, has `count > 1`.
- Refuses to save if level and total XP are inconsistent, due to known infinite-loading risk at character select.
- Warns about unknown recipe-paper paths.

Workbench consequence:

- Save/inventory tools should refuse writes when asset paths are unknown.
- Equipment stack counts above `1` should be blocked.
- Progression writes should validate XP/level consistency.
- Unknown recipe or item paths should be warnings at minimum, blockers when the write would affect inventory.
- Every write path should preserve unknown fields, bags, modules, slots, item levels, item data, and ship inventory structure.

## Decision Boundaries

Safe for tracked research:

- API endpoint names.
- JSON path shapes.
- asset/item paths.
- validation behavior.
- small derived conclusions.

Local-only:

- raw Character Editor app extracts.
- raw save dumps.
- save folder paths tied to private IDs.
- screenshots or logs with private account/player data.

Not a normal release route:

- silent item grants.
- hidden currency changes.
- direct save mutation without backup proof.
- multiplayer-facing economy edits without host/player consent.
