local MOD_NAME = "TradeNetworkScout"
local MOD_VERSION = "v003-currency-character-editor-targets"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    LOG_LEVEL = "info",
    ASSET_SCAN_KEY = "F5",
    TRADE_OBJECT_SCAN_KEY = "F6",
    AUTHORITY_SCAN_KEY = "F7",
    DISABLE_SCANS_KEY = "F8",
    SAFE_MODE = "true",
    SCANS_ENABLED = "true",
    ENABLE_FILE_LOG = "true",
    LOAD_TARGET_ASSETS = "true",
    MAX_PROPERTIES_PER_OBJECT = "80",
    MAX_FUNCTIONS_PER_OBJECT = "120",
    MAX_ARRAY_ENTRIES = "8",
    MAX_OBJECTS_PER_CLASS = "24",
    MAX_CLASS_HUNT_CLASSES = "1200",
    MAX_CLASS_HUNT_RESULTS = "180",
    MAX_VALUE_LENGTH = "260",
    TARGET_ASSETS = "/R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01,/R5BusinessRules/InventoryItems/Consumables/SeaTrade/DA_CID_TradeOutpost_ClayT01,/R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01,/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources,/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Resources,/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources,/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02,/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03,/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy,/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy,/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Resources,/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Food,/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Animals,/Game/UI/META/Crafting/Generic/DA_CraftParams_Trade,/Game/UI/META/Crafting/Generic/DA_CraftParams_Outpost,/Game/UI/System/HFSM/OverlayUI/Meta/Craft/BP_HFSM_Trade_Buy,/Game/UI/System/HFSM/OverlayUI/Meta/Craft/BP_HFSM_Trade_Outpost,/Game/UI/META/Crafting/Trade/WBP_CraftTrade_Buy_Screen,/Game/UI/META/Crafting/Trade/WBP_CraftTrade_Outpost_Screen,/Game/UI/META/Crafting/Trade/WBP_CraftTrade_RecipeList_Buy,/Game/UI/META/Crafting/Trade/WBP_CraftTrade_RecipeList_Outpost,/Game/Gameplay/Scenario/Player/RecipeOutpostProgression/SC_RecipeOutpostProgression_Giver,/Game/Gameplay/Scenario/Player/RecipeLootUnlock/SC_RecipeLootUnlock_Researcher",
    TRADE_OBJECT_CLASSES = "R5BLLootParams,R5BaseCraftUIParams,R5RecipeListVM,R5ItemGroupRecipeListVM,R5ItemGroupCraftVM,R5CraftQueueVM,R5InventoryComponent,R5CharacterInventoryComponent,R5InventoryItemVM,R5InventorySlotVM,R5InventoryViewModel,PlayerController,R5PlayerState,R5CraftingComponent,R5BusinessRulesComponent,R5RecipeComponent,R5MarketComponent,R5VendorComponent,R5BuildingItem,R5CraftHandlerComponent,R5DropItemsComponent,R5CommonInteractionTargetComponent,R5BLInventory_ApplyRewardFromLootTableRule,R5BLInventory_AddItemsRule,R5BLChest_AddPersonalRewardRule,R5BLChest_AddSharedRewardRule",
    AUTHORITY_CLASS_FILTER = "r5,trade,trader,outpost,vendor,shop,merchant,market,contract,permit,craft,recipe,inventory,item,itemparams,currency,wallet,coin,piastre,guinea,transaction,business,reward,loot,chest,rule,delivery,timer,container,crate,package,unlock,quest,scenario,event,progression,boss,flag,localization,building",
    AUTHORITY_FUNCTION_FILTER = "buy,purchase,trade,trader,outpost,vendor,shop,merchant,market,contract,permit,craft,recipe,inventory,item,itemparams,cost,price,currency,wallet,coin,piastre,guinea,transaction,server,authority,validate,can,consume,add,remove,grant,reward,loot,chest,deliver,delivery,restock,timer,open,receive,unlock,quest,scenario,event,progression,flag,list,listing",
    PROPERTY_FILTER = "buy,purchase,trade,trader,outpost,vendor,shop,merchant,market,contract,permit,craft,recipe,recipesarray,inventory,module,slot,item,itemparams,cost,price,value,currency,wallet,coin,piastre,guinea,stock,stack,quantity,amount,count,source,output,result,reward,loot,chest,rule,data,entry,resource,food,animal,clay,server,authority,validate,deliver,delivery,restock,timer,container,crate,package,open,receive,unlock,quest,scenario,event,progression,boss,flag,list,listing,localization,building,group",
}

local log_handle = nil

local key_lookup = {
    F1 = Key.F1, F2 = Key.F2, F3 = Key.F3, F4 = Key.F4,
    F5 = Key.F5, F6 = Key.F6, F7 = Key.F7, F8 = Key.F8,
    F9 = Key.F9, F10 = Key.F10, F11 = Key.F11,
}

local function script_dir()
    local src = debug.getinfo(1, "S").source or ""
    local path = src:sub(1, 1) == "@" and src:sub(2) or src
    return path:match("^(.*[/\\])") or ""
end

local function trim(value)
    return (value or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function split_csv(value, lower)
    local parts = {}
    for part in tostring(value or ""):gmatch("([^,]+)") do
        local item = trim(part)
        if lower then item = item:lower() end
        if item ~= "" then parts[#parts + 1] = item end
    end
    return parts
end

local function bool_config(value)
    local text = tostring(value or ""):lower()
    return text == "true" or text == "1" or text == "yes" or text == "on"
end

local function log_line(message)
    print(message)
    if log_handle then
        log_handle:write(string.format("[%s] %s\n", os.date("%H:%M:%S"), message))
        log_handle:flush()
    end
end

local function apply_safe_mode_caps()
    if not config.SAFE_MODE then return end

    config.MAX_PROPERTIES_PER_OBJECT = math.min(config.MAX_PROPERTIES_PER_OBJECT, 40)
    config.MAX_FUNCTIONS_PER_OBJECT = math.min(config.MAX_FUNCTIONS_PER_OBJECT, 60)
    config.MAX_ARRAY_ENTRIES = math.min(config.MAX_ARRAY_ENTRIES, 5)
    config.MAX_OBJECTS_PER_CLASS = math.min(config.MAX_OBJECTS_PER_CLASS, 12)
    config.MAX_CLASS_HUNT_CLASSES = math.min(config.MAX_CLASS_HUNT_CLASSES, 500)
    config.MAX_CLASS_HUNT_RESULTS = math.min(config.MAX_CLASS_HUNT_RESULTS, 80)
    config.MAX_VALUE_LENGTH = math.min(config.MAX_VALUE_LENGTH, 220)
end

local function open_file_log()
    if not config.ENABLE_FILE_LOG then return end

    local path = script_dir() .. MOD_NAME .. ".log"
    local handle = io.open(path, "a")
    if handle then
        log_handle = handle
        log_line(string.format("%s === session-start version=%s safeMode=%s ===", LOG_PREFIX, MOD_VERSION, tostring(config.SAFE_MODE)))
    else
        print(string.format("%s warning file-log unavailable path=%s", LOG_PREFIX, path))
    end
end

local function safe_call(label, fn)
    if not config.SCANS_ENABLED then
        log_line(string.format("%s skip %s scans-disabled", LOG_PREFIX, label))
        return nil
    end

    log_line(string.format("%s begin %s", LOG_PREFIX, label))
    local ok, result = pcall(fn)
    if not ok then
        local text = tostring(result or "<nil>"):gsub("[\r\n]+", " ")
        if #text > 220 then text = text:sub(1, 220) .. "...<clipped>" end
        log_line(string.format("%s warning %s failed: %s", LOG_PREFIX, label, text))
        log_line(string.format("%s end %s failed", LOG_PREFIX, label))
        return nil
    end
    log_line(string.format("%s end %s", LOG_PREFIX, label))
    return result
end

local function load_config()
    local f = io.open(script_dir() .. "config.txt", "r")
    if f then
        for line in f:lines() do
            local key, value = line:gsub("#.*$", ""):match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
            value = trim(value)
            if key and config[key] ~= nil and value ~= "" then
                config[key] = value
            end
        end
        f:close()
    end

    config.LOAD_TARGET_ASSETS = tostring(config.LOAD_TARGET_ASSETS):lower()
    config.SAFE_MODE = bool_config(config.SAFE_MODE)
    config.SCANS_ENABLED = bool_config(config.SCANS_ENABLED)
    config.ENABLE_FILE_LOG = bool_config(config.ENABLE_FILE_LOG)
    config.MAX_PROPERTIES_PER_OBJECT = tonumber(config.MAX_PROPERTIES_PER_OBJECT) or 80
    config.MAX_FUNCTIONS_PER_OBJECT = tonumber(config.MAX_FUNCTIONS_PER_OBJECT) or 120
    config.MAX_ARRAY_ENTRIES = tonumber(config.MAX_ARRAY_ENTRIES) or 8
    config.MAX_OBJECTS_PER_CLASS = tonumber(config.MAX_OBJECTS_PER_CLASS) or 24
    config.MAX_CLASS_HUNT_CLASSES = tonumber(config.MAX_CLASS_HUNT_CLASSES) or 1200
    config.MAX_CLASS_HUNT_RESULTS = tonumber(config.MAX_CLASS_HUNT_RESULTS) or 180
    config.MAX_VALUE_LENGTH = tonumber(config.MAX_VALUE_LENGTH) or 260
    config.TARGET_ASSET_LIST = split_csv(config.TARGET_ASSETS, false)
    config.TRADE_OBJECT_CLASS_LIST = split_csv(config.TRADE_OBJECT_CLASSES, false)
    config.AUTHORITY_CLASS_PATTERNS = split_csv(config.AUTHORITY_CLASS_FILTER, true)
    config.AUTHORITY_FUNCTION_PATTERNS = split_csv(config.AUTHORITY_FUNCTION_FILTER, true)
    config.PROPERTY_PATTERNS = split_csv(config.PROPERTY_FILTER, true)
    apply_safe_mode_caps()
end

local function log_info(message)
    if config.LOG_LEVEL ~= "quiet" then
        log_line(LOG_PREFIX .. " " .. message)
    end
end

local function safe_fname(obj)
    if not obj then return nil end
    local ok, value = pcall(function() return obj:GetFName():ToString() end)
    if ok then return value end
    return nil
end

local function safe_fullname(obj)
    if not obj then return nil end
    local ok, value = pcall(function() return obj:GetFullName() end)
    if ok then return value end
    return nil
end

local function safe_class_name(obj)
    if not obj then return "<no class>" end
    local ok, klass = pcall(function() return obj:GetClass() end)
    if not ok or not klass then return "<no class>" end
    return safe_fname(klass) or "<class>"
end

local function is_valid(obj)
    if not obj then return false end
    local ok, valid = pcall(function() return obj:IsValid() end)
    return ok and valid
end

local function matches_any(value, patterns)
    local haystack = tostring(value or ""):lower()
    for _, pattern in ipairs(patterns or {}) do
        if pattern ~= "" and haystack:find(pattern, 1, true) then return true end
    end
    return false
end

local function describe_value(value)
    if value == nil then return "<nil>" end
    local kind = type(value)
    if kind == "string" then return value end
    if kind == "number" or kind == "boolean" then return tostring(value) end

    local ok_fullname, fullname = pcall(function() return value:GetFullName() end)
    if ok_fullname and fullname then return fullname end

    local ok_text, text = pcall(function() return value:ToString() end)
    if ok_text and text then return tostring(text) end

    return tostring(value)
end

local function clipped(value)
    local text = describe_value(value):gsub("[\r\n]+", " ")
    if #text > config.MAX_VALUE_LENGTH then
        return text:sub(1, config.MAX_VALUE_LENGTH) .. "...<clipped>"
    end
    return text
end

local function safe_property(obj, prop_name)
    if not obj then return nil, false end
    local ok, value = pcall(function() return obj[prop_name] end)
    if ok then return value, true end
    return nil, false
end

local function safe_len(value)
    if not value then return nil end
    local ok_len, count = pcall(function() return #value end)
    if ok_len then return count end
    local ok_num, num = pcall(function() return value:Num() end)
    if ok_num then return num end
    return nil
end

local function dump_array(label, value)
    if not value then return end
    local count = safe_len(value)
    if not count then return end
    log_line(string.format("%s       array [%s] count=%s", LOG_PREFIX, label, tostring(count)))
    local printed = 0
    local ok_each = pcall(function()
        value:ForEach(function(key_param, value_param)
            if printed >= config.MAX_ARRAY_ENTRIES then return end
            printed = printed + 1
            log_line(string.format(
                "%s       array-entry %02d [%s] key=%s value=%s",
                LOG_PREFIX,
                printed,
                label,
                clipped(key_param),
                clipped(value_param)
            ))
        end)
    end)
    if not ok_each then
        for i = 1, math.min(count, config.MAX_ARRAY_ENTRIES) do
            local item = nil
            pcall(function() item = value[i] end)
            log_line(string.format("%s       array-entry %02d [%s] value=%s", LOG_PREFIX, i, label, clipped(item)))
        end
    end
end

local function dump_filtered_properties(label, obj)
    if not is_valid(obj) then return end

    local printed = 0
    local ok_class, klass = pcall(function() return obj:GetClass() end)
    if not ok_class or not klass then return end

    local current = klass
    while current and printed < config.MAX_PROPERTIES_PER_OBJECT do
        local current_name = safe_fname(current) or "<class>"
        local ok_each = pcall(function()
            current:ForEachProperty(function(prop)
                if printed >= config.MAX_PROPERTIES_PER_OBJECT then return end
                local prop_name = safe_fname(prop) or ""
                if prop_name == "" then return end
                if not matches_any(prop_name, config.PROPERTY_PATTERNS) then return end

                local value, readable = safe_property(obj, prop_name)
                printed = printed + 1
                log_line(string.format(
                    "%s       prop %02d [%s] %s.%s readable=%s value=%s",
                    LOG_PREFIX,
                    printed,
                    label,
                    current_name,
                    prop_name,
                    tostring(readable),
                    clipped(value)
                ))
                dump_array(label .. "." .. prop_name, value)
            end)
        end)
        if not ok_each then
            log_line(string.format("%s       property scan [%s] unavailable on %s", LOG_PREFIX, label, current_name))
            break
        end

        local ok_super, super = pcall(function() return current:GetSuperStruct() end)
        if not ok_super or not is_valid(super) then break end
        current = super
    end

    if printed == 0 then
        log_line(string.format("%s       no filtered properties [%s]", LOG_PREFIX, label))
    end
end

local function dump_filtered_functions(label, obj, patterns)
    if not is_valid(obj) then return end

    local printed = 0
    local ok_class, klass = pcall(function() return obj:GetClass() end)
    if not ok_class or not klass then return end

    local current = klass
    while current and printed < config.MAX_FUNCTIONS_PER_OBJECT do
        local current_name = safe_fname(current) or "<class>"
        local ok_each = pcall(function()
            current:ForEachFunction(function(func)
                if printed >= config.MAX_FUNCTIONS_PER_OBJECT then return end
                local func_name = safe_fname(func) or ""
                if func_name == "" then return end
                if not matches_any(func_name, patterns) then return end

                printed = printed + 1
                log_line(string.format(
                    "%s       func %02d [%s] %s.%s full=%s",
                    LOG_PREFIX,
                    printed,
                    label,
                    current_name,
                    func_name,
                    safe_fullname(func) or "<unknown>"
                ))
            end)
        end)
        if not ok_each then
            log_line(string.format("%s       function scan [%s] unavailable on %s", LOG_PREFIX, label, current_name))
            break
        end

        local ok_super, super = pcall(function() return current:GetSuperStruct() end)
        if not ok_super or not is_valid(super) then break end
        current = super
    end

    if printed == 0 then
        log_line(string.format("%s       no filtered functions [%s]", LOG_PREFIX, label))
    end
end

local function find_loaded_asset(asset_path)
    local found = nil
    pcall(function() found = StaticFindObject(asset_path) end)
    if is_valid(found) then return found end

    local short_name = asset_path:match("([^/%.]+)$")
    if short_name and short_name ~= "" and not asset_path:find("%.", 1, false) then
        pcall(function() found = StaticFindObject(asset_path .. "." .. short_name) end)
        if is_valid(found) then return found end
    end

    return nil
end

local function resolve_asset(asset_path)
    log_line(string.format("%s       target-asset path=%s", LOG_PREFIX, asset_path))

    local found = find_loaded_asset(asset_path)
    if is_valid(found) then
        log_line(string.format("%s       target-asset already-loaded class=%s name=%s", LOG_PREFIX, safe_class_name(found), safe_fullname(found) or "<unknown>"))
        return found
    end

    if config.LOAD_TARGET_ASSETS ~= "true" and config.LOAD_TARGET_ASSETS ~= "1" then
        log_line(string.format("%s       target-asset not-loaded load-disabled path=%s", LOG_PREFIX, asset_path))
        return nil
    end

    local ok_load, result = pcall(function() return LoadAsset(asset_path) end)
    if ok_load and is_valid(result) then
        log_line(string.format("%s       target-asset loaded-return class=%s name=%s", LOG_PREFIX, safe_class_name(result), safe_fullname(result) or "<unknown>"))
        return result
    end

    found = find_loaded_asset(asset_path)
    if is_valid(found) then
        log_line(string.format("%s       target-asset loaded-found class=%s name=%s", LOG_PREFIX, safe_class_name(found), safe_fullname(found) or "<unknown>"))
        return found
    end

    log_line(string.format("%s       target-asset unresolved path=%s loadResult=%s", LOG_PREFIX, asset_path, clipped(result)))
    return nil
end

local function scan_target_assets()
    log_line(string.format("%s === Discovery Pass 1 asset scout start version=%s ===", LOG_PREFIX, MOD_VERSION))
    for index, asset_path in ipairs(config.TARGET_ASSET_LIST) do
        local obj = resolve_asset(asset_path)
        if is_valid(obj) then
            local label = "asset" .. tostring(index)
            log_line(string.format("%s       asset-summary [%s] class=%s name=%s", LOG_PREFIX, label, safe_class_name(obj), safe_fullname(obj) or "<unknown>"))
            dump_filtered_properties(label, obj)
            dump_filtered_functions(label, obj, config.AUTHORITY_FUNCTION_PATTERNS)
        end
    end
    log_line(string.format("%s === Discovery Pass 1 asset scout end ===", LOG_PREFIX))
end

local function scan_loaded_trade_objects()
    log_line(string.format("%s === Discovery Pass 1 trade object scout start ===", LOG_PREFIX))
    for _, class_name in ipairs(config.TRADE_OBJECT_CLASS_LIST) do
        local ok_find, objects = pcall(FindAllOf, class_name)
        if not ok_find or not objects then
            log_line(string.format("%s       class-scan class=%s unavailable", LOG_PREFIX, class_name))
        else
            local printed = 0
            for _, obj in pairs(objects) do
                if printed >= config.MAX_OBJECTS_PER_CLASS then break end
                local fullname = safe_fullname(obj) or ""
                local class_actual = safe_class_name(obj)
                if matches_any(fullname, config.PROPERTY_PATTERNS) or matches_any(class_actual, config.PROPERTY_PATTERNS) then
                    printed = printed + 1
                    local label = class_name .. "#" .. tostring(printed)
                    log_line(string.format("%s       trade-object [%s] class=%s name=%s", LOG_PREFIX, label, class_actual, fullname))
                    dump_filtered_properties(label, obj)
                    dump_filtered_functions(label, obj, config.AUTHORITY_FUNCTION_PATTERNS)
                end
            end
            log_line(string.format("%s       class-scan class=%s reported=%d", LOG_PREFIX, class_name, printed))
        end
    end
    log_line(string.format("%s === Discovery Pass 1 trade object scout end ===", LOG_PREFIX))
end

local function authority_class_hunt()
    log_line(string.format("%s === Discovery Pass 1 authority/function scout start ===", LOG_PREFIX))
    local ok_find, classes = pcall(FindAllOf, "Class")
    if not ok_find or not classes then
        log_line(string.format("%s       authority-hunt class enumeration unavailable", LOG_PREFIX))
        log_line(string.format("%s === Discovery Pass 1 authority/function scout end ===", LOG_PREFIX))
        return
    end

    local classes_seen = 0
    local results = 0
    for _, klass in pairs(classes) do
        if classes_seen >= config.MAX_CLASS_HUNT_CLASSES or results >= config.MAX_CLASS_HUNT_RESULTS then break end
        classes_seen = classes_seen + 1

        local class_name = safe_fname(klass) or ""
        local class_full = safe_fullname(klass) or class_name
        if matches_any(class_name, config.AUTHORITY_CLASS_PATTERNS) or matches_any(class_full, config.AUTHORITY_CLASS_PATTERNS) then
            local ok_each = pcall(function()
                klass:ForEachFunction(function(func)
                    if results >= config.MAX_CLASS_HUNT_RESULTS then return end
                    local func_name = safe_fname(func) or ""
                    if func_name ~= "" and matches_any(func_name, config.AUTHORITY_FUNCTION_PATTERNS) then
                        results = results + 1
                        log_line(string.format(
                            "%s       authority-func %03d class=%s func=%s full=%s",
                            LOG_PREFIX,
                            results,
                            class_name,
                            func_name,
                            safe_fullname(func) or "<unknown>"
                        ))
                    end
                end)
            end)
            if not ok_each then
                log_line(string.format("%s       authority-class class=%s function enumeration unavailable", LOG_PREFIX, class_name))
            end
        end
    end

    log_line(string.format("%s       authority-hunt classes_seen=%d results=%d", LOG_PREFIX, classes_seen, results))
    log_line(string.format("%s === Discovery Pass 1 authority/function scout end ===", LOG_PREFIX))
end

load_config()
open_file_log()

local asset_key = key_lookup[string.upper(config.ASSET_SCAN_KEY or "F5")] or Key.F5
local object_key = key_lookup[string.upper(config.TRADE_OBJECT_SCAN_KEY or "F6")] or Key.F6
local authority_key = key_lookup[string.upper(config.AUTHORITY_SCAN_KEY or "F7")] or Key.F7
local disable_key = key_lookup[string.upper(config.DISABLE_SCANS_KEY or "F8")] or Key.F8

RegisterKeyBind(asset_key, function()
    safe_call("asset-scout", scan_target_assets)
end)

RegisterKeyBind(object_key, function()
    safe_call("trade-object-scout", scan_loaded_trade_objects)
end)

RegisterKeyBind(authority_key, function()
    safe_call("authority-function-scout", authority_class_hunt)
end)

RegisterKeyBind(disable_key, function()
    config.SCANS_ENABLED = false
    log_line(string.format("%s disabled scans via %s", LOG_PREFIX, config.DISABLE_SCANS_KEY))
end)

log_info(string.format(
    "%s loaded; lab-only read-only scout. Hotkeys: %s assets, %s trade objects, %s authority/functions, %s disable scans. SafeMode=%s fileLog=%s.",
    MOD_VERSION,
    config.ASSET_SCAN_KEY,
    config.TRADE_OBJECT_SCAN_KEY,
    config.AUTHORITY_SCAN_KEY,
    config.DISABLE_SCANS_KEY,
    tostring(config.SAFE_MODE),
    tostring(config.ENABLE_FILE_LOG)
))
