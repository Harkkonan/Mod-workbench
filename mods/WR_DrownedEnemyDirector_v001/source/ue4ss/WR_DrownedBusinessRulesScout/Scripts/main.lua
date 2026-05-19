local MOD_NAME = "WR_DrownedBusinessRulesScout"
local MOD_VERSION = "v001-read-only-loadobject"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    LOG_LEVEL = "info",
    REPORT_KEY = "F10",
    DISABLE_SCANS_KEY = "F11",
    SCANS_ENABLED = "true",
    ENABLE_FILE_LOG = "true",
    ENABLE_CONSOLE_INTERFACE = "true",
    CONSOLE_COMMAND = "drownedbr",
    LOAD_TARGET_ASSETS = "true",
    MAX_PROPERTIES_PER_OBJECT = "32",
    MAX_ARRAY_ENTRIES = "6",
    MAX_VALUE_LENGTH = "240",
    PROPERTY_FILTER = "loot,drop,item,table,override,chance,weight,count,amount,min,max,preset,custom,mesh,morph,body,type,equipment,weapon,ability,effect,tag,archetype,param,row,reward",
    PROPERTY_NAMES = "LootTable,LootTables,OverrideLootTable,OverridenLootTable,OverriddenLootTable,LootParams,LootDropParams,Loot,Rows,Items,Item,ItemParams,ItemDefinition,InventoryItem,DropItems,Rewards,Min,Max,Amount,Count,Chance,Weight,Preset,Archetype,CustomizationParams,CompositeMesh,CompositeMeshComponentParams,MorphParams,BodyTypesParams,Equipment,Weapon,Ability,GameplayEffect,Tags",
    TARGET_ASSETS = "/R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_Preset_Archetype01.DA_Mob_Regular_Drowned_Preset_Archetype01,/R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_CompositeMeshComponentPresetParams.DA_Mob_Regular_Drowned_CompositeMeshComponentPresetParams,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_Drowned_Final.DA_LT_Mob_Drowned_Final,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_Drowned_Final_2.DA_LT_Mob_Drowned_Final_2,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_Drowned_Final_3.DA_LT_Mob_Drowned_Final_3,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_Drowned_Final_4.DA_LT_Mob_Drowned_Final_4,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final.DA_LT_Mob_DrownedArmor_Final,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_2.DA_LT_Mob_DrownedArmor_Final_2,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_3.DA_LT_Mob_DrownedArmor_Final_3,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_4.DA_LT_Mob_DrownedArmor_Final_4,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_OldKey.DA_LT_Mob_DrownedArmor_Final_OldKey,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedArmor_Final_2_OldKey.DA_LT_Mob_DrownedArmor_Final_2_OldKey,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedCrab_Final.DA_LT_Mob_DrownedCrab_Final,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedCrab_Final_2.DA_LT_Mob_DrownedCrab_Final_2,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedCrab_Final_3.DA_LT_Mob_DrownedCrab_Final_3,/R5BusinessRules/LootTables/Mobs/DA_LT_Mob_DrownedCrab_Final_4.DA_LT_Mob_DrownedCrab_Final_4,/R5BusinessRules/LootTablesOverrides/Mobs/DA_ODL_Mob_Drowned.DA_ODL_Mob_Drowned,/R5BusinessRules/LootTablesOverrides/Mobs/DA_ODL_Mob_DrownedArmor.DA_ODL_Mob_DrownedArmor,/R5BusinessRules/LootTablesOverrides/Mobs/DA_ODL_Mob_DrownedCrab.DA_ODL_Mob_DrownedCrab",
}

local state = {
    console_status = "not-registered",
    last_report = "not-run",
    last_found = 0,
    last_missed = 0,
    last_targets = 0,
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

local function log_info(message)
    if config.LOG_LEVEL ~= "quiet" then
        log_line(LOG_PREFIX .. " " .. message)
    end
end

local function open_file_log()
    if not config.ENABLE_FILE_LOG then return end

    local path = script_dir() .. MOD_NAME .. ".log"
    local handle = io.open(path, "a")
    if handle then
        log_handle = handle
        log_line(string.format("%s === session-start version=%s readOnly=true ===", LOG_PREFIX, MOD_VERSION))
    else
        print(string.format("%s warning file-log unavailable path=%s", LOG_PREFIX, path))
    end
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

    config.SCANS_ENABLED = bool_config(config.SCANS_ENABLED)
    config.ENABLE_FILE_LOG = bool_config(config.ENABLE_FILE_LOG)
    config.ENABLE_CONSOLE_INTERFACE = bool_config(config.ENABLE_CONSOLE_INTERFACE)
    config.LOAD_TARGET_ASSETS = bool_config(config.LOAD_TARGET_ASSETS)
    config.MAX_PROPERTIES_PER_OBJECT = tonumber(config.MAX_PROPERTIES_PER_OBJECT) or 32
    config.MAX_ARRAY_ENTRIES = tonumber(config.MAX_ARRAY_ENTRIES) or 6
    config.MAX_VALUE_LENGTH = tonumber(config.MAX_VALUE_LENGTH) or 240
    config.PROPERTY_PATTERNS = split_csv(config.PROPERTY_FILTER, true)
    config.PROPERTY_NAME_LIST = split_csv(config.PROPERTY_NAMES, false)
    config.TARGET_ASSET_LIST = split_csv(config.TARGET_ASSETS, false)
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
    if not value or type(value) == "string" then return nil end

    local ok_len, count = pcall(function() return #value end)
    if ok_len and type(count) == "number" then return count end

    local ok_num, num = pcall(function() return value:Num() end)
    if ok_num and type(num) == "number" then return num end

    return nil
end

local function dump_array(label, value)
    local count = safe_len(value)
    if not count or count <= 0 then return end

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

local function matches_any(value, patterns)
    local haystack = tostring(value or ""):lower()
    for _, pattern in ipairs(patterns or {}) do
        if pattern ~= "" and haystack:find(pattern, 1, true) then return true end
    end
    return false
end

local function dump_direct_property_probes(label, obj)
    if not is_valid(obj) then return 0 end

    local printed = 0
    for _, prop_name in ipairs(config.PROPERTY_NAME_LIST or {}) do
        local value, readable = safe_property(obj, prop_name)
        if readable and value ~= nil then
            printed = printed + 1
            log_line(string.format(
                "%s       direct-prop %02d [%s] %s value=%s",
                LOG_PREFIX,
                printed,
                label,
                prop_name,
                clipped(value)
            ))
            dump_array(label .. "." .. prop_name, value)
        end
    end

    return printed
end

local function dump_filtered_properties(label, obj)
    if not is_valid(obj) then return 0 end

    local printed = 0
    local ok_class, klass = pcall(function() return obj:GetClass() end)
    if not ok_class or not klass then return 0 end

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
                    "%s       filtered-prop %02d [%s] %s.%s readable=%s value=%s",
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

    return printed
end

local function package_and_object(asset_path)
    local package_path, object_name = asset_path:match("^(.-)%.([^%.]+)$")
    if package_path and object_name then
        return package_path, object_name, asset_path
    end

    object_name = asset_path:match("([^/]+)$") or asset_path
    return asset_path, object_name, asset_path .. "." .. object_name
end

local function add_unique(list, seen, value)
    if value and value ~= "" and not seen[value] then
        seen[value] = true
        list[#list + 1] = value
    end
end

local function static_find_variants(asset_path)
    local package_path, object_name, full_object_path = package_and_object(asset_path)
    local candidates = {}
    local seen = {}
    add_unique(candidates, seen, asset_path)
    add_unique(candidates, seen, full_object_path)
    add_unique(candidates, seen, package_path)
    add_unique(candidates, seen, object_name)

    for _, candidate in ipairs(candidates) do
        local found = nil
        pcall(function() found = StaticFindObject(candidate) end)
        if is_valid(found) then
            log_line(string.format("%s       static-found candidate=%s class=%s name=%s", LOG_PREFIX, candidate, safe_class_name(found), safe_fullname(found) or "<unknown>"))
            return found
        end
        log_line(string.format("%s       static-miss candidate=%s", LOG_PREFIX, candidate))
    end

    return nil
end

local function load_asset_variants(asset_path)
    if not config.LOAD_TARGET_ASSETS then return nil end

    local package_path, _, full_object_path = package_and_object(asset_path)
    local candidates = {}
    local seen = {}
    add_unique(candidates, seen, package_path)
    add_unique(candidates, seen, full_object_path)
    add_unique(candidates, seen, asset_path)

    for _, candidate in ipairs(candidates) do
        local ok_load, result = pcall(function() return LoadAsset(candidate) end)
        if ok_load and is_valid(result) then
            log_line(string.format("%s       load-found candidate=%s class=%s name=%s", LOG_PREFIX, candidate, safe_class_name(result), safe_fullname(result) or "<unknown>"))
            return result
        end

        local result_text = ok_load and clipped(result) or clipped("error:" .. tostring(result))
        log_line(string.format("%s       load-miss candidate=%s result=%s", LOG_PREFIX, candidate, result_text))

        local found = static_find_variants(candidate)
        if is_valid(found) then return found end
    end

    return nil
end

local function resolve_target(asset_path)
    local found = static_find_variants(asset_path)
    if is_valid(found) then return found, "static" end

    found = load_asset_variants(asset_path)
    if is_valid(found) then return found, "load" end

    return nil, "miss"
end

local function run_report()
    log_line(string.format("%s === Drowned BusinessRules runtime load scout start version=%s targets=%d ===", LOG_PREFIX, MOD_VERSION, #config.TARGET_ASSET_LIST))

    local found_count = 0
    local missed_count = 0

    for index, asset_path in ipairs(config.TARGET_ASSET_LIST) do
        local label = string.format("target%02d", index)
        log_line(string.format("%s target-begin [%s] path=%s", LOG_PREFIX, label, asset_path))

        local obj, route = resolve_target(asset_path)
        if is_valid(obj) then
            found_count = found_count + 1
            log_line(string.format(
                "%s target-found [%s] route=%s class=%s name=%s",
                LOG_PREFIX,
                label,
                route,
                safe_class_name(obj),
                safe_fullname(obj) or "<unknown>"
            ))

            local direct_count = dump_direct_property_probes(label, obj)
            local filtered_count = dump_filtered_properties(label, obj)
            if direct_count == 0 and filtered_count == 0 then
                log_line(string.format("%s       no readable target properties [%s]", LOG_PREFIX, label))
            end
        else
            missed_count = missed_count + 1
            log_line(string.format("%s target-miss [%s] path=%s", LOG_PREFIX, label, asset_path))
        end

        log_line(string.format("%s target-end [%s]", LOG_PREFIX, label))
    end

    state.last_targets = #config.TARGET_ASSET_LIST
    state.last_found = found_count
    state.last_missed = missed_count
    state.last_report = string.format("targets=%d found=%d missed=%d", state.last_targets, state.last_found, state.last_missed)

    log_line(string.format("%s === Drowned BusinessRules runtime load scout end %s ===", LOG_PREFIX, state.last_report))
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
        if #text > 260 then text = text:sub(1, 260) .. "...<clipped>" end
        log_line(string.format("%s warning %s failed: %s", LOG_PREFIX, label, text))
        log_line(string.format("%s end %s failed", LOG_PREFIX, label))
        state.last_report = "failed:" .. label
        return nil
    end

    log_line(string.format("%s end %s", LOG_PREFIX, label))
    return result
end

local function run_on_game_thread(fn)
    if type(ExecuteInGameThread) == "function" then
        ExecuteInGameThread(fn)
    else
        fn()
    end
end

local function console_param(params, index)
    if params and params[index] ~= nil then return tostring(params[index]) end
    return ""
end

local function console_log(output_device, line)
    if output_device and output_device.Log then output_device:Log(tostring(line)) end
end

local function console_help(output_device)
    console_log(output_device, "DrownedBusinessRulesScout commands:")
    console_log(output_device, "drownedbr status | report | disable | enable | help")
    console_log(output_device, "F10 runs report, F11 disables scans for this session.")
end

local function console_status(output_device)
    console_log(output_device, string.format(
        "%s %s readOnly=true scans=%s targets=%d last=%s console=%s",
        MOD_NAME,
        MOD_VERSION,
        tostring(config.SCANS_ENABLED),
        #config.TARGET_ASSET_LIST,
        tostring(state.last_report),
        tostring(state.console_status)
    ))
end

local function handle_console_command(full_command, params, output_device)
    local command_name = tostring(config.CONSOLE_COMMAND or "drownedbr"):lower()
    local command = console_param(params, 1):lower()

    if command == command_name then
        command = console_param(params, 2):lower()
    end

    if command == "" or command == "help" or command == "?" then
        console_help(output_device)
    elseif command == "status" then
        console_status(output_device)
    elseif command == "report" or command == "run" or command == "f10" then
        console_log(output_device, "queued Drowned BusinessRules report; check UE4SS log and WR_DrownedBusinessRulesScout.log")
        run_on_game_thread(function() safe_call("console-report", run_report) end)
    elseif command == "disable" or command == "off" or command == "f11" then
        config.SCANS_ENABLED = false
        console_log(output_device, "Drowned BusinessRules scans disabled for this session.")
        log_info("scans disabled via console")
    elseif command == "enable" or command == "on" then
        config.SCANS_ENABLED = true
        console_log(output_device, "Drowned BusinessRules scans enabled for this session.")
        log_info("scans enabled via console")
    else
        console_log(output_device, "unknown command: " .. command)
        console_help(output_device)
    end

    return true
end

local function register_console_interface()
    if not config.ENABLE_CONSOLE_INTERFACE then
        state.console_status = "disabled"
        return
    end
    if type(RegisterConsoleCommandHandler) ~= "function" then
        state.console_status = "unavailable"
        log_info("console-interface unavailable reason=RegisterConsoleCommandHandler-missing")
        return
    end

    local command_name = tostring(config.CONSOLE_COMMAND or "drownedbr")
    local ok, err = pcall(function() RegisterConsoleCommandHandler(command_name, handle_console_command) end)
    if ok then
        state.console_status = "registered:" .. command_name
        log_info("console-interface registered command=" .. command_name)
    else
        state.console_status = "failed"
        log_info("console-interface failed: " .. tostring(err))
    end
end

load_config()
open_file_log()
register_console_interface()

local report_key = key_lookup[string.upper(config.REPORT_KEY or "F10")] or Key.F10
local disable_key = key_lookup[string.upper(config.DISABLE_SCANS_KEY or "F11")] or Key.F11

RegisterKeyBind(report_key, function()
    run_on_game_thread(function() safe_call("hotkey-report", run_report) end)
end)

RegisterKeyBind(disable_key, function()
    config.SCANS_ENABLED = false
    log_line(string.format("%s disabled scans via %s", LOG_PREFIX, config.DISABLE_SCANS_KEY))
end)

log_info(string.format(
    "%s loaded; lab-only read-only scout. Hotkeys: %s report, %s disable. Console=%s. Targets=%d fileLog=%s.",
    MOD_VERSION,
    config.REPORT_KEY,
    config.DISABLE_SCANS_KEY,
    tostring(state.console_status),
    #config.TARGET_ASSET_LIST,
    tostring(config.ENABLE_FILE_LOG)
))

