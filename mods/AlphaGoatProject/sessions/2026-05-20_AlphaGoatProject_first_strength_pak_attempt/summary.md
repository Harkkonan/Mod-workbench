# Alpha Goat Project First Strength PAK Attempt

Date: 2026-05-20

## Goal

Attempt the next AlphaGoat gate: one tiny cooked-data strength proof before aggression, damage, or population work.

## Intended Build

- Mod folder: `mods/AlphaGoatProject`
- Intended proof: `AlphaGoatProject_first_proof_goatf_health`
- Intended type: `pak-iostore`
- Target asset: `/Game/Gameplay/Character/Player/Parameters/CT_CharactersAttributes`
- Proposed changed rows:
  - `GoatF_Health`: `720.0` -> `1440.0`
  - `GoatF_MaxHealth`: `720.0` -> `1440.0`
- Control rows: `GoatM_*`, `GoatBig_*`, and attack rows unchanged

## Preflight Evidence

- `local-confirmed`: FModel export at `C:\Dev\Fmodel Exports\Exports\R5\Content\Gameplay\Character\Player\Parameters\CT_CharactersAttributes.json` shows the goat health rows and current values.
- `local-confirmed`: FModel goat default attribute exports link goat default attributes to `CT_CharactersAttributes`.
- `local-confirmed`: installed Windrose package folder contains `.pak`, `.ucas`, and `.utoc` sidecars.
- `local-confirmed`: `R5/Content/Paks/~mods` was empty during this preflight, so no AlphaGoat pak was installed.
- `local-confirmed`: installed UE4SS `Mods/mods.txt` did not include AlphaGoatProject.

## Packaging Result

Blocked before package build.

The workspace has a readable FModel JSON export for the target table, but that export is research evidence, not a reviewed cooked asset source that can be repacked as a Windrose `.uasset` / IoStore override.

Additional local blockers:

- `WINDROSE_AES_KEY` was not set in the active shell.
- `WINDROSE_GAME_PAK` was not set in the active shell.
- `repak.exe` and `retoc.exe` were not found under `C:\Dev` during preflight.
- UE `5.7` `UnrealPak.exe` and `UnrealPak-IoStoreUtilities.dll` exist locally, but project standards still treat UE `5.7` tools as unverified for observed Windrose UE `5.6.1` until a package-load session proves compatibility.
- Direct `UnrealPak -List` succeeded only for the small unencrypted config pak. Listing the large game pak failed because the encryption key was unavailable in the shell.

## Unrelated Runtime Crash Noted

Windrose was not running when this preflight resumed. UE4SS had a fresh crash dump and log from `2026-05-20 00:08:53`.

That crash was not AlphaGoat evidence:

- no AlphaGoat pak was installed in `~mods`
- no AlphaGoat UE4SS runtime folder was enabled
- the last UE4SS and PirateTreasureDelusion log markers were from `ptd helm` / `helmet-identity`, not AlphaGoat

Treat that as a separate PirateTreasureDelusion log-triage item if we continue that mod line.

## Decision

Keep AlphaGoatProject at `lab` / `candidate`.

No installable AlphaGoat package was created. The next real action is to prove the cooked asset edit/repack route for `CT_CharactersAttributes` or its owning package, then rerun this exact GoatF-only health proof as a local package-load test.

## Next Proof Needed

1. Confirm source container provenance for `CT_CharactersAttributes`.
2. Configure a lawful local cooked asset extraction/edit/repack route without storing keys or raw cooked assets in tracked files.
3. Generate a local-only sidecar group for the GoatF health proof.
4. Install into `R5/Content/Paks/~mods`.
5. Start Windrose fresh with unrelated runtime scouts disabled where practical.
6. Prove female goat hit-count or time-to-kill changed.
7. Remove the generated files and confirm rollback.
