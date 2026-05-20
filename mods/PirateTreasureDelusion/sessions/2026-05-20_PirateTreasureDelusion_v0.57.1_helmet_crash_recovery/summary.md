# Pirate Treasure Delusion v0.57.1 Helmet Crash Recovery

Date: 2026-05-20

Session label: `ptd_v0571_helm_crash_recovery`

Purpose:
Prove that the patched PTD build loads after the v0.57 `ptd helm` crash and
that the command surface now guides testing away from the unsafe direct
equipment property walk.

Setup:
- PTD build loaded: `v0.57.1-helmet-scout-disabled`.
- Windrose and UE4SS restarted after installing the patched build.
- `ptd helm` was not run for evidence.
- No inventory, save, item data, stack count, price, recipe, toolbar, or slot
  badge mutation was part of this pass.

Command route observed:

```text
ptd ping
ptd cockpit
ptd session ptd_v0571_helm_crash_recovery
ptd triggers
ptd handoff
```

Runtime evidence:
- PTD loaded as `v0.57.1-helmet-scout-disabled`.
- Startup marker included `helmet_identity_scout=false` and
  `helmet_identity_disabled_after_crash=true`.
- `ptd ping` completed with `result=pong`.
- `ptd cockpit` completed and listed `skip ptd helm; it is disabled after the
  v0.57 crash` as the next guidance.
- `ptd triggers` completed without running direct equipment identity:
  `helmet_identity observed=false ... result=not-run gated_for_paint=false`.
- The paint gate remained blocked because no status/effect trigger refresh was
  run in this recovery pass:
  `paint_gate required=true state=blocked allowed=false
  reason=trigger-not-observed`.
- `ptd handoff` completed with `result=ready`.
- The process stayed running after the command route.

Result:
Pass. v0.57.1 is the safe recovery build for the v0.57 direct helmet crash. It
loads, reports the disabled helmet scout posture, keeps the proven
status/effect paint gate, and completes the recovery command route.

Design decision:
- Keep direct live equipment property walking retired.
- Continue using the status/effect UI route for the current paint gate.
- Investigate helmet-only activation from static evidence or UI-only evidence
  before any future trigger promotion.
