WR_DrownedBusinessRulesScout
============================

Lab-only read-only UE4SS scout for Drowned Enemy Director.

Purpose
-------

This scout checks whether the hidden /R5BusinessRules Drowned customization and loot-table package paths can be resolved at runtime even when FModel does not show the plugin virtual folders.

It does not mutate objects, spawn actors, replace loot, change AI, or write save/game state. It only tries StaticFindObject and LoadAsset against configured candidate paths, then logs small read-only property probes from any resolved UObject.

Install
-------

Copy this folder into the local UE4SS Mods directory as:

  Mods/WR_DrownedBusinessRulesScout

Do not include it in a public release package.

Use
---

- Press F10 in game to run the report.
- Press F11 to disable further scans for the current session.
- If UE4SS console handlers are available, use:
  - drownedbr help
  - drownedbr status
  - drownedbr report
  - drownedbr disable

Output
------

The file log is written beside Scripts/main.lua as:

  Scripts/WR_DrownedBusinessRulesScout.log

Copy only the interesting resolved/missed lines back into the Workbench notes. Keep full runtime logs local unless they are scrubbed.

