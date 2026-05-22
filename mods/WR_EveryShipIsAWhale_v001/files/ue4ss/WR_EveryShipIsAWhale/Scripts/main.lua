local MOD_NAME = "WR_EveryShipIsAWhale"
local MOD_VERSION = "v015-reward-grant-path-disabled"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    MULTIPLIER = "10",
    POLL_MS = "500",
    ENABLE_REWARD_GRANT_PATH = "false",
    ARM_KEY = "F9",
    DISCOVER_KEY = "F11",
    ENABLE_FILE_LOG = "true",
    BOARDING_WINDOW_SECONDS = "120",
    MAX_SCAN_ITEMS = "250",
    ENABLE_CONSOLE_INTERFACE = "true",
    CONSOLE_COMMAND = "whale",
    CONSOLE_STATUS_KEY = "F10",
    ENABLE_DASHBOARD_COMMAND_BRIDGE = "true",
    DASHBOARD_COMMAND_FILE = "dashboard-command.txt",
    DASHBOARD_ACK_FILE = "dashboard-command-ack.txt",
    DASHBOARD_COMMAND_POLL_MS = "1000",
    DASHBOARD_COMMAND_MAX_BYTES = "4096",
    ENABLE_DEEP_DISCOVERY = "false",
    ENABLE_STATIC_PIASTRE_LOOKUP = "false",
    ENABLE_UI_CURRENCY_SCOUT = "false",
    UI_CURRENCY_CLASSES = "TextBlock",
    UI_CURRENCY_TEXT_FILTER = "piastre,guinea",
    UI_CURRENCY_PATH_FILTER = "currency,coin,inventory,tooltip,amount,wallet,money,txt_amount",
    MAX_UI_CURRENCY_OBJECTS = "900",
    MAX_UI_CURRENCY_REPORTS = "8",
    ENABLE_GUARDED_UI_CURRENCY_CORRELATION = "true",
    UI_CURRENCY_TARGET_TEXT_FILTER = "piastre,guinea",
    UI_CURRENCY_TOOLTIP_PATH_FILTER = "wbp_tooltip_item,txt_itemname,txt_amount",
    UI_CURRENCY_AMOUNT_NAME_FILTER = "itemamount,txt_itemamount,txt_amount,amount,count,quantity,stack",
    UI_CURRENCY_AMOUNT_PATH_FILTER = "wbp_inventoryslot,inventoryslot,wbp_inventory_item,inventory_item,wbp_virtualslot,actionring,slot,item,backpack,storage,chest,container",
    UI_CURRENCY_AMOUNT_EXCLUDE_PATH_FILTER = "tooltip,wbp_tooltip_item,price,cost,trade,vendor,recipe,craft,level,shortcut,keyname,mapmarker,poi,minimap,navigation",
    UI_CURRENCY_VALUE_MIN = "1",
    UI_CURRENCY_VALUE_MAX = "9999",
    MAX_UI_CURRENCY_GUARDED_CANDIDATES = "1",
    ENABLE_CHARACTER_EDITOR_CURRENCY_HINTS = "true",
    ENABLE_CURRENCY_LORE_STATE_BRIDGE = "true",
    CURRENCY_LORE_PROVIDER_MOD = "PirateTreasureDelusion",
    CURRENCY_LORE_STATE_FILE = "CurrencyLoreMarketState.txt",
    CURRENCY_LORE_STATE = "rareOffering",
    CURRENCY_LORE_OFFERING_NAME = "Every ship is a Whale",
    CURRENCY_LORE_MESSAGE = "Every ship is a whale until sunrise.",
    CURRENCY_LORE_TIME_REMAINING = "until sunrise",
}

local key_lookup = {
    F1 = Key.F1, F2 = Key.F2, F3 = Key.F3, F4 = Key.F4,
    F5 = Key.F5, F6 = Key.F6, F7 = Key.F7, F8 = Key.F8,
    F9 = Key.F9, F10 = Key.F10, F11 = Key.F11,
}

local state = {
    armed = false,
    arm_time = 0,
    baseline_piastre = 0,
    last_known_piastre = 0,
    total_bonus_granted = 0,
    grant_count = 0,
    piastre_slots = {},
    tracked_slot = nil,
    discovery_ran = false,
    loaded_at = os.date("%Y-%m-%d %H:%M:%S"),
    console_status = "not-registered",
    console_sequence = 0,
    session_label = "default",
    last_command_id = "",
    last_command = "",
    last_mark = "",
    last_action = "loaded",
    last_result = "ready",
    last_error = "",
    dashboard_bridge_status = "not-started",
    dashboard_command_file = "",
    dashboard_ack_file = "",
    last_dashboard_command_id = "",
    last_dashboard_command = "",
    last_dashboard_result = "",
    last_dashboard_poll_time = "",
    last_ui_currency_matches = 0,
    last_ui_currency_reports = 0,
    last_ui_currency_guard_result = "not-run",
    last_ui_currency_guarded_candidates = 0,
    currency_lore_bridge_status = "not-run",
    currency_lore_state_path = "",
    last_currency_lore_result = "",
    reward_grant_path_status = "disabled",
}

local PIASTRE_TARGET = {
    name = "Piastre",
    slug = "did_misc_coinpiastre_t02",
    key = "DA_DID_Misc_CoinPiastre_T02",
    tag = "ItemData.Misc.CoinPiastre.T02",
    path = "/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02",
    icon = "T_ItemIcon_Loot_T02_CoinPiastre_01",
    preferred_module = "Inventory.Module.Default",
}

local GUINEA_TARGET = {
    name = "Guinea",
    slug = "did_misc_coinguinea_t03",
    key = "DA_DID_Misc_CoinGuinea_T03",
    tag = "ItemData.Misc.CoinGuinea.T03",
    path = "/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03.DA_DID_Misc_CoinGuinea_T03",
    icon = "T_ItemIcon_Loot_T02_CoinGuinea_01",
}

local PIASTRE_IDENTIFIERS = {
    "coinpiastre",
    "did_misc_coinpiastre_t02",
    "da_did_misc_coinpiastre_t02",
    "itemdata.misc.coinpiastre.t02",
    "t_itemicon_loot_t02_coinpiastre_01",
    "/r5businessrules/inventoryitems/defaultitems/misc/da_did_misc_coinpiastre_t02.da_did_misc_coinpiastre_t02",
}

local INV_CLASSES = {
    "R5InventoryComponent", "InventoryComponent",
    "R5PlayerInventoryComponent", "R5ShipInventoryComponent",
    "R5BLInventoryView", "R5DefaultInventoryVM",
    "R5PlayerState", "R5GameState",
}

local SAFE_DISCOVERY_CLASSES = {
    "R5BLInventoryView", "R5DefaultInventoryVM",
    "R5PlayerState", "R5GameState",
}

local ARRAY_PROPS = {
    "Items", "Slots", "InventorySlots", "ItemSlots",
    "Modules", "Containers", "ItemArray", "StoredItems",
    "ItemList", "InventoryItems", "ReplicatedItems",
}

local COUNT_PROPS = {
    "Count", "count",
    "StackCount", "stackCount", "Stack", "stack",
    "Quantity", "quantity",
    "Amount", "amount",
    "NumItems", "numItems",
}

local ITEM_PROPS = {
    "ItemDefinition", "itemDefinition",
    "ItemData", "itemData",
    "ItemParams", "itemParams",
    "Item", "item",
    "DataId", "dataId", "DataID", "dataID",
    "Definition", "definition",
    "ItemDef", "itemDef",
    "ItemAsset", "itemAsset",
    "Data", "data",
    "Asset", "asset",
    "RowName", "rowName",
    "Slug", "slug",
    "ItemTag", "itemTag",
    "ItemKey", "itemKey",
    "ItemName", "itemName",
}

local ITEM_REF_PATHS = {
    { "Item", "ItemParams" },
    { "Item", "itemParams" },
    { "item", "ItemParams" },
    { "item", "itemParams" },
    { "Item", "ItemTag" },
    { "Item", "itemTag" },
    { "item", "ItemTag" },
    { "item", "itemTag" },
    { "Item", "ItemKey" },
    { "Item", "itemKey" },
    { "item", "ItemKey" },
    { "item", "itemKey" },
}

-- ============================================================
-- Utilities
-- ============================================================

local function trim(s)
    return tostring(s or ""):match("^%s*(.-)%s*$") or ""
end

local function script_dir()
    local src = debug.getinfo(1, "S").source or ""
    return src:gsub("^@", ""):match("^(.*[\\/])") or ""
end

local function load_config()
    local path = script_dir() .. "config.txt"
    local f = io.open(path, "r")
    if not f then return end
    for line in f:lines() do
        local clean = line:gsub("#.*$", "")
        local k, v = clean:match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if k and v and config[k] ~= nil then config[k] = v end
    end
    f:close()
end

local function bool_enabled(value, fb)
    local v = string.lower(trim(value or ""))
    if v == "true" or v == "1" or v == "yes" or v == "on" then return true end
    if v == "false" or v == "0" or v == "no" or v == "off" then return false end
    return fb
end

local function config_bool(k, fb)
    return bool_enabled(config[k], fb)
end

local function safe_call(fn, ...)
    return pcall(fn, ...)
end

local function safe_number(value)
    local ok, result = pcall(tonumber, value)
    if ok and type(result) == "number" and result == result
        and result ~= math.huge and result ~= -math.huge then
        return result
    end
    return nil
end

local function to_int(v, fb)
    return math.floor(safe_number(v) or fb)
end

local function truncate(value, max_len)
    local text = tostring(value or "")
    max_len = max_len or 240
    if #text > max_len then return text:sub(1, max_len - 3) .. "..." end
    return text
end

local function split_csv(value, lower)
    local result = {}
    for part in tostring(value or ""):gmatch("([^,]+)") do
        local item = trim(part)
        if lower then item = item:lower() end
        if item ~= "" then result[#result + 1] = item end
    end
    return result
end

local function safe_mod_folder(value, fallback)
    local text = trim(tostring(value or ""))
    if text == "" then text = fallback end
    if not text:match("^[%w_%-]+$") then return fallback end
    return text
end

local function safe_state_file(value, fallback)
    local text = trim(tostring(value or ""))
    if text == "" then text = fallback end
    text = text:gsub("[/\\:]+", "_")
    text = text:gsub("[^%w%._%-]", "_")
    if text == "" then text = fallback end
    return text
end

local function ue4ss_mods_root()
    local dir = script_dir():gsub("\\", "/")
    local root = dir:match("^(.*)/[^/]+/Scripts/?$")
    if root and root ~= "" then return root .. "/" end
    return nil
end

local function currency_lore_state_path()
    local mods_root = ue4ss_mods_root()
    local target_mod = safe_mod_folder(config.CURRENCY_LORE_PROVIDER_MOD, "PirateTreasureDelusion")
    local state_file = safe_state_file(config.CURRENCY_LORE_STATE_FILE, "CurrencyLoreMarketState.txt")
    if mods_root then
        return mods_root .. target_mod .. "/Scripts/" .. state_file
    end
    return script_dir() .. state_file
end

local function state_field(value, max_len)
    local text = tostring(value or ""):gsub("[%c\r\n\t]", " ")
    text = trim(text):gsub("%s+", " ")
    text = text:gsub("=", "-")
    return truncate(text, max_len or 160)
end

local function read_key_value_file(path, max_bytes)
    local f = io.open(path, "r")
    if not f then return nil end
    local text = f:read(max_bytes or 4096) or ""
    f:close()
    local values = {}
    for line in text:gmatch("[^\r\n]+") do
        local key, value = line:gsub("#.*$", ""):match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if key then values[key] = trim(value) end
    end
    return values
end

local function matches_any(text, patterns)
    local lower = tostring(text or ""):lower()
    for _, pattern in ipairs(patterns or {}) do
        if pattern ~= "" and lower:find(pattern, 1, true) then return true end
    end
    return false
end

-- ============================================================
-- File Logging
-- ============================================================

local log_file_handle = nil

local function open_log_file()
    if not config_bool("ENABLE_FILE_LOG", true) then return end
    local p = script_dir() .. MOD_NAME .. ".log"
    local h = io.open(p, "a")
    if h then
        log_file_handle = h
        h:write(string.format("\n--- %s %s session %s ---\n", MOD_NAME, MOD_VERSION, os.date("%Y-%m-%d %H:%M:%S")))
        h:flush()
    end
end

local function log_info(msg)
    local line = string.format("%s %s", LOG_PREFIX, msg)
    print(line)
    if log_file_handle then
        log_file_handle:write(string.format("[%s] %s\n", os.date("%H:%M:%S"), msg))
        log_file_handle:flush()
    end
end

local function reward_grant_path_enabled()
    return config_bool("ENABLE_REWARD_GRANT_PATH", false)
end

local function log_reward_grant_disabled(action)
    local action_token = tostring(action or "unknown"):gsub("[%c\r\n\t]", "_"):gsub("%s+", "_")
    state.armed = false
    state.reward_grant_path_status = "disabled"
    state.last_action = tostring(action or "reward-grant")
    state.last_result = "reward-grant-path-disabled"
    log_info("reward-grant-path disabled action=" .. action_token
        .. " reason=boarding-scout-evidence-lane enable=ENABLE_REWARD_GRANT_PATH")
end

-- ============================================================
-- Object Helpers
-- ============================================================

local function safe_name(obj)
    if not obj then return "<nil>" end
    local ok, v = safe_call(function() return obj:GetFullName() end)
    if ok and v then return v end
    ok, v = safe_call(function() return obj:GetFName():ToString() end)
    if ok and v then return tostring(v) end
    ok, v = safe_call(function() return obj:ToString() end)
    if ok and v then return tostring(v) end
    ok, v = safe_call(function() return tostring(obj) end)
    return ok and v or "<unknown>"
end

local try_get

local function describe_value(value)
    if value == nil then return "nil" end
    local value_type = type(value)
    if value_type == "string" or value_type == "number" or value_type == "boolean" then
        return tostring(value)
    end

    local ok, v = safe_call(function() return value:GetFullName() end)
    if ok and v then return tostring(v) end
    ok, v = safe_call(function() return value:GetFName():ToString() end)
    if ok and v then return tostring(v) end
    ok, v = safe_call(function() return value:ToString() end)
    if ok and v then return tostring(v) end
    ok, v = safe_call(function() return tostring(value) end)
    return ok and v or "<unknown>"
end

local function text_from_value(value)
    if value == nil then return "" end
    local value_type = type(value)
    if value_type == "string" or value_type == "number" or value_type == "boolean" then
        return tostring(value)
    end
    local ok_to_string, to_string = safe_call(function() return value:ToString() end)
    if ok_to_string and to_string ~= nil then return tostring(to_string) end
    local ok_text, text = safe_call(function() return value:GetText() end)
    if ok_text and text ~= nil then return text_from_value(text) end
    local ok, text_value = safe_call(function() return tostring(value) end)
    return ok and tostring(text_value) or ""
end

local function collect_text_values(obj)
    local values = {}
    local seen = {}
    local function add(source, value)
        local text = trim(text_from_value(value) or "")
        if text == "" or text == "<userdata>" or text == "nil" then return end
        local key = tostring(source) .. "=" .. text
        if seen[key] then return end
        seen[key] = true
        values[#values + 1] = { source = source, text = text }
    end
    for _, method_name in ipairs({ "GetText", "GetHintText", "GetToolTipText", "GetAccessibleText" }) do
        local ok, value = safe_call(function() return obj[method_name](obj) end)
        if ok then add(method_name .. "()", value) end
    end
    for _, prop_name in ipairs({ "Text", "HintText", "ToolTipText", "AccessibleText" }) do
        local value = try_get(obj, prop_name)
        if value ~= nil then add(prop_name, value) end
    end
    return values
end

local function text_signature(text_values)
    local parts = {}
    for _, item in ipairs(text_values or {}) do
        local text = trim(item.text or "")
        if text ~= "" then parts[#parts + 1] = text end
    end
    return table.concat(parts, " | ")
end

local function object_short_name(obj)
    if not obj then return "" end
    local ok, v = safe_call(function() return obj:GetFName():ToString() end)
    if ok and v then return tostring(v) end
    local full = safe_name(obj)
    return tostring(full or ""):match("([^%.:]+)$") or tostring(full or "")
end

local function compact_count_token(number_text, max_value)
    local compact = tostring(number_text or ""):gsub(",", "")
    if compact == "" or not compact:match("^%d+$") then return nil end
    compact = compact:gsub("^0+", "")
    if compact == "" then compact = "0" end

    local max_text = tostring(math.floor(safe_number(max_value) or 999999999))
    if #compact > #max_text then
        return nil
    end

    local value = safe_number(compact)
    if not value then return nil end
    return compact, value
end

local function numeric_text_in_range(text_values, minimum, maximum)
    local low = safe_number(minimum) or 0
    local high = safe_number(maximum) or 999999999
    for _, item in ipairs(text_values or {}) do
        local text = trim(item.text or "")
        local number_text = text:match("^%s*([%d,]+)%s*$")
            or text:match("^%s*([%d,]+)%s*%-")
        if number_text then
            local compact, value = compact_count_token(number_text, high)
            if value and value >= low and value <= high then
                return compact, item.source, value
            end
        end
    end
    return nil, nil, nil
end

local function normalize_count_token(value)
    local text = trim(tostring(value or ""))
    if text == "" then return nil end
    local number_text = text:match("^%s*([%d,]+)")
    if not number_text then return nil end
    local compact = compact_count_token(number_text, 999999999)
    return compact
end

local function count_map_size(map)
    local total = 0
    for _ in pairs(map or {}) do total = total + 1 end
    return total
end

local function count_map_signature(map)
    local values = {}
    for key in pairs(map or {}) do values[#values + 1] = tostring(key) end
    table.sort(values)
    return table.concat(values, ",")
end

local function ui_tooltip_root(fullname)
    local text = tostring(fullname or "")
    return text:match("(.+WBP_Tooltip_Item_C_%d+)%.WidgetTree")
        or text:match("(.+WBP_Tooltip_Item%.WBP_Tooltip_Item_C)%.WidgetTree")
end

local function ui_target_item_from_text(text)
    local lower = tostring(text or ""):lower()
    if lower:find("piastre", 1, true) then return "piastre" end
    if lower:find("guinea", 1, true) then return "guinea" end
    return ""
end

function try_get(obj, prop)
    local ok, val = pcall(function() return obj[prop] end)
    if ok then return val end
    return nil
end

local function try_get_path(obj, path)
    local current = obj
    for _, prop in ipairs(path or {}) do
        if current == nil then return nil end
        current = try_get(current, prop)
    end
    return current
end

local function safe_len(arr)
    local ok_num, num = pcall(function() return arr:GetArrayNum() end)
    if ok_num and type(num) == "number" then return num end
    local ok, n = pcall(function() return #arr end)
    if ok and type(n) == "number" then return n end
    return 0
end

local function array_item(arr, index)
    local ok, value = pcall(function() return arr[index] end)
    if ok and value ~= nil then return value end
    ok, value = pcall(function() return arr[index - 1] end)
    if ok and value ~= nil then return value end
    return nil
end

-- ============================================================
-- Inventory Discovery & Piastre Tracking
-- ============================================================

local function is_piastre(value)
    local text = string.lower(describe_value(value))
    for _, identifier in ipairs(PIASTRE_IDENTIFIERS) do
        if text:find(identifier, 1, true) then return true end
    end
    return false
end

local function active_scan_classes()
    if config_bool("ENABLE_DEEP_DISCOVERY", false) then return INV_CLASSES end
    return SAFE_DISCOVERY_CLASSES
end

local function slot_key(slot, count_prop)
    return safe_name(slot) .. "::" .. tostring(count_prop)
end

local function score_entry(entry)
    local text = string.lower(table.concat({
        entry.class_name or "",
        entry.source or "",
        entry.owner_name or "",
        entry.ref_text or "",
        entry.module_tag or "",
        entry.item_ref_path or "",
    }, " "))
    local score = 0
    if text:find("player", 1, true) then score = score + 80 end
    if text:find("local", 1, true) then score = score + 60 end
    if text:find("account", 1, true) then score = score + 45 end
    if text:find("inventory.module.default", 1, true) then score = score + 120 end
    if entry.slot_index == 0 or entry.slot_id == 0 then score = score + 25 end
    if text:find("defaultinventoryvm", 1, true) then score = score + 30 end
    if text:find("inventoryview", 1, true) then score = score + 10 end
    if text:find("inventory.module.action", 1, true) then score = score - 35 end
    if text:find("ship", 1, true) then score = score - 55 end
    if text:find("aiship", 1, true) then score = score - 90 end
    if text:find("chest", 1, true) then score = score - 25 end
    return score
end

local function slot_meta(slot)
    return {
        slot_index = try_get(slot, "Index") or try_get(slot, "index"),
        slot_id = try_get(slot, "SlotId") or try_get(slot, "slotId") or try_get(slot, "SlotID") or try_get(slot, "slotID"),
        slot_tag = try_get(slot, "SlotTag") or try_get(slot, "slotTag"),
        slot_params = try_get(slot, "SlotParams") or try_get(slot, "slotParams"),
    }
end

local function piastre_ref_from_slot(slot)
    for _, ip in ipairs(ITEM_PROPS) do
        local ref = try_get(slot, ip)
        if ref and is_piastre(ref) then
            return ref, ip, describe_value(ref)
        end
    end
    for _, path in ipairs(ITEM_REF_PATHS) do
        local ref = try_get_path(slot, path)
        if ref and is_piastre(ref) then
            return ref, table.concat(path, "."), describe_value(ref)
        end
    end
    return nil, "", ""
end

local function probe_slot_for_piastre(slot, cls, arr_name, idx, owner_name, context)
    local ref, item_ref_path, ref_text = piastre_ref_from_slot(slot)
    if ref then
        local meta = slot_meta(slot)
        for _, cp in ipairs(COUNT_PROPS) do
            local cnt = try_get(slot, cp)
            if cnt and type(cnt) == "number" then
                local source = string.format("%s.%s[%d].%s", cls, arr_name, idx, cp)
                return {
                    slot = slot,
                    count_prop = cp,
                    source = source,
                    count = cnt,
                    class_name = cls,
                    owner_name = owner_name or "",
                    ref_text = ref_text,
                    item_ref_path = item_ref_path,
                    module_tag = context and context.module_tag or "",
                    module_index = context and context.module_index or nil,
                    slot_index = meta.slot_index,
                    slot_id = meta.slot_id,
                    slot_tag = describe_value(meta.slot_tag),
                    slot_params = describe_value(meta.slot_params),
                }
            end
        end
        log_info(string.format("piastre-ref-found %s.%s[%d].%s=%s (no count prop)", cls, arr_name, idx, item_ref_path, ref_text))
    end
    return nil
end

local function probe_nested_modules(obj, cls, arr_name, owner_name)
    -- Handle nested modules[].slots[] pattern from Character Editor
    local found = {}
    local modules = try_get(obj, "Modules")
    if not modules then modules = try_get(obj, arr_name) end
    if not modules then return found end

    local mod_len = safe_len(modules)
    local max_items = math.min(mod_len, to_int(config.MAX_SCAN_ITEMS, 250))
    for m = 1, max_items do
        local mod_obj = array_item(modules, m)
        if mod_obj then
            local context = {
                module_index = try_get(mod_obj, "Index") or try_get(mod_obj, "index") or (m - 1),
                module_tag = describe_value(try_get(mod_obj, "ModuleTag") or try_get(mod_obj, "moduleTag")),
            }
            for _, slot_name in ipairs({"Slots", "Items", "ItemSlots"}) do
                local slots = try_get(mod_obj, slot_name)
                if slots then
                    local slot_len = safe_len(slots)
                    local max_slots = math.min(slot_len, to_int(config.MAX_SCAN_ITEMS, 250))
                    for s = 1, max_slots do
                        local slot = array_item(slots, s)
                        if slot then
                            local entry = probe_slot_for_piastre(slot, cls, arr_name .. "[" .. m .. "]." .. slot_name, s, owner_name, context)
                            if entry then
                                table.insert(found, entry)
                            end
                        end
                    end
                end
            end
        end
    end
    return found
end

local function find_piastre_slots(class_list)
    local found = {}
    local seen = {}
    local classes = class_list or INV_CLASSES

    if config_bool("ENABLE_CHARACTER_EDITOR_CURRENCY_HINTS", true) then
        log_info("currency-target source=character-editor name=" .. PIASTRE_TARGET.name
            .. " key=" .. PIASTRE_TARGET.key
            .. " slug=" .. PIASTRE_TARGET.slug
            .. " tag=" .. PIASTRE_TARGET.tag
            .. " preferred_module=" .. PIASTRE_TARGET.preferred_module)
        log_info("currency-secondary source=character-editor name=" .. GUINEA_TARGET.name
            .. " key=" .. GUINEA_TARGET.key
            .. " slug=" .. GUINEA_TARGET.slug
            .. " tag=" .. GUINEA_TARGET.tag)
    end

    for _, cls in ipairs(classes) do
        log_info("piastre-scan-class begin class=" .. tostring(cls))
        local ok, instances = safe_call(function() return FindAllOf(cls) end)
        if ok and instances then
            for _, inst in pairs(instances) do
                local owner_name = safe_name(inst)
                -- Try flat arrays on the instance
                for _, arr_name in ipairs(ARRAY_PROPS) do
                    local arr = try_get(inst, arr_name)
                    if arr then
                        local arr_len = safe_len(arr)
                        if arr_len > 0 then
                            local max_items = math.min(arr_len, to_int(config.MAX_SCAN_ITEMS, 250))
                            for i = 1, max_items do
                                local slot = array_item(arr, i)
                                if slot then
                                    local entry = probe_slot_for_piastre(slot, cls, arr_name, i, owner_name)
                                    if entry then
                                        local key = slot_key(entry.slot, entry.count_prop)
                                        if not seen[key] then
                                            seen[key] = true
                                            table.insert(found, entry)
                                            log_info(string.format(
                                                "piastre-slot source=%s count=%d owner=%s item_ref=%s module=%s slot_index=%s slot_id=%s score=%d",
                                                entry.source, entry.count, entry.owner_name, entry.item_ref_path or "",
                                                entry.module_tag or "", tostring(entry.slot_index), tostring(entry.slot_id), score_entry(entry)))
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
                -- Try nested modules pattern
                local nested = probe_nested_modules(inst, cls, "Modules", owner_name)
                for _, entry in ipairs(nested) do
                    local key = slot_key(entry.slot, entry.count_prop)
                    if not seen[key] then
                        seen[key] = true
                        table.insert(found, entry)
                        log_info(string.format(
                            "piastre-slot-nested source=%s count=%d owner=%s item_ref=%s module=%s slot_index=%s slot_id=%s score=%d",
                            entry.source, entry.count, entry.owner_name, entry.item_ref_path or "",
                            entry.module_tag or "", tostring(entry.slot_index), tostring(entry.slot_id), score_entry(entry)))
                    end
                end
            end
        elseif not ok then
            log_info("piastre-scan-class failed class=" .. tostring(cls))
        end
        log_info("piastre-scan-class end class=" .. tostring(cls) .. " found=" .. tostring(#found))
    end

    if config_bool("ENABLE_STATIC_PIASTRE_LOOKUP", false) then
        local piastre_path = "/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02"
        log_info("static-piastre-lookup begin path=primary")
        local ok_sf, piastre_def = safe_call(function() return StaticFindObject(piastre_path) end)
        if ok_sf and piastre_def then
            log_info("piastre-def-found via StaticFindObject: " .. safe_name(piastre_def))
        elseif not ok_sf then
            log_info("static-piastre-lookup failed path=primary")
        end
        log_info("static-piastre-lookup end path=primary")
    else
        log_info("static-piastre-lookup skipped reason=disabled-after-live-crash")
    end

    table.sort(found, function(a, b)
        return score_entry(a) > score_entry(b)
    end)

    if #found > 0 then
        local best = found[1]
        log_info(string.format("piastre-tracking source=%s count=%d score=%d owner=%s item_ref=%s module=%s slot_index=%s slot_id=%s",
            best.source, best.count, score_entry(best), best.owner_name, best.item_ref_path or "",
            best.module_tag or "", tostring(best.slot_index), tostring(best.slot_id)))
    end

    return found
end

local function get_total_piastre()
    local entry = state.tracked_slot or state.piastre_slots[1]
    if entry then
        local ok, cnt = safe_call(function() return entry.slot[entry.count_prop] end)
        if ok and type(cnt) == "number" then return cnt end
    end
    return 0
end

local function grant_piastre(amount)
    if amount <= 0 or #state.piastre_slots == 0 then return false end

    local entry = state.tracked_slot or state.piastre_slots[1]
    local ok, current = safe_call(function() return entry.slot[entry.count_prop] end)
    if not ok or type(current) ~= "number" then
        log_info("grant-failed could not read current count")
        return false
    end

    local new_count = current + amount
    local write_ok = safe_call(function() entry.slot[entry.count_prop] = new_count end)
    if not write_ok then
        log_info(string.format("grant-failed could not write count=%d to %s", new_count, entry.source))
        return false
    end

    local verify_ok, verify_count = safe_call(function() return entry.slot[entry.count_prop] end)
    if verify_ok and verify_count == new_count then
        log_info(string.format("grant-success bonus=%d old=%d new=%d source=%s", amount, current, new_count, entry.source))
        state.total_bonus_granted = state.total_bonus_granted + amount
        state.grant_count = state.grant_count + 1
        return true
    else
        log_info(string.format("grant-verify-failed expected=%d got=%s source=%s", new_count, tostring(verify_count), entry.source))
        return false
    end
end

-- ============================================================
-- Shared Currency Lore State
-- ============================================================

local function write_currency_lore_state()
    if not config_bool("ENABLE_CURRENCY_LORE_STATE_BRIDGE", true) then
        state.currency_lore_bridge_status = "disabled"
        state.last_currency_lore_result = "disabled"
        log_info("currency-lore-state skipped reason=disabled")
        return false
    end

    local path = currency_lore_state_path()
    state.currency_lore_state_path = path
    local f = io.open(path, "w")
    if not f then
        state.currency_lore_bridge_status = "write-failed"
        state.last_currency_lore_result = "write-failed"
        log_info("currency-lore-state write-failed path=" .. truncate(path, 240))
        return false
    end

    local lore_state = state_field(config.CURRENCY_LORE_STATE, 80)
    if lore_state == "" then lore_state = "rareOffering" end
    local offering = state_field(config.CURRENCY_LORE_OFFERING_NAME, 120)
    local message = state_field(config.CURRENCY_LORE_MESSAGE, 120)
    local time_remaining = state_field(config.CURRENCY_LORE_TIME_REMAINING, 80)

    f:write("# WHALE-CURRENCY-LORE-STATE v1\n")
    f:write("provider=" .. MOD_NAME .. "\n")
    f:write("providerVersion=" .. MOD_VERSION .. "\n")
    f:write("state=" .. lore_state .. "\n")
    f:write("offeringName=" .. offering .. "\n")
    f:write("currentOfferingName=" .. offering .. "\n")
    f:write("message=" .. message .. "\n")
    f:write("directMessage=" .. message .. "\n")
    f:write("timeRemaining=" .. time_remaining .. "\n")
    f:write("session=" .. state_field(state.session_label, 80) .. "\n")
    f:write("updatedLocal=" .. os.date("%Y-%m-%d %H:%M:%S") .. "\n")
    f:close()

    state.currency_lore_bridge_status = "written"
    state.last_currency_lore_result = "written"
    log_info("currency-lore-state written path=" .. truncate(path, 240)
        .. " state=" .. state_field(lore_state, 80)
        .. " offering=" .. state_field(offering, 120)
        .. " message=" .. state_field(message, 120))
    return true
end

local function clear_currency_lore_state()
    local path = currency_lore_state_path()
    state.currency_lore_state_path = path
    local values = read_key_value_file(path, 4096)
    if not values then
        state.currency_lore_bridge_status = "clear-missing"
        state.last_currency_lore_result = "clear-missing"
        log_info("currency-lore-state clear-missing path=" .. truncate(path, 240))
        return true
    end

    if values.provider ~= MOD_NAME then
        state.currency_lore_bridge_status = "clear-skipped"
        state.last_currency_lore_result = "clear-skipped-provider"
        log_info("currency-lore-state clear-skipped reason=provider-mismatch provider="
            .. state_field(values.provider or "<none>", 80)
            .. " path=" .. truncate(path, 240))
        return false
    end

    local ok, err = os.remove(path)
    if ok then
        state.currency_lore_bridge_status = "cleared"
        state.last_currency_lore_result = "cleared"
        log_info("currency-lore-state cleared path=" .. truncate(path, 240))
        return true
    end

    state.currency_lore_bridge_status = "clear-failed"
    state.last_currency_lore_result = "clear-failed"
    log_info("currency-lore-state clear-failed path=" .. truncate(path, 240)
        .. " error=" .. tostring(err))
    return false
end

-- ============================================================
-- Arm / Disarm
-- ============================================================

local function arm_boarding()
    if not reward_grant_path_enabled() then
        log_reward_grant_disabled("arm")
        return
    end

    state.piastre_slots = find_piastre_slots(active_scan_classes())
    state.tracked_slot = state.piastre_slots[1]

    if not state.tracked_slot then
        log_info("arm-failed no piastre slots found. Press 911 for full inventory diagnostic.")
        return
    end

    local current = get_total_piastre()
    state.armed = true
    state.arm_time = os.time()
    state.baseline_piastre = current
    state.last_known_piastre = current
    state.reward_grant_path_status = "enabled"

    local multiplier = to_int(config.MULTIPLIER, 10)
    local window = to_int(config.BOARDING_WINDOW_SECONDS, 120)

    log_info(string.format("ARMED multiplier=%dx baseline_piastre=%d window=%ds slots=%d tracking=%s", multiplier, current, window, #state.piastre_slots, state.tracked_slot.source))
end

local function disarm()
    if not state.armed then return end
    state.armed = false
    log_info(string.format("DISARMED total_bonus=%d grants=%d session_piastre=%d",
        state.total_bonus_granted, state.grant_count, get_total_piastre()))
end

-- ============================================================
-- Polling
-- ============================================================

local function poll_piastre()
    if not state.armed then return end

    if not reward_grant_path_enabled() then
        log_reward_grant_disabled("poll")
        return
    end

    local elapsed = os.time() - state.arm_time
    local window = to_int(config.BOARDING_WINDOW_SECONDS, 120)
    if elapsed > window then
        log_info("window-expired")
        disarm()
        return
    end

    local current = get_total_piastre()
    if current <= 0 then return end

    local delta = current - state.last_known_piastre
    if delta > 0 then
        local multiplier = to_int(config.MULTIPLIER, 10)
        local bonus = delta * (multiplier - 1)
        log_info(string.format("REWARD-DETECTED delta=%d multiplier=%dx bonus=%d elapsed=%.1fs", delta, multiplier, bonus, elapsed))

        if grant_piastre(bonus) then
            state.last_known_piastre = current + bonus
        else
            state.last_known_piastre = current
            log_info("grant-failed - bonus could not be applied, will retry on next delta")
        end
    elseif delta < 0 then
        state.last_known_piastre = current
    end
end

-- ============================================================
-- Discovery / Diagnostic (911)
-- ============================================================

local function run_discovery()
    log_info("==== INVENTORY DISCOVERY BEGIN ====")
    local deep_discovery = config_bool("ENABLE_DEEP_DISCOVERY", false)
    log_info("discovery-mode " .. (deep_discovery and "deep" or "safe-shallow"))

    -- Player controller and pawn
    local ok_pc, pc = safe_call(function() return FindFirstOf("PlayerController") end)
    if ok_pc and pc then
        log_info("PlayerController: " .. safe_name(pc))
        local pawn = try_get(pc, "Pawn")
        if pawn then
            log_info("Pawn: " .. safe_name(pawn))
            if deep_discovery then
                local pawn_probes = {
                    "InventoryComponent", "Inventory", "PlayerInventory",
                    "R5Inventory", "EquipmentComponent", "ItemInventory",
                }
                for _, p in ipairs(pawn_probes) do
                    log_info("deep-probe Pawn." .. p)
                    local v = try_get(pawn, p)
                    if v then log_info(string.format("  Pawn.%s = %s", p, safe_name(v))) end
                end
            else
                log_info("discovery-skip pawn-property-probe reason=unsafe-while-piloting-ship")
            end
        end
        if deep_discovery then
            local ps = try_get(pc, "PlayerState")
            if ps then
                log_info("PlayerState: " .. safe_name(ps))
                local ps_probes = {
                    "Inventory", "InventoryComponent", "PlayerData",
                    "SaveData", "CharacterData", "Items",
                }
                for _, p in ipairs(ps_probes) do
                    log_info("deep-probe PlayerState." .. p)
                    local v = try_get(ps, p)
                    if v then log_info(string.format("  PlayerState.%s = %s", p, safe_name(v))) end
                end
            end
        else
            log_info("discovery-skip playerstate-property-probe reason=safe-shallow-default")
        end
    end

    -- FindAllOf for each candidate class
    local discovery_classes = deep_discovery and INV_CLASSES or SAFE_DISCOVERY_CLASSES
    for _, cls in ipairs(discovery_classes) do
        log_info("discovery-class begin class=" .. tostring(cls))
        local ok, instances = safe_call(function() return FindAllOf(cls) end)
        if ok and instances then
            local count = 0
            for _ in pairs(instances) do count = count + 1 end
            log_info(string.format("FindAllOf(%s) = %d instances", cls, count))
            local shown = 0
            for _, inst in pairs(instances) do
                if shown >= 2 then break end
                log_info("  instance: " .. safe_name(inst))
                for _, arr_name in ipairs(ARRAY_PROPS) do
                    local arr = try_get(inst, arr_name)
                    if arr then
                        local len = safe_len(arr)
                        log_info(string.format("    .%s len=%d", arr_name, len))
                        local show_items = math.min(len, 5)
                        for i = 1, show_items do
                            local slot = array_item(arr, i)
                            if slot then
                                local info = safe_name(slot)
                                for _, ip in ipairs(ITEM_PROPS) do
                                    local ref = try_get(slot, ip)
                                    if ref then
                                        local rs = describe_value(ref)
                                        if #rs > 80 then rs = rs:sub(1, 80) .. "..." end
                                        info = info .. " " .. ip .. "=" .. rs
                                        if is_piastre(ref) then info = info .. " ***PIASTRE***" end
                                    end
                                end
                                for _, cp in ipairs(COUNT_PROPS) do
                                    local cnt = try_get(slot, cp)
                                    if cnt then info = info .. " " .. cp .. "=" .. tostring(cnt) end
                                end
                                local nested_ref, nested_path, nested_text = piastre_ref_from_slot(slot)
                                if nested_ref then
                                    info = info .. " piastreRef=" .. tostring(nested_path) .. "=" .. truncate(nested_text, 80)
                                end
                                log_info(string.format("      [%d] %s", i, info))
                            end
                        end
                    end
                end
                shown = shown + 1
            end
        elseif not ok then
            log_info("discovery-class failed class=" .. tostring(cls))
        end
        log_info("discovery-class end class=" .. tostring(cls))
    end

    if config_bool("ENABLE_STATIC_PIASTRE_LOOKUP", false) then
        local piastre_paths = {
            "/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02",
            "/Game/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02",
        }
        for index, p in ipairs(piastre_paths) do
            log_info("static-piastre-lookup begin index=" .. tostring(index))
            local ok_sf, def = safe_call(function() return StaticFindObject(p) end)
            if ok_sf and def then
                log_info("StaticFindObject piastre: " .. safe_name(def))
            elseif not ok_sf then
                log_info("static-piastre-lookup failed index=" .. tostring(index))
            end
            log_info("static-piastre-lookup end index=" .. tostring(index))
        end
    else
        log_info("static-piastre-lookup skipped reason=disabled-after-live-crash")
    end

    -- Run the actual slot finder
    state.piastre_slots = find_piastre_slots(discovery_classes)
    state.tracked_slot = state.piastre_slots[1]
    log_info(string.format("piastre-slots-found: %d", #state.piastre_slots))
    if #state.piastre_slots > 0 then
        log_info(string.format("tracked-piastre: %d source=%s", get_total_piastre(), state.piastre_slots[1].source))
    end

    log_info("==== INVENTORY DISCOVERY END ====")
    state.discovery_ran = true
end

local function run_ui_currency_scout(focus_count_arg)
    if not config_bool("ENABLE_UI_CURRENCY_SCOUT", false) then
        state.last_ui_currency_matches = 0
        state.last_ui_currency_reports = 0
        state.last_ui_currency_guard_result = "disabled-after-repeat-crash"
        state.last_ui_currency_guarded_candidates = 0
        state.last_action = "ui-currency"
        state.last_result = "disabled-after-repeat-crash"
        log_info("ui-currency-scout skipped reason=disabled-after-repeat-crash last_safe_result=ambiguous candidates=2 tooltip_counts=10")
        return
    end

    local focus_count = normalize_count_token(focus_count_arg)
    local started = os.clock()
    log_info("==== UI CURRENCY SCOUT BEGIN mode=narrow focus_count=" .. tostring(focus_count or "<none>") .. " ====")
    local class_list = split_csv(config.UI_CURRENCY_CLASSES, false)
    local max_objects = to_int(config.MAX_UI_CURRENCY_OBJECTS, 700)
    local max_reports = to_int(config.MAX_UI_CURRENCY_REPORTS, 40)
    local amount_name_patterns = split_csv(config.UI_CURRENCY_AMOUNT_NAME_FILTER, true)
    local amount_path_patterns = split_csv(config.UI_CURRENCY_AMOUNT_PATH_FILTER, true)
    local amount_exclude_patterns = split_csv(config.UI_CURRENCY_AMOUNT_EXCLUDE_PATH_FILTER, true)
    local min_amount = to_int(config.UI_CURRENCY_VALUE_MIN, 1)
    local max_amount = to_int(config.UI_CURRENCY_VALUE_MAX, 9999)
    local max_guarded_candidates = to_int(config.MAX_UI_CURRENCY_GUARDED_CANDIDATES, 1)
    local guarded_enabled = config_bool("ENABLE_GUARDED_UI_CURRENCY_CORRELATION", true)
    local total_matches = 0
    local total_reports = 0
    local tooltip_by_root = {}
    local tooltip_order = {}
    local tooltip_counts = {}
    local amount_candidates = {}
    local guard_result = "not-run"
    local guarded_candidate_count = 0

    local function tooltip_entry(root)
        local entry = tooltip_by_root[root]
        if not entry then
            entry = { root = root, item = "", amounts = {}, amount_order = {} }
            tooltip_by_root[root] = entry
            tooltip_order[#tooltip_order + 1] = entry
        end
        return entry
    end

    for _, cls in ipairs(class_list) do
        log_info("ui-currency-class begin class=" .. tostring(cls))
        local ok, instances = safe_call(function() return FindAllOf(cls) end)
        local scanned = 0
        local relevant = 0
        if ok and instances then
            for _, obj in pairs(instances) do
                scanned = scanned + 1
                if scanned > max_objects then break end
                local full = safe_name(obj)
                local root = ui_tooltip_root(full)
                local name = object_short_name(obj):lower()
                local is_tooltip_item_name = root and name:find("txt_itemname", 1, true) ~= nil
                local is_tooltip_amount = root and name:find("txt_amount", 1, true) ~= nil
                local name_match = matches_any(name, amount_name_patterns)
                local amount_path_match = matches_any(full, amount_path_patterns)
                local exclude_match = matches_any(full, amount_exclude_patterns)
                local is_slot_amount = guarded_enabled and name_match and amount_path_match and not exclude_match

                if guarded_enabled and (is_tooltip_item_name or is_tooltip_amount or is_slot_amount) then
                    relevant = relevant + 1
                    local values = collect_text_values(obj)
                    local text = text_signature(values)
                    if is_tooltip_item_name then
                        local item_name = ui_target_item_from_text(text)
                        if item_name ~= "" then
                            tooltip_entry(root).item = item_name
                        end
                    end
                    if is_tooltip_amount then
                        local old_text, old_source = numeric_text_in_range(values, min_amount, max_amount)
                        if old_text then
                            local compact = old_text:gsub(",", "")
                            local entry = tooltip_entry(root)
                            if not entry.amounts[compact] then
                                entry.amounts[compact] = {
                                    display = old_text,
                                    source = old_source,
                                    name = name,
                                    full = full,
                                }
                                entry.amount_order[#entry.amount_order + 1] = compact
                            end
                        end
                    end
                    if is_slot_amount then
                        local old_text, old_source = numeric_text_in_range(values, min_amount, max_amount)
                        if old_text then
                            amount_candidates[#amount_candidates + 1] = {
                                count = old_text:gsub(",", ""),
                                display = old_text,
                                source = old_source,
                                name = name,
                                full = full,
                                text = text,
                            }
                        end
                    end
                end
            end
        elseif not ok then
            log_info("ui-currency-class failed class=" .. tostring(cls))
        end
        log_info(string.format(
            "ui-currency-class end class=%s scanned=%d relevant=%d amount_candidates=%d",
            tostring(cls),
            scanned,
            relevant,
            #amount_candidates
        ))
    end

    local active_tooltips = {}
    if guarded_enabled then
        local filtered_tooltips = 0
        for _, entry in ipairs(tooltip_order) do
            local count = entry.amount_order[1]
            local amount = count and entry.amounts[count] or nil
            if entry.item ~= "" and amount then
                if not focus_count or count == focus_count then
                    active_tooltips[#active_tooltips + 1] = {
                        root = entry.root,
                        item = entry.item,
                        count = count,
                        display = amount.display,
                        source = amount.source,
                        name = amount.name,
                        full = amount.full,
                    }
                else
                    filtered_tooltips = filtered_tooltips + 1
                end
            end
        end

        for index, entry in ipairs(active_tooltips) do
            if index <= max_reports then
                tooltip_counts[entry.count] = true
                log_info(string.format(
                    "ui-currency-tooltip-root %02d item=%s count=%s source=%s root=%s amount=%s",
                    index,
                    entry.item,
                    entry.display,
                    tostring(entry.source or "<source>"),
                    truncate(entry.root, 220),
                    truncate(entry.full, 220)
                ))
            end
        end
        total_matches = #active_tooltips
        total_reports = math.min(#active_tooltips, max_reports)

        local guarded = {}
        if count_map_size(tooltip_counts) == 1 then
            for _, candidate in ipairs(amount_candidates) do
                if tooltip_counts[candidate.count] then
                    guarded[#guarded + 1] = candidate
                end
            end
        end
        log_info(string.format(
            "ui-currency-guarded-summary mode=narrow targets=%d filtered_targets=%d tooltip_counts=%s amount_candidates=%d guarded_candidates=%d max=%d focus_count=%s",
            #active_tooltips,
            filtered_tooltips,
            count_map_size(tooltip_counts) > 0 and count_map_signature(tooltip_counts) or "<none>",
            #amount_candidates,
            #guarded,
            max_guarded_candidates,
            tostring(focus_count or "<none>")
        ))
        guarded_candidate_count = #guarded
        if #active_tooltips == 0 and focus_count then
            guard_result = "focus-count-not-visible"
            log_info("ui-currency-guarded-skip reason=focus-count-not-visible count=" .. tostring(focus_count))
        elseif #active_tooltips == 0 then
            guard_result = "no-tooltip"
            log_info("ui-currency-guarded-skip reason=no-piastre-or-guinea-tooltip hover Piastre/Guinea then run whale ui")
        elseif count_map_size(tooltip_counts) == 0 then
            guard_result = "no-tooltip-amount"
            log_info("ui-currency-guarded-skip reason=no-tooltip-amount")
        elseif count_map_size(tooltip_counts) > 1 then
            guard_result = "multiple-tooltip-counts"
            log_info("ui-currency-guarded-skip reason=multiple-tooltip-counts counts="
                .. tostring(count_map_signature(tooltip_counts))
                .. " use=whale ui <visible_amount>")
        elseif #guarded == 0 then
            guard_result = "no-matching-slot-amount"
            log_info("ui-currency-guarded-skip reason=no-matching-slot-amount")
        elseif #guarded > max_guarded_candidates then
            guard_result = "ambiguous"
            log_info("ui-currency-guarded-skip reason=ambiguous candidates=" .. tostring(#guarded)
                .. " tooltip_counts=" .. tostring(count_map_signature(tooltip_counts)))
            for index, candidate in ipairs(guarded) do
                if index > 8 then break end
                log_info(string.format(
                    "ui-currency-guarded-candidate %02d count=%s source=%s name=%s full=%s",
                    index,
                    candidate.display,
                    tostring(candidate.source or "<source>"),
                    truncate(candidate.name, 80),
                    truncate(candidate.full, 220)
                ))
            end
        else
            guard_result = "single"
            local candidate = guarded[1]
            log_info(string.format(
                "ui-currency-guarded-candidate 01 status=single count=%s source=%s name=%s full=%s text=%s",
                candidate.display,
                tostring(candidate.source or "<source>"),
                truncate(candidate.name, 80),
                truncate(candidate.full, 220),
                truncate(candidate.text ~= "" and candidate.text or "<no-text>", 180)
            ))
        end
    end
    state.last_ui_currency_matches = total_matches
    state.last_ui_currency_reports = total_reports
    state.last_ui_currency_guard_result = guard_result
    state.last_ui_currency_guarded_candidates = guarded_candidate_count
    local elapsed_ms = math.floor(((os.clock() - started) * 1000) + 0.5)
    log_info(string.format("ui-currency-scout complete mode=narrow matches=%d reports=%d elapsed_ms=%d", total_matches, total_reports, elapsed_ms))
    log_info("==== UI CURRENCY SCOUT END ====")
end

-- ============================================================
-- Console and Dashboard Bridge
-- ============================================================

local function console_token(value)
    local text = tostring(value or ""):gsub("[%c\r\n\t]", " ")
    text = trim(text):gsub("%s+", "_")
    if text == "" then return "-" end
    return truncate(text, 180)
end

local function next_console_command_id()
    state.console_sequence = state.console_sequence + 1
    return string.format("whale-%s-%04d", os.date("%H%M%S"), state.console_sequence)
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

local function tracked_source()
    local entry = state.tracked_slot or state.piastre_slots[1]
    return entry and entry.source or "<none>"
end

local function status_lines()
    return {
        "Whale status:",
        "Build: " .. MOD_VERSION .. " session=" .. tostring(state.session_label),
        "Armed: " .. tostring(state.armed)
            .. " baseline=" .. tostring(state.baseline_piastre)
            .. " current=" .. tostring(get_total_piastre())
            .. " grants=" .. tostring(state.grant_count)
            .. " total_bonus=" .. tostring(state.total_bonus_granted),
        "Tracking: slots=" .. tostring(#state.piastre_slots)
            .. " source=" .. tracked_source()
            .. " discovery_ran=" .. tostring(state.discovery_ran),
        "UI currency scout: matches=" .. tostring(state.last_ui_currency_matches)
            .. " reports=" .. tostring(state.last_ui_currency_reports)
            .. " guarded=" .. tostring(state.last_ui_currency_guard_result)
            .. " candidates=" .. tostring(state.last_ui_currency_guarded_candidates),
        "Currency lore bridge: status=" .. tostring(state.currency_lore_bridge_status)
            .. " result=" .. tostring(state.last_currency_lore_result ~= "" and state.last_currency_lore_result or "<none>")
            .. " path=" .. tostring(state.currency_lore_state_path ~= "" and state.currency_lore_state_path or currency_lore_state_path()),
        "Config: multiplier=" .. tostring(config.MULTIPLIER)
            .. " poll_ms=" .. tostring(config.POLL_MS)
            .. " reward_grant_path=" .. tostring(config.ENABLE_REWARD_GRANT_PATH)
            .. " window_seconds=" .. tostring(config.BOARDING_WINDOW_SECONDS)
            .. " max_scan_items=" .. tostring(config.MAX_SCAN_ITEMS),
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
        armed = state.armed,
        piastre = get_total_piastre(),
        slots = #state.piastre_slots,
        grants = state.grant_count,
    })
end

local function console_status(output_device)
    for _, line in ipairs(status_lines()) do
        console_log(output_device, line)
        log_info("console-status " .. line)
    end
    console_event("status", {
        armed = state.armed,
        piastre = get_total_piastre(),
        slots = #state.piastre_slots,
        grants = state.grant_count,
    })
end

local function goal_lines()
    return {
        "Whale test goals:",
        "1. Confirm v015 loads and the dashboard bridge is watching.",
        "2. Run whale discover near the player inventory and confirm safe discovery completes.",
        "3. Do not use whale ui for slot proof; it is disabled after the v013 repeat live-UI crash.",
        "4. Run whale lore to hand PTD a display-only currency lore state, then confirm PTD can show the Whale line on a currency tooltip.",
        "5. Run Boarding Completion Scout v004 for boarding reward hook evidence; keep Whale reward grants disabled.",
        "6. Hold Whale reward mutation until a hook-aware v016 route is designed.",
        "7. Run whale handoff, then use Workbench Logs > Copy + Prepare Analysis.",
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
        "Recommended Whale bridge route:",
        "1. whale ping",
        "2. whale cockpit",
        "3. whale session v015",
        "4. whale discover while in-game with inventory loaded",
        "5. skip whale ui; it is disabled after the v013 repeat live-UI crash.",
        "6. whale lore to write PTD's CurrencyLoreMarketState.txt with the Whale boarding message.",
        "7. In PTD, use the proven trigger route and hover Piastre/Guinea to confirm the display-only lore line.",
        "8. Use Boarding Completion Scout v004 for the boarding reward hook pass; do not enable Whale reward grants.",
        "9. whale arm and whale poll should only log reward-grant-path disabled with default config.",
        "10. whale status",
        "11. whale disarm if still armed, then whale lore-clear if you want normal PTD market lore again.",
        "12. whale handoff, then Workbench Logs > Copy + Prepare Analysis.",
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
        "Whale test cockpit:",
        "Build: " .. MOD_VERSION .. " session=" .. tostring(state.session_label),
        "State: armed=" .. tostring(state.armed)
            .. " piastre=" .. tostring(get_total_piastre())
            .. " slots=" .. tostring(#state.piastre_slots)
            .. " grants=" .. tostring(state.grant_count)
            .. " total_bonus=" .. tostring(state.total_bonus_granted),
        "UI: currency_matches=" .. tostring(state.last_ui_currency_matches)
            .. " currency_reports=" .. tostring(state.last_ui_currency_reports)
            .. " guarded=" .. tostring(state.last_ui_currency_guard_result)
            .. " guarded_candidates=" .. tostring(state.last_ui_currency_guarded_candidates),
        "Tracking: " .. tracked_source(),
        "Currency lore bridge: status=" .. tostring(state.currency_lore_bridge_status)
            .. " result=" .. tostring(state.last_currency_lore_result ~= "" and state.last_currency_lore_result or "<none>"),
        "Reward grant path: " .. tostring(state.reward_grant_path_status)
            .. " config=" .. tostring(config.ENABLE_REWARD_GRANT_PATH)
            .. " marker=reward-grant-path disabled",
        "Safety: host-side only; no save edit; whale arm/F9/poll are disabled by default while Boarding Completion Scout gathers reward evidence.",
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
    if state.session_label == "default" then step("whale session v015") end
    if not state.discovery_ran or #state.piastre_slots == 0 then step("whale discover") end
    if config_bool("ENABLE_UI_CURRENCY_SCOUT", false) and state.last_ui_currency_guard_result ~= "single" then
        step("hover Piastre or Guinea, run whale ui, and rerun with visible amount if multiple counts appear")
    else
        step("skip whale ui; it is disabled after the v013 repeat live-UI crash")
    end
    if state.currency_lore_bridge_status ~= "written" then step("whale lore to hand PTD the Whale currency message") end
    if reward_grant_path_enabled() and #state.piastre_slots > 0 and not state.armed then
        step("whale arm before the boarding reward lands")
    else
        step("keep Whale arming disabled; run Boarding Completion Scout v004 for reward hook evidence")
    end
    step("whale status after reward")
    step("whale handoff")
    return lines
end

local function console_cockpit(output_device)
    for _, line in ipairs(cockpit_lines()) do
        console_log(output_device, line)
        log_info("console-cockpit " .. line)
    end
    console_event("cockpit", {
        result = "printed",
        armed = state.armed,
        slots = #state.piastre_slots,
        grants = state.grant_count,
    })
end

local function console_help(output_device)
    local command = tostring(config.CONSOLE_COMMAND or "whale")
    local lines = {
        "Whale console commands:",
        command .. " help",
        command .. " ping",
        command .. " cockpit",
        command .. " status",
        command .. " goals",
        command .. " route",
        command .. " session <short-test-name>",
        command .. " mark <label>",
        command .. " discover",
        command .. " ui (disabled after repeat live-UI crash)",
        command .. " lore",
        command .. " lore-clear",
        command .. " arm (disabled unless ENABLE_REWARD_GRANT_PATH=true)",
        command .. " disarm",
        command .. " poll (disabled unless ENABLE_REWARD_GRANT_PATH=true)",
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
        "multiplier=" .. tostring(config.MULTIPLIER)
            .. " poll_ms=" .. tostring(config.POLL_MS)
            .. " window_seconds=" .. tostring(config.BOARDING_WINDOW_SECONDS)
            .. " reward_grant_path=" .. tostring(config.ENABLE_REWARD_GRANT_PATH),
        "arm_key=" .. tostring(config.ARM_KEY)
            .. " discover_key=" .. tostring(config.DISCOVER_KEY)
            .. " console_command=" .. tostring(config.CONSOLE_COMMAND),
        "dashboard_bridge=" .. tostring(config.ENABLE_DASHBOARD_COMMAND_BRIDGE)
            .. " dashboard_poll_ms=" .. tostring(config.DASHBOARD_COMMAND_POLL_MS)
            .. " file_log=" .. tostring(config.ENABLE_FILE_LOG),
        "ui_currency_scout=" .. tostring(config.ENABLE_UI_CURRENCY_SCOUT)
            .. " default=false reason=disabled-after-repeat-crash",
        "currency_lore_state_bridge=" .. tostring(config.ENABLE_CURRENCY_LORE_STATE_BRIDGE)
            .. " provider_mod=" .. tostring(config.CURRENCY_LORE_PROVIDER_MOD)
            .. " state_file=" .. tostring(config.CURRENCY_LORE_STATE_FILE)
            .. " message=" .. tostring(config.CURRENCY_LORE_MESSAGE),
    }
    for _, line in ipairs(lines) do
        console_log(output_device, line)
        log_info("console-config " .. line)
    end
    console_event("config", { result = "printed" })
end

local function console_safe(output_device)
    local lines = {
        "startup_scan=false save_mutation=false client_only_supported=false reward_grant_path_default=false",
        "inventory_mutation=disabled-by-default tracked_slot=" .. tracked_source(),
        "reward_grant_path=" .. tostring(config.ENABLE_REWARD_GRANT_PATH)
            .. "; F9, whale arm, and whale poll log reward-grant-path disabled unless explicitly enabled.",
        "ui_currency_scout=disabled-after-repeat-crash; whale ui logs a disabled marker and does not scan live TextBlocks.",
        "currency_lore_state_bridge=display-only-file provider_mod=" .. tostring(config.CURRENCY_LORE_PROVIDER_MOD)
            .. " clear_only_own_provider=true",
        "boarding_reward_evidence_lane=WR_BoardingCompletionScout_v001 v004; compare hook fires, visible Piastre reward, and later Workbench/Agent evidence.",
        "dashboard_actions=discover,lore,lore-clear,status,handoff; arm/poll are disabled evidence markers unless ENABLE_REWARD_GRANT_PATH=true.",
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
    if type(ExecuteInGameThread) == "function" then
        ExecuteInGameThread(function()
            local ok, err = pcall(fn)
            if ok then
                state.last_result = "ok"
                log_info("console-action-complete action=" .. console_token(label) .. " result=ok")
            else
                state.last_result = "failed"
                state.last_error = tostring(err)
                log_info("console-action-failed action=" .. console_token(label) .. " error=" .. tostring(err))
            end
        end)
    else
        local ok, err = pcall(fn)
        if ok then
            state.last_result = "ok"
        else
            state.last_result = "failed"
            state.last_error = tostring(err)
            log_info("console-action-failed action=" .. console_token(label) .. " error=" .. tostring(err))
        end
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
        .. " armed=" .. console_token(state.armed)
        .. " piastre=" .. console_token(get_total_piastre())
        .. " grants=" .. console_token(state.grant_count))
    log_info("console-handoff focus=whale_bridge boarding reward piastre-tracking REWARD-DETECTED grant-success errors crashes")
    console_event("handoff", { result = "ready" })
end

local function handle_console_command(full_command, params, output_device)
    state.last_command_id = next_console_command_id()
    local command = console_param(params, 1):lower()
    local arg_start = 2
    if command == tostring(config.CONSOLE_COMMAND or "whale"):lower() then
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
            .. " armed=" .. console_token(state.armed)
            .. " piastre=" .. console_token(get_total_piastre()))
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
    elseif command == "discover" or command == "discovery" or command == "scan" or command == "f11" then
        queue_game_thread_action(output_device, "discover", run_discovery)
    elseif command == "ui" or command == "currency" or command == "currency-ui" then
        local focus_count = console_param(params, arg_start)
        if not config_bool("ENABLE_UI_CURRENCY_SCOUT", false) then
            run_ui_currency_scout(focus_count)
            console_log(output_device, "ui-currency scout disabled after repeat live-UI crash; no live TextBlock scan ran")
        else
            queue_game_thread_action(output_device, "ui-currency", function() run_ui_currency_scout(focus_count) end)
        end
    elseif command == "lore" or command == "currency-lore" or command == "market" then
        if write_currency_lore_state() then
            console_log(output_device, "currency lore state written for PTD")
            state.last_result = "lore-written"
        else
            console_log(output_device, "currency lore state not written: " .. tostring(state.last_currency_lore_result))
            state.last_result = tostring(state.last_currency_lore_result ~= "" and state.last_currency_lore_result or "lore-failed")
        end
    elseif command == "lore-clear" or command == "clear-lore" or command == "market-clear" then
        if clear_currency_lore_state() then
            console_log(output_device, "currency lore state cleared or already missing")
            state.last_result = tostring(state.last_currency_lore_result ~= "" and state.last_currency_lore_result or "lore-cleared")
        else
            console_log(output_device, "currency lore state not cleared: " .. tostring(state.last_currency_lore_result))
            state.last_result = tostring(state.last_currency_lore_result ~= "" and state.last_currency_lore_result or "lore-clear-failed")
        end
    elseif command == "arm" or command == "f9" then
        if not reward_grant_path_enabled() then
            log_reward_grant_disabled("console-arm")
            console_log(output_device, "reward-grant-path disabled; keep Whale arming off and use Boarding Completion Scout v004 for reward hook evidence")
        else
            queue_game_thread_action(output_device, "arm", arm_boarding)
        end
    elseif command == "disarm" then
        queue_game_thread_action(output_device, "disarm", disarm)
    elseif command == "poll" then
        if not reward_grant_path_enabled() then
            log_reward_grant_disabled("console-poll")
            console_log(output_device, "reward-grant-path disabled; whale poll will not read/write Piastre with default v015 config")
        else
            queue_game_thread_action(output_device, "poll", poll_piastre)
        end
    else
        console_log(output_device, "unknown whale command: " .. tostring(command))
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
    discover = true,
    discovery = true,
    scan = true,
    f11 = true,
    ui = true,
    currency = true,
    lore = true,
    ["currency-lore"] = true,
    market = true,
    ["lore-clear"] = true,
    ["clear-lore"] = true,
    ["market-clear"] = true,
    arm = true,
    f9 = true,
    disarm = true,
    poll = true,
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
    if #text > to_int(config.DASHBOARD_COMMAND_MAX_BYTES, 4096) then
        return { invalid = "file-too-large", size = #text }
    end
    local data = { magic = false }
    for line in text:gmatch("[^\r\n]+") do
        local trimmed = trim(line)
        if trimmed:match("^WHALE%-DASHBOARD%-COMMAND%s+v1$") then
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
    f:write("WHALE-DASHBOARD-ACK v1\n")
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
    if cmd == tostring(config.CONSOLE_COMMAND or "whale"):lower() then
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
    local display_command = trim("whale " .. command .. (args ~= "" and (" " .. args) or ""))

    if envelope.invalid then
        state.last_dashboard_command_id = command_id
        state.last_dashboard_command = display_command ~= "whale" and display_command or "<invalid>"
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
        ExecuteWithDelay(delay_ms or to_int(config.DASHBOARD_COMMAND_POLL_MS, 1000), function()
            if dashboard_bridge_busy then
                schedule_dashboard_bridge_poll(to_int(config.DASHBOARD_COMMAND_POLL_MS, 1000))
                return
            end
            dashboard_bridge_busy = true
            local poll_ok, poll_err = pcall(process_dashboard_bridge_command)
            if not poll_ok then
                state.last_dashboard_result = "poll-failed:" .. tostring(poll_err)
                log_info("dashboard-bridge poll-failed error=" .. tostring(poll_err))
            end
            dashboard_bridge_busy = false
            schedule_dashboard_bridge_poll(to_int(config.DASHBOARD_COMMAND_POLL_MS, 1000))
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
        .. " poll_ms=" .. tostring(to_int(config.DASHBOARD_COMMAND_POLL_MS, 1000))
        .. " allowed=help,ping,cockpit,goals,route,session,mark,handoff,status,config,safe,discover,ui,lore,lore-clear,arm-disabled-by-default,disarm,poll-disabled-by-default")
    schedule_dashboard_bridge_poll(to_int(config.DASHBOARD_COMMAND_POLL_MS, 1000))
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
    local command_name = config.CONSOLE_COMMAND ~= "" and config.CONSOLE_COMMAND or "whale"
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

-- ============================================================
-- Startup
-- ============================================================

load_config()
open_log_file()
register_console_interface()
start_dashboard_bridge()

local multiplier = to_int(config.MULTIPLIER, 10)
local poll_ms = to_int(config.POLL_MS, 500)
local arm_key = key_lookup[string.upper(config.ARM_KEY or "F9")] or Key.F9
local discover_key = key_lookup[string.upper(config.DISCOVER_KEY or "F11")] or Key.F11

RegisterKeyBind(arm_key, function()
    ExecuteInGameThread(function()
        if not reward_grant_path_enabled() then
            log_reward_grant_disabled("hotkey-f9")
            return
        end
        if state.armed then
            disarm()
        else
            arm_boarding()
        end
    end)
end)

RegisterKeyBind(discover_key, function()
    ExecuteInGameThread(function()
        run_discovery()
    end)
end)

local console_status_key = key_lookup[string.upper(config.CONSOLE_STATUS_KEY or "F10")] or Key.F10
RegisterKeyBind(console_status_key, function()
    ExecuteInGameThread(function()
        print_status_to_log()
    end)
end)

if type(LoopAsync) == "function" then
    LoopAsync(poll_ms, function()
        ExecuteInGameThread(function()
            local ok, err = safe_call(poll_piastre)
            if not ok then
                log_info("poll-failed " .. tostring(err))
            end
        end)
        return false
    end)
else
    log_info("LoopAsync unavailable; 99 can arm the mod, but automatic reward polling is disabled")
end

log_info(string.format("%s loaded. F9=reward-grant-path disabled by default (%dx path config=%s). F10=status. F11=inventory diagnostic. console=%s. dashboard_bridge=%s. poll=%dms. Host-side only.",
    MOD_VERSION, multiplier, tostring(config.ENABLE_REWARD_GRANT_PATH), tostring(config.CONSOLE_COMMAND), tostring(state.dashboard_bridge_status), poll_ms))
