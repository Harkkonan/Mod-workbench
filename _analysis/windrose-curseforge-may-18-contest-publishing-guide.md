# Windrose CurseForge May 18 Contest Publishing Guide

Created: 2026-05-17

Purpose: keep the May 18, 2026 CurseForge Windrose contest prep focused, honest, and fast enough for the deadline without pushing an unsafe lab build into public release.

Use this with:

- `README.md`
- `_analysis/windrose-chat-starter-guide.md`
- `_analysis/windrose-community-mod-standard.md`
- `_analysis/windrose-mod-release-workflow.md`
- `_analysis/windrose-release-gate-checklist.md`
- `_analysis/windrose-mod-release-readiness-audit.md`
- `_analysis/windrose-ethical-modding-policy.md`

## External Sources Checked

- CurseForge April newsletter, Windrose contest announcement: https://blog.curseforge.com/curseforge-april-newsletter-windrose-is-here/
- Windrose Contest Terms, Google document linked from the announcement: https://docs.google.com/document/d/1Rk5mu8CzQwOxwKt09Ew058GDpHAbGswL2OAqA5ue-Vs/edit?usp=sharing
- Windrose upload guide: https://blog.curseforge.com/how-to-upload-windrose-mods/
- CurseForge project submission guide: https://support.curseforge.com/support/solutions/articles/9000197241
- CurseForge project page guide: https://blog.curseforge.com/how-to-create-the-best-project-page/
- Windrose CurseForge category page: https://www.curseforge.com/windrose

## Contest Facts Verified On 2026-05-17

- Contest period: April 27, 2026 through May 18, 2026.
- Community voting period: May 20, 2026 through May 24, 2026.
- Winner announcement: around May 25, 2026.
- Prize pool: $3,000 total across 10 winners.
- Eligibility: CurseForge Mod Author account required; entrant must be at least 18 or the age of majority where they live, whichever is greater.
- Entry flow: publish the mod on CurseForge, make sure it meets the contest requirements, then submit the official form.
- The mod must be published, live, and available on CurseForge by the end of the contest period.
- CurseForge moderation can delay publication by a few days, so treat May 18 as the deadline for a live page, not as a relaxed upload day.
- Mods created before April 20, 2026 are not eligible.
- Multiple different mods may be submitted by the same author, but one author can only win one prize.
- Judging weights: 30% originality, 30% enjoyability or fit for the Windrose experience, 30% visual aesthetic or eye-catching quality, and 10% downloads.
- The contest is run by CurseForge/Overwolf and is not official Windrose developer, publisher, or rightsholder sponsorship.
- Submitting grants CurseForge/Overwolf contest and marketing usage rights for the submitted mod name, author name, associated images, and related content.

Because the end time and timezone are not stated in the checked public text, the safe assumption is: submit early on May 18, not late at night.

## Hard Publish Gate

Before using the contest form, the chosen mod needs to pass the local release gate:

- `releaseChannel` is `stable`, or the public page is explicitly honest that the file is a utility/scout rather than a finished gameplay mod.
- Confidence is `mod-proven` for gameplay-changing mods.
- A controlled install session exists.
- A gameplay test session exists and confirms the promised behavior.
- Rollback or uninstall is documented and, where practical, tested.
- `manifest/mod.json`, `README.md`, and `CHANGELOG.md` are current.
- The package contains only public files needed for the mod.
- The README names every control, hotkey, console command, dashboard bridge command, risk level, install target, conflict, and uninstall step that applies.
- Save editing, hidden inventory mutation, item duplication, private-server advantage, and crash-prone broad runtime scans are absent from the public package.

Current local reality from `_analysis/windrose-mod-release-readiness-audit.md`: as of 2026-05-17, none of the migrated active mod folders is marked publishable. A contest candidate must either be a newly proven release or a promoted existing mod with fresh evidence.

Do not submit a `lab` or `candidate` build while describing it as a finished gameplay mod.

## What Kind Of Mod To Prioritize

For this contest, prefer a mod that is:

- visible quickly in screenshots or short video
- fun within the first few minutes of play
- original compared with current popular Windrose mods
- easy to describe in one sentence
- easy to uninstall
- narrow enough to test before the deadline
- packaged as a simple pak/IoStore mod if possible

Be cautious with UE4SS runtime mods unless the runtime path is already proven, bounded, and well documented. A UE4SS utility can still be public, but the contest scoring strongly rewards fun and visual impact, so a read-only scout is probably a weaker contest entry unless it gives players an immediately useful experience.

Avoid contest-submitting:

- save editors
- inventory or currency mutation tools
- broad runtime discovery scouts
- crash-prone prototypes
- dashboard-dependent local tools
- hidden multiplayer rule changes
- another author's work or a duplicate of an existing public mod

## May 17-18 Action Plan

1. Pick exactly one mod folder or one new release candidate.
2. Open a dedicated `[Publish]` chat using the starter at the bottom of this guide.
3. Re-read the mod README, manifest, changelog, latest session summary, and release audit row.
4. Classify the package type: `Mods` for pak-style files, or `UE4SS Mods` for UE4SS runtime files.
5. Fix only release-blocking issues: behavior proof, safety defaults, README clarity, changelog, package layout, and conflicts.
6. Build the zip and verify it has one top-level folder with no loose files at the archive root.
7. Install from the built package into a controlled Windrose test.
8. Record a gameplay session proving the exact public promise.
9. Test uninstall or document the rollback route clearly.
10. Prepare project-page copy, logo/avatar, screenshots, changelog, supported game version, and dependency/incompatibility notes.
11. Upload the file to CurseForge as early as possible.
12. Wait for the project/file to become live and available.
13. Submit the official contest form with the live CurseForge project URL.
14. Save a local submission record under the mod's `sessions/` or `notes/` folder.

## CurseForge Upload Requirements

For pak-style Windrose mods:

- In the Author Console, create a project for the Windrose game.
- Select class `Mods`.
- Upload a `.zip`.
- The zip must not contain loose files at its root.
- The zip root should contain one folder named after the mod.
- That folder must contain at least one `.pak`; `.utoc` and `.ucas` files are optional, but include them when the mod needs IoStore sidecars.

For UE4SS Windrose mods:

- In the Author Console, create a project for the Windrose game.
- Select class `UE4SS Mods`.
- Upload a `.zip`.
- The zip must not contain loose files at its root.
- The zip root should contain one folder named after the mod.
- That folder should contain the UE4SS mod files, such as Lua or DLL files.
- If the mod contains a DLL, CurseForge says it also needs an `enabled.txt` file in the mod folder.

Our local release archive should still include `mod.json`, `README.md`, and `CHANGELOG.md` inside the top-level mod folder so players can understand and remove the mod without chat history.

## Project Page Checklist

CurseForge moderation and players both need plain functional clarity. The project page should include:

- clear project name
- short summary that says what the mod actually does
- description with the concrete gameplay change, not vague hype
- install target: single-player client, listen-host, dedicated server, UE4SS runtime, or unverified
- supported Windrose game version or test date
- install instructions
- uninstall instructions
- known conflicts and incompatibilities
- dependencies or related projects, if any
- changelog for the uploaded file
- release type `Release` if the file should sync to the CurseForge app by default
- screenshots or video showing the actual mod outcome
- early-access warning when game updates may break the mod
- support/contact note that does not depend on private chat history

Because visual aesthetic is 30% of judging, use real in-game media when possible. A clean screenshot of the actual change is better than a decorative banner that does not prove the mod.

## Local Submission Record Template

Save this after the CurseForge upload and contest form submission:

```text
Contest submission record

Mod:
Technical ID:
Version:
Release channel:
Confidence:
CurseForge project URL:
CurseForge file URL:
CurseForge class: Mods / UE4SS Mods
Upload timestamp:
Live/approved timestamp:
Contest form submitted timestamp:
Author account checked: yes/no
Official rules reviewed: yes/no
Game version or test date:
Install session:
Gameplay session:
Rollback/uninstall proof:
Screenshots/video used:
Known risks listed publicly:
Dependencies/incompatibilities listed:
Notes:
```

## Dedicated Publish Chat Starter

Use this for the focused contest-publish pass:

```text
I'm working in:

C:\Users\Brian\OneDrive\Documents\Mod workbench

This chat is only for preparing one Windrose mod for the CurseForge May 18, 2026 contest.

Please first read:

- README.md
- _analysis/windrose-mod-workbench-doc-index.md
- _analysis/windrose-chat-starter-guide.md
- _analysis/windrose-community-mod-standard.md
- _analysis/windrose-mod-release-workflow.md
- _analysis/windrose-release-gate-checklist.md
- _analysis/windrose-mod-release-readiness-audit.md
- _analysis/windrose-ethical-modding-policy.md
- _analysis/windrose-curseforge-may-18-contest-publishing-guide.md
- the selected mod's README.md
- the selected mod's manifest/mod.json
- the selected mod's CHANGELOG.md
- the selected mod's latest session summary

Selected mod:
[mod folder here]

Goal:
Prepare the smallest honest public release candidate that can be published on CurseForge and submitted to the May 18 contest.

Please:
- decide whether the mod is publishable today
- identify release blockers before editing
- keep the work inside the selected mod folder unless a shared standards doc truly needs a small update
- do not publish, package, or describe lab-only behavior as stable
- verify package layout against CurseForge Windrose rules
- prepare project-page copy, changelog text, install/uninstall instructions, conflict notes, and a local submission record
```
