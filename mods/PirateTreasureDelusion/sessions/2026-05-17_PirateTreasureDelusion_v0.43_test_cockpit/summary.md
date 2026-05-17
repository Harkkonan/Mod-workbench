# Pirate Treasure Delusion v0.43 Test Cockpit

Date: 2026-05-16 local / 2026-05-17 UTC

## Reason

After the in-game console commands proved usable and the v0.42 shallow effects
path passed without another crash, the next improvement was to make the console
tell the tester what matters now instead of relying on memory or a separate
checklist.

## Change

`v0.43-test-cockpit` adds:

```text
ptd cockpit
ptd now
ptd awesome
ptd next
```

The command prints the loaded build, enabled UE4SS mods, safety state, last
captured evidence, known companion-mod context, and the next best commands for
the current run. `ptd handoff` also writes `console-cockpit` markers so the
Workbench log handoff preserves that state.

## First Smoke Test

Install `v0.43-test-cockpit`, restart Windrose, open the console, and run:

```text
ptd cockpit
ptd session cockpit_smoke
ptd ping
ptd goals
ptd effects
ptd cockpit
ptd handoff
```

The pass is successful if `ptd cockpit` prints `PTD test cockpit`, includes the
enabled mod list and safety settings, and the copied handoff captures
`console-cockpit` lines with no new crash dump.

## Result

The v0.43 cockpit smoke test passed in-game:

```text
loaded v0.43-test-cockpit
console-cockpit PTD test cockpit:
console-event kind=session session=cockpit_smoke
console-event kind=command-end command=ping result=pong
console-goals Enabled UE4SS mods: ConsoleEnablerMod, PirateTreasureDelusion, WR_EveryShipIsAWhale
status-effect-ui-class class=TextBlock scanned=451 matched=3 reports=3
status-effect-row 01 ... Hunger
status-effect-row 02 ... Bulwark
status-row-field-scout skipped reason=disabled-after-crash
status-buff-widget-scout skipped reason=disabled-after-crash
console-handoff session=cockpit_smoke last_action=status-effects last_result=effect_reports=3_rows=2
```

No newer UE4SS crash dump appeared after the existing v0.41
`crash_2026_05_16_19_43_28.7402555.dmp`.

One cockpit display bug was found: because the config values are strings,
v0.43 printed `effects_deep_probes=true` even though row-field, buff-widget,
and struct probes were disabled. v0.44 fixes that cockpit safety wording.
