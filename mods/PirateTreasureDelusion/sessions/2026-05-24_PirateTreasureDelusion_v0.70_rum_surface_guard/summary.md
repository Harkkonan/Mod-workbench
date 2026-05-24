# Pirate Treasure Delusion v0.70 Rum Surface Guard Runtime Proof

Date: 2026-05-24
Status: runtime-confirmed visual pass with one first-attempt visibility caveat.
Evidence labels: `local-confirmed` from the live UE4SS log and Brian's in-game visual report.

## Result

PTD v0.70 proved the Rum surface guard and the false-treasure tooltip route.
The ordinary Rum Bottle inventory item tooltip did not start the local buff.
The active Rum Bottle long-effect/status tooltip did start the PTD-local
`Rum Delusion` buff, and Piastre tooltip paint was allowed only while that
runtime-only buff was active.

Brian reported that the first active Piastre attempt logged a paint but was not
visibly noticed in the UI. In a focused follow-up, Brian drank Rum, ran
`ptd drunk`, then ran `ptd piastre` three times; the first was still not seen,
but the next two were visibly observed in-game.

## Key Log Evidence

- Loaded build: `v0.70-rum-surface-guard`.
- Session: `ptd_v070_surface`.
- Negative surface guard: at `08:28:58`, `ptd drunk` while the active long-effect
  surface was not present logged `rum_long_effect=not-found`,
  `inventory_item_tooltip_allowed=false`, and `local_timed_buff=missing`.
- Positive surface guard: at `08:40:02`, `ptd drunk` found the active Rum Bottle
  long-effect/status tooltip, logged `required_surface=long-effect-tooltip`,
  `path_candidates=7`, `text_reads=7`, `stopped_early=true`, and refreshed
  `local_timed_buff name=Rum_Delusion` with `ttl_seconds=120`.
- Active Piastre paint at `08:40:19` logged `paint-gate allowed`,
  `currency-lore timed-buff-message` from
  `false_treasure_directions:1.1.0`, `display_paints=1`, `icon_paints=0`,
  one `display-repaint delay_ms=150`, and disarmed after paint.
- A second visible Piastre pass at `08:40:42` painted the line
  `The map says down, then down again, then apologize to the shovel.`
- A third visible Piastre pass at `08:40:50` painted the line
  `Dig deeper than a dog's honest tail.`

## Safety

- No automatic polling was added.
- No runtime hotkeys were registered.
- No inventory, save, status-effect, reward, map marker, or real treasure
  mutation was logged or intended.
- Tooltip paint remained bounded to one target tooltip root, one display paint,
  one `150ms` repaint, and disabled icon-count paint.

## Follow-Up

Treat v0.70 as visually confirmed for the manual Rum Delusion surface-guard
route. The first-attempt visibility caveat suggests the next slice should focus
on player-facing timing and usability, not broader scanning or new trigger
types.
