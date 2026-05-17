# Windrose Mod Workbench Changelog

## 2026-05-17 - polish safety pass

- Added ConsoleEnablerMod as a first-class Workbench utility package for the visible in-game console.
- Migrated active-workspace guidance from OneDrive to `C:\Dev\WindroseModWorkbench` and kept OneDrive as archive/backup storage.
- Made manifest file hash and size mismatches block install previews instead of reporting as warnings.
- Added request body size limits and moved LAN mobile write authentication before body parsing.
- Added a second edit-guard check after Git staging and unstaged the selected files if the guard fails.
- Expanded the edit guard so `include standards` checks tracked `_analysis` guidance files instead of only a small handpicked set.
- Clarified bridge profile IDs versus in-game command prefixes in the README.
- Preserved tracked `dist/.gitkeep` placeholders while keeping generated packages ignored.
