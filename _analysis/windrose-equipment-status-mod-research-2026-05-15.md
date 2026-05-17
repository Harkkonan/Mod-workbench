# Windrose Equipment And Status Mod Research

Date: 2026-05-15

Purpose: collect online references for mods or mod frameworks that affect equipment, gear, stats, buffs, debuffs, or status-effect-adjacent gameplay.

## Sources Checked

- Nexus: Ship Equipment Overhaul  
  https://www.nexusmods.com/windrose/mods/198
- Nexus: Windrose Character Editor  
  https://www.nexusmods.com/windrose/mods/251
- GitHub: Windrose Character Editor releases  
  https://github.com/Chris971991/windrose-character-editor-releases
- Nexus: Fresh Start Enforcer  
  https://www.nexusmods.com/windrose/mods/395
- GitHub: WindrosePlus  
  https://github.com/HumanGenome/WindrosePlus
- GitHub: WindrosePlus config reference  
  https://github.com/humangenome/WindrosePlus/blob/main/docs/config-reference.md
- Nexus: Weapon and Armour Map  
  https://www.nexusmods.com/windrose/mods/142
- Nexus: No-HUD-No-Effects  
  https://www.nexusmods.com/windrose/mods/1
- Reddit search results: no concrete equipment/status-effect mod data found beyond general mod/support discussion.

## Relevant Mods And What They Touch

### Ship Equipment Overhaul

Public behavior:

- Reworks ship equipment.
- Changes cannons: range, reload, classification, stacking behavior.
- Changes hull bracing effects.
- Example effects listed publicly:
  - Rare hull bracing all gets a keelhold-style repair-kit effect.
  - Rare hull bracing upgrades give +30% repair-kit efficiency.
  - Black Prince Hull reduces damage by 50% when hull health is below 33%.
  - Dryad's Vessel increases repair consumable duration by 100%.
  - Jormugandr's Hull gains "Layer of Scales" every 5 seconds, stacks to 10, consumes stacks on damage and reduces incoming damage by 25% for 1 second.

Review value:

- Strong proof that equipment effect data can be changed by cooked asset modding.
- Ship equipment has stack limits, timed stacks, damage resistance, and repair-kit duration fields that look similar to status-effect tuning.
- Permissions are restrictive: personal modification allowed, but redistribution or mod-pack inclusion requires care.

### Windrose Character Editor

Public behavior:

- Save editor for character level, XP, stats, talents, inventory, equipment level, ships, recipes, and discoveries.
- Derived stats panel recalculates health, stamina, defence, critical chance, weapon damage, damage resistance, corruption stats, etc. from PAK-derived math.
- Equipment slots include armor, accessories, ammo, action bar, inventory, ship cannons/hull/boarding crew/sails/consumables/cargo.
- GitHub release repo says source is private; public repo is binary releases and docs.

Review value:

- Confirms useful save structures around equipped gear, equipment level, talents, stats, and ship equipment.
- Changelog notes mention `CT_HeroStatData`, gameplay-effect curves, and stat caps. That points us toward CurveTables for status and derived stat behavior.
- It also warns that edited gear travels with the character to multiplayer servers.

### Fresh Start Enforcer

Public behavior:

- Server-side anti-cheat/ruleset mod.
- On login, snapshots equipment, talents, stats, XP, and total inventory count.
- Disconnects players if equipment/items/stats grow off-server.

Review value:

- Confirms server-side code can read player equipment, talents, stats, XP, and inventory counts.
- Useful for building a future read-only equipment/status scout.
- Also a caution: equipment/status edits can matter to server rules and should be clearly labeled.

### WindrosePlus

Public behavior:

- Server-side mod framework with config-driven tuning and generated PAKs.
- Supports fine-grained settings across player stats, weapons, food, gear, and creatures.
- Local reference clone already exists at `_reference/WindrosePlus`.

Extracted config counts from local GitHub reference:

- `windrose_plus.default.ini`: 122 keys, 9 sections.
- `windrose_plus.weapons.default.ini`: 294 keys, 25 sections.
- `windrose_plus.food.default.ini`: 519 keys, 16 sections.
- `windrose_plus.gear.default.ini`: 110 keys, 18 sections.

WindrosePlus docs identify the important tables:

- `CT_CharactersAttributes`: player/entity base attributes.
- `CT_TalentData`: talent values and stack/timer behavior.
- `CT_OtherGEValues`: swimming, shared bleed/weakness, hearth effects.
- `CT_Weapon_GE_Values`: weapon damage, crit, posture, special effects.
- `CT_Food_GE_Values`: cooked food buffs.
- `CT_Consumable_GE_Values`: consumable buffs.
- `CT_Alchemy_GE_Values`: bandages, elixirs, oils, potions.
- `CT_Armor_GE_Values`: armor sets, set bonuses, some jewelry.
- `CT_JewelryGEValues`: necklaces and rings.

High-value status/equipment fields from WindrosePlus:

- Shared status effects:
  - `Weapon_Shared_Bleed_DPS = 25`
  - `Weapon_Shared_Bleed_Duration = 14`
  - `Weapon_Shared_Bleed_Period = 1.5`
  - `Weapon_Shared_Bleed_TotalDamage_UI = 350`
  - `Weapon_Shared_Weakness_Duration = 14`
  - `Weapon_Shared_Weakness_Value = 0.15`
- Weapon examples:
  - `Blunderbuss_Dragonbreath_FireBlastProcChance = 0.6`
  - `Blunderbuss_Dragonbreath_FireDamageAdd = 0.2`
  - `Greatsword_Parrying_BuffDuration = 14`
  - `Greatsword_Parrying_MeleeDamageModPerStack = 0.1`
  - `Halberd_Executioner_StatusDuration = 60`
  - `Halberd_Executioner_StatusDamageResist = 0.1`
  - `Rapier_Bleeding_BleedTickDamage = 40`
  - `Rapier_Bleeding_StackLimitCount = 5`
  - `Saber_Parrying_BuffDuration = 14`
- Armor/set bonus examples:
  - `Bandit_SetEffect_DmgResist = 0.15`
  - `Bandit_SetEffect_HealModifier = 0.35`
  - `Flibustier_SetEffect_AttackStaminaCons = -0.2`
  - `Flibustier_SetEffect_MeleeDmgBonus = 0.15`
  - `Mercenary_SetEffect_MovementStaminaCons = -0.3`
  - `Mercenary_SetEffect_RangeDamage = 0.15`
  - `Pikeman_SetEffect_ExtraHP = 160`
  - `Vanilla_SetEffect_CritChance = 0.1`
- Necklace/ring examples:
  - `Necklace_Berserk_AddMeleeDmgBonus = 0.1`
  - `Necklace_Berserk_Stacks_UI = 3`
  - `Necklace_KillLifesteal_Cooldown = 20`
  - `Necklace_KillLifesteal_HealHP = 320`
  - `Necklace_StacksForRangeDmgBonus_Stacks_UI = 5`
  - `Ring_CorruptionResist_AddResist = 0.5`
  - `Ring_CritChance_StatValue = 0.05`
  - `Ring_CritDamage_StatValue = 0.1`
  - `Ring_DmgResist_StatValue = 0.08`
  - `Ring_WpnStmnCons_StatValue = -0.15`
- Consumable/alchemy examples:
  - `OilT02_Sharp_Duration = 300`
  - `OilT02_Sharp_ModSlashDamage = 0.15`
  - `OilT03_Fire_DamageAdd = 70`
  - `PillsT01_Painkiller_DmgResist = 0.2`
  - `PillsT01_Rage_DmgDone = 0.4`
  - `PillsT01_Rage_Duration = 60`
  - `PotionT02_Berserk_Duration = 60`
  - `PotionT02_Berserk_MeleeDmgModAdd = 0.5`
  - `SalveT03_CorruptionResist_Resist = 0.65`
  - `SalveT03_RangeDmg_RangeDmgMod = 1`
  - `Elixir_DamageResist_Default_EffectValue = 0.15`
  - `Elixir_GlobalDamage_Default_EffectValue = 0.08`

## Likely Modding Route For Our Project

Best next route for equipment/status effects:

1. Prefer cooked CurveTable/PAK-style changes for static balance:
   - shared bleed/weakness
   - weapon proc values
   - armor set bonuses
   - ring/necklace effects
   - consumable durations and strengths
2. Use UE4SS only for discovery/scouting:
   - read equipped slots
   - identify active gameplay effects/tags/status components
   - verify if a specific item is equipped
3. Avoid direct runtime mutation of live equipment/inventory until a narrow target is proven.

## Local Cooked Experiment Started

Created:

`mods/WR_StatusWeapons_BleedWeaknessPlus_v001`

First target:

`R5/Content/Gameplay/Character/Player/Parameters/CT_OtherGEValues.json`

Rows changed in the staged candidate:

- `Weapon_Shared_Bleed_DPS`: `25` -> `50`
- `Weapon_Shared_Bleed_Duration`: `14` -> `20`
- `Weapon_Shared_Bleed_Period`: kept at `1.5`
- `Weapon_Shared_Bleed_TotalDamage_UI`: `350` -> `1000`
- `Weapon_Shared_Weakness_Duration`: `14` -> `20`
- `Weapon_Shared_Weakness_Value`: `0.15` -> `0.25`

Build result:

- `mods/WR_StatusWeapons_BleedWeaknessPlus_v001/dist/WR_StatusWeapons_BleedWeaknessPlus_v001_P.pak`
- Pak entry: `R5/Content/Gameplay/Character/Player/Parameters/CT_OtherGEValues.json`

Important caveat:

The CurveTable exists in FModel exports, but `repak list` did not find it among the simple JSON entries in `pakchunk0-Windows.pak`. Treat this as a candidate cooked-data override until an in-game test or checker confirms Windrose loads the staged values.

## Open Questions

- Which exact IoStore/pak container owns the CurveTable assets, and what is the most reliable extraction/build path for them?
- Will Windrose accept a staged JSON override for `CT_OtherGEValues`, or does this require a true cooked CurveTable asset?
- Does WindrosePlus generate simple CurveTable JSON we can compare against our FModel exports?
- For an eyepatch-triggered status mod, does equipped head gear expose a stable runtime component/slot path, or should we ship it as a static item/effect data edit?
