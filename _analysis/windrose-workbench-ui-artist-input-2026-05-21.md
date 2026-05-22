# Windrose Workbench UI Artist Input

Created: 2026-05-21

Evidence label: `project-contributor-input`

Purpose: translate Brian's first private artist-guided Workbench GUI concept into durable UI direction without committing raw private artwork.

## Contributor Input Record

- Contributor role: trusted private graphite artist/design consultant, Brian's wife.
- Date received: 2026-05-21.
- Source/artifact: `GUIdesignIdeaWMWB.png`, shared by Brian in chat from local Downloads.
- Permission/scope: use the concept for Windrose Mod Workbench design planning and implementation notes. Do not commit the raw image file or derived artwork unless Brian explicitly grants tracking permission later.
- Evidence boundary: this is design and usability input only. It does not prove runtime behavior, mod compatibility, package safety, or in-game functionality.

## Concept Summary

The sketch proposes a charming, workshop-like Workbench interface that can sit on top of the existing practical dashboard:

- A hideable top toolbar remains available for direct tab-style navigation.
- The toolbar's hidden or themed form can be represented as period-appropriate eyeglasses or goggles.
- Mods appear as books on or near a bench, with the selected mod able to open into a larger management surface.
- Current testing, next steps, and mod state can appear as charms, such as skulls or game-relevant smuggler charms.
- A possible animation shows a book coming down to the table and opening larger into the UI for managing that mod.

## Design Requirements

- Keep a direct control layer. The current tab navigation, plain labels, keyboard access, and dense workflow surfaces must remain available even if a themed view is added.
- Treat the themed interface as a friendly shell, not a replacement for evidence and safety controls.
- Make the Mod Shelf metaphor concrete: books represent mods, and opening a book selects a mod.
- Make the Next Test feature concrete: charms represent current test status, next route, risk, and proof state for the selected mod.
- Make Release Readiness visible as a truth/proof layer, such as tags, seals, notes, or margin marks attached to the open book.
- Use animation as orientation only. The book-opening motion should be short, optional, and disabled by reduced-motion settings.
- Preserve all information in text. No charm, book mark, icon, or sketch detail should be the only place a user can learn a status or action.
- Keep dangerous or crash-prone actions visually distinct from ordinary testing, and make safe defaults easier to see than risky commands.
- Use private contributor art as direction, not source artwork, until Brian explicitly chooses what can be tracked or published.

## Workbench Category Mapping

- Mod Shelf: books, shelf labels, active selection bookmark.
- Build And Package Bench: tools, folded plans, package tags, provenance labels.
- Install And Rollback: backup slips, restore tags, install receipts.
- Live Test Console: goggles or a focused inspection lens over commands and runtime status.
- Logs And Crash Notes: pinned notes, smudge-proof labels, warning ribbons.
- Discovery Tools: magnifier, field notes, indexed drawers, relationship strings.
- Release Readiness: wax seal, checklist stamp, proof ledger, conflict tags.
- Documentation / Truth Notes: margins, footnotes, clear reviewer notes, "How It Works" pages.

## Implementation Sequence

1. Preserve the existing functional dashboard as the default reliable surface.
2. Add a low-risk design prototype that groups the existing tabs into the workshop categories without changing backend behavior.
3. Prototype a selected-mod book/card that opens into the current Mods page information, including Next Test, Release Gate, conflicts, and install match.
4. Prototype charm-like status tokens for Next Test and Release Gate states with plain text labels and tooltips.
5. Add a hide/show or "goggles" affordance for switching between themed navigation and direct tab navigation.
6. Review the prototype with Brian and the design consultant before committing to a larger visual rewrite.

## Open Questions For The Artist

- Should the books look more like a library shelf, a shipboard ledger, or a maker's bench notebook pile?
- Which charm shapes feel right for next-test state, release proof, risk, and conflict without copying protected game art directly?
- Should the goggles feel like a top toolbar handle, a mode switch, or a persistent inspection lens?
- How much motion feels charming without slowing down repeated testing work?
- Which parts of the current dashboard should stay plain and utilitarian even inside the themed shell?
