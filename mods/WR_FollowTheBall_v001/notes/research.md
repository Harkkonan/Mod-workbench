# Follow the Ball Research Notes

Current status banner: this is living research for the active `WR_FollowTheBall_v001` lab route. As of 2026-05-22, the old standalone `WR_MagneticLootRadius_v001` folder is retired/historical evidence; use the merged `ball magnet-*` lane in Follow the Ball for current pickup-radius tests.

Created: 2026-05-17

## Classification

- Mod type: `ue4ss-lua`
- Reason: the desired behavior is live runtime movement of dropped item actors toward a target. This cannot be proven from a cooked data override alone.
- Release channel: `lab`
- Confidence: `candidate`

## Working Assumptions

- Windrose represents dropped items, pickups, or loot drops as runtime actors that expose location and movement functions to UE4SS.
- The exact class names are not confirmed yet.
- The first safe default is an explicit visual actor target choice. `ball targets` previews Galen/JohnDoe/boar matches, then `F8` or `ball target` must choose one before pulling can be armed.
- As of 2026-05-22, the former `WR_MagneticLootRadius_v001` runtime cockpit is merged into Follow the Ball as the `ball magnet-*` command lane. The standalone Magnetic folder is historical evidence unless a later route explicitly reopens it.
- The merged magnet lane should be tested through Workbench commands after world load. Startup writes and startup reports stay off by default.

## Runtime Targets

- Candidate class names:
  - `BP_DroppedItem_C`
  - `BP_DropItem_C`
  - `BP_ItemDrop_C`
  - `BP_ItemPickup_C`
  - `BP_Pickup_C`
  - `BP_LootPickup_C`
  - `BP_LootDrop_C`
  - `R5DroppedItemActor`
  - `R5ItemDropActor`
  - `R5PickupActor`
  - `R5LootActor`
- Actor fallback remains disabled by default. Enable it only in a quiet test scene if no candidate class appears.
- Merged magnet radius targets:
  - `GA_Loot_AutoPickup_C`
  - `R5Ability_Loot_AutoPickup`
  - class default object for `Default__GA_Loot_AutoPickup_C` if reachable through UE4SS class enumeration
- Merged magnet marker set:
  - `magnet-cockpit ready`
  - `magnet-pass-summary`
  - `magnet-cdo-scan`
  - `magnet-ability-hook`
  - `magnet-test-step`
  - `magnet-test-mark`

## Asset Research - 2026-05-17

Research tool dossiers:

- `_analysis/WindroseAssetLibrary/requests/20260517-063700-FollowTheBall_goat_horn_item_and_visual_targets.md`
- `_analysis/WindroseAssetLibrary/requests/20260517-063758-FollowTheBall_GoatHorn_exact_item_and_pickup_leads.md`
- `_analysis/WindroseAssetLibrary/requests/20260517-063847-FollowTheBall_visual_target_actors_Galen_JohnDoe_boars.md`

Goat horn leads:

- Visual mesh: `/Game/TMP/ResourcesTEMP/Loot/SM_Loot_T02_GoatHorn_01`
- Default resource item data: `/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_GoatHorn_T02`
- Related icons: `/Game/UI/Icons/Items/New/T_ItemIcon_Loot_T02_GoatHorn_01` and `/Game/UI/Icons/Items/New/T_ItemIcon_TradeGoods_GoatHorn_01`
- Related loot tables: `/R5BusinessRules/LootTables/Mobs/Rss/DA_LT_Mob_GoatM_Horn` and `/R5BusinessRules/LootTables/Mobs/Rss/DA_LT_Mob_GoatMega_Horn`

Visual target leads:

- Doctor Galen resolves as `BP_NPC_GalenSkelton_C` at `/Game/Gameplay/Character/AI/NPC/GalenSkelton/BP_NPC_GalenSkelton`.
- Boar resolves as `BP_Mob_Boar_C` at `/Game/Gameplay/Character/AI/Mob/Boar/BP_Mob_Boar`.
- Mega boar resolves as `BP_Mob_Boar_Mega_C` at `/Game/Gameplay/Character/AI/Mob/BoarMega/BP_Mob_Boar_Mega`.
- JohnDoe only resolved to bark/audio assets in this pass; no exported `BP_NPC_JohnDoe` actor was found. The config keeps JohnDoe patterns and guessed actor class names for runtime testing.

Pickup and dropped-item leads:

- Player inventory drop input exists as `IA_Inventory_DropItem`, but the exported data did not reveal the spawned dropped-item actor class.
- `BP_AIShipLootPickup_C` is a ship-loot container with `R5DropItemsComponent`, not proof of player-dropped inventory loot.
- Foliage and water pickups derive from `R5PickupResource` and `R5WaterPickupResource`; these are useful class-hunt terms but are too broad for default movement.
- `LootActor` appears as a collision channel and remains a runtime clue.

## First Test Goal

First prove the merged v002 startup and Workbench route: load a world, confirm `[WR_FollowTheBall] v002-merged-magnet-cockpit-lab loaded`, run `ball magnet-status`, `ball magnet-report`, and `ball magnet-tests`, and verify there was no startup magnet write. Then run one desktop-confirmed write such as `ball magnet-apply` or `ball magnet-next`, record visible pickup behavior, and mark the attempt with `ball magnet-mark <label>`.

After that magnet lane is labeled, stand near Galen or a boar, run `ball targets` to preview matches, press `F8` or run `ball target` to choose the visual target, drop one goat horn near the player, run `ball report`, and identify whether any candidate line points at the dropped goat horn. If a candidate appears, arm the mod briefly and check whether `pull-tick moved=` rises and the item visibly moves toward the chosen target.

## UE4SS Best Practices Safety Update - 2026-05-23

Evidence label: `community-claim`
Source: Brian's downloaded `C:\Users\Brian\Downloads\UE4SS Best Practices.md`, summarized in `_analysis/windrose-ue4ss-best-practices-review-2026-05-23.md`.

The community note reports that Windrose UE4SS can crash when `K2_SetActorLocation` receives `nil` for the `SweepHitResult` out parameter. Follow the Ball previously tried a second `K2_SetActorLocation(target_vector, false, nil, teleport)` fallback after the safer `{}` call. That fallback is now removed from both source and staged Lua.

Current movement rule for this mod:

- Use `K2_SetActorLocation(target_vector, false, {}, teleport)` when available.
- Do not pass `nil` for that out parameter.
- Keep `SetActorLocation` fallbacks guarded and continue updating X, Y, and Z together.
- Do not claim the movement route is proven until a fresh session shows the mod loads and the intended item movement behavior works in game.

## Autotarget Investigation Addendum - 2026-05-22

Evidence label: `project-contributor-input`
Source: Brian asked in the Codex thread to consider autotarget functionality as a way to enhance the investigation path for attracting loot to a target. Intent note: this mod is meant to be fun.
Contributor role and permission: project owner; durable project-direction note allowed. Scope: design intent only, not proof of runtime behavior.

Autotarget should be treated as a future helper around target selection, not as permission to broaden movement or loot mutation. The current explicit-target gate remains first: prove `ball targets`, `ball target`, `target-set`, `ball report`, and one short armed pull before changing code.

Proposed investigation shape:

- Keep `ball targets` as the read-only preview/ranking step so the player can see which Galen/JohnDoe/boar-like targets were found.
- After manual target proof, consider a separate autotarget mode that chooses the highest-ranked safe visual target from the existing allowlist.
- Do not let autotarget arm movement by itself; `F9` or `ball arm` should remain the explicit "start the fun" action.
- Record whether the chosen target makes the loot movement easier to test and more enjoyable, not only whether the log markers succeed.
- Keep actor fallback, broad scans, inventory writes, grants, pickup collection, duplication, and save changes out of the autotarget lane.

## Unknowns

- True dropped item class names.
- Whether item actors accept `K2_SetActorLocation`, `SetActorLocation`, or `K2_AddActorWorldOffset`.
- Whether physics or server authority snaps item positions back.
- Whether this needs listen-host authority to work in multiplayer.
- Whether the native `MagnetRadius` write path is reflected on the live class default object or only on ability instances.
- Whether a changed `MagnetRadius` visibly affects pickup distance in the current Windrose build.
