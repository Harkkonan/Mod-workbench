local MOD_NAME = "WR_DrownedRuntimeScout"
local MOD_VERSION = "v001-narrow-read-only"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    LOG_LEVEL = "info",
    SCANS_ENABLED = "true",
    ENABLE_FILE_LOG = "true",
    ENABLE_CONSOLE_INTERFACE = "true",
    CONSOLE_COMMAND = "drownedrt",
    ENABLE_STARTUP_STATUS = "true",
    MAX_OBJECTS_PER_CLASS = "8",
    MAX_VALUE_LENGTH = "180",
    ENABLE_DIRECT_PROPERTY_PROBES = "false",
    DIRECT_PROPERTY_NAMES = "islandId,SpawnSeed,RespawnScheduled,RespawnPendingTimestampUtc",
    NAME_FILTERS = "Drowned,Crab_Drowned,R5BLGameplaySpawner,Spawner",
    TARGET_CLASSES = "BP_Mob_Drowned_Naked_C,BP_Mob_Drowned_Armored_C,BP_Mob_Drowned_Spitter_C,BP_Mob_Crab_Drowned_C,BP_Mob_AIController_Drowned_C,BP_Mob_AIController_Drowned_Spitter_C,BP_Mob_AIController_Crab_Drowned_C,R5BLGameplaySpawner,R5BLGameplaySpawner_V0_8_0,R5BLGameplaySpawner_V0_9_0",
}

local state = {
    console_status = "not-registered",
    last_report = "not-run",
    last_errors = 0,
    last_classes = 0,
    last_reported = 0,
}

local log_handle = nil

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
    config.ENABLE_STARTUP_STATUS = bool_config(config.ENABLE_STARTUP_STATUS)
    config.ENABLE_DIRECT_PROPERTY_PROBES = bool_config(config.ENABLE_DIRECT_PROPERTY_PROBES)
    config.MAX_OBJECTS_PER_CLASS = tonumber(config.MAX_OBJECTS_PER_CLASS) or 8
    config.MAX_VALUE_LENGTH = tonumber(config.MAX_VALUE_LENGTH) or 180
    config.DIRECT_PROPERTY_NAME_LIST = split_csv(config.DIRECT_PROPERTY_NAMES, false)
    config.NAME_FILTER_LIST = split_csv(config.NAME_FILTERS, true)
    config.TARGET_CLASS_LIST = split_csv(config.TARGET_CLASSES, false)
end

local function safe_fname(obj)
    if not obj then return nil end
    local ok, value = pcall(function() return obj:GetFName():ToString() end)
    if ok then return tostring(value) end
    return nil
end

local function safe_fullname(obj)
    if not obj then return nil end
    local ok, value = pcall(function() return obj:GetFullName() end)
    if ok then return tostring(value) end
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

local function clipped(value)
    local text = tostring(value or "<nil>"):gsub("[\r\n]+", " ")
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

local function describe_value(value)
    if value == nil then return "<nil>" end
    local kind = type(value)
    if kind == "string" or kind == "number" or kind == "boolean" then
        return tostring(value)
    end

    local ok_fullname, fullname = pcall(function() return value:GetFullName() end)
    if ok_fullname and fullname then return tostring(fullname) end

    local ok_text, text = pcall(function() return value:ToString() end)
    if ok_text and text then return tostring(text) end

    return tostring(value)
end

local function matches_filters(obj)
    if #(config.NAME_FILTER_LIST or {}) == 0 then return true end

    local haystack = string.lower(table.concat({
        safe_fname(obj) or "",
        safe_class_name(obj) or "",
        safe_fullname(obj) or "",
    }, " "))

    for _, pattern in ipairs(config.NAME_FILTER_LIST) do
        if pattern ~= "" and haystack:find(pattern, 1, true) then return true end
    end
    return false
end

local function maybe_log_direct_properties(label, obj)
    if not config.ENABLE_DIRECT_PROPERTY_PROBES then return end

    for _, prop_name in ipairs(config.DIRECT_PROPERTY_NAME_LIST or {}) do
        local value, readable = safe_property(obj, prop_name)
        if readable and value ~= nil then
            log_line(string.format(
                "%s       direct-prop [%s] %s=%s",
                LOG_PREFIX,
                label,
                prop_name,
                clipped(describe_value(value))
            ))
        end
    end
end

local function log_object(label, obj)
    log_line(string.format(
        "%s       object [%s] class=%s fname=%s full=%s",
        LOG_PREFIX,
        label,
        clipped(safe_class_name(obj)),
        clipped(safe_fname(obj) or "<unknown>"),
        clipped(safe_fullname(obj) or "<unknown>")
    ))
    maybe_log_direct_properties(label, obj)
end

local function scan_class(class_name)
    if type(FindAllOf) ~= "function" then
        state.last_errors = state.last_errors + 1
        log_line(string.format("%s class-scan class=%s unavailable reason=FindAllOf-missing", LOG_PREFIX, class_name))
        return 0
    end

    log_line(string.format("%s class-begin class=%s cap=%d", LOG_PREFIX, class_name, config.MAX_OBJECTS_PER_CLASS))

    local ok, objects = pcall(FindAllOf, class_name)
    if not ok or not objects then
        state.last_errors = state.last_errors + 1
        log_line(string.format("%s class-end class=%s unavailable result=%s", LOG_PREFIX, class_name, clipped(objects)))
        return 0
    end

    local enumerated = 0
    local matched = 0
    local reported = 0

    for _, obj in pairs(objects) do
        enumerated = enumerated + 1
        if is_valid(obj) and matches_filters(obj) then
            matched = matched + 1
            if reported < config.MAX_OBJECTS_PER_CLASS then
                reported = reported + 1
                log_object(class_name .. "#" .. tostring(reported), obj)
            end
        end
    end

    local capped = matched > reported
    log_line(string.format(
        "%s class-end class=%s enumerated=%d matched=%d reported=%d capped=%s",
        LOG_PREFIX,
        class_name,
        enumerated,
        matched,
        reported,
        tostring(capped)
    ))

    return reported
end

local function run_report()
    if not config.SCANS_ENABLED then
        log_line(string.format("%s skip report scans-disabled", LOG_PREFIX))
        return
    end

    state.last_errors = 0
    state.last_classes = 0
    state.last_reported = 0

    log_line(string.format(
        "%s === Drowned runtime scout start version=%s classes=%d readOnly=true dumpAllActors=false ===",
        LOG_PREFIX,
        MOD_VERSION,
        #config.TARGET_CLASS_LIST
    ))

    for _, class_name in ipairs(config.TARGET_CLASS_LIST or {}) do
        state.last_classes = state.last_classes + 1
        state.last_reported = state.last_reported + scan_class(class_name)
    end

    state.last_report = string.format("classes=%d reported=%d errors=%d", state.last_classes, state.last_reported, state.last_errors)
    log_line(string.format("%s === Drowned runtime scout end %s ===", LOG_PREFIX, state.last_report))
end

local function safe_call(label, fn)
    log_line(string.format("%s begin %s", LOG_PREFIX, label))
    local ok, result = pcall(fn)
    if not ok then
        state.last_errors = state.last_errors + 1
        state.last_report = "failed:" .. label
        log_line(string.format("%s warning %s failed: %s", LOG_PREFIX, label, clipped(result)))
        log_line(string.format("%s end %s failed", LOG_PREFIX, label))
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
    console_log(output_device, "DrownedRuntimeScout commands:")
    console_log(output_device, "drownedrt status | report | disable | enable | help")
    console_log(output_device, "No hotkeys. Report is read-only and class-capped. Do not use Dump All Actors for this workflow.")
end

local function console_status(output_device)
    console_log(output_device, string.format(
        "%s %s readOnly=true scans=%s classes=%d cap=%d directProps=%s last=%s console=%s",
        MOD_NAME,
        MOD_VERSION,
        tostring(config.SCANS_ENABLED),
        #config.TARGET_CLASS_LIST,
        config.MAX_OBJECTS_PER_CLASS,
        tostring(config.ENABLE_DIRECT_PROPERTY_PROBES),
        tostring(state.last_report),
        tostring(state.console_status)
    ))
end

local function handle_console_command(full_command, params, output_device)
    local command_name = tostring(config.CONSOLE_COMMAND or "drownedrt"):lower()
    local command = console_param(params, 1):lower()

    if command == command_name then
        command = console_param(params, 2):lower()
    end

    if command == "" or command == "help" or command == "?" then
        console_help(output_device)
    elseif command == "status" then
        console_status(output_device)
    elseif command == "report" or command == "run" then
        console_log(output_device, "queued Drowned runtime report; check UE4SS log and WR_DrownedRuntimeScout.log")
        run_on_game_thread(function() safe_call("console-report", run_report) end)
    elseif command == "disable" or command == "off" then
        config.SCANS_ENABLED = false
        console_log(output_device, "Drowned runtime scans disabled for this session.")
        log_info("scans disabled via console")
    elseif command == "enable" or command == "on" then
        config.SCANS_ENABLED = true
        console_log(output_device, "Drowned runtime scans enabled for this session.")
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

    local command_name = tostring(config.CONSOLE_COMMAND or "drownedrt")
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

if config.ENABLE_STARTUP_STATUS then
    log_info(string.format(
        "%s loaded; lab-only read-only scout. Console=%s classes=%d cap=%d directProps=%s.",
        MOD_VERSION,
        tostring(state.console_status),
        #config.TARGET_CLASS_LIST,
        config.MAX_OBJECTS_PER_CLASS,
        tostring(config.ENABLE_DIRECT_PROPERTY_PROBES)
    ))
end
