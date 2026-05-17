local MOD_NAME = "WR_FollowTheBall"
local MOD_VERSION = "v001-goathorn-visual-target-lab"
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

local function status_lines()
    local target = current_target()
    return {
        "mod=" .. MOD_NAME .. " version=" .. MOD_VERSION,
        "session=" .. tostring(state.session_label) .. " loaded_at=" .. tostring(state.loaded_at),
        "armed=" .. tostring(state.armed) .. " target_mode=" .. tostring(config.TARGET_MODE) .. " target_chosen=" .. tostring(state.target_set) .. " target=" .. vector_text(target),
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
        "cockpit proof: run ball targets, choose with F8 or ball target, drop goat horn, report, arm briefly, then handoff",
    }
end

local function goal_lines()
    return {
        "goal=pull the player-dropped goat horn loot toward a visual actor target: Galen, JohnDoe if present, or boar actors",
        "safe-default=startup mutation off, explicit target required before arming, bounded pull radius, bounded object scans, actor fallbacks off",
        "next-if-no-candidates=run ball hunt and ball targets, then add the proven dropped-item or target class to config",
    }
end

local function route_lines()
    return {
        "route 1 install and confirm loaded marker",
        "route 2 stand near Galen or a boar, then run ball targets to preview visual targets",
        "route 3 press F8 or run ball target to choose the visual target",
        "route 4 drop one goat horn near the player",
        "route 5 press F10 or ball report to confirm goat-horn or dropped-item candidate names and distances",
        "route 6 press F9 or ball arm and watch whether the goat horn moves toward the chosen target",
        "route 7 press F7 or ball disarm, then ball handoff and copy the log",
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
    }
    console_lines(output_device, "config", lines)
end

local function console_safe(output_device)
    local lines = {
        "startup_mutation=false startup_loop=false save_mutation=false inventory_mutation=false",
        "movement_mutation=only while armed; explicit target required first; bounded radius and object caps",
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
    log_info("console-handoff focus=follow_the_ball target-set ARMED DISARMED candidate-report pull-tick class-hunt move-method-failed errors crashes")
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
}

local dashboard_commands_with_args = {
    session = true,
    mark = true,
    mode = true,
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
    log_info("dashboard-bridge watching command_file=" .. state.dashboard_command_file .. " ack_file=" .. state.dashboard_ack_file .. " poll_ms=" .. tostring(to_int("DASHBOARD_COMMAND_POLL_MS", 1000)) .. " allowed=help,ping,cockpit,goals,route,session,mark,handoff,status,config,safe,target,targets,arm,disarm,report,pull,hunt,mode")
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

log_info(string.format("%s loaded. F8=set target, F9=arm/disarm pull, F10=report candidates, F11=class hunt, F7=kill switch. console=%s dashboard_bridge=%s safe_mode=%s.",
    MOD_VERSION,
    tostring(config.CONSOLE_COMMAND),
    tostring(state.dashboard_bridge_status),
    tostring(config.SAFE_MODE)
))
