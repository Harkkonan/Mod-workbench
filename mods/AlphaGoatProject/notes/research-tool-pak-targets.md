# Alpha Goat Project Research Tool PAK Targets

Created: 2026-05-17

## Current Status Banner

This is a research and decision note, not an install guide. The current AlphaGoat route is source-only pak/IoStore proof planning; the v003 UE4SS runtime and any generated `dist/` package are deprecated lab evidence. Do not mark AlphaGoat installable or package-ready from this note alone.

## Summary

The v003 runtime bridge is no longer the preferred discovery path for AlphaGoatProject. The Workbench Asset Research Request tool was used against the configured FModel export root:

- `C:\Users\Brian\OneDrive\Documents\New project\FModel\Output\Exports\R5`

That path is a private local evidence source, not an active workspace and not a
tracked source tree. Keep any extracted asset bodies local-only; only reviewed
target paths and conclusions belong in this note.

Research dossier:

- `_analysis/WindroseAssetLibrary/requests/20260517-063143-AlphaGoatProject_goat_spawner_pak_targets.md`
- `_analysis/WindroseAssetLibrary/requests/20260517-063143-AlphaGoatProject_goat_spawner_pak_targets.json`

Conclusion: the dedicated-server path should be a cooked-data `pak-iostore` mod. The current UE4SS Lua package is a lab prototype, not a known dedicated-server-safe release form.

## Dedicated Server Answer

The runtime form is not known to work for this goal on a dedicated server. It needs a runtime loader and reflected mutation inside the running process, and this workspace has no evidence that Windrose dedicated servers load UE4SS Lua gameplay mods consistently or authoritatively.

The PAK-style route is the better target because the server should load cooked game data such as character attributes, AI parameters, and island spawner definitions through the normal content pipeline. This still requires a build and dedicated-server test before calling it supported.

## Population Targets

Primary Highland spawner collection:

- `/Game/IslandGenerator/FoliageCollection/FC_Spawners/FC_Spawners_Highland_H02`
- Contains:
  - `/Game/IslandGenerator/FoliageTypes/FT_Spawners/FT_SP_WolfPatrol`
  - `/Game/IslandGenerator/FoliageTypes/FT_Spawners/FT_SP_GoatF`
  - `/Game/IslandGenerator/FoliageTypes/FT_Spawners/FT_SP_GoatPatrol`
- Tag: `TG.Highland.H2Grass`

Primary goat spawner foliage types:

- `/Game/IslandGenerator/FoliageTypes/FT_Spawners/FT_SP_GoatF`
  - Type: `R5FoliageType`
  - `Shadow.Min/Max`: `11000/11000`
  - `CollisionRadius`: `1500`
  - `Distance.Min`: `1000`
  - `FlatnessInnerRadius`: `2500`
  - `FlatnessOuterRadius`: `5000`
  - `ExtrusionRadius`: `5000`
- `/Game/IslandGenerator/FoliageTypes/FT_Spawners/FT_SP_GoatPatrol`
  - Type: `R5FoliageType`
  - `Shadow.Min/Max`: `9200/9200`
  - `CollisionRadius`: `1500`
  - `Distance.Min`: `1000`
  - `FlatnessInnerRadius`: `2500`
  - `FlatnessOuterRadius`: `5000`
  - `ExtrusionRadius`: `5000`

Versioned population targets:

- `/Game/IslandGenerator/Versions/GenlandiaMulty/_V0_8_0/FC_Spawners_Highland_H02_V0_8_0`
- `/Game/IslandGenerator/Versions/GenlandiaMulty/_V0_9_0/FC_Spawners_Highland_H02_V0_9_0`
- `/Game/IslandGenerator/Versions/GenlandiaMulty/_V0_10_0/FC_Spawners_Highland_H02_V0_10_0`
- `/Game/IslandGenerator/Versions/GenlandiaMulty/_V0_8_0/FT_SP_GoatF_V0_8_0`
- `/Game/IslandGenerator/Versions/GenlandiaMulty/_V0_9_0/FT_SP_GoatF_V0_9_0`
- `/Game/IslandGenerator/Versions/GenlandiaMulty/_V0_10_0/FT_SP_GoatF_V0_10_0`
- `/Game/IslandGenerator/Versions/GenlandiaMulty/_V0_8_0/FT_SP_GoatPatrol_V0_8_0`
- `/Game/IslandGenerator/Versions/GenlandiaMulty/_V0_9_0/FT_SP_GoatPatrol_V0_9_0`
- `/Game/IslandGenerator/Versions/GenlandiaMulty/_V0_10_0/FT_SP_GoatPatrol_V0_10_0`

Observed version difference:

- `_V0_8_0/FT_SP_GoatF`: `Shadow` is `6000-10000`
- `_V0_8_0/FT_SP_GoatPatrol`: `Shadow` is `7500-8500`
- `_V0_9_0` and `_V0_10_0` match current fixed values: GoatF `11000`, GoatPatrol `9200`

Likely population levers:

- Lower goat foliage spacing/shadow constraints if `Shadow` controls placement spacing.
- Add or duplicate goat foliage entries in spawner collections only after proving collection selection behavior.
- Add goat foliage types to more biome spawner collections only if the design wants goats outside Highland H02 areas.

## Strength Targets

Character curve table:

- `/Game/Gameplay/Character/Player/Parameters/CT_CharactersAttributes`

Relevant current rows:

- `GoatF_Health`: `720`
- `GoatF_MaxHealth`: `720`
- `GoatF_Armor`: `0`
- `GoatF_MaxPosture`: `40`
- `GoatF_DefencePwr`: `200`
- `GoatF_AttackPwr`: `200`
- `GoatM_Health`: `1520`
- `GoatM_MaxHealth`: `1520`
- `GoatM_Armor`: `0`
- `GoatM_MaxPosture`: `60`
- `GoatM_DefencePwr`: `200`
- `GoatM_AttackPwr`: `200`
- `GoatBig_Health`: `2560`
- `GoatBig_MaxHealth`: `2560`
- `GoatBig_Armor`: `20`
- `GoatBig_MaxPosture`: `80`
- `GoatBig_DefencePwr`: `240`
- `GoatBig_AttackPwr`: `240`

Default attribute effects reference those rows:

- `/Game/Gameplay/Character/AI/Mob/Goat/GoatF/Parameters/GE_Mob_GoatF_DefaultAttributes`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatM/Parametrs/GE_Mob_GoatM_DefaultAttributes`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatMega/Parameters/GE_Mob_GoatMega_DefaultAttributes`

Ability-system params attach the default attributes:

- `/Game/Gameplay/Character/AI/Mob/Goat/GoatF/Parameters/DA_Mob_GoatF_AbilitySystemParams`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatM/Parametrs/DA_Mob_GoatM_AbilitySystemParams`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatMega/Parameters/DA_Mob_GoatMega_AbilitySystemParams`

Preferred first strength lever: tune the goat rows in `CT_CharactersAttributes`, then test whether existing, newly spawned, and respawned goats all inherit the changes.

## Aggression Targets

AIPawn params:

- `/Game/Gameplay/Character/AI/Mob/Goat/GoatF/Behavior/DA_Mob_GoatF_AIPawnParams`
  - `WanderSpeed`: `90`
  - `AggressionRadius`: `1200`
  - `AggressionSpeed`: `1000`
  - `ChasingRadius`: `550`
  - `SpawnZoneRadius`: `1000`
  - `AttackDetection.ConeLengthForAttackDetection`: `500`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatM/Behavior/Default/DA_Mob_GoatM_AIPawnParams`
  - `WanderSpeed`: `90`
  - `AggressionRadius`: `1200`
  - `AggressionSpeed`: `1000`
  - `ChasingRadius`: `467.5`
  - `SpawnZoneRadius`: `1000`
  - `AttackDetection.ConeLengthForAttackDetection`: `500`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatMega/Behavior/Default/DA_Mob_GoatMega_AIPawnParams`
  - `WanderSpeed`: `90`
  - `AggressionRadius`: `1200`
  - `AggressionSpeed`: `1000`
  - `ChasingRadius`: `550`
  - `SpawnZoneRadius`: `1000`
  - `AttackDetection.ConeLengthForAttackDetection`: `500`

Agent params:

- `/Game/Gameplay/Character/AI/Mob/Goat/GoatF/Behavior/DA_Mob_GoatF_AgentParams`
  - General distance category: `1300`
  - Aggressive distance category: `800`
  - Sight cone half angle: `42`
  - Minimum aggressive target time: `7`
  - Maximum alert time: `5`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatMega/Behavior/Default/DA_Mob_GoatMega_AgentParams`
  - General distance category: `1500`
  - Aggressive distance category: `900`
  - Sight cone half angle: `42`
  - Sight distance: `2200`
  - Minimum aggressive target time: `7`
  - Maximum alert time: `5`

State-tree params:

- `/Game/Gameplay/Character/AI/Mob/Goat/GoatF/Behavior/DA_Mob_GoatF_StateTreeParams`
  - `GAS.AIFsm.State.Calm` maps to `ST_Mob_GoatF_Calm`
  - `GAS.AIFsm.State.Aggressive` maps to `ST_Mob_GoatF_Fear`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatM/Behavior/Default/DA_Mob_GoatM_StateTreeParams`
  - `GAS.AIFsm.State.Calm` maps to `ST_Mob_GoatM_Calm`
  - `GAS.AIFsm.State.Aggressive` maps to `ST_Mob_GoatM_Aggressive`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatMega/Behavior/Default/DA_Mob_GoatMega_StateTreeParams`
  - `GAS.AIFsm.State.Calm` maps to `ST_Mob_GoatMega_Calm`
  - `GAS.AIFsm.State.Aggressive` maps to `ST_Mob_GoatMega_Aggressive`

Important behavior note: female goats currently map the aggressive state to fear behavior. Turning female goats into attackers is likely a behavior/state-tree change, not just a number change.

## Damage Targets

GoatM melee damage parameter assets:

- `/Game/Gameplay/Character/AI/Mob/Goat/GoatM/Melee/DA_Mob_GoatM_DamageParams_L1`
  - `DamageInterval.Min/Max`: `220/220`
  - Damage tag: `GAS.Damage.Mob.GoatBig`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatM/Melee/DA_Mob_GoatM_DamageParams_L2`
  - `DamageInterval.Min/Max`: `220/220`
  - Damage tag: `GAS.Damage.Mob.GoatBig`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatM/Melee/DA_Mob_GoatM_DamageParams_Charge`
  - `DamageInterval.Min/Max`: `275/275`
  - Damage tag: `GAS.Damage.Mob.GoatBig`

GoatMega melee damage parameter assets:

- `/Game/Gameplay/Character/AI/Mob/Goat/GoatMega/Melee/DA_Mob_GoatMega_DamageParams_H1`
  - `DamageInterval.Min/Max`: `285/285`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatMega/Melee/DA_Mob_GoatMega_DamageParams_L1`
  - `DamageInterval.Min/Max`: `285/285`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatMega/Melee/DA_Mob_GoatMega_DamageParams_L2`
  - `DamageInterval.Min/Max`: `285/285`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatMega/Melee/DA_Mob_GoatMega_DamageParams_Charge`
  - `DamageInterval.Min/Max`: `355/355`

Related hit-damage GameplayEffects:

- `/Game/Gameplay/Character/AI/Mob/Goat/GoatM/Melee/GE_Mob_Melee_GoatM_HitDamage`
- `/Game/Gameplay/Character/AI/Mob/Goat/GoatMega/Melee/GE_Mob_Melee_GoatMega_HitDamage`

## Recommended Build Slice

Do not continue by broadening the v003 runtime bridge. The next real mod pass should be a source-only PAK target list plus one tiny cooked-data build attempt.

2026-05-20 first proof preflight:

- Source-only spec added at `mods/AlphaGoatProject/source/cooked-data/first-proof-goatf-health.json`.
- First proof target narrowed to `GoatF_Health` and `GoatF_MaxHealth`: `720.0` -> `1440.0`.
- `GoatM_*`, `GoatBig_*`, and attack rows stay unchanged as controls.
- Package build was blocked before install because FModel JSON is research evidence, not a reviewed cooked asset source for repacking; the active shell also lacked encrypted package access variables and no local `repak.exe` or `retoc.exe` was found under `C:\Dev`.
- No AlphaGoat package should be marked installable from this preflight.

Packaging/toolchain check:

- 2026-05-18 correction: local Windrose executable metadata reports UE 5.6.1, not UE 4.27.
- `UnrealPak.exe` was previously found at `C:\Program Files\Epic Games\UE_5.7\Engine\Binaries\Win64\UnrealPak.exe`, but UE 5.7 is newer than the observed Windrose 5.6.x runtime and must be treated as unverified for release packaging until a package-load test proves compatibility.
- The local `C:\Program Files\Epic Games\UE_4.27` folder existed during follow-up inspection, but it was empty and not a usable UnrealPak install.
- A standalone `IoStoreUtilities.exe` was not found on PATH or under `C:\Program Files\Epic Games`.
- The Workbench settings should track matching or proven UnrealPak/IoStore tool paths rather than hard-coding UE 5.7.
- The Workbench research output is FModel JSON export data. It identifies targets but is not directly repackable as cooked Windrose `.uasset` / `.uexp` / `.ubulk` content.
- No v004 PAK/IoStore build should be marked package-ready until a cooked asset editing/repacking route is proven.

Suggested order:

1. Strength pass: modify only goat rows in `CT_CharactersAttributes`.
2. Aggression pass: increase AIPawn aggression/chase/attack detection ranges and Agent aggressive distance values.
3. Damage pass: increase GoatM and GoatMega melee `DamageInterval` values after strength/aggression is proven.
4. Population pass: tune Highland H02 goat foliage and collection behavior last because world generation and spawn density have the highest save/world risk.

First dedicated-server proof should validate:

- Server starts with the PAK/IoStore files installed.
- Clients can join.
- Goat health/attack/aggression differs without client-side runtime files.
- New spawns or respawns use the modified data.
- Removing the PAK returns future spawns to vanilla behavior without save corruption.
