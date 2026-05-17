# Every ship is a Whale! v010 Guarded UI Currency Correlation

Date: 2026-05-17

## Trigger

Pirate Treasure Delusion v0.51 added a guarded slot badge painter that only considers inventory slot amount badges after a live Piastre/Guinea tooltip root is found. Whale's v009 `whale ui` pass found likely useful amount widgets, including `2,537`, but the output was too broad and did not prove item identity.

## Change

- Added `v010-guarded-ui-currency-correlation`.
- Kept Whale's UI scout read-only.
- Added a guarded correlation pass to `whale ui`:
  - find a live Piastre/Guinea tooltip root,
  - collect tooltip amount text from that root,
  - collect visible slot amount widgets,
  - report a single matching guarded slot candidate,
  - skip instead of guessing when no target, no amount, no match, or multiple matches are found.
- Updated config/docs so the next test says to hover Piastre or Guinea before running `whale ui`.

## Next Test

1. Install v010 and restart Windrose.
2. Run `whale cockpit` and confirm `v010-guarded-ui-currency-correlation`.
3. Run `whale discover` once to keep the safe-shallow inventory evidence.
4. Open inventory, hover Piastre, then run `whale ui`.
5. Look for `ui-currency-target`, `ui-currency-tooltip-amount`, `ui-currency-guarded-summary`, and `ui-currency-guarded-candidate`.
6. Do not run `whale arm` unless a later build also proves a real tracked Piastre slot, not just a UI amount widget.
