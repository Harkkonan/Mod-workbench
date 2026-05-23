# Windrose Community Research Index

Last updated: 2026-05-23

Purpose: keep public/community research useful without letting outside claims replace local proof.

Primary source notes:

- `_analysis/windrose-discord-modding-research-2026-05-18.md`
- `_analysis/windrose-public-modding-research-update-2026-05-20.md`
- `_analysis/windrose-public-item-id-source-sweep-2026-05-21.md`
- `_analysis/windrose-pinned-ue-modding-resources-review-2026-05-23.md`
- `_analysis/windrose-ue4ss-best-practices-review-2026-05-23.md`

## Source Trust

Use `sourceTrust` in `mod.json` when importing, reviewing, or referencing another public mod package.

```json
{
  "sourceTrust": {
    "status": "nexus",
    "sourceUrl": "https://www.nexusmods.com/windrose/mods/example",
    "checkedDate": "2026-05-21",
    "evidenceLabel": "community-claim",
    "notes": "Project page reviewed; files not redistributed.",
    "permissions": "Respect author page permissions before reuse."
  }
}
```

Allowed `status` values:

- `nexus`: public Nexus Mods project page.
- `curseforge`: public CurseForge project page.
- `manual-review`: manually reviewed source outside Nexus/CurseForge.
- `untrusted`: raw upload, masked link, shortened link, unexplained download, or source that failed review.
- `unknown`: source exists but has not been classified.
- `workbench-authored`: local Workbench-authored work, not an imported package.

Rule: `sourceTrust` is not proof that a mod works. It only says whether the source itself is acceptable to inspect or import.

## Entry Behavior

Use `entryBehavior` for mods that touch item, decor, recipe, build-menu, or UI entries.

Allowed `kind` values:

- `replacement`: replaces or overrides an existing entry.
- `hidden-entry-reuse`: exposes or repurposes an existing hidden/unreleased entry.
- `new-user-facing-entry`: appears new to the player but reuses existing game assets or entry infrastructure.
- `original-new-entry`: creates a genuinely original new entry route, backed by proof.
- `not-applicable`: the mod does not touch entries.
- `unknown`: entry route is not known yet.

Rule: do not claim "adds new items" publicly unless the route is documented and test evidence supports it.

## Candidate Target Leads

Terraform/shovel-range thread from Discord research:

| Topic | Candidate names | Evidence | Next proof |
| --- | --- | --- | --- |
| Terraform tool / shovel range | `BP_TerraformTool_Flatten`, `BP_TerraformTool_Decrease`, `BP_TerraformTool_Increase` | `community-claim`, checked 2026-05-18 | Confirm through local FModel exports, mappings or `.usmap`, and a narrow pak/UE4SS scout before building. |

These names are search leads only. Do not add them to a release manifest as proven targets until local evidence confirms them.

## Fatal Error Support Triage

Discord support research recorded a community workaround for some fatal-error reports:

- Ask whether DLSS, frame generation, or upscaling is enabled.
- Ask whether switching to TSR or FSR changes the crash.
- Ask whether the player followed a documented DLSS DLL removal workaround from the relevant support thread.

This is `community-claim` support triage, not a guaranteed fix and not proof that a package is safe.

## Workbench Support

The Mods page Community Research panel now surfaces:

- per-mod source trust status
- entry behavior status
- untrusted or missing import warnings
- Terraform target leads from Discord research
- fatal-error support triage language for release/support notes

The Release Gate includes a `Community source and entry behavior` category and adds support-triage text to release notes drafts.
