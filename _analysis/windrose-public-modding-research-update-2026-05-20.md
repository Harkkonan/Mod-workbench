# Windrose Public Modding Research Update - 2026-05-20

Purpose: preserve the 2026-05-20 public-source research pass as investigation ideas and workable pathways for future Windrose mod chats.

Source limits:

- Discord live re-read was blocked in this pass because the Codex Chrome extension bridge did not allow claiming the user's open Discord tab. Use `_analysis/windrose-discord-modding-research-2026-05-18.md` as the latest Discord-derived note until the Chrome bridge is restored and a new manual Discord pass is recorded.
- Public GitHub/Nexus/hosting/CurseForge sources below are leads unless locally confirmed. Do not copy third-party mod files, bundled catalogs, icons, saves, or generated package assets into this repo.
- Temporary inspection clone used for this pass: `%TEMP%\windroseplus-research`, not a tracked source.

## Sources Checked

Evidence labels use the Workbench standard labels.

- [WindrosePlus GitHub](https://github.com/HumanGenome/WindrosePlus) - `community-claim`, public source code and docs.
- [WindrosePlus scripting guide](https://github.com/HumanGenome/WindrosePlus/blob/main/docs/scripting-guide.md) - `community-claim`, useful for server-side UE4SS patterns.
- [WindrosePlus storage hook research](https://github.com/HumanGenome/WindrosePlus/blob/main/docs/storage-hook-research.md) - `community-claim`, useful for storage/authority limitations.
- [retoc GitHub](https://github.com/trumank/retoc/) - `official-source` for retoc behavior and CLI route.
- [repak GitHub](https://github.com/trumank/repak/blob/master/README.md) - `official-source` for repak behavior.
- [RE-UE4SS GitHub](https://github.com/UE4SS-RE/RE-UE4SS) and [UE4SS DumpUSMAP docs](https://docs.ue4ss.com/dev/lua-api/global-functions/dumpusmap.html) - `official-source` for UE4SS/dumper behavior.
- [Windrose Vortex Extension on Nexus](https://www.nexusmods.com/site/mods/1752) - `community-claim`, install path and mod-manager packaging behavior.
- [HypeServ Windrose mod install guide](https://hypeserv.com/en/blog/how-to-install-mods-on-a-windrose-server) - `community-claim`, server/client install guidance.
- [CurseForge Windrose install guide](https://blog.curseforge.com/how-to-install-mods-for-windrose-the-easiest-way/) and [CurseForge upload guide](https://blog.curseforge.com/how-to-upload-windrose-mods/) - `community-claim` for current platform support and upload expectations.
- [Steam discussion requesting official modding tools](https://steamcommunity.com/app/3041230/discussions/0/807975542034841537/?l=english) - `community-claim`, indicates official tooling is still a community request, not a shipped baseline.

## Big Findings

WindrosePlus is the most useful public research lead found in this pass. It ships a public catalog snapshot under `server/web/catalog/v1/` with:

- `_summary.json`: generated 2026-05-08, `items_total=840`, `recipeCount=1762`, `vendorCount=22`, `itemsWithUsage=511`.
- `items_full.json`: item IDs, display names, tags, rarity, stack size, descriptions, icons, and drop references.
- `item_usage.json`: crafted-by recipes, station IDs, inputs, outputs, vendor trades, construction requirements, and timing metadata.
- `resource_zones.json` and icon manifests.

Workbench rule: treat this as a public community catalog, not local proof. It is excellent for narrowing terms and building scout targets, but any release claim still needs local FModel, UE4SS, package-load, or gameplay evidence.

## TradeNetwork Cross-Check

The public WindrosePlus catalog strongly supports the path that TradeNetwork was already chasing with FModel and `TradeNetworkScout`.

Current public-catalog observations:

- Trade Outpost has 35 `DA_CID_TradeOutpost_*` container items in `items_full.json`.
- Trade Outpost has 140 `DA_RD_CID_TradeOutpost_*` recipes in `item_usage.json`.
- All 140 sampled Trade Outpost recipes use `durationSeconds=4200`.
- Station split in the catalog:
  - `DA_BI_Employee_Trader_Resources`: 28 recipes.
  - `DA_BI_Employee_Trader_Food`: 68 recipes.
  - `DA_BI_Employee_Trader_Animals`: 44 recipes.
- Clay appears as `DA_CID_TradeOutpost_ClayT01` with tag `ConsData.SeaTrade.TradeOutpost.ClayT01` and description "Open this crate to get 50 Clay".
- Clay recipes include `DA_RD_CID_TradeOutpost_ClayT01_01`, `_02`, `_05`, and `_10`, with Piastre cost/output pairs:
  - 10 Piastre -> 1 Clay crate.
  - 20 Piastre -> 2 Clay crates.
  - 50 Piastre -> 5 Clay crates.
  - 100 Piastre -> 10 Clay crates.
- `DA_DID_Misc_TradeContact_Resources` has a vendor-trade buy route costing 100 Piastre and a construction route for `DA_BI_Employee_Trader_Resources` through `DA_RD_BuildObject_TradeOutpost_Resources`.
- `DA_DID_Misc_TradeContact_Food` and `DA_DID_Misc_TradeContact_Animals` show parallel contract-buy and construction routes.
- Currency exchange leads in the catalog match prior Workbench leads:
  - `DA_RD_Guinea_Buy`: 50 Piastre -> 1 Guinea.
  - `DA_RD_Piastre_Buy`: 1 Guinea -> 20 Piastre.

TradeNetwork consequence:

- The first economy proof should shift from "find whether the recipe relationship exists" to "verify the catalog relationships against local exported/runtime fields and package-load behavior."
- `TradeNetworkScout` should not broaden. The next scout should read exact struct entries for the already-known objects: recipe costs, recipe outputs, station/recipe-list links, construction contact requirements, and delivered container/opened-good relationship.
- A future helper can generate a local candidate table by joining public `item_usage.json` with local FModel exports, but the helper must not vendor public catalog assets or icons into this repo.

## Runtime Scout Lessons

WindrosePlus repeats the same lesson our scouts are teaching us: bounded, explicit probes beat broad runtime walks.

Useful patterns:

- Use delayed hook registration for functions that may not be hookable at mod load. WindrosePlus exposes this as `registerHookWhenAvailable`, retrying paths that can appear after world load.
- Keep hook work small and wrapped. Their scripting guide notes Lua runs on the game thread, long operations can block ticks, and properties may not exist on all builds.
- Avoid repeated broad `FindAllOf("Actor")` scans. WindrosePlus changelog documents in-flight guards and backoff for POI scans so failed scans do not retry every tick.
- Do not assume UI/HUD/view-model hooks fire on dedicated servers. Their storage note says several client UI paths registered but stayed quiet in server tests.

Workbench scout pathway:

1. Use FModel/export/cached catalog sources to build an exact candidate list.
2. Use UE4SS scouts only to prove live object presence, top-level classes, field readability, and behavior timing.
3. Add a kill switch, caps, begin/end markers, and a dedicated evidence log.
4. Promote only after a local session proves behavior, not just object presence.

## Storage And Authority Lessons

WindrosePlus storage research found server-side storage components that can be observed, but not a safe enforcement gate:

- `/Script/R5.R5BuildingCenterStorageComponent:OnInventoryViewChanged`
- `/Script/R5.R5ProximityStorageComponent:OnStorageComponentChanged`

Their note reports callbacks with no item, quantity, player, or action payload in the observed tests. Treat these as telemetry, not authorization. This supports the Workbench rule that storage, inventory, stack, and ownership work stays lab-only until a pre-action server-authority hook and save-safe rollback are proven.

## Packaging And Toolchain Lessons

Public sources reinforce the current Workbench compatibility rules:

- `retoc` is the public tool route for Unreal IoStore `.utoc/.ucas` containers and Zen/legacy conversion.
- `repak` is the public tool route for plain Unreal `.pak` files.
- WindrosePlus fixed a CurveTable extraction failure by running `retoc to-legacy` against the whole `R5\Content\Paks` folder instead of a single `.utoc`, so companion containers such as `global.utoc` are available.
- Vortex extension notes distinguish regular PAK/IoStore installs, UE4SS scripts, UE4SS DLL mods, LogicMod paks, and `R5` folder-rooted packages.
- HypeServ and Vortex both reinforce `R5/Content/Paks/~mods` for PAK/IoStore installs and `R5/Binaries/Win64/ue4ss/Mods/` for UE4SS script mods.

Workbench consequence:

- Keep recording package provenance before packaging: source container type, source basename, tool, tool version, output basename, and required sidecars.
- For IoStore work, validate the full `.pak/.utoc/.ucas` sidecar group by basename.
- For CurveTable or BusinessRules work, prefer retoc/full-Paks-folder extraction tests over single-file assumptions.

## Save And Inventory Risk Lessons

WindrosePlus public docs/changelog repeat the most important Workbench safety concern:

- Inventory size, stack size, weight, and points-per-level style changes have produced live crash or save-risk reports in their project.
- Their current path disables or gates several risky multipliers and treats inventory-affecting PAK edits as save-state risk.
- Their known progression drift repair is deliberately fail-closed.

Workbench consequence:

- Do not use public reports to bless our own inventory, stack, or currency changes.
- For TradeNetwork, Whale, PirateTreasureDelusion, and any economy mod, record before/after inventory evidence and save/reload behavior before promoting a mod.
- Any mod touching inventory/stack/progression should keep a rollback plan and should not be called stable from a package-load test alone.

## Workable Investigation Pathways

1. Public catalog cross-check lane:
   - Query WindrosePlus `items_full.json` and `item_usage.json` for item, recipe, station, vendor, construction, drop, and currency relationships.
   - Cross-check each candidate against local FModel exports and Workbench notes.
   - Use runtime scouts only for the remaining unknowns.

2. TradeNetwork lane:
   - Build a small candidate table from public catalog facts: `TradeOutpost` item, recipe, station, Piastre cost, output count, duration, and contact/construction route.
   - Re-export or runtime-read the exact local JSON/struct fields for Clay and one non-Clay candidate.
   - Test one tiny replacement path only after local fields and package-load behavior are known.

3. Authority lane:
   - Follow WindrosePlus storage-hook style: probe candidate pre-action functions by name family, log args/context/outer/player association, and do not mutate.
   - Confirm whether a hook fires before or after action before considering any enforcement or mutation path.

4. Pak proof lane:
   - For BusinessRules/CurveTables, test retoc/IoStore extraction and sidecar output with the full `Paks` folder in view.
   - Use one absurd-value proof package in a throwaway session before a balanced package.
   - Record exact loaded result, not just package creation.

5. Workbench feature lane:
   - Add an optional local "public catalog reference" helper that reads a user-supplied checkout or cached JSON path outside Git.
   - Show catalog facts beside local FModel/runtime evidence with evidence labels.
   - Never commit the public catalog JSON, icons, third-party packaged tools, or copied mod files.

## Open Questions

- Can the Chrome bridge be restored so the official Discord modding channels can be re-read and dated for 2026-05-20 or later?
- Does local Windrose `0.10.0.5.x` or current Steam build still match the 2026-05-08 public WindrosePlus catalog snapshot?
- Can FModel with the experimental UE4SS-generated `.usmap` expose the same recipe cost/output fields the public catalog already summarizes?
- Which exact package route makes a tiny Trade Outpost recipe override load in the current client/listen-host session: plain `repak` pak, `retoc` IoStore sidecars, or another route?
- Which runtime hook, if any, proves Trade Outpost order authority before save/inventory mutation?
