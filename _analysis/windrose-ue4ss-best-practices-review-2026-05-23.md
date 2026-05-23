# Windrose UE4SS Best Practices Review

Checked: 2026-05-23

Purpose: distill the community UE4SS best-practices note that Brian found in Discord into durable Workbench guidance without copying the full outside document into the repo.

## Source

- Local source file reviewed: `C:\Users\Brian\Downloads\UE4SS Best Practices.md`
- Discord source provided by Brian: https://discord.com/channels/1496403259718504488/1496406219605413888
- Evidence label: `community-claim` for the community doc's Windrose-specific claims unless paired below with local settings, local logs, repo source, or a controlled session.
- Local check date: 2026-05-23

## New Advice With Project Impact

| Claim | Evidence label | Impact |
| --- | --- | --- |
| `K2_SetActorLocation` should receive `{}` for the `SweepHitResult` out parameter; passing `nil` can crash UE4SS Lua in Windrose. | `community-claim`; repo scan found the risky pattern in Follow the Ball | Remove the `nil` fallback from active Follow the Ball source/stage and make this a runtime standard. |
| Prefer `K2_GetActorLocation()` for player and loot actors, then `RootComponent.RelativeLocation` as a guarded fallback. Do not use `GetActorTransform()` on the player. | `community-claim`; matches existing guarded-location style in current mods | Document as the preferred Windrose actor-location helper pattern. |
| Find the player through `BP_R5Character_C`, then `PlayerController:GetPawn()`, then `UEHelpers.GetPlayer`; do not require a successful location call before returning the player object. | `community-claim` | Use this order for future runtime mods that need a player reference. |
| `PlayerController:ClientRestart` is a reliable delayed-start hook. `Pawn:PossessedBy` can fail script load, and canvas HUD `ReceiveDrawHUD` paths do not work for Windrose's UMG/HFSM UI stack. | `community-claim`; broadly consistent with current UI-scout lessons | Use `ClientRestart` plus `ExecuteWithDelay` for load/world-ready starts; mark `PossessedBy`, `ReceiveDrawHUD`, canvas drawing, `PrintString`, and debug draw routes as hazards unless a later session proves otherwise. |
| Recurring work should be chained with `ExecuteWithDelay` after a hook or console command, not started as a persistent top-level module-load loop. | `community-claim`; compatible with Workbench safe-by-default loop rules | Keep repeated runtime work manual, delayed, capped, and logged. |
| F10 is the confirmed Windrose in-game console key; F9 may be overlay/version-dependent. | `community-claim`; current Workbench docs already use F10 for visible console utility | Keep F10 as the primary direct console instruction and preserve F12 for Steam screenshots. |
| Each mod may use a root `enabled.txt` and may not need `mods.txt`. | `community-claim`; local UE4SS logs also show current global `mods.txt` and global `enabled.txt` modes being used | Do not change Workbench enablement yet. Record root `enabled.txt` as a test candidate while preserving locally proven global-list behavior. |
| Windrose pak chunks may only expose Audio/Character content at one point in Early Access. | `community-claim`; local FModel and BusinessRules evidence already found more research leads | Treat as a caution, not a blocker. Pak/IoStore routes still need source-container provenance and package-load proof. |

## Advice That Matches Existing Standards

- Keep UE4SS calls guarded with `pcall` and validate reflected struct fields before using them.
- Use stable `[ModName]` log prefixes and check `UE4SS.log` for load proof.
- Keep startup mutation and startup loops off by default for lab mods.
- Prefer UE4SS Lua for runtime behavior and pak/IoStore routes for cooked data changes, with package provenance recorded before release claims.
- Treat UI/HUD live scans as risky unless they are narrow, capped, and already backed by local session evidence.

## Implementation Decisions

- The raw downloaded best-practices file stays outside Git.
- The Workbench keeps global `mods.txt` / global `enabled.txt` support until a dedicated local test proves per-mod root `enabled.txt` behavior is sufficient for this UE4SS build.
- Active Follow the Ball source and stage should remove the `K2_SetActorLocation(..., nil, ...)` fallback immediately because it is an avoidable crash risk.
- The compatibility matrix, community standard, and release gate should make the new runtime hazards easy for future chats to find from `AGENTS.md` and the doc index.

## Next Proof Needed

- Local UE4SS session that verifies per-mod root `enabled.txt` behavior without relying on global `mods.txt` or global `enabled.txt`.
- Follow the Ball gameplay session after the nil-fallback removal, confirming the mod still loads and the first movement/magnet test route does not hit the removed crash path.
- Future UMG/widget evidence, if screen text becomes a goal, using existing-widget manipulation or a locally proven widget creation route rather than canvas HUD drawing.
