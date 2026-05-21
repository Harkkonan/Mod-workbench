# Windrose Discord Modding Research - 2026-05-18

Purpose: preserve distilled Windrose modding lessons from the official Discord modding channels so future Workbench chats do not need private chat history.

Source context:

- `#modding-general`: `https://discord.com/channels/1260209458924224542/1491867411870384159`
- `#modding-info`: `https://discord.com/channels/1260209458924224542/1498716181110984857`
- Collection method: user's open Chrome Discord session, visible scrollback and targeted Discord search on 2026-05-18.
- Evidence window: mostly 2026-05-14 through 2026-05-18, plus the pinned modding-info safety post from 2026-04-28.

Treat this as community research, not official documentation. Promote a claim only after local Workbench, FModel, UE4SS, Character Editor Agent, or gameplay evidence confirms it.

## Safety And Sharing

- The Discord modding-info post names Nexus Mods and CurseForge as the trusted Windrose mod platforms.
- Avoid direct Discord file uploads, shortened links, masked links, and "download now" style links with no real project page.
- Mods are explicitly at user risk. The server notes that Windrose is Early Access and mods may break game files, saves, worlds, or characters.
- The modding-info post calls out a recurring risk pattern around mods that affect saves, especially inventory, world state, backpack upgrades, stack changes, custom items, and decorations.

Workbench decision:

- Release validation should warn when a mod touches inventory, world storage, stacks, custom items, decorations, or save-affecting data without a linked rollback/session proof.
- Public package notes should prefer Nexus or CurseForge project pages over raw file links.

## Pak And IoStore Packaging

Community guidance from the May 14 search results:

- If the original asset came from plain `.pak` content, repack it as `.pak` with `repak`.
- If the original asset came from IoStore content, repack it with `retoc`, preserving `.pak`, `.utoc`, and `.ucas` sidecars.
- A `.pak` can be only a mapping companion for `.utoc/.ucas`; do not assume `.pak` alone is complete.
- `repak` output is `.pak` only. `retoc` output can include `.pak`, `.utoc`, and `.ucas`.
- A commonly shared batch pattern used `retoc to-zen <FolderName> <FolderName>_P.utoc --version UE5_6`.
- Keep `_P` in the installed mod basename when following the common Windrose/Unreal convention.

Tools mentioned by modders:

- FModel
- UAssetGUI
- repak
- retoc
- Windrose Modding Tools on GitHub

Workbench decision:

- Add package provenance to pak mod metadata: original container type, original container basename, tool used, and whether the package is plain pak or IoStore.
- Validate sidecar groups by basename. A `pak-iostore` package should not pass release validation if `.pak`, `.utoc`, or `.ucas` is missing.
- Do not let the Workbench "fix" a missing sidecar by silently changing the mod type. Mark the package incomplete or unknown.

## Engine Version And Packaging Tool Correction

Follow-up local evidence on 2026-05-18 does not support a blanket "Windrose needs UE 4.27" rule.

Observed local evidence:

- `C:\Program Files (x86)\Steam\steamapps\common\Windrose\R5\Binaries\Win64\Windrose-Win64-Shipping.exe` reports `FileVersionRaw 5.6.1.0`, `ProductVersionRaw 5.6.1.0`, and `ProductVersion UE5-CL-0`.
- `C:\Program Files (x86)\Steam\steamapps\common\Windrose\Windrose.exe` reports the same UE5-flavored `5.6.1.0` metadata.
- The installed `Paks` folder uses IoStore sidecars (`.pak`, `.utoc`, `.ucas`) for the major chunks.
- The local `UE_4.27` folder exists but is empty; it is not a usable UnrealPak install on this machine.
- Existing Workbench notes had previously recorded a UE 5.7 UnrealPak path as present, but that path is newer than the observed Windrose 5.6.x runtime and must be treated as unproven for release packaging.

Conclusion:

- Do not install or require UE 4.27 just because a Windrose modding note mentions "4.27 I/O Store."
- Prefer engine-matched or community-proven tools for the current live build. For the current local install, that means treating UE 5.6.x / `retoc --version UE5_6` as the candidate route, not UE 4.27.
- UE 5.7 tools should be marked unverified for Windrose packaging until a package-load test proves they produce compatible containers.
- A full Unreal Editor install is not required for UE4SS Lua/runtime work. It may be useful only for source-style asset cooking, dummy-material texture workflows, or other cooked-content experiments.

Workbench decision:

- Replace old UE 5.7-specific assumptions in settings/docs with "matching or proven UnrealPak/IoStore tool path."
- Track the observed game engine/build and the actual packaging tool version in every pak/IoStore experiment.
- Add a validation warning when `UnrealPakPath` points to a newer unmatched engine branch, such as UE 5.7 for an observed UE 5.6.x Windrose build.

## Textures, Materials, And Custom Assets

Community status is mixed:

- One modder described new textures as possible but finicky: cook a dummy material and textures in Unreal, copy cooked files into the mod folder, then use UAssetGUI to modify an original material so it references the new textures and save it under the cooked dummy material's path/name.
- Custom ship flags and shipyard/customization integration were described as tricky because texture/customization workflows are not fully solved.
- Custom meshes/assets may be possible in narrow cases, but should be treated as candidate until proven in a local test.

Workbench decision:

- Track custom asset and texture work separately from simple value/data overrides.
- Require a local behavior proof before describing a mod as adding new textures or original assets.

## New Items, Hidden Entries, And Build Menu Limits

Recent chat showed disagreement about whether some mods truly add new items.

Observed pattern:

- Some mods appear to add new craftable decor or UI entries.
- Other modders suspected hidden/replaced entries rather than truly new build/menu records.
- SilverBunnyMods clarified that some UI icons/decor items were new from the player-facing view, but reused existing ship/prop assets.
- Container mods may add new container items, but at least one author described them as flawless only in solo play.
- An armor-stand modder could spawn and dress a mannequin through console commands, but still needed a clean way to add it to the build menu. Hijacking hidden/unreleased build slots was treated as not future-proof.

Workbench decision:

- Distinguish `new-user-facing-entry`, `hidden-entry-reuse`, `replacement`, and `original-new-entry` in research notes and manifests.
- Do not claim "adds new items" in a public README unless the exact route is documented.
- Treat build-menu additions as candidate research unless a mod-proven method exists.

## Multiplayer And Server Authority

Community observations:

- Windrose was repeatedly described as heavily client-authoritative.
- Server-side character/PvP enforcement is being researched, but current approaches rely on reverse engineering and memory inspection.
- Character progress and quests were discussed as client/character based, while at least one older search result claimed faction reputation is server-side saved.
- Mods that affect storage, stacks, or save data may require every player to have matching mods, especially in co-op/listen-host scenarios.
- Server-only mods are possible for narrow server-host behavior, but player character ownership, ship data, inventory, gear level, quest data, and multiplayer ownership were described as hard blockers or ongoing work.

Workbench decision:

- Default multiplayer requirement to `unknown` for save, inventory, ship, quest, stack, storage, build, and custom item mods until a session proves otherwise.
- Release notes should clearly say `solo-tested`, `listen-host-tested`, `all-players-required`, `dedicated-server-tested`, or `unverified`.

## Known Target Leads

Terraform/shovel-range thread:

- `BP_TerraformTool_Flatten`
- `BP_TerraformTool_Decrease`
- `BP_TerraformTool_Increase`

These are candidate blueprint names only. Confirm through FModel, mappings, and a narrow pak/UE4SS test before building.

## Crash And Support Notes

Current community workaround for some fatal errors:

- Change the upscaler from DLSS to TSR or FSR.
- Remove the DLSS DLLs from the relevant game/plugins folder when following the referenced fixes thread.
- Some users reported the fatal error stopped after the DLSS change, but one still had a failure-to-open state afterward.

Workbench decision:

- Keep this as a support-triage note, not a guaranteed fix.
- When a mod install report says "fatal error", check whether the player is using DLSS/frame generation before assuming the mod files are the only cause.

## Integration Checklist

- Add this research note to the document index.
- Update the community standard with package provenance, trusted-source, new-entry, and save-risk rules.
- Update the release workflow with `repak` versus `retoc` routing.
- Update the release gate checklist with source container, sidecar, save-risk, and multiplayer proof checks.
- Update the implementation backlog with Workbench tasks for package provenance, entry-kind metadata, and support triage warnings.
- 2026-05-21 Workbench update: `_analysis/windrose-community-research-index.md` and the Mods page Community Research panel now surface trusted-source status, entry behavior, Terraform candidate leads, and DLSS/upscaler fatal-error triage without treating Discord claims as local proof.
