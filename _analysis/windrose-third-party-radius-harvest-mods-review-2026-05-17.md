# Windrose Third-Party Radius And Harvest Mods Review - 2026-05-17

Research chat: `[Research] loot movement, impulse, pickup radius` follow-up

Scope: review four third-party mods for practical target discovery, conflict risk, and future usefulness. This note stores distilled facts only. Downloaded third-party archives were inspected in a temporary folder and were not copied into the repository.

## Rules Applied

- Followed `windrose-chat-starter-guide`, the ethical modding policy, and the FModel asset-library guide.
- Do not redistribute or repackage third-party mod files without permission.
- Use other authors' packages only to learn public behavior, target paths, and compatibility risks.
- Keep FModel/game-owned findings as private distilled path/property notes, not exported assets.

## Public Sources Checked

- Nexus Mods: `https://www.nexusmods.com/windrose/mods/407`
  - Live page reviewed as **Extended Ship Pickup Radius** by Baradrim, version `1`, uploaded/updated `15 May 2026`.
  - Public description: increases pickup range for floating sea loot.
  - Permissions: no reupload, modification requires permission, asset use requires permission.
- CurseForge: `https://www.curseforge.com/windrose/mods/loot-pickup-range`
  - Live page reviewed as **Loot Pickup Range** by IceBoxStudio.
  - Main file: `LootPickupRange_2x_P.zip`.
  - Public description: increases dropped-item pickup range; page advertises 2x, 3x, 5x, and 10x versions.
- CurseForge: `https://www.curseforge.com/windrose/mods/extended-bonfire-radius`
  - Live page reviewed as **Extended Bonfire Radius** by IceBoxStudio.
  - Main file: `ExtendedBonfireRadius_2x_P.zip`.
  - Public description: expands bonfire range.
- CurseForge: `https://www.curseforge.com/windrose/mods/better-harvest-tools`
  - Live page reviewed as **Better Harvest Tools** by IceBoxStudio.
  - Main file: `BetterHarvestToolsPickaxe_P.zip`.
  - Public description claims axe and pickaxe damage/range increases, with optional axe-only or pickaxe-only installs.

## Download And Inspection Status

Nexus `407` was not downloaded. The public page is visible, but the archive is behind the Nexus manual-download flow and no matching local copy was found in Downloads or the workbench.

CurseForge archives were downloaded to:

`C:\Users\Brian\AppData\Local\Temp\windrose-mod-review-20260517`

They extracted into standard PAK/UCAS/UTOC bundles. The repository contains only this note, not the mod archives.

| Archive | ZIP SHA256 | Main data signal |
| --- | --- | --- |
| `LootPickupRange_2x_P.zip` | `3CB418EBAC9ED19C995EAB08D9436E4C59DFAF38BB082200816B9A8238440061` | Overrides `GA_Loot_AutoPickup` / `R5Ability_Loot_AutoPickup` and exposes `MagnetRadius`. |
| `ExtendedBonfireRadius_2x_P.zip` | `3355900E631541001E6538187B98ABCB987B5E8E70839927F8FEC5CCD3F79B43` | Overrides building-center bonfire/camp influence assets. |
| `BetterHarvestToolsPickaxe_P.zip` | `A385B77EF84928F9D7882E213A4C6FAEAEBC99340894187A66D508BEA8B7141F` | Overrides pickaxe trace and pickaxe damage params. |

## Findings By Mod

### Extended Ship Pickup Radius - Nexus 407

Current usefulness: medium. The public page confirms the problem space is floating sea loot, not normal land loot. Without the package, it is still useful as a pointer toward water pickup actors and ship loot containers.

FModel target candidates:

- `/Game/Gameplay/Water/PickupResources/Actors/BP_WaterPickup_S1_Barrel`
  - `R5PrimitiveInteractionTargetComponent` extent: `50, 50, 60`
- `/Game/Gameplay/Water/PickupResources/Actors/BP_WaterPickup_M2_Goods`
  - extent: `200, 200, 150`
- `/Game/Gameplay/Water/PickupResources/Actors/BP_WaterPickup_XL1_LostBoatBig`
  - extent: `700, 350, 250`
- `/Game/Gameplay/Interaction/Params/Resources/DA_InteractionTarget_WaterPickupResource`
  - `CustomInteractDistance: 400.0`
  - includes both normal collect and ship collect interaction options.
- `/Game/Gameplay/Water/ShipDropContainer/BP_AIShipLootPickup`
  - uses `DA_InteractionTarget_WaterLoot`.
  - `DA_InteractionTarget_WaterLoot` has no exported `CustomInteractDistance`, so distance may be native/default or component-shape driven.

Future usefulness: high if we can download the archive through a logged-in Nexus flow. It would identify whether the author changed the water pickup actor extents, the interaction target params, the ship loot container, or some native/default value not visible in FModel JSON.

Risk: cannot use the package contents or assets without permission. Treat it as target research only.

### Loot Pickup Range - CurseForge

Current usefulness: high. This package resolves the main open question from the earlier pickup-radius pass: auto-pickup radius is not the same thing as the `400.0` interaction distance.

Package strings and raw value scan show:

- Target asset: `/Game/Gameplay/Character/Player/GameplayAbilities/Loot/GA_Loot_AutoPickup`
- Class surface: `R5Ability_Loot_AutoPickup`
- Modified native property: `MagnetRadius`
- Raw float found in the cooked package: `800.0`

Interpretation: the 2x file likely sets auto-pickup `MagnetRadius` to `800.0`, implying vanilla is probably `400.0`. FModel's vanilla JSON for `GA_Loot_AutoPickup` does not export `MagnetRadius`; it only shows lifetime thresholds and the pickup cue tag. The mod package exposes the hidden native property name/value.

Vanilla FModel comparison:

- `GA_Loot_AutoPickup_C`
  - super class: `R5Ability_Loot_AutoPickup`
  - `ProhibitPickupItemLifetimeThreshold: 0.5`
  - `AllowPickupItemLifetimeThreshold: 3.0`
  - `PickupCueTag: GameplayCue.Ability.PickupLoot`
- `DA_InteractionTarget_PickupResource`
  - `CustomInteractDistance: 400.0`
- `DA_InteractionTarget_WaterPickupResource`
  - `CustomInteractDistance: 400.0`

Future usefulness: very high. For our own pickup-radius work, target `GA_Loot_AutoPickup` and test whether `MagnetRadius` can be changed by a PAK override or a UE4SS runtime write. Interaction distance should be treated separately as prompt/manual collection reach.

Conflict risk: any other PAK mod overriding `GA_Loot_AutoPickup` will conflict.

### Extended Bonfire Radius - CurseForge

Current usefulness: high for base/bonfire/camp radius discovery.

Package strings and raw values show:

- Target asset: `/Game/Gameplay/Building/BuildingUtilities/DA_BI_Utilities_BuildingCenterT01`
- Vanilla FModel values:
  - `InfluenceRadius: 5000.0`
  - `InfluenceHeight: 3000.0`
  - `ComfortMagnitudes`: `Comfort.Hearth = 1`
- Cooked package raw values near the building-center utility asset:
  - `10000.0`
  - `6000.0`

Interpretation: the 2x file almost certainly doubles building-center influence radius and height from `5000/3000` to `10000/6000`.

The package also references:

- `/Game/Gameplay/Building/Actors/BP_BuildingBlock_BuildingCenterT01`
- Vanilla `BP_BuildingBlock_BuildingCenterT01` contains:
  - `R5HearthVolumeComponent` using `DA_ComfortLimit_T01`
  - `ScenarioOverlapSphere_GEN_VARIABLE.SphereRadius: 6000.0`
  - `DA_ComfortLimit_T01.AggregatedComfortLimit: 100`

The binary contains `12000.0` values in the building-center region, but without a full cooked-asset decode I would not mark `ScenarioOverlapSphere` as confirmed modified. It is a strong candidate for runtime verification.

Future usefulness: high. This gives a clean model for area-of-effect PAK mods: small data-asset changes can shift a large gameplay radius. It is also useful for conflict detection with building/comfort/base-radius mods.

Conflict risk: any PAK mod overriding `DA_BI_Utilities_BuildingCenterT01` or the building-center Blueprint will conflict.

### Better Harvest Tools - CurseForge

Current usefulness: high for pickaxe mechanics, incomplete for axes.

The downloaded main file is named `BetterHarvestToolsPickaxe_P.zip`, and the inspected package only exposed pickaxe assets. I did not find axe asset paths inside that archive. The public page says axe-only/pickaxe-only variants exist, so the main file we pulled appears to be the pickaxe slice.

Modified pickaxe targets in the package:

- Shared pickaxe traces:
  - `/Game/Gameplay/ItemsLogic/Weapon/Shared/DamageTrace/Pickaxe/DA_MeleeWpn_Hero_Pickaxe_Trace_H1`
  - `/Game/Gameplay/ItemsLogic/Weapon/Shared/DamageTrace/Pickaxe/DA_MeleeWpn_Hero_Pickaxe_Trace_H2`
  - `/Game/Gameplay/ItemsLogic/Weapon/Shared/DamageTrace/Pickaxe/DA_MeleeWpn_Hero_Pickaxe_Trace_L1`
  - `/Game/Gameplay/ItemsLogic/Weapon/Shared/DamageTrace/Pickaxe/DA_MeleeWpn_Hero_Pickaxe_Trace_Prediction`
- Pickaxe tier damage params:
  - `Pickaxe_T00_Stone`, `Pickaxe_T01_Crude`, `Pickaxe_T02_Regular`, `Pickaxe_T03_Reliable`
  - both `DamageParams_H1` and `DamageParams_L1`

Vanilla trace values:

- H1/H2: sphere radius `70`, half-height `100`, `DamageableTargets: 5`
- L1: sphere radii `45, 50, 55`, half-height about `71.72986`, `DamageableTargets: 5`
- Prediction: capsule radius `50`, half-height `100`, `DamageableTargets: 5`

Cooked package values show the range expansion clearly:

- Prediction: `50/100` becomes `300/600`
- H1/H2: `70/100` becomes `420/600`
- L1 radii: `45/50/55` become `270/300/330`

Interpretation: pickaxe trace radius is scaled by about `6x`. The package also appears to scale trace half-height by about `6x` where the baseline integer values are easy to compare.

Vanilla pickaxe damage interval values:

- T00 H1: `410`
- T00 L1: `255`
- T01/T02/T03 H1: `430`
- T01/T02/T03 L1: `270`

Cooked package values show `DamageInterval.Min/Max` set to `420` across the inspected pickaxe damage-param assets.

Future usefulness: high for our own harvest-radius/harvest-speed design. The cleanest knobs are shared trace shape params and per-tier damage params. For axe work, we still need to inspect the optional axe archive or build from vanilla axe paths:

- `/Game/Gameplay/ItemsLogic/Weapon/Shared/DamageTrace/Axe/...`
- `/Game/Gameplay/ItemsLogic/Weapon/Wpn_MainHand/Axe1h_T00_Stone/...`
- `/Game/Gameplay/ItemsLogic/Weapon/Wpn_MainHand/Axe1h_T01_Crude/...`
- `/Game/Gameplay/ItemsLogic/Weapon/Wpn_MainHand/Axe1h_T02_Regular/...`
- `/Game/Gameplay/ItemsLogic/Weapon/Wpn_MainHand/Axe1h_T03_Reliable/...`

Conflict risk: any PAK mod overriding shared pickaxe trace params or pickaxe damage params will conflict. The page itself also warns of conflicts with mods that modify axes/pickaxes.

## Usefulness Ranking

1. `LootPickupRange_2x_P`: most useful for the original pickup-radius research because it exposes `MagnetRadius`.
2. `BetterHarvestToolsPickaxe_P`: most useful pattern for changing effective gather reach and gather strength through trace shapes plus damage params.
3. `ExtendedBonfireRadius_2x_P`: very useful as a clean example of building-center influence radius/height changes.
4. Nexus `Extended Ship Pickup Radius`: useful conceptually now, but needs archive access for exact targets.

## Character Editor And FModel Assessment

FModel was useful and should remain the primary tool for this category. It gave the vanilla values and likely target paths, while raw package string/value scans gave the third-party override hints.

Character Editor is not very useful for these four packages right now. These are PAK/data/interaction/ability changes, not save-owned character fields. It could help later only for runtime validation side effects, such as confirming inventory pickup behavior after a test or checking whether special companion/unlock/save state exists in a different mod category.

Workbench asset tools can help next by turning the target paths above into relationship records:

- `GA_Loot_AutoPickup` -> native `R5Ability_Loot_AutoPickup` -> `MagnetRadius`
- water pickup actors -> interaction target component extent -> ship/floating loot pickup reach
- building-center utility -> influence radius/height -> bonfire/base range
- shared pickaxe traces -> shape radius/half-height -> harvest reach
- pickaxe damage params -> `DamageInterval` -> gather strength/speed proxy

## Next Steps

1. Runtime-check `Default__GA_Loot_AutoPickup_C` for `MagnetRadius` through UE4SS reflection.
2. Install one pickup-radius test at a time and measure auto-pickup trigger distance versus prompt/manual interaction distance.
3. Get Nexus `407` through a logged-in/manual flow if we need exact sea-loot targets.
4. Pull the optional axe file for Better Harvest Tools if we want a complete axe target catalog.
5. For any original mod we build from this research, create our own PAK/UE4SS implementation and credit these pages only as research references, not as source material.
