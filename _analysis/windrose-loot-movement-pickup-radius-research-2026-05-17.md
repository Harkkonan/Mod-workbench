# Windrose Loot Movement, Pickup Radius, And Drop Impulse Research

Date: 2026-05-17

Scope: research-only pass on how loot flies toward the player, what appears to define pickup distance, and why dropped or spawned loot seems to pop outward.

## Current Status Banner

This is research evidence, not public package guidance. As of 2026-05-22, the current route is the guarded `WR_FollowTheBall_v001` v002 merged lab runtime test under `ball magnet-*`; the old standalone `WR_MagneticLootRadius_v001` route is historical evidence. Broad actor scans, `StaticFindObject`, recursive dumps, and generated package claims stay retired unless a future lab plan explicitly reopens them.

Addendum: a later third-party mod review found `LootPickupRange_2x_P` overriding `GA_Loot_AutoPickup` / `R5Ability_Loot_AutoPickup` and exposing a hidden native `MagnetRadius` value of `800.0` for the 2x package. See `_analysis/windrose-third-party-radius-harvest-mods-review-2026-05-17.md`.

2026-05-22 Workbench process update: this research now feeds the merged Follow the Ball v002 cockpit. Keep the first live test narrow: run `ball magnet-report` after world load, prove the pickup ability/class-default target, then apply one controlled radius ladder step with a visible pickup-distance marker. Do not re-enable `StaticFindObject`, broad nearby actor field scans, or recursive payload dumps unless a future lab plan explicitly accepts the risk.

## Rules Applied

- Followed `windrose-chat-starter-guide`: this is research only, not implementation.
- Used local FModel exports as private evidence. This note stores distilled paths and property findings only.
- Did not copy game assets, bulk exported JSON, screenshots, save data, generated packages, or log bodies into the repository.

## Confirmed Facts

### Player Auto Pickup

- The player ability system starts `GA_Loot_AutoPickup_C`.
  - Evidence: `Content/Gameplay/Character/Player/Parameters/DA_Hero_AbilitySystemParams.json`
  - Startup ability path: `/Game/Gameplay/Character/Player/GameplayAbilities/Loot/GA_Loot_AutoPickup`
- `GA_Loot_AutoPickup_C` derives from native `R5Ability_Loot_AutoPickup`.
  - Evidence: `Content/Gameplay/Character/Player/GameplayAbilities/Loot/GA_Loot_AutoPickup.json`
  - Exposed defaults:
    - `ProhibitPickupItemLifetimeThreshold`: `0.5`
    - `bHasAllowPickupItemLifetimeThreshold`: `true`
    - `AllowPickupItemLifetimeThreshold`: `3.0`
    - `PickupCueTag`: `GameplayCue.Ability.PickupLoot`
    - `TargetBlockedTags`: `GAS.CharacterFsm.State.Death`
- The exported Blueprint data does not expose an auto-pickup radius, attraction speed, movement curve, or impulse value. Those parts are likely native.
- Local server logs confirm the native activation path for the same ability.
  - Evidence source path surfaced by logs: `Source/R5/Feature/Loot/AbilitySystem/R5Ability_Loot_AutoPickup.cpp:238`
  - Distilled fact only: the runtime calls `UR5Ability_Loot_AutoPickup::ActivateWhenInitialized`.
- `BP_R5Character_C` carries the main runtime pieces that look relevant to pickup and drop behavior.
  - Evidence: `Content/Gameplay/Character/BP_R5Character.json`
  - Components/properties:
    - `AutoPickerItemComponent`: `R5PickupVisualComponent`
    - `ProximityActorComponent`: `R5ProximityActorComponent`
    - `ItemSpawnPoint`: `SceneComponent`
    - `DropItemsComponent`: `R5DropItemsComponent`

### Pickup Interaction Distance

- Normal and water pickup resources use interaction target params with a `400.0` custom interaction distance.
  - Evidence: `Content/Gameplay/Interaction/Params/Resources/DA_InteractionTarget_PickupResource.json`
  - Evidence: `Content/Gameplay/Interaction/Params/Resources/DA_InteractionTarget_WaterPickupResource.json`
  - Options include `DA_InteractOption_CollectPickupResource` and `DA_InteractOption_CollectPickupResource_Ship`.
  - Requirement is `R5Requirement_CanAddPickupResource`.
- Representative pickup actors attach those interaction params through `R5PrimitiveInteractionTargetComponent`.
  - `BP_WaterPickup_S1_Barrel_C`
    - Super: `R5WaterPickupResource`
    - Interaction params: `DA_InteractionTarget_WaterPickupResource`
    - Interaction extent: `50, 50, 60`
  - `BP_Shared_Beach_PickupResource_DriftWood_01_C`
    - Super: `R5PickupResource`
    - Interaction params: `DA_InteractionTarget_PickupResource`
    - Interaction extent: `75, 160, 90`
- The `400.0` value is confirmed as manual interaction/prompt distance. It is not yet confirmed as the automatic pickup magnet radius.

### Drop And Pop-Out Behavior

- `BP_R5Character_C` owns both an `ItemSpawnPoint` and an `R5DropItemsComponent`.
  - This is the strongest static lead for player-dropped inventory items.
  - The exported component data does not expose drop impulse, drop radius, or initial velocity values.
- `R5DropItemsComponent` is common across characters, posthumous containers, storage, chests, craft stations, and other loot-bearing actors.
  - This suggests the component is a general native drop/spawn utility, not only a visual actor marker.
- Ships use a separate `R5ShipDropItemsComponent`.
  - Player ship Blueprints reference `DA_ShipDropCompParams`.
  - `DA_ShipDropCompParams` is `R5ShipDropItemsComponentParams`.
  - Exposed fields:
    - `LootContainerClass`: `/Game/Gameplay/Water/ShipDropContainer/BP_ShipDropContainer.BP_ShipDropContainer_C`
    - `Radius`: `5000.0`
    - `SpawnPointQuery`: `/Game/Gameplay/Water/ShipDropContainer/EnvQuery/EQS_WaterContainerQuery`
    - `LootContainerInventoryParams`: `/R5BusinessRules/Inventory/DA_ShipLootContainerInventoryParams`
  - Interpretation: this `5000.0` is a ship loot-container placement/search radius, not player auto-pickup radius.
- Some gathered/destroyed resource loot has explicit data-driven pop-out settings via `R5SpawnLootSetup_Circle` or `R5SpawnLootSetup_Volume`.
  - `DA_Highlands_PickupResource_Tomato.json`
    - `DestroyLootSpawnSetup`: `R5SpawnLootSetup_Circle`
    - `Radius`: `50`
    - `ImpulseSizeInterval`: `75-125`
    - `ImpulsePitch`: `-1`
  - `BP_Farming_Tomato.json`
    - `R5SpawnLootSetup_Circle`
    - `ImpulseSizeInterval`: `0-25`
    - `ImpulsePitch`: `1`
  - `DA_Mineral_Soil_T02_Params.json`
    - `R5SpawnLootSetup_Volume`
    - Example `Extent`: `70, 70, 45`
    - `ImpulseSizeInterval`: `225-275`
    - `ImpulsePitch`: `30`
- Some static pickup params have no `DestroyLootSpawnSetup`.
  - Example: `DA_Shared_Beach_PickupResource_DriftWood_01.json`
  - It only links title, loot table, and pickup destroy effect.

## Likely Model

- The item-flying effect is probably split between native pickup logic and a player-side visual component.
  - `R5Ability_Loot_AutoPickup` likely decides which nearby pickup/loot actors can be collected.
  - `R5PickupVisualComponent` likely handles the visible object/effect flying toward the player.
  - `GameplayCue.Ability.PickupLoot` then drives notification/UI work through the pickup cue path.
- The visible flying item may be a cosmetic visual, not necessarily the original world actor physically moving all the way to the player. Runtime capture is needed to prove that either way.
- Player inventory drops probably spawn through `R5DropItemsComponent` at or near `ItemSpawnPoint`.
  - Because no exposed impulse settings were found on the character's drop component, player-drop pop-out may be native/default behavior.
- Harvested or destroyed resources have a clearer data-driven pop-out path.
  - `R5SpawnLootSetup_Circle` and `R5SpawnLootSetup_Volume` expose radius/extent plus impulse size and pitch.
  - These values look like the source of many "loot pops out" arcs for gathered resources.

## Unknowns

- Exact numeric auto-pickup radius.
- Whether the `400.0` interaction distance is related to auto pickup or only prompt/manual pickup.
- Attraction speed, interpolation curve, and end target for the fly-to-player visual.
- The exact actor class created when the player manually drops an inventory item.
- Whether player-dropped inventory items use `R5SpawnLootSetup_*` data, native `R5DropItemsComponent` defaults, or item-specific metadata.
- Whether the fly-to-player effect moves a real actor, a temporary mesh, a Niagara/VFX element, or an `R5PickupVisualComponent` child object.

## Recommended Next Tests

1. Use a read-only UE4SS reflection scout to dump property names and values for:
   - `R5Ability_Loot_AutoPickup`
   - `R5PickupVisualComponent`
   - `R5DropItemsComponent`
   - `R5ProximityActorComponent`
   - any newly spawned dropped-item or pickup-looking actor near the player
2. Drop a known item such as Goat Horn, then sample nearby actors at `0.0s`, `0.25s`, `1.0s`, and `3.0s`.
   - Capture class name, path/name, location, owner, components, collision profile, and velocity if exposed.
   - Do not mutate inventory or actor properties during this scout.
3. Measure pickup thresholds in game:
   - Place or approach a pickup resource at known distances such as `100`, `200`, `400`, `600`, and `800` unreal units.
   - Record when prompt appears, when auto pickup triggers, and whether the item visibly flies.
4. Destroy a resource with known `R5SpawnLootSetup_*` values, such as tomato or a dig node.
   - Compare observed pop-out distance/arc with the exposed radius/extent and impulse values.
5. If the reflection scout exposes candidate radius or speed fields, rerun with logging only before any tuning experiment.

## UE4SS Logger Lessons To Carry Forward

- Direct hook and report markers are the safest runtime evidence path for this target.
- `R5PickupVisualComponent:MulticastSpawnVisualItems` is useful as pickup visual timing evidence, but it does not prove inventory yield or pickup radius by itself.
- The auto-pickup target is `MagnetRadius` on `GA_Loot_AutoPickup` / `R5Ability_Loot_AutoPickup`; `CustomInteractDistance=400` remains prompt/manual interaction reach unless a separate test proves otherwise.
- Runtime validation should record `magnet-pass-summary`, readable/changed/already counts, class-default matches, and visible distance observations separated with `ball magnet-mark`.
- Keep raw UE4SS logs and crash dumps local-only; promote only distilled markers, counts, target paths, and conclusions.

## Modding Implications

- A pickup-radius mod should not assume the `400.0` interaction distance is the magnet radius.
- A fly-to-player visual mod should start with `R5PickupVisualComponent` and `GameplayCue.Ability.PickupLoot`, then confirm with runtime evidence.
- A dropped-item movement mod should start with `BP_R5Character_C:DropItemsComponent` and `ItemSpawnPoint`, then identify the spawned actor class from runtime.
- A harvested-resource pop-out mod has the clearest data target: `R5SpawnLootSetup_Circle` and `R5SpawnLootSetup_Volume` instances referenced from pickup/resource params.
- Existing `WR_FollowTheBall_v001` is now the merged lab scaffold for both visual-target pulls and `MagnetRadius` tests, but its target-class list is still candidate-only and is not proof of the real dropped inventory actor class.
