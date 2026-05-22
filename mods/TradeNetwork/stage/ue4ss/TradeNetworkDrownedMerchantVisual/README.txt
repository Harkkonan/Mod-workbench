TradeNetwork Drowned Merchant Visual Module
===========================================

Lab-only UE4SS visual proof for the TradeNetwork Drowned Merchant visual module.
This is a TradeNetwork-owned optional module test harness, not a standalone
public mod identity. The current UE4SS runtime folder remains
TradeNetworkDrownedMerchantVisual only so UE4SS and the Workbench can install,
enable, disable, and test it separately while the final TradeNetwork package
shape is still lab-only.

Current source version: v005-apply-crash-guard.

Scope
-----

This module targets only the live passive buyer actors used by the player-built trader booths:

- Resources booth: BP_AnimatedActor_Buyer_03
- Food booth: BP_AnimatedActor_Buyer_02
- Animals booth: BP_AnimatedActor_Buyer_01

It does not point the booth ChildActorClass at BP_Mob_Drowned_Naked and does not spawn or install the full drowned enemy Blueprint. The drowned mob Blueprint is AI/combat/faction/death/movement/loot-bearing and is used only as FModel evidence for visual donor assets.

What It Changes At Runtime
--------------------------

On F9, the module attempts to change only visual components on the live buyer actors. v005 is crash-guarded after an 08:32 crash on `tn apply-animals`: apply runs mesh-first, leaves composite params disabled by default, and does not call native render refresh/rebuild methods unless config.txt is deliberately changed.

- Mesh/MeshComponent SetSkeletalMesh -> SK_Drowned_Male_01
- Mesh direct property writes -> disabled by default
- Mesh material slot 2 -> disabled by default until mesh-only proves safe
- CompositeMeshComponent params -> disabled by default after the crash
- Composite refresh/rebuild candidates -> disabled by default after the crash
- WeaponMesh_* components -> hidden

By default it preserves the passive animated buyer idle and does not apply ABP_Drowned. ABP_Drowned can be enabled in config.txt only for a controlled test after the mesh proof is stable.

Hotkeys
-------

- F8: write a console-style status block to the log
- F9: apply the drowned visual pass to live booth buyer actors
- F10: report live booth child actor, buyer mesh/composite/animation, weapons, and interaction component state
- F11: restore visual fields changed during the current run
- F7: disable further visual apply passes for the current run
- F12: intentionally unused; reserved for Steam screenshots by Workbench rules

Console And Dashboard Bridge
----------------------------

v005 keeps the `tn` in-game console command and the same file-backed dashboard bridge pattern used by the Whale and Pirate Treasure Delusion mods. The Workbench dashboard profile is `tradenetwork`. The dashboard writes `Scripts/dashboard-command.txt`; the module polls it and writes `Scripts/dashboard-command-ack.txt`.

Bridge behavior:

- Console prefix: `tn`
- Desktop bridge profile: `tradenetwork`
- Command file: `Scripts/dashboard-command.txt`
- Acknowledgement file: `Scripts/dashboard-command-ack.txt`
- Pending behavior: one command file at a time; the Workbench should refuse to overwrite a pending command until it is acknowledged or deliberately cleared.
- Command IDs: Workbench-generated `dashboard-YYYYMMDDHHMMSS-xxxxxx`; in-game command IDs are logged as `tn-HHMMSS-####`.

Mobile/LAN-safe commands are limited to read-only or log-label actions:

- `tn help`, `tn ping`, `tn cockpit`, `tn status`, `tn goals`, `tn goal`, `tn todo`
- `tn route`, `tn plan`, `tn config`, `tn safe`, `tn safety`, `tn assets`
- `tn session <short-test-name>`, `tn mark <label>`, `tn handoff`
- `tn report`, `tn report-resources`, `tn report-food`, `tn report-animals`
- `tn portrait`, alias `tn ui`, while the trade screen is open; read-only scout only

Desktop-only commands can change live visuals or apply-state and should be run only from the PC dashboard or in-game console during a controlled lab test:

- `tn apply`, `tn apply-resources`, `tn apply-food`, `tn apply-animals`, alias `tn f9`
- `tn rebuild`, `tn rebuild-resources`, `tn rebuild-food`, `tn rebuild-animals`; these now log a disabled skip unless `TRY_COMPOSITE_REBUILD=true`
- `tn restore`, alias `tn f11`
- `tn disable`, alias `tn f7`
- `tn enable`
- `tn scan` is a read-only report alias, but keep it desktop-only and prefer target-specific reports.

Dashboard-accepted visual actions are deliberately allowlisted. Use `tn report-resources` and then `tn apply-resources` for the first staged test instead of applying all three booth visuals at once.

Safety Defaults
---------------

- ENABLE_DROWNED_VISUAL_MODULE is true in the lab harness. Set it false to
  keep report/status/handoff/restore available while blocking visual apply
  passes and tn enable until the next restart.
- Startup mutation is off.
- The module is manual hotkey only unless APPLY_ON_STARTUP is changed.
- It does not edit booth Blueprints, craft handlers, inventory data, trade UI, save data, prices, stock, factions, AI, loot, combat, or interaction targets.
- `tn portrait` / `tn ui` is read-only and exists only to identify the separate trade-window portrait path shown while the menu is open.
- Composite params, render refresh, material override, and rebuild methods are off by default because the 08:32 crash occurred immediately after the v004 apply-buyer step and before post-apply reporting.
- Restore only covers objects touched in the current game run.
- File logging writes Scripts/TradeNetworkDrownedMerchantVisual.log when installed under UE4SS.

Install For Lab Test
--------------------

Copy the TradeNetworkDrownedMerchantVisual folder into the UE4SS Mods folder for a controlled local test. Keep TradeNetworkScout separate; it remains read-only discovery tooling. For release, this visual route should be exposed as an optional TradeNetwork module, config toggle, or optional file group, not as a separate public mod page.

Recommended First Run
---------------------

1. Place or load one trader booth.
2. Queue `tn cockpit`, then the matching `tn report-resources`, `tn report-food`, or `tn report-animals`.
3. Confirm the live buyer is BP_AnimatedActor_Buyer_03, BP_AnimatedActor_Buyer_02, or BP_AnimatedActor_Buyer_01 and that the Mesh component is reported.
4. Queue the matching `tn apply-*` command and verify the booth visual changes to a drowned without aggro, combat audio, health bar, loot, pathing, or interaction breakage.
5. If the booth body remains human, do not enable rebuild yet; queue `tn handoff` and use Workbench Logs > Copy + Prepare Analysis so the mesh-step breadcrumbs can be read first.
6. Open the trade UI only after the world booth no longer crashes. Confirm stock/prices are unchanged. If the trade portrait is still human, queue `tn portrait` while that screen is open.
7. Queue `tn restore` and verify the visual restores for the current run.
8. Queue `tn handoff`, then use Workbench Logs > Copy + Prepare Analysis.
