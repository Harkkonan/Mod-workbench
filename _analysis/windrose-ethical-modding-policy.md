# Ethical Modding Policy For Windrose Work

Created: 2026-05-14
Imported into this workspace: 2026-05-15
Last updated: 2026-05-23

This policy is for Windrose mod research, tooling, pak experiments, runtime scouts, and Workbench features.

## Ethical North Star

The cleanest ethical position is: learn the letter, respect the purpose, document your reasoning, and don't use ambiguity as camouflage for harm.

For this project, that means Brian and the Workbench should keep asking what the game rules, platform rules, community norms, and other players' expectations are trying to protect, not only what a tool technically allows. If a modding route depends on a loophole, unclear permission, hidden multiplayer effect, unsafe save mutation, or another author's work in a way that would be hard to explain plainly, it does not belong in the normal pipeline.

## Core Boundary

Windrose mods and tools should support single-player, private co-op, or host-controlled sessions where the people playing understand what is installed.

Do not build, package, or describe tools for:

- public-server advantage
- bypassing anti-cheat or authentication
- unlocking paid or restricted content
- hidden multiplayer changes
- item duplication or economy abuse
- damaging saves or making changes that cannot be reversed

## Consent

Gameplay-affecting mods should be visible to everyone affected by them.

For hosted or co-op play:

- the host should know exactly which paks and runtime tools are installed
- other players should be told when gameplay rules are changed
- published descriptions should state whether the mod affects multiplayer behavior

## Preferred Modding Routes

Prefer safer, inspectable routes:

- data/pak overrides for gameplay tuning
- read-only UE4SS scouts for discovery
- UI-only changes for presentation experiments
- Workbench tools for install, evidence export, and log review

Use runtime gameplay mutation only when:

- a read-only scout has already found the target
- the build is clearly labeled as mutating
- the change has a disable/removal path
- the behavior is tested in a private/local environment

Console and dashboard command access:

- Treat visible console access as a local testing convenience, not a permission system.
- Do not publish server/community mod packs that expose inventory, economy, progression, save, duplication, spawning, or authority commands through the visible console or bridge.
- Keep Workbench-routed `mutating-lab` commands desktop-confirmed and keep `server-risk` commands blocked from normal routing.
- Mobile/LAN companion access should remain paired and limited to read-only or explicitly mobile-safe bounded scout commands.

## Inventory And Saves

Avoid direct inventory mutation, save editing, item duplication, or stack manipulation as a default approach.

Steam Cloud safety:

- Keep Steam Cloud disabled during save-editing, inventory-mutation, recovery, or risky lab testing.
- Close Windrose before touching save files.
- Back up the full `%localappdata%\R5\Saved\SaveProfiles` folder before any save or inventory mutation test.
- Record the backup path in the test session.
- Prefer throwaway characters/worlds for risky inventory or save tests.
- Do not re-enable Steam Cloud after recovery unless the verified local save is intentionally chosen over cloud state.

Acceptable cases:

- read-only inventory/logging scouts
- local debug-only prototypes clearly labeled as unsafe
- data-driven stack or recipe changes packaged as removable paks

Not acceptable for normal release:

- silent item grants
- duplicate-item tools
- save mutation without backup and warning
- hidden progression or currency manipulation

Tooling rule:

- Preserve unknown inventory containers, bag sizes, slot counts, ship modules, item levels, item data, and save fields by default.
- If a save/inventory tool cannot round-trip unchanged data cleanly, it should refuse to write.

## Respect For Game Assets And Other Mod Authors

Do not redistribute other authors' packaged mods unless their license or permission allows it.

Do not redistribute extracted proprietary game assets unless the game's modding terms clearly permit it.

When using another mod as a reference:

- record what was learned
- credit the source when publishing related research
- build your own package or patch
- require users to own the game

## Release Checklist

Every shared pak, runtime tool, or Workbench feature should state:

- what it changes
- whether it mutates gameplay
- whether it affects saves
- whether it affects multiplayer
- where it installs
- how to remove it
- known incompatibilities
- tested game version or date

## Practical Rule

If a tool would make another player feel tricked, disadvantaged, or unable to understand what changed, it does not belong in the normal Windrose mod pipeline.
