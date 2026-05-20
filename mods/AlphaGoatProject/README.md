# Alpha Goat Project

Windrose goat balance mod research track.

Current workspace version: `0.4.2`
Current workbench build: `v005-first-strength-pak-preflight`

## Purpose

Alpha Goat Project should make goats more plentiful, stronger, and more aggressive. The dedicated-server target is now `pak-iostore` / cooked-data override work, not the v003 UE4SS runtime build.

The v003 runtime pass remains a lab-only prototype and bridge test. It is useful for local experimentation, but it is not known to work on a dedicated server and should not be treated as the release form for this mod.

The current research-tool pass found exact cooked goat assets for the PAK route. The main dossier is:

- `_analysis/WindroseAssetLibrary/requests/20260517-063143-AlphaGoatProject_goat_spawner_pak_targets.md`

The first source-only package proof spec is:

- `mods/AlphaGoatProject/source/cooked-data/first-proof-goatf-health.json`

The dedicated-server candidate route should tune:

- Highland goat population/spawner collections and goat foliage types
- Goat character default attributes and curve-table rows
- Goat AI pawn, agent, and state-tree behavior data
- Goat melee damage parameter data

## Install Target

- Current Workbench-installable package: none
- Local-only historical package: old v003 UE4SS runtime zips may exist under ignored `dist/`
- Current package status: research only; not dedicated-server approved
- Intended release type: `pak-iostore`
- Manifest package flags: `isInstallable=false`, `packageReady=false`
- Dedicated server status: planned, not built, not tested

## Research Targets

Population:

- `/Game/IslandGenerator/FoliageCollection/FC_Spawners/FC_Spawners_Highland_H02`
- `/Game/IslandGenerator/FoliageTypes/FT_Spawners/FT_SP_GoatF`
- `/Game/IslandGenerator/FoliageTypes/FT_Spawners/FT_SP_GoatPatrol`
- Versioned `GenlandiaMulty` variants for `_V0_8_0`, `_V0_9_0`, and `_V0_10_0`

Strength:

- `/Game/Gameplay/Character/Player/Parameters/CT_CharactersAttributes`
- Goat default attribute effects under `GoatF/Parameters`, `GoatM/Parametrs`, and `GoatMega/Parameters`

Aggression and attacks:

- Goat `DA_Mob_*_AIPawnParams`
- Goat `DA_Mob_*_AgentParams` where present
- Goat `DA_Mob_*_StateTreeParams`
- Goat `ST_Mob_*_Aggressive`, `ST_Mob_GoatF_Fear`, and shared alert ability params
- GoatM and GoatMega melee `DA_Mob_*_DamageParams_*`

## Test Flow

1. Build a tiny PAK/IoStore candidate from one cooked-data change family.
2. Start with strength/aggression data before broad spawn distribution changes.
3. Test a private/local world first.
4. Test a dedicated server only after local install validation.
5. Record whether existing goats, newly spawned goats, and respawned goats all use the new data.
6. Keep the v003 runtime package out of dedicated-server proof sessions.

Current evidence gate:

- The next real implementation should be a cooked-data PAK/IoStore candidate, not another UE4SS runtime mutation pass.
- The first proof is narrowed to `GoatF_Health` and `GoatF_MaxHealth` in `CT_CharactersAttributes`: `720.0` -> `1440.0`.
- The 2026-05-20 package preflight is blocked until a reviewed cooked asset edit/repack route exists for `CT_CharactersAttributes`; FModel JSON remains evidence only.
- Keep the v003 UE4SS bridge as lab evidence only unless a future plan deliberately reopens that route.
- Record source cooked paths, local install proof, dedicated-server status, and rollback before calling any AlphaGoat package server-ready.

## Safety

There is no dedicated-server-approved AlphaGoat package yet. The research points to cooked assets that should load under the server's game content pipeline, which is the right direction for server support, but a PAK build still has to be created and tested.

The v003 UE4SS runtime package should be kept as a local lab artifact only. Runtime mutation requires a runtime loader in the running process and is not proven here as a dedicated-server mod format. Its startup apply default is off so it requires an explicit manual action if a future lab plan deliberately reopens it.

## Deprecated v003 Lab Runtime Controls

Only use these controls if a future lab plan deliberately reopens the old UE4SS route. They are not part of the intended dedicated-server PAK/IoStore release.

- `F8`: apply the runtime goat tuning pass.
- `F9`: report loaded goat-like actors and spawner candidates.
- `F10`: hunt loaded goat/animal/herd/spawn/health/damage classes and functions.
- `F11`: write console/bridge status to the log.

Console and desktop dashboard commands use the `agp` prefix:

- Read/status: `agp help`, `agp ping`, `agp cockpit`, `agp goals`, `agp route`, `agp status`, `agp config`, `agp safe`, `agp handoff`
- Evidence labels: `agp session <label>`, `agp mark <label>`
- Lab scans/actions: `agp report`, `agp apply`, `agp apex`, `agp hunt`, `agp loop-on`, `agp loop-off`

Mobile/LAN may use the common read/status commands plus the AlphaGoat `report` extra. Treat `apply`, `apex`, `hunt`, and loop commands as desktop-only lab actions.

## Uninstall

For the old v003 lab package, remove the `AlphaGoatProject` folder from the UE4SS `Mods` folder and remove or disable `AlphaGoatProject : 1` from `mods.txt`.

Future PAK builds must uninstall by removing only the PAK/IoStore files listed in `manifest/mod.json`.
