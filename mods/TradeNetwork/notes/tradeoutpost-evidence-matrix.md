# TradeOutpost Evidence Matrix

Date: 2026-05-21

Purpose: track the TradeNetwork evidence pipeline before any economy package is built. This note stores distilled target facts, proof status, and next tests. It must not contain raw public catalog JSON, icons, raw FModel exports, logs, screenshots, save paths, or copied game assets.

Evidence rule: public WindrosePlus/WIM/Rimmy catalog facts are `community-claim` leads until local FModel, runtime scout, gameplay baseline, or package proof confirms them on this machine.

## Pipeline Gates

TradeNetwork stays `releaseChannel=lab` and `packageReady=false` until one target has all of these locally proven:

- Exact cost/result/timer/output fields.
- Local package override behavior.
- Currency source and before/after inventory behavior.
- Ship inventory behavior.
- Duplicate-stack behavior.
- Delivered cargo and opened-container behavior.
- Save/reload behavior.
- Host/client or authority boundary.

The Drowned Trade Network Player Merchant lane is tracked here as a separate design-only lane because it depends on player storage and cross-player transaction evidence, not only vanilla TradeOutpost rows.

## Matrix

| Candidate | Station | Recipe or owner path | Sold crate/item | Opened output | Order sizes | Currency and price | Delivery time | Stack behavior | Public lead | Local proof | Package proof | Remaining risk |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Clay comparator | Natural Resources | `/R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01`; related `_02`, `_05`, `_10` public leads | `/R5BusinessRules/InventoryItems/Consumables/SeaTrade/DA_CID_TradeOutpost_ClayT01` | Clay, 50 per box by project-owner observation and public lead | UI shows `x1`, `x2`, `x5`, `x10` | Public lead says Piastre costs scale 10/20/50/100; local gameplay only proves Piastre was consumed, exact amount still unresolved | 70 minutes by local gameplay observation and public lead `durationSeconds=4200` | One opened box appeared as 40 plus 10 Clay by project-owner observation; exact stack cap unresolved | `community-claim`: WindrosePlus TradeOutpost Clay rows and 50-Clay crate description | `local-confirmed`: 2026-05-20 Clay order baseline, runtime classes/top-level fields confirmed by TradeNetworkScout v003 | none | Exact struct entries, package override behavior, duplicate stacks, save/reload, authority |
| Resources trade contact and builder | Natural Resources | `/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Resources` plus `/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources` | `/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources` | Not an opened cargo target; supports trader construction/stock route | Not applicable | Public lead says 100 Piastre construction/vendor contact route; local exact field unresolved | Not applicable | Not applicable | `community-claim`: public catalog construction/use link | `local-confirmed`: runtime class/top-level fields; linked trader building item | none | Exact `RecipeCost`, `RecipesLists`, unlock/progression, package override behavior |
| Food trade contact and builder | Food | `/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Food` plus `/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Food` | Food trade contact item path still needs local exact proof | Not an opened cargo target | Not applicable | Public lead says parallel contact route; local exact field unresolved | Not applicable | Not applicable | `community-claim`: public catalog station split and parallel construction route | `linked/runtime-confirmed`: Food trader building item; source assets targeted for v004 exact-field pass | none | Exact Food R5BusinessRules paths/fields and whether station list mirrors public catalog |
| Animals trade contact and builder | Animals | `/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Animals` plus `/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Animals` | Animals trade contact item path still needs local exact proof | Not an opened cargo target | Not applicable | Public lead says parallel contact route; local exact field unresolved | Not applicable | Not applicable | `community-claim`: public catalog station split and parallel construction route | `linked/runtime-confirmed`: Animals trader building item; source assets targeted for v004 exact-field pass | none | Exact Animals R5BusinessRules paths/fields and whether station list mirrors public catalog |
| Piastre/Guinea exchange comparator | Trade goods/economy | `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy` and `/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy` | Piastre and Guinea inventory items | Not an opened cargo target | Not applicable | Public lead says Guinea buy and Piastre buy exchange ratios; local exact cost/result unresolved | Not applicable | Currency stack items observed through Character Editor mapping; runtime purchase behavior unresolved | `community-claim`: public catalog exchange rows | `local-confirmed`: Piastre/Guinea item and buy-recipe classes/top-level fields; save-facing stack mapping from local research | none | Exact exchange recipe entries, duplicate-stack behavior, ship inventory behavior |

## Player Merchant Lane Matrix

| Candidate | Connected source | Listed item source | Price and warning source | Buyer/seller flow | Public lead | Local proof | Package proof | Remaining risk |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| Drowned Trade Network Player Merchant | Campfire-connected boxes or storage cluster near a player-built drowned merchant/trader booth | Selected item stacks from connected boxes; exact storage component/object path unknown | Owner-set price plus baseline comparator; Pirate Treasure Delusion direct coin messages are the warning candidate for high, low, stale, or changed listings | Buyer pays once, item is removed once, seller payout is recorded or delivered once; exact authority route unknown | none | `project-contributor-input`: gameplay goal recorded 2026-05-22; `local-confirmed`: PTD direct-message route exists from Whale/PTD proof, but not yet from TradeNetwork | none | Campfire/box relationship, read-only listing, item reservation, seller ownership, host/client authority, duplicate-stack handling, save/reload, disconnect/cancel/full-inventory behavior, uninstall behavior |

## Next Test Order

1. Install or copy only `TradeNetworkScout` v004 as a lab helper when ready to test.
2. Open the Natural Resources trade UI and press `F5`, then `F6`, then `F7`, then `F8`.
3. In analysis, look for `exact-field-scout`, `exact-target`, `exact-prop`, `exact-array`, `exact-array-entry`, and `field-probe` lines.
4. If v004 still leaves key entries as `LocalUnrealParam`/`RemoteUnrealParam`, keep method unwrapping off and use local static/FModel export cross-check before enabling deeper wrapper methods.
5. Use the normally progressed Dandin save for current merchant gameplay baselines. Do not use the edited Dandinn save as proof of normal merchant unlock behavior; 2026-05-21 Agent comparison showed Local Threat discovery flags can be marked while quest/adventure completion and TradeOutpost order recipes remain incomplete.
6. After exact fields are readable, run duplicate Piastre stack, ship inventory, and save/reload baselines with no economy package installed.
7. Keep console-trigger or quest/boss event firing as a deferred lab-only progression-authority test. It becomes logical only if normal Dandin baselines and exact-field evidence show that unlock authority, not recipe data, is the blocker; begin with read-only scenario/event logging before any command that mutates quest or boss state.
8. Only after those pass, create one throwaway Clay override proof to verify package/IoStore behavior. Do not treat that proof as a player-facing TradeNetwork feature.
9. For the player-merchant lane, start with static and read-only runtime discovery of campfire, box, storage, ownership, and trader-booth relationships. Do not create listings, move items, write currency, or touch saves until the read-only relationship is proven.
10. After storage relationship proof, run a fake PTD warning proof where TradeNetwork writes a display-only direct-message state file and PTD paints a coin warning. This proves only the warning bridge, not the sale.
