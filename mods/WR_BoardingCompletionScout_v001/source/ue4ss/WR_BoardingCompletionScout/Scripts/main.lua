local MOD_NAME = "WR_BoardingCompletionScout"
local MOD_VERSION = "v004-reward-hook-scout"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    LOG_LEVEL = "info",
    ARM_KEY = "F9",
    SNAPSHOT_KEY = "F10",
    CLASS_HUNT_KEY = "F8",
    WINDOW_SECONDS = "45",
    SNAPSHOT_DELAYS_MS = "0,3000,10000,25000",
    MAX_OBJECTS_PER_CLASS = "12",
    MAX_REPORTS_PER_SNAPSHOT = "80",
    MAX_FIELDS_PER_OBJECT = "28",
    MAX_TEXTBLOCKS = "300",
    MAX_TEXT_REPORTS = "20",
    MAX_CLASS_HUNT_CLASSES = "20000",
    MAX_CLASS_HUNT_RESULTS = "350",
    ENABLE_FIELD_PROBE = "false",
    ENABLE_TEXT_PROBE = "false",
    ENABLE_REWARD_HOOKS = "true",
    MAX_HOOK_PARAMS = "6",
    ENABLE_FILE_LOG = "true",
    SCAN_CLASSES = "GA_PlayerControlledBoarding_C,R5PlayerControlledBoardingAbility,R5BoardingParams,R5BoardingChestParams,R5ScenarioComponent,R5ScenarioEventComponent,R5DefaultInventoryVM,R5BLInventoryView,R5BLPlayerView,R5DataKeeperForClientCoop,BP_AIShip_Ketch_BlackbeardLeader_C,BP_AIShip_Ketch_Blackbeard_C,BP_AIShip_Cutter_Blackbeard_C,BP_AIShip_Brig_BlackbeardLeader_C",
}

local key_lookup = {
    F1 = Key.F1, F2 = Key.F2, F3 = Key.F3, F4 = Key.F4,
    F5 = Key.F5, F6 = Key.F6, F7 = Key.F7, F8 = Key.F8,
    F9 = Key.F9, F10 = Key.F10, F11 = Key.F11,
}

local state = {
    window_id = 0,
    snapshots = 0,
    class_hunts = 0,
    hook_calls = 0,
    hook_errors = 0,
    hooks_registered = 0,
    hooks_failed = 0,
    window_active = false,
    window_end_time = 0,
}

local name_patterns = {
    "boarding", "board", "reward", "loot", "grant", "give", "inventory",
    "piastre", "coin", "scenario", "quest", "objective", "kill", "crew",
    "winner", "loser", "battle", "ship", "hauler", "chest", "blackbeard",
    "corruption", "potion",
}

local class_hunt_patterns = {
    "boarding", "reward", "loot", "grant", "give", "inventory", "piastre",
    "coin", "scenario", "quest", "objective", "kill", "crew", "winner",
    "loser", "battle", "ship", "hauler", "chest", "blackbeard", "corruption",
    "potion", "complete", "completion", "finish", "finished", "additem",
    "add_item", "add item", "giveitem", "give_item", "give item",
}

local field_names = {
    "Reward", "Rewards", "RewardData", "RewardDatas", "RewardItem", "RewardItems",
    "Loot", "LootTable", "LootTables", "LootData", "LootDataArray", "ChestDataArray",
    "Item", "Items", "ItemData", "ItemDefinition", "ItemDef", "DataId", "DataID",
    "Amount", "Count", "Quantity", "Value", "Min", "Max", "MinAmount", "MaxAmount",
    "Piastre", "Money", "Currency", "Inventory", "InventoryComponent",
    "Objective", "Objectives", "Quest", "Scenario", "ScenarioParams",
    "Kill", "Kills", "Killed", "KillCount", "Crew", "Target", "TargetCount",
    "Required", "Progress", "Current", "Total", "Level", "Ship", "ShipClass",
    "Faction", "Team", "Instigator", "Victim", "BoardingWinnerGE", "BoardingLoserGE",
    "BoardingBattleEndDelay", "BoardingBattleStartDelay", "BoardingParticipantFsmTag",
    "Text", "Content", "Label", "DisplayName", "Name",
}

local function trim(value)
    return tostring(value or ""):match("^%s*(.-)%s*$") or ""
end

local function split_csv(value)
    local out = {}
    for part in tostring(value or ""):gmatch("[^,]+") do
        local item = trim(part)
        if item ~= "" then
            out[#out + 1] = item
        end
    end
    return out
end

local function script_dir()
    local source = debug.getinfo(1, "S").source or ""
    local path = source:gsub("^@", "")
    return path:match("^(.*[\\/])") or ""
end

local function load_config()
    local path = script_dir() .. "config.txt"
    local file = io.open(path, "r")
    if not file then
        return
    end

    for line in file:lines() do
        local clean = line:gsub("#.*$", "")
        local key, value = clean:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if key and value ~= nil and config[key] ~= nil then
            config[key] = value
        end
    end

    file:close()
end

local function to_int(value, fallback)
    local number = tonumber(value)
    if number == nil then
        return fallback
    end
    return math.floor(number)
end

local function config_bool(key, fallback)
    local value = config[key]
    if value == nil then
        return fallback
    end
    local lowered = string.lower(trim(value))
    if lowered == "true" or lowered == "1" or lowered == "yes" or lowered == "on" then
        return true
    end
    if lowered == "false" or lowered == "0" or lowered == "no" or lowered == "off" then
        return false
    end
    return fallback
end

local log_file_handle = nil

local function open_log_file()
    if not config_bool("ENABLE_FILE_LOG", true) then return end
    local log_path = script_dir() .. MOD_NAME .. ".log"
    local handle, err = io.open(log_path, "a")
    if handle then
        log_file_handle = handle
        handle:write(string.format("\n--- %s %s session started %s ---\n", MOD_NAME, MOD_VERSION, os.date("%Y-%m-%d %H:%M:%S")))
        handle:flush()
    end
end

local function log_info(message)
    local line = string.format("%s %s", LOG_PREFIX, message)
    print(line)
    if log_file_handle then
        log_file_handle:write(string.format("[%s] %s\n", os.date("%H:%M:%S"), message))
        log_file_handle:flush()
    end
end

local function safe_call(fn, ...)
    return pcall(fn, ...)
end

local function safe_name(obj)
    if obj == nil then
        return "<nil>"
    end
    local ok, value = safe_call(function()
        if obj.GetFName then
            return tostring(obj:GetFName())
        end
        if obj.GetName then
            return tostring(obj:GetName())
        end
        return tostring(obj)
    end)
    if ok and value then
        return value
    end
    return "<name-error>"
end

local function safe_full_name(obj)
    if obj == nil then
        return "<nil>"
    end
    local ok, value = safe_call(function()
        if obj.GetFullName then
            return tostring(obj:GetFullName())
        end
        return tostring(obj)
    end)
    if ok and value then
        return value
    end
    return safe_name(obj)
end

local function safe_class_name(obj)
    if obj == nil then
        return "<nil>"
    end
    local ok, value = safe_call(function()
        if obj.GetClass then
            return safe_name(obj:GetClass())
        end
        return "<unknown-class>"
    end)
    if ok and value then
        return value
    end
    return "<class-error>"
end

local function text_contains_pattern(text)
    local lowered = string.lower(tostring(text or ""))
    for _, pattern in ipairs(name_patterns) do
        if lowered:find(pattern, 1, true) then
            return true
        end
    end
    return false
end

local function class_hunt_contains_pattern(text)
    local lowered = string.lower(tostring(text or ""))
    for _, pattern in ipairs(class_hunt_patterns) do
        if lowered:find(pattern, 1, true) then
            return true
        end
    end
    return false
end

local function describe_value(value)
    if value == nil then
        return nil
    end

    local value_type = type(value)
    if value_type == "number" or value_type == "boolean" or value_type == "string" then
        return tostring(value)
    end

    if value_type == "userdata" or value_type == "table" then
        local ok_text, text = safe_call(function()
            if value.ToString then
                return tostring(value:ToString())
            end
            return nil
        end)
        if ok_text and text and text ~= "" then
            return text
        end

        return safe_full_name(value)
    end

    return tostring(value)
end

local function try_field(obj, field_name)
    if obj == nil then
        return nil
    end

    local ok_direct, value = safe_call(function()
        return obj[field_name]
    end)
    if ok_direct and value ~= nil then
        return value
    end

    local getter_name = "Get" .. field_name
    local ok_getter, getter_value = safe_call(function()
        if obj[getter_name] then
            return obj[getter_name](obj)
        end
        return nil
    end)
    if ok_getter and getter_value ~= nil then
        return getter_value
    end

    return nil
end

local function array_count(value)
    if value == nil then
        return nil
    end
    local ok, count = safe_call(function()
        if value.Num then
            return value:Num()
        end
        return nil
    end)
    if ok and count ~= nil then
        return tonumber(count)
    end
    return nil
end

local function array_item(value, index)
    local ok, item = safe_call(function()
        if value.Get then
            return value:Get(index)
        end
        return value[index + 1]
    end)
    if ok then
        return item
    end
    return nil
end

local function dump_object(label, obj, report)
    if obj == nil or report.count >= report.max then
        return
    end

    local full_name = safe_full_name(obj)
    local class_name = safe_class_name(obj)
    if not text_contains_pattern(full_name .. " " .. class_name) then
        return
    end

    report.count = report.count + 1
    log_info(string.format("boarding-object snapshot=%s class=%s name=%s", label, class_name, full_name))

    if not config_bool("ENABLE_FIELD_PROBE", false) then
        return
    end

    local fields_logged = 0
    local max_fields = to_int(config.MAX_FIELDS_PER_OBJECT, 28)
    for _, field_name in ipairs(field_names) do
        if fields_logged >= max_fields then
            return
        end

        local value = try_field(obj, field_name)
        if value ~= nil then
            local count = array_count(value)
            if count ~= nil then
                log_info(string.format("boarding-field snapshot=%s object=%s field=%s array_count=%s", label, safe_name(obj), field_name, tostring(count)))
                for i = 0, math.min(count - 1, 2) do
                    local item = array_item(value, i)
                    log_info(string.format("boarding-field-item snapshot=%s object=%s field=%s index=%d value=%s", label, safe_name(obj), field_name, i, describe_value(item) or "<nil>"))
                end
            else
                log_info(string.format("boarding-field snapshot=%s object=%s field=%s value=%s", label, safe_name(obj), field_name, describe_value(value) or "<nil>"))
            end
            fields_logged = fields_logged + 1
        end
    end
end

local function scan_class(class_name, label, report)
    local ok, objects = safe_call(FindAllOf, class_name)
    if not ok or objects == nil then
        log_info(string.format("boarding-scan-unavailable snapshot=%s class=%s", label, class_name))
        return
    end

    local scanned = 0
    local max_objects = to_int(config.MAX_OBJECTS_PER_CLASS, 40)
    for _, obj in pairs(objects) do
        scanned = scanned + 1
        if scanned > max_objects or report.count >= report.max then
            break
        end
        dump_object(label, obj, report)
    end
end

local function read_textblock_text(widget)
    local ok_text, text = safe_call(function()
        if widget.GetText then
            return widget:GetText()
        end
        return nil
    end)
    if ok_text and text ~= nil then
        local described = describe_value(text)
        if described and described ~= "" then
            return described
        end
    end

    local text_field = try_field(widget, "Text")
    if text_field ~= nil then
        return describe_value(text_field)
    end

    return nil
end

local function scan_textblocks(label, report)
    local ok, widgets = safe_call(FindAllOf, "TextBlock")
    if not ok or widgets == nil then
        log_info(string.format("boarding-text-unavailable snapshot=%s", label))
        return
    end

    local scanned = 0
    local matched = 0
    local max_scan = to_int(config.MAX_TEXTBLOCKS, 1400)
    local max_report = to_int(config.MAX_TEXT_REPORTS, 60)

    for _, widget in pairs(widgets) do
        scanned = scanned + 1
        if scanned > max_scan or matched >= max_report or report.count >= report.max then
            break
        end

        local text = read_textblock_text(widget)
        local full_name = safe_full_name(widget)
        if text and (text_contains_pattern(text) or text:find("/") or text_contains_pattern(full_name)) then
            matched = matched + 1
            report.count = report.count + 1
            log_info(string.format("boarding-text snapshot=%s widget=%s text=%s", label, full_name, text))
        end
    end
end

local function snapshot(reason)
    state.snapshots = state.snapshots + 1
    local label = string.format("%03d-%s", state.snapshots, reason)
    local report = {
        count = 0,
        max = to_int(config.MAX_REPORTS_PER_SNAPSHOT, 160),
    }

    log_info(string.format("boarding-snapshot begin label=%s window_id=%d", label, state.window_id))

    for _, class_name in ipairs(split_csv(config.SCAN_CLASSES)) do
        if report.count >= report.max then
            break
        end
        scan_class(class_name, label, report)
    end

    if report.count < report.max and config_bool("ENABLE_TEXT_PROBE", false) then
        scan_textblocks(label, report)
    end

    log_info(string.format("boarding-snapshot end label=%s reports=%d", label, report.count))
end

local function get_time_ms()
    local ok, val = safe_call(function()
        return os.clock() * 1000
    end)
    if ok and val then return val end
    return 0
end

local function schedule_snapshot(window_id, delay_ms)
    ExecuteWithDelay(delay_ms, function()
        if window_id ~= state.window_id then
            return
        end
        snapshot("armed-" .. tostring(delay_ms) .. "ms")
    end)
end

local function arm_window()
    state.window_id = state.window_id + 1
    local window_id = state.window_id
    local window_seconds = to_int(config.WINDOW_SECONDS, 45)
    state.window_active = true
    state.window_end_time = get_time_ms() + (window_seconds * 1000)
    log_info(string.format("boarding-completion-scout armed window_id=%d seconds=%d hooks_registered=%d hook_calls_so_far=%d", window_id, window_seconds, state.hooks_registered, state.hook_calls))

    for _, delay_text in ipairs(split_csv(config.SNAPSHOT_DELAYS_MS)) do
        schedule_snapshot(window_id, to_int(delay_text, 0))
    end

    -- Schedule window close + summary
    ExecuteWithDelay(window_seconds * 1000, function()
        if window_id ~= state.window_id then
            return
        end
        state.window_active = false
        log_info(string.format("boarding-hook-window closed window_id=%d hook_calls=%d hook_errors=%d", window_id, state.hook_calls, state.hook_errors))
    end)
end

local function function_matches(class_name, func_name)
    return class_hunt_contains_pattern(class_name) or class_hunt_contains_pattern(func_name)
end

local function class_hunt()
    state.class_hunts = state.class_hunts + 1
    local max_classes = to_int(config.MAX_CLASS_HUNT_CLASSES, 20000)
    local max_results = to_int(config.MAX_CLASS_HUNT_RESULTS, 350)
    local result_count = 0

    log_info(string.format("boarding-class-hunt begin run=%d", state.class_hunts))

    local ok_find, classes = safe_call(FindObjects, max_classes, "Class", nil, nil, nil, false)
    if not ok_find or classes == nil then
        ok_find, classes = safe_call(FindAllOf, "Class")
    end
    if not ok_find or classes == nil then
        log_info("boarding-class-hunt unavailable")
        return
    end

    for _, klass in pairs(classes) do
        if result_count >= max_results then
            break
        end

        local class_name = safe_full_name(klass)
        if class_hunt_contains_pattern(class_name) then
            result_count = result_count + 1
            log_info(string.format("boarding-class-candidate class=%s", class_name))
        end

        local ok_funcs = safe_call(function()
            if klass.ForEachFunction then
                klass:ForEachFunction(function(func)
                    if result_count >= max_results then
                        return
                    end
                    local func_name = safe_name(func)
                    if function_matches(class_name, func_name) then
                        result_count = result_count + 1
                        log_info(string.format("boarding-class-func class=%s function=%s full=%s", class_name, func_name, safe_full_name(func)))
                    end
                end)
            end
        end)

        if not ok_funcs and class_hunt_contains_pattern(class_name) then
            log_info(string.format("boarding-class-functions-unreadable class=%s", class_name))
        end
    end

    log_info(string.format("boarding-class-hunt end run=%d results=%d", state.class_hunts, result_count))
end

-- v004 reward hook candidates from v003 98 class hunt results.
-- These are the strong scenario-end/event and inventory reward business rules.
-- Each entry is { class_path, function_name } for RegisterHook.
-- RegisterHook wants "/Script/ModuleName.ClassName:FunctionName" or just
-- "ClassName:FunctionName" depending on UE4SS version; we try both forms.
local reward_hook_candidates = {
    { path = "/Script/R5.R5ScenarioEventComponent:CallEventByTag",        short = "R5ScenarioEventComponent:CallEventByTag" },
    { path = "/Script/R5.R5ScenarioGraph:EndScenario",                    short = "R5ScenarioGraph:EndScenario" },
    { path = "/Script/R5.R5ScenarioExecutor:OnScenarioEnd__DelegateSignature", short = "R5ScenarioExecutor:OnScenarioEnd__DelegateSignature" },
    { path = "/Script/R5.R5ScenarioNode:OnEnd",                           short = "R5ScenarioNode:OnEnd" },
    { path = "/Script/R5.R5ScenarioGraphNodeTask:EndTask",                short = "R5ScenarioGraphNodeTask:EndTask" },
    { path = "/Script/R5.R5BLScenario_ChangeScenarioCrewHeadcountRule:ExecuteRule", short = "R5BLScenario_ChangeScenarioCrewHeadcountRule:ExecuteRule" },
    { path = "/Script/R5.R5BLScenario_UpdateValueRule:ExecuteRule",       short = "R5BLScenario_UpdateValueRule:ExecuteRule" },
    { path = "/Script/R5.R5BLInventory_ApplyRewardFromLootTableRule:ExecuteRule", short = "R5BLInventory_ApplyRewardFromLootTableRule:ExecuteRule" },
    { path = "/Script/R5.R5BLInventory_AddItemsRule:ExecuteRule",         short = "R5BLInventory_AddItemsRule:ExecuteRule" },
    { path = "/Script/R5.R5BLChest_AddPersonalRewardRule:ExecuteRule",    short = "R5BLChest_AddPersonalRewardRule:ExecuteRule" },
    { path = "/Script/R5.R5BLChest_AddSharedRewardRule:ExecuteRule",      short = "R5BLChest_AddSharedRewardRule:ExecuteRule" },
}

local function is_window_active()
    if not state.window_active then return false end
    if get_time_ms() > state.window_end_time then
        state.window_active = false
        return false
    end
    return true
end

local function safe_param_summary(context, param, index)
    local ok, summary = safe_call(function()
        if param == nil then return "<nil>" end
        local t = type(param)
        if t == "number" or t == "boolean" or t == "string" then
            return tostring(param)
        end
        if t == "userdata" or t == "table" then
            local full = safe_full_name(param)
            local cls = safe_class_name(param)
            return string.format("class=%s name=%s", cls, full)
        end
        return string.format("type=%s", t)
    end)
    if ok and summary then return summary end
    return "<param-error>"
end

local function on_reward_hook_fire(hook_label, context, ...)
    state.hook_calls = state.hook_calls + 1

    -- Always log the hook fire, but only log params during the armed window
    local in_window = is_window_active()
    local window_tag = in_window and "armed" or "passive"

    log_info(string.format("boarding-hook fire hook=%s window=%s total_calls=%d context=%s",
        hook_label, window_tag, state.hook_calls, safe_full_name(context)))

    if not in_window then return end

    -- Log safe param summaries during armed window only
    local max_params = to_int(config.MAX_HOOK_PARAMS, 6)
    local params = {...}
    local param_count = math.min(#params, max_params)

    for i = 1, param_count do
        local ok, _ = safe_call(function()
            local summary = safe_param_summary(context, params[i], i)
            log_info(string.format("boarding-hook-param hook=%s index=%d summary=%s", hook_label, i, summary))
        end)
        if not ok then
            state.hook_errors = state.hook_errors + 1
            log_info(string.format("boarding-hook-param hook=%s index=%d error=unreadable", hook_label, i))
        end
    end
end

local function register_reward_hooks()
    if not config_bool("ENABLE_REWARD_HOOKS", true) then
        log_info("boarding-reward-hooks disabled by config")
        return
    end

    for _, candidate in ipairs(reward_hook_candidates) do
        local registered = false

        -- Try full path first
        local ok_full = safe_call(function()
            RegisterHook(candidate.path, function(context, ...)
                safe_call(on_reward_hook_fire, candidate.short, context, ...)
            end)
            registered = true
        end)

        -- Try short form if full path failed
        if not registered then
            local ok_short = safe_call(function()
                RegisterHook(candidate.short, function(context, ...)
                    safe_call(on_reward_hook_fire, candidate.short, context, ...)
                end)
                registered = true
            end)
        end

        if registered then
            state.hooks_registered = state.hooks_registered + 1
            log_info(string.format("boarding-hook registered hook=%s", candidate.short))
        else
            state.hooks_failed = state.hooks_failed + 1
            log_info(string.format("boarding-hook failed hook=%s", candidate.short))
        end
    end

    log_info(string.format("boarding-reward-hooks summary registered=%d failed=%d", state.hooks_registered, state.hooks_failed))
end

load_config()
open_log_file()

local arm_key = key_lookup[string.upper(config.ARM_KEY or "F9")] or Key.F9
local snapshot_key = key_lookup[string.upper(config.SNAPSHOT_KEY or "F10")] or Key.F10
local class_hunt_key = key_lookup[string.upper(config.CLASS_HUNT_KEY or "F8")] or Key.F8

RegisterKeyBind(arm_key, function()
    ExecuteInGameThread(function()
        arm_window()
    end)
end)

RegisterKeyBind(snapshot_key, function()
    ExecuteInGameThread(function()
        snapshot("manual")
    end)
end)

RegisterKeyBind(class_hunt_key, function()
    ExecuteInGameThread(function()
        class_hunt()
    end)
end)

register_reward_hooks()

log_info(MOD_VERSION .. " loaded. F9 arms boarding capture + hook window; F10 snapshots now; F8 searches loaded boarding/reward classes. Reward hooks " .. (config_bool("ENABLE_REWARD_HOOKS", true) and "active" or "disabled") .. " (registered=" .. tostring(state.hooks_registered) .. " failed=" .. tostring(state.hooks_failed) .. "). Read-only scout.")
