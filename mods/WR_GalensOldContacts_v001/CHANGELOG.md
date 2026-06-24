# Changelog

## v001-planning - 2026-06-23

- Created `mods/WR_GalensOldContacts_v001` as a lab planning folder for the
  Galen old-contacts starting-situation idea.
- Captured the player-facing goal: start closer to sailing and market supply
  orders through a story-backed People of Tortuga route.
- Updated the default target package to `10x Letter of Favor` plus `500`
  Piastre, with `2000` Piastre as a separate generous variant.
- Recorded the preferred safe route: Galen dialogue/quest plus existing
  Letter of Favor, Bounty Agent, Provisioner, and reward systems if proven.
- Added README, current-state, manifest, design, implementation notes, proof
  targets, planning notes, and search script.
- Generated local-only discovery reports and classified the initial evidence:
  Galen visual actor, Piastre, and some TradeNetwork trader/contact leads were
  locally supported; Letter of Favor display identity, Bounty Agent behavior,
  People of Tortuga Level 2, Provisioner rules, and exact reward branch
  remained unproven.
- Added a Galen dialogue export findings note after FModel JSON exports proved
  the main Galen dialogue graph, Residents of Tortuga Galen subgraph, generic
  reward stack shape, and current object-dump leads for trade contacts,
  faction signs, and TradeOutpost quest params.
- Added a bounty-agent runtime dump findings note after a fresh UE4SS dump
  showed no literal `Bounty` class names but did load `ReputationTrader`,
  `PlayerSells`, `PlayerBuys`, and recipe/reputation schema leads.
- Added a TradePost FModel export findings note after JSON exports proved the
  POI -> building item -> ItemsCreator chain for Civilians, Smugglers,
  Brethren, and Bucaneers trade-post assets.
- No source code, staged files, package files, reputation changes, inventory
  grants, Piastre grants, save edits, or game files changed.
