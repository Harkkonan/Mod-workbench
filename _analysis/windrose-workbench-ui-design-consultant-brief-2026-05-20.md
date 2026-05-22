# Windrose Workbench UI Design Consultant Brief

Created: 2026-05-20

Evidence label: `project-contributor-input`

Purpose: record the current Workbench UI design direction and how to handle input from an invited private graphite artist/design consultant.

## Current Status

Brian plans to bring in a trusted private graphite artist as a Workbench UI design consultant. Treat future sketches, annotations, critiques, and design preferences from this contributor as `project-contributor-input`, not as public internet research or anonymous community advice.

Do not commit raw private artwork, personal notes, photos, or source files unless Brian explicitly says they are meant to be tracked. Distill the design decisions into notes, UI requirements, or implementation tasks when possible.

First contributor concept captured: `_analysis/windrose-workbench-ui-artist-input-2026-05-21.md`. The raw PNG stays outside Git by default; the tracked note records the books, charms, goggles, and workbench-table direction as requirements.

## Design Goal

The Workbench should feel like a careful maker's bench for Windrose modding: organized, understandable, reversible, and honest about risk. It should not feel like a hidden-power tool or a hacker console. The visual language can borrow from workshop benches, field journals, cartography, shipwright tools, labeled drawers, proof notes, and safety tags.

The first artist-guided concept adds a stronger navigation metaphor: mods as books, selected-mod testing status as charms, and a hideable direct toolbar represented through period-appropriate eyeglasses or goggles. This should remain a parallel design layer over the reliable dashboard workflows, not a reason to hide safety-critical controls.

The design should help a newer modder understand what is happening without needing chat history or expert Unreal knowledge.

## Workbench Function Categories

Use these plain-language categories when explaining the Workbench to the artist or translating sketches into UI:

- Mod Shelf: where mods are listed, opened, enabled, disabled, installed, and removed.
- Build And Package Bench: where mod files are prepared into game-usable layouts or packages.
- Install And Rollback: where installs, backups, restore points, and removals are managed.
- Live Test Console: where safe console commands, dashboard bridge actions, and runtime status live.
- Logs And Crash Notes: where UE4SS logs, game logs, crash clues, and test results are reviewed.
- Discovery Tools: where game objects, assets, names, and relationships are investigated.
- Release Readiness: where safety, documentation, test proof, conflicts, and publishability are checked.
- Documentation / Truth Notes: where `How It Works`, reviewer notes, risks, and evidence are kept understandable.

## How To Bring Contributor Input Into A Chat

When Brian brings in feedback from a real person, use this shape so future Codex chats can tell it apart from public web research:

```text
Contributor input:
- Evidence label: project-contributor-input
- Contributor role:
- Date received:
- Source/artifact:
- Permission/scope:
- Exact input or summary:
- Project impact:
- Open questions:
```

Use the person's role unless their name is necessary and Brian has clearly said it is okay to record. If the input is from a sketch, describe the design decision rather than copying or committing the artwork by default.

## Evidence Boundary

`project-contributor-input` can support:

- visual direction
- usability feedback
- player/modder intuition
- accessibility or readability concerns
- workflow labels and grouping
- release-page clarity
- author intent and values

It does not prove:

- that a mod works in game
- that a package loads
- that a runtime scan is safe
- that a public compatibility claim is true
- that an asset path or Unreal class is correct

Those still need `local-confirmed`, `official-source`, `community-claim`, or `unverified` labels as appropriate.
