local MOD_NAME = "WR_TritonsTrumpetLootScout"
local MOD_VERSION = "v002-read-only-loot-scout"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    LOG_LEVEL = "info",
    ENABLE_CONSOLE_INTERFACE = "true",
    CONSOLE_COMMAND = "tritonloot",
    SAFE_MODE = "true",
    SCANS_ENABLED = "true",
    ENABLE_FILE_LOG = "true",
    LOAD_TARGET_ASSETS = "true",
    ENABLE_PARAM_METHOD_UNWRAP = "false",
    MAX_ARRAY_ENTRIES = "8",
    MAX_PROPERTIES_PER_OBJECT = "64",
    MAX_VALUE_LENGTH = "280",
}

local runtime_state = {
    console_sequence = 0,
    console_status = "not-registered",
    session_label = "unlabeled",
    last_command_id = "",
    last_command = "",
    last_result = "not-run",
    last_report = "not-run",
    last_found = 0,
    last_missed = 0,
}

local log_handle = nil

local exact_targets = {
    {
        label = "triton_pickup_params",
        path = "/Game/Gameplay/Foliage/PickupResources/DA_Coast_Jungle_PickupResource_TritonsTrumpet.DA_Coast_Jungle_PickupResource_TritonsTrumpet",
        props = {
            "Title",
            "LootParams",
            "DestroyLootSpawnSetup",
            "DamageableParams",
            "DestroySound",
            "DestroyEffect",
            "DestroyEffectMeshVariableName",
        },
    },
    {
        label = "triton_loot_table",
        path = "/R5BusinessRules/LootTables/PickupResource/DA_LT_PickupResource_TritonsTrumpet.DA_LT_PickupResource_TritonsTrumpet",
        props = {
            "LootTableId",
            "LootTableType",
            "LootData",
            "LootModifiers",
            "UIData",
        },
    },
    {
        label = "wood_item",
        path = "/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_Wood_T01.DA_DID_Resource_Wood_T01",
        props = {"ItemData", "ItemParams", "InventoryParams", "UIData", "ItemTag", "MaxStackSize", "Title", "Name"},
    },
    {
        label = "stone_item",
        path = "/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_Stone_T01.DA_DID_Resource_Stone_T01",
        props = {"ItemData", "ItemParams", "InventoryParams", "UIData", "ItemTag", "MaxStackSize", "Title", "Name"},
    },
    {
        label = "plant_fiber_item",
        path = "/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_FiberPlant_T01.DA_DID_Resource_FiberPlant_T01",
        props = {"ItemData", "ItemParams", "InventoryParams", "UIData", "ItemTag", "MaxStackSize", "Title", "Name"},
    },
    {
        label = "triton_item",
        path = "/R5BusinessRules/InventoryItems/DefaultItems/Resource/DA_DID_Resource_TritonsTrumpet_T01.DA_DID_Resource_TritonsTrumpet_T01",
        props = {"ItemData", "ItemParams", "InventoryParams", "UIData", "ItemTag", "MaxStackSize", "Title", "Name"},
    },
}

local field_probe_names = {
    "min", "max", "Min", "Max", "Weight", "LootItem", "LootTable",
    "ItemAttributeModifiers", "Item", "ItemData", "ItemParams",
    "InventoryItem", "InventoryItemParams", "InventoryParams", "UIData",
    "ItemTag", "MaxStackSize", "Title", "Name", "DisplayName", "Tag",
    "Path", "Object", "Value", "Data", "SoftObjectPath", "AssetPathName",
}

local function script_dir()
    local src = debug.getinfo(1, "S").source or ""
    local path = src:sub(1, 1) == "@" and src:sub(2) or src
    return path:match("^(.*[/\\])") or ""
end

local function trim(value)
    return (value or ""):gsub("^%s+", ""):gsub("%s+$", "")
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

local function load_config()
    local file = io.open(script_dir() .. "config.txt", "r")
    if file then
        for line in file:lines() do
            local key, value = line:gsub("#.*$", ""):match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
            value = trim(value)
            if key and config[key] ~= nil and value ~= "" then
                config[key] = value
            end
        end
        file:close()
    end

    config.LOG_LEVEL = tostring(config.LOG_LEVEL or "info"):lower()
    config.ENABLE_CONSOLE_INTERFACE = bool_config(config.ENABLE_CONSOLE_INTERFACE)
    config.CONSOLE_COMMAND = trim(config.CONSOLE_COMMAND or "tritonloot")
    config.SAFE_MODE = bool_config(config.SAFE_MODE)
    config.SCANS_ENABLED = bool_config(config.SCANS_ENABLED)
    config.ENABLE_FILE_LOG = bool_config(config.ENABLE_FILE_LOG)
    config.LOAD_TARGET_ASSETS = bool_config(config.LOAD_TARGET_ASSETS)
    config.ENABLE_PARAM_METHOD_UNWRAP = bool_config(config.ENABLE_PARAM_METHOD_UNWRAP)
    config.MAX_ARRAY_ENTRIES = tonumber(config.MAX_ARRAY_ENTRIES) or 8
    config.MAX_PROPERTIES_PER_OBJECT = tonumber(config.MAX_PROPERTIES_PER_OBJECT) or 64
    config.MAX_VALUE_LENGTH = tonumber(config.MAX_VALUE_LENGTH) or 280

    if config.SAFE_MODE then
        config.MAX_ARRAY_ENTRIES = math.min(config.MAX_ARRAY_ENTRIES, 8)
        config.MAX_PROPERTIES_PER_OBJECT = math.min(config.MAX_PROPERTIES_PER_OBJECT, 48)
        config.MAX_VALUE_LENGTH = math.min(config.MAX_VALUE_LENGTH, 240)
    end
end

local function open_file_log()
    if not config.ENABLE_FILE_LOG then return end

    local path = script_dir() .. MOD_NAME .. ".log"
    local handle = io.open(path, "a")
    if handle then
        log_handle = handle
        log_line(string.format("%s === session-start version=%s safeMode=%s readOnly=true ===", LOG_PREFIX, MOD_VERSION, tostring(config.SAFE_MODE)))
    else
        print(string.format("%s warning file-log unavailable path=%s", LOG_PREFIX, path))
    end
end

local function safe_call(label, fn)
    if not config.SCANS_ENABLED then
        log_line(string.format("%s skip %s scans-disabled", LOG_PREFIX, label))
        runtime_state.last_result = "skipped-scans-disabled"
        return nil
    end

    log_line(string.format("%s begin %s", LOG_PREFIX, label))
    local ok, result = pcall(fn)
    if not ok then
        local text = tostring(result or "<nil>"):gsub("[\r\n]+", " ")
        if #text > config.MAX_VALUE_LENGTH then
            text = text:sub(1, config.MAX_VALUE_LENGTH) .. "...<clipped>"
        end
        log_line(string.format("%s warning %s failed: %s", LOG_PREFIX, label, text))
        log_line(string.format("%s end %s failed", LOG_PREFIX, label))
        runtime_state.last_result = "failed:" .. label
        return nil
    end

    log_line(string.format("%s end %s", LOG_PREFIX, label))
    return result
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

    local ok_array_num, array_num = pcall(function() return value:GetArrayNum() end)
    if ok_array_num and type(array_num) == "number" then return array_num end

    return nil
end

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
    for _, field_name in ipairs(field_probe_names) do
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
            if depth < 1 then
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

    for index = 1, math.min(count, config.MAX_ARRAY_ENTRIES) do
        local item = nil
        pcall(function() item = value[index] end)
        log_line(string.format("%s       exact-array-entry %02d [%s] value=%s", LOG_PREFIX, index, label, clipped(item)))
        probe_value_fields(label .. "[" .. tostring(index) .. "]", item, 0)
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
            log_line(string.format(
                "%s       static-found candidate=%s class=%s name=%s",
                LOG_PREFIX,
                candidate,
                safe_class_name(found),
                safe_fullname(found) or "<unknown>"
            ))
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
            log_line(string.format(
                "%s       load-found candidate=%s class=%s name=%s",
                LOG_PREFIX,
                candidate,
                safe_class_name(result),
                safe_fullname(result) or "<unknown>"
            ))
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
    log_line(string.format("%s === Triton loot scout start version=%s targets=%d session=%s ===", LOG_PREFIX, MOD_VERSION, #exact_targets, runtime_state.session_label))

    local found_count = 0
    local missed_count = 0

    for index, target in ipairs(exact_targets) do
        log_line(string.format("%s target-begin %02d label=%s path=%s", LOG_PREFIX, index, target.label, target.path))

        local obj, route = resolve_target(target.path)
        if is_valid(obj) then
            found_count = found_count + 1
            log_line(string.format(
                "%s target-found label=%s route=%s class=%s name=%s",
                LOG_PREFIX,
                target.label,
                route,
                safe_class_name(obj),
                safe_fullname(obj) or "<unknown>"
            ))
            inspect_exact_object(target.label, obj, target.props)
        else
            missed_count = missed_count + 1
            log_line(string.format("%s target-miss label=%s path=%s", LOG_PREFIX, target.label, target.path))
        end

        log_line(string.format("%s target-end label=%s", LOG_PREFIX, target.label))
    end

    runtime_state.last_found = found_count
    runtime_state.last_missed = missed_count
    runtime_state.last_report = string.format("targets=%d found=%d missed=%d", #exact_targets, found_count, missed_count)
    runtime_state.last_result = "complete"

    log_line(string.format("%s === Triton loot scout end %s ===", LOG_PREFIX, runtime_state.last_report))
end

local function run_on_game_thread(fn)
    if type(ExecuteInGameThread) == "function" then
        ExecuteInGameThread(fn)
    else
        fn()
    end
end

local function console_token(value)
    local text = tostring(value or "")
    text = text:gsub("[\r\n\t]+", " "):gsub("%s+", "_")
    if #text > 120 then text = text:sub(1, 120) .. "...<clipped>" end
    if text == "" then return "-" end
    return text
end

local function next_console_command_id()
    runtime_state.console_sequence = runtime_state.console_sequence + 1
    return string.format("tritonloot-%s-%04d", os.date("%H%M%S"), runtime_state.console_sequence)
end

local function console_log(output_device, line)
    local text = tostring(line or "")
    if output_device and type(output_device.Log) == "function" then
        pcall(function() output_device:Log(text) end)
    end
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

local function status_lines()
    return {
        "WR_TritonsTrumpetLootScout status:",
        "Build: " .. MOD_VERSION .. " session=" .. tostring(runtime_state.session_label),
        "Input: console-only hotkeys=removed command=" .. tostring(config.CONSOLE_COMMAND),
        "Scans: enabled=" .. tostring(config.SCANS_ENABLED)
            .. " safeMode=" .. tostring(config.SAFE_MODE)
            .. " loadTargetAssets=" .. tostring(config.LOAD_TARGET_ASSETS),
        "Caps: arrays=" .. tostring(config.MAX_ARRAY_ENTRIES)
            .. " properties=" .. tostring(config.MAX_PROPERTIES_PER_OBJECT)
            .. " valueLength=" .. tostring(config.MAX_VALUE_LENGTH),
        "Targets: " .. tostring(#exact_targets),
        "Last: result=" .. tostring(runtime_state.last_result)
            .. " report=" .. tostring(runtime_state.last_report)
            .. " found=" .. tostring(runtime_state.last_found)
            .. " missed=" .. tostring(runtime_state.last_missed),
        "Console: " .. tostring(runtime_state.console_status),
    }
end

local function console_status(output_device)
    for _, line in ipairs(status_lines()) do
        console_log(output_device, line)
        log_info("console-status " .. line)
    end
    console_event("status", { result = runtime_state.last_result, report = runtime_state.last_report })
end

local function console_help(output_device)
    local lines = {
        "WR_TritonsTrumpetLootScout commands:",
        "tritonloot report   - read-only exact-path scout for pickup params, loot table, and four item paths",
        "tritonloot status   - print scout state",
        "tritonloot session X - label this run, for example beach_pickup_loaded",
        "tritonloot mark X   - write a marker into the log",
        "tritonloot handoff  - emit Workbench analysis markers",
        "tritonloot disable  - disable further scans for this run",
        "tritonloot enable   - re-enable read-only scans for this run",
        "No hotkeys are registered.",
    }

    for _, line in ipairs(lines) do
        console_log(output_device, line)
        log_info("console-help " .. line)
    end
    console_event("help", { result = "printed" })
end

local function queue_report(output_device)
    runtime_state.last_result = "queued"
    console_log(output_device, "queued Triton loot scout report; check UE4SS log and WR_TritonsTrumpetLootScout.log")
    console_event("action-queued", { action = "loot-report" })

    run_on_game_thread(function()
        safe_call("console-report", run_report)
    end)
end

local function console_handoff(output_device)
    console_log(output_device, "Workbench handoff markers emitted. Use Logs > Copy + Prepare Analysis.")
    for _, line in ipairs(status_lines()) do
        log_info("console-status " .. line)
    end
    log_info("console-handoff focus=tritonloot pickup-params loot-table LootTableType LootData exact-prop exact-array field-probe-prop target-found target-miss errors crashes")
    console_event("handoff", { result = "ready" })
end

local function handle_console_command(full_command, params, output_device)
    runtime_state.last_command_id = next_console_command_id()

    local command = console_param(params, 1):lower()
    local arg_start = 2
    if command == tostring(config.CONSOLE_COMMAND or "tritonloot"):lower() then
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
        console_log(output_device, "session=" .. runtime_state.session_label)
        log_info("console-session label=" .. console_token(runtime_state.session_label))
        runtime_state.last_result = "session-set"
    elseif command == "mark" then
        local label = console_join_params(params, arg_start)
        local mark = label ~= "" and label or "mark"
        console_log(output_device, "marked " .. mark)
        log_info("console-mark label=" .. console_token(mark) .. " command_id=" .. console_token(runtime_state.last_command_id))
        runtime_state.last_result = "marked"
    elseif command == "report" or command == "run" or command == "exact" or command == "fields" then
        queue_report(output_device)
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
        console_log(output_device, "unknown tritonloot command: " .. tostring(command))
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

    local command_name = config.CONSOLE_COMMAND ~= "" and config.CONSOLE_COMMAND or "tritonloot"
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

load_config()
open_file_log()
register_console_interface()

log_info("runtime-hotkeys disabled reason=testing-console-only use_console_command=" .. tostring(config.CONSOLE_COMMAND))
log_info(string.format(
    "%s loaded; lab-only read-only scout. hotkeys=removed console_command=%s targets=%d scans_enabled=%s safeMode=%s fileLog=%s paramMethodUnwrap=%s.",
    MOD_VERSION,
    tostring(config.CONSOLE_COMMAND),
    #exact_targets,
    tostring(config.SCANS_ENABLED),
    tostring(config.SAFE_MODE),
    tostring(config.ENABLE_FILE_LOG),
    tostring(config.ENABLE_PARAM_METHOD_UNWRAP)
))
