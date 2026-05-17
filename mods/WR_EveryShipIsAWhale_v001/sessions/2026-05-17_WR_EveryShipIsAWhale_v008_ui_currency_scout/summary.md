# Every ship is a Whale! v008 UI Currency Scout

Date: 2026-05-17

## Trigger

`whale discover` completed safely with inventory open, but still reported:

`piastre-slots-found: 0`

The run also showed that opening inventory hydrated `R5DefaultInventoryVM` from `MVVMComponent.None` to a real `R5DefaultInventoryVM_*`, but exposed inventory arrays were still empty.

The user also typed `whale discovery`, which was previously an unknown command.

## Fix

- Added `whale discovery` as an alias for `whale discover`.
- Added `whale ui`, a read-only TextBlock scan for visible Piastre/Guinea/currency widgets.
- Added UI scout caps:
  - `MAX_UI_CURRENCY_OBJECTS=700`
  - `MAX_UI_CURRENCY_REPORTS=40`
- Added markers:
  - `ui-currency-class begin/end`
  - `ui-currency-match`
  - `ui-currency-text`
  - `ui-currency-scout complete`

## Next Test

1. Keep the game running or restart with v008 installed.
2. Open inventory/currency UI.
3. Run `whale ui`.
4. Look for `ui-currency-match` and `ui-currency-text` lines.
5. Do not run `whale arm` until a writable Piastre slot is found.
