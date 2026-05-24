local MOD_NAME = "TradeNetworkScout"
local MOD_VERSION = "v006-console-only-progression-scout"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    LOG_LEVEL = "info",
    ENABLE_CONSOLE_INTERFACE = "true",
    CONSOLE_COMMAND = "tns",
    ENABLE_AUTHORITY_COMMAND = "false",
    SAFE_MODE = "true",
    SCANS_ENABLED = "true",
    ENABLE_FILE_LOG = "true",
    LOAD_TARGET_ASSETS = "true",
    ENABLE_PARAM_METHOD_UNWRAP = "false",
    MAX_PROPERTIES_PER_OBJECT = "80",
    MAX_FUNCTIONS_PER_OBJECT = "120",
    MAX_ARRAY_ENTRIES = "8",
    MAX_OBJECTS_PER_CLASS = "24",
    MAX_CLASS_HUNT_CLASSES = "1200",
    MAX_CLASS_HUNT_RESULTS = "180",
    MAX_VALUE_LENGTH = "260",
    PROGRESSION_TEST_LABEL = "unlabeled",
    TARGET_ASSETS = "/R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01,/R5BusinessRules/InventoryItems/Consumables/SeaTrade/DA_CID_TradeOutpost_ClayT01,/R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01,/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources,/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Resources,/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources,/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Food,/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Food,/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Animals,/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Animals,/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02,/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03,/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy,/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy,/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Resources,/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Food,/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Animals,/Game/UI/META/Crafting/Generic/DA_CraftParams_Trade,/Game/UI/META/Crafting/Generic/DA_CraftParams_Outpost,/Game/UI/System/HFSM/OverlayUI/Meta/Craft/BP_HFSM_Trade_Buy,/Game/UI/System/HFSM/OverlayUI/Meta/Craft/BP_HFSM_Trade_Outpost,/Game/UI/META/Crafting/Trade/WBP_CraftTrade_Buy_Screen,/Game/UI/META/Crafting/Trade/WBP_CraftTrade_Outpost_Screen,/Game/UI/META/Crafting/Trade/WBP_CraftTrade_RecipeList_Buy,/Game/UI/META/Crafting/Trade/WBP_CraftTrade_RecipeList_Outpost,/Game/Gameplay/Scenario/Player/RecipeOutpostProgression/SC_RecipeOutpostProgression_Giver,/Game/Gameplay/Scenario/Player/RecipeLootUnlock/SC_RecipeLootUnlock_Researcher",
    TRADE_OBJECT_CLASSES = "R5BLLootParams,R5BaseCraftUIParams,R5RecipeListVM,R5ItemGroupRecipeListVM,R5ItemGroupCraftVM,R5CraftQueueVM,R5InventoryComponent,R5CharacterInventoryComponent,R5InventoryItemVM,R5InventorySlotVM,R5InventoryViewModel,PlayerController,R5PlayerState,R5CraftingComponent,R5BusinessRulesComponent,R5RecipeComponent,R5MarketComponent,R5VendorComponent,R5BuildingItem,R5CraftHandlerComponent,R5DropItemsComponent,R5CommonInteractionTargetComponent,R5BLInventory_ApplyRewardFromLootTableRule,R5BLInventory_AddItemsRule,R5BLChest_AddPersonalRewardRule,R5BLChest_AddSharedRewardRule",
    PROGRESSION_SOURCE_ASSETS = "/Game/Gameplay/Scenario/Player/RecipeOutpostProgression/SC_RecipeOutpostProgression_Giver,/Game/Gameplay/Scenario/Player/RecipeLootUnlock/SC_RecipeLootUnlock_Researcher,/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Resources,/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Food,/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Animals,/Game/UI/META/Crafting/Trade/WBP_CraftTrade_Outpost_Screen,/Game/UI/META/Crafting/Trade/WBP_CraftTrade_RecipeList_Outpost,/Game/UI/META/Crafting/Generic/DA_CraftParams_Outpost",
    PROGRESSION_OBJECT_CLASSES = "R5ItemGroupRecipeListVM,R5ItemGroupCraftVM,R5CraftQueueVM,R5CraftHandlerComponent,R5BaseCraftUIParams,R5BuildingItem,R5PlayerState,PlayerController,R5ScenarioComponent,R5ScenarioEventComponent,R5QuestComponent,R5AdventureComponent,R5ProgressionComponent,R5RecipeComponent,R5BusinessRulesComponent",
    PROGRESSION_FILTER = "tradeoutpost,outpost,trader,trade,merchant,recipe,recipesarray,recipeoutpost,recipeoutpostprogression,recipelootunlock,lootunlock,unlock,unlocked,locked,available,visible,discovery,discoveries,discover,quest,adventure,scenario,event,progression,boss,flag,state,status,completion,complete,completed,known,learned,research,contact,resource,resources,food,animal,animals,clay,craft,list,listing,market,contract,permit",
    AUTHORITY_CLASS_FILTER = "r5,trade,trader,outpost,vendor,shop,merchant,market,contract,permit,craft,recipe,inventory,item,itemparams,currency,wallet,coin,piastre,guinea,transaction,business,reward,loot,chest,rule,delivery,timer,container,crate,package,unlock,quest,scenario,event,progression,boss,flag,localization,building",
    AUTHORITY_FUNCTION_FILTER = "buy,purchase,trade,trader,outpost,vendor,shop,merchant,market,contract,permit,craft,recipe,inventory,item,itemparams,cost,price,currency,wallet,coin,piastre,guinea,transaction,server,authority,validate,can,consume,add,remove,grant,reward,loot,chest,deliver,delivery,restock,timer,open,receive,unlock,quest,scenario,event,progression,flag,list,listing",
    PROPERTY_FILTER = "buy,purchase,trade,trader,outpost,vendor,shop,merchant,market,contract,permit,craft,recipe,recipesarray,inventory,module,slot,item,itemparams,cost,price,value,currency,wallet,coin,piastre,guinea,stock,stack,quantity,amount,count,source,output,result,reward,loot,chest,rule,data,entry,resource,resources,food,animal,animals,clay,server,authority,validate,deliver,delivery,restock,timer,container,crate,package,open,receive,unlock,unlocked,locked,available,visible,quest,adventure,scenario,event,progression,boss,flag,state,status,completion,complete,completed,discovery,discoveries,discover,known,learned,research,list,listing,localization,building,group",
    FIELD_PROBE_NAMES = "Item,ItemData,ItemParams,itemParams,InventoryItem,InventoryItemParams,InventoryParams,TradeItem,Cost,CostItem,CostData,CostQuantity,Quantity,Amount,Count,count,Value,Price,Result,ResultItem,Recipe,RecipeData,RecipeCost,RecipeResult,ResultLootTable,LootTable,LootData,Loot,Data,DataAsset,Container,ContainerItem,Output,OutputItem,OutputInventoryParams,SourceInventoriesGroup,OutputInventoriesGroup,BaseRecipeListData,CraftInventoriesData,RecipesLists,RecipesArray,RecipeListData,List,Entries,Items,ItemTag,RecipeTag,CraftRequirement,Duration,DurationSeconds,Time,Timer,Delivery,DeliveryTime,UnlockedByDefault,UnlockedRecipes,UnlockData,QuestData,QuestParams,TraderQuestParams,Adventure,AdventureState,Quest,QuestState,Scenario,ScenarioState,Progression,ProgressionState,Discovery,Discoveries,Completion,Completed,State,Status,Available,Visible,Locked,Known,Learned,UIData",
}

local log_handle = nil
local runtime_state = {
    console_sequence = 0,
    console_status = "not-registered",
    last_command_id = "",
    last_command = "",
    last_result = "",
    last_action = "",
    last_mark = "",
    session_label = "unlabeled",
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

    config.LOG_LEVEL = tostring(config.LOG_LEVEL or "info"):lower()
    config.ENABLE_CONSOLE_INTERFACE = bool_config(config.ENABLE_CONSOLE_INTERFACE)
    config.CONSOLE_COMMAND = trim(config.CONSOLE_COMMAND or "tns")
    config.ENABLE_AUTHORITY_COMMAND = bool_config(config.ENABLE_AUTHORITY_COMMAND)
    config.LOAD_TARGET_ASSETS = tostring(config.LOAD_TARGET_ASSETS):lower()
    config.SAFE_MODE = bool_config(config.SAFE_MODE)
    config.SCANS_ENABLED = bool_config(config.SCANS_ENABLED)
    config.ENABLE_FILE_LOG = bool_config(config.ENABLE_FILE_LOG)
    config.ENABLE_PARAM_METHOD_UNWRAP = bool_config(config.ENABLE_PARAM_METHOD_UNWRAP)
    config.MAX_PROPERTIES_PER_OBJECT = tonumber(config.MAX_PROPERTIES_PER_OBJECT) or 80
    config.MAX_FUNCTIONS_PER_OBJECT = tonumber(config.MAX_FUNCTIONS_PER_OBJECT) or 120
    config.MAX_ARRAY_ENTRIES = tonumber(config.MAX_ARRAY_ENTRIES) or 8
    config.MAX_OBJECTS_PER_CLASS = tonumber(config.MAX_OBJECTS_PER_CLASS) or 24
    config.MAX_CLASS_HUNT_CLASSES = tonumber(config.MAX_CLASS_HUNT_CLASSES) or 1200
    config.MAX_CLASS_HUNT_RESULTS = tonumber(config.MAX_CLASS_HUNT_RESULTS) or 180
    config.MAX_VALUE_LENGTH = tonumber(config.MAX_VALUE_LENGTH) or 260
    config.TARGET_ASSET_LIST = split_csv(config.TARGET_ASSETS, false)
    config.TRADE_OBJECT_CLASS_LIST = split_csv(config.TRADE_OBJECT_CLASSES, false)
    config.PROGRESSION_SOURCE_ASSET_LIST = split_csv(config.PROGRESSION_SOURCE_ASSETS, false)
    config.PROGRESSION_OBJECT_CLASS_LIST = split_csv(config.PROGRESSION_OBJECT_CLASSES, false)
    config.PROGRESSION_PATTERNS = split_csv(config.PROGRESSION_FILTER, true)
    config.AUTHORITY_CLASS_PATTERNS = split_csv(config.AUTHORITY_CLASS_FILTER, true)
    config.AUTHORITY_FUNCTION_PATTERNS = split_csv(config.AUTHORITY_FUNCTION_FILTER, true)
    config.PROPERTY_PATTERNS = split_csv(config.PROPERTY_FILTER, true)
    config.FIELD_PROBE_NAME_LIST = split_csv(config.FIELD_PROBE_NAMES, false)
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
    local ok_array_num, array_num = pcall(function() return value:GetArrayNum() end)
    if ok_array_num then return array_num end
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

local resolve_asset = nil

local exact_field_targets = {
    {
        label = "clay_recipe_01",
        path = "/R5BusinessRules/Recipes/Economy/HandymanNew/DA_RD_CID_TradeOutpost_ClayT01_01",
        props = {"RecipeCost", "RecipeResult", "ResultLootTable", "CraftRequirement", "RecipeTag", "UIData", "RecipeOverrides"},
    },
    {
        label = "clay_tradeoutpost_item",
        path = "/R5BusinessRules/InventoryItems/Consumables/SeaTrade/DA_CID_TradeOutpost_ClayT01",
        props = {"ItemData", "ItemParams", "InventoryParams", "UIData", "ItemTag", "MaxStackSize"},
    },
    {
        label = "clay_loot_output_table",
        path = "/R5BusinessRules/LootTables/ConsumableContainer/TradeGoods/DA_LT_TradeOutpost_ClayT01",
        props = {"LootTableType", "LootData", "LootModifiers", "UIData"},
    },
    {
        label = "resources_trade_contact",
        path = "/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_TradeContact_Resources",
        props = {"ItemData", "ItemParams", "InventoryParams", "UIData", "ItemTag", "MaxStackSize"},
    },
    {
        label = "resources_build_recipe",
        path = "/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Resources",
        props = {"RecipeCost", "RecipeResult", "ResultLootTable", "CraftRequirement", "RecipeTag", "UIData", "RecipeOverrides"},
    },
    {
        label = "resources_items_creator",
        path = "/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Resources",
        props = {"RecipesLists", "UnlockedByDefault", "UIData"},
    },
    {
        label = "food_build_recipe",
        path = "/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Food",
        props = {"RecipeCost", "RecipeResult", "ResultLootTable", "CraftRequirement", "RecipeTag", "UIData", "RecipeOverrides"},
    },
    {
        label = "food_items_creator",
        path = "/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Food",
        props = {"RecipesLists", "UnlockedByDefault", "UIData"},
    },
    {
        label = "animals_build_recipe",
        path = "/R5BusinessRules/Recipes/Building/Items/Handyman/DA_RD_BuildObject_TradeOutpost_Animals",
        props = {"RecipeCost", "RecipeResult", "ResultLootTable", "CraftRequirement", "RecipeTag", "UIData", "RecipeOverrides"},
    },
    {
        label = "animals_items_creator",
        path = "/R5BusinessRules/Production/ItemsCreator/DA_IC_Handyman_Trader_Animals",
        props = {"RecipesLists", "UnlockedByDefault", "UIData"},
    },
    {
        label = "piastre_buy_recipe",
        path = "/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy",
        props = {"RecipeCost", "RecipeResult", "ResultLootTable", "CraftRequirement", "RecipeTag", "UIData", "RecipeOverrides"},
    },
    {
        label = "guinea_buy_recipe",
        path = "/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy",
        props = {"RecipeCost", "RecipeResult", "ResultLootTable", "CraftRequirement", "RecipeTag", "UIData", "RecipeOverrides"},
    },
}

local exact_live_targets = {
    {
        class_name = "R5BaseCraftUIParams",
        label = "live_craft_ui_params",
        props = {"BaseRecipeListData", "CraftInventoriesData", "OutputInventoryParams", "SourceInventoriesGroup", "OutputInventoriesGroup"},
    },
    {
        class_name = "R5ItemGroupRecipeListVM",
        label = "live_recipe_list_vm",
        props = {"List", "SelectedRecipe", "SelectedRecipeData", "RecipeListData"},
    },
    {
        class_name = "R5ItemGroupCraftVM",
        label = "live_craft_vm",
        props = {"SelectedRecipePanelVM", "ItemGroupRecipeListVM", "CraftReputationVM", "CraftQueueVM", "OutputInventoryView", "OutputInventoryVM"},
    },
    {
        class_name = "R5CraftQueueVM",
        label = "live_craft_queue_vm",
        props = {"List", "Queue", "Entries", "Items"},
    },
    {
        class_name = "R5CraftHandlerComponent",
        label = "live_craft_handler",
        props = {"CraftView", "OutputInventoryView", "RecipeListData", "SelectedRecipe", "bReplicateUsingRegisteredSubObjectList"},
    },
}

local function maybe_unwrap_param(value)
    if value == nil then return nil, nil end

    for _, name in ipairs({"Value", "value", "Object", "object", "Data", "data", "Param", "param"}) do
        local candidate, ok = safe_property(value, name)
        if ok and candidate ~= nil and candidate ~= value then
            return candidate, "." .. name
        end
    end

    if not config.ENABLE_PARAM_METHOD_UNWRAP then return nil, nil end

    for _, method_name in ipairs({"Get", "get", "GetValue", "GetObject", "GetUObject", "ToUObject"}) do
        local method = nil
        local ok_method = pcall(function() method = value[method_name] end)
        if ok_method and type(method) == "function" then
            local ok_call, result = pcall(function() return method(value) end)
            if ok_call and result ~= nil and result ~= value then
                return result, ":" .. method_name .. "()"
            end
        end
    end

    return nil, nil
end

local function probe_value_fields(label, value, depth)
    depth = depth or 0
    log_line(string.format(
        "%s       field-probe begin [%s] type=%s raw=%s",
        LOG_PREFIX,
        label,
        type(value),
        clipped(value)
    ))

    local unwrapped, unwrap_source = maybe_unwrap_param(value)
    if unwrapped ~= nil then
        log_line(string.format(
            "%s       field-probe unwrap [%s] via=%s value=%s",
            LOG_PREFIX,
            label,
            unwrap_source or "<unknown>",
            clipped(unwrapped)
        ))
        if depth < 1 then
            probe_value_fields(label .. ".unwrap", unwrapped, depth + 1)
        end
    end

    local printed = 0
    for _, field_name in ipairs(config.FIELD_PROBE_NAME_LIST or {}) do
        if printed >= config.MAX_PROPERTIES_PER_OBJECT then break end
        local field_value, ok = safe_property(value, field_name)
        if ok and field_value ~= nil then
            printed = printed + 1
            log_line(string.format(
                "%s       field-probe-prop %02d [%s] %s=%s",
                LOG_PREFIX,
                printed,
                label,
                field_name,
                clipped(field_value)
            ))
            if depth < 1 and type(field_value) == "userdata" then
                local child_count = safe_len(field_value)
                if child_count then
                    log_line(string.format("%s       field-probe-array [%s.%s] count=%s", LOG_PREFIX, label, field_name, tostring(child_count)))
                end
            end
        end
    end

    log_line(string.format("%s       field-probe end [%s] props=%d", LOG_PREFIX, label, printed))
end

local function dump_exact_array(label, value)
    local count = safe_len(value)
    if not count then
        log_line(string.format("%s       exact-array [%s] not-array raw=%s", LOG_PREFIX, label, clipped(value)))
        return
    end

    log_line(string.format("%s       exact-array [%s] count=%s", LOG_PREFIX, label, tostring(count)))
    local printed = 0
    local ok_each = pcall(function()
        value:ForEach(function(key_param, value_param)
            if printed >= config.MAX_ARRAY_ENTRIES then return end
            printed = printed + 1
            log_line(string.format(
                "%s       exact-array-entry %02d [%s] key=%s value=%s",
                LOG_PREFIX,
                printed,
                label,
                clipped(key_param),
                clipped(value_param)
            ))
            probe_value_fields(label .. "[" .. tostring(printed) .. "].key", key_param, 0)
            probe_value_fields(label .. "[" .. tostring(printed) .. "].value", value_param, 0)
        end)
    end)

    if ok_each then return end

    for i = 1, math.min(count, config.MAX_ARRAY_ENTRIES) do
        local item = nil
        pcall(function() item = value[i] end)
        printed = printed + 1
        log_line(string.format("%s       exact-array-entry %02d [%s] value=%s", LOG_PREFIX, i, label, clipped(item)))
        probe_value_fields(label .. "[" .. tostring(i) .. "]", item, 0)
    end
end

local function inspect_exact_property(label, obj, prop_name)
    local value, readable = safe_property(obj, prop_name)
    log_line(string.format(
        "%s       exact-prop [%s] %s readable=%s value=%s",
        LOG_PREFIX,
        label,
        prop_name,
        tostring(readable),
        clipped(value)
    ))

    if readable and value ~= nil then
        local count = safe_len(value)
        if count then
            dump_exact_array(label .. "." .. prop_name, value)
        else
            probe_value_fields(label .. "." .. prop_name, value, 0)
        end
    end
end

local function inspect_exact_object(label, obj, props)
    if not is_valid(obj) then
        log_line(string.format("%s       exact-target [%s] invalid", LOG_PREFIX, label))
        return
    end

    log_line(string.format(
        "%s       exact-target [%s] class=%s name=%s",
        LOG_PREFIX,
        label,
        safe_class_name(obj),
        safe_fullname(obj) or "<unknown>"
    ))
    for _, prop_name in ipairs(props or {}) do
        inspect_exact_property(label, obj, prop_name)
    end
end

local dump_filtered_properties = nil
local dump_filtered_functions = nil

local progression_default_props = {
    "List", "Entries", "Items", "RecipesLists", "RecipesArray", "RecipeListData",
    "BaseRecipeListData", "CraftInventoriesData", "OutputInventoryParams",
    "SelectedRecipe", "SelectedRecipeData", "SelectedRecipePanelVM",
    "CraftView", "OutputInventoryView", "RecipeData", "RecipeTag",
    "UnlockedByDefault", "UnlockData", "QuestData", "QuestParams",
    "TraderQuestParams", "AdventureState", "QuestState", "ScenarioState",
    "ProgressionState", "Discoveries", "Discovery", "Completion", "Completed",
    "State", "Status", "Available", "Visible", "Locked", "Known",
}

local progression_source_labels = {
    ["/Game/Gameplay/Scenario/Player/RecipeOutpostProgression/SC_RecipeOutpostProgression_Giver"] = "outpost_progression_giver",
    ["/Game/Gameplay/Scenario/Player/RecipeLootUnlock/SC_RecipeLootUnlock_Researcher"] = "recipe_loot_unlock_researcher",
    ["/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Resources"] = "resource_trader_building_item",
    ["/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Food"] = "food_trader_building_item",
    ["/Game/Gameplay/Building/BuildingEmployees/DA_BI_Employee_Trader_Animals"] = "animals_trader_building_item",
    ["/Game/UI/META/Crafting/Trade/WBP_CraftTrade_Outpost_Screen"] = "outpost_trade_screen",
    ["/Game/UI/META/Crafting/Trade/WBP_CraftTrade_RecipeList_Outpost"] = "outpost_recipe_list_widget",
    ["/Game/UI/META/Crafting/Generic/DA_CraftParams_Outpost"] = "outpost_craft_params",
}

local progression_live_props = {
    R5ItemGroupRecipeListVM = {"List", "SelectedRecipe", "SelectedRecipeData", "RecipeListData", "Entries", "Items"},
    R5ItemGroupCraftVM = {"SelectedRecipePanelVM", "ItemGroupRecipeListVM", "CraftReputationVM", "CraftQueueVM", "OutputInventoryView", "OutputInventoryVM"},
    R5CraftQueueVM = {"List", "Queue", "Entries", "Items", "State", "Status"},
    R5CraftHandlerComponent = {"CraftView", "OutputInventoryView", "RecipeListData", "SelectedRecipe", "bReplicateUsingRegisteredSubObjectList"},
    R5BaseCraftUIParams = {"BaseRecipeListData", "CraftInventoriesData", "OutputInventoryParams", "SourceInventoriesGroup", "OutputInventoriesGroup"},
    R5BuildingItem = {"CraftParams", "ItemsCreatorParams", "RecipeData", "RecipeLock", "BuildingCost", "UIData"},
    R5PlayerState = {"QuestState", "AdventureState", "ProgressionState", "Discoveries", "Recipes", "RecipePapers"},
    PlayerController = {"PlayerState", "Pawn", "CurrentState", "ScenarioState"},
}

local function progression_matches(value)
    return matches_any(value, config.PROGRESSION_PATTERNS) or matches_any(value, config.PROPERTY_PATTERNS)
end

local function progression_object_matches(obj)
    local text = (safe_class_name(obj) or "") .. " " .. (safe_fullname(obj) or "")
    return progression_matches(text)
end

local function dump_progression_array(label, value)
    local count = safe_len(value)
    if not count then
        log_line(string.format("%s       progression-array [%s] not-array raw=%s", LOG_PREFIX, label, clipped(value)))
        return
    end

    log_line(string.format("%s       progression-array [%s] count=%s", LOG_PREFIX, label, tostring(count)))
    local printed = 0
    local ok_each = pcall(function()
        value:ForEach(function(key_param, value_param)
            if printed >= config.MAX_ARRAY_ENTRIES then return end
            printed = printed + 1
            log_line(string.format(
                "%s       progression-array-entry %02d [%s] key=%s value=%s",
                LOG_PREFIX,
                printed,
                label,
                clipped(key_param),
                clipped(value_param)
            ))
            probe_value_fields(label .. "[" .. tostring(printed) .. "].key", key_param, 0)
            probe_value_fields(label .. "[" .. tostring(printed) .. "].value", value_param, 0)
        end)
    end)

    if ok_each then return end

    for i = 1, math.min(count, config.MAX_ARRAY_ENTRIES) do
        local item = nil
        pcall(function() item = value[i] end)
        printed = printed + 1
        log_line(string.format("%s       progression-array-entry %02d [%s] value=%s", LOG_PREFIX, i, label, clipped(item)))
        probe_value_fields(label .. "[" .. tostring(i) .. "]", item, 0)
    end
end

local function inspect_progression_property(label, obj, prop_name)
    local value, readable = safe_property(obj, prop_name)
    log_line(string.format(
        "%s       progression-prop [%s] %s readable=%s value=%s",
        LOG_PREFIX,
        label,
        prop_name,
        tostring(readable),
        clipped(value)
    ))

    if readable and value ~= nil then
        local count = safe_len(value)
        if count then
            dump_progression_array(label .. "." .. prop_name, value)
        else
            probe_value_fields(label .. "." .. prop_name, value, 0)
        end
    end
end

local function inspect_progression_object(label, obj, props)
    if not is_valid(obj) then
        log_line(string.format("%s       progression-target [%s] invalid", LOG_PREFIX, label))
        return
    end

    log_line(string.format(
        "%s       progression-target [%s] class=%s name=%s",
        LOG_PREFIX,
        label,
        safe_class_name(obj),
        safe_fullname(obj) or "<unknown>"
    ))
    for _, prop_name in ipairs(props or progression_default_props) do
        inspect_progression_property(label, obj, prop_name)
    end
end

local function scan_progression()
    log_line(string.format(
        "%s === Progression scout start version=%s label=%s ===",
        LOG_PREFIX,
        MOD_VERSION,
        tostring(config.PROGRESSION_TEST_LABEL or "unlabeled")
    ))
    log_line(string.format(
        "%s       progression-note read-only compare fresh/progressed/edited saves; this scout does not fire quest events, call Character Editor, mutate inventory, or write saves",
        LOG_PREFIX
    ))

    for index, asset_path in ipairs(config.PROGRESSION_SOURCE_ASSET_LIST or {}) do
        local obj = resolve_asset(asset_path)
        local label = progression_source_labels[asset_path] or ("progression_source_" .. tostring(index))
        if is_valid(obj) then
            inspect_progression_object(label, obj, progression_default_props)
            dump_filtered_properties(label .. ".filtered", obj)
            dump_filtered_functions(label .. ".functions", obj, config.AUTHORITY_FUNCTION_PATTERNS)
        else
            log_line(string.format("%s       progression-source [%s] unresolved path=%s", LOG_PREFIX, label, asset_path))
        end
    end

    for _, class_name in ipairs(config.PROGRESSION_OBJECT_CLASS_LIST or {}) do
        local ok_find, objects = pcall(FindAllOf, class_name)
        if not ok_find or not objects then
            log_line(string.format("%s       progression-live class=%s unavailable", LOG_PREFIX, class_name))
        else
            local reported = 0
            for _, obj in pairs(objects) do
                if reported >= config.MAX_OBJECTS_PER_CLASS then break end
                if progression_object_matches(obj) then
                    reported = reported + 1
                    local label = "progression_live_" .. class_name .. "#" .. tostring(reported)
                    inspect_progression_object(label, obj, progression_live_props[class_name] or progression_default_props)
                    dump_filtered_functions(label .. ".functions", obj, config.AUTHORITY_FUNCTION_PATTERNS)
                end
            end
            log_line(string.format("%s       progression-live class=%s reported=%d", LOG_PREFIX, class_name, reported))
        end
    end

    log_line(string.format("%s === Progression scout end ===", LOG_PREFIX))
end

local function scan_exact_fields()
    log_line(string.format("%s === Exact field scout start version=%s ===", LOG_PREFIX, MOD_VERSION))

    for _, target in ipairs(exact_field_targets) do
        local obj = resolve_asset(target.path)
        if is_valid(obj) then
            inspect_exact_object(target.label, obj, target.props)
        end
    end

    for _, target in ipairs(exact_live_targets) do
        local ok_find, objects = pcall(FindAllOf, target.class_name)
        if not ok_find or not objects then
            log_line(string.format("%s       exact-live class=%s unavailable", LOG_PREFIX, target.class_name))
        else
            local reported = 0
            for _, obj in pairs(objects) do
                if reported >= config.MAX_OBJECTS_PER_CLASS then break end
                local fullname = safe_fullname(obj) or ""
                local class_actual = safe_class_name(obj)
                if matches_any(fullname, config.PROPERTY_PATTERNS) or matches_any(class_actual, config.PROPERTY_PATTERNS) then
                    reported = reported + 1
                    inspect_exact_object(target.label .. "#" .. tostring(reported), obj, target.props)
                end
            end
            log_line(string.format("%s       exact-live class=%s reported=%d", LOG_PREFIX, target.class_name, reported))
        end
    end

    log_line(string.format("%s === Exact field scout end ===", LOG_PREFIX))
end

function dump_filtered_properties(label, obj)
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

function dump_filtered_functions(label, obj, patterns)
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

resolve_asset = function(asset_path)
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

local function console_token(value)
    local text = tostring(value or "")
    text = text:gsub("[\r\n\t]+", " "):gsub("%s+", "_")
    if #text > 120 then text = text:sub(1, 120) .. "...<clipped>" end
    if text == "" then return "-" end
    return text
end

local function next_console_command_id()
    runtime_state.console_sequence = runtime_state.console_sequence + 1
    return string.format("tns-%s-%04d", os.date("%H%M%S"), runtime_state.console_sequence)
end

local function console_log(output_device, line)
    local text = tostring(line or "")
    if output_device and type(output_device.Log) == "function" then
        pcall(function() output_device:Log(text) end)
    end
end

local function console_event(name, fields)
    local parts = {
        "console-event",
        "id=" .. console_token(runtime_state.last_command_id),
        "session=" .. console_token(runtime_state.session_label),
        "event=" .. console_token(name),
    }
    for key, value in pairs(fields or {}) do
        parts[#parts + 1] = tostring(key) .. "=" .. console_token(value)
    end
    log_info(table.concat(parts, " "))
end

local function console_param(params, index)
    if not params then return "" end
    local value = params[index]
    if value == nil then return "" end
    return tostring(value)
end

local function console_join_params(params, start_index)
    local parts = {}
    if params then
        for index = start_index, #params do
            local value = trim(tostring(params[index] or ""))
            if value ~= "" then parts[#parts + 1] = value end
        end
    end
    return table.concat(parts, " ")
end

local function status_lines()
    return {
        "TradeNetworkScout status:",
        "Build: " .. MOD_VERSION .. " session=" .. tostring(runtime_state.session_label),
        "Input: console-only hotkeys=removed command=" .. tostring(config.CONSOLE_COMMAND),
        "Scans: enabled=" .. tostring(config.SCANS_ENABLED)
            .. " safeMode=" .. tostring(config.SAFE_MODE)
            .. " authorityCommand=" .. tostring(config.ENABLE_AUTHORITY_COMMAND),
        "Caps: properties=" .. tostring(config.MAX_PROPERTIES_PER_OBJECT)
            .. " functions=" .. tostring(config.MAX_FUNCTIONS_PER_OBJECT)
            .. " arrays=" .. tostring(config.MAX_ARRAY_ENTRIES)
            .. " objectsPerClass=" .. tostring(config.MAX_OBJECTS_PER_CLASS),
        "Last: command=" .. tostring(runtime_state.last_command)
            .. " action=" .. tostring(runtime_state.last_action)
            .. " result=" .. tostring(runtime_state.last_result)
            .. " mark=" .. tostring(runtime_state.last_mark),
        "Console: " .. tostring(runtime_state.console_status),
    }
end

local function console_status(output_device)
    for _, line in ipairs(status_lines()) do
        console_log(output_device, line)
        log_info("console-status " .. line)
    end
    console_event("status", {
        scans_enabled = config.SCANS_ENABLED,
        safe_mode = config.SAFE_MODE,
        console = runtime_state.console_status,
    })
end

local function console_help(output_device)
    local lines = {
        "TradeNetworkScout commands:",
        "tns progress   - read-only progression/unlock snapshot for the current merchant UI route",
        "tns assets     - read-only target asset scout",
        "tns objects    - read-only loaded trade/list/object scout",
        "tns exact      - read-only exact-field scout for known Clay/resource/currency targets",
        "tns status     - print scout state",
        "tns session X  - label this comparison run, for example fresh_stall or dandin_progressed",
        "tns mark X     - write a marker into the log",
        "tns disable    - disable further scans for this run",
        "tns enable     - re-enable read-only scans for this run",
        "tns handoff    - emit Workbench analysis markers",
        "No hotkeys are registered by this prerelease scout.",
    }
    for _, line in ipairs(lines) do
        console_log(output_device, line)
        log_info("console-help " .. line)
    end
    console_event("help", { result = "printed" })
end

local function queue_console_scan(output_device, label, fn)
    runtime_state.last_action = label
    runtime_state.last_result = "queued"
    console_log(output_device, "queued " .. label .. " on game thread")
    console_event("action-queued", { action = label })

    local function run_action()
        safe_call(label, fn)
        runtime_state.last_result = "complete"
        log_info("console-action-complete action=" .. console_token(label) .. " result=complete")
    end

    if type(ExecuteInGameThread) == "function" then
        ExecuteInGameThread(run_action)
    else
        run_action()
    end
end

local function console_handoff(output_device)
    console_log(output_device, "Workbench handoff markers emitted. Use Logs > Copy + Prepare Analysis.")
    for _, line in ipairs(status_lines()) do
        log_info("console-status " .. line)
    end
    log_info("console-handoff focus=tradenetwork_scout progression-scout progression-target progression-prop progression-array exact-field-scout exact-target exact-prop asset-scout trade-object-scout errors crashes")
    console_event("handoff", { result = "ready" })
end

local function handle_console_command(full_command, params, output_device)
    runtime_state.last_command_id = next_console_command_id()
    local command = console_param(params, 1):lower()
    local arg_start = 2
    if command == tostring(config.CONSOLE_COMMAND or "tns"):lower() then
        command = console_param(params, 2):lower()
        arg_start = 3
    end
    runtime_state.last_command = command ~= "" and command or "help"
    runtime_state.last_result = "running"
    console_event("command-begin", { command = runtime_state.last_command })

    if command == "" or command == "help" or command == "?" then
        console_help(output_device)
        runtime_state.last_result = "printed"
    elseif command == "ping" then
        console_log(output_device, "pong " .. MOD_NAME .. " " .. MOD_VERSION)
        runtime_state.last_result = "pong"
    elseif command == "status" then
        console_status(output_device)
        runtime_state.last_result = "printed"
    elseif command == "session" then
        local label = console_join_params(params, arg_start)
        runtime_state.session_label = label ~= "" and label or "unlabeled"
        config.PROGRESSION_TEST_LABEL = runtime_state.session_label
        console_log(output_device, "session=" .. tostring(runtime_state.session_label))
        log_info("console-session label=" .. console_token(runtime_state.session_label))
        runtime_state.last_result = "session-set"
    elseif command == "mark" then
        local label = console_join_params(params, arg_start)
        runtime_state.last_mark = label ~= "" and label or "mark"
        console_log(output_device, "marked " .. tostring(runtime_state.last_mark))
        log_info("console-mark label=" .. console_token(runtime_state.last_mark)
            .. " command_id=" .. console_token(runtime_state.last_command_id)
            .. " last_result=" .. console_token(runtime_state.last_result))
        runtime_state.last_result = "marked"
    elseif command == "progress" or command == "progression" then
        queue_console_scan(output_device, "progression-scout", scan_progression)
    elseif command == "assets" or command == "asset" then
        queue_console_scan(output_device, "asset-scout", scan_target_assets)
    elseif command == "objects" or command == "object" or command == "trade" then
        queue_console_scan(output_device, "trade-object-scout", scan_loaded_trade_objects)
    elseif command == "exact" or command == "fields" then
        queue_console_scan(output_device, "exact-field-scout", scan_exact_fields)
    elseif command == "authority" then
        if config.ENABLE_AUTHORITY_COMMAND then
            queue_console_scan(output_device, "authority-function-scout", authority_class_hunt)
        else
            console_log(output_device, "authority scout disabled by default; set ENABLE_AUTHORITY_COMMAND=true only for a reviewed lab pass")
            log_info("console-authority disabled-by-default")
            runtime_state.last_result = "authority-disabled"
        end
    elseif command == "disable" or command == "stop" then
        config.SCANS_ENABLED = false
        console_log(output_device, "disabled further scans for this run")
        log_info("console-disable scans_enabled=false")
        runtime_state.last_result = "disabled"
    elseif command == "enable" then
        config.SCANS_ENABLED = true
        console_log(output_device, "enabled read-only scans for this run")
        log_info("console-enable scans_enabled=true")
        runtime_state.last_result = "enabled"
    elseif command == "handoff" then
        console_handoff(output_device)
        runtime_state.last_result = "handoff-ready"
    else
        console_log(output_device, "unknown tns command: " .. tostring(command))
        log_info("console-unknown command=" .. console_token(command))
        console_help(output_device)
        runtime_state.last_result = "unknown"
    end

    console_event("command-end", { command = runtime_state.last_command, result = runtime_state.last_result })
    return true
end

local function register_console_interface()
    if not config.ENABLE_CONSOLE_INTERFACE then
        runtime_state.console_status = "disabled"
        return
    end
    if type(RegisterConsoleCommandHandler) ~= "function" then
        runtime_state.console_status = "unavailable"
        log_info("console-interface unavailable reason=RegisterConsoleCommandHandler-missing")
        return
    end
    local command_name = config.CONSOLE_COMMAND ~= "" and config.CONSOLE_COMMAND or "tns"
    local ok, err = pcall(function()
        RegisterConsoleCommandHandler(command_name, handle_console_command)
    end)
    if ok then
        runtime_state.console_status = "registered:" .. command_name
        log_info("console-interface registered command=" .. command_name)
    else
        runtime_state.console_status = "failed"
        log_info("console-interface failed: " .. tostring(err))
    end
end

register_console_interface()

log_info("runtime-hotkeys disabled reason=testing-console-only use_console_command=" .. tostring(config.CONSOLE_COMMAND))
log_info(string.format(
    "%s loaded; lab-only read-only scout. hotkeys=removed console_command=%s scans_enabled=%s SafeMode=%s fileLog=%s paramMethodUnwrap=%s.",
    MOD_VERSION,
    tostring(config.CONSOLE_COMMAND),
    tostring(config.SCANS_ENABLED),
    tostring(config.SAFE_MODE),
    tostring(config.ENABLE_FILE_LOG),
    tostring(config.ENABLE_PARAM_METHOD_UNWRAP)
))
