# PTD Installer Hygiene

Date: 2026-05-24
Evidence label: local-confirmed for repository layout and local helper behavior.

## Current Status

The blessed install route for PTD is the Workbench Mods page. It installs the
manifest-listed staged UE4SS files and records install evidence.

Local admin installers under this folder are ignored by Git and should not be
packaged or treated as release evidence. The PTD mod root should keep no
versioned admin installer pile. The normal route is the Workbench Mods page,
with one local-only version-neutral fallback only if administrator-rights manual
install is needed.

## Why This Note Exists

The old `Install-PirateTreasureDelusion-v0.51-Admin.ps1` helper was misleading:
it copied from the current staged folder but still printed v0.51 test
instructions. Worse, it only copied `README.txt`, `Scripts/main.lua`, and
`Scripts/config.txt`, while current PTD builds also depend on
`Scripts/Config/CurrencyLoreTooltip/...` theme and settings files.

That could make a fresh manual install look current while missing message/theme
files.

## Local Fix

The local helper has been reduced to one version-neutral local installer:

- `Install-PirateTreasureDelusion-Admin.ps1`
- `Run-Install-PirateTreasureDelusion-Admin.ps1`
- `Run-Install-PirateTreasureDelusion-Admin.cmd`

The version-neutral helper reads `manifest/mod.json`, copies the whole staged
UE4SS mod folder from `stage/ue4ss/PirateTreasureDelusion`, writes
`PirateTreasureDelusion : 1` into the global UE4SS `mods.txt` and `enabled.txt`,
and backs up the previous installed folder outside the live UE4SS Mods folder
under ignored `WindroseModWorkbench/Backups/`.

The helper is local-only. Do not commit it, package it, or use it as proof that
PTD works. Gameplay proof still comes from UE4SS load markers, Workbench install
truth, and tracked session summaries.

The old versioned helpers were deleted from the local PTD folder on 2026-05-24
after their behavior was documented. They did not need a separate archive
because the durable lesson is recorded here and the actual install source is the
current staged UE4SS folder.

## Rule

If a future PTD install route needs to be shared, prefer the Workbench install
flow or a release archive shape validated by the Release Gate. Do not revive
old versioned admin installers as public install instructions.
