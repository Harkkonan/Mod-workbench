# Full Friendly Fire Research

## Current Status Banner

This note is historical evidence, not current install or test guidance. Brian retired the Full Friendly Fire route on 2026-05-22 before the throwaway-world test was run.

Use this note only to understand what was considered. Do not revive the runtime mutation path unless Brian explicitly asks for a new Friendly Fire review.

## Goal

Turn on full friendly fire so friendly ships, characters, and buildings can take damage.

## Evidence Used

- `UE4SS.log` exposes standard Unreal actor damage fields:
  - `AActor::bCanBeDamaged`
  - `AActor::OnTakeAnyDamage`
  - `AActor::OnTakePointDamage`
  - `AActor::OnTakeRadialDamage`
- Prior project hooks successfully registered:
  - `/Script/R5.R5NoASCDamageableComponent:PlayDamageCue`
  - `/Script/R5.R5MineralNode:PlayFXOnDestruction`
- WindrosePlus reference keeps a useful property vocabulary:
  - `bAllowPVP`
  - `bCanBeDamaged`
  - `DamageMultiplier`
  - `PlayerDamageMultiplier`
  - `BuildingDamageMultiplier`
  - `SiegeDamageMultiplier`
  - `ShipHealth`
  - `ShipMaxHealth`

## Implementation Choice

This is a UE4SS runtime candidate, not a cooked pak, because the current local cooked exports do not show a single reliable friendly-fire data asset or CurveTable row.

The mod applies exposed damage/PVP-style flags to live runtime objects and repeats the pass so newly spawned actors are covered. It also logs normal damage events to show whether hits reach Windrose's damage layer.

## Candidate Limits

If Windrose rejects friendly fire in native code before `ReceiveAnyDamage` or component damage cues fire, this v001 build may not be enough. In that case, the next build should use the v001 logs to find the exact team/faction gate or damage validation function.

## First Test Targets

- Friendly/player crew character.
- Player-owned ship hull or ship component.
- Player-built wall, floor, station, or dockyard object.
- Optional: friendly cannon/ship weapon hitting friendly ship or building.
