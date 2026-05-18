# Windrose Mod Workbench First Milestone

Status note:

This document began as a first-milestone target. The active browser dashboard now implements some items and defers others. `WindroseModWorkbench/README.txt` is the current feature source of truth.

Implemented from the early Workbench charter:

- Mods
  - install selected `.pak` and matching `.ucas` / `.utoc`
  - uninstall a selected pak family from `~mods`
  - list installed pak files
  - run a pre-game pak family check
- Logs
  - copy the latest `UE4SS.log` from the configured UE4SS folder into the project
  - overwrite the project log copy on demand so the newest in-game tool output is available for analysis
  - show and search the project log copy
- Runtime Tools
  - install UE4SS runtime mod folders from project sources
  - enable and disable entries in `mods.txt` and `enabled.txt`
  - uninstall runtime mod folders and remove their UE4SS list entries
  - show runtime mod versions for installed and selected packages
  - select a mod folder or `.7z` / `.zip` archive for inspection
  - display package type, version, pak files, and README/install instruction files
  - install inspected UE4SS runtime mods or pak packages
- World Map
  - deferred in the browser dashboard; preserved as a planned feature
- Test Sessions
  - install actions can generate basic install-session evidence
  - full gameplay test-session creation and evidence export are still pending
- Settings
  - persist paths and endpoint in JSON

Deferred:

- full map rendering/object picker
- profile loading for ClayYield and TreasureUiScout
- dedicated server support
