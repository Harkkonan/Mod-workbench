# Windrose Workbench UI Artist Input

Created: 2026-05-21

Updated: 2026-05-22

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
- Let each mod choose a quest charm once the Workbench has a charm catalog. The selected charm should express the mod's quest, theme, or current proof route while the text label still explains the status.
- Make Release Readiness visible as a truth/proof layer, such as tags, seals, notes, or margin marks attached to the open book.
- Use animation as orientation only. The book-opening motion should be short, optional, and disabled by reduced-motion settings.
- Let critical safety warnings change the goggles/eyeglasses affordance into an attention state, such as a red/amber lens tint, subtle pulse, or warning mark, so the user knows the direct control layer needs review.
- Preserve all information in text. No charm, book mark, icon, or sketch detail should be the only place a user can learn a status or action.
- Keep dangerous or crash-prone actions visually distinct from ordinary testing, and make safe defaults easier to see than risky commands.
- Use private contributor art as direction, not source artwork, until Brian explicitly chooses what can be tracked or published.

## Charm Catalog And Per-Mod Choice

The Workshop View should support a charm catalog and a per-mod quest charm assignment.

- Charm entries should have stable IDs, display names, plain-language meanings, visual notes, source type, permission notes, and accessibility labels.
- Suggested source types: `workbench-original`, `artist-variant`, `game-inspired-reference`, `placeholder`, and `unverified`.
- Do not copy protected in-game charm art into Git or release assets unless Brian explicitly records permission and scope. Until then, game charms can inspire categories, names, or rough shapes, but tracked Workbench art should be original or clearly placeholder.
- Per-mod selection can start as `workbenchUi.questCharmId` in `manifest/mod.json` when the choice is part of the durable mod identity.
- Private or experimental choices can live in local Workbench settings first, especially while Brian and the design consultant are trying variants.
- The selected charm should be visible near the opened book, Next Test route, and Release Gate summary.
- Every charm must have a text label and tooltip so the UI remains understandable without knowing the icon.
- If a selected charm is missing, untrusted, or private-only, fall back to a neutral placeholder charm and show the mod's text status.

## Attention Goggles

The goggles/eyeglasses affordance should double as a global safety attention indicator for the Workshop View.

- Trigger it only from high-confidence Workbench safety signals, such as Release Gate blockers, Before Test blockers, local-only sweep errors, stale installed runtime files, pending command/ack problems, crash-prone scan configuration, or save/server-risk warnings.
- Use severity states instead of a single alarm: neutral, caution, critical, and blocked.
- For critical or blocked states, the goggles may tint, glow, pulse, or briefly flash to draw attention.
- Avoid continuous fast flashing. Respect reduced-motion settings and provide a non-animated warning mark when motion is disabled.
- Never rely on motion or color alone. The goggles state must expose a text label, tooltip, and click/keyboard route to the exact warning list.
- The indicator should clear only when the underlying Workbench warning clears or the user intentionally accepts a lab-only risk for the current session.
- Do not use this signal for ordinary informational notes; otherwise users will learn to ignore it.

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
5. Add a small charm catalog prototype with placeholder/original charms and let each selected mod choose one quest charm.
6. Add a hide/show or "goggles" affordance for switching between themed navigation and direct tab navigation.
7. Wire critical safety/blocker states into the goggles attention state with reduced-motion and text fallback.
8. Review the prototype with Brian and the design consultant before committing to a larger visual rewrite.

## Open Questions For The Artist

- Should the books look more like a library shelf, a shipboard ledger, or a maker's bench notebook pile?
- Which charm shapes feel right for next-test state, release proof, risk, and conflict without copying protected game art directly?
- Which charms should be per-mod quest identity charms, and which should remain status charms controlled by Workbench evidence?
- Which in-game charm ideas should become original Workbench variants rather than direct visual copies?
- Should the goggles feel like a top toolbar handle, a mode switch, or a persistent inspection lens?
- When a safety warning is critical, should the goggles read more like cracked glass, tinted lenses, a warning ribbon, or a small stamped mark?
- How much motion feels charming without slowing down repeated testing work?
- Which parts of the current dashboard should stay plain and utilitarian even inside the themed shell?
