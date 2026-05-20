# TradeNetwork v005 Resources Mesh Baseline

Date: 2026-05-20

Reviewer hat: Log Triage / Release Gatekeeper

## Scope

Controlled lab check for `TradeNetworkDrownedMerchantVisual` v005 on the Resources trader booth buyer. This was not an economy package test and did not install any TradeNetwork cooked-data/pak files.

## Environment

- Mod/tool under test: `TradeNetworkDrownedMerchantVisual`
- Build observed in log: `v005-apply-crash-guard`
- Install target: UE4SS runtime
- Session label in log: `default`
- Live dedicated log inspected: `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\Mods\TradeNetworkDrownedMerchantVisual\Scripts\TradeNetworkDrownedMerchantVisual.log`
- Live UE4SS log inspected: `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\UE4SS.log`
- Raw logs were not copied into the repo.

## Commands And Markers

- `tn cockpit` ran at about 10:41.
- `tn report-resources` found one Resources buyer actor.
- `tn mark before_visual_apply` was recorded; handoff later reported `last_mark=before_visual_apply`.
- `tn apply-resources` ran at about 10:42.
- `tn restore` ran at about 10:43.
- `tn handoff` ran at about 10:44.

## Log-Backed Results

- v005 loaded and registered the `tn` console command.
- Dashboard bridge was watching.
- Resources apply found one `BP_AnimatedActor_Buyer_03_C` buyer actor.
- `mesh-step-begin label=Resources op=SetSkeletalMesh` completed.
- `mesh-step-end label=Resources op=SetSkeletalMesh changed=0` completed.
- No new crash dump appeared after the test. The latest crash dump in the UE4SS folder was from 2026-05-20 00:08, before this 10:41-10:44 run.
- After the mesh setter, the buyer still reported:
  - `mesh.SkeletalMesh=/Game/Character/Skeletal_Meshes/Human/Regular/African/Meshes/SK_African_Male_01`
  - `mesh.SkinnedAsset=/Game/Character/Skeletal_Meshes/Human/Regular/African/Meshes/SK_African_Male_01`
- Composite params stayed disabled after the prior crash guard: `composite-step-skip reason=disabled-after-crash`.
- Handoff reported `last_apply_buyers=1`, `last_apply_changes=6`, `last_restore_objects=4`, and `last_rebuild_methods=0`.

## Player-Observed Results

- Resources booth still worked after the apply.
- The booth still showed no visible drowned body change.
- Player bought Clay after the `before_visual_apply` mark and observed that the purchase consumed Piastre.
- User-provided screenshot showed the Natural Resources merchant UI with `Available orders`, `Order size`, `Price`, `Delivery time`, `Another order in progress`, and a `Current state` panel for en-route cargo.
- User reported that Clay does not arrive instantly. It arrives back in the trader UI after the delivery timer and must be taken from the merchant.
- User reported Clay arrives as boxes. One Clay box opens into 50 Clay, appearing as a 40 stack plus a 10 stack; ordering 10 boxes gives 50 Clay per opened box.

## Interpretation

The v005 mesh-only crash guard passed for the Resources booth: the risky mesh step completed and did not crash. However, the safe `SetSkeletalMesh` route did not change the visible body mesh. The reported post-apply mesh remained the original African male mesh, matching the player's "no visible changes" observation.

The Clay purchase result is useful baseline evidence that the default Clay sale can consume Piastre, but it is not yet a full currency proof. This helper does not log before/after currency stacks, duplicate stack behavior, ship inventory, delivery timer state, delivered box state, opened-box output, or purchase authority.

## Open Questions

- Does direct mesh property writing change the buyer body without crashing?
- Is the visible booth body ultimately controlled by `R5CompositeMeshComponent` params rather than the plain mesh setter?
- Does a future economy baseline show the exact Piastre stack consumed, delivery timer duration, delivered box item/path, opened-box output quantity, duplicate-stack behavior, ship inventory behavior, and authority route?

## Next Step

Keep the economy package blocked. For the visual route, do not treat v005 as a visual success; treat it as a no-crash/no-visual-change proof. The next visual experiment should be a narrowly scoped v006 or config-gated pass that changes only one additional mechanism at a time, starting with the lowest-risk direct mesh property write or a read-only composite/rebuild method scout before enabling composite mutation.

For the economy route, run a dedicated Clay purchase baseline with read-only before/after evidence for character currency stacks, ship inventory, order timer/current-state UI, delivered boxes, opened-box output, and save/reload behavior.
