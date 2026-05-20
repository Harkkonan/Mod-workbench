Every ship is a Whale! - v014 Runtime Boarding Piastre Bonus
=============================================================

Host-side UE4SS mod that multiplies Piastre earned from boarding ships.

Background: Cooked pak overrides of ship boarding loot tables were proven
NOT to control the live boarding reward. The game grants Piastre through
a runtime business-rule path at boarding completion. This mod monitors
the player's inventory and grants bonus Piastre when a reward is detected.
v012 runs the repeated inventory poll on the game thread, recognizes
Piastre UObject references by reflected names and Character Editor identifiers,
deduplicates matching slots, tracks one best player/default-looking Piastre slot,
and adds the Workbench dashboard command bridge for repeatable in-game testing.
It also contains a now-disabled PTD-inspired guarded UI pattern. That route
hovered Piastre or Guinea, ran `whale ui`, and correlated tooltip amount text
with matching inventory slot amount badges without writing anything. The v012
UI pass was narrowed after the first v011 pass scanned too broadly, felt
laggy, and skipped as ambiguous. v013 guarded numeric parsing after a
small-count test with `10` Piastre hit a `tonumber` range error from unrelated
UI text, but a repeat v013 `whale ui` pass crashed mid-TextBlock scan. v014
therefore disables `whale ui` by default; the command logs a disabled marker
and does not scan live UI objects. `whale discover`
uses safe-shallow discovery by default after deep
pawn property probing crashed while piloting a ship. Static Piastre asset lookup
is also disabled by default after it crashed during live discover output. v011
added a display-only Pirate Treasure Delusion lore-state bridge: `whale lore` writes a
small CurrencyLoreMarketState.txt file so PTD can show "Every ship is a whale
until sunrise." on Piastre/Guinea tooltips without changing inventory, prices,
rewards, saves, or item data.

Character Editor evidence used by this build:
  Piastre key:  DA_DID_Misc_CoinPiastre_T02
  Piastre slug: did_misc_coinpiastre_t02
  Piastre tag:  ItemData.Misc.CoinPiastre.T02
  Piastre path: /R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02
  Save shape:   inventory.modules[].slots[].count + item.itemParams

CONTROLS
--------
F9   — Arm/disarm the boarding bonus window (120s default).
       Press F9 BEFORE completing the boarding crew quota.
       When armed, any Piastre increase triggers the bonus grant.
       Press F9 again to disarm early.

F11  — Run full inventory diagnostic. Logs all discovered inventory
       objects, slot arrays, item references, and Piastre locations.
       Use this if F9 reports "no piastre slots found".

F10  — Print a status block to WR_EveryShipIsAWhale.log.

CONSOLE / DASHBOARD BRIDGE
--------------------------
Open the UE/Windrose console and type:
  whale cockpit
  whale status
  whale discover
  whale ui  (disabled after repeat live-UI crash)
  whale lore
  whale lore-clear
  whale arm
  whale disarm
  whale route
  whale handoff

The Workbench dashboard can queue the same commands through
dashboard-command.txt and read dashboard-command-ack.txt after the game
processes them.

SETTINGS (config.txt)
---------------------
MULTIPLIER          — Reward multiplier (default 10 = 10x)
POLL_MS             — Inventory poll interval in ms (default 500)
ARM_KEY             — Arm/disarm key (default F9)
DISCOVER_KEY        — Diagnostic key (default F11)
BOARDING_WINDOW_SECONDS — Auto-disarm timer (default 120)
MAX_SCAN_ITEMS       — Maximum item entries inspected per array (default 250)
ENABLE_FILE_LOG     — Write WR_EveryShipIsAWhale.log (default true)
ENABLE_CONSOLE_INTERFACE — Register the whale console command (default true)
ENABLE_DASHBOARD_COMMAND_BRIDGE — Poll dashboard-command.txt (default true)
ENABLE_DEEP_DISCOVERY — Enable broad live property probing (default false)
ENABLE_STATIC_PIASTRE_LOOKUP — Enable StaticFindObject Piastre lookup (default false)
ENABLE_UI_CURRENCY_SCOUT — Enable read-only visible currency UI scan (default false; disabled after repeat crash)
ENABLE_GUARDED_UI_CURRENCY_CORRELATION — Correlate hovered tooltip and slot amounts (default true)
ENABLE_CHARACTER_EDITOR_CURRENCY_HINTS — Use Character Editor Piastre identifiers (default true)
ENABLE_CURRENCY_LORE_STATE_BRIDGE — Enable display-only PTD state-file bridge (default true)
CURRENCY_LORE_MESSAGE — Message written by whale lore (default Every ship is a whale until sunrise.)

USAGE
-----
1. Start Windrose as host (solo or listen-host).
2. Run whale cockpit and confirm v014 is loaded.
3. Run whale discover.
4. Do not use whale ui for slot proof; it is disabled after the repeat v013 crash.
5. Run whale lore, then use PTD's proven trigger route and hover Piastre/Guinea
   to confirm the display-only Whale line.
6. Do not arm the reward path until a non-crashy writable Piastre-slot route is proven.
7. Check UE4SS.log or WR_EveryShipIsAWhale.log for details.

SAFETY
------
- Host-side only. The host is authoritative for inventory state.
- Does NOT modify saves directly. Grants go through the live UObject.
- Read-only until F9 is armed. No mutation occurs without arming.
- `whale ui` is disabled by default after a repeat live UI scan crash. When
  disabled, it logs a disabled-after-repeat-crash marker and does not touch
  live TextBlock widgets.
- `whale lore` writes only a small display-state text file for PTD. It does
  not change currency, loot, saves, item definitions, prices, or rewards.
- If the grant fails (inventory structure unknown), it logs the failure
  and does not corrupt anything.

LOG FILE
--------
When ENABLE_FILE_LOG=true, the mod writes its own timestamped log at:
  Scripts/WR_EveryShipIsAWhale.log
This file persists across sessions (append mode).

KNOWN LIMITATIONS
-----------------
- First version: inventory property names are discovered by probing.
  If the game's inventory structure doesn't match expected patterns,
  press F11 and share the log for iteration.
- Only works when hosting. Client-only play cannot grant items.
- Any Piastre increase while armed triggers the bonus, not just
  boarding rewards. Avoid buying/selling while armed.
