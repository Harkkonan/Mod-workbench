# Pirate Treasure Delusion v0.57 Helmet Identity Crash

Date: 2026-05-20

Session label: `ptd_helmet_identity_v057`

Purpose:
Test whether the new `ptd helm` direct helmet identity scout could see a
helmet-only Conquistador setup without relying on the full armor-set
status/effect signal.

Setup:
- Throwaway character: Dandinn.
- Worn equipment: Conquistador helmet only, according to player report.
- PTD build loaded: `v0.57-helmet-identity-scout`.
- The direct helmet identity result was evidence-only and was not connected to
  the tooltip paint gate.

Command route observed:

```text
ptd ping
ptd cockpit
ptd session ptd_helmet_identity_v057
ptd helm
```

Runtime evidence:
- PTD loaded as `v0.57-helmet-identity-scout`.
- `ptd ping` and `ptd cockpit` completed.
- `ptd session ptd_helmet_identity_v057` completed.
- `ptd helm` logged `action=helmet-identity`.
- The last PTD marker before the crash was:
  `helmet-identity-equipment source=Equipment ... equipment=R5PlayerEquipment`.
- No `helmet identity scout end` marker was written.
- The dedicated PTD file log stopped at `action-begin` for
  `helmet-identity`, and the game log stopped at `running helmet-identity...`.

Result:
Fail. The direct live equipment property-walk shape is unsafe. The crash
occurred immediately after PTD reached the live `R5PlayerEquipment` object, so
the route must not be repeated as a normal scout.

Design decision:
- v0.57.1 disables `ptd helm` by default.
- `ptd helm` remains an accepted command only to log `disabled-after-crash`.
- The active paint gate remains the proven status/effect UI signal.
- Helmet-only trigger work must move back to static evidence, UI-only evidence,
  or another narrower method before any future promotion.

Safety:
- No save, inventory, item data, stack count, price, recipe, toolbar, or slot
  badge mutation was added.
- The crash risk is tied to direct live equipment property walking, not to the
  already-proven stop-after-first-paint tooltip route.
