local MOD_NAME = "AlphaGoatProject"
local MOD_VERSION = "v003-dashboard-console-bridge-apex-goats"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    LOG_LEVEL = "info",
    ENABLE_FILE_LOG = "true",
    APPLY_KEY = "F8",
    REPORT_KEY = "F9",
    CLASS_HUNT_KEY = "F10",
    CONSOLE_STATUS_KEY = "F11",
    APPLY_ON_STARTUP = "true",
    APPLY_DELAY_MS = "5000,15000,30000",
    LOOP_ENABLED = "false",
    LOOP_INTERVAL_MS = "20000",
    HEALTH_MULTIPLIER = "3.0",
    DAMAGE_MULTIPLIER = "2.0",
    RESISTANCE_MULTIPLIER = "1.5",
    SPEED_MULTIPLIER = "1.0",
    AGGRO_RANGE_MULTIPLIER = "2.0",
    ATTACK_RANGE_MULTIPLIER = "1.25",
    SPAWN_COUNT_MULTIPLIER = "2.0",
    SPAWN_RATE_MULTIPLIER = "2.0",
    RESPAWN_TARGET_MINUTES = "15",
    VANILLA_RESPAWN_MINUTES = "120",
    COUNT_MODE = "2x",
    ENABLE_CONSOLE_INTERFACE = "true",
    CONSOLE_COMMAND = "agp",
    CONSOLE_DEFAULT_SESSION = "default",
    ENABLE_DASHBOARD_COMMAND_BRIDGE = "true",
    DASHBOARD_COMMAND_FILE = "dashboard-command.txt",
    DASHBOARD_ACK_FILE = "dashboard-command-ack.txt",
    DASHBOARD_COMMAND_POLL_MS = "1000",
    DASHBOARD_COMMAND_MAX_BYTES = "4096",
    MAX_NUMERIC_VALUE = "999999",
    MAX_OBJECTS_PER_CLASS = "120",
    MAX_CLASSES_PER_HUNT = "20000",
    MAX_HUNT_RESULTS = "400",
    MAX_REPORT_LINES = "120",
    SCAN_CLASSES = "BP_Goat_C,BP_Animal_Goat_C,BP_Creature_Goat_C,BP_GoatCharacter_C,R5AnimalCharacter,R5CreatureCharacter,R5NPCCharacter,R5GameplaySpawner,R5GameplaySpawnerParams,Actor",
    GOAT_PATTERNS = "goat,capra",
    SPAWNER_PATTERNS = "spawn,spawner,herd,encounter,population,wildlife,animal",
    EXCLUDE_PATTERNS = "widget,ui,camera,controller,playerstate,gamestate,inventory,tooltip,textblock,quest,recruit,ai_poi_forquest",
}

local key_lookup = {
    F1 = Key.F1, F2 = Key.F2, F3 = Key.F3, F4 = Key.F4,
    F5 = Key.F5, F6 = Key.F6, F7 = Key.F7, F8 = Key.F8,
    F9 = Key.F9, F10 = Key.F10, F11 = Key.F11,
}

local state = {
    passes = 0,
    reports = 0,
    class_hunts = 0,
    objects_seen = 0,
    goat_matches = 0,
    spawner_matches = 0,
    objects_touched = 0,
    fields_changed = 0,
    components_seen = 0,
    components_touched = 0,
    errors = 0,
    applied = {},
    loaded_at = os.date("%Y-%m-%d %H:%M:%S"),
    file_log_status = "not-opened",
    file_log_path = "",
    console_status = "not-registered",
    console_sequence = 0,
    session_label = "default",
    last_command_id = "",
    last_command = "",
    last_mark = "",
    last_action = "loaded",
    last_result = "ready",
    last_error = "",
    last_report_lines = 0,
    apex_enabled = false,
    loop_active = false,
    dashboard_bridge_status = "not-started",
    dashboard_command_file = "",
    dashboard_ack_file = "",
    last_dashboard_command_id = "",
    last_dashboard_command = "",
    last_dashboard_result = "",
    last_dashboard_poll_time = "",
}

local health_fields = {
    "MaxHealth", "HealthMax", "BaseMaxHealth", "DefaultMaxHealth",
    "Health", "CurrentHealth", "BaseHealth", "DefaultHealth", "HP", "MaxHP",
}

local damage_fields = {
    "Damage", "BaseDamage", "AttackDamage", "MeleeDamage", "BiteDamage",
    "HitDamage", "DamageAmount", "AttackPower", "Power",
}

local resistance_fields = {
    "DamageResistance", "DamageResist", "Armor", "Armour", "Defense",
    "Defence", "PhysicalResistance",
}

local speed_fields = {
    "WalkSpeed", "RunSpeed", "MaxWalkSpeed", "MovementSpeed", "Speed",
}

local aggro_range_fields = {
    "AggroRadius", "AggroRange", "AggressionRadius", "PerceptionRadius",
    "SightRadius", "LoseInterestRange", "DetectionRadius", "HearingRange",
    "ChaseRange",
}

local attack_range_fields = {
    "AttackRange", "MeleeRange", "BiteRange", "EngageRange",
}

local aggressive_true_fields = {
    "bAggressive", "bIsAggressive", "bHostile", "bIsHostile",
    "bCanAttack", "bCanAttackPlayer", "bAttackPlayers", "bShouldAttack",
    "bUseAggro", "bEnableAggro", "bChasePlayer", "bCanChase",
}

local aggressive_false_fields = {
    "bPassive", "bIsPassive", "bDocile", "bFleeFromPlayer",
    "bShouldFlee", "bAvoidPlayer", "bScared", "bFearful",
}

local spawn_count_fields = {
    "SpawnCount", "NumToSpawn", "Count", "DesiredCount", "MinCount", "MaxCount",
    "MinSpawnCount", "MaxSpawnCount", "MaxAlive", "Population", "Density",
}

local spawn_rate_fields = {
    "SpawnRate", "SpawnWeight", "Weight", "SpawnChance", "Chance",
    "RespawnRate", "RespawnFrequency",
}

local inverse_spawn_time_fields = {
    "RespawnDelay", "SpawnDelay", "SpawnInterval", "MinRespawnDelay",
    "MaxRespawnDelay", "RespawnTime", "Cooldown",
}

local class_hunt_patterns = {
    "goat", "capra", "animal", "wildlife", "herd", "spawn", "spawner",
    "population", "health", "damage", "attack", "respawn", "aggro",
    "aggression", "hostile", "perception", "sight",
}

local function trim(value)
    return tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function script_dir()
    local src = debug.getinfo(1, "S").source or ""
    local path = src:sub(1, 1) == "@" and src:sub(2) or src
    return path:match("^(.*[/\\])") or ""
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

local function to_number(key, fallback)
    local value = tonumber(config[key])
    if value == nil then return fallback end
    return value
end

local function to_int(key, fallback)
    return math.floor(to_number(key, fallback))
end

local function config_bool(key, fallback)
    local value = tostring(config[key] or ""):lower()
    if value == "true" or value == "1" or value == "yes" or value == "on" then return true end
    if value == "false" or value == "0" or value == "no" or value == "off" then return false end
    return fallback
end

local function load_config()
    local file = io.open(script_dir() .. "config.txt", "r")
    if not file then return end
    for line in file:lines() do
        local clean = line:gsub("#.*$", "")
        local key, value = clean:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if key and config[key] ~= nil and value ~= nil and trim(value) ~= "" then
            config[key] = trim(value)
        end
    end
    file:close()
    state.session_label = trim(config.CONSOLE_DEFAULT_SESSION or "default")
end

local log_file_handle = nil

local function open_log_file()
    if not config_bool("ENABLE_FILE_LOG", true) then
        state.file_log_status = "disabled"
        return
    end
    local path = script_dir() .. MOD_NAME .. ".log"
    state.file_log_path = path
    local handle = io.open(path, "a")
    if handle then
        log_file_handle = handle
        state.file_log_status = "enabled"
        handle:write(string.format("\n--- %s %s session %s ---\n", MOD_NAME, MOD_VERSION, os.date("%Y-%m-%d %H:%M:%S")))
        handle:flush()
    else
        state.file_log_status = "failed"
    end
end

local function log_info(message)
    if config.LOG_LEVEL ~= "quiet" then
        local line = LOG_PREFIX .. " " .. message
        print(line)
        if log_file_handle then
            log_file_handle:write(string.format("[%s] %s\n", os.date("%H:%M:%S"), message))
            log_file_handle:flush()
        end
    end
end

local function safe_call(fn, ...)
    return pcall(fn, ...)
end

local function safe_name(obj)
    if not obj then return "<nil>" end
    local ok, value = safe_call(function()
        if obj.GetFName then return obj:GetFName():ToString() end
        if obj.GetName then return tostring(obj:GetName()) end
        return tostring(obj)
    end)
    if ok and value then return tostring(value) end
    return "<name-error>"
end

local function safe_full_name(obj)
    if not obj then return "<nil>" end
    local ok, value = safe_call(function()
        if obj.GetFullName then return tostring(obj:GetFullName()) end
        return tostring(obj)
    end)
    if ok and value then return tostring(value) end
    return safe_name(obj)
end

local function safe_class_name(obj)
    if not obj then return "<nil>" end
    local ok, value = safe_call(function()
        if obj.GetClass then return safe_name(obj:GetClass()) end
        return "<unknown-class>"
    end)
    if ok and value then return tostring(value) end
    return "<class-error>"
end

local function contains_any(text, patterns)
    local lower = tostring(text or ""):lower()
    for _, pattern in ipairs(patterns) do
        if pattern ~= "" and lower:find(pattern, 1, true) then return true end
    end
    return false
end

local function object_text(obj)
    return table.concat({ safe_class_name(obj), safe_name(obj), safe_full_name(obj) }, " ")
end

local function try_read(obj, field)
    local ok, value = safe_call(function() return obj[field] end)
    if ok then return value, true end
    return nil, false
end

local function try_write(obj, field, value)
    local ok = safe_call(function() obj[field] = value end)
    if ok then return true end
    state.errors = state.errors + 1
    return false
end

local function clamp(value)
    local cap = to_number("MAX_NUMERIC_VALUE", 999999)
    if value > cap then return cap end
    if value < 0 then return 0 end
    return value
end

local function object_key(obj)
    return safe_full_name(obj)
end

local function multiply_field(obj, field, multiplier, label)
    if multiplier == 1 then return false end
    local value, readable = try_read(obj, field)
    if not readable or type(value) ~= "number" or value <= 0 then return false end

    local key = object_key(obj) .. "::" .. field .. "::" .. label
    if state.applied[key] then return false end

    local updated = clamp(value * multiplier)
    if updated == value then return false end
    if try_write(obj, field, updated) then
        state.applied[key] = true
        state.fields_changed = state.fields_changed + 1
        log_info(string.format("field-change kind=%s object=%s field=%s before=%s after=%s", label, safe_name(obj), field, tostring(value), tostring(updated)))
        return true
    end
    return false
end

local function set_bool_field(obj, field, value, label)
    local before, readable = try_read(obj, field)
    if not readable or type(before) ~= "boolean" or before == value then return false end

    local key = object_key(obj) .. "::" .. field .. "::" .. label
    if state.applied[key] then return false end

    if try_write(obj, field, value) then
        state.applied[key] = true
        state.fields_changed = state.fields_changed + 1
        log_info(string.format("field-change kind=%s object=%s field=%s before=%s after=%s", label, safe_name(obj), field, tostring(before), tostring(value)))
        return true
    end
    return false
end

local function divide_field(obj, field, divisor, label)
    if divisor == 1 then return false end
    local value, readable = try_read(obj, field)
    if not readable or type(value) ~= "number" or value <= 0 then return false end

    local key = object_key(obj) .. "::" .. field .. "::" .. label
    if state.applied[key] then return false end

    local updated = clamp(value / divisor)
    if updated == value then return false end
    if try_write(obj, field, updated) then
        state.applied[key] = true
        state.fields_changed = state.fields_changed + 1
        log_info(string.format("field-change kind=%s object=%s field=%s before=%s after=%s", label, safe_name(obj), field, tostring(value), tostring(updated)))
        return true
    end
    return false
end

local function set_respawn_field(obj, field, label)
    local value, readable = try_read(obj, field)
    if not readable or type(value) ~= "number" or value <= 0 then return false end

    local target_minutes = to_number("RESPAWN_TARGET_MINUTES", 15)
    local vanilla_minutes = to_number("VANILLA_RESPAWN_MINUTES", 120)
    local target = value

    if value >= vanilla_minutes * 60 * 0.75 then
        target = target_minutes * 60
    elseif value >= vanilla_minutes * 0.75 then
        target = target_minutes
    else
        target = value / to_number("SPAWN_RATE_MULTIPLIER", 2.0)
    end

    target = clamp(target)
    if target >= value then return false end

    local key = object_key(obj) .. "::" .. field .. "::" .. label
    if state.applied[key] then return false end

    if try_write(obj, field, target) then
        state.applied[key] = true
        state.fields_changed = state.fields_changed + 1
        log_info(string.format("field-change kind=%s object=%s field=%s before=%s after=%s", label, safe_name(obj), field, tostring(value), tostring(target)))
        return true
    end
    return false
end

local function tune_fields(obj, fields, multiplier, label)
    local changed = 0
    for _, field in ipairs(fields) do
        if multiply_field(obj, field, multiplier, label) then changed = changed + 1 end
    end
    return changed
end

local function tune_bool_fields(obj, fields, value, label)
    local changed = 0
    for _, field in ipairs(fields) do
        if set_bool_field(obj, field, value, label) then changed = changed + 1 end
    end
    return changed
end

local function tune_inverse_fields(obj, fields, divisor, label)
    local changed = 0
    for _, field in ipairs(fields) do
        if divide_field(obj, field, divisor, label) then changed = changed + 1 end
    end
    return changed
end

local function tune_respawn_fields(obj, fields, label)
    local changed = 0
    for _, field in ipairs(fields) do
        if set_respawn_field(obj, field, label) then changed = changed + 1 end
    end
    return changed
end

local function collect_components(actor)
    local components = {}
    local ok, value = safe_call(function()
        if actor.GetComponents then return actor:GetComponents() end
        return nil
    end)
    if not ok or not value then return components end

    local ok_num, count = safe_call(function()
        if value.Num then return value:Num() end
        return nil
    end)
    if ok_num and type(count) == "number" then
        for index = 0, math.min(count - 1, 32) do
            local ok_item, item = safe_call(function()
                if value.Get then return value:Get(index) end
                return value[index + 1]
            end)
            if ok_item and item then components[#components + 1] = item end
        end
        return components
    end

    safe_call(function()
        for _, item in pairs(value) do
            if item then components[#components + 1] = item end
            if #components >= 32 then break end
        end
    end)
    return components
end

local function tune_goat_strength_and_aggression(obj)
    local changed = 0
    changed = changed + tune_fields(obj, health_fields, to_number("HEALTH_MULTIPLIER", 3.0), "goat-health")
    changed = changed + tune_fields(obj, damage_fields, to_number("DAMAGE_MULTIPLIER", 2.0), "goat-damage")
    changed = changed + tune_fields(obj, resistance_fields, to_number("RESISTANCE_MULTIPLIER", 1.5), "goat-resistance")
    changed = changed + tune_fields(obj, speed_fields, to_number("SPEED_MULTIPLIER", 1.0), "goat-speed")
    changed = changed + tune_fields(obj, aggro_range_fields, to_number("AGGRO_RANGE_MULTIPLIER", 2.0), "goat-aggro-range")
    changed = changed + tune_fields(obj, attack_range_fields, to_number("ATTACK_RANGE_MULTIPLIER", 1.25), "goat-attack-range")
    changed = changed + tune_bool_fields(obj, aggressive_true_fields, true, "goat-aggressive")
    changed = changed + tune_bool_fields(obj, aggressive_false_fields, false, "goat-aggressive")
    return changed
end

local function tune_goat_population(obj)
    local changed = 0
    changed = changed + tune_fields(obj, spawn_count_fields, to_number("SPAWN_COUNT_MULTIPLIER", 2.0), "goat-spawn-count")
    changed = changed + tune_fields(obj, spawn_rate_fields, to_number("SPAWN_RATE_MULTIPLIER", 2.0), "goat-spawn-rate")
    changed = changed + tune_respawn_fields(obj, inverse_spawn_time_fields, "goat-respawn-target")
    return changed
end

local function is_candidate(obj, goat_patterns, exclude_patterns)
    local text = object_text(obj)
    if contains_any(text, exclude_patterns) then return false end
    return contains_any(text, goat_patterns)
end

local function is_spawner_candidate(obj, goat_patterns, spawner_patterns, exclude_patterns)
    local text = object_text(obj)
    if contains_any(text, exclude_patterns) then return false end
    return contains_any(text, goat_patterns) and contains_any(text, spawner_patterns)
end

local function apply_to_object(obj, goat_patterns, spawner_patterns, exclude_patterns)
    state.objects_seen = state.objects_seen + 1
    local changed = 0
    local goat = is_candidate(obj, goat_patterns, exclude_patterns)
    local spawner = is_spawner_candidate(obj, goat_patterns, spawner_patterns, exclude_patterns)

    if goat then
        state.goat_matches = state.goat_matches + 1
        changed = changed + tune_goat_strength_and_aggression(obj)

        for _, component in ipairs(collect_components(obj)) do
            state.components_seen = state.components_seen + 1
            local component_changed = tune_goat_strength_and_aggression(component)
            if component_changed > 0 then
                state.components_touched = state.components_touched + 1
                changed = changed + component_changed
            end
        end
    end

    if spawner then
        state.spawner_matches = state.spawner_matches + 1
        changed = changed + tune_goat_population(obj)
    end

    if changed > 0 then
        state.objects_touched = state.objects_touched + 1
    end
end

local function scan_class(class_name, callback)
    local ok, objects = safe_call(FindAllOf, class_name)
    if not ok or not objects then
        log_info("scan-unavailable class=" .. tostring(class_name))
        return
    end

    local scanned = 0
    local max_objects = to_int("MAX_OBJECTS_PER_CLASS", 120)
    for _, obj in pairs(objects) do
        scanned = scanned + 1
        if scanned > max_objects then break end
        callback(obj)
    end
end

local function apply_pass(reason)
    state.passes = state.passes + 1
    state.last_action = "apply"
    state.last_result = "running"
    local before_changed = state.fields_changed
    local before_touched = state.objects_touched
    local goat_patterns = split_csv(config.GOAT_PATTERNS, true)
    local spawner_patterns = split_csv(config.SPAWNER_PATTERNS, true)
    local exclude_patterns = split_csv(config.EXCLUDE_PATTERNS, true)

    log_info(string.format("apply-pass begin pass=%d reason=%s", state.passes, tostring(reason or "manual")))
    for _, class_name in ipairs(split_csv(config.SCAN_CLASSES, false)) do
        scan_class(class_name, function(obj)
            apply_to_object(obj, goat_patterns, spawner_patterns, exclude_patterns)
        end)
    end
    log_info(string.format(
        "apply-pass end pass=%d reason=%s seen=%d goat_matches=%d spawner_matches=%d touched_total=%d touched_this=%d components_seen=%d components_touched=%d fields_total=%d fields_this=%d errors=%d",
        state.passes,
        tostring(reason or "manual"),
        state.objects_seen,
        state.goat_matches,
        state.spawner_matches,
        state.objects_touched,
        state.objects_touched - before_touched,
        state.components_seen,
        state.components_touched,
        state.fields_changed,
        state.fields_changed - before_changed,
        state.errors
    ))
    state.last_result = "applied"
end

local function report_pass()
    state.reports = state.reports + 1
    local goat_patterns = split_csv(config.GOAT_PATTERNS, true)
    local spawner_patterns = split_csv(config.SPAWNER_PATTERNS, true)
    local exclude_patterns = split_csv(config.EXCLUDE_PATTERNS, true)
    local reported = 0
    local max_lines = to_int("MAX_REPORT_LINES", 120)

    log_info(string.format("goat-report begin report=%d", state.reports))
    for _, class_name in ipairs(split_csv(config.SCAN_CLASSES, false)) do
        if reported >= max_lines then break end
        scan_class(class_name, function(obj)
            if reported >= max_lines then return end
            local goat = is_candidate(obj, goat_patterns, exclude_patterns)
            local spawner = is_spawner_candidate(obj, goat_patterns, spawner_patterns, exclude_patterns)
            if goat or spawner then
                reported = reported + 1
                log_info(string.format("goat-candidate report=%d class=%s name=%s spawner=%s full=%s", state.reports, safe_class_name(obj), safe_name(obj), tostring(spawner), safe_full_name(obj)))
            end
        end)
    end
    state.last_report_lines = reported
    log_info(string.format("goat-report end report=%d lines=%d", state.reports, reported))
    state.last_action = "report"
    state.last_result = "reported"
end

local function class_hunt_matches(text)
    local lower = tostring(text or ""):lower()
    for _, pattern in ipairs(class_hunt_patterns) do
        if lower:find(pattern, 1, true) then return true end
    end
    return false
end

local function class_hunt()
    state.class_hunts = state.class_hunts + 1
    local max_classes = to_int("MAX_CLASSES_PER_HUNT", 20000)
    local max_results = to_int("MAX_HUNT_RESULTS", 400)
    local results = 0

    log_info(string.format("goat-class-hunt begin run=%d", state.class_hunts))
    local ok, classes = safe_call(FindObjects, max_classes, "Class", nil, nil, nil, false)
    if not ok or not classes then
        ok, classes = safe_call(FindAllOf, "Class")
    end
    if not ok or not classes then
        log_info("goat-class-hunt unavailable")
        return
    end

    for _, klass in pairs(classes) do
        if results >= max_results then break end
        local class_name = safe_full_name(klass)
        if class_hunt_matches(class_name) then
            results = results + 1
            log_info(string.format("goat-class-candidate class=%s", class_name))
        end

        local ok_funcs = safe_call(function()
            if klass.ForEachFunction then
                klass:ForEachFunction(function(func)
                    if results >= max_results then return end
                    local func_name = safe_name(func)
                    if class_hunt_matches(class_name) or class_hunt_matches(func_name) then
                        results = results + 1
                        log_info(string.format("goat-class-func class=%s function=%s full=%s", class_name, func_name, safe_full_name(func)))
                    end
                end)
            end
        end)
        if not ok_funcs and class_hunt_matches(class_name) then
            log_info(string.format("goat-class-functions-unreadable class=%s", class_name))
        end
    end

    log_info(string.format("goat-class-hunt end run=%d results=%d", state.class_hunts, results))
    state.last_action = "hunt"
    state.last_result = "hunt-results-" .. tostring(results)
end

local function enable_apex_profile()
    config.HEALTH_MULTIPLIER = "5.0"
    config.DAMAGE_MULTIPLIER = "3.0"
    config.RESISTANCE_MULTIPLIER = "2.0"
    config.SPEED_MULTIPLIER = "1.15"
    config.AGGRO_RANGE_MULTIPLIER = "3.0"
    config.ATTACK_RANGE_MULTIPLIER = "1.75"
    config.SPAWN_COUNT_MULTIPLIER = "3.0"
    config.SPAWN_RATE_MULTIPLIER = "4.0"
    config.RESPAWN_TARGET_MINUTES = "10"
    state.apex_enabled = true
    state.applied = {}
    log_info("apex-profile enabled health=5 damage=3 resistance=2 speed=1.15 aggro=3 attack_range=1.75 spawn_count=3 respawn_target_minutes=10")
    apply_pass("apex-profile")
end

local function schedule_apply(delay_text)
    local delay = tonumber(delay_text) or 0
    ExecuteWithDelay(delay, function()
        ExecuteInGameThread(function()
            apply_pass("startup-" .. tostring(delay) .. "ms")
        end)
    end)
end

local function schedule_loop()
    if not config_bool("LOOP_ENABLED", false) or not state.loop_active then return end
    ExecuteWithDelay(to_int("LOOP_INTERVAL_MS", 20000), function()
        ExecuteInGameThread(function()
            if not state.loop_active then return end
            apply_pass("loop")
            schedule_loop()
        end)
    end)
end

local function start_apply_loop()
    config.LOOP_ENABLED = "true"
    if state.loop_active then
        log_info("apply-loop already-active interval_ms=" .. tostring(config.LOOP_INTERVAL_MS))
        return
    end
    state.loop_active = true
    log_info("apply-loop enabled interval_ms=" .. tostring(config.LOOP_INTERVAL_MS))
    schedule_loop()
end

local function stop_apply_loop()
    config.LOOP_ENABLED = "false"
    state.loop_active = false
    log_info("apply-loop disabled")
end

local function truncate_text(value, max_len)
    local text = tostring(value or "")
    max_len = max_len or 240
    if #text > max_len then return text:sub(1, max_len - 3) .. "..." end
    return text
end

local function console_token(value)
    local text = tostring(value or ""):gsub("[%c\r\n\t]", " ")
    text = trim(text):gsub("%s+", "_")
    if text == "" then return "-" end
    return truncate_text(text, 180)
end

local function next_console_command_id()
    state.console_sequence = state.console_sequence + 1
    return string.format("agp-%s-%04d", os.date("%H%M%S"), state.console_sequence)
end

local function console_log(output_device, line)
    local text = tostring(line or "")
    if output_device and type(output_device.Log) == "function" then
        pcall(function() output_device:Log(text) end)
    end
    log_info("console-output " .. text)
end

local function console_event(name, fields)
    local parts = {
        "console-event",
        "id=" .. console_token(state.last_command_id),
        "session=" .. console_token(state.session_label),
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
        "Alpha Goat status:",
        "build=" .. MOD_VERSION .. " loaded_at=" .. tostring(state.loaded_at) .. " session=" .. tostring(state.session_label),
        "console=" .. tostring(state.console_status) .. " bridge=" .. tostring(state.dashboard_bridge_status)
            .. " last=" .. tostring(state.last_dashboard_command ~= "" and state.last_dashboard_command or state.last_command)
            .. " result=" .. tostring(state.last_dashboard_result ~= "" and state.last_dashboard_result or state.last_result),
        "passes=" .. tostring(state.passes) .. " reports=" .. tostring(state.reports) .. " hunts=" .. tostring(state.class_hunts)
            .. " goat_matches=" .. tostring(state.goat_matches) .. " spawner_matches=" .. tostring(state.spawner_matches),
        "touched=" .. tostring(state.objects_touched) .. " components_touched=" .. tostring(state.components_touched)
            .. " fields_changed=" .. tostring(state.fields_changed) .. " errors=" .. tostring(state.errors),
        "profile apex=" .. tostring(state.apex_enabled) .. " loop=" .. tostring(state.loop_active)
            .. " health=" .. tostring(config.HEALTH_MULTIPLIER) .. " damage=" .. tostring(config.DAMAGE_MULTIPLIER)
            .. " aggro=" .. tostring(config.AGGRO_RANGE_MULTIPLIER) .. " spawn_count=" .. tostring(config.SPAWN_COUNT_MULTIPLIER)
            .. " respawn_target_minutes=" .. tostring(config.RESPAWN_TARGET_MINUTES),
    }
end

local function console_status(output_device)
    for _, line in ipairs(status_lines()) do
        console_log(output_device, line)
        log_info("console-status " .. line)
    end
    console_event("status", { result = "printed" })
end

local function goal_lines()
    return {
        "Alpha Goat test goals:",
        "1. Confirm v003 loads with console-interface registered and dashboard-bridge watching.",
        "2. Run agp report near goats and capture goat-candidate lines.",
        "3. Run agp apply or agp apex and capture field-change lines for health, damage, aggression, and spawners.",
        "4. Observe whether goats aggro sooner, hit harder, survive longer, and return faster after respawn.",
        "5. Run agp handoff before copying logs for Workbench analysis.",
    }
end

local function console_goals(output_device)
    for _, line in ipairs(goal_lines()) do
        console_log(output_device, line)
        log_info("console-goals " .. line)
    end
    console_event("goals", { result = "printed" })
end

local function route_lines()
    return {
        "Recommended Alpha Goat bridge route:",
        "1. agp ping",
        "2. agp cockpit",
        "3. agp report",
        "4. agp apply",
        "5. agp apex if normal apply did not make goats mean enough",
        "6. agp hunt if no goat candidates appear",
        "7. agp handoff",
    }
end

local function console_route(output_device)
    for _, line in ipairs(route_lines()) do
        console_log(output_device, line)
        log_info("console-route " .. line)
    end
    console_event("route", { result = "printed" })
end

local function cockpit_lines()
    return {
        "Alpha Goat cockpit:",
        "Build: " .. MOD_VERSION .. " session=" .. tostring(state.session_label),
        "Bridge: " .. tostring(state.dashboard_bridge_status) .. " command_file=" .. tostring(state.dashboard_command_file ~= "" and state.dashboard_command_file or "<not-started>"),
        "Counters: passes=" .. tostring(state.passes) .. " goat_matches=" .. tostring(state.goat_matches)
            .. " spawners=" .. tostring(state.spawner_matches) .. " fields=" .. tostring(state.fields_changed),
        "Power: apex=" .. tostring(state.apex_enabled) .. " health=" .. tostring(config.HEALTH_MULTIPLIER)
            .. " damage=" .. tostring(config.DAMAGE_MULTIPLIER) .. " aggro=" .. tostring(config.AGGRO_RANGE_MULTIPLIER)
            .. " spawn_count=" .. tostring(config.SPAWN_COUNT_MULTIPLIER) .. " respawn_target=" .. tostring(config.RESPAWN_TARGET_MINUTES) .. "m",
        "Next best commands: agp report, agp apply, agp apex, agp hunt, agp handoff",
    }
end

local function console_cockpit(output_device)
    for _, line in ipairs(cockpit_lines()) do
        console_log(output_device, line)
        log_info("console-cockpit " .. line)
    end
    console_event("cockpit", { result = "printed" })
end

local function console_config(output_device)
    local lines = {
        "health_multiplier=" .. tostring(config.HEALTH_MULTIPLIER),
        "damage_multiplier=" .. tostring(config.DAMAGE_MULTIPLIER),
        "resistance_multiplier=" .. tostring(config.RESISTANCE_MULTIPLIER),
        "aggro_range_multiplier=" .. tostring(config.AGGRO_RANGE_MULTIPLIER),
        "spawn_count_multiplier=" .. tostring(config.SPAWN_COUNT_MULTIPLIER),
        "respawn_target_minutes=" .. tostring(config.RESPAWN_TARGET_MINUTES),
        "console_command=" .. tostring(config.CONSOLE_COMMAND) .. " dashboard_bridge=" .. tostring(config.ENABLE_DASHBOARD_COMMAND_BRIDGE),
    }
    for _, line in ipairs(lines) do
        console_log(output_device, line)
        log_info("console-config " .. line)
    end
    console_event("config", { result = "printed" })
end

local function console_safe(output_device)
    local lines = {
        "lab-only=true save_mutation=false direct_spawn=false",
        "runtime_changes=reflected goat actor/component/spawner fields only",
        "quest_exclusions=" .. tostring(config.EXCLUDE_PATTERNS),
        "apex=stronger runtime multipliers; use in backup world first",
    }
    for _, line in ipairs(lines) do
        console_log(output_device, line)
        log_info("console-safe " .. line)
    end
    console_event("safe", { result = "printed" })
end

local function queue_game_thread_action(output_device, label, fn)
    state.last_action = label
    state.last_result = "queued"
    console_log(output_device, "queued " .. label .. " on game thread")
    console_event("action-queued", { action = label })
    local function run()
        local ok, err = pcall(fn)
        if ok then
            state.last_result = "ok"
            log_info("console-action-complete action=" .. console_token(label) .. " result=ok")
        else
            state.last_result = "failed"
            state.last_error = tostring(err)
            log_info("console-action-failed action=" .. console_token(label) .. " error=" .. tostring(err))
        end
    end
    if type(ExecuteInGameThread) == "function" then
        ExecuteInGameThread(run)
    else
        run()
    end
end

local function console_handoff(output_device)
    console_log(output_device, "Workbench handoff markers emitted. Use Logs > Copy + Prepare Analysis.")
    for _, line in ipairs(status_lines()) do log_info("console-status " .. line) end
    for _, line in ipairs(cockpit_lines()) do log_info("console-cockpit " .. line) end
    for _, line in ipairs(goal_lines()) do log_info("console-goals " .. line) end
    for _, line in ipairs(route_lines()) do log_info("console-route " .. line) end
    log_info("console-handoff session=" .. console_token(state.session_label)
        .. " last_command_id=" .. console_token(state.last_command_id)
        .. " last_action=" .. console_token(state.last_action)
        .. " last_result=" .. console_token(state.last_result)
        .. " last_mark=" .. console_token(state.last_mark)
        .. " apex=" .. console_token(state.apex_enabled)
        .. " goat_matches=" .. console_token(state.goat_matches)
        .. " spawner_matches=" .. console_token(state.spawner_matches)
        .. " fields_changed=" .. console_token(state.fields_changed)
        .. " errors=" .. console_token(state.errors))
    log_info("console-handoff focus=alpha_goat_bridge goat-candidate field-change goat-aggressive goat-aggro-range goat-respawn-target apply-pass errors crashes")
    console_event("handoff", { result = "ready" })
end

local function console_help(output_device)
    local lines = {
        "Alpha Goat commands:",
        "agp ping | cockpit | goals | route | status | config | safe",
        "agp report | apply | apex | hunt | loop-on | loop-off | handoff",
        "agp session <label> | agp mark <label>",
    }
    for _, line in ipairs(lines) do console_log(output_device, line) end
    console_event("help", { result = "printed" })
end

local function handle_console_command(full_command, params, output_device)
    state.last_command_id = next_console_command_id()
    local command = console_param(params, 1):lower()
    local arg_start = 2
    if command == tostring(config.CONSOLE_COMMAND or "agp"):lower() then
        command = console_param(params, 2):lower()
        arg_start = 3
    end
    state.last_command = command ~= "" and command or "help"
    state.last_result = "running"
    console_event("command-begin", { command = state.last_command })

    if command == "" or command == "help" or command == "?" then
        console_help(output_device)
        state.last_result = "printed"
    elseif command == "ping" then
        console_log(output_device, "pong " .. MOD_NAME .. " " .. MOD_VERSION .. " session=" .. tostring(state.session_label))
        state.last_result = "pong"
    elseif command == "cockpit" or command == "now" or command == "next" then
        console_cockpit(output_device)
        state.last_result = "printed"
    elseif command == "goals" or command == "goal" or command == "todo" then
        console_goals(output_device)
        state.last_result = "printed"
    elseif command == "route" or command == "plan" then
        console_route(output_device)
        state.last_result = "printed"
    elseif command == "session" then
        local label = console_join_params(params, arg_start)
        state.session_label = label ~= "" and label or "default"
        console_log(output_device, "session=" .. tostring(state.session_label))
        log_info("console-session label=" .. console_token(state.session_label))
        state.last_result = "session-set"
    elseif command == "mark" then
        local label = console_join_params(params, arg_start)
        state.last_mark = label ~= "" and label or "mark"
        console_log(output_device, "marked " .. tostring(state.last_mark))
        log_info("console-mark session=" .. console_token(state.session_label)
            .. " label=" .. console_token(state.last_mark)
            .. " command_id=" .. console_token(state.last_command_id)
            .. " goat_matches=" .. console_token(state.goat_matches)
            .. " fields_changed=" .. console_token(state.fields_changed))
        state.last_result = "marked"
    elseif command == "handoff" then
        console_handoff(output_device)
        state.last_result = "handoff-ready"
    elseif command == "status" then
        console_status(output_device)
        state.last_result = "printed"
    elseif command == "config" then
        console_config(output_device)
        state.last_result = "printed"
    elseif command == "safe" or command == "safety" then
        console_safe(output_device)
        state.last_result = "printed"
    elseif command == "report" or command == "scan" or command == "f9" then
        queue_game_thread_action(output_device, "report", report_pass)
    elseif command == "apply" or command == "f8" then
        queue_game_thread_action(output_device, "apply", function() apply_pass("console") end)
    elseif command == "apex" or command == "strengthen" or command == "boost" then
        queue_game_thread_action(output_device, "apex", enable_apex_profile)
    elseif command == "hunt" or command == "classes" or command == "f10" then
        queue_game_thread_action(output_device, "hunt", class_hunt)
    elseif command == "loop-on" or command == "loopon" then
        start_apply_loop()
        state.last_result = "loop-on"
    elseif command == "loop-off" or command == "loopoff" then
        stop_apply_loop()
        state.last_result = "loop-off"
    else
        console_log(output_device, "unknown agp command: " .. tostring(command))
        log_info("console-unknown command=" .. console_token(command))
        console_help(output_device)
        state.last_result = "unknown"
    end

    console_event("command-end", { command = state.last_command, result = state.last_result })
    return true
end

local dashboard_bridge_busy = false

local dashboard_allowed_commands = {
    help = true, ping = true, cockpit = true, now = true, next = true,
    goals = true, goal = true, todo = true, route = true, plan = true,
    session = true, mark = true, handoff = true, status = true, config = true,
    safe = true, safety = true, report = true, scan = true, f9 = true,
    apply = true, f8 = true, apex = true, strengthen = true, boost = true,
    hunt = true, classes = true, f10 = true, ["loop-on"] = true, loopon = true,
    ["loop-off"] = true, loopoff = true,
}

local dashboard_commands_with_args = {
    session = true,
    mark = true,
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
    return truncate_text(text, max_len or 240)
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
        local trimmed = trim(line)
        if trimmed:match("^AGP%-DASHBOARD%-COMMAND%s+v1$") then
            data.magic = true
        else
            local key, value = trimmed:match("^([%w_]+)=(.*)$")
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
        log_info("dashboard-bridge ack-failed id=" .. console_token(command_id) .. " status=" .. console_token(status))
        return false
    end
    file:write("AGP-DASHBOARD-ACK v1\n")
    file:write("id=" .. dashboard_field(command_id, 120) .. "\n")
    file:write("processed_at=" .. os.date("%Y-%m-%d %H:%M:%S") .. "\n")
    file:write("status=" .. dashboard_field(status, 80) .. "\n")
    file:write("command=" .. dashboard_field(command, 120) .. "\n")
    file:write("message=" .. dashboard_field(message, 240) .. "\n")
    file:write("last_command_id=" .. dashboard_field(state.last_command_id, 120) .. "\n")
    file:write("last_result=" .. dashboard_field(state.last_result, 240) .. "\n")
    local count = math.min(#(output_lines or {}), 12)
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
        if #self.lines < 24 then
            self.lines[#self.lines + 1] = tostring(line or "")
        end
    end
    return device
end

local function split_dashboard_args(args)
    local result = {}
    for token in tostring(args or ""):gmatch("%S+") do
        result[#result + 1] = token
        if #result >= 8 then break end
    end
    return result
end

local function validate_dashboard_command(command, args)
    local cmd = trim(tostring(command or "")):lower()
    if cmd == tostring(config.CONSOLE_COMMAND or "agp"):lower() then
        return false, "missing-subcommand"
    end
    if cmd == "" then return false, "missing-command" end
    if not dashboard_allowed_commands[cmd] then return false, "command-not-allowed" end
    local arg_text = tostring(args or "")
    if arg_text:find("[\r\n\t]") then return false, "bad-args-control-character" end
    if #arg_text > 120 then return false, "args-too-long" end
    if arg_text ~= "" and not dashboard_commands_with_args[cmd] then
        return false, "args-not-allowed-for-command"
    end
    if arg_text ~= "" and not arg_text:match("^[%w%s%._%-]+$") then
        return false, "args-contain-unsupported-characters"
    end
    return true, cmd
end

local function process_dashboard_bridge_command()
    local command_path = state.dashboard_command_file
    if command_path == "" then
        command_path, state.dashboard_ack_file = dashboard_bridge_paths()
        state.dashboard_command_file = command_path
    end
    state.last_dashboard_poll_time = os.date("%H:%M:%S")

    local envelope = read_dashboard_envelope(command_path)
    if not envelope then return end

    local command_id = dashboard_field(envelope.id, 120)
    if command_id == "" then command_id = "missing-id" end
    if command_id == state.last_dashboard_command_id then return end

    local command = dashboard_field(envelope.command, 80):lower()
    local args = dashboard_field(envelope.args, 120)
    local display_command = trim("agp " .. command .. (args ~= "" and (" " .. args) or ""))

    if envelope.invalid then
        state.last_dashboard_command_id = command_id
        state.last_dashboard_command = display_command ~= "agp" and display_command or "<invalid>"
        state.last_dashboard_result = "rejected:" .. tostring(envelope.invalid)
        log_info("dashboard-bridge command-rejected id=" .. console_token(command_id)
            .. " reason=" .. console_token(envelope.invalid))
        write_dashboard_ack(command_id, "rejected", state.last_dashboard_command, envelope.invalid, {})
        pcall(function() os.remove(command_path) end)
        return
    end

    local allowed, validation = validate_dashboard_command(command, args)
    if not allowed then
        state.last_dashboard_command_id = command_id
        state.last_dashboard_command = display_command
        state.last_dashboard_result = "rejected:" .. tostring(validation)
        log_info("dashboard-bridge command-rejected id=" .. console_token(command_id)
            .. " command=" .. console_token(display_command)
            .. " reason=" .. console_token(validation))
        write_dashboard_ack(command_id, "rejected", display_command, validation, {})
        pcall(function() os.remove(command_path) end)
        return
    end

    command = validation
    local params = { command }
    for _, token in ipairs(split_dashboard_args(args)) do
        params[#params + 1] = token
    end

    state.last_dashboard_command_id = command_id
    state.last_dashboard_command = display_command
    state.last_dashboard_result = "running"
    log_info("dashboard-bridge command-received id=" .. console_token(command_id)
        .. " command=" .. console_token(display_command))

    local output_device = dashboard_output_device()
    local ok, err = pcall(function()
        handle_console_command("dashboard:" .. tostring(command_id), params, output_device)
    end)
    if ok then
        state.last_dashboard_result = "ok:" .. tostring(state.last_result)
        log_info("dashboard-bridge command-ack id=" .. console_token(command_id)
            .. " status=ok command=" .. console_token(display_command)
            .. " result=" .. console_token(state.last_result))
        write_dashboard_ack(command_id, "ok", display_command, state.last_result, output_device.lines)
    else
        state.last_dashboard_result = "failed:" .. tostring(err)
        log_info("dashboard-bridge command-ack id=" .. console_token(command_id)
            .. " status=failed command=" .. console_token(display_command)
            .. " error=" .. console_token(err))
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
    log_info("dashboard-bridge watching command_file=" .. state.dashboard_command_file
        .. " ack_file=" .. state.dashboard_ack_file
        .. " poll_ms=" .. tostring(to_int("DASHBOARD_COMMAND_POLL_MS", 1000))
        .. " allowed=help,ping,cockpit,goals,route,session,mark,handoff,status,config,safe,report,apply,apex,hunt,loop-on,loop-off")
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
    local command_name = config.CONSOLE_COMMAND ~= "" and config.CONSOLE_COMMAND or "agp"
    local ok, err = pcall(function()
        RegisterConsoleCommandHandler(command_name, handle_console_command)
    end)
    if ok then
        state.console_status = "registered:" .. command_name
        log_info("console-interface registered command=" .. command_name)
    else
        state.console_status = "failed"
        log_info("console-interface failed: " .. tostring(err))
    end
end

load_config()
open_log_file()
register_console_interface()
start_dashboard_bridge()

local apply_key = key_lookup[string.upper(config.APPLY_KEY or "F8")] or Key.F8
local report_key = key_lookup[string.upper(config.REPORT_KEY or "F9")] or Key.F9
local hunt_key = key_lookup[string.upper(config.CLASS_HUNT_KEY or "F10")] or Key.F10
local console_status_key = key_lookup[string.upper(config.CONSOLE_STATUS_KEY or "F11")] or Key.F11

RegisterKeyBind(apply_key, function()
    ExecuteInGameThread(function()
        apply_pass("manual-key")
    end)
end)

RegisterKeyBind(report_key, function()
    ExecuteInGameThread(function()
        report_pass()
    end)
end)

RegisterKeyBind(hunt_key, function()
    ExecuteInGameThread(function()
        class_hunt()
    end)
end)

if config_bool("APPLY_ON_STARTUP", true) then
    for _, delay_text in ipairs(split_csv(config.APPLY_DELAY_MS, false)) do
        schedule_apply(delay_text)
    end
end

if config_bool("LOOP_ENABLED", false) then
    state.loop_active = true
    schedule_loop()
end

RegisterKeyBind(console_status_key, function()
    ExecuteInGameThread(function()
        console_status(nil)
    end)
end)

log_info(MOD_VERSION .. " loaded. F8 applies goat tuning, F9 reports goat candidates, F10 hunts classes, F11 writes bridge status. console=" .. tostring(config.CONSOLE_COMMAND) .. " dashboard_bridge=" .. tostring(state.dashboard_bridge_status) .. ".")
