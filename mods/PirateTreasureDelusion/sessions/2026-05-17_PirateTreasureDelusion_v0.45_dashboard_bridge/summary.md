# Pirate Treasure Delusion v0.45 Dashboard Bridge

Date: 2026-05-16 local / 2026-05-17 UTC

## Reason

The in-game console is now useful, but it still requires manual typing inside
Windrose. The Workbench dashboard needs a safe way to ask the loaded PTD runtime
for status, cockpit, goals, and handoff output without injecting keystrokes or
opening unstable live UI scans from outside the game.

## Change

`v0.45-dashboard-bridge` adds a file-backed command bridge:

```text
Scripts\dashboard-command.txt
Scripts\dashboard-command-ack.txt
```

The dashboard writes one command envelope. PTD polls the file, validates the
command against a small allowlist, executes it through the same `ptd` console
dispatcher, then writes an acknowledgement with status and captured output.

Allowed commands:

```text
ptd help
ptd ping
ptd cockpit
ptd now
ptd awesome
ptd next
ptd goals
ptd route
ptd session <safe-label>
ptd mark <safe-label>
ptd handoff
ptd status
ptd config
ptd safe
```

Live UI action commands such as `ptd paint`, `ptd equipment`, `ptd panel`,
`ptd effects`, and `ptd classes` are rejected by default.

## First Smoke Test

Install `v0.45-dashboard-bridge`, restart Windrose, then use Workbench
Logs > Game Console Bridge:

```text
ptd cockpit
ptd session dashboard_bridge
ptd status
ptd handoff
```

The pass is successful if the dashboard receives `ok` acknowledgements and the
UE4SS/PTD logs contain `dashboard-bridge watching`, `dashboard-bridge
command-received`, and `dashboard-bridge command-ack` markers with no new crash
dump.
