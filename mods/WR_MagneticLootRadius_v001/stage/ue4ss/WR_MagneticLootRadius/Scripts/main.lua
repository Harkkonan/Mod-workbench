local MOD_NAME = "WR_MagneticLootRadius"
local MOD_VERSION = "v003-test-cockpit"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    LOG_LEVEL = "info",
    LOG_TO_FILE = "true",
    SAFE_MODE = "true",
    APPLY_ON_STARTUP = "false",
    STARTUP_REPORT_IN_SAFE_MODE = "true",
    REAPPLY_AFTER_EXPLICIT_APPLY = "true",
    APPLY_DELAY_MS = "2500,8000,16000,30000",
    TEST_RADII = "400,600,800,1200,1600,2000",
    TEST_APPLY_ON_STEP = "true",
    TEST_REPORT_AFTER_STEP = "false",
    PATCH_MAGNET_RADIUS = "true",
    MAGNET_RADIUS = "800",
    PATCH_INTERACTION_DISTANCE = "false",
    INTERACTION_DISTANCE = "800",
    ABILITY_CLASSES = "GA_Loot_AutoPickup_C,R5Ability_Loot_AutoPickup",
    ABILITY_OBJECT_NAME_FILTER = "GA_Loot_AutoPickup,AutoPickup,R5Ability_Loot_AutoPickup",
    INCLUDE_CLASS_DEFAULT_OBJECTS = "true",
    MAX_CLASS_SCAN_OBJECTS = "6000",
    ENABLE_STATIC_ABILITY_LOOKUP = "false",
    ABILITY_STATIC_OBJECT_PATHS = "/Game/Gameplay/Character/Player/GameplayAbilities/Loot/GA_Loot_AutoPickup.Default__GA_Loot_AutoPickup_C,/Game/Gameplay/Character/Player/GameplayAbilities/Loot/GA_Loot_AutoPickup.GA_Loot_AutoPickup_C",
    INTERACTION_CLASSES = "R5InteractionTargetParams,R5InteractionTargetDataAsset,DataAsset",
    INTERACTION_OBJECT_NAME_FILTER = "DA_InteractionTarget_PickupResource,DA_InteractionTarget_WaterPickupResource",
    REGISTER_ABILITY_HOOKS = "true",
    ABILITY_HOOKS = "/Script/R5.R5Ability_Loot_AutoPickup:ActivateWhenInitialized,/Script/R5.R5Ability_Loot_AutoPickup:ActivateAbility",
    ABILITY_HOOK_RETRY_DELAY_MS = "10000,30000,60000",
    ENABLE_CONSOLE_INTERFACE = "true",
    CONSOLE_COMMAND = "magloot",
    ENABLE_DASHBOARD_COMMAND_BRIDGE = "true",
    DASHBOARD_COMMAND_FILE = "dashboard-command.txt",
    DASHBOARD_ACK_FILE = "dashboard-command-ack.txt",
    DASHBOARD_COMMAND_POLL_MS = "1000",
    DASHBOARD_COMMAND_MAX_BYTES = "4096",
    APPLY_KEY = "F8",
    DISABLE_KEY = "F7",
    NEXT_TEST_KEY = "F9",
    REPORT_KEY = "F10",
    SAMPLE_LIMIT = "16",
}

local key_lookup = {}
if Key then
    key_lookup = {
        F1 = Key.F1, F2 = Key.F2, F3 = Key.F3, F4 = Key.F4,
        F5 = Key.F5, F6 = Key.F6, F7 = Key.F7, F8 = Key.F8,
        F9 = Key.F9, F10 = Key.F10, F11 = Key.F11,
    }
end

local state = {
    passes = 0,
    report_passes = 0,
    errors = 0,
    hook_hits = 0,
    hooked_paths = 0,
    hook_retry_scheduled = 0,
    cdo_scanned = 0,
    cdo_matched = 0,
    static_lookups = 0,
    static_found = 0,
    disabled = false,
    explicit_apply_seen = false,
    test_index = 0,
    test_runs = 0,
    last_test_radius = "",
    last_test_label = "",
    session_label = "",
    marks = 0,
    startup_scheduled = 0,
    magnet_scanned = 0,
    magnet_matched = 0,
    magnet_readable = 0,
    magnet_changed = 0,
    magnet_already = 0,
    interaction_scanned = 0,
    interaction_matched = 0,
    interaction_readable = 0,
    interaction_changed = 0,
    interaction_already = 0,
    console_status = "not-started",
    dashboard_bridge_status = "not-started",
    dashboard_command_file = "",
    dashboard_ack_file = "",
    last_result = "not-run",
    last_summary = "not-run",
    last_error = "",
    last_command = "",
    last_dashboard_command_id = "",
    last_dashboard_result = "",
    samples = {},
}

local dashboard_bridge_busy = false
local hook_registered_paths = {}

local function script_dir()
    local src = debug.getinfo(1, "S").source or ""
    local path = src:sub(1, 1) == "@" and src:sub(2) or src
    return path:match("^(.*[/\\])") or ""
end

local function trim(value)
    return (tostring(value or "")):gsub("^%s+", ""):gsub("%s+$", "")
end

local function split_csv_raw(value)
    local parts = {}
    for part in tostring(value or ""):gmatch("([^,]+)") do
        local item = trim(part)
        if item ~= "" then parts[#parts + 1] = item end
    end
    return parts
end

local function split_csv_lower(value)
    local parts = {}
    for _, item in ipairs(split_csv_raw(value)) do
        parts[#parts + 1] = item:lower()
    end
    return parts
end

local function config_bool(key, fallback)
    local value = config[key]
    if value == nil then return fallback end
    local text = tostring(value):lower()
    if text == "true" or text == "1" or text == "yes" or text == "on" then return true end
    if text == "false" or text == "0" or text == "no" or text == "off" then return false end
    return fallback
end

local function to_number(key, fallback)
    local value = tonumber(config[key])
    if value == nil then return fallback end
    return value
end

local function to_int(key, fallback)
    local value = math.floor(to_number(key, fallback))
    return value
end

local function load_config()
    local f = io.open(script_dir() .. "config.txt", "r")
    if not f then return end
    for line in f:lines() do
        local cleaned = line:gsub("#.*$", "")
        local key, value = cleaned:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if key and config[key] ~= nil then
            value = trim(value)
            if value ~= "" then config[key] = value end
        end
    end
    f:close()

    config.ABILITY_CLASS_LIST = split_csv_raw(config.ABILITY_CLASSES)
    config.ABILITY_FILTER_LIST = split_csv_lower(config.ABILITY_OBJECT_NAME_FILTER)
    config.INTERACTION_CLASS_LIST = split_csv_raw(config.INTERACTION_CLASSES)
    config.INTERACTION_FILTER_LIST = split_csv_lower(config.INTERACTION_OBJECT_NAME_FILTER)
    config.APPLY_DELAY_LIST = split_csv_raw(config.APPLY_DELAY_MS)
    config.ABILITY_HOOK_LIST = split_csv_raw(config.ABILITY_HOOKS)
    config.ABILITY_HOOK_RETRY_LIST = split_csv_raw(config.ABILITY_HOOK_RETRY_DELAY_MS)
    config.ABILITY_STATIC_PATH_LIST = split_csv_raw(config.ABILITY_STATIC_OBJECT_PATHS)
    config.TEST_RADIUS_LIST = split_csv_raw(config.TEST_RADII)
end

local function should_print(level)
    if config.LOG_LEVEL == "quiet" then return false end
    if level == "debug" and config.LOG_LEVEL ~= "debug" then return false end
    return true
end

local function append_log(line)
    if not config_bool("LOG_TO_FILE", true) then return end
    local path = script_dir() .. MOD_NAME .. ".log"
    local file = io.open(path, "a")
    if not file then return end
    file:write(os.date("%Y-%m-%d %H:%M:%S") .. " " .. line .. "\n")
    file:close()
end

local function log(level, message)
    local line = LOG_PREFIX .. " " .. tostring(message or "")
    if should_print(level) then print(line) end
    append_log(line)
end

local function log_info(message)
    log("info", message)
end

local function token(value)
    local text = tostring(value or ""):gsub("[%c\r\n\t]", " ")
    text = trim(text):gsub("%s+", "_")
    if #text > 180 then text = text:sub(1, 177) .. "..." end
    return text
end

local function is_valid(obj)
    if not obj then return false end
    local ok, valid = pcall(function() return obj:IsValid() end)
    return ok and valid
end

local function unwrap_unreal_param(value)
    if value == nil then return nil end
    if is_valid(value) then return value end
    local ok_get, got = pcall(function() return value:Get() end)
    if ok_get and got ~= nil then return got end
    return value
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
    if not obj then return nil end
    local ok, klass = pcall(function() return obj:GetClass() end)
    if not ok or not klass then return nil end
    return safe_fname(klass)
end

local function object_text(obj)
    return table.concat({
        safe_class_name(obj) or "",
        safe_fname(obj) or "",
        safe_fullname(obj) or "",
    }, " ")
end

local function text_matches_filters(text, filters)
    if not filters or #filters == 0 then return true end
    local lower = tostring(text or ""):lower()
    for _, filter in ipairs(filters) do
        if lower:find(filter, 1, true) then return true end
    end
    return false
end

local function safe_property(obj, prop_name)
    if not obj then return nil, false end
    local ok, value = pcall(function() return obj[prop_name] end)
    if ok then return value, true end
    return nil, false
end

local function sample_limit()
    return math.max(0, to_int("SAMPLE_LIMIT", 16))
end

local function add_sample(kind, obj, prop_name, before, after, note)
    if #state.samples >= sample_limit() then return end
    state.samples[#state.samples + 1] = string.format(
        "%s prop=%s before=%s after=%s note=%s object=%s",
        tostring(kind),
        tostring(prop_name),
        tostring(before),
        tostring(after),
        tostring(note or ""),
        token(safe_fullname(obj) or safe_fname(obj) or "<unknown>")
    )
end

local function object_seen_key(obj)
    return safe_fullname(obj) or safe_fname(obj) or tostring(obj)
end

local function add_found_object(found, seen, obj, filters)
    obj = unwrap_unreal_param(obj)
    if not is_valid(obj) then return false end
    if not text_matches_filters(object_text(obj), filters) then return false end
    local key = object_seen_key(obj)
    if seen[key] then return false end
    seen[key] = true
    found[#found + 1] = obj
    return true
end

local function text_matches_target_class(text, class_names, filters)
    if text_matches_filters(text, filters) then return true end
    local lower = tostring(text or ""):lower()
    for _, raw_name in ipairs(class_names or {}) do
        local class_name = tostring(raw_name or ""):lower()
        if class_name ~= "" and lower:find(class_name, 1, true) then return true end
        local without_suffix = class_name:gsub("_c$", "")
        if without_suffix ~= "" and lower:find(without_suffix, 1, true) then return true end
    end
    return false
end

local function get_class_default_object(klass)
    local value, readable = safe_property(klass, "ClassDefaultObject")
    if readable and is_valid(value) then return value, "ClassDefaultObject" end

    local method = nil
    local ok_method = pcall(function() method = klass.GetDefaultObject end)
    if ok_method and type(method) == "function" then
        local ok_cdo, cdo = pcall(function() return klass:GetDefaultObject() end)
        if ok_cdo and is_valid(cdo) then return cdo, "GetDefaultObject" end
    end

    return nil, "unavailable"
end

local function find_class_default_objects(class_names, filters, found, seen)
    if not config_bool("INCLUDE_CLASS_DEFAULT_OBJECTS", true) then return end
    if type(FindAllOf) ~= "function" then return end

    local ok, classes = pcall(FindAllOf, "Class")
    if not ok or not classes then
        log("debug", "cdo-scan unavailable")
        return
    end

    local max_classes = math.max(1, to_int("MAX_CLASS_SCAN_OBJECTS", 6000))
    local scanned = 0
    local matched = 0
    local defaults = 0
    for _, klass in pairs(classes) do
        scanned = scanned + 1
        if scanned > max_classes then break end
        if is_valid(klass) and text_matches_target_class(object_text(klass), class_names, filters) then
            matched = matched + 1
            local cdo, source = get_class_default_object(klass)
            if add_found_object(found, seen, cdo, filters) then
                defaults = defaults + 1
                log_info("cdo-target source=" .. token(source) .. " class=" .. token(safe_fullname(klass) or safe_fname(klass)) .. " object=" .. token(safe_fullname(cdo) or safe_fname(cdo)))
            end
        end
    end
    state.cdo_scanned = state.cdo_scanned + scanned
    state.cdo_matched = state.cdo_matched + defaults
    log_info(string.format("cdo-scan summary scanned=%d class_matches=%d defaults=%d", scanned, matched, defaults))
end

local function find_static_ability_objects(filters, found, seen)
    if not config_bool("ENABLE_STATIC_ABILITY_LOOKUP", false) then return end
    if type(StaticFindObject) ~= "function" then
        log_info("static-ability-lookup unavailable reason=StaticFindObject-missing")
        return
    end
    for _, path in ipairs(config.ABILITY_STATIC_PATH_LIST or {}) do
        state.static_lookups = state.static_lookups + 1
        log_info("static-ability-lookup begin path=" .. token(path))
        local ok, obj = pcall(StaticFindObject, path)
        if ok and add_found_object(found, seen, obj, filters) then
            state.static_found = state.static_found + 1
            log_info("static-ability-lookup found path=" .. token(path) .. " object=" .. token(safe_fullname(obj) or safe_fname(obj)))
        elseif ok then
            log_info("static-ability-lookup not-found path=" .. token(path))
        else
            state.errors = state.errors + 1
            state.last_error = tostring(obj)
            log_info("static-ability-lookup failed path=" .. token(path) .. " error=" .. token(obj))
        end
    end
end

local function find_objects(class_names, filters)
    local found = {}
    local seen = {}
    if type(FindAllOf) ~= "function" and type(FindFirstOf) ~= "function" then
        state.errors = state.errors + 1
        state.last_error = "FindAllOf and FindFirstOf unavailable"
        return found
    end

    for _, class_name in ipairs(class_names or {}) do
        if type(FindFirstOf) == "function" then
            local ok_first, first = pcall(FindFirstOf, class_name)
            if ok_first then
                add_found_object(found, seen, first, filters)
            else
                log("debug", "find-first-skip class=" .. token(class_name) .. " reason=" .. token(first))
            end
        end

        if type(FindAllOf) == "function" then
            local ok, objects = pcall(FindAllOf, class_name)
            if ok and objects then
                for _, obj in pairs(objects) do
                    add_found_object(found, seen, obj, filters)
                end
            else
                log("debug", "find-skip class=" .. token(class_name) .. " reason=" .. token(objects))
            end
        end
    end

    find_class_default_objects(class_names, filters, found, seen)
    find_static_ability_objects(filters, found, seen)

    return found
end

local function apply_number_to_object(obj, prop_name, target_value, kind, write_enabled)
    local before, readable = safe_property(obj, prop_name)
    if not readable or type(before) ~= "number" then
        return "missing"
    end

    if math.abs(before - target_value) < 0.001 then
        add_sample(kind, obj, prop_name, before, before, "already")
        return "already"
    end

    if not write_enabled then
        add_sample(kind, obj, prop_name, before, target_value, "report-only")
        return "readable"
    end

    local ok, err = pcall(function() obj[prop_name] = target_value end)
    if not ok then
        state.errors = state.errors + 1
        state.last_error = tostring(err)
        add_sample(kind, obj, prop_name, before, before, "write-failed")
        return "failed"
    end

    local after = before
    local after_value, after_readable = safe_property(obj, prop_name)
    if after_readable and type(after_value) == "number" then after = after_value end
    add_sample(kind, obj, prop_name, before, after, "changed")
    return "changed"
end

local function scan_property_group(kind, class_names, filters, prop_name, target_value, write_enabled)
    local result = {
        scanned = 0,
        matched = 0,
        readable = 0,
        changed = 0,
        already = 0,
        missing = 0,
        failed = 0,
    }
    local objects = find_objects(class_names, filters)
    result.scanned = #objects
    result.matched = #objects

    for _, obj in ipairs(objects) do
        local outcome = apply_number_to_object(obj, prop_name, target_value, kind, write_enabled)
        if outcome == "changed" then
            result.readable = result.readable + 1
            result.changed = result.changed + 1
        elseif outcome == "already" then
            result.readable = result.readable + 1
            result.already = result.already + 1
        elseif outcome == "readable" then
            result.readable = result.readable + 1
        elseif outcome == "failed" then
            result.readable = result.readable + 1
            result.failed = result.failed + 1
        else
            result.missing = result.missing + 1
        end
    end

    return result
end

local function merge_result(prefix, result)
    state[prefix .. "_scanned"] = state[prefix .. "_scanned"] + result.scanned
    state[prefix .. "_matched"] = state[prefix .. "_matched"] + result.matched
    state[prefix .. "_readable"] = state[prefix .. "_readable"] + result.readable
    state[prefix .. "_changed"] = state[prefix .. "_changed"] + result.changed
    state[prefix .. "_already"] = state[prefix .. "_already"] + result.already
end

local function run_radius_pass(reason, write_enabled)
    state.samples = {}
    if write_enabled then
        state.passes = state.passes + 1
    else
        state.report_passes = state.report_passes + 1
    end

    local magnet_target = to_number("MAGNET_RADIUS", 800)
    local interaction_target = to_number("INTERACTION_DISTANCE", magnet_target)
    local magnet_write = write_enabled and config_bool("PATCH_MAGNET_RADIUS", true)
    local interaction_write = write_enabled and config_bool("PATCH_INTERACTION_DISTANCE", false)

    local magnet = scan_property_group(
        "magnet",
        config.ABILITY_CLASS_LIST,
        config.ABILITY_FILTER_LIST,
        "MagnetRadius",
        magnet_target,
        magnet_write
    )
    merge_result("magnet", magnet)

    local interaction = { scanned = 0, matched = 0, readable = 0, changed = 0, already = 0, missing = 0, failed = 0 }
    if config_bool("PATCH_INTERACTION_DISTANCE", false) or not write_enabled then
        interaction = scan_property_group(
            "interaction",
            config.INTERACTION_CLASS_LIST,
            config.INTERACTION_FILTER_LIST,
            "CustomInteractDistance",
            interaction_target,
            interaction_write
        )
        merge_result("interaction", interaction)
    end

    state.last_summary = string.format(
        "reason=%s mode=%s magnet_target=%.1f magnet_scanned=%d magnet_readable=%d magnet_changed=%d magnet_already=%d interaction_target=%.1f interaction_enabled=%s interaction_scanned=%d interaction_readable=%d interaction_changed=%d errors=%d",
        token(reason or "manual"),
        write_enabled and "apply" or "report",
        magnet_target,
        magnet.scanned,
        magnet.readable,
        magnet.changed,
        magnet.already,
        interaction_target,
        tostring(config_bool("PATCH_INTERACTION_DISTANCE", false)),
        interaction.scanned,
        interaction.readable,
        interaction.changed,
        state.errors
    )
    log_info("pass-summary " .. state.last_summary)
    for _, line in ipairs(state.samples) do
        log_info("sample " .. line)
    end
    return magnet, interaction
end

local function run_on_game_thread(fn)
    if type(ExecuteInGameThread) == "function" then
        ExecuteInGameThread(function()
            local ok, err = pcall(fn)
            if not ok then
                state.errors = state.errors + 1
                state.last_error = tostring(err)
                log_info("game-thread-action failed error=" .. tostring(err))
            end
        end)
    else
        local ok, err = pcall(fn)
        if not ok then
            state.errors = state.errors + 1
            state.last_error = tostring(err)
            log_info("direct-action failed error=" .. tostring(err))
        end
    end
end

local function safe_mode_enabled()
    return config_bool("SAFE_MODE", true)
end

local function auto_writes_allowed()
    if state.disabled then return false end
    if not safe_mode_enabled() then return true end
    return state.explicit_apply_seen and config_bool("REAPPLY_AFTER_EXPLICIT_APPLY", true)
end

local function safe_apply(reason, explicit)
    if state.disabled then
        state.last_result = "disabled"
        log_info("apply skipped reason=disabled source=" .. token(reason or "manual"))
        return
    end
    if explicit then state.explicit_apply_seen = true end
    run_on_game_thread(function()
        run_radius_pass(reason or "manual", true)
        state.last_result = "applied"
    end)
end

local function safe_report(reason)
    run_on_game_thread(function()
        run_radius_pass(reason or "report", false)
        state.last_result = "reported"
    end)
end

local function schedule_startup_passes()
    local startup_apply = config_bool("APPLY_ON_STARTUP", false) and not safe_mode_enabled()
    local startup_report = config_bool("STARTUP_REPORT_IN_SAFE_MODE", true)
    if not startup_apply and not startup_report then return end
    if config_bool("APPLY_ON_STARTUP", false) and safe_mode_enabled() then
        log_info("startup apply skipped reason=safe-mode explicit_action_required=true")
    end
    for _, raw_delay in ipairs(config.APPLY_DELAY_LIST or {}) do
        local delay_ms = tonumber(raw_delay) or 0
        state.startup_scheduled = state.startup_scheduled + 1
        if type(ExecuteWithDelay) == "function" then
            ExecuteWithDelay(delay_ms, function()
                if startup_apply then
                    safe_apply("startup-" .. tostring(delay_ms), false)
                else
                    safe_report("startup-report-" .. tostring(delay_ms))
                end
            end)
        else
            if startup_apply then
                safe_apply("startup-no-delay", false)
            else
                safe_report("startup-report-no-delay")
            end
        end
    end
end

local function register_ability_hooks(reason)
    if not config_bool("REGISTER_ABILITY_HOOKS", true) then return end
    if type(RegisterHook) ~= "function" then
        log_info("ability-hooks unavailable reason=RegisterHook-missing")
        return
    end
    log_info("ability-hooks begin reason=" .. token(reason or "manual"))

    local function short_hook_path(path)
        return tostring(path or ""):gsub("^/Script/[^%.]+%.", "")
    end

    local function on_ability_hook(path, context, ...)
        state.hook_hits = state.hook_hits + 1
        local target = to_number("MAGNET_RADIUS", 800)
        local direct_target = unwrap_unreal_param(context)
        local should_write = auto_writes_allowed() and config_bool("PATCH_MAGNET_RADIUS", true)
        local direct = apply_number_to_object(direct_target, "MagnetRadius", target, "hook", should_write)
        log_info("ability-hook path=" .. token(path) .. " hit=" .. tostring(state.hook_hits) .. " write=" .. tostring(should_write) .. " direct=" .. token(direct) .. " context=" .. token(safe_fullname(direct_target) or safe_fname(direct_target) or tostring(direct_target)))
        if should_write then
            safe_apply("ability-hook", false)
        else
            safe_report("ability-hook-report")
        end
    end

    local function try_register_hook(path)
        local ok_two, err_two = pcall(function()
            RegisterHook(path, function(context)
                on_ability_hook(path, context)
            end)
        end)
        if ok_two then return true, nil end

        return false, tostring(err_two)
    end

    for _, path in ipairs(config.ABILITY_HOOK_LIST or {}) do
        local registered = false
        local last_error = nil
        local variants = { path, short_hook_path(path) }
        local used = {}
        for _, hook_path in ipairs(variants) do
            if hook_path ~= "" and not used[hook_path] then
                used[hook_path] = true
                if hook_registered_paths[hook_path] then
                    registered = true
                    path = hook_path
                    break
                end
                local ok, err = try_register_hook(hook_path)
                if ok then
                    registered = true
                    path = hook_path
                    hook_registered_paths[hook_path] = true
                    break
                end
                last_error = err
            end
        end
        if registered then
            state.hooked_paths = state.hooked_paths + 1
            log_info("ability-hook registered path=" .. path)
        else
            log("debug", "ability-hook failed path=" .. token(path) .. " error=" .. token(last_error))
        end
    end
end

local function schedule_ability_hook_retries()
    if not config_bool("REGISTER_ABILITY_HOOKS", true) then return end
    if type(ExecuteWithDelay) ~= "function" then return end
    for _, raw_delay in ipairs(config.ABILITY_HOOK_RETRY_LIST or {}) do
        local delay_ms = tonumber(raw_delay) or 0
        state.hook_retry_scheduled = state.hook_retry_scheduled + 1
        ExecuteWithDelay(delay_ms, function()
            register_ability_hooks("retry-" .. tostring(delay_ms))
        end)
    end
end

local function console_log(output_device, line)
    local text = tostring(line or "")
    if output_device and type(output_device.Log) == "function" then
        pcall(function() output_device:Log(text) end)
    end
    log_info("console " .. text)
end

local function console_param(params, index)
    if not params then return "" end
    local value = params[index]
    if value == nil then return "" end
    if type(value) == "string" then return trim(value) end
    local unwrapped = unwrap_unreal_param(value)
    return trim(unwrapped or "")
end

local function console_join_params(params, start_index)
    local parts = {}
    for i = start_index, #(params or {}) do
        local part = console_param(params, i)
        if part ~= "" then parts[#parts + 1] = part end
    end
    return table.concat(parts, " ")
end

local function test_radii()
    local result = {}
    for _, raw in ipairs(config.TEST_RADIUS_LIST or split_csv_raw(config.TEST_RADII)) do
        local value = tonumber(raw)
        if value and value >= 100 and value <= 10000 then
            result[#result + 1] = value
        end
    end
    return result
end

local function active_test_index(radii)
    if #(radii or {}) == 0 then return 0 end
    if state.test_index < 1 or state.test_index > #radii then return 1 end
    return state.test_index
end

local function test_plan_lines()
    local radii = test_radii()
    local lines = {
        "session=" .. (state.session_label ~= "" and state.session_label or "unlabeled"),
        "current_index=" .. tostring(state.test_index) .. " current_radius=" .. tostring(config.MAGNET_RADIUS),
        "step_applies=" .. tostring(config_bool("TEST_APPLY_ON_STEP", true)) .. " report_after_step=" .. tostring(config_bool("TEST_REPORT_AFTER_STEP", false)),
        "commands: magloot next, magloot prev, magloot profile 3, magloot test 1200, magloot mark label",
    }
    for index, radius in ipairs(radii) do
        lines[#lines + 1] = string.format("profile %d radius=%.0f", index, radius)
    end
    return lines
end

local function find_test_index(value)
    local radii = test_radii()
    if #radii == 0 then return nil, "no-test-radii" end
    local text = trim(value)
    if text == "" then return active_test_index(radii), nil end
    local numeric = tonumber(text)
    if not numeric then return nil, "not-a-number" end
    if numeric >= 1 and numeric <= #radii and math.floor(numeric) == numeric then
        return numeric, nil
    end
    for index, radius in ipairs(radii) do
        if math.abs(radius - numeric) < 0.001 then return index, nil end
    end
    return nil, "unknown-profile"
end

local function queue_test_step(output_device, index, reason)
    local radii = test_radii()
    if #radii == 0 then
        console_log(output_device, "no test radii configured")
        state.last_result = "test-radii-missing"
        return false
    end
    if index < 1 then index = #radii end
    if index > #radii then index = 1 end

    local radius = radii[index]
    state.test_index = index
    state.test_runs = state.test_runs + 1
    state.last_test_radius = tostring(radius)
    state.last_test_label = tostring(reason or "test")
    config.MAGNET_RADIUS = tostring(radius)

    local session = state.session_label ~= "" and state.session_label or "unlabeled"
    local marker = string.format("test-step session=%s run=%d index=%d/%d radius=%.0f reason=%s", token(session), state.test_runs, index, #radii, radius, token(reason or "manual"))
    log_info(marker)
    console_log(output_device, marker)

    if config_bool("TEST_REPORT_AFTER_STEP", false) then
        safe_report("test-step-report-" .. tostring(index) .. "-" .. tostring(radius))
    end

    if not config_bool("TEST_APPLY_ON_STEP", true) then
        state.last_result = "test-radius-set"
        return true
    end
    if state.disabled then
        console_log(output_device, "runtime writes are disabled; run magloot enable before stepping tests")
        state.last_result = "test-step-disabled"
        return false
    end

    safe_apply("test-step-" .. tostring(index) .. "-" .. tostring(radius), true)
    state.last_result = "queued-test-step"
    return true
end

local function status_lines()
    return {
        "mod=" .. MOD_NAME .. " version=" .. MOD_VERSION,
        "safe_mode=" .. tostring(safe_mode_enabled()) .. " disabled=" .. tostring(state.disabled) .. " explicit_apply_seen=" .. tostring(state.explicit_apply_seen),
        "session=" .. (state.session_label ~= "" and state.session_label or "unlabeled") .. " test_index=" .. tostring(state.test_index) .. " test_runs=" .. tostring(state.test_runs) .. " last_test_radius=" .. tostring(state.last_test_radius),
        "target_magnet_radius=" .. tostring(to_number("MAGNET_RADIUS", 800)) .. " patch_magnet=" .. tostring(config_bool("PATCH_MAGNET_RADIUS", true)),
        "interaction_distance=" .. tostring(to_number("INTERACTION_DISTANCE", 800)) .. " patch_interaction=" .. tostring(config_bool("PATCH_INTERACTION_DISTANCE", false)),
        "passes=" .. tostring(state.passes) .. " reports=" .. tostring(state.report_passes) .. " startup_scheduled=" .. tostring(state.startup_scheduled),
        "magnet totals scanned=" .. tostring(state.magnet_scanned) .. " readable=" .. tostring(state.magnet_readable) .. " changed=" .. tostring(state.magnet_changed) .. " already=" .. tostring(state.magnet_already),
        "interaction totals scanned=" .. tostring(state.interaction_scanned) .. " readable=" .. tostring(state.interaction_readable) .. " changed=" .. tostring(state.interaction_changed) .. " already=" .. tostring(state.interaction_already),
        "class defaults scanned=" .. tostring(state.cdo_scanned) .. " matched=" .. tostring(state.cdo_matched) .. " static_lookups=" .. tostring(state.static_lookups) .. " static_found=" .. tostring(state.static_found),
        "hooks registered=" .. tostring(state.hooked_paths) .. " retries_scheduled=" .. tostring(state.hook_retry_scheduled) .. " hits=" .. tostring(state.hook_hits),
        "console=" .. tostring(state.console_status) .. " dashboard=" .. tostring(state.dashboard_bridge_status),
        "last_result=" .. tostring(state.last_result) .. " last_summary=" .. tostring(state.last_summary),
        "errors=" .. tostring(state.errors) .. " last_error=" .. tostring(state.last_error),
    }
end

local function config_lines()
    return {
        "MAGNET_RADIUS=" .. tostring(config.MAGNET_RADIUS),
        "SAFE_MODE=" .. tostring(config.SAFE_MODE),
        "APPLY_ON_STARTUP=" .. tostring(config.APPLY_ON_STARTUP),
        "STARTUP_REPORT_IN_SAFE_MODE=" .. tostring(config.STARTUP_REPORT_IN_SAFE_MODE),
        "REAPPLY_AFTER_EXPLICIT_APPLY=" .. tostring(config.REAPPLY_AFTER_EXPLICIT_APPLY),
        "TEST_RADII=" .. tostring(config.TEST_RADII),
        "TEST_APPLY_ON_STEP=" .. tostring(config.TEST_APPLY_ON_STEP),
        "TEST_REPORT_AFTER_STEP=" .. tostring(config.TEST_REPORT_AFTER_STEP),
        "PATCH_MAGNET_RADIUS=" .. tostring(config.PATCH_MAGNET_RADIUS),
        "PATCH_INTERACTION_DISTANCE=" .. tostring(config.PATCH_INTERACTION_DISTANCE),
        "INTERACTION_DISTANCE=" .. tostring(config.INTERACTION_DISTANCE),
        "ABILITY_CLASSES=" .. tostring(config.ABILITY_CLASSES),
        "ABILITY_OBJECT_NAME_FILTER=" .. tostring(config.ABILITY_OBJECT_NAME_FILTER),
        "ABILITY_HOOK_RETRY_DELAY_MS=" .. tostring(config.ABILITY_HOOK_RETRY_DELAY_MS),
        "INCLUDE_CLASS_DEFAULT_OBJECTS=" .. tostring(config.INCLUDE_CLASS_DEFAULT_OBJECTS),
        "MAX_CLASS_SCAN_OBJECTS=" .. tostring(config.MAX_CLASS_SCAN_OBJECTS),
        "ENABLE_STATIC_ABILITY_LOOKUP=" .. tostring(config.ENABLE_STATIC_ABILITY_LOOKUP),
        "ABILITY_STATIC_OBJECT_PATHS=" .. tostring(config.ABILITY_STATIC_OBJECT_PATHS),
        "INTERACTION_CLASSES=" .. tostring(config.INTERACTION_CLASSES),
        "INTERACTION_OBJECT_NAME_FILTER=" .. tostring(config.INTERACTION_OBJECT_NAME_FILTER),
        "APPLY_DELAY_MS=" .. tostring(config.APPLY_DELAY_MS),
    }
end

local function print_lines(output_device, title, lines)
    console_log(output_device, title .. " begin")
    for _, line in ipairs(lines) do
        console_log(output_device, "  " .. line)
    end
    console_log(output_device, title .. " end")
end

local function console_help(output_device)
    print_lines(output_device, "help", {
        "magloot status - show current counters",
        "magloot apply - write MagnetRadius using the current config",
        "magloot report - scan targets without changing them",
        "magloot disable - stop runtime writes for this run",
        "magloot enable - allow writes again; use magloot apply to write",
        "magloot tests - show the in-session radius test plan",
        "magloot next - apply the next configured test radius",
        "magloot prev - apply the previous configured test radius",
        "magloot profile 3 - apply a numbered profile, or magloot test 1200 by radius",
        "magloot session label - label this test session in the log",
        "magloot mark label - add a log marker between test attempts",
        "magloot set 800 - change the in-memory magnet radius, then apply",
        "magloot interaction on|off - toggle optional CustomInteractDistance patching for this run",
        "magloot config - print target classes and filters",
        "magloot safe - explain default safety policy",
        "magloot handoff - print useful log markers for test notes",
    })
end

local function console_safe(output_device)
    print_lines(output_device, "safe", {
        "Default write target is GA_Loot_AutoPickup / R5Ability_Loot_AutoPickup MagnetRadius only.",
        "Default radius is 800, matching the confirmed 2x research signal.",
        "Safe mode is on by default: startup passes report only until F8 or magloot apply.",
        "F7 or magloot disable is the kill switch for runtime writes in this run.",
        "F9 or magloot next steps through the configured test radii for repeated in-session tests.",
        "Class default object checks are enabled because the pickup ability value may live on Default__GA_Loot_AutoPickup_C.",
        "StaticFindObject lookup is disabled by default and should only be enabled for a controlled test.",
        "Interaction prompt distance patching is present but disabled by default.",
        "No third-party packages or game assets are included in this mod.",
    })
end

local function console_handoff(output_device)
    print_lines(output_device, "handoff", {
        "Watch for pass-summary magnet_readable>0 and magnet_changed>0 or magnet_already>0.",
        "Status should show class default matches if the pickup ability CDO is the reachable target.",
        "First safe test: load a world, run magloot report, then press F8 or run magloot apply.",
        "Then use magloot next or F9 to step through multiple radii without restarting.",
        "Use magloot mark after each visible pickup attempt so the log has clean test separators.",
        "In-game test: drop/approach loot at roughly 400, 600, and 800 units and note when it flies to the player.",
        "If magnet_readable stays 0, run magloot report after loading into a world and after picking up one item.",
        "If needed, temporarily enable PATCH_INTERACTION_DISTANCE only to test manual prompt reach separately.",
    })
end

local function handle_console_command(full_command, params, output_device)
    local command = console_param(params, 1):lower()
    local arg_start = 2
    if command == tostring(config.CONSOLE_COMMAND or "magloot"):lower() then
        command = console_param(params, 2):lower()
        arg_start = 3
    end
    if command == "" then command = "help" end
    state.last_command = command
    state.last_result = "running"

    if command == "help" or command == "?" then
        console_help(output_device)
        state.last_result = "printed"
    elseif command == "ping" then
        console_log(output_device, "pong " .. MOD_NAME .. " " .. MOD_VERSION)
        state.last_result = "pong"
    elseif command == "status" or command == "cockpit" or command == "now" then
        print_lines(output_device, "status", status_lines())
        state.last_result = "printed"
    elseif command == "config" then
        print_lines(output_device, "config", config_lines())
        state.last_result = "printed"
    elseif command == "safe" or command == "safety" then
        console_safe(output_device)
        state.last_result = "printed"
    elseif command == "handoff" then
        console_handoff(output_device)
        state.last_result = "handoff-ready"
    elseif command == "tests" or command == "testplan" or command == "plan" then
        print_lines(output_device, "test-plan", test_plan_lines())
        state.last_result = "printed"
    elseif command == "session" then
        local label = console_join_params(params, arg_start)
        if label == "" then label = os.date("session-%Y%m%d-%H%M%S") end
        state.session_label = token(label)
        log_info("test-session label=" .. token(state.session_label))
        console_log(output_device, "session label set to " .. state.session_label)
        state.last_result = "session-set"
    elseif command == "mark" or command == "note" then
        local label = console_join_params(params, arg_start)
        if label == "" then label = "manual" end
        state.marks = state.marks + 1
        log_info("test-mark session=" .. token(state.session_label ~= "" and state.session_label or "unlabeled") .. " mark=" .. tostring(state.marks) .. " label=" .. token(label) .. " radius=" .. tostring(config.MAGNET_RADIUS) .. " test_index=" .. tostring(state.test_index))
        console_log(output_device, "marked " .. tostring(state.marks) .. " label=" .. token(label))
        state.last_result = "marked"
    elseif command == "next" or command == "f9" then
        local radii = test_radii()
        local next_index = active_test_index(radii) + 1
        queue_test_step(output_device, next_index, "next")
    elseif command == "prev" or command == "previous" then
        local radii = test_radii()
        local prev_index = active_test_index(radii) - 1
        queue_test_step(output_device, prev_index, "prev")
    elseif command == "profile" or command == "test" or command == "step" or command == "control" then
        local requested = command == "control" and "1" or console_param(params, arg_start)
        local index, err = find_test_index(requested)
        if index then
            queue_test_step(output_device, index, command)
        else
            console_log(output_device, "test profile not found: " .. tostring(err))
            print_lines(output_device, "test-plan", test_plan_lines())
            state.last_result = "test-profile-invalid"
        end
    elseif command == "apply" or command == "f8" then
        if state.disabled then
            console_log(output_device, "runtime writes are disabled; run magloot enable before applying")
            state.last_result = "disabled"
        else
            console_log(output_device, "queued apply on game thread")
            safe_apply("console", true)
            state.last_result = "queued-apply"
        end
    elseif command == "report" or command == "scan" or command == "f10" then
        console_log(output_device, "queued report on game thread")
        safe_report("console-report")
        state.last_result = "queued-report"
    elseif command == "disable" or command == "off" or command == "f7" then
        state.disabled = true
        console_log(output_device, "disabled runtime writes for this run")
        state.last_result = "disabled"
    elseif command == "enable" or command == "on" then
        state.disabled = false
        console_log(output_device, "enabled runtime writes; use magloot apply to write now")
        state.last_result = "enabled"
    elseif command == "set" or command == "radius" then
        local value = tonumber(console_param(params, arg_start))
        if value and value >= 100 and value <= 10000 then
            config.MAGNET_RADIUS = tostring(value)
            if state.disabled then
                console_log(output_device, "MAGNET_RADIUS set in memory to " .. tostring(value) .. "; runtime writes are disabled")
                state.last_result = "radius-set-disabled"
            else
                console_log(output_device, "MAGNET_RADIUS set in memory to " .. tostring(value) .. "; queued apply")
                safe_apply("console-set", true)
                state.last_result = "radius-set"
            end
        else
            console_log(output_device, "radius must be a number from 100 to 10000")
            state.last_result = "radius-invalid"
        end
    elseif command == "interaction" then
        local mode = console_param(params, arg_start):lower()
        if mode == "on" or mode == "true" or mode == "1" then
            config.PATCH_INTERACTION_DISTANCE = "true"
            console_log(output_device, "PATCH_INTERACTION_DISTANCE enabled for this run")
            state.last_result = "interaction-on"
        elseif mode == "off" or mode == "false" or mode == "0" then
            config.PATCH_INTERACTION_DISTANCE = "false"
            console_log(output_device, "PATCH_INTERACTION_DISTANCE disabled for this run")
            state.last_result = "interaction-off"
        else
            console_log(output_device, "usage: magloot interaction on|off")
            state.last_result = "interaction-invalid"
        end
    else
        console_log(output_device, "unknown command: " .. tostring(command))
        console_help(output_device)
        state.last_result = "unknown"
    end

    return true
end

local dashboard_allowed_commands = {
    help = true, ping = true, status = true, cockpit = true, now = true,
    apply = true, f8 = true, report = true, scan = true, f10 = true,
    disable = true, off = true, f7 = true, enable = true, on = true,
    tests = true, testplan = true, plan = true, next = true, f9 = true,
    prev = true, previous = true, profile = true, test = true, step = true, control = true,
    session = true, mark = true, note = true,
    set = true, radius = true, interaction = true, config = true,
    safe = true, safety = true, handoff = true,
}

local dashboard_commands_with_args = {
    profile = true,
    test = true,
    step = true,
    session = true,
    mark = true,
    note = true,
    set = true,
    radius = true,
    interaction = true,
}

local function dashboard_safe_file_name(value, fallback)
    local text = trim(tostring(value or ""))
    if text == "" then text = fallback end
    text = text:gsub("[/\\:]+", "_")
    text = text:gsub("[^%w%._%-]", "_")
    if text == "" then text = fallback end
    return text
end

local function dashboard_bridge_paths()
    local dir = script_dir()
    local command_file = dashboard_safe_file_name(config.DASHBOARD_COMMAND_FILE, "dashboard-command.txt")
    local ack_file = dashboard_safe_file_name(config.DASHBOARD_ACK_FILE, "dashboard-command-ack.txt")
    return dir .. command_file, dir .. ack_file
end

local function dashboard_field(value, max_len)
    local text = tostring(value or ""):gsub("[%c\r\n\t]", " ")
    text = trim(text):gsub("%s+", " ")
    max_len = max_len or 240
    if #text > max_len then text = text:sub(1, max_len - 3) .. "..." end
    return text
end

local function read_dashboard_envelope(path)
    local file = io.open(path, "r")
    if not file then return nil end
    local text = file:read("*a") or ""
    file:close()
    if text == "" then return { invalid = "empty-file" } end
    if #text > to_int("DASHBOARD_COMMAND_MAX_BYTES", 4096) then
        return { invalid = "file-too-large", size = #text }
    end
    local data = { magic = false }
    for line in text:gmatch("[^\r\n]+") do
        local line_text = trim(line)
        if line_text:match("^MAGLOOT%-DASHBOARD%-COMMAND%s+v1$") then
            data.magic = true
        else
            local key, value = line_text:match("^([%w_]+)=(.*)$")
            if key then data[key] = value end
        end
    end
    if not data.magic then data.invalid = "bad-magic" end
    return data
end

local function write_dashboard_ack(command_id, status, command, message, output_lines)
    local _, ack_path = dashboard_bridge_paths()
    state.dashboard_ack_file = ack_path
    local file = io.open(ack_path, "w")
    if not file then
        log_info("dashboard-bridge ack-failed id=" .. token(command_id) .. " status=" .. token(status))
        return false
    end
    file:write("MAGLOOT-DASHBOARD-ACK v1\n")
    file:write("id=" .. dashboard_field(command_id, 120) .. "\n")
    file:write("processed_at=" .. os.date("%Y-%m-%d %H:%M:%S") .. "\n")
    file:write("status=" .. dashboard_field(status, 80) .. "\n")
    file:write("command=" .. dashboard_field(command, 120) .. "\n")
    file:write("message=" .. dashboard_field(message, 240) .. "\n")
    file:write("last_result=" .. dashboard_field(state.last_result, 240) .. "\n")
    local count = math.min(#(output_lines or {}), 16)
    file:write("output_count=" .. tostring(count) .. "\n")
    for index = 1, count do
        file:write("output_" .. tostring(index) .. "=" .. dashboard_field(output_lines[index], 240) .. "\n")
    end
    file:close()
    return true
end

local function dashboard_output_device()
    local device = { lines = {} }
    function device:Log(line)
        if #self.lines < 32 then self.lines[#self.lines + 1] = tostring(line or "") end
    end
    return device
end

local function split_dashboard_args(args)
    local result = {}
    for word in tostring(args or ""):gmatch("%S+") do
        result[#result + 1] = word
        if #result >= 4 then break end
    end
    return result
end

local function validate_dashboard_command(command, args)
    local cmd = trim(tostring(command or "")):lower()
    if cmd == tostring(config.CONSOLE_COMMAND or "magloot"):lower() then return false, "missing-subcommand" end
    if cmd == "" then return false, "missing-command" end
    if not dashboard_allowed_commands[cmd] then return false, "command-not-allowed" end
    local arg_text = tostring(args or "")
    if arg_text:find("[\r\n\t]") then return false, "bad-args-control-character" end
    if #arg_text > 80 then return false, "args-too-long" end
    if arg_text ~= "" and not dashboard_commands_with_args[cmd] then return false, "args-not-allowed-for-command" end
    if arg_text ~= "" and not arg_text:match("^[%w%s%._%-]+$") then return false, "args-contain-unsupported-characters" end
    return true, cmd
end

local function process_dashboard_bridge_command()
    local command_path = state.dashboard_command_file
    if command_path == "" then
        command_path, state.dashboard_ack_file = dashboard_bridge_paths()
        state.dashboard_command_file = command_path
    end

    local envelope = read_dashboard_envelope(command_path)
    if not envelope then return end

    local command_id = dashboard_field(envelope.id, 120)
    if command_id == "" then command_id = "missing-id" end
    if command_id == state.last_dashboard_command_id then return end

    local command = dashboard_field(envelope.command, 80):lower()
    local args = dashboard_field(envelope.args, 120)
    local display_command = trim("magloot " .. command .. (args ~= "" and (" " .. args) or ""))

    if envelope.invalid then
        state.last_dashboard_command_id = command_id
        state.last_dashboard_result = "rejected:" .. tostring(envelope.invalid)
        log_info("dashboard-bridge command-rejected id=" .. token(command_id) .. " reason=" .. token(envelope.invalid))
        write_dashboard_ack(command_id, "rejected", display_command, envelope.invalid, {})
        pcall(function() os.remove(command_path) end)
        return
    end

    local allowed, validation = validate_dashboard_command(command, args)
    if not allowed then
        state.last_dashboard_command_id = command_id
        state.last_dashboard_result = "rejected:" .. tostring(validation)
        log_info("dashboard-bridge command-rejected id=" .. token(command_id) .. " command=" .. token(display_command) .. " reason=" .. token(validation))
        write_dashboard_ack(command_id, "rejected", display_command, validation, {})
        pcall(function() os.remove(command_path) end)
        return
    end

    command = validation
    local params = { command }
    for _, item in ipairs(split_dashboard_args(args)) do params[#params + 1] = item end

    state.last_dashboard_command_id = command_id
    state.last_dashboard_result = "running"
    log_info("dashboard-bridge command-received id=" .. token(command_id) .. " command=" .. token(display_command))

    local output_device = dashboard_output_device()
    local ok, err = pcall(function() handle_console_command("dashboard:" .. tostring(command_id), params, output_device) end)
    if ok then
        state.last_dashboard_result = "ok:" .. tostring(state.last_result)
        write_dashboard_ack(command_id, "ok", display_command, state.last_result, output_device.lines)
    else
        state.last_dashboard_result = "failed:" .. tostring(err)
        write_dashboard_ack(command_id, "failed", display_command, tostring(err), output_device.lines)
    end
    pcall(function() os.remove(command_path) end)
end

local function schedule_dashboard_bridge_poll(delay_ms)
    if not config_bool("ENABLE_DASHBOARD_COMMAND_BRIDGE", true) then
        state.dashboard_bridge_status = "disabled"
        return
    end
    if type(ExecuteWithDelay) ~= "function" then
        state.dashboard_bridge_status = "unavailable-no-delay"
        log_info("dashboard-bridge unavailable reason=ExecuteWithDelay-missing")
        return
    end
    local ok, err = pcall(function()
        ExecuteWithDelay(delay_ms or to_int("DASHBOARD_COMMAND_POLL_MS", 1000), function()
            if dashboard_bridge_busy then
                schedule_dashboard_bridge_poll(to_int("DASHBOARD_COMMAND_POLL_MS", 1000))
                return
            end
            dashboard_bridge_busy = true
            local poll_ok, poll_err = pcall(process_dashboard_bridge_command)
            if not poll_ok then
                state.last_dashboard_result = "poll-failed:" .. tostring(poll_err)
                log_info("dashboard-bridge poll-failed error=" .. tostring(poll_err))
            end
            dashboard_bridge_busy = false
            schedule_dashboard_bridge_poll(to_int("DASHBOARD_COMMAND_POLL_MS", 1000))
        end)
    end)
    if not ok then
        state.dashboard_bridge_status = "failed"
        log_info("dashboard-bridge schedule-failed error=" .. tostring(err))
    end
end

local function start_dashboard_bridge()
    if not config_bool("ENABLE_DASHBOARD_COMMAND_BRIDGE", true) then
        state.dashboard_bridge_status = "disabled"
        return
    end
    state.dashboard_command_file, state.dashboard_ack_file = dashboard_bridge_paths()
    state.dashboard_bridge_status = "watching"
    log_info("dashboard-bridge watching command_file=" .. state.dashboard_command_file .. " ack_file=" .. state.dashboard_ack_file)
    schedule_dashboard_bridge_poll(to_int("DASHBOARD_COMMAND_POLL_MS", 1000))
end

local function register_console_interface()
    if not config_bool("ENABLE_CONSOLE_INTERFACE", true) then
        state.console_status = "disabled"
        return
    end
    if type(RegisterConsoleCommandHandler) ~= "function" then
        state.console_status = "unavailable"
        log_info("console-interface unavailable reason=RegisterConsoleCommandHandler-missing")
        return
    end
    local command_name = config.CONSOLE_COMMAND ~= "" and config.CONSOLE_COMMAND or "magloot"
    local ok, err = pcall(function() RegisterConsoleCommandHandler(command_name, handle_console_command) end)
    if ok then
        state.console_status = "registered:" .. command_name
        log_info("console-interface registered command=" .. command_name)
    else
        state.console_status = "failed"
        log_info("console-interface failed error=" .. tostring(err))
    end
end

local function register_keybinds()
    if type(RegisterKeyBind) ~= "function" or not Key then
        log_info("keybinds unavailable")
        return
    end

    local apply_key = key_lookup[string.upper(config.APPLY_KEY or "F8")] or Key.F8
    local disable_key = key_lookup[string.upper(config.DISABLE_KEY or "F7")] or Key.F7
    local next_test_key = key_lookup[string.upper(config.NEXT_TEST_KEY or "F9")] or Key.F9
    local report_key = key_lookup[string.upper(config.REPORT_KEY or "F10")] or Key.F10

    RegisterKeyBind(apply_key, function()
        safe_apply("hotkey-apply", true)
    end)
    RegisterKeyBind(disable_key, function()
        state.disabled = true
        state.last_result = "disabled"
        log_info("disabled runtime writes reason=hotkey key=" .. tostring(config.DISABLE_KEY))
    end)
    RegisterKeyBind(next_test_key, function()
        queue_test_step(nil, active_test_index(test_radii()) + 1, "hotkey-next")
    end)
    RegisterKeyBind(report_key, function()
        safe_report("hotkey-report")
    end)
    log_info("keybinds registered apply=" .. tostring(config.APPLY_KEY) .. " disable=" .. tostring(config.DISABLE_KEY) .. " next_test=" .. tostring(config.NEXT_TEST_KEY) .. " report=" .. tostring(config.REPORT_KEY))
end

load_config()
register_console_interface()
start_dashboard_bridge()
register_ability_hooks("startup")
schedule_ability_hook_retries()
schedule_startup_passes()
register_keybinds()

log_info(MOD_VERSION .. " loaded magnet_radius=" .. tostring(config.MAGNET_RADIUS) .. " safe_mode=" .. tostring(config.SAFE_MODE) .. " startup_apply=" .. tostring(config.APPLY_ON_STARTUP) .. " test_radii=" .. tostring(config.TEST_RADII) .. " interaction_patch=" .. tostring(config.PATCH_INTERACTION_DISTANCE) .. " command=" .. tostring(config.CONSOLE_COMMAND))
