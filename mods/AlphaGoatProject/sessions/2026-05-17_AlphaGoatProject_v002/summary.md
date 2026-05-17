# Alpha Goat Project v002 Session

Date: 2026-05-17

## Goal

Prepare the second lab build for making goats more plentiful, stronger, and aggressive using public NPC population/respawn design information from Nexus mod 324 without reusing that author's files.

## Build

- Mod folder: `mods/AlphaGoatProject`
- Workbench build: `v002-runtime-goat-population-strength-aggression-pass`
- Runtime folder: `AlphaGoatProject`
- Type: `ue4ss-lua`

## Expected Evidence

- `[AlphaGoatProject] v002-runtime-goat-population-strength-aggression-pass loaded`
- `goat-report begin` / `goat-candidate` lines after pressing `F9`
- `field-change kind=goat-health`, `goat-damage`, `goat-aggressive`, `goat-aggro-range`, `goat-spawn-count`, or `goat-respawn-target`
- `apply-pass end` summary with nonzero `goat_matches`, `spawner_matches`, `components_touched`, `touched_this`, or `fields_this`
- If no matches appear, `goat-class-hunt` lines after pressing `F10`

## Result

Pending gameplay test.
