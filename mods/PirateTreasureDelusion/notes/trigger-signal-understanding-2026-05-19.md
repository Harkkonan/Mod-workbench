# PTD Trigger Signal Understanding

Date: 2026-05-19

Status: design and interpretation note.

## Why This Note Exists

The v0.55 blocked/no-helmet test exposed a wording trap in the PTD logs:

```text
trigger target=conquistador_helmet observed=false source=status-effect-ui status=<none>
```

This can sound like PTD directly checked the equipped head slot and proved the
Conquistador helmet was absent. That is not what v0.55 currently proves.

## Current v0.55 Meaning

- `target=conquistador_helmet` is the active trigger registry label.
- `observed=false` means the latest status/effects UI scan did not find the
  configured Conquistador/Bulwark signal.
- `source=status-effect-ui` means the evidence came from visible status/effect
  UI text, not a direct equipment-slot object.
- `status=<none>` and `description=<none>` mean no matching status row or
  description was found during that scan.
- `require_for_paint=true` means tooltip paint is blocked unless the configured
  trigger observation is true.

So the current gate is:

```text
status/effects UI shows the Conquistador/Bulwark signal -> allow paint
```

It is not yet:

```text
one specific equipped head item is present -> allow paint
```

## Design Consequence

The current Conquistador status signal is useful proof that tooltip paint can be
gated by observed game state, but it is not the final ideal trigger. The
Conquistador/Bulwark signal depends on set-bonus behavior, so a player may need
multiple Conquistador armor pieces before the status appears.

## 2026-05-20 Set-Bonus Clarification

During the v0.58 connected-lore testing, the project owner confirmed the
visible status rows are tiered armor-set effects, not direct helmet identity:

- `Conquistador` with the damage-resistance description can occur with at least
  two Conquistador armor pieces.
- `Bulwark` with the "first few hits" style description occurs with at least
  four Conquistador armor pieces.
- If `Bulwark` is present, the lower Conquistador status can also be present,
  because the player is wearing enough set pieces to satisfy both tiers.
- Seeing either row in `ptd triggers` / `ptd effects` does not prove PTD found
  the equipped Conquistador helmet. It proves the status/effects UI exposed a
  Conquistador-set signal.

This reinforces the current interpretation: the v0.55-v0.58 trigger route is a
safe status-effect UI gate, while helmet-only behavior still needs a separate
direct equipment, static asset, save/editor, or custom status route.

## 2026-05-20 Status UI Timing Observation

The project owner observed that Conquistador armor-set statuses do not always
appear instantly after equipping pieces from inventory. After equipping the set,
the Character Effects screen can take a couple of seconds before the status rows
appear. The combat HUD status icon area can also show `Bulwark` only after the
Character Effects page has been opened.

Interpretation for future tests:

- status/effect evidence may be lazy, delayed, or UI-primed rather than an
  immediate direct reflection of the equipment slot.
- opening the Character Effects page can change what status evidence is visible
  to PTD and to the player.
- blocked helmet-only tests should avoid opening Character Effects and should
  avoid `ptd effects`, because either action may refresh or prime the
  status/effect signal.
- allowed status/effect tests should deliberately open Character Effects, wait a
  couple seconds if needed, then run `ptd effects` so the timing is controlled.

Future PTD trigger work should separate these cases:

- status-signal gate: useful proof path and possible optional route.
- direct equipment identity gate: better for a single helmet, mask, hat, or
  other item that should unlock the delusion by itself.
- custom item/status route: bigger future work, where a specific item such as
  Mask of the First Navigator could grant its own status effect or delusion
  signal without requiring a Conquistador armor set.

## User Experience Note

The project owner described the research experience as something like fanning a
fine comb or another dense collection of fibers so each one visibly separates.
It feels like the signal separation goes on toward infinity, but the visible
moment only lasts a few seconds.

Keep that image in mind when explaining PTD trigger work. The job is to separate
overlapping fibers of evidence:

- visible item name
- equipped slot identity
- status effect text
- item data asset path
- UI widget text
- tooltip paint behavior

The next useful fiber to isolate is direct equipment identity, because v0.55 has
already isolated the status/effects UI signal.
