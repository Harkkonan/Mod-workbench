# Windrose Mod Manifest Schema

Last updated: 2026-05-22

Purpose: define the proposed `mod.json` metadata file for every Windrose Mod Workbench generated or imported mod.

The manifest should be plain JSON so external tools, mod managers, server hosts, and future chats can read it.

Use `_analysis/windrose-compatibility-matrix.md` for project-wide engine, package, and toolchain facts. Per-mod manifests should record the specific compatibility facts that affect that mod: game version or test date, package/source container type, packaging/runtime tool and version, install target, player/server requirement, dependencies, conflicts, and linked test evidence.

## Required Fields

```json
{
  "schemaVersion": "1.0",
  "id": "WR_ResourceClay_Yield10_Respawn1h",
  "displayName": "More Clay - 10x Yield - 1h Respawn",
  "author": "Brian",
  "version": "1.0.0",
  "workbenchBuild": "v001",
  "modType": "pak-iostore",
  "summary": "Increases clay resource behavior for tested hosted sessions.",
  "game": "Windrose",
  "gameVersionTested": "unknown-2026-05-15",
  "releaseChannel": "lab",
  "confidence": "candidate",
  "installTargets": ["listen-host", "client"],
  "files": [],
  "uninstall": {
    "strategy": "remove-listed-files"
  }
}
```

## Recommended Full Example

```json
{
  "schemaVersion": "1.0",
  "id": "WR_ResourceClay_Yield10_Respawn1h",
  "displayName": "More Clay - 10x Yield - 1h Respawn",
  "author": "Brian",
  "version": "1.0.0",
  "workbenchBuild": "v001",
  "modType": "pak-iostore",
  "summary": "Increases clay resource behavior for tested hosted sessions.",
  "game": "Windrose",
  "gameVersionTested": "unknown-2026-05-15",
  "releaseChannel": "lab",
  "confidence": "candidate",
  "createdUtc": "2026-05-15T00:00:00Z",
  "updatedUtc": "2026-05-15T00:00:00Z",
  "installTargets": ["listen-host", "client"],
  "requiresAllPlayers": "unknown",
  "serverSupport": "listen-host-tested",
  "loadOrder": {
    "prefix": "100",
    "hint": "normal-gameplay-data",
    "mustLoadAfter": [],
    "mustLoadBefore": []
  },
  "variants": {
    "resource": "clay",
    "yieldMultiplier": "10x",
    "respawn": "1h",
    "scope": "resource-balance",
    "consoleCommand": "clay",
    "bridgeCommands": ["clay status", "clay report"],
    "bridgeCommandAccess": {
      "clay status": "read-only",
      "clay report": "scout"
    },
    "mobileSafeCommands": ["clay status"]
  },
  "files": [
    {
      "relativePath": "files/pak/WR_ResourceClay_Yield10_Respawn1h_v001_P.pak",
      "installRole": "pak",
      "targetFolder": "R5/Content/Paks/~mods",
      "sha256": "",
      "sizeBytes": null
    },
    {
      "relativePath": "files/pak/WR_ResourceClay_Yield10_Respawn1h_v001_P.ucas",
      "installRole": "ucas",
      "targetFolder": "R5/Content/Paks/~mods",
      "sha256": "",
      "sizeBytes": null
    },
    {
      "relativePath": "files/pak/WR_ResourceClay_Yield10_Respawn1h_v001_P.utoc",
      "installRole": "utoc",
      "targetFolder": "R5/Content/Paks/~mods",
      "sha256": "",
      "sizeBytes": null
    }
  ],
  "packageProvenance": {
    "gameEngineEvidence": "Windrose executable metadata observed as UE 5.6.1 on 2026-05-18",
    "sourceContainerType": "iostore",
    "sourceContainerBasename": "OriginalAssetContainer",
    "packagingTool": "retoc",
    "packagingToolVersion": "UE5_6",
    "packagingToolPath": "",
    "outputSidecars": ["pak", "ucas", "utoc"],
    "notes": "Original content came from IoStore; keep generated sidecars together."
  },
  "sourceTrust": {
    "status": "workbench-authored",
    "sourceUrl": "",
    "checkedDate": "2026-05-21",
    "evidenceLabel": "local-confirmed",
    "notes": "Use nexus, curseforge, manual-review, untrusted, unknown, or workbench-authored.",
    "permissions": ""
  },
  "entryBehavior": {
    "kind": "not-applicable",
    "notes": "Use replacement, hidden-entry-reuse, new-user-facing-entry, original-new-entry, or not-applicable."
  },
  "workbenchUi": {
    "questCharmId": "placeholder-compass",
    "questCharmLabel": "Clay route scout",
    "questCharmSource": "workbench-original",
    "notes": "Optional Workshop View display metadata. Do not require this for installs."
  },
  "saveRisk": {
    "level": "unknown",
    "reasons": [],
    "backupRequired": false
  },
  "runtimeSafety": {
    "safeModeDefault": true,
    "startupMutation": false,
    "startupLoops": false,
    "manualActivationOnly": true,
    "broadDiscoveryDefault": false,
    "scanCaps": {
      "objectLimit": 200,
      "outputLimit": 80,
      "recursionDepth": 2,
      "cooldownMs": 1000
    },
    "protectedCalls": true,
    "nilGuards": true,
    "killSwitch": {
      "hotkey": "F7",
      "command": "mod safe",
      "marker": "disabled"
    },
    "stableMarkers": ["loaded", "begin", "end", "warning", "disabled"],
    "retiredUnsafeScans": ["DumpAllActors"],
    "mobileMutationAllowed": false
  },
  "sourceAssets": [
    {
      "assetPath": "/Game/Gameplay/Foliage/DigNodes/DA_ResSpawner_CJ_Clay_Single",
      "class": "R5GameplaySpawnerParams",
      "changeSummary": "Resource amount and/or respawn tuning."
    }
  ],
  "dependencies": [],
  "conflicts": [
    {
      "id": "any-mod-touching-same-clay-spawner",
      "severity": "warning",
      "reason": "Multiple mods changing the same resource spawner may override each other."
    }
  ],
  "compatibilityAcknowledgements": [
    {
      "kind": "gameplay-target",
      "key": "target:example-shared-surface",
      "mods": ["WR_ExampleOptionalPartner"],
      "status": "intentional-overlap",
      "evidence": "mods/ExampleMod/sessions/2026-05-21_example_compatibility/summary.md",
      "evidenceLabel": "local-confirmed",
      "notes": "The overlap is intentional and the linked session proves both mods can coexist for this surface."
    }
  ],
  "testSessions": [
    {
      "sessionId": "2026-05-15_WR_ResourceClay_Yield10_Respawn1h_v001",
      "summaryPath": "_analysis/WindroseModWorkbench/sessions/2026-05-15_WR_ResourceClay_Yield10_Respawn1h_v001/summary.md",
      "result": "pending"
    }
  ],
  "knownRisks": [
    "Windrose is Early Access; game updates may break cooked asset overrides.",
    "Client/server parity has not been proven unless a dedicated test session is linked."
  ],
  "uninstall": {
    "strategy": "remove-listed-files",
    "notes": "Remove only files listed in this manifest unless the user explicitly chooses broader cleanup."
  },
  "links": {
    "source": "",
    "nexus": "",
    "curseforge": "",
    "github": ""
  }
}
```

## Field Rules

`schemaVersion`

- Required.
- Starts at `1.0`.

`id`

- Required.
- Stable technical identifier.
- Use ASCII letters, numbers, and underscores.
- Do not include spaces.

`displayName`

- Required.
- Human-readable public name.

`version`

- Required.
- Public release version.
- Prefer semantic versioning such as `1.0.0`.

`workbenchBuild`

- Recommended.
- Internal build number such as `v001`.

`modType`

- Required.
- Must match `_analysis/windrose-community-mod-standard.md`.

`releaseChannel`

- Recommended for all manifests.
- Required before sharing or publishing.
- Values:
  - `stable`: proven behavior, removable, documented, and safe for the intended audience.
  - `scout`: read-only or diagnostic; not advertised as a working gameplay change.
  - `lab`: private/local only; may be unproven, mutating, or crash-prone.

`confidence`

- Recommended for all manifests.
- Required before sharing or publishing.
- Values:
  - `candidate`: found by search or built as an unproven package.
  - `linked`: static references connect the target to related assets.
  - `runtime-confirmed`: UE4SS, Companion, or in-game evidence confirmed the target.
  - `mod-proven`: a mod or package changed the expected behavior in game.
- Do not publish a `candidate` as a working gameplay mod.

`lifecycleStatus`, `supersededBy`, `retiredReason`

- Optional for normal current mods.
- Use `lifecycleStatus: "retired"` when a mod folder is preserved as historical evidence but should not appear in normal install/test source lists.
- Use `supersededBy` to point to the current mod or route that owns the work now.
- Use `retiredReason` to explain why the old folder remains in the repo and what future readers should do instead.
- Retired folders can keep their old files, sessions, and notes for research value, but the Workbench should hide them from default source selection and block normal install previews.

`installTargets`

- Required.
- Must use standard install target vocabulary.

`requiresAllPlayers`

- Recommended.
- Values: `yes`, `no`, `unknown`.

`serverSupport`

- Recommended.
- Values:
  - `client-only-tested`
  - `listen-host-tested`
  - `dedicated-server-tested`
  - `dedicated-server-untested`
  - `unknown`

`files`

- Required.
- Every installed file should be listed.
- Each file should include `sha256` and `sizeBytes` before sharing so the Release Gate can prove the archive contains the expected bytes.
- Each file entry must include a `targetFolder` value.
  - For UE4SS runtime mods: use `ue4ss/Mods/ModName/Scripts` or `ue4ss/Mods/ModName` (canonical).
    - The dashboard also accepts the legacy format `R5/Binaries/Win64/ue4ss/Mods/...` for compatibility, but will warn.
  - For pak mods: use `R5/Content/Paks/~mods` (canonical).
- In a release archive, prefer `relativePath` values under `files/pak/` for `.pak/.ucas/.utoc` groups and `files/ue4ss/<ModName>/...` for UE4SS runtime files. Workspace paths such as `source/`, `stage/`, `manifest/`, `sessions/`, and `notes/` are development layout, not the preferred public archive layout.

`packageProvenance`

- Recommended for pak mods.
- Required before publishing a cooked asset override.
- Records whether the source came from plain `.pak` content or IoStore `.utoc/.ucas` content.
- Suggested `sourceContainerType` values: `pak`, `iostore`, `unknown`.
- Suggested `packagingTool` values: `repak`, `retoc`, `unverified`, `unknown`.
- `gameEngineEvidence` should record the observed target build evidence, such as executable metadata, project notes, or session proof.
- `packagingToolVersion` and `packagingToolPath` should be filled when a package is created or tested.
- `outputSidecars` should list the shipped sidecars, for example `["pak"]` or `["pak", "ucas", "utoc"]`.
- Release Gate treats missing provenance as a blocker or caution for cooked package sharing, depending on release channel.
- Do not assume UE 4.27 for Windrose; local evidence on 2026-05-18 showed UE 5.6.1 metadata. Treat newer UE 5.7 packaging tools as unverified for that build until package-load proof exists.
- Cross-check `_analysis/windrose-compatibility-matrix.md` before choosing a packaging tool or writing install instructions.

`sourceTrust`

- Recommended for Workbench-authored mods and required for imported or reviewed third-party packages before sharing or installing through a reusable workflow.
- Suggested `status` values: `nexus`, `curseforge`, `manual-review`, `untrusted`, `unknown`, `workbench-authored`.
- `sourceUrl` should point to the public project page or reviewed source when one exists.
- `checkedDate` records when the source page or package was reviewed.
- `evidenceLabel` should use the standard labels, usually `community-claim`, `official-source`, `local-confirmed`, or `unverified`.
- `permissions` should summarize redistribution/reuse boundaries when another author's files or assets are involved.
- `sourceTrust` proves only source review status. It does not prove the package works, loads, or is safe.

`entryBehavior`

- Recommended for mods that add, replace, expose, or move item/decor/recipe/build-menu/UI entries.
- Suggested `kind` values: `replacement`, `hidden-entry-reuse`, `new-user-facing-entry`, `original-new-entry`, `not-applicable`, `unknown`.
- Do not claim `original-new-entry` without linked proof.

`workbenchUi`

- Optional display metadata for the Workbench UI. It must not be required for install, runtime behavior, release safety, or compatibility.
- `questCharmId` may point to a charm in the Workbench charm catalog for the mod's quest/theme/current proof route.
- `questCharmLabel` is the required readable fallback whenever a charm is shown.
- `questCharmSource` should summarize the visual source boundary: `workbench-original`, `artist-variant`, `game-inspired-reference`, `placeholder`, or `unverified`.
- Do not commit copied in-game charm artwork or private contributor art through this field. Use catalog source/permission notes and text labels until an asset is explicitly cleared.
- If a charm is missing, private-only, or untrusted, the Workbench should fall back to a neutral placeholder and show the label.

`bridgeCommands`, `mobileSafeCommands`, `desktopOnlyCommands`, `bridgeCommandAccess`

- Recommended for every UE4SS/runtime mod that exposes console or dashboard bridge commands.
- `bridgeCommands` lists all Workbench-routable commands with the console prefix.
- `mobileSafeCommands` lists only commands allowed from the paired Mobile/LAN companion.
- `desktopOnlyCommands` lists commands that must stay on the local PC dashboard.
- `bridgeCommandAccess` maps each command to one of:
  - `read-only`: status, config, marker, handoff, or other no-scan/no-mutation command.
  - `scout`: bounded diagnostic, read-only discovery, or display-only UI command.
  - `mutating-lab`: runtime gameplay, actor, visual, loop, timer, or armed-pass mutation; desktop-only and confirmation-gated.
  - `server-risk`: inventory, currency, save, economy, progression, ownership, spawning, duplication, or server-authority impact; blocked from normal public Workbench routing.
- Public/stable packages must not expose `mutating-lab` or `server-risk` commands.
- Scout packages may expose `read-only` or carefully bounded `scout` commands, but must keep mutating commands desktop-only or move to `lab`.
- Mobile/LAN must never list `mutating-lab` or `server-risk` commands.

`saveRisk`

- Recommended for all mods.
- Required for inventory, stack, storage, container, custom item, decoration, build-entry, world-storage, or save-editing mods.
- Suggested `level` values: `none-known`, `low`, `medium`, `high`, `unknown`.
- Use `backupRequired: true` when testing could affect saves or worlds.

`runtimeSafety`

- Recommended for every UE4SS/runtime-shaped manifest and required before sharing a runtime scout or gameplay-changing runtime tool.
- This block is a structured promise that the Workbench Release Gate can check. It does not replace source inspection or session evidence.
- Suggested fields:
  - `safeModeDefault`: `true` when the first boot is conservative.
  - `startupMutation`: `false` when writes/apply passes require an explicit command or hotkey.
  - `startupLoops`: `false` when repeated loops/timers are not active at startup.
  - `manualActivationOnly`: `true` when risky features require a direct local action.
  - `broadDiscoveryDefault`: `false` when broad/deep scans are disabled by default.
  - `scanCaps`: object limits, output limits, recursion depth, cooldowns, and other budgets.
  - `protectedCalls`: `true` when risky reads/calls are wrapped with `pcall`, `xpcall`, or equivalent guards where practical.
  - `nilGuards`: `true` when stale userdata, missing objects, missing functions, and missing fields are normal handled outcomes.
  - `killSwitch`: hotkey, console command, dashboard command, and/or marker used to disable risky behavior while the game is running.
  - `stableMarkers`: loaded, begin, end, warning, disabled, handoff, or other searchable log markers.
  - `retiredUnsafeScans`: known crash-prone scan shapes that must not be re-enabled casually.
  - `mobileMutationAllowed`: normally `false`; Mobile/LAN should expose only read-only or explicitly bounded scout commands.
- If a `variants[]` or `runtimeTargets[]` entry has its own runtime safety profile, it may use `safety` or `runtimeSafety` with the same fields. The top-level `runtimeSafety` should describe the package-wide default.
- Release Gate treats contradictions as warnings or blockers. For example, `runtimeSafety.safeModeDefault=true` does not hide a `config.txt` that turns safe mode off.

`sourceAssets`

- Recommended for pak mods.
- List cooked asset paths or runtime targets touched by the mod.

`dependencies`

- Optional but should exist as an empty array.
- List required frameworks, loaders, companion mods, server frameworks, or tool/runtime prerequisites.
- When a dependency comes from community research rather than local proof, date it and mark it in notes with an evidence label such as `community-claim` or `unverified`.

`conflicts`

- Optional but should exist as an empty array.
- Include same cooked asset path, same pak basename, same UE4SS mod folder, same gameplay target, incompatible load-order expectations, and popular known conflicts when relevant.
- Do not treat volatile web counts or unverified community reports as release-blocking conflicts without local or official evidence.

`compatibilityAcknowledgements`

- Optional.
- Use only when a conflict or overlap is intentional and reviewer-visible.
- Each item should include:
  - `kind`: `cooked-asset`, `gameplay-target`, `load-order`, `declared`, `pak-basename`, `ue4ss-folder`, or another Workbench conflict kind.
  - `key`: the exact or recognizable conflict key shown by the Workbench.
  - `mods`: the mod IDs, display names, folders, or runtime folders involved.
  - `status`: `intentional-overlap`, `compatible`, `supported`, `compatibility-patch`, or `blocked`.
  - `evidence`: a local session summary, compatibility note, or other durable proof path.
  - `evidenceLabel`: normally `local-confirmed` for compatibility downgrades.
  - `notes`: plain-language explanation of why the overlap is safe or expected.
- The Workbench may downgrade caution-level overlaps to info when the acknowledgement is intentional and the local evidence path exists.
- Exact pak basename and UE4SS folder collisions remain blockers even when acknowledged, because they are install-overwrite risks.

`testSessions`

- Recommended.
- Link evidence folders made by the workbench.

`knownRisks`

- Recommended.
- Use plain language. This is important for Early Access game updates.

`uninstall`

- Required.
- Default strategy should be `remove-listed-files`.

## Validation Checklist

A manifest is valid when:

- required fields are present
- `id` contains no spaces
- `modType` is one of the standard values
- `installTargets` are standard values
- every file listed exists in the package
- release archives use one top-level folder with no loose root files
- shareable archives include top-level `mod.json`, `README.md`, and `CHANGELOG.md`
- release archive file records include size and SHA-256 hashes
- pak-iostore mods include complete `.pak`, `.ucas`, `.utoc` groups when required
- pak mods record package provenance before publishing
- IoStore-sourced packages are generated with `retoc`; plain pak-sourced packages are generated with `repak`
- package provenance records game engine evidence and packaging tool version/path
- item/decor/build/menu mods state their entry behavior when applicable
- imported/reviewed packages state sourceTrust status, checked date, evidence label, and permission boundaries when applicable
- save-risk mods include risk level, reason, and backup requirement
- bridge-enabled mods declare command access tiers and keep Mobile/LAN free of mutating or server-risk commands
- runtime-shaped mods declare `runtimeSafety` safe-mode, startup-mutation, cap, guard, marker, kill-switch, retired-scan, and Mobile/LAN mutation promises
- source assets are listed for cooked asset overrides
- uninstall strategy is explicit
- known game version or test date is recorded
- compatibility evidence and source labels are sufficient for the release channel
