local MOD_NAME = "WR_FollowTheBall"
local MOD_VERSION = "v002-merged-magnet-cockpit-lab"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    LOG_LEVEL = "info",
    ENABLE_FILE_LOG = "true",
    SAFE_MODE = "true",
    SET_TARGET_KEY = "F8",
    ARM_KEY = "F9",
    REPORT_KEY = "F10",
    HUNT_KEY = "F11",
    KILL_KEY = "F7",
    TARGET_MODE = "actor",
    VISUAL_TARGET_CLASSES = "BP_NPC_GalenSkelton_C,BP_NPC_JohnDoe_C,BP_NPC_QuestStatic_JohnDoe_C,BP_Mob_Boar_C,BP_Mob_Boar_Mega_C,BP_Mob_BoarMale_C,BP_Mob_BoarFemale_C,BP_Mob_Boar_Male_C,BP_Mob_Boar_Female_C,BP_NPC_Base_C,BP_R5AICharacter_Base_C,Actor",
    VISUAL_TARGET_PATTERNS = "galenskelton,npc_galen,galen,johndoe,john_doe,john doe,bp_mob_boar,bp_mob_boar_mega,boarmale,boarfemale,boarmega,boar",
    VISUAL_TARGET_EXCLUDE_PATTERNS = "widget,ui,text,tooltip,inventory,slot,camera,controller,state,component,spawner,spawnpoint,nest,patrol,audio,sound,water,ship,boat,loot,drop,item,pickup,resource,foliage",
    VISUAL_TARGET_RADIUS = "9000",
    TARGET_REFRESH_MS = "750",
    MAX_TARGETS_PER_CLASS = "80",
    ENABLE_VISUAL_TARGET_FALLBACK = "false",
    REQUIRE_EXPLICIT_TARGET = "true",
    PULL_INTERVAL_MS = "250",
    PULL_RADIUS = "2500",
    ARRIVAL_RADIUS = "80",
    TARGET_Z_OFFSET = "35",
    PULL_STRENGTH_PER_SECOND = "3.5",
    MAX_STEP_PER_TICK = "320",
    MIN_STEP_PER_TICK = "18",
    TELEPORT_MOVES = "true",
    LOG_TICK_SUMMARY = "true",
    TICK_LOG_EVERY = "8",
    ENABLE_ACTOR_FALLBACK = "false",
    MAX_OBJECTS_PER_CLASS = "90",
    MAX_ACTORS_PER_TICK = "180",
    MAX_REPORT_LINES = "80",
    MAX_CLASSES_PER_HUNT = "20000",
    MAX_HUNT_RESULTS = "350",
    SCAN_CLASSES = "BP_DroppedItem_C,BP_DropItem_C,BP_ItemDrop_C,BP_ItemPickup_C,BP_Pickup_C,BP_LootPickup_C,BP_LootDrop_C,R5DroppedItemActor,R5ItemDropActor,R5PickupActor,R5LootActor,Actor",
    INCLUDE_PATTERNS = "goathorn,goat_horn,goat horn,sm_loot_t02_goathorn_01,da_did_resource_goathorn_t02,t_itemicon_loot_t02_goathorn_01,drop,dropped,pickup,pickupable,loot,item,bag,crate,resource,material,coin,piastre,guinea",
    EXCLUDE_PATTERNS = "widget,ui,text,tooltip,inventory,slot,player,character,pawn,ship,boat,npc,ai,mob,animal,camera,controller,state,component,spawner,quest,scenario,manager,audio,sound,water,wind",
    CLASS_HUNT_PATTERNS = "goathorn,goat_horn,goat horn,lootpickup,pickupresource,drop,dropped,pickup,pickupable,loot,item,bag,crate,resource,material,coin,piastre,guinea,collect,collectible",
    MAGNET_ENABLED = "true",
    MAGNET_APPLY_ON_STARTUP = "false",
    MAGNET_STARTUP_REPORT_IN_SAFE_MODE = "false",
    MAGNET_REAPPLY_AFTER_EXPLICIT_APPLY = "true",
    MAGNET_APPLY_DELAY_MS = "2500,8000,16000,30000",
    MAGNET_TEST_RADII = "400,600,800,1200,1600,2000",
    MAGNET_TEST_APPLY_ON_STEP = "true",
    MAGNET_TEST_REPORT_AFTER_STEP = "false",
    MAGNET_PATCH_RADIUS = "true",
    MAGNET_RADIUS = "800",
    MAGNET_PATCH_INTERACTION_DISTANCE = "false",
    MAGNET_INTERACTION_DISTANCE = "800",
    MAGNET_ABILITY_CLASSES = "GA_Loot_AutoPickup_C,R5Ability_Loot_AutoPickup",
    MAGNET_ABILITY_OBJECT_NAME_FILTER = "GA_Loot_AutoPickup,AutoPickup,R5Ability_Loot_AutoPickup",
    MAGNET_INCLUDE_CLASS_DEFAULT_OBJECTS = "true",
    MAGNET_MAX_CLASS_SCAN_OBJECTS = "6000",
    MAGNET_ENABLE_STATIC_ABILITY_LOOKUP = "false",
    MAGNET_ABILITY_STATIC_OBJECT_PATHS = "/Game/Gameplay/Character/Player/GameplayAbilities/Loot/GA_Loot_AutoPickup.Default__GA_Loot_AutoPickup_C,/Game/Gameplay/Character/Player/GameplayAbilities/Loot/GA_Loot_AutoPickup.GA_Loot_AutoPickup_C",
    MAGNET_INTERACTION_CLASSES = "R5InteractionTargetParams,R5InteractionTargetDataAsset,DataAsset",
    MAGNET_INTERACTION_OBJECT_NAME_FILTER = "DA_InteractionTarget_PickupResource,DA_InteractionTarget_WaterPickupResource",
    MAGNET_REGISTER_ABILITY_HOOKS = "true",
    MAGNET_REPORT_ON_ABILITY_HOOK = "false",
    MAGNET_ABILITY_HOOKS = "/Script/R5.R5Ability_Loot_AutoPickup:ActivateWhenInitialized,/Script/R5.R5Ability_Loot_AutoPickup:ActivateAbility",
    MAGNET_ABILITY_HOOK_RETRY_DELAY_MS = "10000,30000,60000",
    MAGNET_SAMPLE_LIMIT = "16",
    ENABLE_CONSOLE_INTERFACE = "true",
    CONSOLE_COMMAND = "ball",
    CONSOLE_DEFAULT_SESSION = "default",
    ENABLE_DASHBOARD_COMMAND_BRIDGE = "true",
    DASHBOARD_COMMAND_FILE = "dashboard-command.txt",
    DASHBOARD_ACK_FILE = "dashboard-command-ack.txt",
    DASHBOARD_COMMAND_POLL_MS = "1000",
    DASHBOARD_COMMAND_MAX_BYTES = "4096",
}

local key_lookup = {
    F1 = Key.F1, F2 = Key.F2, F3 = Key.F3, F4 = Key.F4,
    F5 = Key.F5, F6 = Key.F6, F7 = Key.F7, F8 = Key.F8,
    F9 = Key.F9, F10 = Key.F10, F11 = Key.F11,
}

local state = {
    loaded_at = os.date("%Y-%m-%d %H:%M:%S"),
    armed = false,
    target_set = false,
    target = nil,
    target_source = "none",
    ticks = 0,
    reports = 0,
    hunts = 0,
    visual_target_reports = 0,
    candidates_seen = 0,
    candidates_moved = 0,
    visual_targets_seen = 0,
    last_tick_seen = 0,
    last_tick_moved = 0,
    last_visual_target_name = "",
    last_visual_target_class = "",
    last_visual_target_distance = -1,
    last_target_refresh_ms = 0,
    cached_actor_target = nil,
    target_actor = nil,
    move_errors = 0,
    scan_errors = 0,
    last_error = "",
    loop_active = false,
    loop_async_started = false,
    console_status = "not-registered",
    console_sequence = 0,
    session_label = "default",
    last_command_id = "",
    last_command = "",
    last_mark = "",
    last_action = "loaded",
    last_result = "ready",
    dashboard_bridge_status = "not-started",
    dashboard_command_file = "",
    dashboard_ack_file = "",
    last_dashboard_command_id = "",
    last_dashboard_command = "",
    last_dashboard_result = "",
    last_dashboard_poll_time = "",
}

local log_file_handle = nil
local dashboard_bridge_busy = false

local function safe_call(fn, ...)
    return pcall(fn, ...)
end

local function trim(value)
    return tostring(value or ""):match("^%s*(.-)%s*$") or ""
end

local function script_dir()
    local source = debug.getinfo(1, "S").source or ""
    local path = source:gsub("^@", "")
    return path:match("^(.*[\\/])") or ""
end

local function split_csv(value, lower)
    local result = {}
    for part in tostring(value or ""):gmatch("[^,]+") do
        local item = trim(part)
        if lower then item = item:lower() end
        if item ~= "" then result[#result + 1] = item end
    end
    return result
end

local function to_number(key, fallback)
    local number = tonumber(config[key])
    if number == nil then return fallback end
    return number
end

local function to_int(key, fallback)
    return math.floor(to_number(key, fallback))
end

local function now_ms()
    return math.floor((os.clock() or 0) * 1000)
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

local function cap_config_int(key, maximum)
    local current = to_int(key, maximum)
    config[key] = tostring(math.min(current, maximum))
end

local function apply_safe_mode_defaults()
    if not config_bool("SAFE_MODE", true) then return false end
    config.REQUIRE_EXPLICIT_TARGET = "true"
    config.ENABLE_ACTOR_FALLBACK = "false"
    config.ENABLE_VISUAL_TARGET_FALLBACK = "false"
    cap_config_int("MAX_OBJECTS_PER_CLASS", 70)
    cap_config_int("MAX_ACTORS_PER_TICK", 140)
    cap_config_int("MAX_TARGETS_PER_CLASS", 60)
    cap_config_int("MAX_REPORT_LINES", 60)
    cap_config_int("MAX_CLASSES_PER_HUNT", 12000)
    cap_config_int("MAX_HUNT_RESULTS", 250)
    cap_config_int("MAGNET_MAX_CLASS_SCAN_OBJECTS", 4500)
    return true
end

local function open_log_file()
    if not config_bool("ENABLE_FILE_LOG", true) then return end
    local path = script_dir() .. MOD_NAME .. ".log"
    local handle = io.open(path, "a")
    if handle then
        log_file_handle = handle
        handle:write(string.format("\n--- %s %s session %s ---\n", MOD_NAME, MOD_VERSION, os.date("%Y-%m-%d %H:%M:%S")))
        handle:flush()
    end
end

local function log_info(message)
    if config.LOG_LEVEL == "quiet" then return end
    local line = LOG_PREFIX .. " " .. tostring(message)
    print(line)
    if log_file_handle then
        log_file_handle:write(string.format("[%s] %s\n", os.date("%H:%M:%S"), tostring(message)))
        log_file_handle:flush()
    end
end

local function safe_name(obj)
    if obj == nil then return "<nil>" end
    local ok, value = safe_call(function()
        if obj.GetFName then return obj:GetFName():ToString() end
        if obj.GetName then return tostring(obj:GetName()) end
        return tostring(obj)
    end)
    if ok and value then return tostring(value) end
    return "<name-error>"
end

local function safe_full_name(obj)
    if obj == nil then return "<nil>" end
    local ok, value = safe_call(function()
        if obj.GetFullName then return tostring(obj:GetFullName()) end
        return tostring(obj)
    end)
    if ok and value then return tostring(value) end
    return safe_name(obj)
end

local function safe_class_name(obj)
    if obj == nil then return "<nil>" end
    local ok, value = safe_call(function()
        if obj.GetClass then return safe_name(obj:GetClass()) end
        return "<unknown-class>"
    end)
    if ok and value then return tostring(value) end
    return "<class-error>"
end

local function contains_any(text, patterns)
    local lowered = tostring(text or ""):lower()
    for _, pattern in ipairs(patterns) do
        if pattern ~= "" and lowered:find(pattern, 1, true) then return true end
    end
    return false
end

local function object_text(obj)
    return table.concat({ safe_class_name(obj), safe_name(obj), safe_full_name(obj) }, " ")
end

local function try_get(obj, field)
    local ok, value = safe_call(function() return obj[field] end)
    if ok then return value end
    return nil
end

local function try_call_method(obj, method_name)
    local ok, value, y, z = safe_call(function()
        local method = obj[method_name]
        if method then return method(obj) end
        return nil
    end)
    if ok then return value, y, z end
    return nil
end

local function vector_component(vector, key)
    if vector == nil then return nil end
    local ok, value = safe_call(function() return vector[key] end)
    if ok and type(value) == "number" then return value end
    ok, value = safe_call(function() return vector[string.lower(key)] end)
    if ok and type(value) == "number" then return value end
    return nil
end

local function vector_to_location(value, y, z)
    if type(value) == "number" and type(y) == "number" and type(z) == "number" then
        return { raw = { X = value, Y = y, Z = z }, x = value, y = y, z = z }
    end
    if value == nil then return nil end
    local x = vector_component(value, "X")
    local vy = vector_component(value, "Y")
    local vz = vector_component(value, "Z")
    if type(x) == "number" and type(vy) == "number" and type(vz) == "number" then
        return { raw = value, x = x, y = vy, z = vz }
    end
    return nil
end

local function get_actor_location(actor)
    if actor == nil then return nil end
    for _, method_name in ipairs({ "K2_GetActorLocation", "GetActorLocation" }) do
        local value, y, z = try_call_method(actor, method_name)
        local location = vector_to_location(value, y, z)
        if location then return location end
    end
    local loc = try_get(actor, "RootComponent")
    if loc then
        for _, field_name in ipairs({ "RelativeLocation", "ComponentToWorld" }) do
            local value = try_get(loc, field_name)
            local location = vector_to_location(value)
            if location then return location end
        end
    end
    return nil
end

local function make_vector_like(template, x, y, z)
    if template ~= nil then
        local ok, value = safe_call(function()
            template.X = x
            template.Y = y
            template.Z = z
            return template
        end)
        if ok then return value end
    end
    return { X = x, Y = y, Z = z }
end

local function move_actor_to(actor, current, next_location)
    local teleport = config_bool("TELEPORT_MOVES", true)
    local target_vector = make_vector_like(current.raw, next_location.x, next_location.y, next_location.z)

    local attempts = {
        function()
            if actor.K2_SetActorLocation then actor:K2_SetActorLocation(target_vector, false, {}, teleport); return true end
            return false
        end,
        function()
            if actor.K2_SetActorLocation then actor:K2_SetActorLocation(target_vector, false, nil, teleport); return true end
            return false
        end,
        function()
            if actor.SetActorLocation then actor:SetActorLocation(target_vector, false, {}, teleport); return true end
            return false
        end,
        function()
            if actor.SetActorLocation then actor:SetActorLocation(target_vector); return true end
            return false
        end,
    }

    for _, attempt in ipairs(attempts) do
        local ok, moved = safe_call(attempt)
        if ok and moved then return true end
    end

    local delta = {
        x = next_location.x - current.x,
        y = next_location.y - current.y,
        z = next_location.z - current.z,
    }
    local delta_vector = make_vector_like(current.raw, delta.x, delta.y, delta.z)
    local ok_offset, offset_moved = safe_call(function()
        if actor.K2_AddActorWorldOffset then actor:K2_AddActorWorldOffset(delta_vector, false, {}, teleport); return true end
        return false
    end)
    if ok_offset and offset_moved then return true end

    state.move_errors = state.move_errors + 1
    state.last_error = "move-method-failed"
    return false
end

local function distance(a, b)
    local dx = b.x - a.x
    local dy = b.y - a.y
    local dz = b.z - a.z
    return math.sqrt((dx * dx) + (dy * dy) + (dz * dz))
end

local function active_scan_classes()
    local out = {}
    for _, class_name in ipairs(split_csv(config.SCAN_CLASSES, false)) do
        if class_name ~= "Actor" or config_bool("ENABLE_ACTOR_FALLBACK", false) then
            out[#out + 1] = class_name
        end
    end
    return out
end

local function active_visual_target_classes()
    local out = {}
    for _, class_name in ipairs(split_csv(config.VISUAL_TARGET_CLASSES, false)) do
        if class_name ~= "Actor" or config_bool("ENABLE_VISUAL_TARGET_FALLBACK", false) then
            out[#out + 1] = class_name
        end
    end
    return out
end

local function is_candidate(obj, include_patterns, exclude_patterns)
    local text = object_text(obj)
    if contains_any(text, exclude_patterns) then return false end
    return contains_any(text, include_patterns)
end

local function is_visual_target(obj, include_patterns, exclude_patterns)
    local text = object_text(obj)
    if contains_any(text, exclude_patterns) then return false end
    return contains_any(text, include_patterns)
end

local function find_player_pawn()
    local ok_pc, pc = safe_call(FindFirstOf, "PlayerController")
    if ok_pc and pc then
        for _, method_name in ipairs({ "GetPawn", "K2_GetPawn" }) do
            local pawn = try_call_method(pc, method_name)
            if pawn then return pawn end
        end
        for _, field_name in ipairs({ "Pawn", "AcknowledgedPawn", "Character" }) do
            local pawn = try_get(pc, field_name)
            if pawn then return pawn end
        end
    end
    for _, class_name in ipairs({ "BP_PlayerCharacter_C", "BP_PlayerPirate_C", "R5PlayerCharacter", "Character" }) do
        local ok, pawn = safe_call(FindFirstOf, class_name)
        if ok and pawn then return pawn end
    end
    return nil
end

local function find_player_location()
    local pawn = find_player_pawn()
    if not pawn then return nil end
    local location = get_actor_location(pawn)
    if location then
        location.source = safe_full_name(pawn)
        return location
    end
    return nil
end

local function target_with_offset(target)
    if not target then return nil end
    return {
        x = target.x,
        y = target.y,
        z = target.z + to_number("TARGET_Z_OFFSET", 35),
        source = target.source or state.target_source,
    }
end

local function find_visual_target_location(reason, force_refresh, log_matches, commit_target)
    local refresh_ms = math.max(to_int("TARGET_REFRESH_MS", 750), 0)
    local now = now_ms()
    if not force_refresh and state.cached_actor_target and refresh_ms > 0 and (now - state.last_target_refresh_ms) < refresh_ms then
        return state.cached_actor_target
    end

    state.last_target_refresh_ms = now
    local include_patterns = split_csv(config.VISUAL_TARGET_PATTERNS, true)
    local exclude_patterns = split_csv(config.VISUAL_TARGET_EXCLUDE_PATTERNS, true)
    local player = find_player_location()
    local radius = to_number("VISUAL_TARGET_RADIUS", 9000)
    local max_objects = to_int("MAX_TARGETS_PER_CLASS", 80)
    local max_lines = to_int("MAX_REPORT_LINES", 80)
    local scanned = 0
    local matched = 0
    local reported = 0
    local best = nil
    local previous = state.last_visual_target_name

    for _, class_name in ipairs(active_visual_target_classes()) do
        local ok, objects = safe_call(FindAllOf, class_name)
        if ok and objects then
            local class_scanned = 0
            for _, obj in pairs(objects) do
                class_scanned = class_scanned + 1
                scanned = scanned + 1
                if class_scanned > max_objects then break end
                if is_visual_target(obj, include_patterns, exclude_patterns) then
                    local loc = get_actor_location(obj)
                    if loc then
                        local dist = player and distance(player, loc) or 0
                        if not player or radius <= 0 or dist <= radius then
                            matched = matched + 1
                            local source = safe_full_name(obj)
                            local class_text = safe_class_name(obj)
                            if log_matches and reported < max_lines then
                                reported = reported + 1
                                log_info(string.format("visual-target class=%s distance=%.1f location=%s name=%s", class_text, dist, string.format("%.1f,%.1f,%.1f", loc.x, loc.y, loc.z), source))
                            end
                            if not best or dist < best.distance then
                                best = { actor = obj, x = loc.x, y = loc.y, z = loc.z, source = source, class = class_text, distance = dist }
                            end
                        end
                    end
                end
            end
        elseif log_matches then
            log_info("visual-target class-unavailable class=" .. tostring(class_name))
        end
    end

    if best then
        state.visual_targets_seen = state.visual_targets_seen + matched
        state.last_visual_target_name = best.source
        state.last_visual_target_class = best.class
        state.last_visual_target_distance = best.distance
        if commit_target then
            state.cached_actor_target = best
            state.target_actor = best.actor
            state.target = best
            state.target_set = true
            state.target_source = "visual-actor"
        end
        if log_matches or previous ~= best.source then
            log_info(string.format("visual-target-selected reason=%s selected=%s class=%s distance=%.1f target=%.1f,%.1f,%.1f name=%s", tostring(reason or "scan"), tostring(commit_target == true), best.class, best.distance, best.x, best.y, best.z, best.source))
        end
    else
        if commit_target then
            state.cached_actor_target = nil
            state.target_actor = nil
            state.target_set = false
        end
        if log_matches then
            log_info(string.format("visual-target-selected reason=%s result=none scanned=%d matched=%d", tostring(reason or "scan"), scanned, matched))
        end
    end

    if log_matches then
        log_info(string.format("visual-target-report scanned=%d matched=%d reported=%d", scanned, matched, reported))
    end

    return best
end

local function refresh_committed_actor_target()
    if not state.target_set then return nil end
    local target = state.cached_actor_target or state.target
    if not target then return nil end
    local actor = state.target_actor or target.actor
    if actor then
        local loc = get_actor_location(actor)
        if loc then
            target.x = loc.x
            target.y = loc.y
            target.z = loc.z
            state.cached_actor_target = target
            state.target = target
        end
    end
    return target
end

local function current_target()
    local mode = tostring(config.TARGET_MODE or "marker"):lower()
    if mode == "player" then
        return target_with_offset(find_player_location())
    end
    if mode == "actor" then
        return target_with_offset(refresh_committed_actor_target())
    end
    if state.target_set and state.target then return target_with_offset(state.target) end
    return nil
end

local function set_target_from_player(reason)
    local location = find_player_location()
    if not location then
        log_info("target-set-failed reason=no-player-location")
        state.last_result = "target-failed"
        return false
    end
    state.target = { x = location.x, y = location.y, z = location.z, source = location.source or "player" }
    state.target_set = true
    state.cached_actor_target = nil
    state.target_actor = nil
    state.target_source = reason or "player-marker"
    state.last_action = "target"
    state.last_result = "target-set"
    log_info(string.format("target-set mode=marker x=%.1f y=%.1f z=%.1f source=%s", state.target.x, state.target.y, state.target.z, tostring(location.source or "player")))
    return true
end

local function set_target_from_visual_actor(reason)
    local target = find_visual_target_location(reason or "manual", true, true, true)
    state.last_action = "target"
    if not target then
        state.last_result = "target-failed"
        log_info("target-set-failed mode=actor reason=no-visual-target")
        return false
    end
    state.last_result = "target-set"
    log_info(string.format("target-set mode=actor x=%.1f y=%.1f z=%.1f class=%s source=%s", target.x, target.y, target.z, tostring(target.class or "unknown"), tostring(target.source or "visual-actor")))
    return true
end

local function set_target(reason)
    if tostring(config.TARGET_MODE or "marker"):lower() == "actor" then
        return set_target_from_visual_actor(reason)
    end
    return set_target_from_player(reason)
end

local function report_visual_targets(reason)
    state.visual_target_reports = state.visual_target_reports + 1
    state.last_action = "target-report"
    state.last_result = "running"
    log_info(string.format("visual-target-report begin run=%d reason=%s actor_fallback=%s", state.visual_target_reports, tostring(reason or "manual"), tostring(config_bool("ENABLE_VISUAL_TARGET_FALLBACK", false))))
    local target = find_visual_target_location(reason or "report", true, true, false)
    log_info("visual-target-report note=report-only run-ball-target-or-press-F8-to-select")
    state.last_result = target and "target-reported" or "target-missing"
end

local function report_candidates(reason)
    state.reports = state.reports + 1
    state.last_action = "report"
    state.last_result = "running"
    local include_patterns = split_csv(config.INCLUDE_PATTERNS, true)
    local exclude_patterns = split_csv(config.EXCLUDE_PATTERNS, true)
    local max_objects = to_int("MAX_OBJECTS_PER_CLASS", 90)
    local max_lines = to_int("MAX_REPORT_LINES", 80)
    local report_lines = 0
    local scanned = 0
    local matched = 0
    local target = current_target()

    log_info(string.format("candidate-report begin run=%d reason=%s actor_fallback=%s", state.reports, tostring(reason or "manual"), tostring(config_bool("ENABLE_ACTOR_FALLBACK", false))))
    for _, class_name in ipairs(active_scan_classes()) do
        if report_lines >= max_lines then break end
        local ok, objects = safe_call(FindAllOf, class_name)
        if ok and objects then
            local class_scanned = 0
            for _, obj in pairs(objects) do
                class_scanned = class_scanned + 1
                scanned = scanned + 1
                if class_scanned > max_objects or report_lines >= max_lines then break end
                if is_candidate(obj, include_patterns, exclude_patterns) then
                    matched = matched + 1
                    report_lines = report_lines + 1
                    local loc = get_actor_location(obj)
                    local dist = target and loc and distance(loc, target) or -1
                    log_info(string.format("candidate class=%s distance=%.1f location=%s name=%s", safe_class_name(obj), dist, loc and string.format("%.1f,%.1f,%.1f", loc.x, loc.y, loc.z) or "unknown", safe_full_name(obj)))
                end
            end
        else
            state.scan_errors = state.scan_errors + 1
            log_info("candidate-report class-unavailable class=" .. tostring(class_name))
        end
    end
    log_info(string.format("candidate-report end run=%d scanned=%d matched=%d reported=%d", state.reports, scanned, matched, report_lines))
    state.last_result = "reported"
end

local function attraction_tick(reason)
    if not state.armed then return end
    state.ticks = state.ticks + 1
    state.last_action = "pull"
    state.last_result = "running"

    local target = current_target()
    if not target then
        state.last_result = "missing-target"
        log_info("pull-tick skipped reason=missing-target")
        return
    end

    local include_patterns = split_csv(config.INCLUDE_PATTERNS, true)
    local exclude_patterns = split_csv(config.EXCLUDE_PATTERNS, true)
    local radius = to_number("PULL_RADIUS", 2500)
    local arrival = to_number("ARRIVAL_RADIUS", 80)
    local interval_seconds = math.max(to_number("PULL_INTERVAL_MS", 250), 50) / 1000
    local strength = to_number("PULL_STRENGTH_PER_SECOND", 3.5)
    local max_step = to_number("MAX_STEP_PER_TICK", 320)
    local min_step = to_number("MIN_STEP_PER_TICK", 18)
    local max_objects = to_int("MAX_OBJECTS_PER_CLASS", 90)
    local max_tick = to_int("MAX_ACTORS_PER_TICK", 180)
    local scanned = 0
    local matched = 0
    local moved = 0

    for _, class_name in ipairs(active_scan_classes()) do
        if scanned >= max_tick then break end
        local ok, objects = safe_call(FindAllOf, class_name)
        if ok and objects then
            local class_scanned = 0
            for _, obj in pairs(objects) do
                class_scanned = class_scanned + 1
                scanned = scanned + 1
                if class_scanned > max_objects or scanned > max_tick then break end
                if is_candidate(obj, include_patterns, exclude_patterns) then
                    matched = matched + 1
                    local loc = get_actor_location(obj)
                    if loc then
                        local dist = distance(loc, target)
                        if dist <= radius and dist > arrival then
                            local natural_step = dist * strength * interval_seconds
                            local step = math.min(max_step, math.max(min_step, natural_step))
                            if step > dist then step = dist end
                            local ratio = step / dist
                            local next_location = {
                                x = loc.x + ((target.x - loc.x) * ratio),
                                y = loc.y + ((target.y - loc.y) * ratio),
                                z = loc.z + ((target.z - loc.z) * ratio),
                            }
                            if move_actor_to(obj, loc, next_location) then
                                moved = moved + 1
                                state.candidates_moved = state.candidates_moved + 1
                            end
                        end
                    end
                end
            end
        else
            state.scan_errors = state.scan_errors + 1
        end
    end

    state.candidates_seen = state.candidates_seen + matched
    state.last_tick_seen = matched
    state.last_tick_moved = moved
    state.last_result = "pulled"

    if config_bool("LOG_TICK_SUMMARY", true) then
        local every = math.max(to_int("TICK_LOG_EVERY", 8), 1)
        if moved > 0 or state.ticks % every == 0 then
            log_info(string.format(
                "pull-tick tick=%d reason=%s scanned=%d matched=%d moved=%d target=%.1f,%.1f,%.1f errors=%d",
                state.ticks,
                tostring(reason or "loop"),
                scanned,
                matched,
                moved,
                target.x,
                target.y,
                target.z,
                state.move_errors + state.scan_errors
            ))
        end
    end
end

local function schedule_pull_loop(delay_ms)
    if not state.armed then
        state.loop_active = false
        return
    end

    local interval = delay_ms or to_int("PULL_INTERVAL_MS", 250)
    state.loop_active = true

    if type(ExecuteWithDelay) == "function" then
        ExecuteWithDelay(interval, function()
            if not state.armed then
                state.loop_active = false
                return
            end
            local function run()
                local ok, err = pcall(function() attraction_tick("loop") end)
                if not ok then
                    state.last_error = tostring(err)
                    log_info("pull-tick failed error=" .. tostring(err))
                end
                schedule_pull_loop(to_int("PULL_INTERVAL_MS", 250))
            end
            if type(ExecuteInGameThread) == "function" then ExecuteInGameThread(run) else run() end
        end)
        return
    end

    if type(LoopAsync) == "function" and not state.loop_async_started then
        state.loop_async_started = true
        LoopAsync(to_int("PULL_INTERVAL_MS", 250), function()
            if state.armed then
                if type(ExecuteInGameThread) == "function" then
                    ExecuteInGameThread(function() pcall(function() attraction_tick("loopasync") end) end)
                else
                    pcall(function() attraction_tick("loopasync") end)
                end
            end
            return false
        end)
        return
    end

    state.loop_active = false
    state.last_result = "loop-unavailable"
    log_info("pull-loop unavailable reason=no-ExecuteWithDelay-or-LoopAsync")
end

local function arm_attraction()
    if state.armed then return end
    local mode = tostring(config.TARGET_MODE or "marker"):lower()
    if mode ~= "player" and config_bool("REQUIRE_EXPLICIT_TARGET", true) and not state.target_set then
        state.last_action = "arm"
        state.last_result = "target-failed"
        log_info("ARMED blocked reason=target-not-chosen mode=" .. tostring(mode))
        return
    end
    if mode == "actor" and not current_target() then
        state.last_action = "arm"
        state.last_result = "target-failed"
        log_info("ARMED blocked reason=no-selected-visual-target mode=actor")
        return
    end
    if mode ~= "player" and mode ~= "actor" and not state.target_set then
        if not set_target_from_player("auto-arm-marker") then return end
    end
    state.armed = true
    state.last_action = "arm"
    state.last_result = "armed"
    local target = current_target()
    log_info(string.format("ARMED mode=%s target=%s radius=%s interval_ms=%s actor_fallback=%s",
        tostring(config.TARGET_MODE),
        target and string.format("%.1f,%.1f,%.1f", target.x, target.y, target.z) or "none",
        tostring(config.PULL_RADIUS),
        tostring(config.PULL_INTERVAL_MS),
        tostring(config_bool("ENABLE_ACTOR_FALLBACK", false))
    ))
    schedule_pull_loop(0)
end

local function disarm_attraction(reason)
    if not state.armed then return end
    state.armed = false
    state.loop_active = false
    state.last_action = "disarm"
    state.last_result = "disarmed"
    log_info(string.format("DISARMED reason=%s ticks=%d last_seen=%d last_moved=%d total_moved=%d errors=%d",
        tostring(reason or "manual"),
        state.ticks,
        state.last_tick_seen,
        state.last_tick_moved,
        state.candidates_moved,
        state.move_errors + state.scan_errors
    ))
end

local function class_hunt()
    state.hunts = state.hunts + 1
    state.last_action = "hunt"
    state.last_result = "running"
    local patterns = split_csv(config.CLASS_HUNT_PATTERNS, true)
    local max_classes = to_int("MAX_CLASSES_PER_HUNT", 20000)
    local max_results = to_int("MAX_HUNT_RESULTS", 350)
    local results = 0

    log_info(string.format("class-hunt begin run=%d", state.hunts))
    local ok, classes = safe_call(FindObjects, max_classes, "Class", nil, nil, nil, false)
    if not ok or classes == nil then ok, classes = safe_call(FindAllOf, "Class") end
    if not ok or classes == nil then
        log_info("class-hunt unavailable")
        state.last_result = "hunt-unavailable"
        return
    end

    for _, klass in pairs(classes) do
        if results >= max_results then break end
        local class_name = safe_full_name(klass)
        if contains_any(class_name, patterns) then
            results = results + 1
            log_info(string.format("class-candidate class=%s", class_name))
        end
        local ok_funcs = safe_call(function()
            if klass.ForEachFunction then
                klass:ForEachFunction(function(func)
                    if results >= max_results then return end
                    local func_name = safe_name(func)
                    if contains_any(class_name .. " " .. func_name, patterns) then
                        results = results + 1
                        log_info(string.format("class-func class=%s function=%s full=%s", class_name, func_name, safe_full_name(func)))
                    end
                end)
            end
        end)
        if not ok_funcs and contains_any(class_name, patterns) then
            log_info("class-functions-unreadable class=" .. class_name)
        end
    end

    log_info(string.format("class-hunt end run=%d results=%d", state.hunts, results))
    state.last_result = "hunted"
end

local function vector_text(location)
    if not location then return "none" end
    return string.format("%.1f,%.1f,%.1f", location.x, location.y, location.z)
end

local magnet_state

local function status_lines()
    local target = current_target()
    return {
        "mod=" .. MOD_NAME .. " version=" .. MOD_VERSION,
        "session=" .. tostring(state.session_label) .. " loaded_at=" .. tostring(state.loaded_at),
        "armed=" .. tostring(state.armed) .. " target_mode=" .. tostring(config.TARGET_MODE) .. " target_chosen=" .. tostring(state.target_set) .. " target=" .. vector_text(target),
        "magnet_radius=" .. tostring(config.MAGNET_RADIUS) .. " magnet_disabled=" .. tostring(magnet_state and magnet_state.disabled) .. " magnet_readable=" .. tostring(magnet_state and magnet_state.magnet_readable) .. " magnet_changed=" .. tostring(magnet_state and magnet_state.magnet_changed),
        "visual_target_class=" .. tostring(state.last_visual_target_class) .. " distance=" .. tostring(state.last_visual_target_distance) .. " name=" .. tostring(state.last_visual_target_name),
        "ticks=" .. tostring(state.ticks) .. " last_seen=" .. tostring(state.last_tick_seen) .. " last_moved=" .. tostring(state.last_tick_moved) .. " total_moved=" .. tostring(state.candidates_moved),
        "scan_classes=" .. tostring(config.SCAN_CLASSES),
        "target_classes=" .. tostring(config.VISUAL_TARGET_CLASSES),
        "actor_fallback=" .. tostring(config_bool("ENABLE_ACTOR_FALLBACK", false)) .. " radius=" .. tostring(config.PULL_RADIUS) .. " interval_ms=" .. tostring(config.PULL_INTERVAL_MS),
        "console=" .. tostring(state.console_status) .. " dashboard_bridge=" .. tostring(state.dashboard_bridge_status),
        "last_action=" .. tostring(state.last_action) .. " last_result=" .. tostring(state.last_result) .. " last_error=" .. tostring(state.last_error),
    }
end

local function cockpit_lines()
    return {
        "cockpit target first: run ball targets to list matches, then press F8 or run ball target to choose one before arming",
        "cockpit arm: press F9 or run ball arm; press F7 or ball disarm as the kill switch",
        "cockpit magnet: run ball magnet-report, then desktop-confirm ball magnet-apply or ball magnet-next to test pickup radius",
        "cockpit proof: run ball targets, choose with F8 or ball target, drop goat horn, report, arm briefly, then handoff",
    }
end

local function goal_lines()
    return {
        "goal=one fun loot-attraction lab: pull player-dropped goat horn loot toward visual targets and test the native pickup magnet radius",
        "safe-default=startup mutation off, explicit target required before arming, bounded pull radius, bounded object scans, actor fallbacks off",
        "magnet-default=MagnetRadius report/apply ladder is explicit and Workbench-routed; no startup writes",
        "next-if-no-candidates=run ball hunt and ball targets, then add the proven dropped-item or target class to config",
    }
end

local function route_lines()
    return {
        "route 1 load world and confirm v002-merged-magnet-cockpit-lab loaded",
        "route 2 run ball cockpit, ball magnet-status, and ball magnet-report after world load",
        "route 3 run ball magnet-tests, then desktop-confirm ball magnet-apply or ball magnet-next and mark visible pickup attempts",
        "route 4 stand near Galen or a boar, run ball targets, then press F8 or run ball target to choose the visual target",
        "route 5 drop one goat horn near the player and press F10 or ball report to confirm candidate names and distances",
        "route 6 press F9 or ball arm and watch whether the goat horn moves toward the chosen target",
        "route 7 press F7 or ball disarm, run ball magnet-disable if a magnet write was applied, then ball handoff and copy the log",
    }
end

local function console_token(value)
    local text = tostring(value or "")
    text = text:gsub("[%c\r\n\t ]", "_")
    if text == "" then return "none" end
    return text
end

local function next_console_command_id()
    state.console_sequence = state.console_sequence + 1
    return string.format("ball-%04d", state.console_sequence)
end

local function console_param(params, index)
    if params and params[index] ~= nil then return tostring(params[index]) end
    return ""
end

local function console_join_params(params, first_index)
    local parts = {}
    for i = first_index, #(params or {}) do
        if params[i] ~= nil then parts[#parts + 1] = tostring(params[i]) end
    end
    return trim(table.concat(parts, " "))
end

local function console_log(output_device, line)
    if output_device and output_device.Log then output_device:Log(tostring(line)) end
end

local function console_event(event, fields)
    local parts = { "console-event event=" .. console_token(event), "command_id=" .. console_token(state.last_command_id) }
    for key, value in pairs(fields or {}) do parts[#parts + 1] = tostring(key) .. "=" .. console_token(value) end
    log_info(table.concat(parts, " "))
end

local function console_help(output_device)
    local lines = {
        "FollowTheBall commands:",
        "ball ping | cockpit | goals | route | status | config | safe",
        "ball target | targets | arm | disarm | report | pull | hunt | handoff",
        "ball magnet-status | magnet-report | magnet-tests | magnet-apply | magnet-next | magnet-disable",
        "ball mode actor | ball mode marker | ball mode player | ball session <label> | ball mark <label>",
    }
    for _, line in ipairs(lines) do console_log(output_device, line) end
    console_event("help", { result = "printed" })
end

local function console_status(output_device)
    for _, line in ipairs(status_lines()) do
        console_log(output_device, line)
        log_info("console-status " .. line)
    end
    console_event("status", { result = "printed" })
end

local function console_lines(output_device, label, lines)
    for _, line in ipairs(lines) do
        console_log(output_device, line)
        log_info("console-" .. label .. " " .. line)
    end
    console_event(label, { result = "printed" })
end

local function console_config(output_device)
    local lines = {
        "target_mode=" .. tostring(config.TARGET_MODE) .. " safe_mode=" .. tostring(config.SAFE_MODE) .. " set_target_key=" .. tostring(config.SET_TARGET_KEY) .. " arm_key=" .. tostring(config.ARM_KEY),
        "report_key=" .. tostring(config.REPORT_KEY) .. " hunt_key=" .. tostring(config.HUNT_KEY) .. " kill_key=" .. tostring(config.KILL_KEY),
        "radius=" .. tostring(config.PULL_RADIUS) .. " arrival=" .. tostring(config.ARRIVAL_RADIUS) .. " interval_ms=" .. tostring(config.PULL_INTERVAL_MS),
        "strength_per_second=" .. tostring(config.PULL_STRENGTH_PER_SECOND) .. " max_step=" .. tostring(config.MAX_STEP_PER_TICK) .. " min_step=" .. tostring(config.MIN_STEP_PER_TICK),
        "actor_fallback=" .. tostring(config.ENABLE_ACTOR_FALLBACK) .. " max_objects_per_class=" .. tostring(config.MAX_OBJECTS_PER_CLASS) .. " max_actors_per_tick=" .. tostring(config.MAX_ACTORS_PER_TICK),
        "visual_target_radius=" .. tostring(config.VISUAL_TARGET_RADIUS) .. " visual_target_fallback=" .. tostring(config.ENABLE_VISUAL_TARGET_FALLBACK) .. " target_refresh_ms=" .. tostring(config.TARGET_REFRESH_MS) .. " require_explicit_target=" .. tostring(config.REQUIRE_EXPLICIT_TARGET),
        "visual_target_classes=" .. tostring(config.VISUAL_TARGET_CLASSES),
        "scan_classes=" .. tostring(config.SCAN_CLASSES),
        "magnet_enabled=" .. tostring(config.MAGNET_ENABLED) .. " magnet_radius=" .. tostring(config.MAGNET_RADIUS) .. " magnet_test_radii=" .. tostring(config.MAGNET_TEST_RADII),
        "magnet_startup_apply=" .. tostring(config.MAGNET_APPLY_ON_STARTUP) .. " magnet_startup_report_safe=" .. tostring(config.MAGNET_STARTUP_REPORT_IN_SAFE_MODE),
    }
    console_lines(output_device, "config", lines)
end

local function console_safe(output_device)
    local lines = {
        "startup_mutation=false startup_loop=false save_mutation=false inventory_mutation=false",
        "movement_mutation=only while armed; explicit target required first; bounded radius and object caps",
        "magnet_mutation=only after explicit ball magnet-apply/next/test/set; no startup writes; no save or inventory edits",
        "kill_switch=F7 or ball disarm; actor_fallback defaults off until class names are proven",
    }
    console_lines(output_device, "safe", lines)
end

local function console_handoff(output_device)
    console_log(output_device, "Workbench handoff markers emitted. Use Logs > Copy + Prepare Analysis.")
    for _, line in ipairs(status_lines()) do log_info("console-status " .. line) end
    for _, line in ipairs(cockpit_lines()) do log_info("console-cockpit " .. line) end
    for _, line in ipairs(goal_lines()) do log_info("console-goals " .. line) end
    for _, line in ipairs(route_lines()) do log_info("console-route " .. line) end
    log_info("console-handoff focus=follow_the_ball target-set ARMED DISARMED candidate-report pull-tick class-hunt magnet-pass-summary magnet-test-step magnet-test-mark MagnetRadius move-method-failed errors crashes")
    console_event("handoff", { result = "ready" })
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
    if type(ExecuteInGameThread) == "function" then ExecuteInGameThread(run) else run() end
end

magnet_state = {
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
    last_result = "not-run",
    last_summary = "not-run",
    last_error = "",
    samples = {},
}

local magnet_hook_registered_paths = {}

local function magnet_token(value)
    local text = tostring(value or ""):gsub("[%c\r\n\t]", " ")
    text = trim(text):gsub("%s+", "_")
    if #text > 180 then text = text:sub(1, 177) .. "..." end
    return text
end

local function magnet_is_valid(obj)
    if obj == nil then return false end
    local ok, valid = safe_call(function() return obj:IsValid() end)
    if ok then return not not valid end
    return true
end

local function magnet_unwrap(value)
    if value == nil then return nil end
    local ok_get, got = safe_call(function() return value:Get() end)
    if ok_get and got ~= nil then return got end
    if magnet_is_valid(value) then return value end
    return value
end

local function magnet_safe_property(obj, prop_name)
    local ok, value = safe_call(function() return obj[prop_name] end)
    if ok then return value, true end
    return nil, false
end

local function magnet_object_text(obj)
    return (safe_full_name(obj) .. " " .. safe_name(obj) .. " " .. safe_class_name(obj)):lower()
end

local function magnet_add_sample(kind, obj, prop_name, before, after, note)
    if #magnet_state.samples >= to_int("MAGNET_SAMPLE_LIMIT", 16) then return end
    magnet_state.samples[#magnet_state.samples + 1] = string.format(
        "magnet kind=%s prop=%s before=%s after=%s note=%s object=%s",
        magnet_token(kind),
        magnet_token(prop_name),
        tostring(before),
        tostring(after),
        magnet_token(note),
        magnet_token(safe_full_name(obj))
    )
end

local function magnet_seen_key(obj)
    local full = safe_full_name(obj)
    if full ~= "<nil>" and full ~= "<name-error>" then return full end
    return tostring(obj)
end

local function magnet_matches_target_class(text, class_names, filters)
    if contains_any(text, filters) then return true end
    local lower = tostring(text or ""):lower()
    for _, raw_name in ipairs(class_names or {}) do
        local class_name = tostring(raw_name or ""):lower()
        if class_name ~= "" and lower:find(class_name, 1, true) then return true end
        local without_suffix = class_name:gsub("_c$", "")
        if without_suffix ~= "" and lower:find(without_suffix, 1, true) then return true end
    end
    return false
end

local function magnet_add_found_object(found, seen, obj, filters)
    obj = magnet_unwrap(obj)
    if not magnet_is_valid(obj) then return false end
    if not contains_any(magnet_object_text(obj), filters) then return false end
    local key = magnet_seen_key(obj)
    if seen[key] then return false end
    seen[key] = true
    found[#found + 1] = obj
    return true
end

local function magnet_get_class_default_object(klass)
    local value, readable = magnet_safe_property(klass, "ClassDefaultObject")
    if readable and magnet_is_valid(value) then return value, "ClassDefaultObject" end

    local method = nil
    local ok_method = safe_call(function() method = klass.GetDefaultObject end)
    if ok_method and type(method) == "function" then
        local ok_cdo, cdo = safe_call(function() return klass:GetDefaultObject() end)
        if ok_cdo and magnet_is_valid(cdo) then return cdo, "GetDefaultObject" end
    end

    return nil, "unavailable"
end

local function magnet_find_class_default_objects(class_names, filters, found, seen)
    if not config_bool("MAGNET_INCLUDE_CLASS_DEFAULT_OBJECTS", true) then return end
    if type(FindAllOf) ~= "function" then return end

    local ok, classes = safe_call(FindAllOf, "Class")
    if not ok or not classes then
        log_info("magnet-cdo-scan unavailable")
        return
    end

    local max_classes = math.max(1, to_int("MAGNET_MAX_CLASS_SCAN_OBJECTS", 6000))
    local scanned = 0
    local matched = 0
    local defaults = 0
    for _, klass in pairs(classes) do
        scanned = scanned + 1
        if scanned > max_classes then break end
        if magnet_is_valid(klass) and magnet_matches_target_class(magnet_object_text(klass), class_names, filters) then
            matched = matched + 1
            local cdo, source = magnet_get_class_default_object(klass)
            if magnet_add_found_object(found, seen, cdo, filters) then
                defaults = defaults + 1
                log_info("magnet-cdo-target source=" .. magnet_token(source) .. " class=" .. magnet_token(safe_full_name(klass)) .. " object=" .. magnet_token(safe_full_name(cdo)))
            end
        end
    end
    magnet_state.cdo_scanned = magnet_state.cdo_scanned + scanned
    magnet_state.cdo_matched = magnet_state.cdo_matched + defaults
    log_info(string.format("magnet-cdo-scan summary scanned=%d class_matches=%d defaults=%d", scanned, matched, defaults))
end

local function magnet_find_static_ability_objects(filters, found, seen)
    if not config_bool("MAGNET_ENABLE_STATIC_ABILITY_LOOKUP", false) then return end
    if type(StaticFindObject) ~= "function" then
        log_info("magnet-static-ability-lookup unavailable reason=StaticFindObject-missing")
        return
    end
    for _, path in ipairs(split_csv(config.MAGNET_ABILITY_STATIC_OBJECT_PATHS, false)) do
        magnet_state.static_lookups = magnet_state.static_lookups + 1
        log_info("magnet-static-ability-lookup begin path=" .. magnet_token(path))
        local ok, obj = safe_call(StaticFindObject, path)
        if ok and magnet_add_found_object(found, seen, obj, filters) then
            magnet_state.static_found = magnet_state.static_found + 1
            log_info("magnet-static-ability-lookup found path=" .. magnet_token(path) .. " object=" .. magnet_token(safe_full_name(obj)))
        elseif ok then
            log_info("magnet-static-ability-lookup not-found path=" .. magnet_token(path))
        else
            magnet_state.errors = magnet_state.errors + 1
            magnet_state.last_error = tostring(obj)
            log_info("magnet-static-ability-lookup failed path=" .. magnet_token(path) .. " error=" .. magnet_token(obj))
        end
    end
end

local function magnet_find_objects(class_names, filters)
    local found = {}
    local seen = {}
    if type(FindAllOf) ~= "function" and type(FindFirstOf) ~= "function" then
        magnet_state.errors = magnet_state.errors + 1
        magnet_state.last_error = "FindAllOf and FindFirstOf unavailable"
        return found
    end

    for _, class_name in ipairs(class_names or {}) do
        if type(FindFirstOf) == "function" then
            local ok_first, first = safe_call(FindFirstOf, class_name)
            if ok_first then magnet_add_found_object(found, seen, first, filters) end
        end

        if type(FindAllOf) == "function" then
            local ok, objects = safe_call(FindAllOf, class_name)
            if ok and objects then
                for _, obj in pairs(objects) do
                    magnet_add_found_object(found, seen, obj, filters)
                end
            end
        end
    end

    magnet_find_class_default_objects(class_names, filters, found, seen)
    magnet_find_static_ability_objects(filters, found, seen)
    return found
end

local function magnet_apply_number_to_object(obj, prop_name, target_value, kind, write_enabled)
    local before, readable = magnet_safe_property(obj, prop_name)
    if not readable or type(before) ~= "number" then return "missing" end

    if math.abs(before - target_value) < 0.001 then
        magnet_add_sample(kind, obj, prop_name, before, before, "already")
        return "already"
    end

    if not write_enabled then
        magnet_add_sample(kind, obj, prop_name, before, target_value, "report-only")
        return "readable"
    end

    local ok, err = safe_call(function() obj[prop_name] = target_value end)
    if not ok then
        magnet_state.errors = magnet_state.errors + 1
        magnet_state.last_error = tostring(err)
        magnet_add_sample(kind, obj, prop_name, before, before, "write-failed")
        return "failed"
    end

    local after = before
    local after_value, after_readable = magnet_safe_property(obj, prop_name)
    if after_readable and type(after_value) == "number" then after = after_value end
    magnet_add_sample(kind, obj, prop_name, before, after, "changed")
    return "changed"
end

local function magnet_scan_property_group(kind, class_names, filters, prop_name, target_value, write_enabled)
    local result = { scanned = 0, matched = 0, readable = 0, changed = 0, already = 0, missing = 0, failed = 0 }
    local objects = magnet_find_objects(class_names, filters)
    result.scanned = #objects
    result.matched = #objects

    for _, obj in ipairs(objects) do
        local outcome = magnet_apply_number_to_object(obj, prop_name, target_value, kind, write_enabled)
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

local function magnet_merge_result(prefix, result)
    magnet_state[prefix .. "_scanned"] = magnet_state[prefix .. "_scanned"] + result.scanned
    magnet_state[prefix .. "_matched"] = magnet_state[prefix .. "_matched"] + result.matched
    magnet_state[prefix .. "_readable"] = magnet_state[prefix .. "_readable"] + result.readable
    magnet_state[prefix .. "_changed"] = magnet_state[prefix .. "_changed"] + result.changed
    magnet_state[prefix .. "_already"] = magnet_state[prefix .. "_already"] + result.already
end

local function magnet_run_radius_pass(reason, write_enabled)
    magnet_state.samples = {}
    if write_enabled then
        magnet_state.passes = magnet_state.passes + 1
    else
        magnet_state.report_passes = magnet_state.report_passes + 1
    end

    local magnet_target = to_number("MAGNET_RADIUS", 800)
    local interaction_target = to_number("MAGNET_INTERACTION_DISTANCE", magnet_target)
    local magnet_write = write_enabled and config_bool("MAGNET_PATCH_RADIUS", true)
    local interaction_write = write_enabled and config_bool("MAGNET_PATCH_INTERACTION_DISTANCE", false)

    local magnet = magnet_scan_property_group(
        "magnet",
        split_csv(config.MAGNET_ABILITY_CLASSES, false),
        split_csv(config.MAGNET_ABILITY_OBJECT_NAME_FILTER, true),
        "MagnetRadius",
        magnet_target,
        magnet_write
    )
    magnet_merge_result("magnet", magnet)

    local interaction = { scanned = 0, matched = 0, readable = 0, changed = 0, already = 0, missing = 0, failed = 0 }
    if config_bool("MAGNET_PATCH_INTERACTION_DISTANCE", false) or not write_enabled then
        interaction = magnet_scan_property_group(
            "interaction",
            split_csv(config.MAGNET_INTERACTION_CLASSES, false),
            split_csv(config.MAGNET_INTERACTION_OBJECT_NAME_FILTER, true),
            "CustomInteractDistance",
            interaction_target,
            interaction_write
        )
        magnet_merge_result("interaction", interaction)
    end

    magnet_state.last_summary = string.format(
        "reason=%s mode=%s magnet_target=%.1f magnet_scanned=%d magnet_readable=%d magnet_changed=%d magnet_already=%d interaction_target=%.1f interaction_enabled=%s interaction_scanned=%d interaction_readable=%d interaction_changed=%d errors=%d",
        magnet_token(reason or "manual"),
        write_enabled and "apply" or "report",
        magnet_target,
        magnet.scanned,
        magnet.readable,
        magnet.changed,
        magnet.already,
        interaction_target,
        tostring(config_bool("MAGNET_PATCH_INTERACTION_DISTANCE", false)),
        interaction.scanned,
        interaction.readable,
        interaction.changed,
        magnet_state.errors
    )
    log_info("magnet-pass-summary " .. magnet_state.last_summary)
    for _, line in ipairs(magnet_state.samples) do log_info("sample " .. line) end
    return magnet, interaction
end

local function magnet_run_on_game_thread(fn)
    if type(ExecuteInGameThread) == "function" then
        ExecuteInGameThread(function()
            local ok, err = pcall(fn)
            if not ok then
                magnet_state.errors = magnet_state.errors + 1
                magnet_state.last_error = tostring(err)
                log_info("magnet-game-thread-action failed error=" .. tostring(err))
            end
        end)
    else
        local ok, err = pcall(fn)
        if not ok then
            magnet_state.errors = magnet_state.errors + 1
            magnet_state.last_error = tostring(err)
            log_info("magnet-direct-action failed error=" .. tostring(err))
        end
    end
end

local function magnet_auto_writes_allowed()
    if magnet_state.disabled then return false end
    if not config_bool("SAFE_MODE", true) then return true end
    return magnet_state.explicit_apply_seen and config_bool("MAGNET_REAPPLY_AFTER_EXPLICIT_APPLY", true)
end

local function magnet_safe_apply(reason, explicit)
    if not config_bool("MAGNET_ENABLED", true) then
        magnet_state.last_result = "disabled-by-config"
        log_info("magnet-apply skipped reason=disabled-by-config source=" .. magnet_token(reason or "manual"))
        return
    end
    if magnet_state.disabled then
        magnet_state.last_result = "disabled"
        log_info("magnet-apply skipped reason=disabled source=" .. magnet_token(reason or "manual"))
        return
    end
    if explicit then magnet_state.explicit_apply_seen = true end
    magnet_run_on_game_thread(function()
        magnet_run_radius_pass(reason or "manual", true)
        magnet_state.last_result = "applied"
    end)
end

local function magnet_safe_report(reason)
    if not config_bool("MAGNET_ENABLED", true) then
        magnet_state.last_result = "disabled-by-config"
        log_info("magnet-report skipped reason=disabled-by-config source=" .. magnet_token(reason or "manual"))
        return
    end
    magnet_run_on_game_thread(function()
        magnet_run_radius_pass(reason or "report", false)
        magnet_state.last_result = "reported"
    end)
end

local function magnet_test_radii()
    local radii = {}
    for _, value in ipairs(split_csv(config.MAGNET_TEST_RADII, false)) do
        local number = tonumber(value)
        if number then radii[#radii + 1] = number end
    end
    return radii
end

local function magnet_active_test_index(radii)
    radii = radii or magnet_test_radii()
    local current = tonumber(config.MAGNET_RADIUS) or 0
    for index, value in ipairs(radii) do
        if math.abs(value - current) < 0.001 then return index end
    end
    return math.max(0, math.min(magnet_state.test_index, #radii))
end

local function magnet_find_test_index(value)
    local radii = magnet_test_radii()
    if tostring(value or "") == "" then return nil, "missing-radius-or-index" end
    local requested = tonumber(value)
    if not requested then return nil, "not-a-number" end
    if requested >= 1 and requested <= #radii and math.floor(requested) == requested then
        return requested, nil
    end
    for index, radius in ipairs(radii) do
        if math.abs(radius - requested) < 0.001 then return index, nil end
    end
    return nil, "not-in-test-radii"
end

local function magnet_test_plan_lines()
    local radii = magnet_test_radii()
    local lines = {
        "magnet_target=GA_Loot_AutoPickup/R5Ability_Loot_AutoPickup MagnetRadius",
        "current_radius=" .. tostring(config.MAGNET_RADIUS) .. " test_index=" .. tostring(magnet_active_test_index(radii)) .. " disabled=" .. tostring(magnet_state.disabled),
        "test_radii=" .. table.concat(radii, ","),
        "commands: ball magnet-report, ball magnet-tests, ball magnet-next, ball magnet-test 1200, ball magnet-mark label",
    }
    for index, radius in ipairs(radii) do
        lines[#lines + 1] = string.format("profile=%d radius=%s", index, tostring(radius))
    end
    log_info("magnet-test-plan " .. table.concat(lines, " | "))
    return lines
end

local function magnet_queue_test_step(output_device, index, reason)
    local radii = magnet_test_radii()
    if #radii == 0 then
        console_log(output_device, "no MAGNET_TEST_RADII configured")
        magnet_state.last_result = "test-plan-empty"
        return
    end
    if index < 1 then index = #radii end
    if index > #radii then index = 1 end
    local radius = radii[index]
    magnet_state.test_index = index
    magnet_state.test_runs = magnet_state.test_runs + 1
    magnet_state.last_test_radius = tostring(radius)
    magnet_state.last_test_label = tostring(reason or "manual")
    config.MAGNET_RADIUS = tostring(radius)
    log_info("magnet-test-step run=" .. tostring(magnet_state.test_runs) .. " index=" .. tostring(index) .. " radius=" .. tostring(radius) .. " reason=" .. magnet_token(reason or "manual"))
    console_log(output_device, "magnet test radius=" .. tostring(radius) .. " profile=" .. tostring(index))
    if config_bool("MAGNET_TEST_APPLY_ON_STEP", true) then
        if magnet_state.disabled then
            console_log(output_device, "magnet writes disabled; run ball magnet-enable before stepping tests")
            magnet_state.last_result = "disabled"
        else
            magnet_safe_apply("test-step-" .. tostring(index), true)
            magnet_state.last_result = "queued-test-step"
        end
    elseif config_bool("MAGNET_TEST_REPORT_AFTER_STEP", false) then
        magnet_safe_report("test-step-report-" .. tostring(index))
        magnet_state.last_result = "queued-test-report"
    else
        magnet_state.last_result = "test-radius-set"
    end
end

local function magnet_status_lines()
    return {
        "magnet_enabled=" .. tostring(config.MAGNET_ENABLED) .. " disabled=" .. tostring(magnet_state.disabled) .. " explicit_apply_seen=" .. tostring(magnet_state.explicit_apply_seen),
        "magnet_radius=" .. tostring(config.MAGNET_RADIUS) .. " patch_radius=" .. tostring(config.MAGNET_PATCH_RADIUS) .. " interaction_patch=" .. tostring(config.MAGNET_PATCH_INTERACTION_DISTANCE),
        "passes=" .. tostring(magnet_state.passes) .. " reports=" .. tostring(magnet_state.report_passes) .. " hooks=" .. tostring(magnet_state.hook_hits) .. " hook_paths=" .. tostring(magnet_state.hooked_paths),
        "magnet_scanned=" .. tostring(magnet_state.magnet_scanned) .. " matched=" .. tostring(magnet_state.magnet_matched) .. " readable=" .. tostring(magnet_state.magnet_readable) .. " changed=" .. tostring(magnet_state.magnet_changed) .. " already=" .. tostring(magnet_state.magnet_already),
        "cdo_scanned=" .. tostring(magnet_state.cdo_scanned) .. " cdo_matched=" .. tostring(magnet_state.cdo_matched) .. " static_found=" .. tostring(magnet_state.static_found) .. " errors=" .. tostring(magnet_state.errors),
        "last_summary=" .. tostring(magnet_state.last_summary),
    }
end

local function magnet_config_lines()
    return {
        "magnet_radius=" .. tostring(config.MAGNET_RADIUS) .. " test_radii=" .. tostring(config.MAGNET_TEST_RADII),
        "ability_classes=" .. tostring(config.MAGNET_ABILITY_CLASSES),
        "ability_filters=" .. tostring(config.MAGNET_ABILITY_OBJECT_NAME_FILTER),
        "include_cdo=" .. tostring(config.MAGNET_INCLUDE_CLASS_DEFAULT_OBJECTS) .. " max_class_scan=" .. tostring(config.MAGNET_MAX_CLASS_SCAN_OBJECTS) .. " static_lookup=" .. tostring(config.MAGNET_ENABLE_STATIC_ABILITY_LOOKUP),
        "startup_apply=" .. tostring(config.MAGNET_APPLY_ON_STARTUP) .. " startup_report_safe=" .. tostring(config.MAGNET_STARTUP_REPORT_IN_SAFE_MODE) .. " hook_retries=" .. tostring(config.MAGNET_ABILITY_HOOK_RETRY_DELAY_MS),
        "interaction_patch=" .. tostring(config.MAGNET_PATCH_INTERACTION_DISTANCE) .. " interaction_distance=" .. tostring(config.MAGNET_INTERACTION_DISTANCE),
    }
end

local function magnet_safe_lines()
    return {
        "magnet startup writes are off; safe mode does not apply MagnetRadius until an explicit ball magnet-apply or ball magnet-next.",
        "default write target is GA_Loot_AutoPickup/R5Ability_Loot_AutoPickup MagnetRadius only.",
        "CustomInteractDistance remains off because prompt reach is separate from auto-pickup magnet proof.",
        "StaticFindObject remains disabled by default after prior static lookup crash evidence.",
        "magnet write commands are mutating-lab and desktop-confirmed; Mobile/LAN should use report/status/tests/mark only.",
    }
end

local function magnet_handoff_lines()
    return {
        "Watch for magnet-pass-summary magnet_readable>0 and magnet_changed>0 or magnet_already>0.",
        "Status should show class default matches if Default__GA_Loot_AutoPickup_C is the reachable target.",
        "First safe test: load a world, run ball magnet-report, then run ball magnet-apply.",
        "Then use ball magnet-next or ball magnet-test 1200 to step through radii without restarting.",
        "Use ball magnet-mark after each visible pickup attempt so the log has clean test separators.",
        "Keep ball target/targets/report separate from ball magnet-report so dropped-item identity and pickup radius evidence do not blur together.",
    }
end

local function magnet_handle_command(command, params, arg_start, output_device)
    local subcommand = command
    if command == "magnet" then
        subcommand = console_param(params, arg_start):lower()
        arg_start = arg_start + 1
    elseif command:match("^magnet%-") then
        subcommand = command:gsub("^magnet%-", "")
    end
    if subcommand == "" then subcommand = "help" end

    magnet_state.last_result = "running"
    state.last_action = "magnet-" .. subcommand
    log_info("magnet-command begin subcommand=" .. magnet_token(subcommand))

    if subcommand == "help" or subcommand == "?" then
        console_lines(output_device, "magnet-help", {
            "ball magnet-status | magnet-config | magnet-safe | magnet-handoff",
            "ball magnet-report | magnet-tests | magnet-next | magnet-prev",
            "ball magnet-profile 3 | magnet-test 1200 | magnet-set 800",
            "ball magnet-apply | magnet-disable | magnet-enable | magnet-interaction on",
        })
        magnet_state.last_result = "printed"
    elseif subcommand == "status" or subcommand == "cockpit" or subcommand == "now" then
        console_lines(output_device, "magnet-status", magnet_status_lines())
        magnet_state.last_result = "printed"
    elseif subcommand == "config" then
        console_lines(output_device, "magnet-config", magnet_config_lines())
        magnet_state.last_result = "printed"
    elseif subcommand == "safe" or subcommand == "safety" then
        console_lines(output_device, "magnet-safe", magnet_safe_lines())
        magnet_state.last_result = "printed"
    elseif subcommand == "handoff" then
        console_lines(output_device, "magnet-handoff", magnet_handoff_lines())
        magnet_state.last_result = "handoff-ready"
    elseif subcommand == "tests" or subcommand == "testplan" or subcommand == "plan" then
        console_lines(output_device, "magnet-tests", magnet_test_plan_lines())
        magnet_state.last_result = "printed"
    elseif subcommand == "session" then
        local label = console_join_params(params, arg_start)
        if label == "" then label = os.date("session-%Y%m%d-%H%M%S") end
        magnet_state.session_label = magnet_token(label)
        log_info("magnet-test-session label=" .. magnet_token(magnet_state.session_label))
        console_log(output_device, "magnet session label set to " .. magnet_state.session_label)
        magnet_state.last_result = "session-set"
    elseif subcommand == "mark" or subcommand == "note" then
        local label = console_join_params(params, arg_start)
        if label == "" then label = "manual" end
        magnet_state.marks = magnet_state.marks + 1
        log_info("magnet-test-mark session=" .. magnet_token(magnet_state.session_label ~= "" and magnet_state.session_label or state.session_label) .. " mark=" .. tostring(magnet_state.marks) .. " label=" .. magnet_token(label) .. " radius=" .. tostring(config.MAGNET_RADIUS) .. " test_index=" .. tostring(magnet_state.test_index))
        console_log(output_device, "magnet marked " .. tostring(magnet_state.marks) .. " label=" .. magnet_token(label))
        magnet_state.last_result = "marked"
    elseif subcommand == "next" or subcommand == "f9" then
        magnet_queue_test_step(output_device, magnet_active_test_index(magnet_test_radii()) + 1, "next")
    elseif subcommand == "prev" or subcommand == "previous" then
        magnet_queue_test_step(output_device, magnet_active_test_index(magnet_test_radii()) - 1, "prev")
    elseif subcommand == "profile" or subcommand == "test" or subcommand == "step" or subcommand == "control" then
        local requested = subcommand == "control" and "1" or console_param(params, arg_start)
        local index, err = magnet_find_test_index(requested)
        if index then
            magnet_queue_test_step(output_device, index, subcommand)
        else
            console_log(output_device, "magnet test profile not found: " .. tostring(err))
            console_lines(output_device, "magnet-tests", magnet_test_plan_lines())
            magnet_state.last_result = "test-profile-invalid"
        end
    elseif subcommand == "apply" or subcommand == "f8" then
        if magnet_state.disabled then
            console_log(output_device, "magnet writes are disabled; run ball magnet-enable before applying")
            magnet_state.last_result = "disabled"
        else
            console_log(output_device, "queued magnet apply on game thread")
            magnet_safe_apply("console", true)
            magnet_state.last_result = "queued-apply"
        end
    elseif subcommand == "report" or subcommand == "scan" or subcommand == "f10" then
        console_log(output_device, "queued magnet report on game thread")
        magnet_safe_report("console-report")
        magnet_state.last_result = "queued-report"
    elseif subcommand == "disable" or subcommand == "off" or subcommand == "f7" then
        magnet_state.disabled = true
        console_log(output_device, "disabled magnet runtime writes for this run")
        magnet_state.last_result = "disabled"
    elseif subcommand == "enable" or subcommand == "on" then
        magnet_state.disabled = false
        console_log(output_device, "enabled magnet runtime writes; use ball magnet-apply to write now")
        magnet_state.last_result = "enabled"
    elseif subcommand == "set" or subcommand == "radius" then
        local value = tonumber(console_param(params, arg_start))
        if value and value >= 100 and value <= 10000 then
            config.MAGNET_RADIUS = tostring(value)
            if magnet_state.disabled then
                console_log(output_device, "MAGNET_RADIUS set in memory to " .. tostring(value) .. "; magnet writes are disabled")
                magnet_state.last_result = "radius-set-disabled"
            else
                console_log(output_device, "MAGNET_RADIUS set in memory to " .. tostring(value) .. "; queued apply")
                magnet_safe_apply("console-set", true)
                magnet_state.last_result = "radius-set"
            end
        else
            console_log(output_device, "magnet radius must be a number from 100 to 10000")
            magnet_state.last_result = "radius-invalid"
        end
    elseif subcommand == "interaction" then
        local mode = console_param(params, arg_start):lower()
        if mode == "on" or mode == "true" or mode == "1" then
            config.MAGNET_PATCH_INTERACTION_DISTANCE = "true"
            console_log(output_device, "MAGNET_PATCH_INTERACTION_DISTANCE enabled for this run")
            magnet_state.last_result = "interaction-on"
        elseif mode == "off" or mode == "false" or mode == "0" then
            config.MAGNET_PATCH_INTERACTION_DISTANCE = "false"
            console_log(output_device, "MAGNET_PATCH_INTERACTION_DISTANCE disabled for this run")
            magnet_state.last_result = "interaction-off"
        else
            console_log(output_device, "usage: ball magnet-interaction on|off")
            magnet_state.last_result = "interaction-invalid"
        end
    else
        console_log(output_device, "unknown magnet command: " .. tostring(subcommand))
        magnet_state.last_result = "unknown"
    end

    state.last_result = "magnet-" .. tostring(magnet_state.last_result)
    log_info("magnet-command end subcommand=" .. magnet_token(subcommand) .. " result=" .. magnet_token(magnet_state.last_result))
    return true
end

local function magnet_schedule_startup_passes()
    if not config_bool("MAGNET_ENABLED", true) then return end
    local startup_apply = config_bool("MAGNET_APPLY_ON_STARTUP", false) and not config_bool("SAFE_MODE", true)
    local startup_report = config_bool("MAGNET_STARTUP_REPORT_IN_SAFE_MODE", false)
    if not startup_apply and not startup_report then return end
    if config_bool("MAGNET_APPLY_ON_STARTUP", false) and config_bool("SAFE_MODE", true) then
        log_info("magnet startup apply skipped reason=safe-mode explicit_action_required=true")
    end
    for _, raw_delay in ipairs(split_csv(config.MAGNET_APPLY_DELAY_MS, false)) do
        local delay_ms = tonumber(raw_delay) or 0
        magnet_state.startup_scheduled = magnet_state.startup_scheduled + 1
        if type(ExecuteWithDelay) == "function" then
            ExecuteWithDelay(delay_ms, function()
                if startup_apply then magnet_safe_apply("startup-" .. tostring(delay_ms), false) else magnet_safe_report("startup-report-" .. tostring(delay_ms)) end
            end)
        else
            if startup_apply then magnet_safe_apply("startup-no-delay", false) else magnet_safe_report("startup-report-no-delay") end
        end
    end
end

local function magnet_register_ability_hooks(reason)
    if not config_bool("MAGNET_ENABLED", true) then return end
    if not config_bool("MAGNET_REGISTER_ABILITY_HOOKS", true) then return end
    if type(RegisterHook) ~= "function" then
        log_info("magnet-ability-hooks unavailable reason=RegisterHook-missing")
        return
    end
    log_info("magnet-ability-hooks begin reason=" .. magnet_token(reason or "manual"))

    local function short_hook_path(path)
        return tostring(path or ""):gsub("^/Script/[^%.]+%.", "")
    end

    local function on_ability_hook(path, context)
        magnet_state.hook_hits = magnet_state.hook_hits + 1
        local target = to_number("MAGNET_RADIUS", 800)
        local direct_target = magnet_unwrap(context)
        local should_write = magnet_auto_writes_allowed() and config_bool("MAGNET_PATCH_RADIUS", true)
        local direct = magnet_apply_number_to_object(direct_target, "MagnetRadius", target, "hook", should_write)
        log_info("magnet-ability-hook path=" .. magnet_token(path) .. " hit=" .. tostring(magnet_state.hook_hits) .. " write=" .. tostring(should_write) .. " direct=" .. magnet_token(direct) .. " context=" .. magnet_token(safe_full_name(direct_target)))
        if should_write then
            magnet_safe_apply("ability-hook", false)
        elseif config_bool("MAGNET_REPORT_ON_ABILITY_HOOK", false) then
            magnet_safe_report("ability-hook-report")
        end
    end

    local function try_register_hook(path)
        local ok, err = safe_call(function()
            RegisterHook(path, function(context) on_ability_hook(path, context) end)
        end)
        if ok then return true, nil end
        return false, tostring(err)
    end

    for _, path in ipairs(split_csv(config.MAGNET_ABILITY_HOOKS, false)) do
        local registered = false
        local last_error = nil
        local variants = { path, short_hook_path(path) }
        local used = {}
        for _, hook_path in ipairs(variants) do
            if hook_path ~= "" and not used[hook_path] then
                used[hook_path] = true
                if magnet_hook_registered_paths[hook_path] then
                    registered = true
                    path = hook_path
                    break
                end
                local ok, err = try_register_hook(hook_path)
                if ok then
                    registered = true
                    path = hook_path
                    magnet_hook_registered_paths[hook_path] = true
                    break
                end
                last_error = err
            end
        end
        if registered then
            magnet_state.hooked_paths = magnet_state.hooked_paths + 1
            log_info("magnet-ability-hook registered path=" .. path)
        else
            log_info("magnet-ability-hook failed path=" .. magnet_token(path) .. " error=" .. magnet_token(last_error))
        end
    end
end

local function magnet_schedule_ability_hook_retries()
    if not config_bool("MAGNET_ENABLED", true) then return end
    if not config_bool("MAGNET_REGISTER_ABILITY_HOOKS", true) then return end
    if type(ExecuteWithDelay) ~= "function" then return end
    for _, raw_delay in ipairs(split_csv(config.MAGNET_ABILITY_HOOK_RETRY_DELAY_MS, false)) do
        local delay_ms = tonumber(raw_delay) or 0
        magnet_state.hook_retry_scheduled = magnet_state.hook_retry_scheduled + 1
        ExecuteWithDelay(delay_ms, function()
            magnet_register_ability_hooks("retry-" .. tostring(delay_ms))
        end)
    end
end

local function magnet_startup()
    if not config_bool("MAGNET_ENABLED", true) then
        log_info("magnet-cockpit disabled by config")
        return
    end
    magnet_register_ability_hooks("startup")
    magnet_schedule_ability_hook_retries()
    magnet_schedule_startup_passes()
    log_info("magnet-cockpit ready radius=" .. tostring(config.MAGNET_RADIUS) .. " startup_apply=" .. tostring(config.MAGNET_APPLY_ON_STARTUP) .. " startup_report_safe=" .. tostring(config.MAGNET_STARTUP_REPORT_IN_SAFE_MODE) .. " test_radii=" .. tostring(config.MAGNET_TEST_RADII))
end

local function handle_console_command(full_command, params, output_device)
    state.last_command_id = next_console_command_id()
    local command = console_param(params, 1):lower()
    local arg_start = 2
    if command == tostring(config.CONSOLE_COMMAND or "ball"):lower() then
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
        console_lines(output_device, "cockpit", cockpit_lines())
        state.last_result = "printed"
    elseif command == "goals" or command == "goal" or command == "todo" then
        console_lines(output_device, "goals", goal_lines())
        state.last_result = "printed"
    elseif command == "route" or command == "plan" then
        console_lines(output_device, "route", route_lines())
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
        log_info("console-mark session=" .. console_token(state.session_label) .. " label=" .. console_token(state.last_mark) .. " command_id=" .. console_token(state.last_command_id))
        state.last_result = "marked"
    elseif command == "status" then
        console_status(output_device)
        state.last_result = "printed"
    elseif command == "config" then
        console_config(output_device)
        state.last_result = "printed"
    elseif command == "safe" or command == "safety" then
        console_safe(output_device)
        state.last_result = "printed"
    elseif command == "handoff" then
        console_handoff(output_device)
        state.last_result = "handoff-ready"
    elseif command == "magnet" or command:match("^magnet%-") then
        magnet_handle_command(command, params, arg_start, output_device)
    elseif command == "target" or command == "set-target" or command == "f8" then
        queue_game_thread_action(output_device, "target", function() set_target("console") end)
    elseif command == "targets" or command == "target-report" or command == "visual-targets" then
        queue_game_thread_action(output_device, "targets", function() report_visual_targets("console") end)
    elseif command == "arm" or command == "f9" then
        queue_game_thread_action(output_device, "arm", arm_attraction)
    elseif command == "disarm" or command == "stop" or command == "kill" or command == "f7" then
        queue_game_thread_action(output_device, "disarm", function() disarm_attraction("console") end)
    elseif command == "report" or command == "scan" or command == "f10" then
        queue_game_thread_action(output_device, "report", function() report_candidates("console") end)
    elseif command == "pull" or command == "tick" then
        queue_game_thread_action(output_device, "pull", function() attraction_tick("manual") end)
    elseif command == "hunt" or command == "classes" or command == "f11" then
        queue_game_thread_action(output_device, "hunt", class_hunt)
    elseif command == "mode" then
        local mode = console_param(params, arg_start):lower()
        if mode == "marker" or mode == "player" or mode == "actor" then
            config.TARGET_MODE = mode
            state.target_set = false
            state.target = nil
            state.cached_actor_target = nil
            state.target_actor = nil
            console_log(output_device, "target_mode=" .. mode)
            log_info("console-mode target_mode=" .. console_token(mode))
            state.last_result = "mode-set"
        else
            console_log(output_device, "mode must be actor, marker, or player")
            state.last_result = "mode-invalid"
        end
    else
        console_log(output_device, "unknown ball command: " .. tostring(command))
        log_info("console-unknown command=" .. console_token(command))
        console_help(output_device)
        state.last_result = "unknown"
    end

    console_event("command-end", { command = state.last_command, result = state.last_result })
    return true
end

local dashboard_allowed_commands = {
    help = true, ping = true, cockpit = true, now = true, next = true,
    goals = true, goal = true, todo = true, route = true, plan = true,
    session = true, mark = true, handoff = true, status = true, config = true,
    safe = true, safety = true, target = true, ["set-target"] = true, f8 = true,
    targets = true, ["target-report"] = true, ["visual-targets"] = true,
    arm = true, f9 = true, disarm = true, stop = true, kill = true, f7 = true,
    report = true, scan = true, f10 = true, pull = true, tick = true,
    hunt = true, classes = true, f11 = true, mode = true,
    ["magnet-help"] = true, ["magnet-status"] = true, ["magnet-cockpit"] = true,
    ["magnet-config"] = true, ["magnet-safe"] = true, ["magnet-handoff"] = true,
    ["magnet-report"] = true, ["magnet-scan"] = true, ["magnet-tests"] = true,
    ["magnet-testplan"] = true, ["magnet-plan"] = true, ["magnet-session"] = true,
    ["magnet-mark"] = true, ["magnet-note"] = true, ["magnet-apply"] = true,
    ["magnet-next"] = true, ["magnet-prev"] = true, ["magnet-previous"] = true,
    ["magnet-profile"] = true, ["magnet-test"] = true, ["magnet-step"] = true,
    ["magnet-control"] = true, ["magnet-disable"] = true, ["magnet-enable"] = true,
    ["magnet-set"] = true, ["magnet-radius"] = true, ["magnet-interaction"] = true,
}

local dashboard_commands_with_args = {
    session = true,
    mark = true,
    mode = true,
    ["magnet-session"] = true,
    ["magnet-mark"] = true,
    ["magnet-note"] = true,
    ["magnet-profile"] = true,
    ["magnet-test"] = true,
    ["magnet-step"] = true,
    ["magnet-set"] = true,
    ["magnet-radius"] = true,
    ["magnet-interaction"] = true,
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
        if line_text:match("^BALL%-DASHBOARD%-COMMAND%s+v1$") then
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
        log_info("dashboard-bridge ack-failed id=" .. console_token(command_id) .. " status=" .. console_token(status))
        return false
    end
    file:write("BALL-DASHBOARD-ACK v1\n")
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
        if #self.lines < 24 then self.lines[#self.lines + 1] = tostring(line or "") end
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
    if cmd == tostring(config.CONSOLE_COMMAND or "ball"):lower() then return false, "missing-subcommand" end
    if cmd == "" then return false, "missing-command" end
    if not dashboard_allowed_commands[cmd] then return false, "command-not-allowed" end
    local arg_text = tostring(args or "")
    if arg_text:find("[\r\n\t]") then return false, "bad-args-control-character" end
    if #arg_text > 120 then return false, "args-too-long" end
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
    state.last_dashboard_poll_time = os.date("%H:%M:%S")

    local envelope = read_dashboard_envelope(command_path)
    if not envelope then return end

    local command_id = dashboard_field(envelope.id, 120)
    if command_id == "" then command_id = "missing-id" end
    if command_id == state.last_dashboard_command_id then return end

    local command = dashboard_field(envelope.command, 80):lower()
    local args = dashboard_field(envelope.args, 120)
    local display_command = trim("ball " .. command .. (args ~= "" and (" " .. args) or ""))

    if envelope.invalid then
        state.last_dashboard_command_id = command_id
        state.last_dashboard_command = display_command ~= "ball" and display_command or "<invalid>"
        state.last_dashboard_result = "rejected:" .. tostring(envelope.invalid)
        log_info("dashboard-bridge command-rejected id=" .. console_token(command_id) .. " reason=" .. console_token(envelope.invalid))
        write_dashboard_ack(command_id, "rejected", state.last_dashboard_command, envelope.invalid, {})
        pcall(function() os.remove(command_path) end)
        return
    end

    local allowed, validation = validate_dashboard_command(command, args)
    if not allowed then
        state.last_dashboard_command_id = command_id
        state.last_dashboard_command = display_command
        state.last_dashboard_result = "rejected:" .. tostring(validation)
        log_info("dashboard-bridge command-rejected id=" .. console_token(command_id) .. " command=" .. console_token(display_command) .. " reason=" .. console_token(validation))
        write_dashboard_ack(command_id, "rejected", display_command, validation, {})
        pcall(function() os.remove(command_path) end)
        return
    end

    command = validation
    local params = { command }
    for _, token in ipairs(split_dashboard_args(args)) do params[#params + 1] = token end

    state.last_dashboard_command_id = command_id
    state.last_dashboard_command = display_command
    state.last_dashboard_result = "running"
    log_info("dashboard-bridge command-received id=" .. console_token(command_id) .. " command=" .. console_token(display_command))

    local output_device = dashboard_output_device()
    local ok, err = pcall(function() handle_console_command("dashboard:" .. tostring(command_id), params, output_device) end)
    if ok then
        state.last_dashboard_result = "ok:" .. tostring(state.last_result)
        log_info("dashboard-bridge command-ack id=" .. console_token(command_id) .. " status=ok command=" .. console_token(display_command) .. " result=" .. console_token(state.last_result))
        write_dashboard_ack(command_id, "ok", display_command, state.last_result, output_device.lines)
    else
        state.last_dashboard_result = "failed:" .. tostring(err)
        log_info("dashboard-bridge command-ack id=" .. console_token(command_id) .. " status=failed command=" .. console_token(display_command) .. " error=" .. console_token(err))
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
    log_info("dashboard-bridge watching command_file=" .. state.dashboard_command_file .. " ack_file=" .. state.dashboard_ack_file .. " poll_ms=" .. tostring(to_int("DASHBOARD_COMMAND_POLL_MS", 1000)) .. " allowed=help,ping,cockpit,goals,route,session,mark,handoff,status,config,safe,target,targets,arm,disarm,report,pull,hunt,mode,magnet-status,magnet-report,magnet-tests,magnet-apply,magnet-next,magnet-disable")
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
    local command_name = config.CONSOLE_COMMAND ~= "" and config.CONSOLE_COMMAND or "ball"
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
open_log_file()
if apply_safe_mode_defaults() then
    log_info("safe-mode applied explicit_target=true actor_fallback=false visual_target_fallback=false capped_scans=true")
end
register_console_interface()
start_dashboard_bridge()
magnet_startup()

local set_target_key = key_lookup[string.upper(config.SET_TARGET_KEY or "F8")] or Key.F8
local arm_key = key_lookup[string.upper(config.ARM_KEY or "F9")] or Key.F9
local report_key = key_lookup[string.upper(config.REPORT_KEY or "F10")] or Key.F10
local hunt_key = key_lookup[string.upper(config.HUNT_KEY or "F11")] or Key.F11
local kill_key = key_lookup[string.upper(config.KILL_KEY or "F7")] or Key.F7

RegisterKeyBind(set_target_key, function()
    ExecuteInGameThread(function() set_target("hotkey") end)
end)

RegisterKeyBind(arm_key, function()
    ExecuteInGameThread(function()
        if state.armed then disarm_attraction("hotkey-toggle") else arm_attraction() end
    end)
end)

RegisterKeyBind(report_key, function()
    ExecuteInGameThread(function() report_candidates("hotkey") end)
end)

RegisterKeyBind(hunt_key, function()
    ExecuteInGameThread(function() class_hunt() end)
end)

RegisterKeyBind(kill_key, function()
    ExecuteInGameThread(function() disarm_attraction("kill-switch") end)
end)

log_info(string.format("%s loaded. F8=set target, F9=arm/disarm pull, F10=report candidates, F11=class hunt, F7=kill switch. Use ball magnet-report/apply/next for merged pickup-radius tests. console=%s dashboard_bridge=%s safe_mode=%s.",
    MOD_VERSION,
    tostring(config.CONSOLE_COMMAND),
    tostring(state.dashboard_bridge_status),
    tostring(config.SAFE_MODE)
))
