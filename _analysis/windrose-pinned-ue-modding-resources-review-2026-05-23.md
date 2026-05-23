# Windrose Pinned UE Modding Resources Review

Checked: 2026-05-23

Reviewer hats: Windrose Researcher, Compatibility Analyst, Source Policy Reviewer.

Purpose: distill the Discord-pinned Unreal modding resources into Windrose-specific toolchain guidance without committing third-party repos, bundled binaries, or extracted game assets.

## Local Resource Copies

The resources were cloned outside the Workbench repo under:

```text
C:\Dev\WindroseModdingResources\discord-pinned-2026-05-23
```

Downloaded references:

| Source | Local folder | Snapshot | Evidence label | Notes |
| --- | --- | --- | --- | --- |
| [Buckminsterfullerene02/UE-Modding-Tools](https://github.com/Buckminsterfullerene02/UE-Modding-Tools) | `UE-Modding-Tools` | `45090eeae2e9b8eaeaa1276691966a0f14d50e50` | `community-claim` for tool claims; `local-confirmed` for local copy | Large tool index with many linked and bundled tools. |
| [Dmgvol/UE_Modding](https://github.com/Dmgvol/UE_Modding) | `UE_Modding` | `d46cdfe0413c26497fff7f82b88f7722ad22cc6a` | `community-claim` for guide claims; `local-confirmed` for local copy | Step-by-step UE4/UE5 modding guides. |

Source policy note: both repos contain binaries and archives. They were downloaded for reference only. Do not execute bundled `.exe`, `.dll`, `.zip`, or `.7z` files from these copies unless a later Source Policy Reviewer pass checks the exact tool, source, version, and need.

## Key Conclusions

### USMAP Guidance

Claim: keep using a Windrose `.usmap` generated from the current local game build, not a random public mapping file.

Evidence label: `community-claim` for the pinned guides' workflow, `local-confirmed` for local Windrose mapping files.

Local evidence found on 2026-05-23:

```text
C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\R5-5.6.1-0+UE5-0196ef29.usmap
C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\ue4ss\R5-5.6.1-0+UE5-06474186.usmap
```

Recommendation:

- Use the newer `R5-5.6.1-0+UE5-06474186.usmap` for the next targeted FModel exports and UAssetGUI/retoc proof pass.
- Keep `R5-5.6.1-0+UE5-0196ef29.usmap` as a comparison baseline if property names disappear or exports become less readable.
- Do not treat any public mapping archive as better than local mapping output unless it is checked against the installed Windrose build and marked with evidence.
- Re-export targeted JSON properties after changing FModel's local mapping file, then compare old versus new exports before changing package plans.

Impact on current question: we probably should not search for a different general `.usmap` first. The safer next move is to confirm FModel is pointed at the newer local UE4SS-generated Windrose mapping and re-export only the target families we care about, especially `R5BusinessRules`, recipes, data assets, equipment, and resource/trade paths.

### IoStore Editing And Packaging

Claim: the pinned guides reinforce `retoc` as the primary route for Windrose-style UE5 IoStore asset editing.

Evidence label: `community-claim`.

Useful pattern from the guides:

- Use FModel to identify the exact asset path.
- Use `retoc to-legacy` with a narrow `--filter` and `--version UE5_6` to convert only the target asset or folder into editable legacy cooked files.
- Open the legacy `.uasset` in UAssetGUI and import the matching `.usmap`.
- If dependencies are missing, extract only the named dependencies, then remove unmodified dependencies before packaging.
- Remove UAssetGUI `.bak` output before packaging.
- Use `retoc to-zen` with `--version UE5_6` to produce the `.pak`, `.utoc`, and `.ucas` sidecar group.

Impact on current Workbench rules:

- This supports the existing `retoc` candidate route for Windrose IoStore packages.
- It does not make packages release-ready by itself. A package-load session is still required before promoting any `pak-iostore` mod.
- It suggests our first pak proof should be a single DataAsset or recipe path, not a large broad export or broad cooked rebuild.

### FModel Zen Export Caution

Claim: FModel can export Zen `.uasset` files from IoStore, but those exports are not the same as legacy cooked files and are not the normal UAssetGUI edit route.

Evidence label: `community-claim`.

Impact:

- Treat FModel JSON as research evidence, not package source.
- For editable cooked files, prefer `retoc to-legacy` on a narrow filter.
- Treat UnrealReZen as a specialized fallback for FModel Zen `.uasset` repacking, not the default Workbench route.

### Unreal Engine Version

Claim: the pinned guides say Unreal Engine is commonly needed for UE modding, but they do not override Windrose-specific engine evidence.

Evidence label: `community-claim` for the general guide; `local-confirmed` for Windrose UE `5.6.1` metadata recorded in this repo.

Impact:

- Do not install or recommend UE `4.27` for Windrose based on these pinned resources.
- Do not jump to UE `5.7.x` for Windrose packaging.
- If an Unreal Editor install is needed for Windrose content cooking or chunk tests, the best current target remains UE `5.6.x`, paired with a package-load proof.

### Runtime And Coding Practices

Claim: our current runtime safety rules are mostly stricter than the general beginner guide.

Evidence label: `local-confirmed` for Workbench standards and source scans; `community-claim` for pinned guide practices.

Observations:

- The pinned Blueprint guides encourage hotkeys and config variables as normal mod UX.
- The Workbench standard intentionally prefers console/dashboard commands for test builds and keeps F12 reserved for Steam screenshots.
- Several older or active lab scouts still register F-key hotkeys. That is acceptable only as lab/test surface when documented, but new work should prefer console/dashboard commands and config-disabled hotkeys unless Brian explicitly wants a key-driven test.
- The pinned config-variable guidance supports our habit of making risky values configurable, but it also reinforces that values must be range-checked before use.
- The CDO/template-object guide is a useful alternative to repeatedly scanning or mutating all live actors: for newly spawned objects, changing a default/template can be cleaner. Windrose still needs local timing and lifetime proof before this becomes a release path.
- The UE4SS UHT header dump guidance is valuable when FModel shows assets but not the underlying C++ class/function shape. Use UHT headers to plan narrower scouts instead of broad runtime object hunts.

### Tool Safety And Boundaries

Claim: the tool index is useful, but not every listed tool belongs in the normal Windrose pipeline.

Evidence label: `community-claim` for tool descriptions; `local-confirmed` for the Workbench source-policy boundary in local docs.

Use normally or investigate first:

- FModel, UE4SS, `retoc`, `repak`, UAssetGUI: normal research candidates already represented in Workbench docs.
- `usmap2json`, Usmap.NET, UHT headers: useful for mapping inspection and searchable metadata.
- Asset Registry Helper: possible future tool only if Windrose proves it uses asset registry lookups for new user-facing content.

Keep out of the normal path unless a dedicated review approves it:

- AES dumpers and signature bypass tools.
- Binary patchers.
- Memory editors, live SDK/memory modification tools, and public-server-sensitive hooks.
- Bundled executables from cloned resource repos when an official release or source-built option exists.

## Workable Pathways

### 1. Mapping Quality Pass

Goal: decide whether the newer local `.usmap` improves FModel JSON and UAssetGUI readability.

Steps:

1. Point FModel's local mapping file at `R5-5.6.1-0+UE5-06474186.usmap`.
2. Re-export a small target set, not the whole game.
3. Compare old/new JSON for property-name gains or losses.
4. Prefer the mapping that exposes more meaningful fields for `R5BusinessRules`, recipes, equipment, resources, widgets, and trade targets.

### 2. Single-Asset `retoc` Proof

Goal: prove one harmless Windrose IoStore edit/load loop before building bigger pak mods.

Candidate test shape:

1. Pick one DataAsset or recipe path already known from FModel and public catalog research.
2. Run `retoc to-legacy` with a narrow `--filter` and `--version UE5_6`.
3. Open the result in UAssetGUI with the newer local `.usmap`.
4. Make a tiny reversible test edit in a throwaway lab package.
5. Repack with `retoc to-zen --version UE5_6`.
6. Verify `.pak`, `.utoc`, and `.ucas` load together in Windrose.

Release rule: this remains lab-only until a package-load session and behavior session prove the result.

### 3. UHT/Header Discovery Lane

Goal: reduce broad runtime scans by using UE4SS-generated headers as a static map of classes, methods, structs, and fields.

Use for:

- Drowned enemy class/function leads.
- TradeNetwork storage/transaction authority leads.
- Boarding reward hooks.
- Follow the Ball pickup ability/class-default leads.

### 4. CDO/Template-Object Lane

Goal: test whether class defaults or component templates can change newly spawned objects with less runtime scanning.

Use for:

- Pickup radius or ability defaults.
- Spawned actor visuals.
- Resource/trader setup objects.

Risks:

- Timing can make changes ineffective if the game consumed defaults before the mod changed them.
- UE5 object lifetime and garbage collection need Windrose proof.
- This is not a substitute for save, authority, and multiplayer testing.

### 5. Hotkey Cleanup Lane

Goal: keep new scouts aligned with the stricter Workbench standard.

Recommended rule:

- New runtime scouts should expose console/dashboard commands first.
- Hotkeys should be absent or config-disabled by default unless Brian explicitly asks for a key-driven test.
- Existing F-key lab scouts can remain historical/current lab evidence, but when touched, they should be reviewed for console/dashboard parity and F12 avoidance.

## Open Questions

- Is FModel currently configured to use `R5-5.6.1-0+UE5-06474186.usmap` for the latest Windrose export folder?
- Does UAssetGUI successfully open a Windrose `retoc to-legacy` DataAsset using the newer mapping?
- Which single asset should be the first harmless `retoc` proof: AlphaGoat strength data, a Trade Outpost recipe, or a non-gameplay display/data target?
- Does UHT header output expose enough R5 classes to replace any remaining broad class hunts?
