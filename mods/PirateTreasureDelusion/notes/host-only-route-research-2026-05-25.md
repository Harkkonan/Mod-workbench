# PTD Host-Only Route Research

Date: 2026-05-25
Evidence labels: `local-confirmed`, `community-claim`, and `unverified` are used per the Windrose evidence rules.

## Purpose

This note starts a PTD host/server-first feasibility track separate from the current UE4SS client-side tooltip-paint scout.

The release-direction question is no longer only "can PTD paint coin tooltips through live widgets?" That has been proven as a lab/scout route. The new question is:

Can PTD make the "money talks after Rum" experience through vanilla game data, preferably from a host/server install, without live UE4SS widget painting?

## Current Answer

- `local-confirmed`: Rum exposes a real visible long-effect/status UI after drinking. PTD v0.70 and v0.75.1 proved the ordinary Rum Bottle inventory item tooltip does not start Rum Delusion, while the active Rum Bottle long-effect/status tooltip does.
- `community-claim`: Current WindrosePlus public config identifies `Food_RumBottle`, `CT_Food_GE_Values`, `Potion_RumBottle_Duration`, and `Potion_RumBottle_MaxHealth` as Rum food-tuning leads.
- `community-claim`: Current WindrosePlus public docs identify `CT_Food_GE_Values` for food buffs and `CT_Consumable_GE_Values` for consumables.
- `local-confirmed`: The local simple FModel export used so far does not expose `CT_Food_GE_Values` or `CT_Consumable_GE_Values` as clean JSON in the searched paths. Full IoStore/package research is needed.
- `local-confirmed`: The latest local asset dossier links the active long-effect/status surface to `WBP_LongEffectEntity`, `ST_LongEffectEntity_Data`, and `WBP_Tooltip_Item`. These are UI/display leads, not proof of server ownership.
- `unverified`: We do not yet know whether Rum/status display text is replicated from host/server data or read from each client's local files.
- `unverified`: We do not yet know the exact asset/table/localization row that owns the visible Rum long-effect/status tooltip text.

## Research Questions

Can Rum create or expose a real replicated food/status effect?

Answer: Rum exposes a real visible long-effect/status UI locally. Replication/host authority is not proven. WindrosePlus makes Rum look like a real food effect candidate, but that is not the same as proving the display text is server-provided to clients.

Can an existing status effect text be changed by pak data?

Answer: unverified. Current public leads expose duration/stat-style tuning rows for Rum, not a confirmed text row. The first package proof must target display text only and avoid duration, health, stat, inventory, or ownership values.

Do clients render tooltip/status text from their own files or from host-provided data?

Answer: unverified. Assume client-local until a two-client proof disproves that assumption. UI/HUD widgets are client-rendered, but the active status/effect state may still be driven by replicated gameplay data.

Can "money talks" happen through existing vanilla UI fields instead of live widget painting?

Answer: candidate yes, but not proven. The safest first target is Rum long-effect/status tooltip text with an obvious marker such as `PTD_HOST_PROOF_RUM_TEXT`. Coin tooltip text remains desirable, but host-only coin tooltip text should be treated as unlikely until proven.

## Candidate Targets

- `Food_RumBottle`
  - Evidence: `community-claim`
  - Source: WindrosePlus current public config.
  - Role: Rum food category lead. Do not edit duration/stat values for the text proof.
- `CT_Food_GE_Values`
  - Evidence: `community-claim`
  - Source: WindrosePlus config reference and Rum config comments.
  - Role: food gameplay-effect tuning lead.
- `CT_Consumable_GE_Values`
  - Evidence: `community-claim`
  - Source: WindrosePlus config reference.
  - Role: consumable gameplay-effect tuning lead.
- `ST_LongEffectEntity_Data`
  - Evidence: `local-confirmed` as a local asset-library lead.
  - Role: long-effect/status UI data struct lead. Text ownership still unverified.
- `WBP_LongEffectEntity`
  - Evidence: `local-confirmed` as a local asset-library lead.
  - Role: active long-effect/status UI surface.
- `WBP_Tooltip_Item`
  - Evidence: `local-confirmed` as a local asset-library lead.
  - Role: tooltip display surface used by both currency and long-effect UI routes.

## Proof Package Spec

Source-only spec: `mods/PirateTreasureDelusion/source/host-only/rum-status-text-proof-v001.json`

Proposed proof package ID: `WR_PTD_RumStatusTextProof_v001`

Proof marker: `PTD_HOST_PROOF_RUM_TEXT`

Allowed target:

- Display text used by the active Rum Bottle long-effect/status tooltip.

Forbidden targets:

- Inventory items, currency stacks, toolbar slots, counts, saves, rewards, map markers, item ownership, status duration, health/stat values, economy data, loot tables, or quest state.

Current blocker:

- No local `retoc.exe` or `repak.exe` was found in the active shell or Workbench tools.
- The simple local FModel export does not expose the Rum food/consumable curve tables cleanly.
- The exact text owner is still unverified.

## Test Route

Static proof:

1. Confirm the exact asset/table/localization row for Rum status text.
2. Confirm package provenance, source container type, sidecar files, and install route.
3. Record the packaging tool, version, command, and source asset path.
4. Keep raw extracted assets local-only.

Solo proof:

1. Install only the tiny display-text proof package.
2. Restart Windrose.
3. Drink Rum.
4. Check Inventory status buffs and the Character Status/effects screen.
5. Expected: active Rum/status tooltip shows `PTD_HOST_PROOF_RUM_TEXT`.
6. Expected: ordinary Rum inventory item tooltip is unchanged unless deliberately targeted.
7. Run Copy + Prepare Analysis and keep a local screenshot of the visible marker.

Safety proof:

1. Confirm no inventory count, coin stack, item ownership, save, reward, map, duration, health/stat, or status ownership behavior changed.
2. Confirm no UE4SS live-widget painting or hotkeys are used for the proof.

Multiplayer proof later:

1. Host installs only the proof package.
2. A second client joins with no PTD/client proof files.
3. Client drinks Rum and checks the active status tooltip.
4. If the client sees `PTD_HOST_PROOF_RUM_TEXT`, the host-only vanilla UI route is viable.
5. If the client does not see it, visible text is client-local and PTD must become hybrid or require client-installed visual files.

## Decision

Use host-only first and solo proof first. Keep the current UE4SS PTD tooltip-paint route as lab evidence and a comparison tool, but do not expand live widget painting while host-only feasibility is being proven.

Do not call PTD host-only viable until the solo package proof and later two-client proof succeed.

## Sources Checked

- `mods/PirateTreasureDelusion/CURRENT-STATE.md`
- `_analysis/windrose-public-modding-research-update-2026-05-20.md`
- `_analysis/WindroseAssetLibrary/requests/20260524-180758-ptd-tooltip-status-research.md` (local-only dossier; do not publish raw output)
- WindrosePlus README: `https://github.com/HumanGenome/WindrosePlus`
- WindrosePlus config reference: `https://github.com/HumanGenome/WindrosePlus/blob/main/docs/config-reference.md`
- WindrosePlus scripting guide: `https://github.com/HumanGenome/WindrosePlus/blob/main/docs/scripting-guide.md`
- WindrosePlus storage hook research: `https://github.com/HumanGenome/WindrosePlus/blob/main/docs/storage-hook-research.md`
- WindrosePlus food config: `https://raw.githubusercontent.com/HumanGenome/WindrosePlus/main/config/windrose_plus.food.default.ini`
