# Whale Cooked-Pak Experiment Review

Date: 2026-05-17

## Current Status Banner

This is historical negative evidence, not current package guidance. The cooked-pak files and generated stage/dist output stay ignored and local-only; the active Whale route is the guarded UE4SS runtime/lore bridge unless a future cooked-data review creates fresh source.

## Decision

Keep the current cooked-pak experiment files ignored as local evidence.

Do not create a tracked lab folder from the current files. Do not force-add the
ignored build script, override spec, generated `stage/R5` tree, or any future
pak output.

Safe source may be extracted later, but only as a new tracked design/spec note
or clean source file made from reviewed conclusions. The current ignored files
must not be promoted directly.

## Current Ignored Files

- `mods/WR_EveryShipIsAWhale_v001/build.ps1`
  - Local-only cooked-pak build helper.
  - Uses `repak`, `WINDROSE_AES_KEY`, and `WINDROSE_GAME_PAK`.
  - Rebuilds local stage/dist output.
  - Sanitized, but still local build tooling and not appropriate as tracked
    mod source yet.

- `mods/WR_EveryShipIsAWhale_v001/source/every-ship-is-a-whale-overrides.json`
  - Local-only spec for the old `basicMultiplier` cooked loot-table attempt.
  - Lists 31 ship boarding loot-table asset paths and a `3x` Piastre multiplier.
  - Useful as evidence for what was tried, but not the active mod source.

- `mods/WR_EveryShipIsAWhale_v001/stage/R5/`
  - Generated/extracted cooked-data staging tree.
  - Contains 31 modified JSON loot-table exports under
    `R5/Plugins/R5BusinessRules/Content/LootTables/Ships/`.
  - Treat as extracted game-owned content / generated build output.
  - Unsafe to track.

## Classification

- `build.ps1`: local-only evidence and local build helper.
- `source/every-ship-is-a-whale-overrides.json`: safe-source candidate later, but current file remains ignored.
- `stage/R5`: generated output and extracted/modified game asset data.
- Overall experiment: historical cooked-pak/loot-table experiment, superseded by the UE4SS runtime path.

## Why It Stays Local

The cooked-pak route changed static boarding loot-table rows, but repeated proof
builds did not prove control over live boarding rewards. The tracked research
already records the important negative evidence:

- Ketch-only `777` proof did not prove control.
- All-boarding-table `777` proof did not prove control.
- Reusable ship Piastre RSS `777` proof did not prove control.
- Live boarding payouts stayed in vanilla-looking ranges.

The active Whale path is still the guarded UE4SS runtime inventory/UI scout. The
cooked-pak files are evidence for a rejected or deferred route, not current
release source.

## Future Safe Extraction Path

If the cooked-data route is revisited later:

1. Keep the current ignored files untouched.
2. Create a new tracked lab design note or source spec from scratch.
3. Include only reviewed metadata: public goal, asset path list, intended row
   changes, expected proof criteria, and rollback plan.
4. Do not include extracted JSON bodies, generated stage trees, pak files, AES
   values, private game paths, or local tool paths.
5. Require a dedicated cooked-data build review before adding any build helper.
6. Require proof that the target cooked files actually affect live boarding
   rewards before making any package-ready claim.

## Current Recommendation

Keep ignored. Document as negative evidence. Revisit only after the runtime
Whale line either proves unsafe or after a separate cooked-data target review
identifies a better boarding reward authority path.
