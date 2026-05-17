local MOD_NAME = "WR_FullFriendlyFire"
local MOD_VERSION = "v001-runtime-damageability-pass"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    LOG_LEVEL = "info",
    APPLY_ON_STARTUP = "true",
    APPLY_DELAY_MS = "5000,15000,30000",
    LOOP_ENABLED = "false",
    LOOP_INTERVAL_MS = "10000",
    APPLY_KEY = "F7",
    MAX_ACTORS_PER_PASS = "900",
    MAX_COMPONENTS_PER_ACTOR = "48",
    TARGET_CLASS_FILTER = "character,crew,ship,boat,ketch,brig,frigate,cutter,building,build,wall,floor,roof,door,foundation,station,dockyard",
    TARGET_CLASS_EXCLUDE = "camera,controller,playerstate,gamestate,widget,ui,inventoryview",
    COMPONENT_CLASS_FILTER = "damageable,health,ship,building,foliage,primitive,mesh",
    SETTING_OBJECT_CLASSES = "GameMode,GameState,WorldSettings,GameSession",
    HOOK_DAMAGE_EVENTS = "true",
}

local key_lookup = {
    F1 = Key.F1, F2 = Key.F2, F3 = Key.F3, F4 = Key.F4,
    F5 = Key.F5, F6 = Key.F6, F7 = Key.F7, F8 = Key.F8,
    F9 = Key.F9, F10 = Key.F10, F11 = Key.F11,
}

local state = {
    passes = 0,
    setting_objects = 0,
    actors_seen = 0,
    actors_seen_last_pass = 0,
    actors_matched = 0,
    actors_matched_last_pass = 0,
    actors_touched = 0,
    components_touched = 0,
    properties_changed = 0,
    errors = 0,
    damage_events = 0,
    last_summary = "not-run",
}

local actor_true_props = {
    "bCanBeDamaged",
    "bAllowFriendlyFire",
    "bFriendlyFire",
    "bCanDamageFriendly",
    "bCanDamageFriendlies",
    "bCanDamageAllies",
    "bCanDamageOwner",
    "bEnableFriendlyFire",
    "bAllowPVP",
    "bPVPEnabled",
    "bAllowBuildingDamage",
    "bAllowStructureDamage",
    "bAllowShipDamage",
    "bTakeDamageFromPlayers",
    "bCanReceiveDamage",
}

local actor_false_props = {
    "bIsInvulnerable",
    "bInvulnerable",
    "bInvincible",
    "bIgnoreFriendlyFire",
    "bIgnoreOwnerDamage",
    "bIgnoreTeamDamage",
    "bIgnoreAllyDamage",
    "bPreventFriendlyFire",
    "bPreventPlayerDamage",
    "bGodMode",
}

local component_true_props = {
    "bCanBeDamaged",
    "bCanReceiveDamage",
    "bReceiveDamage",
    "bAllowFriendlyFire",
    "bCanDamageFriendly",
    "bCanDamageAllies",
    "bAllowPlayerDamage",
    "bAllowShipDamage",
    "bAllowBuildingDamage",
}

local component_false_props = {
    "bIsInvulnerable",
    "bInvulnerable",
    "bInvincible",
    "bIgnoreFriendlyFire",
    "bIgnoreOwnerDamage",
    "bIgnoreTeamDamage",
    "bIgnoreAllyDamage",
    "bPreventFriendlyFire",
    "bPreventPlayerDamage",
}

local setting_true_props = {
    "bAllowPVP",
    "bPVPEnabled",
    "bAllowFriendlyFire",
    "bFriendlyFire",
    "bEnableFriendlyFire",
    "bAllowBuildingDamage",
    "bAllowStructureDamage",
    "bAllowShipDamage",
}

local setting_numeric_props = {
    DamageMultiplier = 1.0,
    PlayerDamageMultiplier = 1.0,
    StructureDamageMultiplier = 1.0,
    BuildingDamageMultiplier = 1.0,
    SiegeDamageMultiplier = 1.0,
}

local function script_dir()
    local src = debug.getinfo(1, "S").source or ""
    local path = src:sub(1, 1) == "@" and src:sub(2) or src
    return path:match("^(.*[/\\])") or ""
end

local function trim(value)
    return (value or ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function split_csv(value)
    local parts = {}
    for part in tostring(value or ""):gmatch("([^,]+)") do
        local item = trim(part):lower()
        if item ~= "" then parts[#parts + 1] = item end
    end
    return parts
end

local function split_csv_raw(value)
    local parts = {}
    for part in tostring(value or ""):gmatch("([^,]+)") do
        local item = trim(part)
        if item ~= "" then parts[#parts + 1] = item end
    end
    return parts
end

local function load_config()
    local f = io.open(script_dir() .. "config.txt", "r")
    if not f then return end
    for line in f:lines() do
        local key, value = line:gsub("#.*$", ""):match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        value = trim(value)
        if key and config[key] ~= nil and value ~= "" then
            config[key] = value
        end
    end
    f:close()

    config.APPLY_ON_STARTUP = tostring(config.APPLY_ON_STARTUP):lower()
    config.LOOP_ENABLED = tostring(config.LOOP_ENABLED):lower()
    config.HOOK_DAMAGE_EVENTS = tostring(config.HOOK_DAMAGE_EVENTS):lower()
    config.LOOP_INTERVAL_MS = tonumber(config.LOOP_INTERVAL_MS) or 10000
    config.MAX_ACTORS_PER_PASS = tonumber(config.MAX_ACTORS_PER_PASS) or 900
    config.MAX_COMPONENTS_PER_ACTOR = tonumber(config.MAX_COMPONENTS_PER_ACTOR) or 48
    config.APPLY_DELAYS = split_csv_raw(config.APPLY_DELAY_MS)
    config.TARGET_PATTERNS = split_csv(config.TARGET_CLASS_FILTER)
    config.EXCLUDE_PATTERNS = split_csv(config.TARGET_CLASS_EXCLUDE)
    config.COMPONENT_PATTERNS = split_csv(config.COMPONENT_CLASS_FILTER)
    config.SETTING_CLASSES = split_csv_raw(config.SETTING_OBJECT_CLASSES)
end

local function log_info(message)
    if config.LOG_LEVEL ~= "quiet" then
        print(LOG_PREFIX .. " " .. message)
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
    local ok, klass = pcall(function() return obj:GetClass() end)
    if not ok or not klass then return "<no class>" end
    return safe_fname(klass) or "<class>"
end

local function is_valid(obj)
    if not obj then return false end
    local ok, valid = pcall(function() return obj:IsValid() end)
    return ok and valid
end

local function safe_property(obj, prop_name)
    if not obj then return nil, false end
    local ok, value = pcall(function() return obj[prop_name] end)
    if ok then return value, true end
    return nil, false
end

local function safe_set_property(obj, prop_name, value)
    if not obj then return false end
    local before, readable = safe_property(obj, prop_name)
    if not readable or before == nil then return false end
    if before == value then return false end
    local ok = pcall(function() obj[prop_name] = value end)
    if ok then
        state.properties_changed = state.properties_changed + 1
        return true
    end
    state.errors = state.errors + 1
    return false
end

local function contains_any(text, patterns)
    local lower = tostring(text or ""):lower()
    for _, pattern in ipairs(patterns) do
        if lower:find(pattern, 1, true) then return true end
    end
    return false
end

local function object_text(obj)
    return table.concat({
        safe_class_name(obj) or "",
        safe_fname(obj) or "",
        safe_fullname(obj) or "",
    }, " ")
end

local function is_target_actor(actor)
    local text = object_text(actor)
    if contains_any(text, config.EXCLUDE_PATTERNS) then return false end
    return contains_any(text, config.TARGET_PATTERNS)
end

local function is_target_component(component)
    local text = object_text(component)
    if contains_any(text, config.EXCLUDE_PATTERNS) then return false end
    return contains_any(text, config.COMPONENT_PATTERNS)
end

local function set_props(obj, true_props, false_props)
    local changed = 0
    for _, prop in ipairs(true_props) do
        if safe_set_property(obj, prop, true) then changed = changed + 1 end
    end
    for _, prop in ipairs(false_props) do
        if safe_set_property(obj, prop, false) then changed = changed + 1 end
    end
    return changed
end

local function collect_components(actor)
    local out = {}
    local ok, comps = pcall(function() return actor:GetComponents() end)
    if ok and comps then
        local ok_for_each = pcall(function()
            comps:ForEach(function(_, component)
                if component and is_valid(component) then out[#out + 1] = component end
            end)
        end)
        if ok_for_each then return out end

        local ok_num, num = pcall(function() return comps:GetArrayNum() end)
        if ok_num and num then
            for i = 1, math.min(tonumber(num) or 0, config.MAX_COMPONENTS_PER_ACTOR) do
                local component = nil
                pcall(function() component = comps[i] end)
                if component and is_valid(component) then out[#out + 1] = component end
            end
        end
    end
    return out
end

local function apply_to_actor(actor)
    local changed = set_props(actor, actor_true_props, actor_false_props)
    local touched_components = 0
    local components = collect_components(actor)

    for _, component in ipairs(components) do
        if touched_components >= config.MAX_COMPONENTS_PER_ACTOR then break end
        if is_target_component(component) then
            local component_changed = set_props(component, component_true_props, component_false_props)
            if component_changed > 0 then
                touched_components = touched_components + 1
                state.components_touched = state.components_touched + 1
            end
        end
    end

    if changed > 0 or touched_components > 0 then
        state.actors_touched = state.actors_touched + 1
    end
end

local function apply_to_settings()
    for _, class_name in ipairs(config.SETTING_CLASSES) do
        local ok, objects = pcall(FindAllOf, class_name)
        if ok and objects then
            for _, obj in ipairs(objects) do
                if is_valid(obj) then
                    state.setting_objects = state.setting_objects + 1
                    set_props(obj, setting_true_props, {})
                    for prop, value in pairs(setting_numeric_props) do
                        safe_set_property(obj, prop, value)
                    end
                end
            end
        end
    end
end

local function apply_friendly_fire_pass(reason)
    state.passes = state.passes + 1
    local before_changes = state.properties_changed
    local before_touched = state.actors_touched
    local before_components = state.components_touched
    local actors_seen_this_pass = 0
    local actors_matched_this_pass = 0

    apply_to_settings()

    local ok, actors = pcall(FindAllOf, "Actor")
    if ok and actors then
        for _, actor in ipairs(actors) do
            if actors_seen_this_pass >= config.MAX_ACTORS_PER_PASS then break end
            if is_valid(actor) then
                actors_seen_this_pass = actors_seen_this_pass + 1
                state.actors_seen = state.actors_seen + 1
                if is_target_actor(actor) then
                    actors_matched_this_pass = actors_matched_this_pass + 1
                    state.actors_matched = state.actors_matched + 1
                    apply_to_actor(actor)
                end
            end
        end
    else
        state.errors = state.errors + 1
    end

    state.actors_seen_last_pass = actors_seen_this_pass
    state.actors_matched_last_pass = actors_matched_this_pass

    state.last_summary = string.format(
        "reason=%s pass=%d settings=%d actors_seen_total=%d actors_seen_this=%d actors_matched_total=%d actors_matched_this=%d actors_touched_total=%d actors_touched_this=%d components_touched_total=%d components_touched_this=%d properties_changed_total=%d properties_changed_this=%d errors=%d damage_events=%d",
        tostring(reason or "manual"),
        state.passes,
        state.setting_objects,
        state.actors_seen,
        state.actors_seen_last_pass,
        state.actors_matched,
        state.actors_matched_last_pass,
        state.actors_touched,
        state.actors_touched - before_touched,
        state.components_touched,
        state.components_touched - before_components,
        state.properties_changed,
        state.properties_changed - before_changes,
        state.errors,
        state.damage_events
    )

    print(LOG_PREFIX .. " pass-summary " .. state.last_summary)
end

local function describe_damage_arg(value)
    if value == nil then return "nil" end
    if type(value) == "string" or type(value) == "number" or type(value) == "boolean" then
        return tostring(value)
    end
    return safe_fullname(value) or safe_class_name(value) or tostring(value)
end

local function register_damage_hooks()
    if config.HOOK_DAMAGE_EVENTS ~= "true" and config.HOOK_DAMAGE_EVENTS ~= "1" then return end
    local hook_paths = {
        "/Script/Engine.Actor:ReceiveAnyDamage",
        "/Script/Engine.Actor:ReceivePointDamage",
        "/Script/Engine.Actor:ReceiveRadialDamage",
        "/Script/R5.R5NoASCDamageableComponent:PlayDamageCue",
    }

    for _, path in ipairs(hook_paths) do
        local ok, err = pcall(function()
            RegisterHook(path, nil, function(context, ...)
                state.damage_events = state.damage_events + 1
                local args = { ... }
                print(string.format(
                    "%s damage-event hook=%s target=%s arg1=%s arg2=%s",
                    LOG_PREFIX,
                    path,
                    describe_damage_arg(context),
                    describe_damage_arg(args[1]),
                    describe_damage_arg(args[2])
                ))
            end)
        end)
        if ok then
            log_info("registered damage hook " .. path)
        else
            state.errors = state.errors + 1
            log_info("could not register damage hook " .. path .. ": " .. tostring(err))
        end
    end
end

local function schedule_startup_passes()
    if config.APPLY_ON_STARTUP ~= "true" and config.APPLY_ON_STARTUP ~= "1" then return end
    for _, raw_delay in ipairs(config.APPLY_DELAYS) do
        local delay_ms = tonumber(raw_delay) or 0
        ExecuteWithDelay(delay_ms, function()
            ExecuteInGameThread(function()
                local ok, err = pcall(apply_friendly_fire_pass, "startup-" .. tostring(delay_ms))
                if not ok then
                    state.errors = state.errors + 1
                    log_info("startup pass failed: " .. tostring(err))
                end
            end)
        end)
    end
end

local function start_loop()
    if config.LOOP_ENABLED ~= "true" and config.LOOP_ENABLED ~= "1" then return end
    if type(LoopAsync) ~= "function" then
        log_info("LoopAsync unavailable; startup/manual passes remain active")
        return
    end

    LoopAsync(config.LOOP_INTERVAL_MS, function()
        ExecuteInGameThread(function()
            local ok, err = pcall(apply_friendly_fire_pass, "loop")
            if not ok then
                state.errors = state.errors + 1
                log_info("loop pass failed: " .. tostring(err))
            end
        end)
        return false
    end)
end

load_config()
register_damage_hooks()
schedule_startup_passes()
start_loop()

local apply_key = key_lookup[string.upper(config.APPLY_KEY or "F7")] or Key.F7
RegisterKeyBind(apply_key, function()
    ExecuteInGameThread(function()
        local ok, err = pcall(apply_friendly_fire_pass, "manual-key")
        if not ok then
            state.errors = state.errors + 1
            log_info("manual pass failed: " .. tostring(err))
        end
    end)
end)

log_info("loaded " .. MOD_VERSION .. " key=" .. tostring(config.APPLY_KEY) .. " loop=" .. tostring(config.LOOP_ENABLED))
