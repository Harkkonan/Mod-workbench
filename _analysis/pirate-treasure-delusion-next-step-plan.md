# Pirate Treasure Delusion Next Step Plan

Date: 2026-05-19

Current goal: prove the `v0.55-trigger-gated-tooltip-paint` blocked path when
the Conquistador trigger signal is absent.

## Current State

PTD v0.55 is already implemented and installed as the current staged runtime
build. The installed `main.lua` hash matches the staged `main.lua`, so this
test does not need a rebuild or reinstall before launch.

Confirmed evidence:

- Allowed path passed on Dandinn with Conquistador observed.
- `ptd guinea` completed 15/15 gated display-only paint ticks.
- The slot badge painter stayed disabled.
- No save, inventory, item data, stack count, price, recipe, or slot badge
  mutation was added.

Remaining proof gap:

- Blocked path after the Conquistador trigger signal is absent.

## Important Test Rule

The current gate uses refreshed Character Info status-row evidence, not a
direct worn-helmet object read. A true blocked pass needs the
`Conquistador`/`Bulwark` status signal to disappear after the test setup.

For the clean blocked pass, remove Conquistador's Helmet and, if needed, remove
enough other Conquistador armor pieces so the Character Info effects screen no
longer shows the Conquistador/Bulwark signal.

If `ptd effects` still observes the signal after the helmet is removed, stop and
record that as useful evidence: the current trigger is status-signal based, not
strictly helmet-slot based. Then remove the remaining set pieces or switch to a
plain non-Conquistador setup before trying the blocked command.

## Recommended Setup

- Use the throwaway character Dandinn.
- Remove Conquistador's Helmet before the run.
- Prefer a plain non-Conquistador head item or no head item.
- Prefer removing all Conquistador armor pieces for the first blocked proof.
- Restart Windrose before the test if practical, so the Lua runtime state starts
  clean instead of carrying an earlier `trigger_observed=true`.

## In-Game Command Route

Run these after loading Dandinn with the no-trigger setup:

```text
ptd stop
ptd ping
ptd session dandinn_v055_blocked_no_helmet
ptd now
ptd triggers
```

Open Character Info / status effects, then run:

```text
ptd effects
ptd triggers
```

Expected before continuing:

```text
trigger-observed ... observed=false
paint_gate required=true state=blocked allowed=false reason=trigger-not-observed
```

Then open inventory/currency, hover Guinea if available, and run:

```text
ptd guinea
ptd now
ptd handoff
```

Use Workbench Logs > Copy + Prepare Analysis after the handoff.

## Pass Markers

The blocked pass is good if the log shows:

- PTD loaded `v0.55-trigger-gated-tooltip-paint`.
- `ptd ping` returned `pong`.
- `ptd effects` completed without Lua errors.
- `trigger-observed source=status-effect-ui target=conquistador_helmet observed=false`.
- `ptd triggers` reported `paint_gate required=true state=blocked allowed=false reason=trigger-not-observed`.
- `ptd guinea` refused to arm and logged `blocked-trigger-gate`.
- The block logged `display-paint skipped reason=trigger-gate-blocked`.
- The block logged `icon-count-paint skipped reason=trigger-gate-blocked`.
- No new `target-tooltip-root` or `display-paint result=ok` lines appear after
  the blocked command in the same session.

## Stop Conditions

Stop and do not call the blocked pass complete if:

- `ptd effects` still observes `Conquistador` or `Bulwark`.
- `ptd triggers` reports `state=allowed`.
- `ptd guinea`, `ptd piastre`, or `ptd paint` arms/runs instead of blocking.
- A Lua error, fatal error, unhandled exception, or crash appears.

## After The User Runs It

After Copy + Prepare Analysis, update PTD evidence only:

- Add a session summary under `mods/PirateTreasureDelusion/sessions/`.
- Update PTD README latest finding/current evidence gate.
- Update PTD changelog.
- Update root and manifest `mod.json` test session entries and known risk.

Do not change the runtime code unless the blocked test reveals stale-state,
status-signal, or command-routing behavior that needs a fix.
