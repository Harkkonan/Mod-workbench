# Windrose Project Task Tree

Created: 2026-05-18

Purpose: show the current Workbench and mod work as a visible tree of task
branches. This is a planning map, not proof that any branch is complete.

Sources used:

- `_analysis/windrose-mod-release-readiness-audit.md`
- `_analysis/windrose-workbench-implementation-backlog.md`
- `mods/*/manifest/mod.json`
- recent `mods/*/notes/*.md`

## Status Key

- `[NEXT]`: best next action if this branch is active.
- `[GATE]`: must pass before promotion or packaging.
- `[BLOCKED]`: do not build/release until missing evidence exists.
- `[OPTION]`: idea branch, not required for the current safe path.
- `[DEFER]`: preserved but not current work.

## High-Level Map

```mermaid
flowchart TD
  A["Windrose Mod Workbench Project"] --> B["Workbench foundation"]
  A --> C["Shared utility"]
  A --> D["Active scout/lab mods"]
  A --> E["Future idea branches"]

  B --> B1["Release gate and manifest validation"]
  B --> B2["Gameplay test-session flow"]
  B --> B3["Runtime install match verification"]
  B --> B4["Asset/name relationship library"]
  B --> B5["Bridge and marker validation"]

  C --> C1["ConsoleEnablerMod"]

  D --> D1["Pirate Treasure Delusion"]
  D --> D2["TradeNetwork"]
  D --> D3["Alpha Goat Project"]
  D --> D4["Every Ship Is A Whale"]
  D --> D5["Magnetic Loot Radius"]
  D --> D6["Follow The Ball"]
  D --> D7["Full Friendly Fire"]
  D --> D8["Boarding Completion Scout"]

  E --> E1["PTD lore/audio/theme expansion"]
  E --> E2["TradeNetwork full economy expansion"]
  E --> E3["Whale timed/corruption modes"]
```

## Best Focus Order

1. `[NEXT]` Finish the current Git checkpoint: decide when to push the two local
   commits already ahead of `origin/main`.
2. `[NEXT]` Pirate Treasure Delusion v0.53 smoke test, because it is installed
   and closest to a clean pass/fail result.
3. `[NEXT]` Update the release-readiness audit after the PTD smoke test, because
   it still names v0.51 as the latest PTD result.
4. `[NEXT]` Pick one lab mod to advance at a time: TradeNetwork, AlphaGoat,
   Whale, Magnetic Loot, Follow The Ball, or Full Friendly Fire.
5. `[NEXT]` Add Workbench validation that saves future time: runtime install
   match verification and bridge-marker validation.

## Workbench Foundation Tree

Branch count: 9 main branches remain.

```text
Workbench foundation
|-- [NEXT] Runtime install match verification
|   |-- compare selected source/stage files to installed UE4SS files
|   |-- warn before gameplay tests if installed main.lua/config/README are stale
|   `-- record restart/no-restart reason in session summaries
|-- [NEXT] Profile-owned log marker validation
|   |-- read runtimeMarkers, bridge profile, console prefix, command files
|   |-- compare README/config/manifest/dashboard allowlists
|   `-- warn when handoff patterns miss new mod markers
|-- [NEXT] Full gameplay test-session flow
|   |-- create gameplay session folder
|   |-- generate session.json and summary.md from template
|   |-- attach installed snapshot and copied log handoff
|   `-- record pass/fail/inconclusive/crash
|-- [GATE] Release validation
|   |-- validate manifest fields, files, README, CHANGELOG, uninstall rules
|   |-- block stable when confidence is below mod-proven
|   `-- warn on lab/risky runtime tools
|-- [GATE] File and sidecar validation
|   |-- validate pak/ucas/utoc families
|   |-- record sizes and hashes
|   `-- uninstall only manifest-listed files
|-- [GATE] Conflict detection
|   |-- compare pak basenames and cooked paths
|   |-- compare UE4SS mod folders and load-order prefixes
|   `-- show conflict severity from manifest metadata
|-- [GATE] Runtime safety validation
|   |-- detect startup mutation, loops, broad scans, static lookup
|   |-- require lab channel and kill switch for risky probes
|   `-- keep mobile commands read-only unless deliberately approved
|-- [GATE] Asset confidence tracking
|   |-- edit compact relationship records
|   |-- promote candidate -> linked -> runtime-confirmed -> mod-proven
|   `-- require linked session before mod-proven
`-- [OPTION] Character Editor Agent evidence panel
    |-- detect latest Agent report/health/fleet/worlds/diff outputs
    |-- show distilled facts only
    `-- keep raw save/account/preset data local-only
```

## Shared Utility Tree

### ConsoleEnablerMod

Remaining branches: 3.

```text
ConsoleEnablerMod
|-- [NEXT] Restart proof
|   |-- install utility with shared/UEHelpers
|   |-- restart Windrose
|   `-- prove Tilde/F10 opens the visible console
|-- [GATE] Utility package proof
|   |-- record installed files and enabled runtime entry
|   |-- prove uninstall/disable path
|   `-- update release-readiness audit from linked to runtime-confirmed if proof passes
`-- [DEFER] Gameplay changes
    `-- keep out of this utility; it should remain console-only
```

## Active Mod Trees

### Pirate Treasure Delusion

Current state: `scout`, `candidate`, installed v0.53 matches staged files.

Remaining branches: 6 current branches plus 3 optional idea branches.

```text
Pirate Treasure Delusion
|-- [NEXT] v0.53 lore smoke test
|   |-- run ptd cockpit
|   |-- run ptd config
|   |-- run ptd session v53_lore_smoke
|   |-- run ptd piastre and hover Piastre during the watch
|   |-- run ptd cockpit and ptd handoff
|   `-- copy/update logs for review
|-- [GATE] Confirm safe tooltip-only route
|   |-- currency_lore=loaded
|   |-- active theme count is at least 1
|   |-- display_paints > 0
|   |-- icon-count-paint skipped reason=disabled
|   |-- no_inventory_writes=true
|   `-- no crash
|-- [NEXT] Update release audit after smoke test
|   `-- replace stale v0.51 latest-result wording with v0.53 result
|-- [GATE] Package scout build only after smoke pass
|   |-- keep ENABLE_ICON_COUNT_PAINT=false
|   |-- include config/theme docs
|   `-- prove install/uninstall/restart route
|-- [OPTION] Head-slot gating
|   |-- choose exactly one head-slot item
|   |-- prove stable worn-item signal
|   `-- gate tooltip paint only after runtime evidence
|-- [OPTION] Narrow slot badge selector
|   |-- do not re-enable old v0.51 path
|   |-- design a new selector from fresh evidence
|   `-- test in a throwaway lab pass
|-- [OPTION] Drowned Merchant integration
|   |-- prove market state file input
|   |-- test rare/active/opening/ending message priority
|   `-- document companion mod contract
`-- [OPTION] Audio/lore expansion
    |-- prove harmless placeholder sound trigger first
    `-- keep after v0.53 text safety proof
```

### TradeNetwork

Current state: `lab`, `candidate`, economy package blocked; visual helper is
only a lab proof.

Remaining branches: 10 before any real economy package.

```text
TradeNetwork
|-- [NEXT] Choose the first tiny economy proof target
|   `-- current best candidate: Trade Outpost clay route
|-- [BLOCKED] Targeted export or inspection needed
|   |-- recipe: DA_RD_CID_TradeOutpost_ClayT01_01
|   |-- item: DA_CID_TradeOutpost_ClayT01
|   |-- loot table: DA_LT_TradeOutpost_ClayT01
|   |-- trade contact/resources assets
|   `-- Piastre/Guinea comparison recipe/item assets
|-- [GATE] Prove complete purchase chain
|   |-- visible market route
|   |-- owning permit or contract
|   |-- existing row to replace
|   |-- original sold item and replacement sold item
|   |-- price field and currency item
|   |-- output quantity/package field
|   |-- unlock/progression field
|   |-- source inventory and output inventory group
|   `-- host/server authority
|-- [GATE] Runtime scout pass
|   |-- install only TradeNetworkScout as lab helper
|   |-- run F5/F6/F7 with trade UI open
|   |-- stop with F8 if noisy
|   `-- review logs before building
|-- [GATE] First cooked-data package
|   |-- replace one existing row only
|   |-- list every staged file in manifest
|   `-- keep no save mutation and no Character Editor writes
|-- [GATE] Gameplay purchase proof
|   |-- item appears at intended price/quantity
|   |-- duplicate currency stack behavior recorded
|   |-- ship inventory unchanged unless route proves otherwise
|   |-- save/reload survives
|   `-- uninstall restores vanilla future behavior
|-- [OPTION] Drowned merchant visual helper
|   |-- test resources, food, animals booth commands separately
|   |-- prove mesh-step begin/end and no crash
|   `-- keep visual mutation separate from economy package
|-- [OPTION] Expand resources
|   `-- only after first row proof
|-- [OPTION] Expand animal products and food
|   `-- only after resource route is proven
`-- [OPTION] Hybrid route
    `-- use only if cooked data cannot cover final behavior
```

### Alpha Goat Project

Current state: `lab`, `candidate`, not installable, package not ready.

Remaining branches: 7.

```text
Alpha Goat Project
|-- [NEXT] Keep UE4SS v003 as deprecated local evidence only
|-- [NEXT] Create a clean source-only cooked-data target spec
|   |-- strength: CT_CharactersAttributes goat rows
|   |-- aggression: goat AIPawn/Agent params
|   |-- damage: GoatM/GoatMega melee damage params
|   `-- population: Highland H02 goat spawner foliage last
|-- [BLOCKED] Prove cooked asset editing/repacking route
|   |-- UnrealPak path is known
|   |-- IoStore module path is known
|   `-- no v004 package until cooked edit route works
|-- [GATE] First tiny build
|   `-- strength-only goat row change
|-- [GATE] Local gameplay proof
|   |-- new goats differ as expected
|   |-- existing versus respawned behavior recorded
|   `-- uninstall returns future spawns to vanilla
|-- [GATE] Dedicated-server proof
|   |-- server starts with pak/iostore
|   |-- client joins
|   |-- no client runtime files required
|   `-- removal does not corrupt save/world
`-- [OPTION] Population expansion
    `-- do last because world generation risk is highest
```

### Every Ship Is A Whale

Current state: `lab`, `candidate`, runtime path active; cooked-pak route
deferred as negative evidence.

Remaining branches: 7 current branches plus 2 optional idea branches.

```text
Every Ship Is A Whale
|-- [NEXT] Test v010 guarded UI currency correlation
|   |-- keep ENABLE_DEEP_DISCOVERY=false
|   |-- keep ENABLE_STATIC_PIASTRE_LOOKUP=false
|   |-- hover Piastre or Guinea
|   `-- run whale ui
|-- [GATE] Prove one believable player/default Piastre slot
|   |-- not ship inventory
|   |-- not action slot
|   |-- not unrelated txt_ItemAmount widget
|   `-- no ambiguous matches
|-- [GATE] Host-side armed reward test
|   |-- arm only before crew quota completes
|   |-- avoid other Piastre changes while armed
|   |-- prove REWARD-DETECTED
|   |-- prove grant-success
|   `-- visible payout matches expected multiplier
|-- [GATE] Uninstall/rollback proof
|   `-- no repeated grant or stuck armed state
|-- [DEFER] Cooked-pak boarding table route
|   |-- keep ignored build helper/spec/stage files local-only
|   `-- revisit only with a dedicated cooked-data authority review
|-- [OPTION] Better boarding authority hook
|   `-- use Boarding Completion Scout findings if inventory monitor fails
|-- [OPTION] Timed/corruption modes
|   |-- discover world-time fields
|   |-- discover corruption fields
|   `-- test potion/use events separately
`-- [GATE] Package only after host proof
```

### Magnetic Loot Radius

Current state: `historical`, `superseded`; merged into Follow the Ball v002 on 2026-05-22.

Remaining branches: 3.

```text
Magnetic Loot Radius
|-- [DONE] Runtime cockpit moved into WR_FollowTheBall_v001
|-- [RETIRED] Standalone magloot install route
|   `-- do not run alongside merged Follow the Ball tests
|-- [CARRIED] MagnetRadius proof now uses ball magnet-* commands
|   |-- ball magnet-report after world load
|   |-- ball magnet-tests
|   |-- desktop-confirm one apply/next/test step
|   `-- ball magnet-mark <radius-result> after visible attempts
|-- [GATE] Pass criteria in Follow the Ball v002
|   |-- magnet-pass-summary has magnet_readable > 0
|   |-- magnet_changed > 0 or magnet_already > 0
|   |-- visible pickup distance observation recorded
|   `-- CustomInteractDistance remains separate
`-- [OPTION] PAK override route
    `-- revisit only if runtime write route fails
```

### Follow The Ball

Current state: `lab`, `candidate`, v002 merged magnet cockpit prepared; dropped item actor class and MagnetRadius runtime effect unresolved.

Remaining branches: 9.

```text
Follow The Ball
|-- [NEXT] Restart Windrose and prove v002 loaded
|-- [NEXT] Run ball magnet-report after world load
|   `-- prove MagnetRadius is readable without startup writes
|-- [GATE] In-session radius ladder
|   |-- ball magnet-tests
|   |-- ball magnet-session <label>
|   |-- ball magnet-apply or ball magnet-next for one controlled step
|   `-- ball magnet-mark <radius-result> after visible attempts
|-- [NEXT] Pick one visual target test scene
|   `-- Galen or boar is safer than unresolved JohnDoe
|-- [NEXT] Run ball targets and choose target with F8 or ball target
|-- [NEXT] Drop one goat horn near player
|-- [GATE] Identify dropped item actor
|   |-- run ball report
|   |-- look for goat horn or pickup-looking candidate
|   `-- keep broad actor fallback disabled unless quiet-scene test approves it
|-- [GATE] Movement proof
|   |-- arm briefly
|   |-- pull-tick moved > 0
|   |-- item visibly moves toward target
|   `-- no physics/server snapback
`-- [OPTION] Multiplayer/listen-host proof
    `-- only after local movement proof
```

### Full Friendly Fire

Current state: `lab`, `candidate`, runtime mutation candidate.

Remaining branches: 5.

```text
Full Friendly Fire
|-- [NEXT] Throwaway-world F7 test
|-- [GATE] Test target families separately
|   |-- friendly/player crew character
|   |-- player-owned ship hull/component
|   |-- player-built wall/floor/station/dockyard
|   `-- optional friendly cannon/ship weapon case
|-- [GATE] Damage-layer proof
|   |-- bCanBeDamaged or PVP-style flags applied
|   |-- damage event reaches Windrose layer
|   `-- friendly target actually takes damage
|-- [BLOCKED] If no damage happens
|   `-- find team/faction/damage validation gate before adding mutation
`-- [GATE] Rollback and safety proof
    `-- no testing outside backup/throwaway world
```

### Boarding Completion Scout

Current state: `scout`, `candidate`, read-only v004 pending gameplay test.

Remaining branches: 4.

```text
Boarding Completion Scout
|-- [NEXT] Run one current boarding gameplay session
|-- [GATE] Capture scenario/reward markers
|   |-- scenario end/event calls
|   |-- inventory reward business rules
|   `-- boarding completion timing
|-- [GATE] Summarize results into sessions/
|   `-- mark useful hooks for Whale or future reward mods
`-- [OPTION] Promote confidence
    `-- only if current gameplay evidence is clean and bounded
```

## Cross-Mod Release Gate

No current mod should be called public/stable yet from the current audit.

To promote any mod, complete this common path:

```text
Mod promotion path
|-- source/stage/install files match
|-- manifest lists every staged/installable file
|-- install session proves copy, enable, backup, and uninstall/disable path
|-- gameplay session proves expected behavior or scout evidence
|-- log handoff includes the markers Codex needs
|-- known risks are still accurate
|-- release-readiness audit is updated
`-- only then consider package/publish work
```

## Current Short List

If choosing what to do next, use this queue:

1. Push or deliberately hold the two local commits.
2. Run PTD v0.53 lore smoke test.
3. Update PTD status in the release-readiness audit.
4. Add Workbench runtime install match verification.
5. Pick exactly one lab mod to advance:
   - TradeNetwork for vendor/economy path.
   - AlphaGoat for cooked-data server-friendly route.
   - Whale for boarding reward money route.
   - Magnetic Loot Radius for pickup convenience.
   - Follow The Ball for item movement.
   - Full Friendly Fire for risky combat mutation.
