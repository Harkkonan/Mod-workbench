local MOD_NAME = "TradeNetworkDrownedMerchantVisual"
local MOD_VERSION = "v005-apply-crash-guard"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local unpack_args = table.unpack or unpack

local function pack_args(...)
    return { n = select("#", ...), ... }
end

local config = {
    LOG_LEVEL = "info",
    ENABLE_DROWNED_VISUAL_MODULE = "true",
    APPLY_KEY = "F9",
    REPORT_KEY = "F10",
    RESTORE_KEY = "F11",
    DISABLE_KEY = "F7",
    ENABLE_FILE_LOG = "true",
    APPLY_ON_STARTUP = "false",
    STARTUP_DELAY_MS = "10000",
    MAX_OBJECTS_PER_CLASS = "24",
    DROWNED_MATERIAL_SLOT = "2",
    USE_DROWNED_ANIM_CLASS = "false",
    CLEAR_WEAPON_MESHES = "false",
    LOG_AFTER_APPLY = "true",
    APPLY_DIRECT_MESH = "true",
    USE_NATIVE_MESH_SETTER = "true",
    DIRECT_MESH_PROPERTY_WRITE = "false",
    APPLY_DROWNED_MATERIAL = "false",
    APPLY_COMPOSITE_PARAMS = "false",
    ALLOW_RENDER_REFRESH = "false",
    TRY_COMPOSITE_REBUILD = "false",
    LOG_REBUILD_METHODS = "true",
    UI_SCOUT_MAX_OBJECTS = "8",
    ENABLE_CONSOLE_INTERFACE = "true",
    CONSOLE_COMMAND = "tn",
    CONSOLE_STATUS_KEY = "F8",
    CONSOLE_DEFAULT_SESSION = "default",
    ENABLE_DASHBOARD_COMMAND_BRIDGE = "true",
    DASHBOARD_COMMAND_FILE = "dashboard-command.txt",
    DASHBOARD_ACK_FILE = "dashboard-command-ack.txt",
    DASHBOARD_COMMAND_POLL_MS = "1000",
    DASHBOARD_COMMAND_MAX_BYTES = "4096",
    DROWNED_MESH = "/Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Meshes/SK_Drowned_Male_01.SK_Drowned_Male_01",
    DROWNED_MATERIAL = "/Game/Character/Skeletal_Meshes/Human/Regular/Drowned/Materials/MI_Drowned_Male_Medium.MI_Drowned_Male_Medium",
    DROWNED_ANIM_CLASS = "/Game/Character/Animation_Blueprints/Human/Regular/Drowned/ABP_Drowned.ABP_Drowned_C",
    DROWNED_COMPOSITE_DEFAULT = "/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_CompositeMeshComponentParams.DA_Mob_Regular_Drowned_Naked_CompositeMeshComponentParams",
    DROWNED_BODY_TYPES = "/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_BodyTypesParams.DA_Mob_Regular_Drowned_BodyTypesParams",
    DROWNED_MORPH = "/Game/Gameplay/Character/AI/Mob/Drowned/CompositeMesh/DA_Mob_Regular_Drowned_Naked_MorphParams.DA_Mob_Regular_Drowned_Naked_MorphParams",
    DROWNED_PRESET = "/R5BusinessRules/Character/Customization/AI/Drowned/Preset/DA_Mob_Regular_Drowned_CompositeMeshComponentPresetParams.DA_Mob_Regular_Drowned_CompositeMeshComponentPresetParams",
}

local booth_targets = {
    {
        label = "Resources",
        booth_classes = { "BP_BuildingBlock_Employee_Trader_Resources_C", "BP_BuildingBlock_Employee_Trader_Resources" },
        buyer_classes = { "BP_AnimatedActor_Buyer_03_C", "BP_AnimatedActor_Buyer_03" },
    },
    {
        label = "Food",
        booth_classes = { "BP_BuildingBlock_Employee_Trader_Food_C", "BP_BuildingBlock_Employee_Trader_Food" },
        buyer_classes = { "BP_AnimatedActor_Buyer_02_C", "BP_AnimatedActor_Buyer_02" },
    },
    {
        label = "Animals",
        booth_classes = { "BP_BuildingBlock_Employee_Trader_Animals_C", "BP_BuildingBlock_Employee_Trader_Animals" },
        buyer_classes = { "BP_AnimatedActor_Buyer_01_C", "BP_AnimatedActor_Buyer_01" },
    },
}

local key_lookup = {
    F1 = Key.F1, F2 = Key.F2, F3 = Key.F3, F4 = Key.F4,
    F5 = Key.F5, F6 = Key.F6, F7 = Key.F7, F8 = Key.F8,
    F9 = Key.F9, F10 = Key.F10, F11 = Key.F11,
}

local state = {
    module_enabled = true,
    apply_enabled = true,
    assets = nil,
    originals = {},
    restore_order = {},
    touched_buyers = {},
    console_sequence = 0,
    session_label = "default",
    console_status = "not-registered",
    last_command_id = "",
    last_command = "",
    last_result = "",
    last_error = "",
    last_action = "",
    last_mark = "",
    dashboard_bridge_status = "not-started",
    dashboard_command_file = "",
    dashboard_ack_file = "",
    last_dashboard_command_id = "",
    last_dashboard_command = "",
    last_dashboard_result = "",
    last_dashboard_poll_time = "",
    apply_passes = 0,
    report_passes = 0,
    restore_passes = 0,
    last_target_filter = "all",
    last_report_buyers = 0,
    last_report_booths = 0,
    last_apply_buyers = 0,
    last_apply_changes = 0,
    rebuild_passes = 0,
    last_rebuild_buyers = 0,
    last_rebuild_methods = 0,
    ui_scout_passes = 0,
    last_ui_scout_objects = 0,
    last_restore_objects = 0,
    last_restore_fields = 0,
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
    if #text > 260 then
        return text:sub(1, 260) .. "...<clipped>"
    end
    return text
end

local function truncate(value, max_len)
    local text = tostring(value or "")
    local limit = tonumber(max_len) or 240
    if #text > limit then return text:sub(1, limit) end
    return text
end

local function object_key(obj)
    return safe_fullname(obj) or tostring(obj)
end

local function target_matches(target, filter)
    local wanted = trim(tostring(filter or "all")):lower()
    if wanted == "" or wanted == "all" or wanted == "*" then return true end
    local label = tostring(target.label or ""):lower()
    if label == wanted then return true end
    if wanted == "resource" and label == "resources" then return true end
    if wanted == "animal" and label == "animals" then return true end
    return label:find(wanted, 1, true) ~= nil
end

local function is_template_object(obj)
    local text = (safe_fullname(obj) or "") .. " " .. (safe_fname(obj) or "")
    return text:find("Default__", 1, true)
        or text:find("SKEL_", 1, true)
        or text:find("REINST_", 1, true)
end

local function safe_property(obj, prop_name)
    if not obj then return nil, false end
    local ok, value = pcall(function() return obj[prop_name] end)
    if ok then return value, true end
    return nil, false
end

local function remember_property(obj, prop_name)
    if not is_valid(obj) then return end
    local key = object_key(obj)
    if not state.originals[key] then
        state.originals[key] = {
            object = obj,
            properties = {},
            material_slots = {},
            collision_enabled = nil,
        }
        state.restore_order[#state.restore_order + 1] = key
    end

    if state.originals[key].properties[prop_name] == nil then
        local value, readable = safe_property(obj, prop_name)
        state.originals[key].properties[prop_name] = { readable = readable, value = value }
    end
end

local function safe_set_property(obj, prop_name, value)
    if not is_valid(obj) then return false end
    remember_property(obj, prop_name)
    local ok = pcall(function() obj[prop_name] = value end)
    if ok then return true end
    return false
end

local function method_state(obj, method_name, ...)
    if not is_valid(obj) then return "invalid", nil end
    local args = pack_args(...)
    local present = false
    local ok, result = pcall(function()
        local fn = obj[method_name]
        if type(fn) ~= "function" then return nil end
        present = true
        return fn(obj, unpack_args(args, 1, args.n))
    end)
    if not present then return "absent", nil end
    if not ok then return "failed", result end
    return "ok", result
end

local function try_method(obj, method_name, ...)
    local call_state, result = method_state(obj, method_name, ...)
    return call_state == "ok", result
end

local function remember_material_slot(mesh_component, slot)
    if not is_valid(mesh_component) then return end
    local key = object_key(mesh_component)
    if not state.originals[key] then
        state.originals[key] = {
            object = mesh_component,
            properties = {},
            material_slots = {},
            collision_enabled = nil,
        }
        state.restore_order[#state.restore_order + 1] = key
    end
    if state.originals[key].material_slots[slot] == nil then
        local ok, value = try_method(mesh_component, "GetMaterial", slot)
        if ok then
            state.originals[key].material_slots[slot] = { readable = true, value = value }
        else
            state.originals[key].material_slots[slot] = { readable = false, value = nil }
        end
    end
end

local function safe_set_material(mesh_component, slot, material)
    if not is_valid(mesh_component) or not is_valid(material) then return false end
    remember_material_slot(mesh_component, slot)
    local ok = try_method(mesh_component, "SetMaterial", slot, material)
    return ok
end

local function refresh_render_state(component)
    if not is_valid(component) then return end
    if not config.ALLOW_RENDER_REFRESH then return end
    try_method(component, "MarkRenderStateDirty")
    try_method(component, "RefreshBoneTransforms")
    try_method(component, "UpdateBounds")
    try_method(component, "InvalidateCachedBounds")
end

local composite_rebuild_methods = {
    "RebuildCompositeMesh",
    "RebuildMesh",
    "GenerateCompositeMesh",
    "GenerateMesh",
    "BuildCompositeMesh",
    "BuildMesh",
    "RefreshCompositeMesh",
    "RefreshMesh",
    "RefreshCustomization",
    "ApplyCustomization",
    "UpdateCustomization",
    "UpdateCompositeMesh",
    "UpdateMesh",
    "RegenerateCompositeMesh",
    "RegenerateMesh",
    "Rebuild",
    "Generate",
    "Build",
    "Refresh",
    "Update",
    "Initialize",
}

local actor_refresh_methods = {
    "RerunConstructionScripts",
    "OnConstruction",
}

local mesh_refresh_methods = {
    "MarkRenderStateDirty",
    "RefreshBoneTransforms",
    "UpdateBounds",
    "InvalidateCachedBounds",
    "RecreateRenderState_Concurrent",
}

local function try_refresh_methods(obj, label, scope, methods)
    if not is_valid(obj) then return 0 end
    if not config.TRY_COMPOSITE_REBUILD then
        log_line(string.format(
            "%s     refresh-method-skip label=%s scope=%s reason=disabled-after-crash",
            LOG_PREFIX,
            tostring(label or "<unknown>"),
            tostring(scope or "object")
        ))
        return 0
    end
    local ok_count = 0
    local present_count = 0
    local failed_count = 0

    for _, method_name in ipairs(methods) do
        local call_state, result = method_state(obj, method_name)
        if call_state == "ok" then
            ok_count = ok_count + 1
            present_count = present_count + 1
            if config.LOG_REBUILD_METHODS then
                log_line(string.format(
                    "%s     refresh-method-ok label=%s scope=%s method=%s result=%s",
                    LOG_PREFIX,
                    tostring(label or "<unknown>"),
                    tostring(scope or "object"),
                    method_name,
                    clipped(result)
                ))
            end
        elseif call_state == "failed" then
            present_count = present_count + 1
            failed_count = failed_count + 1
            if config.LOG_REBUILD_METHODS then
                log_line(string.format(
                    "%s     refresh-method-failed label=%s scope=%s method=%s error=%s",
                    LOG_PREFIX,
                    tostring(label or "<unknown>"),
                    tostring(scope or "object"),
                    method_name,
                    clipped(result)
                ))
            end
        end
    end

    if config.LOG_REBUILD_METHODS or present_count > 0 then
        log_line(string.format(
            "%s     refresh-method-summary label=%s scope=%s present=%d ok=%d failed=%d",
            LOG_PREFIX,
            tostring(label or "<unknown>"),
            tostring(scope or "object"),
            present_count,
            ok_count,
            failed_count
        ))
    end

    refresh_render_state(obj)
    return ok_count
end

local function open_file_log()
    if not config.ENABLE_FILE_LOG then return end
    local path = script_dir() .. MOD_NAME .. ".log"
    local handle = io.open(path, "a")
    if handle then
        log_handle = handle
        log_line(string.format("%s === session-start version=%s ===", LOG_PREFIX, MOD_VERSION))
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

    config.ENABLE_DROWNED_VISUAL_MODULE = bool_config(config.ENABLE_DROWNED_VISUAL_MODULE)
    config.ENABLE_FILE_LOG = bool_config(config.ENABLE_FILE_LOG)
    config.APPLY_ON_STARTUP = bool_config(config.APPLY_ON_STARTUP)
    config.STARTUP_DELAY_MS = tonumber(config.STARTUP_DELAY_MS) or 10000
    config.MAX_OBJECTS_PER_CLASS = tonumber(config.MAX_OBJECTS_PER_CLASS) or 24
    config.DROWNED_MATERIAL_SLOT = tonumber(config.DROWNED_MATERIAL_SLOT) or 2
    config.USE_DROWNED_ANIM_CLASS = bool_config(config.USE_DROWNED_ANIM_CLASS)
    config.CLEAR_WEAPON_MESHES = bool_config(config.CLEAR_WEAPON_MESHES)
    config.LOG_AFTER_APPLY = bool_config(config.LOG_AFTER_APPLY)
    config.APPLY_DIRECT_MESH = bool_config(config.APPLY_DIRECT_MESH)
    config.USE_NATIVE_MESH_SETTER = bool_config(config.USE_NATIVE_MESH_SETTER)
    config.DIRECT_MESH_PROPERTY_WRITE = bool_config(config.DIRECT_MESH_PROPERTY_WRITE)
    config.APPLY_DROWNED_MATERIAL = bool_config(config.APPLY_DROWNED_MATERIAL)
    config.APPLY_COMPOSITE_PARAMS = bool_config(config.APPLY_COMPOSITE_PARAMS)
    config.ALLOW_RENDER_REFRESH = bool_config(config.ALLOW_RENDER_REFRESH)
    config.TRY_COMPOSITE_REBUILD = bool_config(config.TRY_COMPOSITE_REBUILD)
    config.LOG_REBUILD_METHODS = bool_config(config.LOG_REBUILD_METHODS)
    config.UI_SCOUT_MAX_OBJECTS = tonumber(config.UI_SCOUT_MAX_OBJECTS) or 8
    config.ENABLE_CONSOLE_INTERFACE = bool_config(config.ENABLE_CONSOLE_INTERFACE)
    config.ENABLE_DASHBOARD_COMMAND_BRIDGE = bool_config(config.ENABLE_DASHBOARD_COMMAND_BRIDGE)
    config.DASHBOARD_COMMAND_POLL_MS = tonumber(config.DASHBOARD_COMMAND_POLL_MS) or 1000
    config.DASHBOARD_COMMAND_MAX_BYTES = tonumber(config.DASHBOARD_COMMAND_MAX_BYTES) or 4096
    state.session_label = tostring(config.CONSOLE_DEFAULT_SESSION or "default")
    state.module_enabled = config.ENABLE_DROWNED_VISUAL_MODULE
    state.apply_enabled = config.ENABLE_DROWNED_VISUAL_MODULE
end

local function static_find_asset(asset_path)
    local found = nil
    pcall(function() found = StaticFindObject(asset_path) end)
    if is_valid(found) then return found end

    local base_path, asset_name = asset_path:match("^(.-)%.([^%.]+)$")
    if base_path and asset_name then
        pcall(function() found = StaticFindObject(asset_name) end)
        if is_valid(found) then return found end
    else
        asset_name = asset_path:match("([^/]+)$")
        if asset_name and asset_name ~= "" then
            pcall(function() found = StaticFindObject(asset_path .. "." .. asset_name) end)
            if is_valid(found) then return found end
        end
    end

    return nil
end

local function resolve_asset(label, asset_path, required)
    local found = static_find_asset(asset_path)
    if is_valid(found) then
        log_info(string.format("asset %s already-loaded class=%s name=%s", label, safe_class_name(found), safe_fullname(found) or "<unknown>"))
        return found
    end

    local ok_load, result = pcall(function() return LoadAsset(asset_path) end)
    if ok_load and is_valid(result) then
        log_info(string.format("asset %s loaded class=%s name=%s", label, safe_class_name(result), safe_fullname(result) or "<unknown>"))
        return result
    end

    found = static_find_asset(asset_path)
    if is_valid(found) then
        log_info(string.format("asset %s loaded-found class=%s name=%s", label, safe_class_name(found), safe_fullname(found) or "<unknown>"))
        return found
    end

    local severity = required and "warning" or "info"
    log_line(string.format("%s %s asset %s unresolved path=%s result=%s", LOG_PREFIX, severity, label, asset_path, clipped(result)))
    return nil
end

local function load_assets()
    if state.assets then return state.assets end

    local assets = {
        mesh = resolve_asset("drowned-mesh", config.DROWNED_MESH, true),
        material = resolve_asset("drowned-material", config.DROWNED_MATERIAL, false),
        composite_default = resolve_asset("drowned-composite-default", config.DROWNED_COMPOSITE_DEFAULT, false),
        body_types = resolve_asset("drowned-body-types", config.DROWNED_BODY_TYPES, false),
        morph = resolve_asset("drowned-morph", config.DROWNED_MORPH, false),
        preset = resolve_asset("drowned-preset", config.DROWNED_PRESET, false),
        anim_class = nil,
    }

    if config.USE_DROWNED_ANIM_CLASS then
        assets.anim_class = resolve_asset("drowned-anim-class", config.DROWNED_ANIM_CLASS, false)
    end

    state.assets = assets
    return assets
end

local function add_unique(out, seen, obj)
    if not is_valid(obj) then return end
    local key = object_key(obj)
    if seen[key] then return end
    seen[key] = true
    out[#out + 1] = obj
end

local function collect_components(actor)
    local out = {}
    local seen = {}

    local direct_names = {
        "Mesh",
        "MeshComponent",
        "CharacterMesh0",
        "CharacterMesh",
        "CompositeMeshComponent",
        "Interact Target Component",
        "InteractTargetComponent",
        "WeaponMesh_Main",
        "WeaponMesh_Main_GEN_VARIABLE",
        "WeaponMesh_Back",
        "WeaponMesh_Back_GEN_VARIABLE",
        "WeaponMesh_Second",
        "WeaponMesh_Second_GEN_VARIABLE",
        "ChildActor_GEN_VARIABLE",
    }

    for _, prop in ipairs(direct_names) do
        local component = safe_property(actor, prop)
        add_unique(out, seen, component)
    end

    local ok, comps = pcall(function() return actor:GetComponents() end)
    if ok and comps then
        local ok_for_each = pcall(function()
            comps:ForEach(function(_, component)
                add_unique(out, seen, component)
            end)
        end)

        if not ok_for_each then
            local ok_num, num = pcall(function() return comps:GetArrayNum() end)
            if ok_num and num then
                for i = 1, math.min(tonumber(num) or 0, 80) do
                    local component = nil
                    pcall(function() component = comps[i] end)
                    add_unique(out, seen, component)
                end
            end
        end
    end

    return out
end

local function component_text(component)
    return string.lower(table.concat({
        safe_fname(component) or "",
        safe_fullname(component) or "",
        safe_class_name(component) or "",
    }, " "))
end

local function find_component(actor, wanted, exclude)
    local components = collect_components(actor)
    for _, component in ipairs(components) do
        local text = component_text(component)
        local ok = true
        for _, needle in ipairs(wanted) do
            if not text:find(string.lower(needle), 1, true) then ok = false end
        end
        for _, needle in ipairs(exclude or {}) do
            if text:find(string.lower(needle), 1, true) then ok = false end
        end
        if ok then return component end
    end
    return nil
end

local function collect_weapon_components(actor)
    local out = {}
    local seen = {}
    local components = collect_components(actor)
    for _, component in ipairs(components) do
        local text = component_text(component)
        if text:find("weaponmesh", 1, true) then
            add_unique(out, seen, component)
        end
    end
    return out
end

local function buyer_parts(actor)
    local direct_mesh = nil
    local mesh_value = safe_property(actor, "Mesh")
    if is_valid(mesh_value) then direct_mesh = mesh_value end
    if not is_valid(direct_mesh) then
        mesh_value = safe_property(actor, "MeshComponent")
        if is_valid(mesh_value) then direct_mesh = mesh_value end
    end
    if not is_valid(direct_mesh) then
        mesh_value = safe_property(actor, "CharacterMesh0")
        if is_valid(mesh_value) then direct_mesh = mesh_value end
    end

    return {
        mesh = is_valid(direct_mesh) and direct_mesh or find_component(actor, { "skeletalmesh" }, { "weaponmesh" }),
        composite = find_component(actor, { "compositemeshcomponent" }, {}),
        interaction = find_component(actor, { "interact" }, {}),
        weapons = collect_weapon_components(actor),
    }
end

local function log_property(label, obj, prop_name)
    local value, readable = safe_property(obj, prop_name)
    if readable then
        log_line(string.format("%s       %s.%s=%s", LOG_PREFIX, label, prop_name, clipped(value)))
    end
end

local function log_component_summary(label, component, fields)
    if not is_valid(component) then
        log_line(string.format("%s       %s=<missing>", LOG_PREFIX, label))
        return
    end

    log_line(string.format(
        "%s       %s class=%s name=%s",
        LOG_PREFIX,
        label,
        safe_class_name(component),
        safe_fullname(component) or "<unknown>"
    ))

    for _, field in ipairs(fields) do
        log_property(label, component, field)
    end
end

local function report_buyer(actor, label)
    local parts = buyer_parts(actor)
    log_line(string.format(
        "%s     buyer label=%s class=%s name=%s",
        LOG_PREFIX,
        label,
        safe_class_name(actor),
        safe_fullname(actor) or "<unknown>"
    ))

    log_component_summary("mesh", parts.mesh, {
        "SkeletalMesh",
        "SkinnedAsset",
        "AnimClass",
        "AnimationMode",
        "AnimationData",
        "bVisible",
        "bHiddenInGame",
    })

    if is_valid(parts.mesh) then
        local ok, material = try_method(parts.mesh, "GetMaterial", config.DROWNED_MATERIAL_SLOT)
        if ok then
            log_line(string.format("%s       mesh.materialSlot%d=%s", LOG_PREFIX, config.DROWNED_MATERIAL_SLOT, clipped(material)))
        end
    end

    log_component_summary("composite", parts.composite, {
        "DefaultParams",
        "BodyTypeParams",
        "MorphParams",
        "BodyDecorParams",
        "PresetParams",
        "bVisible",
        "bHiddenInGame",
    })

    log_component_summary("interaction", parts.interaction, {
        "bVisible",
        "bHiddenInGame",
        "bInteractionEnabled",
        "bEnabled",
        "InteractionText",
        "InteractText",
    })

    for index, weapon in ipairs(parts.weapons) do
        log_component_summary("weapon" .. tostring(index), weapon, {
            "SkeletalMesh",
            "SkinnedAsset",
            "bVisible",
            "bHiddenInGame",
        })
    end
end

local function report_booth_actor(actor, label)
    log_line(string.format(
        "%s     booth label=%s class=%s name=%s",
        LOG_PREFIX,
        label,
        safe_class_name(actor),
        safe_fullname(actor) or "<unknown>"
    ))

    local components = collect_components(actor)
    local child_count = 0
    for _, component in ipairs(components) do
        local text = component_text(component)
        if text:find("childactor", 1, true) then
            child_count = child_count + 1
            log_component_summary("boothChild" .. tostring(child_count), component, {
                "ChildActorClass",
                "ChildActor",
                "RelativeLocation",
                "bVisible",
                "bHiddenInGame",
            })
        end
    end
    if child_count == 0 then
        log_line(string.format("%s       booth child actor component not found", LOG_PREFIX))
    end
end

local function find_live_objects(class_names)
    local out = {}
    local seen = {}
    for _, class_name in ipairs(class_names) do
        local ok, objects = pcall(FindAllOf, class_name)
        if ok and objects then
            local count = 0
            for _, obj in pairs(objects) do
                if count >= config.MAX_OBJECTS_PER_CLASS then break end
                if is_valid(obj) and not is_template_object(obj) then
                    add_unique(out, seen, obj)
                    count = count + 1
                end
            end
        else
            log_info(string.format("class unavailable class=%s", class_name))
        end
    end
    return out
end

local function report_pass(target_filter)
    state.report_passes = state.report_passes + 1
    state.last_target_filter = trim(tostring(target_filter or "all"))
    log_line(string.format("%s === drowned merchant visual report start target=%s ===", LOG_PREFIX, state.last_target_filter))
    local total_booths = 0
    local total_buyers = 0
    for _, target in ipairs(booth_targets) do
        if not target_matches(target, target_filter) then goto continue end

        local booths = find_live_objects(target.booth_classes)
        total_booths = total_booths + #booths
        log_line(string.format("%s   booth-scan label=%s count=%d", LOG_PREFIX, target.label, #booths))
        for _, booth in ipairs(booths) do
            report_booth_actor(booth, target.label)
        end

        local buyers = find_live_objects(target.buyer_classes)
        total_buyers = total_buyers + #buyers
        log_line(string.format("%s   buyer-scan label=%s count=%d", LOG_PREFIX, target.label, #buyers))
        for _, buyer in ipairs(buyers) do
            report_buyer(buyer, target.label)
        end

        ::continue::
    end
    state.last_report_booths = total_booths
    state.last_report_buyers = total_buyers
    log_line(string.format("%s === drowned merchant visual report end booths=%d buyers=%d ===", LOG_PREFIX, total_booths, total_buyers))
    return { booths = total_booths, buyers = total_buyers }
end

local function apply_mesh_visual(mesh_component, assets, label)
    if not is_valid(mesh_component) or not is_valid(assets.mesh) then return 0 end
    local changed = 0

    if not config.APPLY_DIRECT_MESH then
        log_line(string.format("%s     mesh-step-skip label=%s reason=apply-direct-mesh-disabled", LOG_PREFIX, tostring(label or "<unknown>")))
        return 0
    end

    remember_property(mesh_component, "SkeletalMesh")
    remember_property(mesh_component, "SkinnedAsset")
    remember_property(mesh_component, "AnimClass")
    remember_property(mesh_component, "AnimationMode")
    remember_property(mesh_component, "AnimationData")

    if config.USE_NATIVE_MESH_SETTER then
        log_line(string.format("%s     mesh-step-begin label=%s op=SetSkeletalMesh", LOG_PREFIX, tostring(label or "<unknown>")))
        if try_method(mesh_component, "SetSkeletalMesh", assets.mesh) then changed = changed + 1 end
        log_line(string.format("%s     mesh-step-end label=%s op=SetSkeletalMesh changed=%d", LOG_PREFIX, tostring(label or "<unknown>"), changed))
    else
        log_line(string.format("%s     mesh-step-skip label=%s op=SetSkeletalMesh reason=disabled", LOG_PREFIX, tostring(label or "<unknown>")))
    end

    if config.DIRECT_MESH_PROPERTY_WRITE then
        log_line(string.format("%s     mesh-step-begin label=%s op=direct-property-write", LOG_PREFIX, tostring(label or "<unknown>")))
        if safe_set_property(mesh_component, "SkeletalMesh", assets.mesh) then changed = changed + 1 end
        if safe_set_property(mesh_component, "SkinnedAsset", assets.mesh) then changed = changed + 1 end
        log_line(string.format("%s     mesh-step-end label=%s op=direct-property-write changed=%d", LOG_PREFIX, tostring(label or "<unknown>"), changed))
    end

    if config.APPLY_DROWNED_MATERIAL and is_valid(assets.material) then
        log_line(string.format("%s     mesh-step-begin label=%s op=SetMaterial slot=%s", LOG_PREFIX, tostring(label or "<unknown>"), tostring(config.DROWNED_MATERIAL_SLOT)))
        if safe_set_material(mesh_component, config.DROWNED_MATERIAL_SLOT, assets.material) then
            changed = changed + 1
        end
        log_line(string.format("%s     mesh-step-end label=%s op=SetMaterial changed=%d", LOG_PREFIX, tostring(label or "<unknown>"), changed))
    end

    if config.USE_DROWNED_ANIM_CLASS and is_valid(assets.anim_class) then
        log_line(string.format("%s     mesh-step-begin label=%s op=SetAnimInstanceClass", LOG_PREFIX, tostring(label or "<unknown>")))
        if try_method(mesh_component, "SetAnimInstanceClass", assets.anim_class) then changed = changed + 1 end
        if safe_set_property(mesh_component, "AnimClass", assets.anim_class) then changed = changed + 1 end
        log_line(string.format("%s     mesh-step-end label=%s op=SetAnimInstanceClass changed=%d", LOG_PREFIX, tostring(label or "<unknown>"), changed))
    end

    refresh_render_state(mesh_component)
    return changed
end

local function apply_composite_visual(composite_component, assets, label)
    if not is_valid(composite_component) then return 0 end
    local changed = 0

    if not config.APPLY_COMPOSITE_PARAMS then
        log_line(string.format("%s     composite-step-skip label=%s reason=disabled-after-crash", LOG_PREFIX, tostring(label or "<unknown>")))
        return 0
    end

    log_line(string.format("%s     composite-step-begin label=%s op=params", LOG_PREFIX, tostring(label or "<unknown>")))
    if is_valid(assets.composite_default) and safe_set_property(composite_component, "DefaultParams", assets.composite_default) then
        changed = changed + 1
    end
    if is_valid(assets.body_types) and safe_set_property(composite_component, "BodyTypeParams", assets.body_types) then
        changed = changed + 1
    end
    if is_valid(assets.morph) and safe_set_property(composite_component, "MorphParams", assets.morph) then
        changed = changed + 1
    end
    if is_valid(assets.preset) and safe_set_property(composite_component, "PresetParams", assets.preset) then
        changed = changed + 1
    end
    log_line(string.format("%s     composite-step-end label=%s op=params changed=%d", LOG_PREFIX, tostring(label or "<unknown>"), changed))

    refresh_render_state(composite_component)
    if config.TRY_COMPOSITE_REBUILD then
        changed = changed + try_refresh_methods(composite_component, label, "composite", composite_rebuild_methods)
    end
    return changed
end

local function hide_weapon_visual(weapon_component)
    if not is_valid(weapon_component) then return 0 end
    local changed = 0

    remember_property(weapon_component, "bVisible")
    remember_property(weapon_component, "bHiddenInGame")
    remember_property(weapon_component, "SkeletalMesh")
    remember_property(weapon_component, "SkinnedAsset")

    if try_method(weapon_component, "SetVisibility", false, true) then changed = changed + 1 end
    if try_method(weapon_component, "SetHiddenInGame", true, true) then changed = changed + 1 end
    if safe_set_property(weapon_component, "bVisible", false) then changed = changed + 1 end
    if safe_set_property(weapon_component, "bHiddenInGame", true) then changed = changed + 1 end

    if config.CLEAR_WEAPON_MESHES then
        if try_method(weapon_component, "SetSkeletalMesh", nil) then changed = changed + 1 end
        if safe_set_property(weapon_component, "SkeletalMesh", nil) then changed = changed + 1 end
        if safe_set_property(weapon_component, "SkinnedAsset", nil) then changed = changed + 1 end
    end

    refresh_render_state(weapon_component)
    return changed
end

local function apply_to_buyer(actor, label)
    if not is_valid(actor) or is_template_object(actor) then return 0 end

    local assets = load_assets()
    if not is_valid(assets.mesh) then
        log_line(string.format("%s warning apply skipped label=%s reason=drowned-mesh-unresolved", LOG_PREFIX, label))
        return 0
    end

    local parts = buyer_parts(actor)
    local changed = 0
    local key = object_key(actor)

    log_line(string.format("%s   apply buyer label=%s class=%s name=%s", LOG_PREFIX, label, safe_class_name(actor), safe_fullname(actor) or "<unknown>"))

    if is_valid(parts.mesh) then
        changed = changed + apply_mesh_visual(parts.mesh, assets, label)
    else
        log_line(string.format("%s     warning mesh component missing label=%s", LOG_PREFIX, label))
    end

    if is_valid(parts.composite) then
        changed = changed + apply_composite_visual(parts.composite, assets, label)
    else
        log_line(string.format("%s     warning composite component missing label=%s", LOG_PREFIX, label))
    end

    for _, weapon in ipairs(parts.weapons) do
        changed = changed + hide_weapon_visual(weapon)
    end

    if changed > 0 then
        state.touched_buyers[key] = true
    end

    if config.LOG_AFTER_APPLY then
        report_buyer(actor, label)
    end

    return changed
end

local function apply_pass(reason, target_filter)
    if not state.module_enabled then
        log_line(string.format("%s skip apply reason=%s visual-module-disabled", LOG_PREFIX, tostring(reason or "manual")))
        state.last_result = "module-disabled"
        return
    end
    if not state.apply_enabled then
        log_line(string.format("%s skip apply reason=%s visual-passes-disabled", LOG_PREFIX, tostring(reason or "manual")))
        state.last_result = "disabled"
        return
    end

    state.apply_passes = state.apply_passes + 1
    state.last_target_filter = trim(tostring(target_filter or "all"))
    log_line(string.format("%s === drowned merchant visual apply start reason=%s target=%s ===", LOG_PREFIX, tostring(reason or "manual"), state.last_target_filter))
    local total_buyers = 0
    local total_changes = 0

    for _, target in ipairs(booth_targets) do
        if not target_matches(target, target_filter) then goto continue end

        local buyers = find_live_objects(target.buyer_classes)
        log_line(string.format("%s   apply-scan label=%s count=%d", LOG_PREFIX, target.label, #buyers))
        for _, buyer in ipairs(buyers) do
            total_buyers = total_buyers + 1
            total_changes = total_changes + apply_to_buyer(buyer, target.label)
        end

        ::continue::
    end

    state.last_apply_buyers = total_buyers
    state.last_apply_changes = total_changes
    log_line(string.format("%s === drowned merchant visual apply end buyers=%d changes=%d ===", LOG_PREFIX, total_buyers, total_changes))
    return { buyers = total_buyers, changes = total_changes }
end

local function rebuild_to_buyer(actor, label)
    if not is_valid(actor) or is_template_object(actor) then return 0 end
    local parts = buyer_parts(actor)
    local methods = 0

    log_line(string.format(
        "%s   rebuild buyer label=%s class=%s name=%s",
        LOG_PREFIX,
        label,
        safe_class_name(actor),
        safe_fullname(actor) or "<unknown>"
    ))

    if is_valid(parts.composite) then
        methods = methods + try_refresh_methods(parts.composite, label, "composite", composite_rebuild_methods)
    else
        log_line(string.format("%s     warning composite component missing label=%s", LOG_PREFIX, label))
    end

    if is_valid(parts.mesh) then
        methods = methods + try_refresh_methods(parts.mesh, label, "mesh", mesh_refresh_methods)
    else
        log_line(string.format("%s     warning mesh component missing label=%s", LOG_PREFIX, label))
    end

    if config.LOG_AFTER_APPLY then
        report_buyer(actor, label)
    end

    return methods
end

local function rebuild_pass(reason, target_filter)
    state.rebuild_passes = state.rebuild_passes + 1
    state.last_target_filter = trim(tostring(target_filter or "all"))
    log_line(string.format("%s === drowned merchant visual rebuild start reason=%s target=%s ===", LOG_PREFIX, tostring(reason or "manual"), state.last_target_filter))
    local total_buyers = 0
    local total_methods = 0

    for _, target in ipairs(booth_targets) do
        if not target_matches(target, target_filter) then goto continue end

        local buyers = find_live_objects(target.buyer_classes)
        log_line(string.format("%s   rebuild-scan label=%s count=%d", LOG_PREFIX, target.label, #buyers))
        for _, buyer in ipairs(buyers) do
            total_buyers = total_buyers + 1
            total_methods = total_methods + rebuild_to_buyer(buyer, target.label)
        end

        ::continue::
    end

    state.last_rebuild_buyers = total_buyers
    state.last_rebuild_methods = total_methods
    log_line(string.format("%s === drowned merchant visual rebuild end buyers=%d methods=%d ===", LOG_PREFIX, total_buyers, total_methods))
    return { buyers = total_buyers, methods = total_methods }
end

local ui_scout_classes = {
    "WBP_CraftTrade_Outpost_Screen_C",
    "WBP_CraftTrade_Buy_Screen_C",
    "WBP_CraftTrade_Details_Outpost_C",
    "WBP_CraftTrade_Details_Buy_C",
    "WBP_CraftTrade_RecipeList_Outpost_C",
    "WBP_CraftTrade_RecipeList_Buy_C",
    "WBP_CraftTrade_Queue_Outpost_C",
    "WBP_Inventory_Item_C",
    "R5ItemGroupCraftVM",
    "R5CraftVM",
    "R5ItemGroupRecipeListVM",
    "R5SelectedItemGroupRecipePanelVM",
    "R5SelectedRecipePanelVM",
    "Image",
    "Button",
    "ScaleBox",
    "NamedSlot",
}

local ui_scout_fields = {
    "WidgetTree",
    "ViewModel",
    "DataContext",
    "SelectedRecipe",
    "RecipeVM",
    "ItemData",
    "uw_Details",
    "uw_RecipeList",
    "uw_Queue",
    "btn_ItemPreview",
    "uw_ItemPreview",
    "Image_66",
    "img_ItemIcon",
    "Brush",
    "RenderOpacity",
    "Visibility",
    "Text",
    "TitleText",
    "HeaderText",
}

local function ui_candidate_matches(class_name, obj)
    local text = string.lower(table.concat({
        tostring(class_name or ""),
        safe_fname(obj) or "",
        safe_fullname(obj) or "",
        safe_class_name(obj) or "",
    }, " "))
    if text:find("default__", 1, true) or text:find("skel_", 1, true) then return false end
    if text:find("crafttrade", 1, true) then return true end
    if text:find("merchant", 1, true) then return true end
    if text:find("trader", 1, true) then return true end
    if text:find("buyer", 1, true) then return true end
    if text:find("portrait", 1, true) then return true end
    return false
end

local function report_ui_candidate(obj, class_name, index)
    log_line(string.format(
        "%s     ui-candidate class_query=%s index=%d class=%s name=%s",
        LOG_PREFIX,
        tostring(class_name or "<unknown>"),
        index,
        safe_class_name(obj),
        safe_fullname(obj) or "<unknown>"
    ))

    for _, field in ipairs(ui_scout_fields) do
        local value, readable = safe_property(obj, field)
        if readable and value ~= nil then
            log_line(string.format("%s       ui.%s=%s", LOG_PREFIX, field, clipped(value)))
        end
    end
end

local function ui_scout_pass(reason)
    state.ui_scout_passes = state.ui_scout_passes + 1
    log_line(string.format("%s === trade ui portrait scout start reason=%s ===", LOG_PREFIX, tostring(reason or "manual")))
    local total_logged = 0

    for _, class_name in ipairs(ui_scout_classes) do
        local ok, objects = pcall(FindAllOf, class_name)
        if ok and objects then
            local logged_for_class = 0
            for _, obj in pairs(objects) do
                if logged_for_class >= config.UI_SCOUT_MAX_OBJECTS then break end
                if is_valid(obj) and not is_template_object(obj) and ui_candidate_matches(class_name, obj) then
                    logged_for_class = logged_for_class + 1
                    total_logged = total_logged + 1
                    report_ui_candidate(obj, class_name, logged_for_class)
                end
            end
            if logged_for_class > 0 then
                log_line(string.format("%s   ui-class-scan class=%s logged=%d", LOG_PREFIX, class_name, logged_for_class))
            end
        else
            log_info(string.format("ui class unavailable class=%s", class_name))
        end
    end

    state.last_ui_scout_objects = total_logged
    log_line(string.format("%s === trade ui portrait scout end objects=%d ===", LOG_PREFIX, total_logged))
    return { objects = total_logged }
end

local function restore_pass()
    state.restore_passes = state.restore_passes + 1
    log_line(string.format("%s === drowned merchant visual restore start ===", LOG_PREFIX))
    local restored_objects = 0
    local restored_fields = 0

    for index = #state.restore_order, 1, -1 do
        local key = state.restore_order[index]
        local record = state.originals[key]
        if record and is_valid(record.object) then
            for prop_name, entry in pairs(record.properties or {}) do
                if entry.readable then
                    local ok = pcall(function() record.object[prop_name] = entry.value end)
                    if ok then restored_fields = restored_fields + 1 end
                end
            end

            for slot, entry in pairs(record.material_slots or {}) do
                if entry.readable then
                    if try_method(record.object, "SetMaterial", slot, entry.value) then
                        restored_fields = restored_fields + 1
                    end
                end
            end

            local original_mesh = nil
            if record.properties.SkeletalMesh and record.properties.SkeletalMesh.readable then
                original_mesh = record.properties.SkeletalMesh.value
            elseif record.properties.SkinnedAsset and record.properties.SkinnedAsset.readable then
                original_mesh = record.properties.SkinnedAsset.value
            end
            if original_mesh ~= nil then
                try_method(record.object, "SetSkeletalMesh", original_mesh)
            end

            if record.properties.bVisible and record.properties.bVisible.readable then
                try_method(record.object, "SetVisibility", record.properties.bVisible.value, true)
            end
            if record.properties.bHiddenInGame and record.properties.bHiddenInGame.readable then
                try_method(record.object, "SetHiddenInGame", record.properties.bHiddenInGame.value, true)
            end

            refresh_render_state(record.object)
            restored_objects = restored_objects + 1
        end
    end

    state.originals = {}
    state.restore_order = {}
    state.touched_buyers = {}
    state.last_restore_objects = restored_objects
    state.last_restore_fields = restored_fields
    log_line(string.format("%s === drowned merchant visual restore end objects=%d fields=%d ===", LOG_PREFIX, restored_objects, restored_fields))
    return { objects = restored_objects, fields = restored_fields }
end

local function table_count(value)
    local count = 0
    for _ in pairs(value or {}) do count = count + 1 end
    return count
end

local function console_token(value)
    local text = tostring(value or ""):gsub("[%c\r\n\t]", " ")
    text = trim(text):gsub("%s+", "_")
    if text == "" then return "-" end
    return truncate(text, 180)
end

local function next_console_command_id()
    state.console_sequence = state.console_sequence + 1
    return string.format("tn-%s-%04d", os.date("%H%M%S"), state.console_sequence)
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

local function target_from_command(command, params, arg_start)
    local cmd = tostring(command or ""):lower()
    local target = ""
    if cmd:find("%-resources$") then target = "resources" end
    if cmd:find("%-food$") then target = "food" end
    if cmd:find("%-animals$") then target = "animals" end
    if target == "" then
        local arg = console_join_params(params, arg_start or 2):lower()
        if arg == "resources" or arg == "resource" then target = "resources" end
        if arg == "food" then target = "food" end
        if arg == "animals" or arg == "animal" then target = "animals" end
    end
    if target == "" then target = "all" end
    return target
end

local function status_lines()
    return {
        "TradeNetwork visual status:",
        "Build: " .. MOD_VERSION .. " session=" .. tostring(state.session_label),
        "State: module_enabled=" .. tostring(state.module_enabled)
            .. " apply_enabled=" .. tostring(state.apply_enabled)
            .. " touched_buyers=" .. tostring(table_count(state.touched_buyers))
            .. " last_target=" .. tostring(state.last_target_filter),
        "Last report: booths=" .. tostring(state.last_report_booths)
            .. " buyers=" .. tostring(state.last_report_buyers)
            .. " report_passes=" .. tostring(state.report_passes),
        "Last apply: buyers=" .. tostring(state.last_apply_buyers)
            .. " changes=" .. tostring(state.last_apply_changes)
            .. " apply_passes=" .. tostring(state.apply_passes),
        "Last rebuild/ui: rebuild_buyers=" .. tostring(state.last_rebuild_buyers)
            .. " rebuild_methods=" .. tostring(state.last_rebuild_methods)
            .. " ui_objects=" .. tostring(state.last_ui_scout_objects),
        "Last restore: objects=" .. tostring(state.last_restore_objects)
            .. " fields=" .. tostring(state.last_restore_fields)
            .. " restore_passes=" .. tostring(state.restore_passes),
        "Assets: loaded=" .. tostring(state.assets ~= nil)
            .. " passive_idle=" .. tostring(not config.USE_DROWNED_ANIM_CLASS)
            .. " material_slot=" .. tostring(config.DROWNED_MATERIAL_SLOT),
        "Console: " .. tostring(state.console_status)
            .. " bridge=" .. tostring(state.dashboard_bridge_status)
            .. " last=" .. tostring(state.last_dashboard_command ~= "" and state.last_dashboard_command or state.last_command)
            .. " result=" .. tostring(state.last_dashboard_result ~= "" and state.last_dashboard_result or state.last_result),
    }
end

local function print_status_to_log()
    for _, line in ipairs(status_lines()) do
        log_info("console-status " .. line)
    end
    console_event("status", {
        module_enabled = state.module_enabled,
        apply_enabled = state.apply_enabled,
        touched = table_count(state.touched_buyers),
        last_target = state.last_target_filter,
    })
end

local function console_status(output_device)
    for _, line in ipairs(status_lines()) do
        console_log(output_device, line)
        log_info("console-status " .. line)
    end
    console_event("status", {
        module_enabled = state.module_enabled,
        apply_enabled = state.apply_enabled,
        touched = table_count(state.touched_buyers),
        last_target = state.last_target_filter,
    })
end

local function goal_lines()
    return {
        "TradeNetwork drowned merchant visual goals:",
        "1. Confirm v005 loads and the dashboard bridge is watching.",
        "2. Place or load the Resources/Food/Animals trader booth under test.",
        "3. Run the matching tn report-* command and confirm Buyer_01/02/03 plus the Mesh component are live.",
        "4. Run the matching tn apply-* command and confirm the mesh-step begin/end lines finish without a crash.",
        "5. If the booth visual stays human, do not enable rebuild yet; capture tn handoff so the crash-guard breadcrumbs can be read first.",
        "6. Open the booth trade UI, run tn portrait while the screen is open if the portrait is still human, and confirm stock/prices are unchanged.",
        "7. Run tn restore and confirm current-run visual restore, then tn handoff.",
    }
end

local function console_goals(output_device)
    for _, line in ipairs(goal_lines()) do
        console_log(output_device, line)
        log_info("console-goals " .. line)
    end
    console_event("goals", { result = "printed", build = MOD_VERSION })
end

local function route_lines()
    return {
        "Recommended TradeNetwork visual bridge route:",
        "1. tn ping",
        "2. tn cockpit",
        "3. tn session drowned_booth_animals",
        "4. Place or load the booth being tested.",
        "5. tn report-animals, tn report-food, or tn report-resources",
        "6. tn mark before_visual_apply",
        "7. tn apply-animals, tn apply-food, or tn apply-resources",
        "8. If the booth is still human, run the matching tn rebuild-* command.",
        "9. Open trade UI; if the portrait is still human, run tn portrait while the screen is open.",
        "10. Confirm no stock/price/trade behavior change, then tn restore.",
        "11. tn handoff, then Workbench Logs > Copy + Prepare Analysis.",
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
    local lines = {
        "TradeNetwork visual cockpit:",
        "Build: " .. MOD_VERSION .. " session=" .. tostring(state.session_label),
        "Scope: player-built Resources/Food/Animals trader booth buyers only.",
        "Safety: visual components only; no booth class, trade UI, inventory, stock, price, save, AI, faction, combat, movement, or loot edits.",
        "State: module_enabled=" .. tostring(state.module_enabled)
            .. " apply_enabled=" .. tostring(state.apply_enabled)
            .. " touched_buyers=" .. tostring(table_count(state.touched_buyers))
            .. " last_target=" .. tostring(state.last_target_filter),
        "Last report/apply/restore: report_buyers=" .. tostring(state.last_report_buyers)
            .. " apply_buyers=" .. tostring(state.last_apply_buyers)
            .. " apply_changes=" .. tostring(state.last_apply_changes)
            .. " rebuild_methods=" .. tostring(state.last_rebuild_methods)
            .. " ui_objects=" .. tostring(state.last_ui_scout_objects)
            .. " restore_objects=" .. tostring(state.last_restore_objects),
        "Dashboard bridge: " .. tostring(state.dashboard_bridge_status)
            .. " command_file=" .. tostring(state.dashboard_command_file ~= "" and state.dashboard_command_file or "<not-started>")
            .. " last=" .. tostring(state.last_dashboard_command ~= "" and state.last_dashboard_command or "<none>")
            .. " result=" .. tostring(state.last_dashboard_result ~= "" and state.last_dashboard_result or "<none>"),
        "Next best commands:",
    }
    local next_index = 1
    local function step(text)
        lines[#lines + 1] = tostring(next_index) .. ". " .. text
        next_index = next_index + 1
    end
    if state.session_label == "default" then step("tn session drowned_booth_resources") end
    step("tn report-animals, tn report-food, or tn report-resources near the placed booth")
    if state.last_report_buyers == 0 then step("place/load a trader booth, then run the matching tn report-* command again") end
    step("tn apply-animals, tn apply-food, or tn apply-resources")
    step("if the booth stays human, run the matching tn rebuild-* command")
    step("open trade UI; if the portrait stays human, run tn portrait")
    step("verify unchanged stock/prices")
    step("tn restore")
    step("tn handoff")
    return lines
end

local function console_cockpit(output_device)
    for _, line in ipairs(cockpit_lines()) do
        console_log(output_device, line)
        log_info("console-cockpit " .. line)
    end
    console_event("cockpit", {
        result = "printed",
        touched = table_count(state.touched_buyers),
        apply_enabled = state.apply_enabled,
    })
end

local function console_help(output_device)
    local command = tostring(config.CONSOLE_COMMAND or "tn")
    local lines = {
        "TradeNetwork visual console commands:",
        command .. " help",
        command .. " ping",
        command .. " cockpit",
        command .. " status",
        command .. " goals",
        command .. " route",
        command .. " session <short-test-name>",
        command .. " mark <label>",
        command .. " report",
        command .. " report-resources",
        command .. " report-food",
        command .. " report-animals",
        command .. " apply",
        command .. " apply-resources",
        command .. " apply-food",
        command .. " apply-animals",
        command .. " rebuild",
        command .. " rebuild-resources",
        command .. " rebuild-food",
        command .. " rebuild-animals",
        command .. " portrait",
        command .. " ui",
        command .. " restore",
        command .. " disable",
        command .. " enable",
        command .. " assets",
        command .. " config",
        command .. " safe",
        command .. " handoff",
    }
    for _, line in ipairs(lines) do
        console_log(output_device, line)
        log_info("console-help " .. line)
    end
end

local function console_config(output_device)
    local lines = {
        "module_enabled=" .. tostring(config.ENABLE_DROWNED_VISUAL_MODULE)
            .. " apply_key=" .. tostring(config.APPLY_KEY)
            .. " report_key=" .. tostring(config.REPORT_KEY)
            .. " restore_key=" .. tostring(config.RESTORE_KEY)
            .. " disable_key=" .. tostring(config.DISABLE_KEY),
        "console_command=" .. tostring(config.CONSOLE_COMMAND)
            .. " console_status_key=" .. tostring(config.CONSOLE_STATUS_KEY)
            .. " dashboard_bridge=" .. tostring(config.ENABLE_DASHBOARD_COMMAND_BRIDGE)
            .. " dashboard_poll_ms=" .. tostring(config.DASHBOARD_COMMAND_POLL_MS),
        "startup_apply=" .. tostring(config.APPLY_ON_STARTUP)
            .. " use_drowned_anim_class=" .. tostring(config.USE_DROWNED_ANIM_CLASS)
            .. " clear_weapon_meshes=" .. tostring(config.CLEAR_WEAPON_MESHES),
        "apply_direct_mesh=" .. tostring(config.APPLY_DIRECT_MESH)
            .. " native_mesh_setter=" .. tostring(config.USE_NATIVE_MESH_SETTER)
            .. " direct_mesh_property_write=" .. tostring(config.DIRECT_MESH_PROPERTY_WRITE)
            .. " apply_drowned_material=" .. tostring(config.APPLY_DROWNED_MATERIAL),
        "apply_composite_params=" .. tostring(config.APPLY_COMPOSITE_PARAMS)
            .. " allow_render_refresh=" .. tostring(config.ALLOW_RENDER_REFRESH)
            .. " try_composite_rebuild=" .. tostring(config.TRY_COMPOSITE_REBUILD)
            .. " log_rebuild_methods=" .. tostring(config.LOG_REBUILD_METHODS)
            .. " ui_scout_max_objects=" .. tostring(config.UI_SCOUT_MAX_OBJECTS),
        "mesh=" .. tostring(config.DROWNED_MESH),
        "material=" .. tostring(config.DROWNED_MATERIAL),
    }
    for _, line in ipairs(lines) do
        console_log(output_device, line)
        log_info("console-config " .. line)
    end
    console_event("config", { result = "printed" })
end

local function console_safe(output_device)
    local lines = {
        "module_gate=ENABLE_DROWNED_VISUAL_MODULE; false blocks visual apply passes and tn enable until restart.",
        "startup_apply=false by default; dashboard and console actions are manual.",
        "visual_mutation=buyer mesh/composite/material/weapon visibility only; save_mutation=false inventory_mutation=false trade_ui_mutation=false",
        "v005_crash_guard=apply runs mesh first and leaves composite params, render refresh, material, and rebuild methods disabled by default after the 08:32 apply crash.",
        "mesh_policy=detect direct buyer.Mesh/MeshComponent, use SetSkeletalMesh only by default, and log mesh-step begin/end breadcrumbs.",
        "full_drowned_enemy_blueprint=false; BP_Mob_Drowned_Naked is donor evidence only.",
        "animation_policy=passive buyer idle by default; ABP_Drowned disabled unless explicitly enabled in config.",
        "portrait_scout=read-only UI evidence capture while the trade screen is open; no widget or trade data writes.",
        "restore_scope=current-run touched visual fields only; removing the helper returns vanilla visuals after restart.",
    }
    for _, line in ipairs(lines) do
        console_log(output_device, line)
        log_info("console-safe " .. line)
    end
    console_event("safe", { result = "printed" })
end

local function console_assets(output_device)
    local assets = load_assets()
    local lines = {
        "drowned_mesh=" .. clipped(assets.mesh),
        "drowned_material=" .. clipped(assets.material),
        "composite_default=" .. clipped(assets.composite_default),
        "body_types=" .. clipped(assets.body_types),
        "morph=" .. clipped(assets.morph),
        "preset=" .. clipped(assets.preset),
        "anim_class=" .. clipped(assets.anim_class),
    }
    for _, line in ipairs(lines) do
        console_log(output_device, line)
        log_info("console-assets " .. line)
    end
    console_event("assets", {
        mesh = is_valid(assets.mesh),
        material = is_valid(assets.material),
        composite = is_valid(assets.composite_default),
    })
end

local function queue_game_thread_action(output_device, label, fn)
    state.last_action = label
    state.last_result = "queued"
    console_log(output_device, "queued " .. label .. " on game thread")
    console_event("action-queued", { action = label })
    local function run_action()
        local ok, result = pcall(fn)
        if ok then
            state.last_result = "ok"
            log_info("console-action-complete action=" .. console_token(label) .. " result=ok")
            if type(result) == "table" then
                local parts = {}
                for key, value in pairs(result) do
                    parts[#parts + 1] = tostring(key) .. "=" .. console_token(value)
                end
                if #parts > 0 then log_info("console-action-result action=" .. console_token(label) .. " " .. table.concat(parts, " ")) end
            end
        else
            state.last_result = "failed"
            state.last_error = tostring(result)
            log_info("console-action-failed action=" .. console_token(label) .. " error=" .. tostring(result))
        end
    end
    if type(ExecuteInGameThread) == "function" then
        ExecuteInGameThread(run_action)
    else
        run_action()
    end
end

local function console_handoff(output_device)
    console_log(output_device, "Workbench handoff markers emitted. Use Logs > Copy + Prepare Analysis.")
    print_status_to_log()
    for _, line in ipairs(cockpit_lines()) do
        log_info("console-cockpit " .. line)
    end
    for _, line in ipairs(goal_lines()) do
        log_info("console-goals " .. line)
    end
    for _, line in ipairs(route_lines()) do
        log_info("console-route " .. line)
    end
    log_info("console-handoff session=" .. console_token(state.session_label)
        .. " last_command_id=" .. console_token(state.last_command_id)
        .. " last_action=" .. console_token(state.last_action)
        .. " last_result=" .. console_token(state.last_result)
        .. " last_mark=" .. console_token(state.last_mark)
        .. " touched_buyers=" .. console_token(table_count(state.touched_buyers))
        .. " last_report_buyers=" .. console_token(state.last_report_buyers)
        .. " last_apply_buyers=" .. console_token(state.last_apply_buyers)
        .. " last_apply_changes=" .. console_token(state.last_apply_changes)
        .. " last_rebuild_buyers=" .. console_token(state.last_rebuild_buyers)
        .. " last_rebuild_methods=" .. console_token(state.last_rebuild_methods)
        .. " last_ui_scout_objects=" .. console_token(state.last_ui_scout_objects)
        .. " last_restore_objects=" .. console_token(state.last_restore_objects))
    log_info("console-handoff focus=tradenetwork_drowned_visual booth_child_actor buyer_mesh direct_mesh composite rebuild_methods weapon_visibility interaction trade_ui portrait_scout stock_prices errors crashes")
    console_event("handoff", { result = "ready" })
end

local function handle_console_command(full_command, params, output_device)
    state.last_command_id = next_console_command_id()
    local command = console_param(params, 1):lower()
    local arg_start = 2
    if command == tostring(config.CONSOLE_COMMAND or "tn"):lower() then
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
            .. " touched_buyers=" .. console_token(table_count(state.touched_buyers))
            .. " last_result=" .. console_token(state.last_result))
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
    elseif command == "assets" then
        queue_game_thread_action(output_device, "assets", function() console_assets(output_device) end)
    elseif command == "report" or command == "scan" or command == "report-resources" or command == "report-food" or command == "report-animals" then
        local target = target_from_command(command, params, arg_start)
        queue_game_thread_action(output_device, "report-" .. target, function() return report_pass(target) end)
    elseif command == "apply" or command == "f9" or command == "apply-resources" or command == "apply-food" or command == "apply-animals" then
        local target = target_from_command(command, params, arg_start)
        queue_game_thread_action(output_device, "apply-" .. target, function() return apply_pass("console-" .. command, target) end)
    elseif command == "rebuild" or command == "rebuild-resources" or command == "rebuild-food" or command == "rebuild-animals" then
        local target = target_from_command(command, params, arg_start)
        queue_game_thread_action(output_device, "rebuild-" .. target, function() return rebuild_pass("console-" .. command, target) end)
    elseif command == "portrait" or command == "ui" then
        queue_game_thread_action(output_device, "portrait-scout", function() return ui_scout_pass("console-" .. command) end)
    elseif command == "restore" or command == "f11" then
        queue_game_thread_action(output_device, "restore", restore_pass)
    elseif command == "disable" or command == "f7" then
        state.apply_enabled = false
        console_log(output_device, "disabled further visual apply passes; restore remains available")
        log_info("console-disable apply_enabled=false")
        state.last_result = "disabled"
    elseif command == "enable" then
        if not state.module_enabled then
            console_log(output_device, "Drowned visual module is disabled by config; set ENABLE_DROWNED_VISUAL_MODULE=true and restart to allow apply passes")
            log_info("console-enable module_enabled=false blocked")
            state.last_result = "module-disabled"
        else
            state.apply_enabled = true
            console_log(output_device, "enabled visual apply passes")
            log_info("console-enable apply_enabled=true")
            state.last_result = "enabled"
        end
    else
        console_log(output_device, "unknown tn command: " .. tostring(command))
        log_info("console-unknown command=" .. console_token(command))
        console_help(output_device)
        state.last_result = "unknown"
    end

    console_event("command-end", { command = state.last_command, result = state.last_result })
    return true
end

local dashboard_bridge_busy = false

local dashboard_allowed_commands = {
    help = true,
    ping = true,
    cockpit = true,
    now = true,
    next = true,
    goals = true,
    goal = true,
    todo = true,
    route = true,
    plan = true,
    session = true,
    mark = true,
    handoff = true,
    status = true,
    config = true,
    safe = true,
    safety = true,
    assets = true,
    report = true,
    scan = true,
    ["report-resources"] = true,
    ["report-food"] = true,
    ["report-animals"] = true,
    apply = true,
    f9 = true,
    ["apply-resources"] = true,
    ["apply-food"] = true,
    ["apply-animals"] = true,
    rebuild = true,
    ["rebuild-resources"] = true,
    ["rebuild-food"] = true,
    ["rebuild-animals"] = true,
    portrait = true,
    ui = true,
    restore = true,
    f11 = true,
    disable = true,
    f7 = true,
    enable = true,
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
    return truncate(text, max_len or 240)
end

local function read_dashboard_envelope(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local text = f:read("*a") or ""
    f:close()
    if text == "" then return { invalid = "empty-file" } end
    if #text > config.DASHBOARD_COMMAND_MAX_BYTES then
        return { invalid = "file-too-large", size = #text }
    end
    local data = { magic = false }
    for line in text:gmatch("[^\r\n]+") do
        local trimmed = trim(line)
        if trimmed:match("^TRADENET%-DASHBOARD%-COMMAND%s+v1$") then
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
    local f = io.open(ack_path, "w")
    if not f then
        log_info("dashboard-bridge ack-failed id=" .. console_token(command_id) .. " status=" .. console_token(status))
        return false
    end
    f:write("TRADENET-DASHBOARD-ACK v1\n")
    f:write("id=" .. dashboard_field(command_id, 120) .. "\n")
    f:write("processed_at=" .. os.date("%Y-%m-%d %H:%M:%S") .. "\n")
    f:write("status=" .. dashboard_field(status, 80) .. "\n")
    f:write("command=" .. dashboard_field(command, 120) .. "\n")
    f:write("message=" .. dashboard_field(message, 240) .. "\n")
    f:write("last_command_id=" .. dashboard_field(state.last_command_id, 120) .. "\n")
    f:write("last_result=" .. dashboard_field(state.last_result, 240) .. "\n")
    local count = math.min(#(output_lines or {}), 12)
    f:write("output_count=" .. tostring(count) .. "\n")
    for index = 1, count do
        f:write("output_" .. tostring(index) .. "=" .. dashboard_field(output_lines[index], 240) .. "\n")
    end
    f:close()
    return true
end

local function dashboard_output_device()
    return {
        lines = {},
        Log = function(self, line)
            self.lines[#self.lines + 1] = tostring(line or "")
        end,
    }
end

local function split_dashboard_args(args)
    local out = {}
    for token in tostring(args or ""):gmatch("%S+") do
        out[#out + 1] = token
    end
    return out
end

local function validate_dashboard_command(command, args)
    local cmd = tostring(command or ""):lower()
    if cmd == tostring(config.CONSOLE_COMMAND or "tn"):lower() then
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
    local display_command = trim("tn " .. command .. (args ~= "" and (" " .. args) or ""))

    if envelope.invalid then
        state.last_dashboard_command_id = command_id
        state.last_dashboard_command = display_command ~= "tn" and display_command or "<invalid>"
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
    if not config.ENABLE_DASHBOARD_COMMAND_BRIDGE then
        state.dashboard_bridge_status = "disabled"
        return
    end
    if type(ExecuteWithDelay) ~= "function" then
        state.dashboard_bridge_status = "unavailable-no-delay"
        log_info("dashboard-bridge unavailable reason=ExecuteWithDelay-missing")
        return
    end
    local ok, err = pcall(function()
        ExecuteWithDelay(delay_ms or config.DASHBOARD_COMMAND_POLL_MS, function()
            if dashboard_bridge_busy then
                schedule_dashboard_bridge_poll(config.DASHBOARD_COMMAND_POLL_MS)
                return
            end
            dashboard_bridge_busy = true
            local poll_ok, poll_err = pcall(process_dashboard_bridge_command)
            if not poll_ok then
                state.last_dashboard_result = "poll-failed:" .. tostring(poll_err)
                log_info("dashboard-bridge poll-failed error=" .. tostring(poll_err))
            end
            dashboard_bridge_busy = false
            schedule_dashboard_bridge_poll(config.DASHBOARD_COMMAND_POLL_MS)
        end)
    end)
    if not ok then
        state.dashboard_bridge_status = "failed"
        log_info("dashboard-bridge schedule-failed error=" .. tostring(err))
    end
end

local function start_dashboard_bridge()
    if not config.ENABLE_DASHBOARD_COMMAND_BRIDGE then
        state.dashboard_bridge_status = "disabled"
        return
    end
    state.dashboard_command_file, state.dashboard_ack_file = dashboard_bridge_paths()
    state.dashboard_bridge_status = "watching"
    log_info("dashboard-bridge watching command_file=" .. state.dashboard_command_file
        .. " ack_file=" .. state.dashboard_ack_file
        .. " poll_ms=" .. tostring(config.DASHBOARD_COMMAND_POLL_MS)
        .. " allowed=help,ping,cockpit,goals,route,session,mark,handoff,status,config,safe,assets,report,report-resources,report-food,report-animals,apply,apply-resources,apply-food,apply-animals,rebuild,rebuild-resources,rebuild-food,rebuild-animals,portrait,ui,restore,disable,enable")
    schedule_dashboard_bridge_poll(config.DASHBOARD_COMMAND_POLL_MS)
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
    local command_name = config.CONSOLE_COMMAND ~= "" and config.CONSOLE_COMMAND or "tn"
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

local function run_guarded(label, fn)
    local ok, err = pcall(function()
        if type(ExecuteInGameThread) == "function" then
            ExecuteInGameThread(function()
                local inner_ok, inner_err = pcall(fn)
                if not inner_ok then
                    log_line(string.format("%s warning %s failed: %s", LOG_PREFIX, label, clipped(inner_err)))
                end
            end)
        else
            fn()
        end
    end)
    if not ok then
        log_line(string.format("%s warning %s dispatch failed: %s", LOG_PREFIX, label, clipped(err)))
    end
end

local function schedule_startup_apply()
    if not config.APPLY_ON_STARTUP then return end
    if type(ExecuteWithDelay) == "function" then
        ExecuteWithDelay(config.STARTUP_DELAY_MS, function()
            run_guarded("startup-apply", function() apply_pass("startup") end)
        end)
    else
        run_guarded("startup-apply", function() apply_pass("startup-no-delay") end)
    end
end

load_config()
open_file_log()
register_console_interface()
start_dashboard_bridge()

local apply_key = key_lookup[string.upper(config.APPLY_KEY or "F9")] or Key.F9
local report_key = key_lookup[string.upper(config.REPORT_KEY or "F10")] or Key.F10
local restore_key = key_lookup[string.upper(config.RESTORE_KEY or "F11")] or Key.F11
local disable_key = key_lookup[string.upper(config.DISABLE_KEY or "F7")] or Key.F7
local console_status_key = key_lookup[string.upper(config.CONSOLE_STATUS_KEY or "F8")] or Key.F8

RegisterKeyBind(apply_key, function()
    run_guarded("apply-key", function() apply_pass("manual-key") end)
end)

RegisterKeyBind(report_key, function()
    run_guarded("report-key", report_pass)
end)

RegisterKeyBind(restore_key, function()
    run_guarded("restore-key", restore_pass)
end)

RegisterKeyBind(disable_key, function()
    state.apply_enabled = false
    log_line(string.format("%s disabled further visual apply passes via %s; restore key remains available", LOG_PREFIX, config.DISABLE_KEY))
end)

RegisterKeyBind(console_status_key, function()
    run_guarded("console-status-key", print_status_to_log)
end)

schedule_startup_apply()

log_info(string.format(
    "%s loaded. %s applies drowned buyer visuals, %s reports booth/buyer state, %s restores touched visuals, %s disables further apply passes, %s logs console status. console_command=%s dashboard_bridge=%s moduleEnabled=%s startupApply=%s drownedAnimClass=%s directMesh=%s nativeMeshSetter=%s compositeParams=%s renderRefresh=%s rebuild=%s portraitScout=true",
    MOD_VERSION,
    config.APPLY_KEY,
    config.REPORT_KEY,
    config.RESTORE_KEY,
    config.DISABLE_KEY,
    config.CONSOLE_STATUS_KEY,
    config.CONSOLE_COMMAND,
    state.dashboard_bridge_status,
    tostring(config.ENABLE_DROWNED_VISUAL_MODULE),
    tostring(config.APPLY_ON_STARTUP),
    tostring(config.USE_DROWNED_ANIM_CLASS),
    tostring(config.APPLY_DIRECT_MESH),
    tostring(config.USE_NATIVE_MESH_SETTER),
    tostring(config.APPLY_COMPOSITE_PARAMS),
    tostring(config.ALLOW_RENDER_REFRESH),
    tostring(config.TRY_COMPOSITE_REBUILD)
))
