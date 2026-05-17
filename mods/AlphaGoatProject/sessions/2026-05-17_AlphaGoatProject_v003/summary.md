# Alpha Goat Project v003 Session

Date: 2026-05-17

## Goal

Add game console/dashboard bridge control and strengthen the goat test workflow with an apex runtime profile.

## Build

- Mod folder: `mods/AlphaGoatProject`
- Workbench build: `v003-dashboard-console-bridge-apex-goats`
- Runtime folder: `AlphaGoatProject`
- Console command: `agp`
- Type: `ue4ss-lua`

## Expected Evidence

- `[AlphaGoatProject] v003-dashboard-console-bridge-apex-goats loaded`
- `console-interface registered command=agp`
- `dashboard-bridge watching`
- `dashboard-bridge command-received` and `dashboard-bridge command-ack` for `agp report`, `agp apply`, `agp apex`, or `agp handoff`
- `goat-candidate` lines after `agp report`
- `field-change` lines after `agp apply` or `agp apex`
- `apex-profile enabled` if the stronger profile is used
- `console-handoff focus=alpha_goat_bridge ...`

## Result

Pending gameplay test.
