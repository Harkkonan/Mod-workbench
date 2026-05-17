# Pirate Treasure Delusion v0.44 Cockpit Safety Truth

Date: 2026-05-16 local / 2026-05-17 UTC

## Reason

The v0.43 cockpit smoke test passed, but the cockpit safety line was misleading:
it printed `effects_deep_probes=true` while the actual row-field, buff-widget,
and struct effects probes were disabled.

## Change

`v0.44-cockpit-safety-truth` keeps the same in-game console workflow and fixes
the cockpit safety summary.

Expected cockpit safety line:

```text
Safety: no inventory/save mutation; effects_mode=shallow-safe row_fields=false buff_widgets=false struct_probe=false
```

The change only affects reporting. It does not add inventory mutation, save
mutation, automatic triggers, or deeper effects probing.

## Next Smoke Test

Install `v0.44-cockpit-safety-truth`, restart Windrose, open the console, and
run:

```text
ptd cockpit
ptd session cockpit_safety_truth
ptd effects
ptd cockpit
ptd handoff
```

Pass if the cockpit reports `effects_mode=shallow-safe`, `ptd effects` still
reports shallow `status-effect-row` evidence, the skip markers remain present,
and no new crash dump appears.
