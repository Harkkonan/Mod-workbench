WR_TritonsTrumpetLootScout
==========================

Lab-only read-only UE4SS scout for Triton's Trumpet Beach Bundle.

Purpose
-------

This scout checks the loaded runtime shape of the Triton's Trumpet pickup
resource path and its BusinessRules loot table. It is meant to answer the
specific next research questions before building a cooked pak/IoStore override:

- Does the pickup params object resolve at runtime?
- Does the pickup point at the expected LootParams value?
- Does the loot table expose LootTableType and LootData?
- Can UE4SS safely read LootData entry fields such as min, max, Weight,
  LootItem, LootTable, and ItemAttributeModifiers?
- Do the four target item data objects resolve by exact path?

This scout does not mutate objects, spawn actors, grant inventory, edit saves,
or replace loot. It only tries StaticFindObject and targeted LoadAsset calls for
the configured paths, then logs small read-only field probes from resolved
objects.

Install
-------

Copy this folder into the local UE4SS Mods directory as:

  Mods/WR_TritonsTrumpetLootScout

Do not include it in a public release package. This is source-only research.

Use
---

Open the UE4SS console in Windrose and use:

  tritonloot help
  tritonloot status
  tritonloot report
  tritonloot handoff
  tritonloot disable
  tritonloot enable

No hotkeys are registered.

Output
------

The file log is written beside Scripts/main.lua as:

  Scripts/WR_TritonsTrumpetLootScout.log

Useful markers to copy into the Workbench dossier or session summary:

- loaded
- console-interface registered
- target-begin
- target-found
- target-miss
- exact-prop
- exact-array
- exact-array-entry
- field-probe-prop
- console-handoff focus=tritonloot

Keep full runtime logs local unless they are scrubbed. Promote only distilled
paths, field names, counts, and conclusions into tracked notes.
