# Pirate Treasure Delusion Next Step Plan

Date: 2026-05-15

Concept: make Piastre and Guinea appear as full stacks of `9999` only while the player has an intentional trigger, such as wearing a helmet/head item or having a drink/status effect active.

## Current State

The active concept is `mods/PirateTreasureDelusion`, not `mods/WR_StatusWeapons_BleedWeaknessPlus_v001`.

`PirateTreasureDelusion` already has the closest working behavior:

- `F4` finds Piastre/Guinea tooltip text.
- `F4` paints the live tooltip amount to `9999`.
- It does not change real inventory, saves, prices, stack sizes, or item data.
- `F5`, `F6`, and `F7` are read-only scouts for equipment/status trigger discovery.

`WR_StatusWeapons_BleedWeaknessPlus_v001` is useful research, but it is a different mod direction:

- It tests whether cooked CurveTable overrides can change gameplay-effect values.
- It targets bleed/weakness values in `CT_OtherGEValues`.
- It does not currently help the Piastre/Guinea tooltip trigger except as proof that status/effect tables exist.

## Main Confusion

There are really three possible projects mixed together:

1. UI illusion mod:
   - show Piastre/Guinea as `9999`
   - safest and closest to working
   - UE4SS runtime UI text edit

2. Equipment-gated UI illusion:
   - same UI trick, but only enabled when a chosen head item is worn
   - current best next goal
   - needs a stable runtime head-item signal

3. Real cooked gameplay/status mod:
   - add or modify a real helmet/drink/status effect
   - much bigger
   - likely needs cooked asset work, gameplay-effect tables, item data, status definitions, and in-game proof

The next step should be project 2, not project 3.

## What We Know

- The tooltip painter is already narrow and guarded around `WBP_Tooltip_Item`.
- Inventory icon count painting was disabled because it touched unrelated UI and crashed in earlier versions.
- The current `latest-log-handoff.md` shows useful head/equipment paths:
  - `HeadSlot`
  - `HeadItem`
  - `Hat`
  - `Helmet`
  - `Mask`
  - `Item`
  - `ItemDef`
  - `ItemDefinition`
  - `EquippedItem`
  - `EquippableItem`
  - `WBP_PlayerEquipment_Panel_C`
  - `WBP_LongEffectsPanel_C`
- The missing piece is not "can we see equipment objects?"
- The missing piece is "can we turn the chosen worn item into a stable readable name, display name, asset path, row name, or class path?"

## Recommended Investigation

### Step 1: Pick One Trigger Item

Choose exactly one head item for the next test, such as a specific helmet, hat, mask, or eyepatch.

Record:

- visible item name
- whether it is helmet/hat/mask
- where it is equipped
- whether it has any visible status effect after equipping

Do not test multiple head items in the same pass.

### Step 2: Make One Narrow Scout Pass

Use `PirateTreasureDelusion` only.

Test flow:

1. Start Windrose fresh.
2. Open inventory/equipment.
3. Press `F5` with no trigger item equipped.
4. Equip the chosen head item.
5. Press `F5` again.
6. Press `F6` with the equipment panel visible.
7. Hover Piastre or Guinea and press `F4`.
8. Copy log and prepare analysis from Workbench.

Expected useful evidence:

- before/after difference in `HeadItem`, `Helmet`, `Hat`, `Mask`, `ItemDef`, `ItemDefinition`, `EquippedItem`, or `EquippableItem`
- any readable `DisplayName`, `Name`, `SlotName`, `SlotType`, asset path, or object full name
- confirmation that tooltip paint still works after the item is worn

### Step 3: Change The Scout, Not The Pak

If the next log still prints only `<userdata>`, change the Lua scout to recursively unwrap one more level for the most promising properties:

- `HeadItem`
- `Helmet`
- `Hat`
- `Mask`
- `ItemDef`
- `ItemDefinition`
- `EquippedItem`
- `EquippableItem`
- `DisplayName`
- `Name`
- `SlotName`
- `SlotType`

The goal is a tiny report like:

```text
head-trigger candidate property=Helmet display=Pirate Hat object=/Game/... class=...
```

Once that line exists, the mod can gate the `F4` tooltip painter on the trigger.

## What To Pause

Pause `WR_StatusWeapons_BleedWeaknessPlus_v001` for this concept.

It is not wasted work, but it belongs to a different lane:

- weapon/status balance testing
- cooked CurveTable proof
- future real status-effect modding

Do not use it as the next step for Piastre/Guinea full-stack display.

## Next Code Change

Best next code change:

Add a narrow `head trigger candidate` scanner to `mods/PirateTreasureDelusion/source/ue4ss/PirateTreasureDelusion/Scripts/main.lua`.

It should:

- inspect only the focused equipment object and equipment panel candidates already found by F5/F6
- try known name/display/asset-ish fields on the nested head item objects
- print a small, searchable line with the chosen field values
- avoid mutation
- keep tooltip painting unchanged

Do not implement automatic gating yet. First prove the trigger signal.

## Decision Gate

Move to automatic helmet/status gating only after one log proves:

```text
chosen head item equipped -> stable readable runtime signal found
chosen head item removed -> signal disappears or changes
Piastre/Guinea tooltip paint still works while signal is present
```

After that, the next version can become:

```text
v0.20-head-trigger-candidate
v0.21-head-trigger-gated-tooltip
```

