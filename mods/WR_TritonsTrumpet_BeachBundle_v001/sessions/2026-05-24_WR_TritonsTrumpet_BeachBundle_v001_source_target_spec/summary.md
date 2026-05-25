# Triton's Trumpet Beach Bundle v001 Source Target Spec

Date: 2026-05-24

## Result

Prepared source-only target spec. No installable package was built or tested.

## Evidence Summary

- Local UE4SS Object Dump confirmed the Triton's Trumpet item data path.
- Local UE4SS Object Dump confirmed the pickup loot table path.
- Local UE4SS Object Dump confirmed the beach pickup params path.
- Local UE4SS Object Dump confirmed live beach instances use `R5GOS_GenericActors_Collection_BP_Coast_Jungle_PickupResource_TritonsTrumpet_01_C`, supporting the observation that the shell pickup has special pickup-resource behavior.
- Local UE4SS Object Dump confirmed item data paths for wood, stone, plant fiber, and Triton's Trumpet.
- Local FModel export leads confirmed the visible shell mesh and icon names.

## Not Proved

- No cooked asset was exported into tracked source.
- No package was created.
- No package was installed.
- No in-game pickup test was run.
- No save/reload or uninstall proof exists.

## Next Test

Export and inspect the exact cooked loot table. Confirm `LootTableType` behavior, build a minimal pak/IoStore override, and run a backed-up throwaway-world pickup test for the exact four-item bundle.
