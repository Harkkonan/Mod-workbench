# Windrose Compatibility Matrix

Last updated: 2026-05-23

Purpose: keep Windrose engine, package format, toolchain, install target, dependency, and conflict facts in one place so manifests and release checklists do not scatter toolchain assumptions.

Use this document before recommending Unreal Engine installs, UnrealPak, retoc, repak, UE4SS builds, FModel settings, install paths, package layouts, or release compatibility claims.

## Evidence Labels

- `local-confirmed`: verified from this machine, repo, installed game files, logs, or controlled test sessions.
- `official-source`: verified from official project, vendor, platform, or tool documentation.
- `community-claim`: reported by Discord, Nexus, CurseForge, GitHub issues, forums, or another modder, but not locally proven.
- `project-contributor-input`: direct input from Brian or an invited private project contributor/consultant. Use for design, intent, review, or playtest context; do not use as compatibility proof unless paired with local test evidence.
- `volatile-web-count`: a live count or status that can change quickly.
- `unverified`: plausible but not backed by local proof or a checked source.

## Current Game And Package Baseline

| Fact | Current Value | Evidence Label | Checked | Notes |
| --- | --- | --- | --- | --- |
| Target game | Windrose | local-confirmed | 2026-05-18 | Installed Steam game and Workbench target. |
| Observed engine metadata | UE `5.6.1` | local-confirmed | 2026-05-18 | Do not replace this with a UE `4.27` requirement without new proof. |
| Package layout | `.pak`, `.utoc`, `.ucas` sidecars present | local-confirmed | 2026-05-18 | Treat missing IoStore sidecars as a release blocker for IoStore-sourced packages. |
| Standard pak install target | `R5/Content/Paks/~mods` | community-claim | 2026-05-18 | Confirm per package with local install/load evidence. |
| Standard UE4SS install target | `R5/Binaries/Win64/ue4ss/Mods/<ModName>/Scripts/main.lua` | local-confirmed | 2026-05-18 | Dashboard accepts canonical shortened manifest paths and maps to this runtime folder. |
| UE4SS engine override | `[EngineVersionOverride] MajorVersion=5`, `MinorVersion=6` | local-confirmed | 2026-05-23 | Current local settings match the Windrose UE 5.6 baseline. The community best-practices note also calls this required for Windrose UE4SS. |
| Current UE4SS runtime enablement | Global `mods.txt` and global `enabled.txt` modes are present in local logs | local-confirmed | 2026-05-23 | Keep current Workbench global-list behavior until a dedicated loader test proves a replacement. |
| Per-mod root `enabled.txt` loader mode | Candidate community-recommended mode | community-claim | 2026-05-23 | The downloaded community note says each mod root can use an empty `enabled.txt` and does not need `mods.txt`; test locally before changing Workbench installers. |
| Community-reported direct UE4SS console key | F10 | community-claim | 2026-05-23 | Matches current Workbench console guidance; F9 may be overlay or version-dependent. F12 remains reserved for Steam screenshots. |
| UE `4.27` requirement | Not supported by current local evidence | unverified | 2026-05-19 | An empty local `UE_4.27` folder is not a usable toolchain. |
| UE `5.7.x` tools | Unverified for Windrose `5.6.x` | unverified | 2026-05-19 | Requires a package-load test before recommendation. |
| Current local `.usmap` candidates | `R5-5.6.1-0+UE5-0196ef29.usmap`, `R5-5.6.1-0+UE5-06474186.usmap` | local-confirmed | 2026-05-23 | Prefer the newer `06474186` mapping for the next targeted FModel/UAssetGUI pass; keep the older mapping for comparison if exports regress. |

## Tool Compatibility Matrix

| Tool Or Route | Intended Use | Status | Evidence Label | Release Rule |
| --- | --- | --- | --- | --- |
| UE4SS Lua | Runtime scouts, log-first diagnostics, bounded hotkey tools. | Active route for current Workbench mods. | local-confirmed | Keep mutation off by default; require startup markers, caps, and crash protection. |
| FModel | Browse and export asset references for private research. | Active research route. | local-confirmed | Keep raw exports local-only; track distilled paths and conclusions only. |
| `repak` | Repack original plain `.pak` sources. | Candidate route. | community-claim | Use only when source container is plain `.pak`; record package-load proof before release. |
| `retoc` | Repack original IoStore `.utoc/.ucas` sources. | Candidate route. | community-claim | Use for IoStore-sourced package groups; ship `.pak/.utoc/.ucas` together. |
| `retoc` UE5.6 single-asset proof | Narrow `to-legacy` / UAssetGUI / `to-zen` lab proof for one Windrose DataAsset or recipe. | Recommended next lab route. | community-claim | Use `--version UE5_6`, a narrow `--filter`, the current local `.usmap`, and a package-load session before release claims. |
| UnrealPak from UE `5.6.x` | Candidate Unreal tool route for matching-engine package work. | Unproven in this repo. | unverified | Do not mark release-ready until a load test succeeds. |
| UnrealPak from UE `5.7.x` | Newer Unreal tool route. | Unverified mismatch risk. | unverified | Do not recommend for Windrose `5.6.x` packages without package-load proof. |
| Unreal Engine `4.27` tools | Older Unreal route mentioned in some claims. | Not supported by current evidence. | unverified | Do not require or recommend for Windrose unless a future test proves the need. |
| WindrosePlus server scripts | Server-side scripting/config route. | Research candidate. | community-claim | Keep separate from UE4SS/pak package claims until server evidence exists. |
| Windrose UE4SS canvas/HUD text routes | `PrintString`, `DrawDebugString`, `ReceiveDrawHUD`, and `NativePaint` screen-text paths. | Retired or unverified for Windrose. | community-claim | Prefer existing UMG widget manipulation or a locally proven widget creation route; do not spend release work on canvas HUD drawing without new proof. |
| Windrose UE4SS actor movement | Runtime item/loot actor movement through reflected actor functions. | Lab route only. | community-claim | Use guarded `K2_SetActorLocation(newLocation, false, {}, true)` if available; do not pass `nil` for the out parameter and do not claim movement works until a session proves it. |

## Per-Mod Compatibility Fields

Each release-shaped mod should record these fields in `manifest/mod.json`, test sessions, or mod notes:

| Field | Required Before Publish | Notes |
| --- | ---: | --- |
| `gameVersionTested` or checked date | yes | Use a build number when known; otherwise use a dated test marker. |
| observed engine metadata | yes for pak/IoStore | Record source such as executable metadata or package-load test. |
| `modType` | yes | Use the community standard vocabulary. |
| package/source container type | yes for pak/IoStore | `pak`, `iostore`, or `unknown`. |
| packaging/runtime tool and version | yes | Include path when relevant. |
| install target | yes | Client, listen-host, dedicated server, UE4SS runtime, or workbench-only. |
| all-players/server requirement | yes | `yes`, `no`, or `unknown`; do not guess for multiplayer-sensitive mods. |
| dependencies | yes | Use an empty array when none are known. |
| conflicts | yes | Include same asset path, same UE4SS folder, same pak basename, load-order conflicts, and popular known conflicts. |
| tested session | yes | Link the session summary that proves load or behavior. |
| evidence label | yes | Use the labels in this document. |

## Compatibility Decision Rules

- A tool route is `candidate` until a controlled package-load or runtime session proves it for the current Windrose build.
- Do not promote a package from `candidate` to `mod-proven` from source inspection alone.
- Do not treat a community claim as a blocker unless it is also backed by local evidence or a release test.
- Do not use volatile web counts as compatibility evidence.
- If engine metadata, IoStore sidecars, or tool versions disagree, stop and write the mismatch into the matrix before packaging.
