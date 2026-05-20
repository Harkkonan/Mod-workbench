WR_DrownedRuntimeScout
======================

Lab-only read-only UE4SS scout for Drowned Enemy Director.

Purpose
-------

This scout replaces the unsafe idea of broad actor dumping with narrow runtime checks for known Drowned classes and the known R5BLGameplaySpawner class family.

It does not mutate objects, spawn actors, change AI, replace loot, edit attributes, or write save/game state. It only asks UE4SS for a short capped list of loaded objects by configured class names, then logs class/name summaries. Direct property probes are off by default and limited to a small configured allowlist when enabled.

Install
-------

Copy this folder into the local UE4SS Mods directory as:

  Mods/WR_DrownedRuntimeScout

Do not include it in a public release package.

Use
---

There are no hotkeys, so existing screenshot and console helper keys are not crowded.

If UE4SS console handlers are available, use:

  drownedrt help
  drownedrt status
  drownedrt report
  drownedrt disable
  drownedrt enable

Output
------

The file log is written beside Scripts/main.lua as:

  Scripts/WR_DrownedRuntimeScout.log

Copy only the useful class-scan/object-summary lines back into the Workbench notes. Keep full runtime logs local unless they are scrubbed.

Safety Notes
------------

Do not run UE4SS "Dump All Actors" as the normal spawn-mapping path. It crashed Windrose after the 06474186 UE4SS update on 2026-05-19.

Use Object Dump, Generate .usmap, generated Lua types, and this bounded scout as the stable discovery chain.
