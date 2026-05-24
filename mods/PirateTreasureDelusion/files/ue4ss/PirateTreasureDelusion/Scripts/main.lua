local MOD_NAME = "PirateTreasureDelusion"
local MOD_VERSION = "v0.75.1-stale-root-surface-guard-hotfix"
local LOG_PREFIX = "[" .. MOD_NAME .. "]"

local config = {
    LOG_LEVEL = "info",
    SCAN_CLASSES = "TextBlock",
    MAX_OBJECTS_PER_CLASS = "1100",
    MAX_TOTAL_MATCHES = "80",
    MAX_CONTEXT_MATCHES = "0",
    MAX_TARGET_MATCHES = "80",
    NAME_FILTER = "inventory,item,slot,stack,count,amount,currency,coin,guinea,piastre,gold,silver,treasure,money,price,cost,trade,vendor,shop,chest,storage,wallet",
    FOCUS_PATH_FILTER = "inventory,tooltip_item,wbp_tooltip_item,wbp_currency_item,txt_itemname,txt_amount,inventory_item,itemname,itemamount,selecteditem,selectedamount,currency,coin,guinea,piastre,wallet,money,trade,vendor,shop,chest,storage",
    EXCLUDE_PATH_FILTER = "mapmarker,scenariopoi,poi,minimap,navigation,compass,quest,notification,hitmark,comfortzone,debug,inputhint,shortcuts,keyname",
    PRINT_PROPERTY_CATALOG = "false",
    PRINT_TEXT_VALUES = "true",
    REPORT_ALL_TEXT_WIDGETS = "false",
    TARGET_TEXT_FILTER = "piastre,guinea",
    TEXT_VALUE_FILTER = "coin,guinea,piastre,gold,silver,treasure,money,price,cost,buy,sell,trade,total,full",
    CURRENCY_RESEARCH_DOSSIER = "_analysis/windrose-currency-target-catalog-2026-05-16.md",
    CHARACTER_EDITOR_RESEARCH_DOSSIER = "_analysis/windrose-character-editor-tool-analysis-2026-05-16.md",
    PIASTRE_ITEM_PARAMS = "/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02.DA_DID_Misc_CoinPiastre_T02",
    GUINEA_ITEM_PARAMS = "/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinGuinea_T03.DA_DID_Misc_CoinGuinea_T03",
    PIASTRE_CONFIRMED_MAX_STACK = "9999",
    GUINEA_CONFIRMED_MAX_STACK = "9999",
    CURRENCY_AGENT_EXPORT_LABEL = "Agent Edit windrose-collection-20260517-005007 inventory.csv",
    PIASTRE_RECIPE_LEAD = "/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Piastre_Buy.DA_RD_Piastre_Buy",
    GUINEA_RECIPE_LEAD = "/R5BusinessRules/Recipes/Economy/TradeGoodsNew/DA_RD_Guinea_Buy.DA_RD_Guinea_Buy",
    ENABLE_DISPLAY_PAINT = "true",
    DISPLAY_PAINT_TEXT = "9999",
    PIASTRE_FULL_STACK_TEXT = "9999",
    GUINEA_FULL_STACK_TEXT = "9999",
    ENABLE_CURRENCY_LORE_MESSAGES = "true",
    CURRENCY_LORE_CONFIG_FILE = "Config/CurrencyLoreTooltip/settings.json",
    CURRENCY_LORE_THEME_DIR = "Config/CurrencyLoreTooltip/themes",
    CURRENCY_LORE_ACTIVE_THEME_IDS = "false_treasure_directions,rum_delusion_default,drowned_merchant_default",
    ENABLE_DROWNED_MERCHANT_INTEGRATION = "true",
    CURRENCY_LORE_MARKET_MESSAGE_PRIORITY = "true",
    CURRENCY_LORE_ROTATION_INTERVAL_SECONDS = "10",
    CURRENCY_LORE_PREVENT_IMMEDIATE_REPEATS = "true",
    CURRENCY_LORE_MAX_MESSAGE_LENGTH = "80",
    CURRENCY_LORE_DEBUG_LOGGING = "false",
    DROWNED_MERCHANT_STATE_FILE = "CurrencyLoreMarketState.txt",
    DISPLAY_PAINT_CLASSES = "TextBlock",
    DISPLAY_PAINT_NAME_FILTER = "txt_amount",
    DISPLAY_PAINT_PATH_FILTER = "wbp_tooltip_item,txt_amount",
    MAX_DISPLAY_PAINTS = "2",
    DISPLAY_PAINT_RETRY_MS = "0,150,300,600",
    DELAYED_PAINT_SECONDS = "5",
    DELAYED_PAINT_MIN_SECONDS = "1",
    DELAYED_PAINT_MAX_SECONDS = "15",
    TRACE_TOOLTIP_SURFACES = "true",
    SKIP_ALREADY_PAINTED_TOOLTIP_ROOTS = "true",
    STOP_UI_SCAN_AFTER_TARGET_ROOTS = "true",
    MAX_TOOLTIP_ROOTS = "2",
    ENABLE_ICON_COUNT_PAINT = "false",
    ICON_COUNT_PAINT_CLASSES = "TextBlock",
    ICON_COUNT_NAME_FILTER = "itemamount,txt_itemamount,amount,count,quantity,stack,txt_amount,txt_count,text_amount,text_count",
    ICON_COUNT_PATH_FILTER = "wbp_inventoryslot,inventoryslot,wbp_inventory_item,inventory_item,inventory,slot,item,backpack,storage,chest,grid,cell,container",
    ICON_COUNT_EXCLUDE_PATH_FILTER = "tooltip,wbp_tooltip_item,price,cost,trade,vendor,recipe,craft,level,shortcut,keyname",
    ICON_COUNT_REQUIRE_NAME_MATCH = "true",
    ICON_COUNT_VALUE_MIN = "1",
    ICON_COUNT_VALUE_MAX = "9999",
    MAX_ICON_COUNT_PAINTS = "1",
    ICON_COUNT_PAINT_RETRY_MS = "75,150,300",
    MAX_PROPERTIES_PER_OBJECT = "12",
    MAX_VALUE_LENGTH = "160",
    INCLUDE_DEFAULTS = "false",
    STATUS_SCAN_CLASSES = "R5PlayerEquipment,R5EquipmentComponent,R5DefaultInventoryVM,BP_InventoryEquipmentManager_SC_C,WBP_PlayerEquipment_Panel_C,BP_HFSM_InventoryAndEquipment_C,BP_LongEffectPanelMounter_SC_C,BP_AdditionalStatsScreenEffects_SC_C,WBP_LongEffectsPanel_C",
    STATUS_OBJECT_FILTER = "head,hat,helmet,mask,equip,equipment,equipped,gear,wear,worn,slot,item,default,inventory,player,widget,panel,viewmodel,vm,longeffect,effect,status",
    STATUS_PROPERTY_FILTER = "head,hat,helmet,mask,equip,equipment,equipped,gear,wear,worn,slot,item,itemdef,definition,displayname,name,default,inventory,player,widget,panel,viewmodel,vm,longeffect,effect,status",
    STATUS_FUNCTION_FILTER = "add,apply,activate,equip,unequip,wear,worn,equipment,slot,head,item,has,get,set",
    MAX_STATUS_OBJECTS_PER_CLASS = "12",
    MAX_STATUS_OBJECT_REPORTS = "8",
    MAX_STATUS_PROPERTIES_PER_OBJECT = "26",
    MAX_STATUS_COMPONENTS = "28",
    MAX_STATUS_CLASS_HUNT_CLASSES = "2000",
    MAX_STATUS_CLASS_HUNT_RESULTS = "140",
    STATUS_EFFECT_TEXT_CLASSES = "TextBlock",
    STATUS_EFFECT_TEXT_FILTER = "hunger,conquistador,bulwark,effects,effect,status,buff,stat bonuses,damage resistance,health,defence,defense,attack,stamina,vitality,endurance,strength,agility,precision,mastery",
    STATUS_EFFECT_PATH_FILTER = "effect,status,buff,stat,bonus,long,character,info,panel,screen",
    MAX_STATUS_EFFECT_TEXT_OBJECTS = "1200",
    MAX_STATUS_EFFECT_TEXT_REPORTS = "40",
    MAX_STATUS_EFFECT_ROWS = "16",
    DRUNK_STATUS_TEXT_FILTER = "drunk,drunken,intoxicated,intoxication,alcohol,rum,grog,ale,beer,wine,mead,tavern,booze,liquor,spirits,dizzy,dizziness,sway,blur,blurred,hallucination,hallucinations,delusion",
    DRUNK_STATUS_PATH_FILTER = "effect,status,buff,stat,bonus,long,character,info,panel,screen",
    RUM_LONG_EFFECT_NAME_FILTER = "rum bottle",
    DRUNK_STATUS_SCAN_MODE = "long-effect-focused",
    MAX_DRUNK_STATUS_TEXT_OBJECTS = "1200",
    MAX_DRUNK_STATUS_TEXT_REPORTS = "8",
    MAX_DRUNK_STATUS_ROWS = "4",
    MAX_DRUNK_LONG_EFFECT_TEXT_READS = "80",
    DRUNK_LONG_EFFECT_STOP_AFTER_OBSERVED = "true",
    RUM_LONG_EFFECT_ALLOW_PAINT = "true",
    RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS = "60",
    RUM_DELUSION_TIMED_BUFF_ENABLED = "true",
    RUM_DELUSION_TIMED_BUFF_NAME = "Rum Delusion",
    RUM_DELUSION_TIMED_BUFF_SECONDS = "120",
    TRIGGER_TARGET_ID = "conquistador_helmet",
    TRIGGER_REQUIRE_FOR_PAINT = "true",
    TRIGGER_OBSERVATION_TTL_SECONDS = "60",
    TRIGGER_STATUS_NAME_FILTER = "conquistador,bulwark",
    TRIGGER_STATUS_DESCRIPTION_FILTER = "damage resistance,bulwark",
    ENABLE_HELMET_IDENTITY_SCOUT = "false",
    HELMET_IDENTITY_TARGET_FILTER = "conquistador,DA_EID_Armor_Conquistador_Base_Head,EquipData.Armor.Conquistador.Base.Head,Inventory.ItemType.Armor.Head",
    HELMET_IDENTITY_PROPERTY_FILTER = "Head,HeadSlot,HeadItem,Hat,Helmet,Mask,EquipmentItems,EquipmentSlotsView,Item,ItemDef,ItemDefinition,ItemData,InventoryItem,InventoryItemData,InventoryItemUIData,InventoryItemGppData,EquippedItem,EquippableItem,Definition,Data,RowName,ID,Id,ItemId,ItemID,ItemName,DisplayName,Name,Slot,SlotName,EquipmentSlot,SlotType,Type",
    MAX_HELMET_IDENTITY_ARRAY_ENTRIES = "16",
    MAX_HELMET_IDENTITY_CANDIDATES = "24",
    HELMET_IDENTITY_ARRAY_INDEX_WINDOW = "37-50",
    STATUS_BUFF_WIDGET_CLASSES = "WBP_CharacterBuff_C,WBP_CharacterBuffDescription_C",
    STATUS_BUFF_WIDGET_FILTER = "hunger,conquistador,bulwark,effect,status,buff,characterbuff,characterstats,damage resistance,health",
    STATUS_BUFF_PROPERTY_FILTER = "effect,status,buff,gameplay,ge,data,asset,row,name,description,text,icon,image,brush,count,stack,source,owner,equipment,set,duration,time,level,amount,value,stat,resistance,health",
    ENABLE_STATUS_ROW_FIELD_SCOUT = "false",
    ENABLE_STATUS_BUFF_WIDGET_SCOUT = "false",
    ENABLE_STATUS_STRUCT_PROBE = "false",
    MAX_STATUS_BUFF_WIDGET_OBJECTS = "18",
    MAX_STATUS_BUFF_WIDGET_REPORTS = "12",
    MAX_STATUS_BUFF_WIDGET_PROPERTIES = "24",
    STATUS_ROW_FIELD_NAMES = "StatusEffect,StatusEffectData,DataAsset,RowName,Row,ID",
    STATUS_ROW_FIELD_NESTED_NAMES = "Name,DisplayName,Title,Description,RowName,Row,ID,Id,Data,DataAsset,Asset,Definition,Effect,StatusEffect,GameplayEffect,Buff,Set,SetBonus,Source,Owner,Equipment,Value,Amount,Duration,Count",
    MAX_STATUS_ROW_OBJECTS = "8",
    MAX_STATUS_ROW_FIELDS = "8",
    MAX_STATUS_ROW_FIELD_PROPERTIES = "10",
    EQUIPMENT_ENTRY_FILTER = "head,hat,helmet,mask,equip,slot,item,default,inventory,player,panel,widget,vm",
    MAX_EQUIPMENT_SLOT_ENTRIES = "4",
    MAX_EQUIPMENT_ITEM_ENTRIES = "4",
    MAX_EQUIPMENT_ENTRY_PROPERTIES = "8",
    MAX_UI_EQUIPMENT_OBJECTS_PER_CLASS = "8",
    EQUIPMENT_PANEL_WIDGET_CLASSES = "WBP_InventorySlot_Default_C,WBP_InventorySlot_Base_C,WBP_VirtualSlot_C,WBP_Inventory_Item_C,WBP_PlayerEquipment_Panel_C",
    EQUIPMENT_PANEL_WIDGET_FILTER = "head,helmet,hat,mask,slot,item,equip,equipment,gear,wear,worn,icon,name,text,txt,button,border,image,panel,inventoryslot,virtualslot",
    MAX_EQUIPMENT_PANEL_OBJECTS = "3",
    MAX_EQUIPMENT_PANEL_WIDGETS_PER_CLASS = "1600",
    MAX_EQUIPMENT_PANEL_WIDGET_REPORTS = "20",
    MAX_EQUIPMENT_GLOBAL_WIDGET_REPORTS = "80",
    MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS = "16",
    MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS_HEAD = "8",
    MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS_TAIL = "8",
    EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW = "37-50",
    MAX_HEAD_TRIGGER_CANDIDATES = "20",
    MAX_HEAD_TRIGGER_DEPTH = "1",
    ENABLE_FILE_LOG = "true",
    ENABLE_CONSOLE_INTERFACE = "true",
    CONSOLE_COMMAND = "ptd",
    CONSOLE_DEFAULT_SESSION = "default",
    ENABLE_DASHBOARD_COMMAND_BRIDGE = "true",
    DASHBOARD_COMMAND_FILE = "dashboard-command.txt",
    DASHBOARD_ACK_FILE = "dashboard-command-ack.txt",
    DASHBOARD_COMMAND_POLL_MS = "1000",
    DASHBOARD_COMMAND_MAX_BYTES = "4096",
    TREASURE_HUNT_TICKS = "15",
    TREASURE_HUNT_INTERVAL_MS = "1000",
    TREASURE_HUNT_STOP_AFTER_PAINT = "true",
}

local runtime_state = {
    loaded_at = os.date("%Y-%m-%d %H:%M:%S"),
    file_log_path = "",
    file_log_status = "not-opened",
    console_status = "not-registered",
    console_sequence = 0,
    session_label = "default",
    last_command_id = "",
    last_command = "",
    last_mark = "",
    last_action = "loaded",
    last_result = "ready",
    last_error = "",
    last_scan_time = "",
    last_target_matches = 0,
    last_target_roots = 0,
    last_target_item = "",
    last_ui_scan_scanned = 0,
    last_ui_scan_stopped_early = false,
    last_display_paints = 0,
    last_icon_paints = 0,
    last_equipment_status = "not-run",
    last_equipment_source = "",
    last_panel_reports = 0,
    last_effect_reports = 0,
    last_effect_rows = 0,
    drunk_status_observed = false,
    drunk_status_source = "not-run",
    drunk_status_name = "",
    drunk_status_description = "",
    drunk_status_last_scan = "",
    drunk_status_last_seen = "",
    drunk_status_last_result = "not-run",
    drunk_status_reports = 0,
    drunk_status_rows = 0,
    drunk_status_scan_mode = "not-run",
    drunk_status_path_candidates = 0,
    drunk_status_text_reads = 0,
    drunk_status_stopped_early = false,
    rum_long_effect_observed = false,
    rum_long_effect_source = "not-run",
    rum_long_effect_name = "",
    rum_long_effect_description = "",
    rum_long_effect_last_seen = "",
    rum_long_effect_last_seen_epoch = 0,
    rum_long_effect_reports = 0,
    local_timed_buff_name = "Rum Delusion",
    local_timed_buff_source = "not-run",
    local_timed_buff_started_at = "",
    local_timed_buff_started_epoch = 0,
    local_timed_buff_expires_at = "",
    local_timed_buff_expires_epoch = 0,
    local_timed_buff_last_refresh_reason = "not-run",
    local_timed_buff_refresh_count = 0,
    trigger_target_id = "conquistador_helmet",
    trigger_observed = false,
    trigger_source = "not-run",
    trigger_status_name = "",
    trigger_status_description = "",
    trigger_last_scan = "",
    trigger_last_scan_epoch = 0,
    trigger_last_seen = "",
    trigger_last_seen_epoch = 0,
    trigger_last_result = "not-run",
    helmet_identity_observed = false,
    helmet_identity_source = "not-run",
    helmet_identity_last_scan = "",
    helmet_identity_last_seen = "",
    helmet_identity_last_result = "not-run",
    helmet_identity_matches = 0,
    helmet_identity_candidates = 0,
    last_paint_gate = "not-run",
    last_paint_gate_reason = "",
    last_paint_gate_source = "",
    dashboard_bridge_status = "not-started",
    dashboard_command_file = "",
    dashboard_ack_file = "",
    last_dashboard_command_id = "",
    last_dashboard_command = "",
    last_dashboard_result = "",
    last_dashboard_poll_time = "",
    treasure_hunt_armed = false,
    treasure_hunt_remaining = 0,
    treasure_hunt_successes = 0,
    treasure_hunt_target = "any",
    treasure_hunt_last = "not-armed",
    delayed_paint_pending = false,
    delayed_paint_target = "any",
    delayed_paint_delay_seconds = 0,
    delayed_paint_armed_at = "",
    delayed_paint_last = "not-armed",
    currency_lore_status = "not-loaded",
    currency_lore_config_path = "",
    currency_lore_last_pool = "",
    currency_lore_last_id = "",
    currency_lore_last_message = "",
    currency_lore_market_state = "inactive",
    currency_lore_market_provider = "",
    currency_lore_direct_message = "",
    currency_lore_loaded_themes = 0,
    currency_lore_invalid_themes = 0,
    currency_lore_active_themes = "",
}

trigger_targets = {
    {
        id = "conquistador_helmet",
        name = "Conquistador's Helmet",
        item_params = "/R5BusinessRules/InventoryItems/Equipments/Armor/DA_EID_Armor_Conquistador_Base_Head.DA_EID_Armor_Conquistador_Base_Head",
        item_tag = "EquipData.Armor.Conquistador.Base.Head",
        slot_tag = "Inventory.ItemType.Armor.Head",
        status_names = "Conquistador, Bulwark",
        status_descriptions = "Damage resistance / Bulwark",
        evidence = "Agent item export plus v0.27/v0.29 Character Info status rows",
        mode = "active-gates-paint",
    },
    {
        id = "drunk_consumable_status",
        name = "Alcohol / drunk consumable status",
        item_params = "<candidate-not-proven>",
        item_tag = "<candidate-not-proven>",
        slot_tag = "<consumable-status>",
        status_names = "Drunk, intoxicated, alcohol, rum, grog, ale, beer, wine",
        status_descriptions = "Alcohol/intoxication/hallucination movement or UI effects",
        evidence = "project-contributor-input 2026-05-21: alcohol may briefly move UI; runtime status row not proven yet",
        mode = "scout-only-not-gated",
    },
    {
        id = "ancient_peoples_mask",
        name = "Ancient Peoples' Mask",
        item_params = "/R5BusinessRules/InventoryItems/Equipments/Armor/DA_EID_Armor_Mask_Senkamati_T03.DA_EID_Armor_Mask_Senkamati_T03",
        item_tag = "EquipData.Armor.Mask.Senkamati.T03",
        slot_tag = "Inventory.ItemType.Armor.Head",
        status_names = "<none-proven>",
        status_descriptions = "<none-proven>",
        evidence = "Agent item catalog only; no runtime trigger evidence yet",
        mode = "backlog-catalog-only",
    },
}

local log_info

local currency_lore_config = {
    settings = {
        enabled = true,
        enableDrownedMerchantIntegration = true,
        marketMessagePriority = true,
        rotationIntervalSeconds = 10,
        preventImmediateRepeats = true,
        maxMessageLength = 80,
        debugLogging = false,
        messageSeparator = " - ",
        themeDirectory = "Config/CurrencyLoreTooltip/themes",
        activeThemeIds = { "false_treasure_directions", "rum_delusion_default", "drowned_merchant_default" },
        fallbackToOriginalTooltip = true,
        allowSecondLine = false,
        showMessagesWhenTooltipHidden = false,
        marketStateFile = "CurrencyLoreMarketState.txt",
    },
    amountTiers = {
        zero = { min = 0, max = 0 },
        low = { min = 1, max = 49 },
        modest = { min = 50, max = 249 },
        comfortable = { min = 250, max = 999 },
        wealthy = { min = 1000, max = 4999 },
        absurd = { min = 5000, max = 999999999 },
    },
    amountTierOrder = { "zero", "low", "modest", "comfortable", "wealthy", "absurd" },
    themes = {},
    messages = {},
    marketWindows = {},
    loadedThemeSignature = "",
}

local currency_lore_state = {
    config_loaded = false,
    last_context_key = "",
    last_pool_key = "",
    last_message_id = "",
    last_message = "",
    last_refresh_at = 0,
    last_rotation_interval = 10,
    pool_indices = {},
    last_message_by_pool = {},
    last_message_id_by_pool = {},
    message_last_selected_at = {},
    message_use_counts = {},
    random_seeded = false,
}

local function script_dir()
    local src = debug.getinfo(1, "S").source or ""
    local path = src:sub(1, 1) == "@" and src:sub(2) or src
    return path:match("^(.*[/\\])") or ""
end

local function path_join(base, child)
    child = tostring(child or "")
    if child:match("^%a:[/\\]") or child:sub(1, 1) == "/" or child:sub(1, 1) == "\\" then
        return child
    end
    base = tostring(base or "")
    if base == "" or base:sub(-1) == "/" or base:sub(-1) == "\\" then
        return base .. child
    end
    return base .. "/" .. child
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

    config.MAX_OBJECTS_PER_CLASS = tonumber(config.MAX_OBJECTS_PER_CLASS) or 120
    config.MAX_TOTAL_MATCHES = tonumber(config.MAX_TOTAL_MATCHES) or 80
    config.MAX_CONTEXT_MATCHES = tonumber(config.MAX_CONTEXT_MATCHES) or config.MAX_TOTAL_MATCHES
    config.MAX_TARGET_MATCHES = tonumber(config.MAX_TARGET_MATCHES) or config.MAX_TOTAL_MATCHES
    config.MAX_DISPLAY_PAINTS = tonumber(config.MAX_DISPLAY_PAINTS) or 12
    if config.MAX_DISPLAY_PAINTS < 1 then config.MAX_DISPLAY_PAINTS = 1 end
    if config.MAX_DISPLAY_PAINTS > 12 then config.MAX_DISPLAY_PAINTS = 12 end
    config.STOP_UI_SCAN_AFTER_TARGET_ROOTS = tostring(config.STOP_UI_SCAN_AFTER_TARGET_ROOTS or "true"):lower()
    config.MAX_TOOLTIP_ROOTS = tonumber(config.MAX_TOOLTIP_ROOTS) or 1
    if config.MAX_TOOLTIP_ROOTS < 1 then config.MAX_TOOLTIP_ROOTS = 1 end
    if config.MAX_TOOLTIP_ROOTS > 8 then config.MAX_TOOLTIP_ROOTS = 8 end
    config.MAX_ICON_COUNT_PAINTS = tonumber(config.MAX_ICON_COUNT_PAINTS) or 6
    config.ICON_COUNT_VALUE_MIN = tonumber(config.ICON_COUNT_VALUE_MIN) or 2
    config.ICON_COUNT_VALUE_MAX = tonumber(config.ICON_COUNT_VALUE_MAX) or 9998
    config.MAX_PROPERTIES_PER_OBJECT = tonumber(config.MAX_PROPERTIES_PER_OBJECT) or 12
    config.MAX_VALUE_LENGTH = tonumber(config.MAX_VALUE_LENGTH) or 160
    config.SCAN_CLASS_LIST = split_csv(config.SCAN_CLASSES, false)
    config.NAME_PATTERNS = split_csv(config.NAME_FILTER, true)
    config.FOCUS_PATH_PATTERNS = split_csv(config.FOCUS_PATH_FILTER, true)
    config.EXCLUDE_PATH_PATTERNS = split_csv(config.EXCLUDE_PATH_FILTER, true)
    config.TARGET_TEXT_PATTERNS = split_csv(config.TARGET_TEXT_FILTER, true)
    config.TEXT_VALUE_PATTERNS = split_csv(config.TEXT_VALUE_FILTER, true)
    config.DISPLAY_PAINT_CLASS_LIST = split_csv(config.DISPLAY_PAINT_CLASSES, false)
    config.DISPLAY_PAINT_NAME_PATTERNS = split_csv(config.DISPLAY_PAINT_NAME_FILTER, true)
    config.DISPLAY_PAINT_PATH_PATTERNS = split_csv(config.DISPLAY_PAINT_PATH_FILTER, true)
    config.DISPLAY_PAINT_RETRY_LIST = split_csv(config.DISPLAY_PAINT_RETRY_MS, false)
    config.DELAYED_PAINT_MIN_SECONDS = tonumber(config.DELAYED_PAINT_MIN_SECONDS) or 1
    if config.DELAYED_PAINT_MIN_SECONDS < 1 then config.DELAYED_PAINT_MIN_SECONDS = 1 end
    config.DELAYED_PAINT_MAX_SECONDS = tonumber(config.DELAYED_PAINT_MAX_SECONDS) or 15
    if config.DELAYED_PAINT_MAX_SECONDS < config.DELAYED_PAINT_MIN_SECONDS then
        config.DELAYED_PAINT_MAX_SECONDS = config.DELAYED_PAINT_MIN_SECONDS
    end
    if config.DELAYED_PAINT_MAX_SECONDS > 60 then config.DELAYED_PAINT_MAX_SECONDS = 60 end
    config.DELAYED_PAINT_SECONDS = tonumber(config.DELAYED_PAINT_SECONDS) or 5
    if config.DELAYED_PAINT_SECONDS < config.DELAYED_PAINT_MIN_SECONDS then
        config.DELAYED_PAINT_SECONDS = config.DELAYED_PAINT_MIN_SECONDS
    end
    if config.DELAYED_PAINT_SECONDS > config.DELAYED_PAINT_MAX_SECONDS then
        config.DELAYED_PAINT_SECONDS = config.DELAYED_PAINT_MAX_SECONDS
    end
    config.ICON_COUNT_PAINT_CLASS_LIST = split_csv(config.ICON_COUNT_PAINT_CLASSES, false)
    config.ICON_COUNT_NAME_PATTERNS = split_csv(config.ICON_COUNT_NAME_FILTER, true)
    config.ICON_COUNT_PATH_PATTERNS = split_csv(config.ICON_COUNT_PATH_FILTER, true)
    config.ICON_COUNT_EXCLUDE_PATH_PATTERNS = split_csv(config.ICON_COUNT_EXCLUDE_PATH_FILTER, true)
    config.ICON_COUNT_PAINT_RETRY_LIST = split_csv(config.ICON_COUNT_PAINT_RETRY_MS, false)
    config.PRINT_PROPERTY_CATALOG = tostring(config.PRINT_PROPERTY_CATALOG):lower()
    config.PRINT_TEXT_VALUES = tostring(config.PRINT_TEXT_VALUES):lower()
    config.REPORT_ALL_TEXT_WIDGETS = tostring(config.REPORT_ALL_TEXT_WIDGETS):lower()
    config.TRACE_TOOLTIP_SURFACES = tostring(config.TRACE_TOOLTIP_SURFACES or "true"):lower()
    config.SKIP_ALREADY_PAINTED_TOOLTIP_ROOTS = tostring(config.SKIP_ALREADY_PAINTED_TOOLTIP_ROOTS or "true"):lower()
    config.ENABLE_DISPLAY_PAINT = tostring(config.ENABLE_DISPLAY_PAINT):lower()
    config.ENABLE_ICON_COUNT_PAINT = tostring(config.ENABLE_ICON_COUNT_PAINT):lower()
    config.ICON_COUNT_REQUIRE_NAME_MATCH = tostring(config.ICON_COUNT_REQUIRE_NAME_MATCH):lower()
    config.INCLUDE_DEFAULTS = tostring(config.INCLUDE_DEFAULTS):lower()
    config.ENABLE_CURRENCY_LORE_MESSAGES = tostring(config.ENABLE_CURRENCY_LORE_MESSAGES or "true"):lower()
    config.CURRENCY_LORE_CONFIG_FILE = trim(config.CURRENCY_LORE_CONFIG_FILE or "Config/CurrencyLoreTooltip/settings.json")
    config.CURRENCY_LORE_THEME_DIR = trim(config.CURRENCY_LORE_THEME_DIR or "Config/CurrencyLoreTooltip/themes")
    config.CURRENCY_LORE_ACTIVE_THEME_IDS = trim(config.CURRENCY_LORE_ACTIVE_THEME_IDS or "")
    config.ENABLE_DROWNED_MERCHANT_INTEGRATION = tostring(config.ENABLE_DROWNED_MERCHANT_INTEGRATION or "true"):lower()
    config.CURRENCY_LORE_MARKET_MESSAGE_PRIORITY = tostring(config.CURRENCY_LORE_MARKET_MESSAGE_PRIORITY or "true"):lower()
    config.CURRENCY_LORE_ROTATION_INTERVAL_SECONDS = tonumber(config.CURRENCY_LORE_ROTATION_INTERVAL_SECONDS) or 10
    if config.CURRENCY_LORE_ROTATION_INTERVAL_SECONDS < 1 then config.CURRENCY_LORE_ROTATION_INTERVAL_SECONDS = 1 end
    if config.CURRENCY_LORE_ROTATION_INTERVAL_SECONDS > 300 then config.CURRENCY_LORE_ROTATION_INTERVAL_SECONDS = 300 end
    config.CURRENCY_LORE_PREVENT_IMMEDIATE_REPEATS = tostring(config.CURRENCY_LORE_PREVENT_IMMEDIATE_REPEATS or "true"):lower()
    config.CURRENCY_LORE_MAX_MESSAGE_LENGTH = tonumber(config.CURRENCY_LORE_MAX_MESSAGE_LENGTH) or 80
    if config.CURRENCY_LORE_MAX_MESSAGE_LENGTH < 16 then config.CURRENCY_LORE_MAX_MESSAGE_LENGTH = 16 end
    if config.CURRENCY_LORE_MAX_MESSAGE_LENGTH > 180 then config.CURRENCY_LORE_MAX_MESSAGE_LENGTH = 180 end
    config.CURRENCY_LORE_DEBUG_LOGGING = tostring(config.CURRENCY_LORE_DEBUG_LOGGING or "false"):lower()
    config.DROWNED_MERCHANT_STATE_FILE = trim(config.DROWNED_MERCHANT_STATE_FILE or "CurrencyLoreMarketState.txt")
    config.STATUS_SCAN_CLASS_LIST = split_csv(config.STATUS_SCAN_CLASSES, false)
    config.STATUS_OBJECT_PATTERNS = split_csv(config.STATUS_OBJECT_FILTER, true)
    config.STATUS_PROPERTY_PATTERNS = split_csv(config.STATUS_PROPERTY_FILTER, true)
    config.STATUS_FUNCTION_PATTERNS = split_csv(config.STATUS_FUNCTION_FILTER, true)
    config.MAX_STATUS_OBJECTS_PER_CLASS = tonumber(config.MAX_STATUS_OBJECTS_PER_CLASS) or 80
    config.MAX_STATUS_OBJECT_REPORTS = tonumber(config.MAX_STATUS_OBJECT_REPORTS) or 32
    config.MAX_STATUS_PROPERTIES_PER_OBJECT = tonumber(config.MAX_STATUS_PROPERTIES_PER_OBJECT) or 18
    config.MAX_STATUS_COMPONENTS = tonumber(config.MAX_STATUS_COMPONENTS) or 28
    config.MAX_STATUS_CLASS_HUNT_CLASSES = tonumber(config.MAX_STATUS_CLASS_HUNT_CLASSES) or 2000
    config.MAX_STATUS_CLASS_HUNT_RESULTS = tonumber(config.MAX_STATUS_CLASS_HUNT_RESULTS) or 140
    config.STATUS_EFFECT_TEXT_CLASS_LIST = split_csv(config.STATUS_EFFECT_TEXT_CLASSES, false)
    config.STATUS_EFFECT_TEXT_PATTERNS = split_csv(config.STATUS_EFFECT_TEXT_FILTER, true)
    config.STATUS_EFFECT_PATH_PATTERNS = split_csv(config.STATUS_EFFECT_PATH_FILTER, true)
    config.MAX_STATUS_EFFECT_TEXT_OBJECTS = tonumber(config.MAX_STATUS_EFFECT_TEXT_OBJECTS) or 1200
    config.MAX_STATUS_EFFECT_TEXT_REPORTS = tonumber(config.MAX_STATUS_EFFECT_TEXT_REPORTS) or 40
    config.MAX_STATUS_EFFECT_ROWS = tonumber(config.MAX_STATUS_EFFECT_ROWS) or 16
    config.DRUNK_STATUS_TEXT_PATTERNS = split_csv(config.DRUNK_STATUS_TEXT_FILTER, true)
    config.DRUNK_STATUS_PATH_PATTERNS = split_csv(config.DRUNK_STATUS_PATH_FILTER, true)
    config.RUM_LONG_EFFECT_NAME_PATTERNS = split_csv(config.RUM_LONG_EFFECT_NAME_FILTER, true)
    config.DRUNK_STATUS_SCAN_MODE = trim(config.DRUNK_STATUS_SCAN_MODE or "long-effect-focused"):lower()
    if config.DRUNK_STATUS_SCAN_MODE == "" then config.DRUNK_STATUS_SCAN_MODE = "long-effect-focused" end
    config.MAX_DRUNK_STATUS_TEXT_OBJECTS = tonumber(config.MAX_DRUNK_STATUS_TEXT_OBJECTS) or 1200
    config.MAX_DRUNK_STATUS_TEXT_REPORTS = tonumber(config.MAX_DRUNK_STATUS_TEXT_REPORTS) or 8
    config.MAX_DRUNK_STATUS_ROWS = tonumber(config.MAX_DRUNK_STATUS_ROWS) or 4
    config.MAX_DRUNK_LONG_EFFECT_TEXT_READS = tonumber(config.MAX_DRUNK_LONG_EFFECT_TEXT_READS) or 80
    if config.MAX_DRUNK_LONG_EFFECT_TEXT_READS < 1 then config.MAX_DRUNK_LONG_EFFECT_TEXT_READS = 1 end
    if config.MAX_DRUNK_LONG_EFFECT_TEXT_READS > 400 then config.MAX_DRUNK_LONG_EFFECT_TEXT_READS = 400 end
    config.DRUNK_LONG_EFFECT_STOP_AFTER_OBSERVED = tostring(config.DRUNK_LONG_EFFECT_STOP_AFTER_OBSERVED or "true"):lower()
    config.RUM_LONG_EFFECT_ALLOW_PAINT = tostring(config.RUM_LONG_EFFECT_ALLOW_PAINT or "true"):lower()
    config.RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS = tonumber(config.RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS) or 60
    if config.RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS < 1 then config.RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS = 1 end
    if config.RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS > 3600 then config.RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS = 3600 end
    config.RUM_DELUSION_TIMED_BUFF_ENABLED = tostring(config.RUM_DELUSION_TIMED_BUFF_ENABLED or "true"):lower()
    config.RUM_DELUSION_TIMED_BUFF_NAME = trim(config.RUM_DELUSION_TIMED_BUFF_NAME or "Rum Delusion")
    if config.RUM_DELUSION_TIMED_BUFF_NAME == "" then config.RUM_DELUSION_TIMED_BUFF_NAME = "Rum Delusion" end
    config.RUM_DELUSION_TIMED_BUFF_SECONDS = tonumber(config.RUM_DELUSION_TIMED_BUFF_SECONDS) or tonumber(config.RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS) or 60
    if config.RUM_DELUSION_TIMED_BUFF_SECONDS < 1 then config.RUM_DELUSION_TIMED_BUFF_SECONDS = 1 end
    if config.RUM_DELUSION_TIMED_BUFF_SECONDS > 3600 then config.RUM_DELUSION_TIMED_BUFF_SECONDS = 3600 end
    runtime_state.local_timed_buff_name = config.RUM_DELUSION_TIMED_BUFF_NAME
    config.TRIGGER_TARGET_ID = trim(config.TRIGGER_TARGET_ID or "conquistador_helmet")
    if config.TRIGGER_TARGET_ID == "" then config.TRIGGER_TARGET_ID = "conquistador_helmet" end
    config.TRIGGER_REQUIRE_FOR_PAINT = tostring(config.TRIGGER_REQUIRE_FOR_PAINT or "false"):lower()
    config.TRIGGER_OBSERVATION_TTL_SECONDS = tonumber(config.TRIGGER_OBSERVATION_TTL_SECONDS) or 60
    if config.TRIGGER_OBSERVATION_TTL_SECONDS < 1 then config.TRIGGER_OBSERVATION_TTL_SECONDS = 1 end
    if config.TRIGGER_OBSERVATION_TTL_SECONDS > 3600 then config.TRIGGER_OBSERVATION_TTL_SECONDS = 3600 end
    config.TRIGGER_STATUS_NAME_PATTERNS = split_csv(config.TRIGGER_STATUS_NAME_FILTER, true)
    config.TRIGGER_STATUS_DESCRIPTION_PATTERNS = split_csv(config.TRIGGER_STATUS_DESCRIPTION_FILTER, true)
    config.ENABLE_HELMET_IDENTITY_SCOUT = tostring(config.ENABLE_HELMET_IDENTITY_SCOUT or "false"):lower()
    config.HELMET_IDENTITY_TARGET_PATTERNS = split_csv(config.HELMET_IDENTITY_TARGET_FILTER, true)
    config.HELMET_IDENTITY_PROPERTY_LIST = split_csv(config.HELMET_IDENTITY_PROPERTY_FILTER, false)
    config.MAX_HELMET_IDENTITY_ARRAY_ENTRIES = tonumber(config.MAX_HELMET_IDENTITY_ARRAY_ENTRIES) or 16
    config.MAX_HELMET_IDENTITY_CANDIDATES = tonumber(config.MAX_HELMET_IDENTITY_CANDIDATES) or 24
    config.HELMET_IDENTITY_ARRAY_INDEX_WINDOW_START, config.HELMET_IDENTITY_ARRAY_INDEX_WINDOW_END = tostring(config.HELMET_IDENTITY_ARRAY_INDEX_WINDOW or ""):match("^(%d+)%s*%-%s*(%d+)$")
    config.HELMET_IDENTITY_ARRAY_INDEX_WINDOW_START = tonumber(config.HELMET_IDENTITY_ARRAY_INDEX_WINDOW_START) or 0
    config.HELMET_IDENTITY_ARRAY_INDEX_WINDOW_END = tonumber(config.HELMET_IDENTITY_ARRAY_INDEX_WINDOW_END) or 0
    runtime_state.trigger_target_id = config.TRIGGER_TARGET_ID
    config.STATUS_BUFF_WIDGET_CLASS_LIST = split_csv(config.STATUS_BUFF_WIDGET_CLASSES, false)
    config.STATUS_BUFF_WIDGET_PATTERNS = split_csv(config.STATUS_BUFF_WIDGET_FILTER, true)
    config.STATUS_BUFF_PROPERTY_PATTERNS = split_csv(config.STATUS_BUFF_PROPERTY_FILTER, true)
    config.ENABLE_STATUS_ROW_FIELD_SCOUT = tostring(config.ENABLE_STATUS_ROW_FIELD_SCOUT or "false"):lower()
    config.ENABLE_STATUS_BUFF_WIDGET_SCOUT = tostring(config.ENABLE_STATUS_BUFF_WIDGET_SCOUT or "false"):lower()
    config.ENABLE_STATUS_STRUCT_PROBE = tostring(config.ENABLE_STATUS_STRUCT_PROBE or "false"):lower()
    config.MAX_STATUS_BUFF_WIDGET_OBJECTS = tonumber(config.MAX_STATUS_BUFF_WIDGET_OBJECTS) or 18
    config.MAX_STATUS_BUFF_WIDGET_REPORTS = tonumber(config.MAX_STATUS_BUFF_WIDGET_REPORTS) or 12
    config.MAX_STATUS_BUFF_WIDGET_PROPERTIES = tonumber(config.MAX_STATUS_BUFF_WIDGET_PROPERTIES) or 24
    config.STATUS_ROW_FIELD_NAME_LIST = split_csv(config.STATUS_ROW_FIELD_NAMES, false)
    config.STATUS_ROW_FIELD_NESTED_NAME_LIST = split_csv(config.STATUS_ROW_FIELD_NESTED_NAMES, false)
    config.MAX_STATUS_ROW_OBJECTS = tonumber(config.MAX_STATUS_ROW_OBJECTS) or 8
    config.MAX_STATUS_ROW_FIELDS = tonumber(config.MAX_STATUS_ROW_FIELDS) or 8
    config.MAX_STATUS_ROW_FIELD_PROPERTIES = tonumber(config.MAX_STATUS_ROW_FIELD_PROPERTIES) or 10
    config.EQUIPMENT_ENTRY_PATTERNS = split_csv(config.EQUIPMENT_ENTRY_FILTER, true)
    config.MAX_EQUIPMENT_SLOT_ENTRIES = tonumber(config.MAX_EQUIPMENT_SLOT_ENTRIES) or 90
    config.MAX_EQUIPMENT_ITEM_ENTRIES = tonumber(config.MAX_EQUIPMENT_ITEM_ENTRIES) or 40
    config.MAX_EQUIPMENT_ENTRY_PROPERTIES = tonumber(config.MAX_EQUIPMENT_ENTRY_PROPERTIES) or 14
    config.MAX_UI_EQUIPMENT_OBJECTS_PER_CLASS = tonumber(config.MAX_UI_EQUIPMENT_OBJECTS_PER_CLASS) or 8
    config.EQUIPMENT_PANEL_WIDGET_CLASS_LIST = split_csv(config.EQUIPMENT_PANEL_WIDGET_CLASSES, false)
    config.EQUIPMENT_PANEL_WIDGET_PATTERNS = split_csv(config.EQUIPMENT_PANEL_WIDGET_FILTER, true)
    config.MAX_EQUIPMENT_PANEL_OBJECTS = tonumber(config.MAX_EQUIPMENT_PANEL_OBJECTS) or 3
    config.MAX_EQUIPMENT_PANEL_WIDGETS_PER_CLASS = tonumber(config.MAX_EQUIPMENT_PANEL_WIDGETS_PER_CLASS) or 3000
    config.MAX_EQUIPMENT_PANEL_WIDGET_REPORTS = tonumber(config.MAX_EQUIPMENT_PANEL_WIDGET_REPORTS) or 120
    config.MAX_EQUIPMENT_GLOBAL_WIDGET_REPORTS = tonumber(config.MAX_EQUIPMENT_GLOBAL_WIDGET_REPORTS) or 24
    config.MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS = tonumber(config.MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS) or 8
    config.MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS_HEAD = tonumber(config.MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS_HEAD) or 8
    config.MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS_TAIL = tonumber(config.MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS_TAIL) or 8
    config.EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW_START, config.EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW_END = tostring(config.EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW or ""):match("^(%d+)%s*%-%s*(%d+)$")
    config.EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW_START = tonumber(config.EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW_START) or 0
    config.EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW_END = tonumber(config.EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW_END) or 0
    config.MAX_HEAD_TRIGGER_CANDIDATES = tonumber(config.MAX_HEAD_TRIGGER_CANDIDATES) or 80
    config.MAX_HEAD_TRIGGER_DEPTH = tonumber(config.MAX_HEAD_TRIGGER_DEPTH) or 2
    config.ENABLE_FILE_LOG = tostring(config.ENABLE_FILE_LOG):lower()
    config.ENABLE_CONSOLE_INTERFACE = tostring(config.ENABLE_CONSOLE_INTERFACE):lower()
    config.CONSOLE_COMMAND = trim(config.CONSOLE_COMMAND or "ptd")
    config.CONSOLE_DEFAULT_SESSION = trim(config.CONSOLE_DEFAULT_SESSION or "default")
    config.ENABLE_DASHBOARD_COMMAND_BRIDGE = tostring(config.ENABLE_DASHBOARD_COMMAND_BRIDGE or "true"):lower()
    config.DASHBOARD_COMMAND_FILE = trim(config.DASHBOARD_COMMAND_FILE or "dashboard-command.txt")
    config.DASHBOARD_ACK_FILE = trim(config.DASHBOARD_ACK_FILE or "dashboard-command-ack.txt")
    config.DASHBOARD_COMMAND_POLL_MS = tonumber(config.DASHBOARD_COMMAND_POLL_MS) or 1000
    if config.DASHBOARD_COMMAND_POLL_MS < 250 then config.DASHBOARD_COMMAND_POLL_MS = 250 end
    if config.DASHBOARD_COMMAND_POLL_MS > 10000 then config.DASHBOARD_COMMAND_POLL_MS = 10000 end
    config.DASHBOARD_COMMAND_MAX_BYTES = tonumber(config.DASHBOARD_COMMAND_MAX_BYTES) or 4096
    if config.DASHBOARD_COMMAND_MAX_BYTES < 256 then config.DASHBOARD_COMMAND_MAX_BYTES = 256 end
    if config.DASHBOARD_COMMAND_MAX_BYTES > 65536 then config.DASHBOARD_COMMAND_MAX_BYTES = 65536 end
    config.TREASURE_HUNT_TICKS = tonumber(config.TREASURE_HUNT_TICKS) or 15
    if config.TREASURE_HUNT_TICKS < 1 then config.TREASURE_HUNT_TICKS = 1 end
    if config.TREASURE_HUNT_TICKS > 60 then config.TREASURE_HUNT_TICKS = 60 end
    config.TREASURE_HUNT_INTERVAL_MS = tonumber(config.TREASURE_HUNT_INTERVAL_MS) or 1000
    if config.TREASURE_HUNT_INTERVAL_MS < 250 then config.TREASURE_HUNT_INTERVAL_MS = 250 end
    if config.TREASURE_HUNT_INTERVAL_MS > 5000 then config.TREASURE_HUNT_INTERVAL_MS = 5000 end
    config.TREASURE_HUNT_STOP_AFTER_PAINT = tostring(config.TREASURE_HUNT_STOP_AFTER_PAINT or "false"):lower()
    runtime_state.session_label = config.CONSOLE_DEFAULT_SESSION ~= "" and config.CONSOLE_DEFAULT_SESSION or "default"
end

local log_file_handle = nil

local function open_log_file()
    if config.ENABLE_FILE_LOG ~= "true" then return end
    local dir = script_dir()
    local p = (dir ~= "" and (dir .. MOD_NAME .. ".log")) or (MOD_NAME .. ".log")
    runtime_state.file_log_path = p
    local h = io.open(p, "a")
    if h then
        log_file_handle = h
        runtime_state.file_log_status = "enabled"
        h:write(string.format("\n--- %s %s session %s ---\n", MOD_NAME, MOD_VERSION, os.date("%Y-%m-%d %H:%M:%S")))
        h:flush()
        print(LOG_PREFIX .. " file-log enabled path=" .. p)
    else
        runtime_state.file_log_status = "failed"
        print(LOG_PREFIX .. " file-log failed path=" .. p)
    end
end

function log_info(message)
    if config.LOG_LEVEL ~= "quiet" then
        print(LOG_PREFIX .. " " .. message)
    end
    if log_file_handle then
        log_file_handle:write(string.format("[%s] %s\n", os.date("%H:%M:%S"), message))
        log_file_handle:flush()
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

local function is_live_object(obj)
    if not is_valid(obj) then return false end
    if config.INCLUDE_DEFAULTS == "true" or config.INCLUDE_DEFAULTS == "1" then
        return true
    end
    local name = safe_fullname(obj) or ""
    return not name:find("Default__", 1, true)
end

local function matches_any(text, patterns)
    local lower = tostring(text or ""):lower()
    for _, pattern in ipairs(patterns or {}) do
        if lower:find(pattern, 1, true) then return true end
    end
    return false
end

local function text_signature(text_values)
    local parts = {}
    for _, item in ipairs(text_values or {}) do
        local text = trim(item.text or "")
        if text ~= "" and text ~= "<userdata>" then
            parts[#parts + 1] = text
        end
    end
    return table.concat(parts, "|")
end

local collect_text_values

local function tooltip_root(fullname)
    local root = tostring(fullname or ""):match("^(.-WBP_Tooltip_Item_C_%d+%.WidgetTree_%d+)")
    return root
end

local function target_item_from_text(text)
    local lower = tostring(text or ""):lower()
    local has_piastre = lower:find("piastre", 1, true) ~= nil
    local has_guinea = lower:find("guinea", 1, true) ~= nil
    if has_piastre and has_guinea then return "mixed" end
    if has_piastre then return "piastre" end
    if has_guinea then return "guinea" end
    return "treasure"
end

local function normalized_treasure_target(target)
    local lower = tostring(target or ""):lower()
    if lower == "piastre" or lower == "piastres" then return "piastre" end
    if lower == "guinea" or lower == "guineas" then return "guinea" end
    return "any"
end

local function treasure_target_filter(target)
    local normalized = normalized_treasure_target(target)
    return normalized ~= "any" and normalized or ""
end

local function full_stack_text_for_item(item_name)
    if item_name == "piastre" then
        return tostring(config.PIASTRE_FULL_STACK_TEXT or config.DISPLAY_PAINT_TEXT or "9999")
    end
    if item_name == "guinea" then
        return tostring(config.GUINEA_FULL_STACK_TEXT or config.DISPLAY_PAINT_TEXT or "9999")
    end
    return tostring(config.DISPLAY_PAINT_TEXT or "9999")
end

local function first_target_item(target_roots)
    for _, entry in ipairs(target_roots or {}) do
        if type(entry) == "table" and entry.item then
            return entry.item
        end
    end
    return "treasure"
end

local function is_target_name_candidate(fname, fullname)
    local name = tostring(fname or ""):lower()
    local full = tostring(fullname or ""):lower()
    return name == "txt_itemname" and full:find("wbp_tooltip_item", 1, true) ~= nil
end

local function describe_value(value)
    if value == nil then return "nil" end
    local value_type = type(value)
    if value_type == "string" or value_type == "number" or value_type == "boolean" then
        return tostring(value)
    end
    if value_type ~= "userdata" and value_type ~= "table" then
        return "<" .. value_type .. ">"
    end

    local ok_fullname, fullname = pcall(function() return value:GetFullName() end)
    if ok_fullname and fullname then return fullname end

    local ok_name, name = pcall(function() return value:ToString() end)
    if ok_name and name then return tostring(name) end

    local ok_num, num = pcall(function() return value:GetArrayNum() end)
    if ok_num and num then return "Array[" .. tostring(num) .. "]" end

    return "<" .. value_type .. ">"
end

local function safe_property(obj, prop_name)
    if not obj then return nil, false end
    local ok, value = pcall(function() return obj[prop_name] end)
    if ok then return value, true end
    return nil, false
end

local function safe_call(obj, method_name)
    if not obj then return nil, false end
    local method = nil
    local ok_method = pcall(function() method = obj[method_name] end)
    if not ok_method or not method then return nil, false end
    local ok_value, value = pcall(function() return method(obj) end)
    if ok_value then return value, true end
    return nil, false
end

local function truncate(text, max_len)
    text = tostring(text or "")
    if #text <= max_len then return text end
    return text:sub(1, math.max(1, max_len - 3)) .. "..."
end

local function bool_enabled(value)
    local lower = tostring(value or ""):lower()
    return lower == "true" or lower == "1" or lower == "yes" or lower == "on"
end

function tooltip_root_id(root)
    local id = tostring(root or ""):match("WBP_Tooltip_Item_C_([%d]+)")
    return id or "<unknown>"
end

function widget_state_signature(obj)
    local parts = {}
    local checks = { "GetVisibility", "IsVisible", "GetIsEnabled", "GetRenderOpacity" }
    for _, method_name in ipairs(checks) do
        local value, ok = safe_call(obj, method_name)
        if ok then
            parts[#parts + 1] = method_name .. "=" .. truncate(describe_value(value), 40)
        end
    end
    if #parts == 0 then return "<unreadable>" end
    return table.concat(parts, ",")
end

function tooltip_surface_hint(fullname)
    local lower = tostring(fullname or ""):lower()
    if lower:find("longeffect", 1, true) then return "long-effect-tooltip" end
    if lower:find("toolbelt", 1, true) or lower:find("hotbar", 1, true)
        or lower:find("quickslot", 1, true) or lower:find("shortcut", 1, true)
        or lower:find("actionbar", 1, true) then
        return "toolbelt-or-hotbar"
    end
    if lower:find("trade", 1, true) or lower:find("vendor", 1, true)
        or lower:find("shop", 1, true) then
        return "trade-or-vendor"
    end
    if lower:find("chest", 1, true) or lower:find("storage", 1, true)
        or lower:find("container", 1, true) then
        return "container"
    end
    if lower:find("inventory", 1, true) or lower:find("backpack", 1, true)
        or lower:find("equipment", 1, true) or lower:find("slot", 1, true) then
        return "inventory-or-equipment"
    end
    return "unknown"
end

function looks_like_ptd_painted_amount(text)
    local value = tostring(text or "")
    return value:find(" %- ") ~= nil
end

function tooltip_amount_info_for_root(root)
    local best_text = ""
    local best_fullname = ""
    local best_state = "<none>"
    local already_painted = false
    local root_text = tostring(root or "")
    if root_text == "" then return best_text, already_painted, best_fullname, best_state end

    for _, class_name in ipairs(config.DISPLAY_PAINT_CLASS_LIST or {}) do
        local ok_find, objects = pcall(FindAllOf, class_name)
        if ok_find and objects then
            for _, obj in ipairs(objects) do
                if is_live_object(obj) then
                    local fname = safe_fname(obj) or ""
                    local fullname = safe_fullname(obj) or ""
                    local haystack = table.concat({ class_name, safe_class_name(obj) or class_name, fname, fullname }, " ")
                    local name_match = matches_any(fname, config.DISPLAY_PAINT_NAME_PATTERNS)
                    local path_match = matches_any(haystack, config.DISPLAY_PAINT_PATH_PATTERNS)
                    local root_match = root_text ~= "" and fullname:find(root_text, 1, true) == 1
                    if name_match and path_match and root_match then
                        local signature = text_signature(collect_text_values(obj))
                        best_text = signature ~= "" and signature or "<no amount text>"
                        best_fullname = fullname
                        best_state = widget_state_signature(obj)
                        already_painted = looks_like_ptd_painted_amount(signature)
                        return best_text, already_painted, best_fullname, best_state
                    end
                end
            end
        end
    end

    return best_text, already_painted, best_fullname, best_state
end

local function json_decode(text)
    local source = tostring(text or "")
    local index = 1

    local function fail(message)
        error("json " .. tostring(message) .. " at byte " .. tostring(index))
    end

    local function peek()
        return source:sub(index, index)
    end

    local function skip_ws()
        while true do
            local c = peek()
            if c == " " or c == "\t" or c == "\r" or c == "\n" then
                index = index + 1
            else
                break
            end
        end
    end

    local parse_value

    local function parse_string()
        if peek() ~= "\"" then fail("expected string") end
        index = index + 1
        local out = {}
        while index <= #source do
            local c = peek()
            if c == "\"" then
                index = index + 1
                return table.concat(out)
            elseif c == "\\" then
                index = index + 1
                local esc = peek()
                local mapped = {
                    ["\""] = "\"",
                    ["\\"] = "\\",
                    ["/"] = "/",
                    b = "\b",
                    f = "\f",
                    n = "\n",
                    r = "\r",
                    t = "\t",
                }
                if mapped[esc] then
                    out[#out + 1] = mapped[esc]
                    index = index + 1
                elseif esc == "u" then
                    local hex = source:sub(index + 1, index + 4)
                    if not hex:match("^%x%x%x%x$") then fail("invalid unicode escape") end
                    out[#out + 1] = "?"
                    index = index + 5
                else
                    fail("invalid escape")
                end
            else
                out[#out + 1] = c
                index = index + 1
            end
        end
        fail("unterminated string")
    end

    local function parse_number()
        local start = index
        local c = peek()
        if c == "-" then index = index + 1 end
        while peek():match("%d") do index = index + 1 end
        if peek() == "." then
            index = index + 1
            while peek():match("%d") do index = index + 1 end
        end
        c = peek()
        if c == "e" or c == "E" then
            index = index + 1
            c = peek()
            if c == "+" or c == "-" then index = index + 1 end
            while peek():match("%d") do index = index + 1 end
        end
        local value = tonumber(source:sub(start, index - 1))
        if value == nil then fail("invalid number") end
        return value
    end

    local function parse_array()
        if peek() ~= "[" then fail("expected array") end
        index = index + 1
        skip_ws()
        local out = {}
        if peek() == "]" then
            index = index + 1
            return out
        end
        while true do
            out[#out + 1] = parse_value()
            skip_ws()
            local c = peek()
            if c == "]" then
                index = index + 1
                return out
            elseif c == "," then
                index = index + 1
                skip_ws()
            else
                fail("expected array separator")
            end
        end
    end

    local function parse_object()
        if peek() ~= "{" then fail("expected object") end
        index = index + 1
        skip_ws()
        local out = {}
        if peek() == "}" then
            index = index + 1
            return out
        end
        while true do
            skip_ws()
            local key = parse_string()
            skip_ws()
            if peek() ~= ":" then fail("expected object separator") end
            index = index + 1
            out[key] = parse_value()
            skip_ws()
            local c = peek()
            if c == "}" then
                index = index + 1
                return out
            elseif c == "," then
                index = index + 1
                skip_ws()
            else
                fail("expected object comma")
            end
        end
    end

    function parse_value()
        skip_ws()
        local c = peek()
        if c == "\"" then return parse_string() end
        if c == "{" then return parse_object() end
        if c == "[" then return parse_array() end
        if c == "-" or c:match("%d") then return parse_number() end
        if source:sub(index, index + 3) == "true" then
            index = index + 4
            return true
        end
        if source:sub(index, index + 4) == "false" then
            index = index + 5
            return false
        end
        if source:sub(index, index + 3) == "null" then
            index = index + 4
            return nil
        end
        fail("unexpected value")
    end

    local ok, value = pcall(parse_value)
    if not ok then return nil, value end
    skip_ws()
    if index <= #source then return nil, "json trailing data at byte " .. tostring(index) end
    return value, nil
end

local function read_text_file(path, max_bytes)
    local f = io.open(path, "r")
    if not f then return nil end
    local text = f:read(max_bytes or "*a")
    f:close()
    return text
end

local function string_list(value)
    local out = {}
    if type(value) ~= "table" then return out end
    for _, item in ipairs(value) do
        if type(item) == "string" then
            local text = trim(item)
            if text ~= "" then out[#out + 1] = text end
        end
    end
    return out
end

local function normalize_market_state(value)
    local lower = tostring(value or ""):lower():gsub("[%s_-]+", "")
    if lower == "open" or lower == "active" or lower == "marketactive" then return "active" end
    if lower == "soon" or lower == "openingsoon" or lower == "marketopeningsoon" then return "openingSoon" end
    if lower == "rare" or lower == "rareoffering" or lower == "rareofferingactive" then return "rareOffering" end
    if lower == "ending" or lower == "endingsoon" or lower == "offeringendingsoon" then return "endingSoon" end
    return "inactive"
end

local function normalize_local_timed_buff_state(value)
    local lower = tostring(value or ""):lower():gsub("[%s_-]+", "")
    if lower == "active" or lower == "running" or lower == "fresh" then return "active" end
    if lower == "expired" or lower == "stale" then return "expired" end
    if lower == "missing" or lower == "notrun" or lower == "none" then return "missing" end
    if lower == "disabled" or lower == "off" then return "disabled" end
    return lower ~= "" and lower or "missing"
end

local function amount_number(amount_text)
    local clean = tostring(amount_text or ""):gsub(",", "")
    if clean:match("^%d+$") then return tonumber(clean) end
    return nil
end

local function currency_display_name(currency_type)
    if currency_type == "piastre" then return "Piastre" end
    if currency_type == "guinea" then return "Guinea" end
    if currency_type == "mixed" then return "purse" end
    return "coin"
end

local function currency_type_for_item(item_name)
    local item = tostring(item_name or ""):lower()
    if item == "piastre" then return "piastre" end
    if item == "guinea" then return "guinea" end
    if item == "mixed" then return "mixed" end
    return "unknown"
end

local function canonical_currency_type(value)
    local lower = tostring(value or ""):lower():gsub("[%s_-]+", "")
    if lower == "piastre" or lower == "piastres" or lower == "silver" then return "piastre" end
    if lower == "guinea" or lower == "guineas" or lower == "gold" then return "guinea" end
    if lower == "mixed" or lower == "purse" or lower == "both" then return "mixed" end
    if lower == "unknown" or lower == "any" or lower == "*" then return "unknown" end
    return lower ~= "" and lower or "unknown"
end

local function canonical_amount_tier(value)
    local lower = tostring(value or ""):lower():gsub("[%s_-]+", "")
    if lower == "zero" or lower == "empty" then return "zero" end
    if lower == "low" or lower == "poor" then return "low" end
    if lower == "modest" then return "modest" end
    if lower == "comfortable" then return "comfortable" end
    if lower == "wealthy" or lower == "rich" then return "wealthy" end
    if lower == "absurd" or lower == "absurdlywealthy" then return "absurd" end
    return lower ~= "" and lower or "unknown"
end

local function canonical_priority(value, fallback)
    local lower = tostring(value or fallback or ""):lower():gsub("[%s_-]+", "")
    if lower == "timedbuff" or lower == "localtimedbuff" or lower == "rumdelusion" or lower == "delusion" then return "TimedBuff" end
    if lower == "raremarket" or lower == "rareoffering" then return "RareMarket" end
    if lower == "market" or lower == "drownedmerchant" then return "Market" end
    if lower == "amounttier" or lower == "tier" then return "AmountTier" end
    if lower == "currencyspecific" or lower == "currency" then return "CurrencySpecific" end
    if lower == "generic" or lower == "idle" then return "Generic" end
    return "Fallback"
end

local function priority_for_pool(pool_name)
    local pool = tostring(pool_name or "")
    if pool == "rumDelusion" or pool == "rum_delusion" or pool == "timedBuff" or pool == "localTimedBuff" then return "TimedBuff" end
    if pool == "rareOffering" then return "RareMarket" end
    if pool == "marketOpeningSoon" or pool == "marketActive" or pool == "marketEndingSoon" then return "Market" end
    if pool == "zero" or pool == "low" or pool == "modest" or pool == "comfortable" or pool == "wealthy" or pool == "absurd" then return "AmountTier" end
    if pool == "piastre" or pool == "guinea" or pool == "mixed" then return "CurrencySpecific" end
    return "Generic"
end

local function message_weight(value)
    local weight = tonumber(value)
    if not weight or weight < 1 then return 1 end
    if weight > 100 then return 100 end
    return weight
end

local function list_from_json(value, canonicalizer)
    local out = {}
    if type(value) ~= "table" then return out end
    for _, item in ipairs(value) do
        local normalized = canonicalizer and canonicalizer(item) or trim(tostring(item or ""))
        if normalized and normalized ~= "" then out[#out + 1] = normalized end
    end
    return out
end

local function list_contains(list, value)
    if type(list) ~= "table" or #list == 0 then return true end
    for _, item in ipairs(list) do
        if item == value then return true end
    end
    return false
end

local function market_state_list_contains(list, state)
    if type(list) ~= "table" or #list == 0 then return true end
    for _, item in ipairs(list) do
        if item == state then return true end
        if state == "rareOffering" and item == "active" then return true end
    end
    return false
end

local function parse_seconds(value)
    if type(value) == "number" then return value end
    local text = trim(value)
    if text == "" then return nil end
    if text:match("^%d+$") then return tonumber(text) end
    local m, s = text:match("^(%d+):(%d%d)$")
    if m and s then return (tonumber(m) or 0) * 60 + (tonumber(s) or 0) end
    local h, mm, ss = text:match("^(%d+):(%d%d):(%d%d)$")
    if h and mm and ss then
        return (tonumber(h) or 0) * 3600 + (tonumber(mm) or 0) * 60 + (tonumber(ss) or 0)
    end
    return nil
end

local function safe_theme_id(value)
    local id = trim(value)
    if id == "" or id:find("%.%.", 1, true) or id:find("/", 1, true) or id:find("\\", 1, true) then
        return nil
    end
    if not id:match("^[%w_%-]+$") then return nil end
    return id
end

local function lore_debug(message)
    if currency_lore_config.settings and currency_lore_config.settings.debugLogging then
        log_info("currency-lore " .. tostring(message))
    end
end

local function active_theme_ids()
    local ids = {}
    if trim(config.CURRENCY_LORE_ACTIVE_THEME_IDS or "") ~= "" then
        ids = split_csv(config.CURRENCY_LORE_ACTIVE_THEME_IDS, false)
    else
        ids = list_from_json(currency_lore_config.settings.activeThemeIds)
    end
    if #ids == 0 then ids = { "drowned_merchant_default" } end
    local clean = {}
    for _, id in ipairs(ids) do
        local safe = safe_theme_id(id)
        if safe then clean[#clean + 1] = safe end
    end
    if #clean == 0 then clean = { "drowned_merchant_default" } end
    return clean
end

local function apply_settings_table(settings)
    if type(settings) ~= "table" then return end
    for key, value in pairs(settings) do
        currency_lore_config.settings[key] = value
    end
end

local function normalized_theme_amount_tiers(tiers)
    if type(tiers) ~= "table" then return nil end
    local out = {}
    for key, value in pairs(tiers) do
        local tier_name = canonical_amount_tier(key)
        if type(value) == "table" and tier_name ~= "unknown" then
            out[tier_name] = {
                min = tonumber(value.min) or tonumber(value.minPiastreEquivalent) or 0,
                max = tonumber(value.max) or tonumber(value.maxPiastreEquivalent) or 999999999,
            }
        end
    end
    return next(out) ~= nil and out or nil
end

local function default_currency_types_for_pool(pool_name)
    if pool_name == "piastre" then return { "piastre" } end
    if pool_name == "guinea" then return { "guinea" } end
    if pool_name == "mixed" then return { "mixed" } end
    return {}
end

local function is_known_amount_tier(tier)
    return tier == "zero"
        or tier == "low"
        or tier == "modest"
        or tier == "comfortable"
        or tier == "wealthy"
        or tier == "absurd"
end

local function default_amount_tiers_for_pool(pool_name)
    local tier = canonical_amount_tier(pool_name)
    if is_known_amount_tier(tier) then return { tier } end
    return {}
end

local function default_market_states_for_pool(pool_name)
    if pool_name == "marketOpeningSoon" then return { "openingSoon" } end
    if pool_name == "marketActive" then return { "active", "rareOffering" } end
    if pool_name == "rareOffering" then return { "rareOffering" } end
    if pool_name == "marketEndingSoon" then return { "endingSoon" } end
    return {}
end

local function normalize_message(theme, pool_name, value, index)
    local raw = type(value) == "table" and value or { text = tostring(value or "") }
    local text = trim(raw.text)
    if text == "" then return nil end

    local theme_id = tostring(theme.themeId or "theme")
    local id = trim(raw.id or (theme_id .. "_" .. tostring(pool_name or "message") .. "_" .. tostring(index or 1)))
    local priority = canonical_priority(raw.priority, priority_for_pool(pool_name))
    local currency_types = list_from_json(raw.currencyTypes, canonical_currency_type)
    local amount_tiers = list_from_json(raw.amountTiers, canonical_amount_tier)
    local market_states = list_from_json(raw.marketStates, normalize_market_state)
    if #currency_types == 0 then currency_types = default_currency_types_for_pool(pool_name) end
    if #amount_tiers == 0 then amount_tiers = default_amount_tiers_for_pool(pool_name) end
    if #market_states == 0 then market_states = default_market_states_for_pool(pool_name) end

    return {
        id = id,
        text = text,
        pool = tostring(pool_name or "timedMessages"),
        themeId = theme_id,
        themePriority = tonumber(theme.priority) or 0,
        priority = priority,
        weight = message_weight(raw.weight),
        currencyTypes = currency_types,
        amountTiers = amount_tiers,
        marketStates = market_states,
        cooldownSeconds = tonumber(raw.cooldownSeconds) or tonumber(raw.minIntervalSeconds) or 0,
        rotationIntervalSeconds = tonumber(raw.rotationIntervalSeconds)
            or tonumber(theme.settings and theme.settings.defaultRotationIntervalSeconds)
            or tonumber(currency_lore_config.settings.rotationIntervalSeconds)
            or 10,
        maxMessageLength = tonumber(raw.maxMessageLength)
            or tonumber(theme.settings and theme.settings.maxMessageLength),
        maxUsesPerSession = tonumber(raw.maxUsesPerSession) or 0,
        tags = string_list(raw.tags),
        conditions = type(raw.conditions) == "table" and raw.conditions or nil,
        activeWhen = type(raw.activeWhen) == "table" and raw.activeWhen or nil,
    }
end

local function normalize_theme(parsed, source_path, fallback_id)
    if type(parsed) ~= "table" then return nil, "not-object" end
    if parsed.enabled == false then return nil, "disabled" end
    local theme_id = safe_theme_id(parsed.themeId or fallback_id)
    if not theme_id then return nil, "invalid-theme-id" end

    local theme = {
        themeId = theme_id,
        displayName = trim(parsed.displayName or theme_id),
        author = trim(parsed.author or ""),
        version = trim(parsed.version or ""),
        description = trim(parsed.description or ""),
        priority = tonumber(parsed.priority) or 0,
        settings = type(parsed.settings) == "table" and parsed.settings or {},
        sourcePath = source_path,
        messages = {},
    }

    local pools = parsed.messagePools or parsed.messages or {}
    if type(pools) == "table" then
        for pool_name, pool in pairs(pools) do
            if type(pool) == "table" then
                for index, item in ipairs(pool) do
                    local message = normalize_message(theme, pool_name, item, index)
                    if message then theme.messages[#theme.messages + 1] = message end
                end
            end
        end
    end

    if type(parsed.timedMessages) == "table" then
        for index, item in ipairs(parsed.timedMessages) do
            local message = normalize_message(theme, "timedMessages", item, index)
            if message then theme.messages[#theme.messages + 1] = message end
        end
    end

    if #theme.messages == 0 then return nil, "no-valid-messages" end
    local tiers = normalized_theme_amount_tiers(parsed.amountTiers)
    if tiers then theme.amountTiers = tiers end
    if type(parsed.marketWindows) == "table" then theme.marketWindows = parsed.marketWindows end
    return theme, nil
end

local function add_theme(theme)
    if not theme then return end
    currency_lore_config.themes[#currency_lore_config.themes + 1] = theme
    for _, message in ipairs(theme.messages or {}) do
        currency_lore_config.messages[#currency_lore_config.messages + 1] = message
    end
    if theme.amountTiers and not currency_lore_config.loadedAmountTiersFromTheme then
        currency_lore_config.amountTiers = theme.amountTiers
        currency_lore_config.loadedAmountTiersFromTheme = true
    end
    if theme.marketWindows and #theme.marketWindows > 0 then
        for _, window in ipairs(theme.marketWindows) do
            currency_lore_config.marketWindows[#currency_lore_config.marketWindows + 1] = window
        end
    end
end

local function read_json_file(path)
    local text = read_text_file(path)
    if not text then return nil, "missing" end
    local parsed, err = json_decode(text)
    if type(parsed) ~= "table" then return nil, err or "invalid-json" end
    return parsed, nil
end

local function load_theme_file(theme_id)
    local dir = tostring(currency_lore_config.settings.themeDirectory or config.CURRENCY_LORE_THEME_DIR or "Config/CurrencyLoreTooltip/themes")
    local path = path_join(script_dir(), path_join(dir, theme_id .. ".json"))
    local parsed, err = read_json_file(path)
    if not parsed then return nil, "theme-file-" .. tostring(err), path end
    local theme, theme_err = normalize_theme(parsed, path, theme_id)
    if not theme then return nil, theme_err, path end
    return theme, nil, path
end

local function apply_currency_lore_config_overrides()
    local settings = currency_lore_config.settings
    settings.enabled = settings.enabled ~= false and bool_enabled(config.ENABLE_CURRENCY_LORE_MESSAGES)
    settings.enableDrownedMerchantIntegration = settings.enableDrownedMerchantIntegration ~= false and bool_enabled(config.ENABLE_DROWNED_MERCHANT_INTEGRATION)
    settings.marketMessagePriority = settings.marketMessagePriority ~= false and bool_enabled(config.CURRENCY_LORE_MARKET_MESSAGE_PRIORITY)
    settings.rotationIntervalSeconds = config.CURRENCY_LORE_ROTATION_INTERVAL_SECONDS or settings.rotationIntervalSeconds or 10
    settings.preventImmediateRepeats = settings.preventImmediateRepeats ~= false and bool_enabled(config.CURRENCY_LORE_PREVENT_IMMEDIATE_REPEATS)
    settings.maxMessageLength = config.CURRENCY_LORE_MAX_MESSAGE_LENGTH or settings.maxMessageLength or 80
    settings.debugLogging = bool_enabled(config.CURRENCY_LORE_DEBUG_LOGGING)
    settings.themeDirectory = config.CURRENCY_LORE_THEME_DIR ~= "" and config.CURRENCY_LORE_THEME_DIR or settings.themeDirectory
    if trim(config.CURRENCY_LORE_ACTIVE_THEME_IDS or "") ~= "" then
        settings.activeThemeIds = split_csv(config.CURRENCY_LORE_ACTIVE_THEME_IDS, false)
    end
    settings.marketStateFile = config.DROWNED_MERCHANT_STATE_FILE ~= "" and config.DROWNED_MERCHANT_STATE_FILE or settings.marketStateFile
    settings.fallbackToOriginalTooltip = settings.fallbackToOriginalTooltip ~= false
    settings.messageSeparator = tostring(settings.messageSeparator or " - ")
end

local function load_currency_lore_config()
    apply_currency_lore_config_overrides()
    if not currency_lore_config.settings.enabled then
        runtime_state.currency_lore_status = "disabled"
        return
    end

    currency_lore_config.themes = {}
    currency_lore_config.messages = {}
    currency_lore_config.marketWindows = {}
    currency_lore_config.loadedAmountTiersFromTheme = false
    currency_lore_state.config_loaded = false

    local path = path_join(script_dir(), tostring(config.CURRENCY_LORE_CONFIG_FILE or "Config/CurrencyLoreTooltip/settings.json"))
    runtime_state.currency_lore_config_path = path
    local parsed, err = read_json_file(path)
    if parsed then
        apply_settings_table(parsed)
        if type(parsed.settings) == "table" then apply_settings_table(parsed.settings) end
        local tiers = normalized_theme_amount_tiers(parsed.amountTiers)
        if tiers then currency_lore_config.amountTiers = tiers end
        if type(parsed.marketWindows) == "table" then currency_lore_config.marketWindows = parsed.marketWindows end
        if parsed.messagePools or parsed.messages or parsed.timedMessages then
            local legacy_theme, legacy_err = normalize_theme(parsed, path, "legacy_currency_lore_messages")
            if legacy_theme then
                add_theme(legacy_theme)
            else
                lore_debug("legacy config skipped reason=" .. tostring(legacy_err))
            end
        end
    else
        local legacy_path = path_join(script_dir(), "CurrencyLoreTooltipMessages.json")
        local legacy_parsed = nil
        legacy_parsed, err = read_json_file(legacy_path)
        if legacy_parsed then
            runtime_state.currency_lore_config_path = legacy_path
            apply_settings_table(legacy_parsed.settings)
            local legacy_theme, legacy_err = normalize_theme(legacy_parsed, legacy_path, "legacy_currency_lore_messages")
            if legacy_theme then add_theme(legacy_theme) end
            lore_debug("settings file missing; loaded legacy config path=" .. legacy_path .. " reason=" .. tostring(err))
        else
            runtime_state.currency_lore_status = "missing-config"
            runtime_state.currency_lore_loaded_themes = 0
            runtime_state.currency_lore_invalid_themes = 0
            log_info("currency-lore config missing path=" .. path .. " fallback=original-tooltip-amount")
            return
        end
    end

    apply_currency_lore_config_overrides()
    if not currency_lore_config.settings.enabled then
        runtime_state.currency_lore_status = "disabled"
        return
    end
    local ids = active_theme_ids()
    local loaded = 0
    local invalid = 0
    for _, theme_id in ipairs(ids) do
        local already_loaded = false
        for _, theme in ipairs(currency_lore_config.themes or {}) do
            if theme.themeId == theme_id then already_loaded = true end
        end
        if not already_loaded then
            local theme, theme_err, theme_path = load_theme_file(theme_id)
            if theme then
                add_theme(theme)
            else
                invalid = invalid + 1
                lore_debug("theme skipped id=" .. tostring(theme_id) .. " path=" .. tostring(theme_path or "<none>") .. " reason=" .. tostring(theme_err))
            end
        end
    end

    table.sort(currency_lore_config.themes, function(a, b)
        return (tonumber(a.priority) or 0) > (tonumber(b.priority) or 0)
    end)

    loaded = #(currency_lore_config.themes or {})
    if loaded == 0 or #(currency_lore_config.messages or {}) == 0 then
        runtime_state.currency_lore_status = "no-valid-themes"
        runtime_state.currency_lore_loaded_themes = loaded
        runtime_state.currency_lore_invalid_themes = invalid
        runtime_state.currency_lore_active_themes = table.concat(ids, ",")
        log_info("currency-lore no-valid-themes active=" .. table.concat(ids, ",") .. " fallback=original-tooltip-amount")
        return
    end

    local signature_parts = {}
    for _, theme in ipairs(currency_lore_config.themes or {}) do
        signature_parts[#signature_parts + 1] = tostring(theme.themeId) .. ":" .. tostring(theme.version or "")
    end
    currency_lore_config.loadedThemeSignature = table.concat(signature_parts, "|")
    currency_lore_state.config_loaded = true
    runtime_state.currency_lore_status = "loaded"
    runtime_state.currency_lore_loaded_themes = loaded
    runtime_state.currency_lore_invalid_themes = invalid
    runtime_state.currency_lore_active_themes = table.concat(ids, ",")
    log_info("currency-lore framework loaded CurrencyLoreTooltipFramework=true settings=" .. tostring(runtime_state.currency_lore_config_path)
        .. " themes=" .. tostring(loaded)
        .. " invalid_themes=" .. tostring(invalid)
        .. " active=" .. tostring(runtime_state.currency_lore_active_themes)
        .. " rotation_seconds=" .. tostring(currency_lore_config.settings.rotationIntervalSeconds)
        .. " market_integration=" .. tostring(currency_lore_config.settings.enableDrownedMerchantIntegration))
end

local function currency_lore_pool(name)
    local out = {}
    for _, message in ipairs(currency_lore_config.messages or {}) do
        if message.pool == name then out[#out + 1] = message end
    end
    return #out > 0 and out or nil
end

local function parse_key_value_file(path)
    local text = read_text_file(path, 4096)
    if not text then return nil end
    local values = {}
    for line in text:gmatch("[^\r\n]+") do
        local key, value = line:gsub("#.*$", ""):match("^%s*([%w_]+)%s*=%s*(.-)%s*$")
        if key then values[key] = trim(value) end
    end
    return values
end

local function parse_hhmm(value)
    local h, m = tostring(value or ""):match("^(%d%d?):(%d%d)$")
    h = tonumber(h)
    m = tonumber(m)
    if not h or not m or h > 23 or m > 59 then return nil end
    return h * 60 + m
end

local function minute_in_window(now_minute, start_minute, end_minute)
    if not start_minute or not end_minute then return false end
    if start_minute == end_minute then return true end
    if start_minute < end_minute then
        return now_minute >= start_minute and now_minute < end_minute
    end
    return now_minute >= start_minute or now_minute < end_minute
end

local function market_state_from_windows()
    local windows = currency_lore_config.marketWindows or {}
    if type(windows) ~= "table" or #windows == 0 then return nil end
    local now = os.date("*t")
    local now_minute = (now.hour or 0) * 60 + (now.min or 0)
    local priorities = { inactive = 0, endingSoon = 1, openingSoon = 2, active = 3, rareOffering = 4 }
    local best = nil
    for _, window in ipairs(windows) do
        if type(window) == "table" then
            local start_minute = parse_hhmm(window.startLocal or window.start)
            local end_minute = parse_hhmm(window.endLocal or window["end"])
            if minute_in_window(now_minute, start_minute, end_minute) then
                local state = normalize_market_state(window.state)
                if state ~= "inactive" and (not best or (priorities[state] or 0) > (priorities[best.state] or 0)) then
                    best = {
                        state = state,
                        currentOfferingId = tostring(window.offeringId or ""),
                        currentOfferingName = tostring(window.offeringName or ""),
                        timeRemaining = tostring(window.timeRemaining or ""),
                    }
                end
            end
        end
    end
    return best
end

local function drowned_merchant_market_state()
    local settings = currency_lore_config.settings
    if not settings.enableDrownedMerchantIntegration then
        return { state = "inactive", currentOfferingId = "", currentOfferingName = "", timeRemaining = "", provider = "", directMessage = "" }
    end

    local state_file = tostring(settings.marketStateFile or config.DROWNED_MERCHANT_STATE_FILE or "")
    if state_file ~= "" then
        local values = parse_key_value_file(path_join(script_dir(), state_file))
        if values and next(values) ~= nil then
            return {
                state = normalize_market_state(values.state or values.marketState),
                currentOfferingId = tostring(values.currentOfferingId or values.offeringId or ""),
                currentOfferingName = tostring(values.currentOfferingName or values.offeringName or values.offering or ""),
                timeRemaining = tostring(values.timeRemaining or values.timeUntilMarketChange or ""),
                provider = tostring(values.provider or values.source or ""),
                directMessage = tostring(values.directMessage or values.message or values.loreMessage or values.currencyLoreMessage or ""),
            }
        end
    end

    return market_state_from_windows()
        or { state = "inactive", currentOfferingId = "", currentOfferingName = "", timeRemaining = "", provider = "", directMessage = "" }
end

local function amount_tier_for(amount_text)
    local number = amount_number(amount_text)
    if number == nil then return "unknown" end
    for _, tier_name in ipairs(currency_lore_config.amountTierOrder or {}) do
        local tier = currency_lore_config.amountTiers and currency_lore_config.amountTiers[tier_name]
        if type(tier) == "table" then
            local min_value = tonumber(tier.min) or tonumber(tier.minPiastreEquivalent) or 0
            local max_value = tonumber(tier.max) or tonumber(tier.maxPiastreEquivalent) or 999999999
            if number >= min_value and number <= max_value then return tier_name end
        end
    end
    return "absurd"
end

local function market_pool_key(state)
    if state == "rareOffering" then return "rareOffering" end
    if state == "active" then return "marketActive" end
    if state == "openingSoon" then return "marketOpeningSoon" end
    if state == "endingSoon" then return "marketEndingSoon" end
    return nil
end

local function message_priority_group(message)
    return canonical_priority(type(message) == "table" and message.priority or "Generic", "Generic")
end

local function condition_list_matches(value, list, canonicalizer, market)
    if type(list) ~= "table" then return true end
    local normalized = list_from_json(list, canonicalizer)
    if market then return market_state_list_contains(normalized, value) end
    return list_contains(normalized, value)
end

local function active_when_matches(active_when, context)
    if type(active_when) ~= "table" then return true end
    local kind = tostring(active_when.type or ""):lower()
    if kind ~= "" and kind ~= "marketstate" and kind ~= "localtimedbuff" and kind ~= "timedbuff" then return true end
    if kind == "localtimedbuff" or kind == "timedbuff" then
        if active_when.state and not list_contains({ normalize_local_timed_buff_state(active_when.state) }, context.localTimedBuffState) then
            return false
        end
        if active_when.name and trim(active_when.name) ~= "" and trim(active_when.name) ~= tostring(context.localTimedBuffName or "") then
            return false
        end
        local remaining = tonumber(context.localTimedBuffRemainingSeconds)
        local min_remaining = tonumber(active_when.remainingSecondsMin)
        local max_remaining = tonumber(active_when.remainingSecondsMax)
        if min_remaining or max_remaining then
            if remaining == nil then return false end
            if min_remaining and remaining < min_remaining then return false end
            if max_remaining and remaining > max_remaining then return false end
        end
        return true
    end
    if active_when.state and not market_state_list_contains({ normalize_market_state(active_when.state) }, context.marketState) then
        return false
    end
    local seconds = context.timeRemainingSeconds
    local min_open = tonumber(active_when.secondsBeforeMarketOpensMin)
    local max_open = tonumber(active_when.secondsBeforeMarketOpensMax)
    if min_open or max_open then
        if seconds == nil then return false end
        if min_open and seconds < min_open then return false end
        if max_open and seconds > max_open then return false end
    end
    local ending_less = tonumber(active_when.secondsUntilMarketEndsLessThan)
    if ending_less then
        if seconds == nil then return false end
        if seconds >= ending_less then return false end
    end
    return true
end

local function conditions_match(conditions, context)
    if type(conditions) ~= "table" then return true end
    if not condition_list_matches(context.marketState, conditions.marketState or conditions.marketStates, normalize_market_state, true) then
        return false
    end
    if not condition_list_matches(context.currencyType, conditions.currencyType or conditions.currencyTypes, canonical_currency_type, false) then
        return false
    end
    if not condition_list_matches(context.amountTier, conditions.amountTier or conditions.amountTiers, canonical_amount_tier, false) then
        return false
    end
    if not condition_list_matches(context.localTimedBuffState, conditions.localTimedBuffState or conditions.localTimedBuffStates, normalize_local_timed_buff_state, false) then
        return false
    end
    local ending_less = tonumber(conditions.secondsUntilMarketEndsLessThan)
    if ending_less then
        if context.timeRemainingSeconds == nil or context.timeRemainingSeconds >= ending_less then return false end
    end
    if type(conditions.gameTime) == "table" and conditions.gameTime.enabled == true then
        return false
    end
    if type(conditions.region) == "table" and conditions.region.enabled == true then
        return false
    end
    return true
end

local function message_matches_context(message, context)
    if type(message) ~= "table" then return false end
    if not list_contains(message.currencyTypes, context.currencyType) then return false end
    if not list_contains(message.amountTiers, context.amountTier) then return false end
    if not market_state_list_contains(message.marketStates, context.marketState) then return false end
    if not conditions_match(message.conditions, context) then return false end
    if not active_when_matches(message.activeWhen, context) then return false end
    return true
end

local function highest_theme_priority(messages)
    local highest = nil
    for _, message in ipairs(messages or {}) do
        local priority = tonumber(message.themePriority) or 0
        if highest == nil or priority > highest then highest = priority end
    end
    if highest == nil then return messages end
    local out = {}
    for _, message in ipairs(messages or {}) do
        if (tonumber(message.themePriority) or 0) == highest then out[#out + 1] = message end
    end
    return out
end

local function message_available(message, now)
    local max_uses = tonumber(message.maxUsesPerSession) or 0
    if max_uses > 0 and (currency_lore_state.message_use_counts[message.id] or 0) >= max_uses then
        return false
    end
    local cooldown = tonumber(message.cooldownSeconds) or 0
    if cooldown > 0 then
        local last = currency_lore_state.message_last_selected_at[message.id]
        if last and (now - last) < cooldown then return false end
    end
    return true
end

local function format_lore_message(message, context)
    local text = type(message) == "table" and tostring(message.text or "") or tostring(message or "")
    local replacements = {
        currency = currency_display_name(context.currencyType),
        amount = tostring(context.amountText or ""),
        piastre = context.currencyType == "piastre" and tostring(context.amountText or "") or "",
        guinea = context.currencyType == "guinea" and tostring(context.amountText or "") or "",
        offering = tostring(context.currentOfferingName ~= "" and context.currentOfferingName or context.currentOfferingId or ""),
        timeRemaining = tostring(context.timeRemaining or ""),
        merchant = "Drowned Merchant",
        marketState = tostring(context.marketState or "inactive"),
        buff = tostring(context.localTimedBuffName or ""),
        buffName = tostring(context.localTimedBuffName or ""),
        remaining = tostring(context.localTimedBuffRemainingSeconds or ""),
        remainingSeconds = tostring(context.localTimedBuffRemainingSeconds or ""),
    }
    text = text:gsub("{([%w_]+)}", function(key)
        return replacements[key] ~= nil and replacements[key] or ""
    end)
    local max_len = type(message) == "table" and tonumber(message.maxMessageLength) or nil
    max_len = max_len or tonumber(currency_lore_config.settings.maxMessageLength) or 80
    return truncate(text, max_len)
end

local function select_lore_pool(context)
    local settings = currency_lore_config.settings
    local priority_order = {}
    if context.localTimedBuffState == "active" then
        priority_order[#priority_order + 1] = "TimedBuff"
    end
    if settings.marketMessagePriority and context.marketState == "rareOffering" then
        priority_order[#priority_order + 1] = "RareMarket"
    end
    if settings.marketMessagePriority and context.marketState ~= "inactive" then
        priority_order[#priority_order + 1] = "Market"
    end
    priority_order[#priority_order + 1] = "AmountTier"
    priority_order[#priority_order + 1] = "CurrencySpecific"
    priority_order[#priority_order + 1] = "Generic"

    for _, priority in ipairs(priority_order) do
        local matches = {}
        for _, message in ipairs(currency_lore_config.messages or {}) do
            if message_priority_group(message) == priority and message_matches_context(message, context) then
                matches[#matches + 1] = message
            end
        end
        matches = highest_theme_priority(matches)
        if #matches > 0 then
            return priority .. ":" .. tostring(currency_lore_config.loadedThemeSignature or ""), matches
        end
    end

    return nil, nil
end

local function next_lore_message(pool_key, pool)
    if not pool or #pool == 0 then return nil end
    if not currency_lore_state.random_seeded then
        math.randomseed(os.time())
        currency_lore_state.random_seeded = true
    end

    local now = os.time()
    local available = {}
    for _, message in ipairs(pool) do
        if message_available(message, now) then
            available[#available + 1] = message
        end
    end
    if #available == 0 then available = pool end

    if currency_lore_config.settings.preventImmediateRepeats and #available > 1 then
        local last_id = currency_lore_state.last_message_id_by_pool[pool_key]
        local filtered = {}
        for _, message in ipairs(available) do
            if message.id ~= last_id then filtered[#filtered + 1] = message end
        end
        if #filtered > 0 then available = filtered end
    end

    local total_weight = 0
    for _, message in ipairs(available) do
        total_weight = total_weight + message_weight(message.weight)
    end
    local roll = math.random() * math.max(1, total_weight)
    local cumulative = 0
    local message = available[#available]
    for _, candidate in ipairs(available) do
        cumulative = cumulative + message_weight(candidate.weight)
        if roll <= cumulative then
            message = candidate
            break
        end
    end

    currency_lore_state.last_message_by_pool[pool_key] = message.text
    currency_lore_state.last_message_id_by_pool[pool_key] = message.id
    currency_lore_state.message_last_selected_at[message.id] = now
    currency_lore_state.message_use_counts[message.id] = (currency_lore_state.message_use_counts[message.id] or 0) + 1
    return message
end

local function currency_lore_tooltip_text(item_name, amount_text, fallback_text)
    local settings = currency_lore_config.settings
    if not settings.enabled or not currency_lore_state.config_loaded then
        return tostring(amount_text or fallback_text or "")
    end

    local market = drowned_merchant_market_state()
    local buff_state, buff_age, buff_remaining, buff_ttl = local_timed_buff_state()
    local context = {
        currencyType = currency_type_for_item(item_name),
        amountText = tostring(amount_text or fallback_text or ""),
        amountTier = amount_tier_for(amount_text or fallback_text),
        marketState = market.state or "inactive",
        currentOfferingId = market.currentOfferingId or "",
        currentOfferingName = market.currentOfferingName or "",
        timeRemaining = market.timeRemaining or "",
        timeRemainingSeconds = parse_seconds(market.timeRemaining),
        marketProvider = market.provider or "",
        directMessage = market.directMessage or "",
        originalTooltipText = tostring(fallback_text or amount_text or ""),
        themeSignature = tostring(currency_lore_config.loadedThemeSignature or ""),
        localTimedBuffState = buff_state or "missing",
        localTimedBuffName = tostring(runtime_state.local_timed_buff_name ~= "" and runtime_state.local_timed_buff_name or config.RUM_DELUSION_TIMED_BUFF_NAME or "Rum Delusion"),
        localTimedBuffSource = tostring(runtime_state.local_timed_buff_source or ""),
        localTimedBuffAgeSeconds = buff_age,
        localTimedBuffRemainingSeconds = buff_remaining,
        localTimedBuffTtlSeconds = buff_ttl,
    }
    runtime_state.currency_lore_market_state = context.marketState
    runtime_state.currency_lore_market_provider = context.marketProvider
    runtime_state.currency_lore_direct_message = context.directMessage

    if trim(context.directMessage or "") ~= "" and context.marketState ~= "inactive" then
        local lore = format_lore_message({
            id = "market_state_direct_message",
            text = context.directMessage,
            maxMessageLength = tonumber(settings.maxMessageLength) or 80,
        }, context)
        local amount = tostring(amount_text or fallback_text or "")
        local text = amount ~= "" and (amount .. tostring(settings.messageSeparator or " - ") .. lore) or lore
        runtime_state.currency_lore_last_pool = "direct-market-state"
        runtime_state.currency_lore_last_id = tostring(context.marketProvider ~= "" and context.marketProvider or "market_state_file")
        runtime_state.currency_lore_last_message = lore
        if settings.debugLogging then
            log_info("currency-lore direct-message provider=" .. tostring(context.marketProvider ~= "" and context.marketProvider or "<none>")
                .. " market=" .. tostring(context.marketState)
                .. " message=" .. tostring(lore))
        end
        return text
    end

    local pool_key, pool = select_lore_pool(context)
    if not pool_key or not pool then
        runtime_state.currency_lore_last_pool = "fallback"
        runtime_state.currency_lore_last_id = ""
        lore_debug("fallback reason=no-eligible-message currency=" .. tostring(context.currencyType)
            .. " tier=" .. tostring(context.amountTier)
            .. " market=" .. tostring(context.marketState))
        return tostring(amount_text or fallback_text or "")
    end

    local context_key = table.concat({
        context.currencyType,
        context.amountTier,
        context.marketState,
        context.currentOfferingId,
        context.currentOfferingName,
        context.themeSignature,
        pool_key,
    }, "|")
    local now = os.time()
    local interval = tonumber(currency_lore_state.last_rotation_interval) or tonumber(settings.rotationIntervalSeconds) or 10
    local message = currency_lore_state.last_message
    local message_id = currency_lore_state.last_message_id
    if context_key ~= currency_lore_state.last_context_key
        or message == ""
        or (now - (currency_lore_state.last_refresh_at or 0)) >= interval
    then
        local selected = next_lore_message(pool_key, pool)
        message = selected or ""
        message_id = type(selected) == "table" and selected.id or ""
        if type(selected) == "table" and message_priority_group(selected) == "TimedBuff" then
            log_info("currency-lore timed-buff-message"
                .. " pool=" .. tostring(pool_key)
                .. " id=" .. tostring(message_id ~= "" and message_id or "<none>")
                .. " buff_state=" .. tostring(context.localTimedBuffState)
                .. " buff_name=" .. trigger_log_token(context.localTimedBuffName)
                .. " remaining_seconds=" .. tostring(context.localTimedBuffRemainingSeconds ~= nil and context.localTimedBuffRemainingSeconds or "<none>"))
        end
        currency_lore_state.last_context_key = context_key
        currency_lore_state.last_pool_key = pool_key
        currency_lore_state.last_message = message
        currency_lore_state.last_message_id = message_id
        currency_lore_state.last_rotation_interval = type(selected) == "table"
            and (tonumber(selected.rotationIntervalSeconds) or tonumber(settings.rotationIntervalSeconds) or 10)
            or (tonumber(settings.rotationIntervalSeconds) or 10)
        currency_lore_state.last_refresh_at = now
    end

    if message == "" then return tostring(amount_text or fallback_text or "") end

    local lore = format_lore_message(message, context)
    local amount = tostring(amount_text or fallback_text or "")
    local text = amount ~= "" and (amount .. tostring(settings.messageSeparator or " - ") .. lore) or lore
    runtime_state.currency_lore_last_pool = pool_key
    runtime_state.currency_lore_last_id = tostring(message_id or "")
    runtime_state.currency_lore_last_message = lore
    if settings.debugLogging then
        log_info("currency-lore selected pool=" .. tostring(pool_key)
            .. " id=" .. tostring(message_id or "")
            .. " currency=" .. tostring(context.currencyType)
            .. " tier=" .. tostring(context.amountTier)
            .. " market=" .. tostring(context.marketState)
            .. " message=" .. tostring(lore))
    end
    return text
end

local function text_from_value(value)
    if value == nil then return nil end
    local value_type = type(value)
    if value_type == "string" or value_type == "number" or value_type == "boolean" then
        return tostring(value)
    end

    local ok_to_string, to_string = pcall(function() return value:ToString() end)
    if ok_to_string and to_string ~= nil then return tostring(to_string) end

    local ok_text, text = pcall(function() return value:GetText() end)
    if ok_text and text ~= nil then return text_from_value(text) end

    return describe_value(value)
end

local function is_text_widget(class_query, klass)
    local text = (tostring(class_query or "") .. " " .. tostring(klass or "")):lower()
    return text:find("text", 1, true) ~= nil
end

collect_text_values = function(obj)
    local values = {}
    local seen = {}

    local function add(source, value)
        local text = trim(text_from_value(value) or "")
        if text == "" or seen[source .. "=" .. text] then return end
        seen[source .. "=" .. text] = true
        values[#values + 1] = { source = source, text = text }
    end

    for _, prop_name in ipairs({ "Text", "HintText", "ToolTipText", "AccessibleText", "DefaultText" }) do
        local value, ok = safe_property(obj, prop_name)
        if ok then add(prop_name, value) end
    end

    for _, method_name in ipairs({ "GetText", "GetHintText", "GetToolTipText", "GetAccessibleText" }) do
        local value, ok = safe_call(obj, method_name)
        if ok then add(method_name .. "()", value) end
    end

    return values
end

local function set_widget_text(obj, text)
    if not obj then return false, "missing object" end

    local ok_text, new_text = pcall(function()
        return FText(tostring(text or ""))
    end)
    if not ok_text then return false, "FText failed: " .. tostring(new_text) end

    local ok_set, err_set = pcall(function()
        obj:SetText(new_text)
    end)
    if ok_set then return true, "SetText" end

    local ok_prop, err_prop = pcall(function()
        obj.Text = new_text
    end)
    if ok_prop then return true, "Text property" end

    return false, tostring(err_set or err_prop or "unknown text set failure")
end

local function numeric_icon_count_text(text_values)
    for _, item in ipairs(text_values or {}) do
        local text = trim(item.text or "")
        if text:match("^%d+$") then
            local value = tonumber(text)
            if value
                and value >= config.ICON_COUNT_VALUE_MIN
                and value <= config.ICON_COUNT_VALUE_MAX
            then
                return text, item.source
            end
        end
    end
    return nil, nil
end

local function numeric_text_in_range(text_values, minimum, maximum)
    local low = tonumber(minimum) or 0
    local high = tonumber(maximum) or 999999999
    for _, item in ipairs(text_values or {}) do
        local text = trim(item.text or "")
        local leading_amount = text:match("^%s*([%d,]+)%s*[%-:]")
        local clean = (leading_amount or text):gsub(",", "")
        if clean:match("^%d+$") then
            local value = tonumber(clean)
            if value and value >= low and value <= high then
                return leading_amount or text, item.source
            end
        end
    end
    return nil, nil
end

local function count_map_size(map)
    local total = 0
    for _ in pairs(map or {}) do
        total = total + 1
    end
    return total
end

local function count_map_signature(map)
    local values = {}
    for key in pairs(map or {}) do
        values[#values + 1] = tostring(key)
    end
    table.sort(values)
    return table.concat(values, ",")
end

local function paint_display_amounts(target_roots)
    if not bool_enabled(config.ENABLE_DISPLAY_PAINT) then
        log_info("display-paint skipped reason=disabled")
        return 0, {}
    end

    local total_painted = 0
    local painted_objects = {}
    local tooltip_amount_counts = {}
    local roots = target_roots or {}
    if #roots == 0 then
        log_info("display-paint skipped reason=no-live-tooltip-root")
        return 0, tooltip_amount_counts
    end

    for _, class_name in ipairs(config.DISPLAY_PAINT_CLASS_LIST or {}) do
        if total_painted >= config.MAX_DISPLAY_PAINTS then break end

        local ok_find, objects = pcall(FindAllOf, class_name)
        if ok_find and objects then
            for _, obj in ipairs(objects) do
                if total_painted >= config.MAX_DISPLAY_PAINTS then break end
                if is_live_object(obj) then
                    local fname = safe_fname(obj) or ""
                    local fullname = safe_fullname(obj) or ""
                    local klass = safe_class_name(obj) or class_name
                    local haystack = table.concat({ class_name, klass, fname, fullname }, " ")
                    local name_match = matches_any(fname, config.DISPLAY_PAINT_NAME_PATTERNS)
                    local path_match = matches_any(haystack, config.DISPLAY_PAINT_PATH_PATTERNS)
                    local root_match = false
                    local root_item = "treasure"
                    local root_entry = nil
                    for _, entry in ipairs(roots) do
                        local root = type(entry) == "table" and entry.root or entry
                        if root ~= "" and fullname:find(root, 1, true) == 1 then
                            root_match = true
                            root_item = type(entry) == "table" and entry.item or "treasure"
                            root_entry = type(entry) == "table" and entry or nil
                            break
                        end
                    end

                    if name_match and path_match and root_match then
                        local text_values = collect_text_values(obj)
                        local old_count = numeric_text_in_range(text_values, 0, 999999999)
                        local fallback_text = full_stack_text_for_item(root_item)
                        local paint_text = currency_lore_tooltip_text(root_item, old_count, fallback_text)
                        if old_count and old_count ~= paint_text then
                            tooltip_amount_counts[old_count] = true
                        end
                        local old_text = text_signature(text_values)
                        local ok_paint, method_or_error = set_widget_text(obj, paint_text)
                        total_painted = total_painted + 1
                        if ok_paint then
                            painted_objects[#painted_objects + 1] = {
                                obj = obj,
                                text = paint_text,
                                item = root_item,
                                root = root_entry and root_entry.root or "",
                                root_id = root_entry and root_entry.root_id or tooltip_root_id(fullname),
                                surface_hint = root_entry and root_entry.surface_hint or tooltip_surface_hint(fullname),
                            }
                        end
                        print(string.format(
                            "%s       display-paint %02d result=%s method=%s item=%s root_id=%s surface_hint=%s class_query=%s class=%s name=%s old=%s new=%s full=%s",
                            LOG_PREFIX,
                            total_painted,
                            ok_paint and "ok" or "failed",
                            truncate(method_or_error, config.MAX_VALUE_LENGTH),
                            root_item,
                            root_entry and root_entry.root_id or tooltip_root_id(fullname),
                            root_entry and root_entry.surface_hint or tooltip_surface_hint(fullname),
                            class_name,
                            klass,
                            fname ~= "" and fname or "<name>",
                            truncate(old_text ~= "" and old_text or "<no text>", config.MAX_VALUE_LENGTH),
                            paint_text,
                            fullname ~= "" and fullname or "<full>"
                        ))
                    end
                end
            end
        else
            log_info("display-paint class=" .. tostring(class_name) .. " unavailable")
        end
    end

    log_info("display-paint complete painted=" .. tostring(total_painted))
    runtime_state.last_display_paints = total_painted

    for _, delay_text in ipairs(config.DISPLAY_PAINT_RETRY_LIST or {}) do
        local delay_ms = tonumber(delay_text) or 0
        if delay_ms > 0 and #painted_objects > 0 then
            ExecuteWithDelay(delay_ms, function()
                ExecuteInGameThread(function()
                    local repainted = 0
                    for _, entry in ipairs(painted_objects) do
                        local obj = entry.obj
                        local paint_text = entry.text
                        if is_live_object(obj) then
                            local ok_paint, method_or_error = set_widget_text(obj, paint_text)
                            repainted = repainted + 1
                            print(string.format(
                                "%s       display-repaint delay_ms=%d result=%s method=%s item=%s root_id=%s surface_hint=%s name=%s now=%s",
                                LOG_PREFIX,
                                delay_ms,
                                ok_paint and "ok" or "failed",
                                truncate(method_or_error, config.MAX_VALUE_LENGTH),
                                entry.item or "treasure",
                                entry.root_id or "<unknown>",
                                entry.surface_hint or "unknown",
                                safe_fname(obj) or "<name>",
                                truncate(text_signature(collect_text_values(obj)), config.MAX_VALUE_LENGTH)
                            ))
                        end
                    end
                    log_info("display-repaint complete delay_ms=" .. tostring(delay_ms) .. " count=" .. tostring(repainted))
                end)
            end)
        end
    end

    return total_painted, tooltip_amount_counts
end

local function paint_icon_counts(target_roots, tooltip_amount_counts)
    if not bool_enabled(config.ENABLE_ICON_COUNT_PAINT) then
        log_info("icon-count-paint skipped reason=disabled")
        return 0
    end

    if #(target_roots or {}) == 0 then
        log_info("icon-count-paint skipped reason=no-live-tooltip-root")
        return 0
    end

    local item_name = first_target_item(target_roots)
    local paint_text = full_stack_text_for_item(item_name)
    local total_painted = 0
    local painted_objects = {}
    local candidates = {}
    local require_name_match = bool_enabled(config.ICON_COUNT_REQUIRE_NAME_MATCH)
    local tooltip_count_size = count_map_size(tooltip_amount_counts)

    for _, class_name in ipairs(config.ICON_COUNT_PAINT_CLASS_LIST or {}) do
        local ok_find, objects = pcall(FindAllOf, class_name)
        if ok_find and objects then
            for _, obj in ipairs(objects) do
                if is_live_object(obj) then
                    local fname = safe_fname(obj) or ""
                    local fullname = safe_fullname(obj) or ""
                    local klass = safe_class_name(obj) or class_name
                    local haystack = table.concat({ class_name, klass, fname, fullname }, " ")
                    local path_match = matches_any(haystack, config.ICON_COUNT_PATH_PATTERNS)
                    local name_match = matches_any(fname, config.ICON_COUNT_NAME_PATTERNS)
                    local exclude_match = matches_any(haystack, config.ICON_COUNT_EXCLUDE_PATH_PATTERNS)

                    if path_match and not exclude_match and (name_match or not require_name_match) then
                        local text_values = collect_text_values(obj)
                        local old_count, old_source = numeric_icon_count_text(text_values)
                        if old_count then
                            local tooltip_count_match = tooltip_count_size == 0
                                or (tooltip_amount_counts and tooltip_amount_counts[old_count])
                            if tooltip_count_match then
                                candidates[#candidates + 1] = {
                                    obj = obj,
                                    old_count = old_count,
                                    old_source = old_source,
                                    old_text = text_signature(text_values),
                                    item = item_name,
                                    class_query = class_name,
                                    klass = klass,
                                    fname = fname,
                                    fullname = fullname,
                                    name_match = name_match,
                                }
                            end
                        end
                    end
                end
            end
        else
            log_info("icon-count-paint class=" .. tostring(class_name) .. " unavailable")
        end
    end

    if #candidates == 0 then
        local suffix = tooltip_count_size > 0
            and (" tooltip_counts=" .. tostring(count_map_signature(tooltip_amount_counts)))
            or " tooltip_counts=<none>"
        log_info("icon-count-paint skipped reason=no-guarded-candidate" .. suffix)
        runtime_state.last_icon_paints = 0
        return 0
    end

    if #candidates > config.MAX_ICON_COUNT_PAINTS then
        log_info("icon-count-paint skipped reason=ambiguous candidates="
            .. tostring(#candidates)
            .. " max=" .. tostring(config.MAX_ICON_COUNT_PAINTS)
            .. " tooltip_counts=" .. tostring(count_map_signature(tooltip_amount_counts)))
        runtime_state.last_icon_paints = 0
        return 0
    end

    for _, candidate in ipairs(candidates) do
        local ok_paint, method_or_error = set_widget_text(candidate.obj, paint_text)
        total_painted = total_painted + 1
        if ok_paint then
            painted_objects[#painted_objects + 1] = { obj = candidate.obj, text = paint_text, item = item_name }
        end
        print(string.format(
            "%s       icon-count-paint %02d result=%s method=%s item=%s old_count=%s old_source=%s tooltip_counts=%s name_match=%s class_query=%s class=%s name=%s old=%s new=%s full=%s",
            LOG_PREFIX,
            total_painted,
            ok_paint and "ok" or "failed",
            truncate(method_or_error, config.MAX_VALUE_LENGTH),
            item_name,
            candidate.old_count,
            candidate.old_source or "<source>",
            tostring(count_map_signature(tooltip_amount_counts)),
            tostring(candidate.name_match),
            candidate.class_query,
            candidate.klass,
            candidate.fname ~= "" and candidate.fname or "<name>",
            truncate(candidate.old_text ~= "" and candidate.old_text or "<no text>", config.MAX_VALUE_LENGTH),
            paint_text,
            candidate.fullname ~= "" and candidate.fullname or "<full>"
        ))
    end

    log_info("icon-count-paint complete painted=" .. tostring(total_painted))
    runtime_state.last_icon_paints = total_painted

    for _, delay_text in ipairs(config.ICON_COUNT_PAINT_RETRY_LIST or {}) do
        local delay_ms = tonumber(delay_text) or 0
        if delay_ms > 0 and #painted_objects > 0 then
            ExecuteWithDelay(delay_ms, function()
                ExecuteInGameThread(function()
                    local repainted = 0
                    for _, entry in ipairs(painted_objects) do
                        local obj = entry.obj
                        if is_live_object(obj) then
                            local ok_paint, method_or_error = set_widget_text(obj, entry.text)
                            repainted = repainted + 1
                            print(string.format(
                                "%s       icon-count-repaint delay_ms=%d result=%s method=%s item=%s name=%s now=%s",
                                LOG_PREFIX,
                                delay_ms,
                                ok_paint and "ok" or "failed",
                                truncate(method_or_error, config.MAX_VALUE_LENGTH),
                                entry.item or "treasure",
                                safe_fname(obj) or "<name>",
                                truncate(text_signature(collect_text_values(obj)), config.MAX_VALUE_LENGTH)
                            ))
                        end
                    end
                    log_info("icon-count-repaint complete delay_ms=" .. tostring(delay_ms) .. " count=" .. tostring(repainted))
                end)
            end)
        end
    end

    return total_painted
end

local function print_text_values(label, obj)
    if not bool_enabled(config.PRINT_TEXT_VALUES) then return false end

    local values = collect_text_values(obj)
    local printed = false
    for index, item in ipairs(values) do
        printed = true
        print(string.format(
            "%s       ui-text %02d [%s] %s = %s",
            LOG_PREFIX,
            index,
            label,
            item.source,
            truncate(item.text, config.MAX_VALUE_LENGTH)
        ))
    end

    return printed
end

local function print_property_names(label, obj)
    if config.PRINT_PROPERTY_CATALOG ~= "true" and config.PRINT_PROPERTY_CATALOG ~= "1" then
        return
    end

    local ok_class, klass = pcall(function() return obj:GetClass() end)
    if not ok_class or not klass then return end

    local printed = 0
    local current = klass
    while current and printed < config.MAX_PROPERTIES_PER_OBJECT do
        local current_name = safe_fname(current) or "<class>"
        local ok_each = pcall(function()
            current:ForEachProperty(function(prop)
                if printed >= config.MAX_PROPERTIES_PER_OBJECT then return end
                local prop_name = safe_fname(prop) or ""
                if prop_name == "" then return end

                local ok_value, raw_value = pcall(function() return obj[prop_name] end)
                local value_text = ok_value and describe_value(raw_value) or "<read-error>"
                printed = printed + 1
                print(string.format(
                    "%s       ui-property %02d [%s] %s.%s = %s",
                    LOG_PREFIX,
                    printed,
                    label,
                    current_name,
                    prop_name,
                    truncate(value_text, config.MAX_VALUE_LENGTH)
                ))
            end)
        end)
        if not ok_each then break end

        local ok_super, super = pcall(function() return current:GetSuperStruct() end)
        if not ok_super or not is_valid(super) then break end
        current = super
    end
end

local function add_unique_object(list, seen, obj)
    if not is_live_object(obj) then return end
    local key = safe_fullname(obj) or tostring(obj)
    if key == "" or seen[key] then return end
    seen[key] = true
    list[#list + 1] = obj
end

local function find_local_controller()
    local ok, controllers = pcall(FindAllOf, "PlayerController")
    if ok and controllers then
        for _, pc in ipairs(controllers) do
            if is_live_object(pc) then
                local is_local = false
                pcall(function() is_local = pc:IsLocalPlayerController() end)
                if is_local then return pc end
            end
        end
    end
    return nil
end

local function find_local_pawn()
    local pc = find_local_controller()
    if is_live_object(pc) then
        local pawn = nil
        pcall(function() pawn = pc.Pawn end)
        if is_live_object(pawn) then return pawn end
        pcall(function() pawn = pc:GetPawn() end)
        if is_live_object(pawn) then return pawn end
    end

    local ok_pawns, pawns = pcall(FindAllOf, "Pawn")
    if ok_pawns and pawns then
        for _, pawn in ipairs(pawns) do
            if is_live_object(pawn) then return pawn end
        end
    end
    return nil
end

local function collect_components(owner)
    local out = {}
    local seen = {}
    if not is_live_object(owner) then return out end

    local function add(component)
        if #out >= config.MAX_STATUS_COMPONENTS then return end
        add_unique_object(out, seen, component)
    end

    local ok_components, components = pcall(function() return owner:GetComponents() end)
    if ok_components and components then
        local ok_num, num = pcall(function() return components:GetArrayNum() end)
        if ok_num and num then
            for i = 1, num do
                local component = nil
                pcall(function() component = components[i] end)
                add(component)
                if #out >= config.MAX_STATUS_COMPONENTS then break end
            end
        end
    end

    for _, prop_name in ipairs({
        "EquipmentComponent", "CharacterEquipmentComponent", "EquippedItems",
        "Equipment", "Head", "HeadSlot", "HeadItem", "Hat", "Helmet", "Mask",
        "AbilitySystemComponent", "ASC", "StatusComponent", "StatusEffectComponent",
        "BuffComponent", "GameplayEffectComponent", "AttributeComponent",
        "InventoryComponent", "CharacterInventoryComponent",
    }) do
        local value = nil
        pcall(function() value = owner[prop_name] end)
        add(value)
    end

    return out
end

local function status_object_interesting(obj)
    local haystack = table.concat({
        safe_class_name(obj) or "",
        safe_fname(obj) or "",
        safe_fullname(obj) or "",
    }, " ")
    return matches_any(haystack, config.STATUS_OBJECT_PATTERNS)
end

local function print_status_properties(label, obj)
    if not is_live_object(obj) then return 0 end
    local ok_class, klass = pcall(function() return obj:GetClass() end)
    if not ok_class or not klass then return 0 end

    local printed = 0
    local current = klass
    while current and printed < config.MAX_STATUS_PROPERTIES_PER_OBJECT do
        local current_name = safe_fname(current) or "<class>"
        local ok_each = pcall(function()
            current:ForEachProperty(function(prop)
                if printed >= config.MAX_STATUS_PROPERTIES_PER_OBJECT then return end
                local prop_name = safe_fname(prop) or ""
                if prop_name == "" or not matches_any(prop_name, config.STATUS_PROPERTY_PATTERNS) then return end

                local ok_value, raw_value = pcall(function() return obj[prop_name] end)
                local value_text = ok_value and describe_value(raw_value) or "<read-error>"
                printed = printed + 1
                print(string.format(
                    "%s       status-prop %02d [%s] %s.%s = %s",
                    LOG_PREFIX,
                    printed,
                    label,
                    current_name,
                    prop_name,
                    truncate(value_text, config.MAX_VALUE_LENGTH)
                ))
            end)
        end)
        if not ok_each then break end

        local ok_super, super = pcall(function() return current:GetSuperStruct() end)
        if not ok_super or not is_valid(super) then break end
        current = super
    end
    return printed
end

local function print_status_object(label, obj)
    print(string.format(
        "%s       status-object [%s] class=%s name=%s",
        LOG_PREFIX,
        label,
        safe_class_name(obj),
        safe_fullname(obj) or "<unknown>"
    ))
    print_status_properties(label, obj)
end

local equipment_value_properties = {
    "Equipment", "EquipmentComponent", "CharacterEquipmentComponent",
    "DefaultEquipment", "EquipmentItems", "EquipmentSlotsView",
    "Head", "HeadSlot", "HeadItem", "Hat", "Helmet", "Mask",
    "Item", "ItemDef", "ItemDefinition", "ItemData", "ItemId", "ItemID",
    "DisplayName", "Name", "Slot", "SlotName", "EquipmentSlot", "SlotType",
    "EquippedItem", "EquippableItem", "Definition", "Data",
    "PlayerEquipmentWidget", "InventoryWidget", "EquipmentWidget",
    "DefaultInventoryVM", "InventoryVM", "ViewModel", "VM",
    "LongEffectsPanel", "EffectsPanel", "StatusEffects", "Buffs",
    "SelectedItem", "SelectedSlot", "HoveredItem", "HoveredSlot",
}

local head_equipment_properties = {
    "Head", "HeadSlot", "HeadItem", "Hat", "Helmet", "Mask",
    "Item", "ItemDef", "ItemDefinition", "EquippedItem", "EquippableItem",
    "Slot", "SlotName", "EquipmentSlot", "SlotType", "DisplayName", "Name",
}

local head_trigger_properties = {
    "Head", "HeadSlot", "HeadItem", "Hat", "Helmet", "Mask",
    "Item", "ItemDef", "ItemDefinition", "ItemData", "InventoryItem",
    "InventoryItemData", "InventoryItemUIData", "InventoryItemGppData",
    "EquippedItem", "EquippableItem", "Definition", "Data", "RowName",
    "ID", "Id", "ItemId", "ItemID", "ItemName", "DisplayName", "Name",
    "Text", "Title", "Description", "Slot", "SlotName", "EquipmentSlot",
    "SlotType", "Type", "Icon", "Texture", "Brush", "ViewModel", "VM",
    "SlotVM", "ItemVM", "InventorySlotVM", "RootSlot", "SlotView",
}

local head_trigger_focus_properties = {
    "Head", "HeadSlot", "HeadItem", "Hat", "Helmet", "Mask",
    "Item", "ItemDef", "ItemDefinition", "ItemData", "InventoryItem",
    "InventoryItemData", "InventoryItemUIData", "InventoryItemGppData",
    "EquippedItem", "EquippableItem", "Definition", "Data", "Slot",
    "SlotName", "EquipmentSlot", "SlotType", "ViewModel", "VM", "SlotVM",
    "ItemVM", "InventorySlotVM", "RootSlot", "SlotView",
}

local function safe_array_num(value)
    if value == nil then return nil end
    local ok, num = pcall(function() return value:GetArrayNum() end)
    if ok and num then return tonumber(num) end
    return nil
end

local function safe_array_value(value, index)
    local ok, item = pcall(function() return value[index] end)
    if ok then return item, true end
    return nil, false
end

local print_head_trigger_candidates

local function print_named_values(label, obj, max_props)
    if obj == nil then return 0 end
    local printed = 0
    local seen = {}
    for _, prop_name in ipairs(equipment_value_properties) do
        if printed >= max_props then break end
        if not seen[prop_name] then
            seen[prop_name] = true
            local value, ok = safe_property(obj, prop_name)
            if ok then
                printed = printed + 1
                print(string.format(
                    "%s       equipment-value %02d [%s] %s = %s",
                    LOG_PREFIX,
                    printed,
                    label,
                    prop_name,
                    truncate(describe_value(value), config.MAX_VALUE_LENGTH)
                ))
            end
        end
    end
    return printed
end

local function describe_entry_details(entry)
    local parts = {}
    for _, prop_name in ipairs(equipment_value_properties) do
        local value, ok = safe_property(entry, prop_name)
        if ok then
            parts[#parts + 1] = prop_name .. "=" .. truncate(describe_value(value), 60)
        end
        if #parts >= config.MAX_EQUIPMENT_ENTRY_PROPERTIES then break end
    end
    return table.concat(parts, "; ")
end

local function print_array_sample(label, value, max_entries)
    local num = safe_array_num(value)
    if not num then
        print(string.format(
            "%s       equipment-array [%s] unavailable value=%s",
            LOG_PREFIX,
            label,
            truncate(describe_value(value), config.MAX_VALUE_LENGTH)
        ))
        return 0
    end

    print(string.format("%s       equipment-array [%s] count=%d", LOG_PREFIX, label, num))
    local printed = 0
    local first_index = 1
    for i = first_index, num do
        if printed >= max_entries then break end
        local entry, ok = safe_array_value(value, i)
        if ok then
            local summary = describe_value(entry)
            local details = describe_entry_details(entry)
            local haystack = tostring(summary) .. " " .. tostring(details)
            local interesting = details ~= "" or matches_any(haystack, config.EQUIPMENT_ENTRY_PATTERNS)
            if interesting or printed < 12 then
                printed = printed + 1
                print(string.format(
                    "%s       equipment-entry %02d [%s] index=%d value=%s details=%s",
                    LOG_PREFIX,
                    printed,
                    label,
                    i,
                    truncate(summary, config.MAX_VALUE_LENGTH),
                    details ~= "" and truncate(details, config.MAX_VALUE_LENGTH) or "<no named values>"
                ))
            end
        end
    end
    return printed
end

local function print_focused_value(label, prop_name, value)
    local value_text = describe_value(value)
    print(string.format(
        "%s       focused-value [%s] %s = %s",
        LOG_PREFIX,
        label,
        prop_name,
        truncate(value_text, config.MAX_VALUE_LENGTH)
    ))

    if is_live_object(value) then
        print_status_object(label .. "." .. prop_name, value)
        print_named_values(label .. "." .. prop_name, value, config.MAX_EQUIPMENT_ENTRY_PROPERTIES)
    else
        local detail_count = print_named_values(label .. "." .. prop_name, value, config.MAX_EQUIPMENT_ENTRY_PROPERTIES)
        if detail_count == 0 and value_text == "<userdata>" then
            log_info("focused-value opaque label=" .. tostring(label) .. " prop=" .. tostring(prop_name))
        end
    end
end

local function print_focused_head_values(label, obj)
    if obj == nil then return end
    for _, prop_name in ipairs(head_equipment_properties) do
        local value, ok = safe_property(obj, prop_name)
        if ok then
            print_focused_value(label, prop_name, value)
        end
    end
end

local function candidate_object_key(value)
    local described = describe_value(value)
    if described and described ~= "<userdata>" and described ~= "<table>" then
        return described
    end
    return tostring(value)
end

local function candidate_signal_text(value)
    local text = trim(text_from_value(value) or "")
    if text == "" or text == "nil" or text == "<userdata>" or text == "<table>" then
        text = trim(describe_value(value) or "")
    end
    if text == "" or text == "nil" or text == "<userdata>" or text == "<table>" then
        return nil
    end
    return text
end

print_head_trigger_candidates = function(label, root)
    if root == nil then return 0 end

    local printed = 0
    local seen_objects = {}
    local seen_lines = {}
    local queue = { { path = label, value = root, depth = 0 } }

    local function emit(path, prop_name, value)
        if printed >= config.MAX_HEAD_TRIGGER_CANDIDATES then return end
        local signal = candidate_signal_text(value)
        if not signal then return end
        local klass = safe_class_name(value) or type(value)
        local fname = safe_fname(value) or ""
        local full = safe_fullname(value) or signal
        local key = tostring(path) .. "|" .. tostring(prop_name) .. "|" .. tostring(signal)
        if seen_lines[key] then return end
        seen_lines[key] = true
        printed = printed + 1
        print(string.format(
            "%s       head-trigger-candidate %02d context=%s prop=%s class=%s name=%s value=%s full=%s",
            LOG_PREFIX,
            printed,
            tostring(path),
            tostring(prop_name),
            tostring(klass),
            fname ~= "" and fname or "<name>",
            truncate(signal, config.MAX_VALUE_LENGTH),
            truncate(full, config.MAX_VALUE_LENGTH)
        ))
    end

    local cursor = 1
    while cursor <= #queue and printed < config.MAX_HEAD_TRIGGER_CANDIDATES do
        local current = queue[cursor]
        cursor = cursor + 1
        local value = current.value
        if value ~= nil then
            local object_key = candidate_object_key(value)
            if not seen_objects[object_key] then
                seen_objects[object_key] = true
                if current.depth > 0 then
                    emit(current.path, "<self>", value)
                end

                for _, prop_name in ipairs(head_trigger_properties) do
                    if printed >= config.MAX_HEAD_TRIGGER_CANDIDATES then break end
                    local prop_value, ok = safe_property(value, prop_name)
                    if ok then
                        local prop_path = tostring(current.path) .. "." .. tostring(prop_name)
                        emit(current.path, prop_name, prop_value)
                        if current.depth < config.MAX_HEAD_TRIGGER_DEPTH then
                            for _, focus_prop in ipairs(head_trigger_focus_properties) do
                                if prop_name == focus_prop then
                                    queue[#queue + 1] = {
                                        path = prop_path,
                                        value = prop_value,
                                        depth = current.depth + 1,
                                    }
                                    break
                                end
                            end
                        end
                    end
                end
            end
        end
    end

    log_info("head-trigger-candidate-scout context=" .. tostring(label) .. " candidates=" .. tostring(printed))
    return printed
end

local function collect_equipment_panels()
    local panels = {}
    local ok_find, objects = pcall(FindAllOf, "WBP_PlayerEquipment_Panel_C")
    if not ok_find or not objects then
        log_info("equipment-panel-widget-scout unavailable reason=no-player-equipment-panel")
        return panels
    end

    for _, obj in ipairs(objects) do
        if #panels >= config.MAX_EQUIPMENT_PANEL_OBJECTS then break end
        if is_live_object(obj) then
            local fullname = safe_fullname(obj) or ""
            panels[#panels + 1] = {
                obj = obj,
                fullname = fullname,
                name = safe_fname(obj) or "",
            }
        end
    end
    return panels
end

local function widget_under_panel(widget_fullname, panel)
    local full = tostring(widget_fullname or "")
    if full == "" or not panel then return false end
    if panel.fullname ~= "" and full:find(panel.fullname, 1, true) then return true end
    if panel.name ~= "" and full:find(panel.name, 1, true) then return true end
    return false
end

local function should_report_global_widget(index, total)
    local head = config.MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS_HEAD or 8
    local tail = config.MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS_TAIL or 8
    if index <= head then return true end
    local window_start = config.EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW_START or 0
    local window_end = config.EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW_END or 0
    if window_start > 0 and window_end >= window_start and index >= window_start and index <= window_end then return true end
    if index > math.max(head, total - tail) then return true end
    return false
end

local function scan_equipment_panel_widgets()
    local panels = collect_equipment_panels()
    print(string.format("%s ==== equipment panel widget-tree scout begin panels=%d ====", LOG_PREFIX, #panels))
    if #panels == 0 then
        print(string.format("%s ==== equipment panel widget-tree scout end reports=0 ====", LOG_PREFIX))
        return 0
    end

    for index, panel in ipairs(panels) do
        print(string.format(
            "%s       equipment-panel %02d class=%s name=%s full=%s",
            LOG_PREFIX,
            index,
            safe_class_name(panel.obj) or "WBP_PlayerEquipment_Panel_C",
            panel.name ~= "" and panel.name or "<panel>",
            panel.fullname ~= "" and panel.fullname or "<full>"
        ))
    end

    local total_reports = 0
    local global_reports = 0
    local seen = {}
    local global_seen = {}
    for _, class_name in ipairs(config.EQUIPMENT_PANEL_WIDGET_CLASS_LIST or {}) do
        if total_reports >= config.MAX_EQUIPMENT_PANEL_WIDGET_REPORTS then break end
        local ok_find, objects = pcall(FindAllOf, class_name)
        local scanned = 0
        local matched = 0
        local global_matched = 0
        local global_candidates = {}
        if ok_find and objects then
            for _, obj in ipairs(objects) do
                scanned = scanned + 1
                if scanned > config.MAX_EQUIPMENT_PANEL_WIDGETS_PER_CLASS then break end
                if is_live_object(obj) then
                    local fullname = safe_fullname(obj) or ""
                    local fname = safe_fname(obj) or ""
                    local klass = safe_class_name(obj) or class_name
                    local haystack = table.concat({ class_name, klass, fname, fullname }, " ")
                    local interesting = matches_any(haystack, config.EQUIPMENT_PANEL_WIDGET_PATTERNS)
                    local key = tostring(class_name) .. "|" .. tostring(fullname)

                    if interesting then
                        local global_key = "global|" .. key
                        if not global_seen[global_key] then
                            global_seen[global_key] = true
                            global_candidates[#global_candidates + 1] = {
                                class_name = class_name,
                                klass = klass,
                                fname = fname,
                                fullname = fullname,
                            }
                        end
                    end

                    local matched_panel = nil
                    for _, panel in ipairs(panels) do
                        if widget_under_panel(fullname, panel) then
                            matched_panel = panel
                            break
                        end
                    end
                    if matched_panel then
                        if interesting and not seen[key] then
                            seen[key] = true
                            matched = matched + 1
                            if total_reports < config.MAX_EQUIPMENT_PANEL_WIDGET_REPORTS then
                                total_reports = total_reports + 1
                                print(string.format(
                                    "%s       equipment-panel-widget %02d class_query=%s class=%s name=%s text=%s full=%s",
                                    LOG_PREFIX,
                                    total_reports,
                                    class_name,
                                    klass,
                                    fname ~= "" and fname or "<name>",
                                    "<not-read-v0.26>",
                                    fullname ~= "" and fullname or "<full>"
                                ))
                            end
                        end
                    end
                end
            end
        end

        local class_reported = 0
        for index, candidate in ipairs(global_candidates) do
            if global_reports >= config.MAX_EQUIPMENT_GLOBAL_WIDGET_REPORTS then break end
            if class_reported >= config.MAX_EQUIPMENT_GLOBAL_WIDGETS_PER_CLASS then break end
            if should_report_global_widget(index, #global_candidates) then
                global_reports = global_reports + 1
                global_matched = global_matched + 1
                class_reported = class_reported + 1
                print(string.format(
                    "%s       equipment-widget-global %02d class_index=%d class_total=%d index_window=%s class_query=%s class=%s name=%s text=%s full=%s",
                    LOG_PREFIX,
                    global_reports,
                    index,
                    #global_candidates,
                    tostring(config.EQUIPMENT_GLOBAL_WIDGET_INDEX_WINDOW or "<none>"),
                    candidate.class_name,
                    candidate.klass,
                    candidate.fname ~= "" and candidate.fname or "<name>",
                    "<not-read-v0.26>",
                    candidate.fullname ~= "" and candidate.fullname or "<full>"
                ))
            end
        end
        log_info(string.format("equipment-panel-widget-class class=%s scanned=%d panel_matched=%d global_matched=%d panel_reports=%d global_reports=%d", class_name, scanned, matched, global_matched, total_reports, global_reports))
    end

    print(string.format("%s ==== equipment panel widget-tree scout end panel_reports=%d global_reports=%d ====", LOG_PREFIX, total_reports, global_reports))
    return total_reports
end

local function scan_equipment_ui_objects()
    runtime_state.last_action = "equipment-panel"
    runtime_state.last_result = "running"
    print(string.format("%s ==== equipment ui/viewmodel scout begin ====", LOG_PREFIX))
    local reports = scan_equipment_panel_widgets()
    runtime_state.last_panel_reports = tonumber(reports) or 0
    runtime_state.last_result = "panel_reports=" .. tostring(runtime_state.last_panel_reports)
    runtime_state.last_scan_time = os.date("%H:%M:%S")
    log_info("equipment-ui broad-viewmodel-scan skipped reason=v0.20-narrow-head-trigger-candidates")
    print(string.format("%s ==== equipment ui/viewmodel scout end ====", LOG_PREFIX))
end

local function find_player_equipment()
    local roots = {}
    local seen = {}
    add_unique_object(roots, seen, find_local_pawn())
    add_unique_object(roots, seen, find_local_controller())

    for _, root in ipairs(roots) do
        for _, prop_name in ipairs({ "Equipment", "EquipmentComponent", "CharacterEquipmentComponent" }) do
            local value, ok = safe_property(root, prop_name)
            if ok and is_live_object(value) then
                return value, prop_name, root
            end
        end
        for _, component in ipairs(collect_components(root)) do
            local class_name = safe_class_name(component)
            if tostring(class_name):find("Equipment", 1, true) then
                return component, "component:" .. tostring(class_name), root
            end
        end
    end

    local ok_find, objects = pcall(FindAllOf, "R5PlayerEquipment")
    if ok_find and objects then
        for _, obj in ipairs(objects) do
            if is_live_object(obj) then
                return obj, "FindAllOf:R5PlayerEquipment", nil
            end
        end
    end

    return nil, "not-found", nil
end

function add_identity_pattern(out, seen, value)
    local text = trim(tostring(value or ""))
    if text == "" or text == "<none>" then return end
    local lower = text:lower()
    if not seen[lower] then
        seen[lower] = true
        out[#out + 1] = lower
    end
end

function active_helmet_identity_patterns()
    local out = {}
    local seen = {}
    local target = active_trigger_target and active_trigger_target() or nil
    if target then
        add_identity_pattern(out, seen, target.id)
        add_identity_pattern(out, seen, target.name)
        add_identity_pattern(out, seen, target.item_params)
        add_identity_pattern(out, seen, tostring(target.item_params or ""):match("([^/%.]+)$"))
        add_identity_pattern(out, seen, target.item_tag)
        add_identity_pattern(out, seen, target.slot_tag)
    end
    for _, pattern in ipairs(config.HELMET_IDENTITY_TARGET_PATTERNS or {}) do
        add_identity_pattern(out, seen, pattern)
    end
    return out
end

function helmet_identity_property_list()
    if type(config.HELMET_IDENTITY_PROPERTY_LIST) == "table" and #config.HELMET_IDENTITY_PROPERTY_LIST > 0 then
        return config.HELMET_IDENTITY_PROPERTY_LIST
    end
    return head_trigger_properties
end

function helmet_identity_signal(value)
    local parts = {}
    local function add(value_text)
        local text = trim(tostring(value_text or ""))
        if text ~= "" and text ~= "nil" and text ~= "<userdata>" and text ~= "<table>" then
            parts[#parts + 1] = text
        end
    end

    add(describe_value(value))
    add(safe_fullname(value))
    add(safe_fname(value))
    add(safe_class_name(value))
    return table.concat(parts, " | ")
end

function helmet_identity_score(context, prop_name, value, patterns)
    local signal = helmet_identity_signal(value)
    local haystack = (tostring(context or "") .. " " .. tostring(prop_name or "") .. " " .. tostring(signal or "")):lower()
    local score = 0
    for _, pattern in ipairs(patterns or {}) do
        local p = tostring(pattern or ""):lower()
        if p ~= "" and haystack:find(p, 1, true) then
            if p:find("base_head", 1, true) or p:find("base.head", 1, true) then
                score = score + 60
            elseif p:find("da_eid_armor_conquistador", 1, true) then
                score = score + 50
            elseif p:find("armor.conquistador", 1, true) then
                score = score + 45
            elseif p:find("armor.head", 1, true) or p == "helmet" or p == "head" then
                score = score + 25
            elseif p == "conquistador" then
                score = score + 15
            else
                score = score + 10
            end
        end
    end
    if haystack:find("head", 1, true) or haystack:find("helmet", 1, true) or haystack:find("mask", 1, true) then
        score = score + 10
    end
    return score, signal
end

function helmet_identity_indexes(num, context)
    local out = {}
    local seen = {}
    local max_entries = math.max(1, tonumber(config.MAX_HELMET_IDENTITY_ARRAY_ENTRIES) or 16)
    local function add(index)
        index = tonumber(index)
        if not index or index < 1 or index > num or seen[index] then return end
        seen[index] = true
        out[#out + 1] = index
    end

    for i = 1, math.min(num, max_entries) do add(i) end
    local lower_context = tostring(context or ""):lower()
    local window_start = tonumber(config.HELMET_IDENTITY_ARRAY_INDEX_WINDOW_START) or 0
    local window_end = tonumber(config.HELMET_IDENTITY_ARRAY_INDEX_WINDOW_END) or 0
    if lower_context:find("slots", 1, true) and window_start > 0 and window_end >= window_start then
        for i = window_start, window_end do add(i) end
    end
    return out
end

function scan_helmet_identity_value(stats, context, prop_name, value, depth)
    if value == nil then return end
    if stats.candidates >= (tonumber(config.MAX_HELMET_IDENTITY_CANDIDATES) or 24) then return end
    stats.candidates = stats.candidates + 1
    local score, signal = helmet_identity_score(context, prop_name, value, stats.patterns)
    local useful = score > 0
    if useful then
        stats.matches = stats.matches + 1
        if score >= 45 then
            stats.observed = true
            runtime_state.helmet_identity_last_seen = runtime_state.helmet_identity_last_scan
        end
        print(string.format(
            "%s       helmet-identity-candidate %02d score=%d context=%s prop=%s class=%s value=%s",
            LOG_PREFIX,
            stats.matches,
            score,
            tostring(context),
            tostring(prop_name),
            safe_class_name(value),
            truncate(signal ~= "" and signal or describe_value(value), config.MAX_VALUE_LENGTH)
        ))
    end

    local array_count = safe_array_num(value)
    if array_count and depth < 1 then
        local indexes = helmet_identity_indexes(array_count, tostring(context) .. "." .. tostring(prop_name))
        print(string.format(
            "%s       helmet-identity-array context=%s prop=%s count=%d sampled=%d",
            LOG_PREFIX,
            tostring(context),
            tostring(prop_name),
            array_count,
            #indexes
        ))
        for _, index in ipairs(indexes) do
            if stats.candidates >= (tonumber(config.MAX_HELMET_IDENTITY_CANDIDATES) or 24) then break end
            local entry, ok = safe_array_value(value, index)
            if ok then
                scan_helmet_identity_value(stats, tostring(context) .. "." .. tostring(prop_name) .. "[" .. tostring(index) .. "]", "<self>", entry, depth + 1)
                if stats.candidates >= (tonumber(config.MAX_HELMET_IDENTITY_CANDIDATES) or 24) then break end
                for _, child_prop in ipairs(helmet_identity_property_list()) do
                    if stats.candidates >= (tonumber(config.MAX_HELMET_IDENTITY_CANDIDATES) or 24) then break end
                    local child, child_ok = safe_property(entry, child_prop)
                    if child_ok then
                        scan_helmet_identity_value(stats, tostring(context) .. "." .. tostring(prop_name) .. "[" .. tostring(index) .. "]", child_prop, child, depth + 1)
                    end
                end
            end
        end
    end
end

function scan_helmet_identity()
    runtime_state.last_action = "helmet-identity"
    runtime_state.last_result = "running"
    runtime_state.helmet_identity_observed = false
    runtime_state.helmet_identity_source = "direct-equipment"
    runtime_state.helmet_identity_last_scan = os.date("%H:%M:%S")
    runtime_state.helmet_identity_last_result = "running"
    runtime_state.helmet_identity_matches = 0
    runtime_state.helmet_identity_candidates = 0

    local target = active_trigger_target and active_trigger_target() or nil
    if not bool_enabled(config.ENABLE_HELMET_IDENTITY_SCOUT) then
        runtime_state.helmet_identity_source = "disabled-after-crash"
        runtime_state.helmet_identity_last_result = "disabled-after-crash"
        runtime_state.last_result = "helmet_identity disabled-after-crash"
        runtime_state.last_scan_time = runtime_state.helmet_identity_last_scan
        log_info("helmet-identity disabled-after-crash observed=false source=direct-equipment target="
            .. tostring(target and target.id or config.TRIGGER_TARGET_ID)
            .. " reason=ptd-helm-crashed-2026-05-20")
        print(string.format(
            "%s ==== helmet identity scout disabled-after-crash target=%s gated_for_paint=false ====",
            LOG_PREFIX,
            tostring(target and target.id or config.TRIGGER_TARGET_ID)
        ))
        return
    end

    local equipment, source, owner = find_player_equipment()
    print(string.format("%s ==== helmet identity scout begin target=%s ====", LOG_PREFIX, tostring(target and target.id or config.TRIGGER_TARGET_ID)))
    if not is_live_object(equipment) then
        runtime_state.helmet_identity_last_result = "equipment-missing"
        runtime_state.last_result = "helmet-identity equipment-missing"
        runtime_state.last_scan_time = runtime_state.helmet_identity_last_scan
        log_info("helmet-identity observed=false source=direct-equipment reason=equipment-missing")
        print(string.format("%s ==== helmet identity scout end observed=false reason=equipment-missing ====", LOG_PREFIX))
        return
    end

    print(string.format(
        "%s       helmet-identity-equipment source=%s owner=%s equipment=%s",
        LOG_PREFIX,
        tostring(source),
        owner and (safe_fullname(owner) or "<owner>") or "<fallback>",
        safe_fullname(equipment) or "<equipment>"
    ))

    local stats = {
        patterns = active_helmet_identity_patterns(),
        observed = false,
        matches = 0,
        candidates = 0,
    }
    scan_helmet_identity_value(stats, "equipment", "<self>", equipment, 0)
    for _, prop_name in ipairs(helmet_identity_property_list()) do
        if stats.candidates >= (tonumber(config.MAX_HELMET_IDENTITY_CANDIDATES) or 24) then break end
        local value, ok = safe_property(equipment, prop_name)
        if ok then
            scan_helmet_identity_value(stats, "equipment", prop_name, value, 0)
        end
    end

    runtime_state.helmet_identity_observed = stats.observed
    runtime_state.helmet_identity_matches = stats.matches
    runtime_state.helmet_identity_candidates = stats.candidates
    runtime_state.helmet_identity_last_result = stats.observed and "observed" or "not-found"
    runtime_state.last_result = "helmet_identity observed=" .. (stats.observed and "true" or "false")
        .. " matches=" .. tostring(stats.matches)
        .. " candidates=" .. tostring(stats.candidates)
        .. " gated_for_paint=false"
    runtime_state.last_scan_time = runtime_state.helmet_identity_last_scan
    log_info("helmet-identity observed=" .. (stats.observed and "true" or "false")
        .. " source=direct-equipment target=" .. tostring(target and target.id or config.TRIGGER_TARGET_ID)
        .. " matches=" .. tostring(stats.matches)
        .. " candidates=" .. tostring(stats.candidates)
        .. " gated_for_paint=false")
    print(string.format(
        "%s ==== helmet identity scout end observed=%s matches=%d candidates=%d gated_for_paint=false ====",
        LOG_PREFIX,
        stats.observed and "true" or "false",
        stats.matches,
        stats.candidates
    ))
end

local function collect_status_roots()
    local objects = {}
    local seen = {}
    local pc = find_local_controller()
    local pawn = find_local_pawn()
    local player_state = nil

    add_unique_object(objects, seen, pc)
    add_unique_object(objects, seen, pawn)

    pcall(function()
        if is_live_object(pawn) then player_state = pawn.PlayerState end
    end)
    if not is_live_object(player_state) then
        pcall(function()
            if is_live_object(pc) then player_state = pc.PlayerState end
        end)
    end
    add_unique_object(objects, seen, player_state)

    local root_count = #objects
    for i = 1, root_count do
        local root = objects[i]
        for _, component in ipairs(collect_components(root)) do
            add_unique_object(objects, seen, component)
        end
        for _, prop_name in ipairs({
        "EquipmentComponent", "CharacterEquipmentComponent", "Equipment",
        "EquippedItems", "Head", "HeadSlot", "HeadItem", "Hat", "Helmet", "Mask",
        "AbilitySystemComponent", "ASC", "ActiveGameplayEffects", "GameplayEffects",
            "StatusEffects", "ActiveStatusEffects", "Buffs", "ActiveBuffs",
            "Modifiers", "Conditions", "Tags", "OwnedTags", "InventoryComponent",
        }) do
            local value = nil
            pcall(function() value = root[prop_name] end)
            add_unique_object(objects, seen, value)
        end
    end

    return objects
end

local function scan_status_effects()
    runtime_state.last_action = "focused-equipment"
    runtime_state.last_result = "running"
    log_info("focused-equipment-scout start version=" .. MOD_VERSION .. " purpose=head-slot-equipment-marker-only")
    print(string.format("%s ==== focused equipment scout begin command=ptd_equipment ====", LOG_PREFIX))

    local pawn = find_local_pawn()
    local pc = find_local_controller()
    if is_live_object(pc) then
        print(string.format(
            "%s       focused-marker [local-controller] class=%s name=%s",
            LOG_PREFIX,
            safe_class_name(pc),
            safe_fullname(pc) or "<unknown>"
        ))
    else
        log_info("focused-equipment local-controller missing")
    end
    if is_live_object(pawn) then
        print(string.format(
            "%s       focused-marker [local-pawn] class=%s name=%s",
            LOG_PREFIX,
            safe_class_name(pawn),
            safe_fullname(pawn) or "<unknown>"
        ))
    else
        log_info("focused-equipment local-pawn missing")
    end

    local equipment, source, owner = find_player_equipment()
    if not is_live_object(equipment) then
        log_info("focused-equipment no R5PlayerEquipment found source=" .. tostring(source))
        print(string.format("%s ==== focused equipment scout end equipment=missing ====", LOG_PREFIX))
        runtime_state.last_equipment_status = "missing"
        runtime_state.last_equipment_source = tostring(source)
        runtime_state.last_result = "equipment=missing"
        runtime_state.last_scan_time = os.date("%H:%M:%S")
        return
    end

    print(string.format(
        "%s       focused-equipment source=%s owner=%s equipment=%s",
        LOG_PREFIX,
        tostring(source),
        owner and (safe_fullname(owner) or "<owner>") or "<fallback>",
        safe_fullname(equipment) or "<equipment>"
    ))
    print(string.format(
        "%s       focused-marker [focused-equipment] source=%s class=%s name=%s",
        LOG_PREFIX,
        tostring(source),
        safe_class_name(equipment),
        safe_fullname(equipment) or "<unknown>"
    ))
    log_info("focused-equipment marker-only no-deep-values=true")

    local equipment_items = nil
    local equipment_slots_view = nil
    pcall(function() equipment_items = equipment.EquipmentItems end)
    pcall(function() equipment_slots_view = equipment.EquipmentSlotsView end)

    print(string.format(
        "%s       focused-marker [focused-equipment-arrays] EquipmentSlotsView=%s EquipmentItems=%s",
        LOG_PREFIX,
        truncate(describe_value(equipment_slots_view), config.MAX_VALUE_LENGTH),
        truncate(describe_value(equipment_items), config.MAX_VALUE_LENGTH)
    ))

    print(string.format("%s ==== focused equipment scout end equipment=ok ====", LOG_PREFIX))
    runtime_state.last_equipment_status = "ok"
    runtime_state.last_equipment_source = tostring(source)
    runtime_state.last_result = "equipment=ok source=" .. tostring(source)
    runtime_state.last_scan_time = os.date("%H:%M:%S")
end

local function scan_status_classes()
    runtime_state.last_action = "class-hunt"
    runtime_state.last_result = "running"
    log_info("equipment-status-class-hunt start version=" .. MOD_VERSION)
    print(string.format("%s ==== equipment/status class/function hunt begin command=ptd_classes ====", LOG_PREFIX))

    local ok_find, classes = pcall(FindObjects, config.MAX_STATUS_CLASS_HUNT_CLASSES, "Class", nil, nil, nil, false)
    if not ok_find or not classes then
        ok_find, classes = pcall(FindAllOf, "Class")
    end
    if not ok_find or not classes then
        log_info("equipment-status-class-hunt unavailable reason=class-discovery-failed")
        runtime_state.last_result = "class-discovery-failed"
        runtime_state.last_scan_time = os.date("%H:%M:%S")
        return
    end

    local scanned = 0
    local printed = 0
    for _, klass in ipairs(classes) do
        if scanned >= config.MAX_STATUS_CLASS_HUNT_CLASSES or printed >= config.MAX_STATUS_CLASS_HUNT_RESULTS then break end
        if is_valid(klass) then
            scanned = scanned + 1
            local class_name = safe_fname(klass) or ""
            local class_full = safe_fullname(klass) or ""
            local class_match = matches_any(class_name .. " " .. class_full, config.STATUS_OBJECT_PATTERNS)
            if class_match then
                printed = printed + 1
                print(string.format(
                    "%s       equipment-status-class %02d class=%s full=%s",
                    LOG_PREFIX,
                    printed,
                    class_name ~= "" and class_name or "<class>",
                    class_full ~= "" and class_full or "<unknown>"
                ))
            end

            local ok_each = pcall(function()
                klass:ForEachFunction(function(func)
                    if printed >= config.MAX_STATUS_CLASS_HUNT_RESULTS then return end
                    local func_name = safe_fname(func) or ""
                    if func_name == "" or not matches_any(func_name, config.STATUS_FUNCTION_PATTERNS) then return end
                    if not class_match and not matches_any(class_name .. " " .. class_full, config.STATUS_OBJECT_PATTERNS) then return end
                    printed = printed + 1
                    print(string.format(
                        "%s       equipment-status-func %02d class=%s func=%s full=%s",
                        LOG_PREFIX,
                        printed,
                        class_name ~= "" and class_name or "<class>",
                        func_name,
                        safe_fullname(func) or "<unknown>"
                    ))
                end)
            end)
            if not ok_each and class_match then
                log_info("equipment-status-class-hunt function scan failed class=" .. tostring(class_name))
            end
        end
    end

    print(string.format("%s ==== equipment/status class/function hunt end printed=%d classes=%d ====", LOG_PREFIX, printed, scanned))
    runtime_state.last_result = "printed=" .. tostring(printed) .. " classes=" .. tostring(scanned)
    runtime_state.last_scan_time = os.date("%H:%M:%S")
end

local status_buff_named_properties = {
    "Status", "StatusEffect", "StatusEffectData", "StatusData",
    "Effect", "EffectData", "EffectDefinition", "EffectAsset",
    "GameplayEffect", "GameplayEffectClass", "GameplayCue", "GE",
    "Buff", "BuffData", "BuffDefinition", "BuffAsset",
    "Data", "DataAsset", "Asset", "Definition", "ItemDef",
    "RowName", "Row", "ID", "Id", "Name", "DisplayName",
    "Title", "Description", "Text", "Tooltip", "ToolTipText",
    "Icon", "IconBrush", "Image", "ImageBrush", "Brush", "Texture",
    "Count", "Stack", "StackCount", "Stacks", "Level",
    "Duration", "RemainingDuration", "Time", "Value", "Amount",
    "Source", "SourceActor", "Owner", "OwningPlayer", "Character",
    "Equipment", "SourceEquipment", "Set", "SetBonus",
    "txt_Name", "txt_Description", "txt_Count", "txt_Duration",
    "img_Icon", "IconWidget", "Image_Icon",
}

local function value_text_signature(value)
    if is_live_object(value) then
        local values = collect_text_values(value)
        local signature = text_signature(values)
        if signature ~= "" then return signature end
    end
    return describe_value(value)
end

local function print_status_buff_named_values(label, obj)
    local printed = 0
    local seen = {}
    for _, prop_name in ipairs(status_buff_named_properties) do
        if printed >= config.MAX_STATUS_BUFF_WIDGET_PROPERTIES then break end
        if not seen[prop_name] then
            seen[prop_name] = true
            local value, ok = safe_property(obj, prop_name)
            if ok and value ~= nil then
                printed = printed + 1
                print(string.format(
                    "%s       status-buff-widget-value %02d [%s] %s = %s",
                    LOG_PREFIX,
                    printed,
                    label,
                    prop_name,
                    truncate(value_text_signature(value), config.MAX_VALUE_LENGTH)
                ))
            end
        end
    end
    return printed
end

local function print_status_buff_property_catalog(label, obj, already_printed)
    if not is_live_object(obj) then return already_printed or 0 end
    local ok_class, klass = pcall(function() return obj:GetClass() end)
    if not ok_class or not klass then return already_printed or 0 end

    local printed = already_printed or 0
    local current = klass
    while current and printed < config.MAX_STATUS_BUFF_WIDGET_PROPERTIES do
        local current_name = safe_fname(current) or "<class>"
        local ok_each = pcall(function()
            current:ForEachProperty(function(prop)
                if printed >= config.MAX_STATUS_BUFF_WIDGET_PROPERTIES then return end
                local prop_name = safe_fname(prop) or ""
                if prop_name == "" or not matches_any(prop_name, config.STATUS_BUFF_PROPERTY_PATTERNS) then return end

                local value, ok_value = safe_property(obj, prop_name)
                if ok_value and value ~= nil then
                    printed = printed + 1
                    print(string.format(
                        "%s       status-buff-widget-prop %02d [%s] %s.%s = %s",
                        LOG_PREFIX,
                        printed,
                        label,
                        current_name,
                        prop_name,
                        truncate(value_text_signature(value), config.MAX_VALUE_LENGTH)
                    ))
                end
            end)
        end)
        if not ok_each then break end

        local ok_super, super = pcall(function() return current:GetSuperStruct() end)
        if not ok_super or not is_valid(super) then break end
        current = super
    end
    return printed
end

local function probe_struct_data(label, widget, struct_ref)
    local struct_name = safe_fullname(struct_ref) or "<unknown-struct>"
    print(string.format("%s       struct-probe begin [%s] struct=%s", LOG_PREFIX, label, struct_name))
    log_info(string.format("struct-probe begin %s struct=%s", label, struct_name))

    local field_count = 0

    local ok_each = pcall(function()
        struct_ref:ForEachProperty(function(prop)
            if field_count >= 30 then return end
            local prop_name = safe_fname(prop) or ""
            if prop_name == "" then return end
            field_count = field_count + 1

            local w_val, w_ok = safe_property(widget, prop_name)
            local w_desc = w_ok and w_val ~= nil and describe_value(w_val) or "<not-readable>"

            local s_val, s_ok = safe_property(struct_ref, prop_name)
            local s_desc = s_ok and s_val ~= nil and describe_value(s_val) or "<not-readable>"

            print(string.format(
                "%s       struct-field %02d [%s] %s widget=%s struct=%s",
                LOG_PREFIX, field_count, label, prop_name,
                truncate(w_desc, config.MAX_VALUE_LENGTH),
                truncate(s_desc, config.MAX_VALUE_LENGTH)
            ))
        end)
    end)

    if not ok_each then
        print(string.format("%s       struct-probe ForEachProperty failed [%s]", LOG_PREFIX, label))
    end

    local deep_names = {
        "BuffName", "BuffDescription", "BuffIcon", "BuffDuration",
        "EffectName", "EffectClass", "EffectAsset", "EffectDef",
        "GameplayEffectClass", "GameplayEffectDef", "GameplayTag",
        "StatusName", "StatusIcon", "StatusDuration", "StatusLevel",
        "RowName", "DataTableRow", "TableRow", "ItemSlug",
        "MaxStacks", "CurrentStacks", "StackCount", "Stacks",
        "bIsDebuff", "bIsPassive", "bIsPermanent",
        "SourceEquipment", "SourceItem", "SourceAbility",
        "SetName", "SetBonus", "BonusDescription",
    }
    local deep_found = 0
    for _, name in ipairs(deep_names) do
        local w_val, w_ok = safe_property(widget, name)
        if w_ok and w_val ~= nil then
            local w_desc_ok, w_desc = pcall(describe_value, w_val)
            if w_desc_ok then
                deep_found = deep_found + 1
                print(string.format(
                    "%s       struct-deep-field [%s] widget.%s = %s",
                    LOG_PREFIX, label, name, truncate(w_desc, config.MAX_VALUE_LENGTH)
                ))
            end
        end
        local s_val, s_ok = safe_property(struct_ref, name)
        if s_ok and s_val ~= nil then
            local s_desc_ok, s_desc = pcall(describe_value, s_val)
            if s_desc_ok then
                deep_found = deep_found + 1
                print(string.format(
                    "%s       struct-deep-field [%s] struct.%s = %s",
                    LOG_PREFIX, label, name, truncate(s_desc, config.MAX_VALUE_LENGTH)
                ))
            end
        end
    end

    local data_val, data_ok = safe_property(widget, "Data")
    if data_ok and data_val ~= nil and type(data_val) == "userdata" then
        local data_ok2 = pcall(function()
            data_val:ForEachProperty(function(prop)
                if field_count >= 40 then return end
                local prop_name = safe_fname(prop) or ""
                if prop_name == "" then return end
                field_count = field_count + 1
                local val, ok = safe_property(data_val, prop_name)
                local desc = ok and val ~= nil and describe_value(val) or "<not-readable>"
                print(string.format(
                    "%s       struct-data-field %02d [%s] Data.%s = %s",
                    LOG_PREFIX, field_count, label, prop_name,
                    truncate(desc, config.MAX_VALUE_LENGTH)
                ))
            end)
        end)
        if not data_ok2 then
            print(string.format("%s       struct-data-field ForEachProperty on Data value failed [%s]", LOG_PREFIX, label))
        end
    end

    print(string.format("%s       struct-probe end [%s] fields=%d deep=%d", LOG_PREFIX, label, field_count, deep_found))
    log_info(string.format("struct-probe end %s fields=%d deep=%d", label, field_count, deep_found))
end

local function scan_status_buff_widgets()
    log_info("status-buff-widget-scout start version=" .. MOD_VERSION)
    print(string.format("%s ==== status buff widget scout begin command=ptd_effects ====", LOG_PREFIX))

    local total_reports = 0
    local seen = {}
    for _, class_name in ipairs(config.STATUS_BUFF_WIDGET_CLASS_LIST or {}) do
        if total_reports >= config.MAX_STATUS_BUFF_WIDGET_REPORTS then break end
        local ok_find, objects = pcall(FindAllOf, class_name)
        local scanned = 0
        local matched = 0
        if ok_find and objects then
            for _, obj in ipairs(objects) do
                if total_reports >= config.MAX_STATUS_BUFF_WIDGET_REPORTS then break end
                scanned = scanned + 1
                if scanned > config.MAX_STATUS_BUFF_WIDGET_OBJECTS then break end
                if is_live_object(obj) then
                    local fname = safe_fname(obj) or ""
                    local fullname = safe_fullname(obj) or ""
                    local klass = safe_class_name(obj) or class_name
                    local haystack = table.concat({ class_name, klass, fname, fullname }, " "):lower()
                    local path_match = matches_any(haystack, config.STATUS_BUFF_WIDGET_PATTERNS)
                    local key = tostring(fname) .. "|" .. tostring(fullname)
                    if path_match and not seen[key] then
                        seen[key] = true
                        matched = matched + 1
                        total_reports = total_reports + 1
                        local label = class_name .. "#" .. tostring(total_reports)
                        print(string.format(
                            "%s       status-buff-widget %02d class_query=%s class=%s name=%s full=%s",
                            LOG_PREFIX,
                            total_reports,
                            class_name,
                            klass,
                            fname ~= "" and fname or "<name>",
                            fullname ~= "" and fullname or "<full>"
                        ))
                        local printed = print_status_buff_named_values(label, obj)
                        print_status_buff_property_catalog(label, obj, printed)
                        local data_ref, data_ok = safe_property(obj, "Data")
                        if bool_enabled(config.ENABLE_STATUS_STRUCT_PROBE) and data_ok and data_ref ~= nil and type(data_ref) == "userdata" then
                            local probe_ok, probe_err = pcall(probe_struct_data, label, obj, data_ref)
                            if not probe_ok then
                                log_info("struct-probe failed " .. label .. ": " .. tostring(probe_err))
                            end
                        elseif data_ok and data_ref ~= nil then
                            print(string.format("%s       struct-probe skipped [%s] reason=disabled-after-crash value=%s", LOG_PREFIX, label, truncate(describe_value(data_ref), config.MAX_VALUE_LENGTH)))
                        end
                    end
                end
            end
        end
        log_info(string.format("status-buff-widget-class class=%s scanned=%d matched=%d reports=%d", class_name, scanned, matched, total_reports))
    end

    print(string.format("%s ==== status buff widget scout end reports=%d ====", LOG_PREFIX, total_reports))
end

local function status_effect_row_key(fullname)
    local text = tostring(fullname or "")
    local root = text:match("(.+WBP_CharacterBuffDescription_C_%d+)%.WidgetTree")
        or text:match("(.+WBP_CharacterBuff_C_%d+)%.WidgetTree")
    if not root then return nil end

    local class = root:match("(WBP_CharacterBuffDescription_C)_%d+$")
        or root:match("(WBP_CharacterBuff_C)_%d+$")
        or "<buff-widget>"
    local instance = root:match("([^%.:]+)$") or root
    return root, class, instance
end

local function ensure_status_effect_row(rows, order, key, class_name, instance_name, full_root)
    if not rows[key] then
        rows[key] = {
            class_name = class_name,
            instance_name = instance_name,
            full_root = full_root,
            name = "",
            description = "",
            count = "",
            duration = "",
            other = {},
            seen = {},
        }
        order[#order + 1] = key
    end
    return rows[key]
end

local function add_status_effect_row_text(row, widget_name, text)
    local clean = truncate(text_signature({ { source = "row", text = text } }), config.MAX_VALUE_LENGTH)
    if clean == "" then return end
    local lower = tostring(widget_name or ""):lower()
    local seen_key = tostring(widget_name) .. "|" .. clean
    if row.seen[seen_key] then return end
    row.seen[seen_key] = true

    if lower:find("name", 1, true) and row.name == "" then
        row.name = clean
    elseif lower:find("description", 1, true) and row.description == "" then
        row.description = clean
    elseif (lower:find("count", 1, true) or lower:find("stack", 1, true)) and row.count == "" then
        row.count = clean
    elseif lower:find("duration", 1, true) and row.duration == "" then
        row.duration = clean
    elseif #row.other < 6 then
        row.other[#row.other + 1] = tostring(widget_name or "<text>") .. "=" .. clean
    end
end

local function print_status_effect_rows(rows, order)
    local printed = 0
    print(string.format("%s ==== status effect row scout begin rows=%d ====", LOG_PREFIX, #order))
    for _, key in ipairs(order) do
        if printed >= config.MAX_STATUS_EFFECT_ROWS then break end
        local row = rows[key]
        if row then
            printed = printed + 1
            print(string.format(
                "%s       status-effect-row %02d class=%s instance=%s name=%s description=%s count=%s duration=%s other=%s full=%s",
                LOG_PREFIX,
                printed,
                row.class_name or "<class>",
                row.instance_name or "<instance>",
                row.name ~= "" and row.name or "<none>",
                row.description ~= "" and row.description or "<none>",
                row.count ~= "" and row.count or "<none>",
                row.duration ~= "" and row.duration or "<none>",
                #row.other > 0 and truncate(table.concat(row.other, " | "), config.MAX_VALUE_LENGTH) or "<none>",
                row.full_root or key
            ))
        end
    end
    print(string.format("%s ==== status effect row scout end reports=%d ====", LOG_PREFIX, printed))
end

function trigger_log_token(value)
    local text = tostring(value or "")
    text = text:gsub("[%c\r\n\t]", " ")
    text = trim(text)
    if text == "" then return "<none>" end
    return truncate(text:gsub("%s+", "_"), config.MAX_VALUE_LENGTH or 160)
end

function active_trigger_target()
    local wanted = tostring(config.TRIGGER_TARGET_ID or "conquistador_helmet"):lower()
    for _, target in ipairs(trigger_targets) do
        if tostring(target.id or ""):lower() == wanted then return target end
    end
    return trigger_targets[1]
end

function trigger_ttl_seconds()
    return tonumber(config.TRIGGER_OBSERVATION_TTL_SECONDS) or 60
end

function trigger_age_seconds()
    if not runtime_state.trigger_observed then return nil end
    local seen = tonumber(runtime_state.trigger_last_seen_epoch or 0) or 0
    if seen <= 0 then return nil end
    local age = os.time() - seen
    if age < 0 then age = 0 end
    return math.floor(age)
end

function trigger_freshness_state()
    local ttl = trigger_ttl_seconds()
    if not runtime_state.trigger_observed then
        return "missing", nil, nil, ttl
    end

    local age = trigger_age_seconds()
    if not age then
        return "stale", nil, 0, ttl
    end

    local expires_in = ttl - age
    if expires_in < 0 then
        return "stale", age, 0, ttl
    end

    return "fresh", age, expires_in, ttl
end

function trigger_freshness_line()
    local freshness, age, expires_in, ttl = trigger_freshness_state()
    return "trigger_freshness state=" .. tostring(freshness)
        .. " age_seconds=" .. tostring(age ~= nil and age or "<none>")
        .. " expires_in=" .. tostring(expires_in ~= nil and expires_in or "<none>")
        .. " ttl_seconds=" .. tostring(ttl)
end

function rum_long_effect_ttl_seconds()
    return tonumber(config.RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS) or trigger_ttl_seconds()
end

function local_timed_buff_ttl_seconds()
    local value = tonumber(config.RUM_DELUSION_TIMED_BUFF_SECONDS) or rum_long_effect_ttl_seconds()
    if value < 1 then value = 1 end
    return math.floor(value)
end

function rum_long_effect_age_seconds()
    if not runtime_state.rum_long_effect_observed then return nil end
    local seen = tonumber(runtime_state.rum_long_effect_last_seen_epoch or 0) or 0
    if seen <= 0 then return nil end
    local age = os.time() - seen
    if age < 0 then age = 0 end
    return math.floor(age)
end

function rum_long_effect_freshness_state()
    local ttl = rum_long_effect_ttl_seconds()
    if not bool_enabled(config.RUM_LONG_EFFECT_ALLOW_PAINT) then
        return "disabled", nil, nil, ttl
    end
    if not runtime_state.rum_long_effect_observed then
        return "missing", nil, nil, ttl
    end

    local age = rum_long_effect_age_seconds()
    if not age then
        return "stale", nil, 0, ttl
    end

    local expires_in = ttl - age
    if expires_in < 0 then
        return "stale", age, 0, ttl
    end

    return "fresh", age, expires_in, ttl
end

function rum_long_effect_freshness_line()
    local freshness, age, expires_in, ttl = rum_long_effect_freshness_state()
    return "rum_long_effect_freshness state=" .. tostring(freshness)
        .. " age_seconds=" .. tostring(age ~= nil and age or "<none>")
        .. " expires_in=" .. tostring(expires_in ~= nil and expires_in or "<none>")
        .. " ttl_seconds=" .. tostring(ttl)
end

function local_timed_buff_state()
    local ttl = local_timed_buff_ttl_seconds()
    if not bool_enabled(config.RUM_DELUSION_TIMED_BUFF_ENABLED) then
        return "disabled", nil, nil, ttl
    end
    if not bool_enabled(config.RUM_LONG_EFFECT_ALLOW_PAINT) then
        return "disabled", nil, nil, ttl
    end

    local started = tonumber(runtime_state.local_timed_buff_started_epoch or 0) or 0
    local expires = tonumber(runtime_state.local_timed_buff_expires_epoch or 0) or 0
    if started <= 0 or expires <= 0 then
        return "missing", nil, nil, ttl
    end

    local now = os.time()
    local age = now - started
    if age < 0 then age = 0 end
    local remaining = expires - now
    if remaining <= 0 then
        return "expired", math.floor(age), 0, ttl
    end

    return "active", math.floor(age), math.floor(remaining), ttl
end

function local_timed_buff_line()
    local state, age, remaining, ttl = local_timed_buff_state()
    local buff_name = runtime_state.local_timed_buff_name ~= ""
        and runtime_state.local_timed_buff_name
        or tostring(config.RUM_DELUSION_TIMED_BUFF_NAME or "Rum Delusion")
    return "local_timed_buff name=" .. trigger_log_token(buff_name)
        .. " state=" .. tostring(state)
        .. " source=" .. trigger_log_token(runtime_state.local_timed_buff_source ~= "" and runtime_state.local_timed_buff_source or "<none>")
        .. " started_at=" .. tostring(runtime_state.local_timed_buff_started_at ~= "" and runtime_state.local_timed_buff_started_at or "<none>")
        .. " expires_at=" .. tostring(runtime_state.local_timed_buff_expires_at ~= "" and runtime_state.local_timed_buff_expires_at or "<none>")
        .. " age_seconds=" .. tostring(age ~= nil and age or "<none>")
        .. " remaining_seconds=" .. tostring(remaining ~= nil and remaining or "<none>")
        .. " ttl_seconds=" .. tostring(ttl)
        .. " refresh_count=" .. tostring(runtime_state.local_timed_buff_refresh_count or 0)
        .. " last_refresh_reason=" .. trigger_log_token(runtime_state.local_timed_buff_last_refresh_reason ~= "" and runtime_state.local_timed_buff_last_refresh_reason or "<none>")
        .. " food_status_runtime_only=true"
end

function reset_local_timed_buff(reason)
    runtime_state.local_timed_buff_name = tostring(config.RUM_DELUSION_TIMED_BUFF_NAME or "Rum Delusion")
    runtime_state.local_timed_buff_source = "reset"
    runtime_state.local_timed_buff_started_at = ""
    runtime_state.local_timed_buff_started_epoch = 0
    runtime_state.local_timed_buff_expires_at = ""
    runtime_state.local_timed_buff_expires_epoch = 0
    runtime_state.local_timed_buff_last_refresh_reason = tostring(reason or "reset")
    runtime_state.local_timed_buff_refresh_count = 0
    if log_info then
        log_info("local-timed-buff reset reason=" .. trigger_log_token(reason or "reset")
            .. " name=" .. trigger_log_token(runtime_state.local_timed_buff_name)
            .. " ttl_seconds=" .. tostring(local_timed_buff_ttl_seconds())
            .. " food_status_runtime_only=true")
    end
end

function refresh_local_timed_buff(source, reason)
    if not bool_enabled(config.RUM_DELUSION_TIMED_BUFF_ENABLED) then
        log_info("local-timed-buff skipped reason=disabled source=" .. trigger_log_token(source or "<none>"))
        return false
    end
    if not bool_enabled(config.RUM_LONG_EFFECT_ALLOW_PAINT) then
        log_info("local-timed-buff skipped reason=rum-paint-disabled source=" .. trigger_log_token(source or "<none>"))
        return false
    end

    local now = os.time()
    local ttl = local_timed_buff_ttl_seconds()
    local expires = now + ttl
    runtime_state.local_timed_buff_name = tostring(config.RUM_DELUSION_TIMED_BUFF_NAME or "Rum Delusion")
    runtime_state.local_timed_buff_source = tostring(source or "rum_long_effect")
    runtime_state.local_timed_buff_started_at = os.date("%H:%M:%S", now)
    runtime_state.local_timed_buff_started_epoch = now
    runtime_state.local_timed_buff_expires_at = os.date("%H:%M:%S", expires)
    runtime_state.local_timed_buff_expires_epoch = expires
    runtime_state.local_timed_buff_last_refresh_reason = tostring(reason or "rum-long-effect-observed")
    runtime_state.local_timed_buff_refresh_count = (tonumber(runtime_state.local_timed_buff_refresh_count or 0) or 0) + 1

    log_info("local-timed-buff refreshed"
        .. " name=" .. trigger_log_token(runtime_state.local_timed_buff_name)
        .. " source=" .. trigger_log_token(runtime_state.local_timed_buff_source)
        .. " started_at=" .. trigger_log_token(runtime_state.local_timed_buff_started_at)
        .. " expires_at=" .. trigger_log_token(runtime_state.local_timed_buff_expires_at)
        .. " remaining_seconds=" .. tostring(ttl)
        .. " ttl_seconds=" .. tostring(ttl)
        .. " refresh_count=" .. tostring(runtime_state.local_timed_buff_refresh_count)
        .. " reason=" .. trigger_log_token(runtime_state.local_timed_buff_last_refresh_reason)
        .. " food_status_runtime_only=true")
    return true
end

function reset_rum_long_effect_observation(reason)
    runtime_state.drunk_status_observed = false
    runtime_state.drunk_status_source = "reset"
    runtime_state.drunk_status_name = ""
    runtime_state.drunk_status_description = ""
    runtime_state.drunk_status_last_scan = ""
    runtime_state.drunk_status_last_seen = ""
    runtime_state.drunk_status_last_result = tostring(reason or "reset")
    runtime_state.drunk_status_reports = 0
    runtime_state.drunk_status_rows = 0
    runtime_state.drunk_status_scan_mode = "reset"
    runtime_state.drunk_status_path_candidates = 0
    runtime_state.drunk_status_text_reads = 0
    runtime_state.drunk_status_stopped_early = false
    runtime_state.rum_long_effect_observed = false
    runtime_state.rum_long_effect_source = "reset"
    runtime_state.rum_long_effect_name = ""
    runtime_state.rum_long_effect_description = ""
    runtime_state.rum_long_effect_last_seen = ""
    runtime_state.rum_long_effect_last_seen_epoch = 0
    runtime_state.rum_long_effect_reports = 0
    reset_local_timed_buff(reason or "reset")
    if log_info then
        log_info("rum-trigger-reset reason=" .. trigger_log_token(reason or "reset")
            .. " ttl_seconds=" .. tostring(rum_long_effect_ttl_seconds())
            .. " food_status_runtime_only=true")
    end
end

function reset_trigger_observation(reason)
    local target = active_trigger_target()
    runtime_state.trigger_target_id = target and target.id or tostring(config.TRIGGER_TARGET_ID or "conquistador_helmet")
    runtime_state.trigger_observed = false
    runtime_state.trigger_source = "reset"
    runtime_state.trigger_status_name = ""
    runtime_state.trigger_status_description = ""
    runtime_state.trigger_last_scan = ""
    runtime_state.trigger_last_scan_epoch = 0
    runtime_state.trigger_last_seen = ""
    runtime_state.trigger_last_seen_epoch = 0
    runtime_state.trigger_last_result = tostring(reason or "reset")
    runtime_state.last_paint_gate = "blocked"
    runtime_state.last_paint_gate_reason = "trigger-reset"
    runtime_state.last_paint_gate_source = "reset"
    reset_rum_long_effect_observation(reason or "reset")
    if log_info then
        log_info("trigger-reset reason=" .. trigger_log_token(reason or "reset")
            .. " target=" .. trigger_log_token(runtime_state.trigger_target_id)
            .. " ttl_seconds=" .. tostring(trigger_ttl_seconds()))
    end
end

function trigger_status_line()
    local target = active_trigger_target()
    local freshness, age, expires_in, ttl = trigger_freshness_state()
    return "trigger target=" .. tostring(target and target.id or runtime_state.trigger_target_id or "<none>")
        .. " observed=" .. (runtime_state.trigger_observed and "true" or "false")
        .. " source=" .. tostring(runtime_state.trigger_source ~= "" and runtime_state.trigger_source or "<none>")
        .. " status=" .. tostring(runtime_state.trigger_status_name ~= "" and runtime_state.trigger_status_name or "<none>")
        .. " description=" .. tostring(runtime_state.trigger_status_description ~= "" and runtime_state.trigger_status_description or "<none>")
        .. " last_scan=" .. tostring(runtime_state.trigger_last_scan ~= "" and runtime_state.trigger_last_scan or "<none>")
        .. " last_seen=" .. tostring(runtime_state.trigger_last_seen ~= "" and runtime_state.trigger_last_seen or "<none>")
        .. " freshness=" .. tostring(freshness)
        .. " age_seconds=" .. tostring(age ~= nil and age or "<none>")
        .. " expires_in=" .. tostring(expires_in ~= nil and expires_in or "<none>")
        .. " ttl_seconds=" .. tostring(ttl)
        .. " require_for_paint=" .. tostring(config.TRIGGER_REQUIRE_FOR_PAINT)
end

function helmet_identity_line()
    return "helmet_identity observed=" .. (runtime_state.helmet_identity_observed and "true" or "false")
        .. " source=" .. tostring(runtime_state.helmet_identity_source ~= "" and runtime_state.helmet_identity_source or "<none>")
        .. " matches=" .. tostring(runtime_state.helmet_identity_matches)
        .. " candidates=" .. tostring(runtime_state.helmet_identity_candidates)
        .. " last_scan=" .. tostring(runtime_state.helmet_identity_last_scan ~= "" and runtime_state.helmet_identity_last_scan or "<none>")
        .. " last_seen=" .. tostring(runtime_state.helmet_identity_last_seen ~= "" and runtime_state.helmet_identity_last_seen or "<none>")
        .. " result=" .. tostring(runtime_state.helmet_identity_last_result ~= "" and runtime_state.helmet_identity_last_result or "<none>")
        .. " gated_for_paint=false"
end

function paint_gate_state()
    if not bool_enabled(config.TRIGGER_REQUIRE_FOR_PAINT) then
        runtime_state.last_paint_gate = "report-only"
        runtime_state.last_paint_gate_reason = "trigger-not-required"
        runtime_state.last_paint_gate_source = "report-only"
        return true, "report-only", "trigger-not-required", "report-only"
    end

    if runtime_state.trigger_observed then
        local freshness = trigger_freshness_state()
        if freshness == "fresh" then
            runtime_state.last_paint_gate = "allowed"
            runtime_state.last_paint_gate_reason = "trigger-observed-fresh"
            runtime_state.last_paint_gate_source = runtime_state.trigger_source ~= "" and runtime_state.trigger_source or "status-effect-ui"
            return true, "allowed", "trigger-observed-fresh", runtime_state.last_paint_gate_source
        end
    end

    if bool_enabled(config.RUM_LONG_EFFECT_ALLOW_PAINT) and bool_enabled(config.RUM_DELUSION_TIMED_BUFF_ENABLED) then
        local buff_state = local_timed_buff_state()
        if buff_state == "active" then
            runtime_state.last_paint_gate = "allowed"
            runtime_state.last_paint_gate_reason = "rum-delusion-buff-active"
            runtime_state.last_paint_gate_source = "local_timed_buff"
            return true, "allowed", "rum-delusion-buff-active", "local_timed_buff"
        end
    end

    local reason = "trigger-not-observed"
    if runtime_state.trigger_observed and trigger_freshness_state() ~= "fresh" then
        reason = "trigger-stale"
    elseif bool_enabled(config.RUM_DELUSION_TIMED_BUFF_ENABLED)
        and local_timed_buff_state() == "expired" then
        reason = "rum-delusion-buff-expired"
    elseif bool_enabled(config.RUM_LONG_EFFECT_ALLOW_PAINT)
        and runtime_state.rum_long_effect_observed
        and rum_long_effect_freshness_state() ~= "fresh" then
        reason = "rum-long-effect-stale"
    elseif bool_enabled(config.RUM_LONG_EFFECT_ALLOW_PAINT)
        and runtime_state.rum_long_effect_observed
        and local_timed_buff_state() ~= "active" then
        reason = "rum-delusion-buff-not-active"
    elseif bool_enabled(config.RUM_LONG_EFFECT_ALLOW_PAINT)
        and not bool_enabled(config.RUM_DELUSION_TIMED_BUFF_ENABLED) then
        reason = "rum-delusion-buff-disabled"
    elseif not bool_enabled(config.RUM_LONG_EFFECT_ALLOW_PAINT) then
        reason = "trigger-not-observed-rum-disabled"
    end

    runtime_state.last_paint_gate = "blocked"
    runtime_state.last_paint_gate_reason = reason
    runtime_state.last_paint_gate_source = "<none>"
    return false, "blocked", reason, "<none>"
end

function paint_gate_line()
    local allowed, state, reason, source = paint_gate_state()
    local rum_freshness = rum_long_effect_freshness_state()
    local buff_state = local_timed_buff_state()
    return "paint_gate required=" .. tostring(bool_enabled(config.TRIGGER_REQUIRE_FOR_PAINT))
        .. " state=" .. tostring(state)
        .. " allowed=" .. (allowed and "true" or "false")
        .. " reason=" .. tostring(reason)
        .. " source=" .. tostring(source or runtime_state.last_paint_gate_source or "<none>")
        .. " target=" .. tostring(runtime_state.trigger_target_id ~= "" and runtime_state.trigger_target_id or config.TRIGGER_TARGET_ID)
        .. " rum_long_effect=" .. tostring(rum_freshness)
        .. " local_timed_buff=" .. tostring(buff_state)
end

function block_paint_for_trigger_gate(action, target_filter)
    local _, state, reason, source = paint_gate_state()
    runtime_state.last_action = tostring(action or "tooltip-paint")
    runtime_state.last_result = "blocked-trigger-gate target=" .. tostring(target_filter ~= "" and target_filter or "any")
        .. " reason=" .. tostring(reason)
    runtime_state.last_target_matches = 0
    runtime_state.last_target_roots = 0
    runtime_state.last_target_item = tostring(target_filter ~= "" and target_filter or "")
    runtime_state.last_display_paints = 0
    runtime_state.last_icon_paints = 0
    runtime_state.last_scan_time = os.date("%H:%M:%S")
    log_info("paint-gate blocked action=" .. tostring(action or "tooltip-paint")
        .. " state=" .. tostring(state)
        .. " reason=" .. tostring(reason)
        .. " source=" .. tostring(source)
        .. " target=" .. tostring(target_filter ~= "" and target_filter or "any")
        .. " " .. trigger_status_line()
        .. " " .. rum_long_effect_line())
    log_info("display-paint skipped reason=trigger-gate-blocked")
    log_info("icon-count-paint skipped reason=trigger-gate-blocked")
end

function observe_trigger_from_status_rows(rows, order)
    local target = active_trigger_target()
    local scan_epoch = os.time()
    runtime_state.trigger_target_id = target and target.id or tostring(config.TRIGGER_TARGET_ID or "conquistador_helmet")
    runtime_state.trigger_source = "status-effect-ui"
    runtime_state.trigger_last_scan = os.date("%H:%M:%S")
    runtime_state.trigger_last_scan_epoch = scan_epoch
    runtime_state.trigger_observed = false
    runtime_state.trigger_status_name = ""
    runtime_state.trigger_status_description = ""
    runtime_state.trigger_last_result = "not-found"

    local best = nil
    for index, key in ipairs(order or {}) do
        if index > config.MAX_STATUS_EFFECT_ROWS then break end
        local row = rows and rows[key] or nil
        if row then
            local other = type(row.other) == "table" and table.concat(row.other, " ") or ""
            local name_text = tostring(row.name or "")
            local description_text = tostring(row.description or "")
            local name_match = matches_any(name_text, config.TRIGGER_STATUS_NAME_PATTERNS)
                or matches_any(other, config.TRIGGER_STATUS_NAME_PATTERNS)
            local description_match = matches_any(description_text, config.TRIGGER_STATUS_DESCRIPTION_PATTERNS)
                or matches_any(other, config.TRIGGER_STATUS_DESCRIPTION_PATTERNS)
            if name_match or description_match then
                local score = (name_match and 20 or 0) + (description_match and 10 or 0)
                if name_text ~= "" then score = score + 3 end
                if description_text ~= "" then score = score + 1 end
                if not best or score > best.score then
                    best = {
                        index = index,
                        score = score,
                        name = name_text,
                        description = description_text,
                    }
                end
            end
        end
    end

    if best then
        runtime_state.trigger_observed = true
        runtime_state.trigger_status_name = best.name ~= "" and best.name or "<none>"
        runtime_state.trigger_status_description = best.description ~= "" and best.description or "<none>"
        runtime_state.trigger_last_seen = runtime_state.trigger_last_scan
        runtime_state.trigger_last_seen_epoch = scan_epoch
        runtime_state.trigger_last_result = "observed"
        log_info("trigger-observed source=status-effect-ui target=" .. trigger_log_token(runtime_state.trigger_target_id)
            .. " observed=true row=" .. tostring(best.index)
            .. " score=" .. tostring(best.score)
            .. " status=" .. trigger_log_token(runtime_state.trigger_status_name)
            .. " description=" .. trigger_log_token(runtime_state.trigger_status_description)
            .. " ttl_seconds=" .. tostring(trigger_ttl_seconds()))
        return true
    end

    log_info("trigger-observed source=status-effect-ui target=" .. trigger_log_token(runtime_state.trigger_target_id)
        .. " observed=false rows=" .. tostring(#(order or {})))
    return false
end

function drunk_status_line()
    return "drunk_status observed=" .. (runtime_state.drunk_status_observed and "true" or "false")
        .. " source=" .. tostring(runtime_state.drunk_status_source ~= "" and runtime_state.drunk_status_source or "<none>")
        .. " required_surface=long-effect-tooltip"
        .. " inventory_item_tooltip_allowed=false"
        .. " status=" .. tostring(runtime_state.drunk_status_name ~= "" and runtime_state.drunk_status_name or "<none>")
        .. " description=" .. tostring(runtime_state.drunk_status_description ~= "" and runtime_state.drunk_status_description or "<none>")
        .. " reports=" .. tostring(runtime_state.drunk_status_reports)
        .. " rows=" .. tostring(runtime_state.drunk_status_rows)
        .. " mode=" .. tostring(runtime_state.drunk_status_scan_mode ~= "" and runtime_state.drunk_status_scan_mode or "<none>")
        .. " path_candidates=" .. tostring(runtime_state.drunk_status_path_candidates)
        .. " text_reads=" .. tostring(runtime_state.drunk_status_text_reads)
        .. " stopped_early=" .. tostring(runtime_state.drunk_status_stopped_early)
        .. " last_scan=" .. tostring(runtime_state.drunk_status_last_scan ~= "" and runtime_state.drunk_status_last_scan or "<none>")
        .. " last_seen=" .. tostring(runtime_state.drunk_status_last_seen ~= "" and runtime_state.drunk_status_last_seen or "<none>")
        .. " result=" .. tostring(runtime_state.drunk_status_last_result ~= "" and runtime_state.drunk_status_last_result or "<none>")
        .. " gated_for_paint=local_timed_buff_only"
end

function rum_long_effect_line()
    local freshness, age, expires_in, ttl = rum_long_effect_freshness_state()
    return "rum_long_effect observed=" .. (runtime_state.rum_long_effect_observed and "true" or "false")
        .. " source=" .. tostring(runtime_state.rum_long_effect_source ~= "" and runtime_state.rum_long_effect_source or "<none>")
        .. " required_surface=long-effect-tooltip"
        .. " inventory_item_tooltip_allowed=false"
        .. " status=" .. tostring(runtime_state.rum_long_effect_name ~= "" and runtime_state.rum_long_effect_name or "<none>")
        .. " description=" .. tostring(runtime_state.rum_long_effect_description ~= "" and runtime_state.rum_long_effect_description or "<none>")
        .. " reports=" .. tostring(runtime_state.rum_long_effect_reports)
        .. " last_seen=" .. tostring(runtime_state.rum_long_effect_last_seen ~= "" and runtime_state.rum_long_effect_last_seen or "<none>")
        .. " freshness=" .. tostring(freshness)
        .. " age_seconds=" .. tostring(age ~= nil and age or "<none>")
        .. " expires_in=" .. tostring(expires_in ~= nil and expires_in or "<none>")
        .. " ttl_seconds=" .. tostring(ttl)
        .. " allow_for_paint=" .. tostring(config.RUM_LONG_EFFECT_ALLOW_PAINT)
        .. " food_status_runtime_only=true"
end

function rum_long_effect_path_match(path_haystack)
    local path = tostring(path_haystack or ""):lower()
    local has_long_effect = path:find("wbp_longeffectspanel", 1, true) ~= nil
        or path:find("wbp_longeffectentity", 1, true) ~= nil
        or path:find("longeffect", 1, true) ~= nil
    local has_tooltip = path:find("wbp_tooltip_item", 1, true) ~= nil
        or path:find("tooltip", 1, true) ~= nil
    return has_long_effect and has_tooltip
end

function rum_long_effect_candidate_complete(candidate)
    return candidate
        and candidate.observed
        and tostring(candidate.name or "") ~= ""
        and tostring(candidate.description or "") ~= ""
end

function update_rum_long_effect_candidate(candidate, fname, text, fullname, klass, class_name, path_haystack)
    if not candidate or not rum_long_effect_path_match(path_haystack) then return false end
    local clean_text = trim(tostring(text or ""))
    if clean_text == "" or clean_text == "<userdata>" then return false end

    local lower_name = tostring(fname or ""):lower()
    local lower_text = clean_text:lower()
    local name_match = lower_name == "txt_itemname"
        and matches_any(lower_text, config.RUM_LONG_EFFECT_NAME_PATTERNS)
    local description_match = not name_match
        and matches_any(lower_text, config.DRUNK_STATUS_TEXT_PATTERNS)
    if not name_match and not description_match then return false end

    candidate.reports = (candidate.reports or 0) + 1
    if name_match then
        candidate.observed = true
        candidate.name = clean_text
        candidate.fullname = fullname
        candidate.klass = klass or class_name or ""
    elseif candidate.description == "" then
        candidate.description = clean_text
    end
    return true
end

function observe_rum_long_effect_candidate(candidate)
    runtime_state.rum_long_effect_observed = false
    runtime_state.rum_long_effect_source = "long-effect-tooltip"
    runtime_state.rum_long_effect_name = ""
    runtime_state.rum_long_effect_description = ""
    runtime_state.rum_long_effect_last_seen = ""
    runtime_state.rum_long_effect_last_seen_epoch = 0
    runtime_state.rum_long_effect_reports = candidate and (candidate.reports or 0) or 0

    if candidate and candidate.observed then
        local seen_at = runtime_state.drunk_status_last_scan ~= "" and runtime_state.drunk_status_last_scan or os.date("%H:%M:%S")
        local seen_epoch = os.time()
        runtime_state.rum_long_effect_observed = true
        local candidate_name = tostring(candidate.name or "")
        local candidate_description = tostring(candidate.description or "")
        runtime_state.rum_long_effect_name = candidate_name ~= "" and candidate_name or "Rum Bottle"
        runtime_state.rum_long_effect_description = candidate_description ~= "" and candidate_description or "<none>"
        runtime_state.rum_long_effect_last_seen = seen_at
        runtime_state.rum_long_effect_last_seen_epoch = seen_epoch
        runtime_state.drunk_status_source = "long-effect-tooltip"
        runtime_state.drunk_status_observed = true
        runtime_state.drunk_status_name = runtime_state.rum_long_effect_name
        runtime_state.drunk_status_description = runtime_state.rum_long_effect_description
        runtime_state.drunk_status_last_seen = seen_at
        runtime_state.drunk_status_last_result = "rum-long-effect-candidate"
        log_info("rum-long-effect-candidate observed=true source=long-effect-tooltip"
            .. " required_surface=long-effect-tooltip"
            .. " inventory_item_tooltip_allowed=false"
            .. " status=" .. trigger_log_token(runtime_state.rum_long_effect_name)
            .. " description=" .. trigger_log_token(runtime_state.rum_long_effect_description)
            .. " reports=" .. tostring(runtime_state.rum_long_effect_reports)
            .. " ttl_seconds=" .. tostring(rum_long_effect_ttl_seconds())
            .. " food_status_runtime_only=true"
            .. " full=" .. trigger_log_token(candidate.fullname or "<none>")
            .. " gated_for_paint=" .. tostring(config.RUM_LONG_EFFECT_ALLOW_PAINT))
        log_info("drunk-status-candidate source=long-effect-tooltip observed=true"
            .. " required_surface=long-effect-tooltip"
            .. " inventory_item_tooltip_allowed=false"
            .. " status=" .. trigger_log_token(runtime_state.drunk_status_name)
            .. " description=" .. trigger_log_token(runtime_state.drunk_status_description)
            .. " gated_for_paint=local_timed_buff_only")
        refresh_local_timed_buff("rum_long_effect", "ptd-drunk-rum-long-effect-observed")
        return true
    end

    log_info("rum-long-effect-candidate observed=false source=long-effect-tooltip reports="
        .. tostring(runtime_state.rum_long_effect_reports)
        .. " required_surface=long-effect-tooltip"
        .. " inventory_item_tooltip_allowed=false"
        .. " gated_for_paint=" .. tostring(config.RUM_LONG_EFFECT_ALLOW_PAINT))
    return false
end

function print_drunk_status_rows(rows, order)
    local printed = 0
    print(string.format("%s ==== drunk status row scout begin rows=%d ====", LOG_PREFIX, #(order or {})))
    for _, key in ipairs(order or {}) do
        if printed >= config.MAX_DRUNK_STATUS_ROWS then break end
        local row = rows and rows[key] or nil
        if row then
            local other = type(row.other) == "table" and table.concat(row.other, " ") or ""
            local haystack = table.concat({
                tostring(row.name or ""),
                tostring(row.description or ""),
                tostring(row.count or ""),
                tostring(row.duration or ""),
                other,
            }, " "):lower()
            local candidate = matches_any(haystack, config.DRUNK_STATUS_TEXT_PATTERNS)
            if candidate then
                printed = printed + 1
                print(string.format(
                    "%s       drunk-status-row %02d class=%s instance=%s name=%s description=%s count=%s duration=%s other=%s full=%s",
                    LOG_PREFIX,
                    printed,
                    row.class_name or "<class>",
                    row.instance_name or "<instance>",
                    row.name ~= "" and row.name or "<none>",
                    row.description ~= "" and row.description or "<none>",
                    row.count ~= "" and row.count or "<none>",
                    row.duration ~= "" and row.duration or "<none>",
                    #row.other > 0 and truncate(table.concat(row.other, " | "), config.MAX_VALUE_LENGTH) or "<none>",
                    row.full_root or key
                ))
            end
        end
    end
    print(string.format("%s ==== drunk status row scout end reports=%d ====", LOG_PREFIX, printed))
end

function observe_drunk_status_from_rows(rows, order)
    runtime_state.drunk_status_source = "status-effect-ui"
    runtime_state.drunk_status_last_scan = os.date("%H:%M:%S")
    runtime_state.drunk_status_observed = false
    runtime_state.drunk_status_name = ""
    runtime_state.drunk_status_description = ""
    runtime_state.drunk_status_last_seen = ""
    runtime_state.drunk_status_last_result = "not-found"

    local best = nil
    for index, key in ipairs(order or {}) do
        if index > config.MAX_DRUNK_STATUS_ROWS then break end
        local row = rows and rows[key] or nil
        if row then
            local other = type(row.other) == "table" and table.concat(row.other, " ") or ""
            local name_text = tostring(row.name or "")
            local description_text = tostring(row.description or "")
            local all_text = table.concat({ name_text, description_text, tostring(row.count or ""), tostring(row.duration or ""), other }, " ")
            local match = matches_any(all_text, config.DRUNK_STATUS_TEXT_PATTERNS)
            if match then
                local score = 10
                if name_text ~= "" and matches_any(name_text, config.DRUNK_STATUS_TEXT_PATTERNS) then score = score + 20 end
                if description_text ~= "" and matches_any(description_text, config.DRUNK_STATUS_TEXT_PATTERNS) then score = score + 10 end
                if name_text ~= "" then score = score + 3 end
                if description_text ~= "" then score = score + 1 end
                if not best or score > best.score then
                    best = {
                        index = index,
                        score = score,
                        name = name_text,
                        description = description_text,
                    }
                end
            end
        end
    end

    if best then
        runtime_state.drunk_status_observed = true
        runtime_state.drunk_status_name = best.name ~= "" and best.name or "<none>"
        runtime_state.drunk_status_description = best.description ~= "" and best.description or "<none>"
        runtime_state.drunk_status_last_seen = runtime_state.drunk_status_last_scan
        runtime_state.drunk_status_last_result = "candidate"
        log_info("drunk-status-candidate source=status-effect-ui observed=true row=" .. tostring(best.index)
            .. " score=" .. tostring(best.score)
            .. " status=" .. trigger_log_token(runtime_state.drunk_status_name)
            .. " description=" .. trigger_log_token(runtime_state.drunk_status_description)
            .. " gated_for_paint=rum_long_effect_only")
        return true
    end

    log_info("drunk-status-candidate source=status-effect-ui observed=false rows=" .. tostring(#(order or {}))
        .. " gated_for_paint=rum_long_effect_only")
    return false
end

local function find_status_row_widget(row)
    if not row or not row.full_root then return nil end
    local instance_id = tostring(row.instance_name or row.full_root):match("(%d+)$")
    if not instance_id then return nil end
    for _, class_name in ipairs(config.STATUS_BUFF_WIDGET_CLASS_LIST or {}) do
        local ok_find, objects = pcall(FindAllOf, class_name)
        local scanned = 0
        if ok_find and objects then
            for _, obj in ipairs(objects) do
                scanned = scanned + 1
                if scanned > config.MAX_STATUS_ROW_OBJECTS then break end
                if is_live_object(obj) then
                    local fullname = safe_fullname(obj) or ""
                    if fullname:find(instance_id, 1, true) then
                        return obj
                    end
                end
            end
        end
    end
    return nil
end

local function print_status_row_nested_fields(row_index, field_name, value)
    if type(value) ~= "userdata" and type(value) ~= "table" then return 0 end

    local printed = 0
    for _, nested_name in ipairs(config.STATUS_ROW_FIELD_NESTED_NAME_LIST or {}) do
        if printed >= config.MAX_STATUS_ROW_FIELD_PROPERTIES then break end
        local nested_value, ok = safe_property(value, nested_name)
        if ok and nested_value ~= nil then
            printed = printed + 1
            print(string.format(
                "%s       status-row-field-prop row=%02d field=%s.%s value=%s",
                LOG_PREFIX,
                row_index,
                tostring(field_name),
                tostring(nested_name),
                truncate(value_text_signature(nested_value), config.MAX_VALUE_LENGTH)
            ))
        end
    end
    return printed
end

local function print_status_row_field_scout(rows, order)
    local row_count = 0
    print(string.format("%s ==== status row field scout begin rows=%d ====", LOG_PREFIX, #order))

    for _, key in ipairs(order) do
        if row_count >= config.MAX_STATUS_EFFECT_ROWS then break end
        local row = rows[key]
        if row then
            row_count = row_count + 1
            local obj = find_status_row_widget(row)
            if obj then
                print(string.format(
                    "%s       status-row-object row=%02d class=%s instance=%s name=%s description=%s full=%s",
                    LOG_PREFIX,
                    row_count,
                    row.class_name or "<class>",
                    row.instance_name or "<instance>",
                    row.name ~= "" and row.name or "<none>",
                    row.description ~= "" and row.description or "<none>",
                    row.full_root or key
                ))

                local field_count = 0
                for _, field_name in ipairs(config.STATUS_ROW_FIELD_NAME_LIST or {}) do
                    if field_count >= config.MAX_STATUS_ROW_FIELDS then break end
                    local value, ok = safe_property(obj, field_name)
                    if ok and value ~= nil then
                        field_count = field_count + 1
                        print(string.format(
                            "%s       status-row-field row=%02d field=%s value=%s",
                            LOG_PREFIX,
                            row_count,
                            tostring(field_name),
                            truncate(value_text_signature(value), config.MAX_VALUE_LENGTH)
                        ))
                        print_status_row_nested_fields(row_count, field_name, value)
                    end
                end
            else
                print(string.format(
                    "%s       status-row-object row=%02d class=%s instance=%s result=not-found full=%s",
                    LOG_PREFIX,
                    row_count,
                    row.class_name or "<class>",
                    row.instance_name or "<instance>",
                    row.full_root or key
                ))
            end
        end
    end

    print(string.format("%s ==== status row field scout end rows=%d ====", LOG_PREFIX, row_count))
end

local function scan_status_effect_ui()
    runtime_state.last_action = "status-effects"
    runtime_state.last_result = "running"
    log_info("status-effect-ui-scout start version=" .. MOD_VERSION)
    print(string.format("%s ==== status/effects ui scout begin command=ptd_effects ====", LOG_PREFIX))

    local total_reports = 0
    local seen = {}
    local rows = {}
    local row_order = {}
    for _, class_name in ipairs(config.STATUS_EFFECT_TEXT_CLASS_LIST or {}) do
        if total_reports >= config.MAX_STATUS_EFFECT_TEXT_REPORTS then break end
        local ok_find, objects = pcall(FindAllOf, class_name)
        local scanned = 0
        local matched = 0
        if ok_find and objects then
            for _, obj in ipairs(objects) do
                if total_reports >= config.MAX_STATUS_EFFECT_TEXT_REPORTS then break end
                scanned = scanned + 1
                if scanned > config.MAX_STATUS_EFFECT_TEXT_OBJECTS then break end
                if is_live_object(obj) then
                    local fname = safe_fname(obj) or ""
                    local fullname = safe_fullname(obj) or ""
                    local klass = safe_class_name(obj) or class_name
                    local values = collect_text_values(obj)
                    local text = text_signature(values)
                    local lower_text = text:lower()
                    local path_haystack = table.concat({ class_name, klass, fname, fullname }, " "):lower()
                    local text_match = matches_any(lower_text, config.STATUS_EFFECT_TEXT_PATTERNS)
                    local path_match = matches_any(path_haystack, config.STATUS_EFFECT_PATH_PATTERNS)
                    local key = tostring(fname) .. "|" .. tostring(fullname) .. "|" .. tostring(text)
                    local row_key, row_class, row_instance = status_effect_row_key(fullname)
                    if row_key then
                        local row = ensure_status_effect_row(rows, row_order, row_key, row_class, row_instance, row_key)
                        add_status_effect_row_text(row, fname, text)
                    end
                    if text_match and path_match and not seen[key] then
                        seen[key] = true
                        matched = matched + 1
                        total_reports = total_reports + 1
                        print(string.format(
                            "%s       status-effect-ui-text %02d class_query=%s class=%s name=%s text=%s full=%s",
                            LOG_PREFIX,
                            total_reports,
                            class_name,
                            klass,
                            fname ~= "" and fname or "<name>",
                            truncate(text, config.MAX_VALUE_LENGTH),
                            fullname ~= "" and fullname or "<full>"
                        ))
                    end
                end
            end
        end
        log_info(string.format("status-effect-ui-class class=%s scanned=%d matched=%d reports=%d", class_name, scanned, matched, total_reports))
    end

    print(string.format("%s ==== status/effects ui scout end reports=%d ====", LOG_PREFIX, total_reports))
    runtime_state.last_effect_reports = total_reports
    runtime_state.last_effect_rows = #row_order
    local trigger_observed = observe_trigger_from_status_rows(rows, row_order)
    runtime_state.last_result = "effect_reports=" .. tostring(total_reports)
        .. " rows=" .. tostring(#row_order)
        .. " trigger=" .. (trigger_observed and "observed" or "not-found")
    runtime_state.last_scan_time = os.date("%H:%M:%S")
    print_status_effect_rows(rows, row_order)
    if bool_enabled(config.ENABLE_STATUS_ROW_FIELD_SCOUT) then
        print_status_row_field_scout(rows, row_order)
    else
        print(string.format("%s status-row-field-scout skipped reason=disabled-after-crash", LOG_PREFIX))
        log_info("status-row-field-scout skipped reason=disabled-after-crash")
    end
    if bool_enabled(config.ENABLE_STATUS_BUFF_WIDGET_SCOUT) then
        scan_status_buff_widgets()
    else
        print(string.format("%s status-buff-widget-scout skipped reason=disabled-after-crash", LOG_PREFIX))
        log_info("status-buff-widget-scout skipped reason=disabled-after-crash")
    end
end

function scan_drunk_status_ui()
    runtime_state.last_action = "drunk-status-scout"
    runtime_state.last_result = "running"
    local scan_mode = tostring(config.DRUNK_STATUS_SCAN_MODE or "long-effect-focused"):lower()
    local focused_long_effect = scan_mode ~= "legacy-broad"
    local max_text_reads = focused_long_effect
        and (tonumber(config.MAX_DRUNK_LONG_EFFECT_TEXT_READS) or 80)
        or (tonumber(config.MAX_DRUNK_STATUS_TEXT_OBJECTS) or 1200)
    runtime_state.drunk_status_scan_mode = scan_mode
    runtime_state.drunk_status_path_candidates = 0
    runtime_state.drunk_status_text_reads = 0
    runtime_state.drunk_status_stopped_early = false
    log_info("drunk-status-ui-scout start version=" .. MOD_VERSION
        .. " mode=" .. scan_mode
        .. " max_text_reads=" .. tostring(max_text_reads)
        .. " required_surface=long-effect-tooltip"
        .. " inventory_item_tooltip_allowed=false"
        .. " gated_for_paint=" .. tostring(config.RUM_LONG_EFFECT_ALLOW_PAINT))
    print(string.format("%s ==== drunk status ui scout begin command=ptd_drunk mode=%s ====", LOG_PREFIX, scan_mode))

    local total_reports = 0
    local seen = {}
    local rows = {}
    local row_order = {}
    local rum_candidate = { observed = false, name = "", description = "", reports = 0, fullname = "", klass = "" }
    local done = false
    for _, class_name in ipairs(config.STATUS_EFFECT_TEXT_CLASS_LIST or {}) do
        if done then break end
        if (not focused_long_effect) and total_reports >= config.MAX_DRUNK_STATUS_TEXT_REPORTS then break end
        local ok_find, objects = pcall(FindAllOf, class_name)
        local scanned = 0
        local matched = 0
        local path_candidates = 0
        local text_reads = 0
        if ok_find and objects then
            for _, obj in ipairs(objects) do
                if done then break end
                if (not focused_long_effect) and total_reports >= config.MAX_DRUNK_STATUS_TEXT_REPORTS then break end
                scanned = scanned + 1
                if scanned > config.MAX_DRUNK_STATUS_TEXT_OBJECTS then break end
                if is_live_object(obj) then
                    local fname = safe_fname(obj) or ""
                    local fullname = safe_fullname(obj) or ""
                    local klass = safe_class_name(obj) or class_name
                    local path_haystack = table.concat({ class_name, klass, fname, fullname }, " "):lower()
                    local rum_path_match = rum_long_effect_path_match(path_haystack)
                    local should_read_text = (not focused_long_effect) or rum_path_match
                    if rum_path_match then
                        path_candidates = path_candidates + 1
                        runtime_state.drunk_status_path_candidates = runtime_state.drunk_status_path_candidates + 1
                    end
                    if should_read_text then
                        if focused_long_effect and runtime_state.drunk_status_text_reads >= max_text_reads then
                            done = true
                            break
                        end
                        runtime_state.drunk_status_text_reads = runtime_state.drunk_status_text_reads + 1
                        text_reads = text_reads + 1
                        local values = collect_text_values(obj)
                        local text = text_signature(values)
                        local lower_text = text:lower()
                        local text_match = matches_any(lower_text, config.DRUNK_STATUS_TEXT_PATTERNS)
                        local path_match = focused_long_effect or matches_any(path_haystack, config.DRUNK_STATUS_PATH_PATTERNS)
                        update_rum_long_effect_candidate(rum_candidate, fname, text, fullname, klass, class_name, path_haystack)
                        local key = tostring(fname) .. "|" .. tostring(fullname) .. "|" .. tostring(text)
                        if not focused_long_effect then
                            local row_key, row_class, row_instance = status_effect_row_key(fullname)
                            if row_key then
                                local row = ensure_status_effect_row(rows, row_order, row_key, row_class, row_instance, row_key)
                                add_status_effect_row_text(row, fname, text)
                            end
                        end
                        if text_match and path_match and not seen[key] then
                            seen[key] = true
                            matched = matched + 1
                            if total_reports < config.MAX_DRUNK_STATUS_TEXT_REPORTS then
                                total_reports = total_reports + 1
                                print(string.format(
                                    "%s       drunk-status-ui-text %02d class_query=%s class=%s name=%s text=%s full=%s",
                                    LOG_PREFIX,
                                    total_reports,
                                    class_name,
                                    klass,
                                    fname ~= "" and fname or "<name>",
                                    truncate(text, config.MAX_VALUE_LENGTH),
                                    fullname ~= "" and fullname or "<full>"
                                ))
                            end
                        end
                        if focused_long_effect
                            and bool_enabled(config.DRUNK_LONG_EFFECT_STOP_AFTER_OBSERVED)
                            and rum_long_effect_candidate_complete(rum_candidate) then
                            runtime_state.drunk_status_stopped_early = true
                            done = true
                        end
                    end
                end
            end
        end
        log_info(string.format(
            "drunk-status-ui-class class=%s mode=%s scanned=%d path_candidates=%d text_reads=%d matched=%d reports=%d stopped_early=%s",
            class_name,
            scan_mode,
            scanned,
            path_candidates,
            text_reads,
            matched,
            total_reports,
            tostring(runtime_state.drunk_status_stopped_early)
        ))
    end

    runtime_state.drunk_status_reports = total_reports
    runtime_state.drunk_status_rows = #row_order
    local row_observed = observe_drunk_status_from_rows(rows, row_order)
    local rum_observed = observe_rum_long_effect_candidate(rum_candidate)
    local observed = row_observed or rum_observed
    local paint_allowed, gate_state, gate_reason, gate_source = paint_gate_state()
    local _, _, rum_expires_in, rum_ttl = rum_long_effect_freshness_state()
    local buff_state, _, buff_remaining, buff_ttl = local_timed_buff_state()
    runtime_state.last_result = "drunk_reports=" .. tostring(total_reports)
        .. " rows=" .. tostring(#row_order)
        .. " candidate=" .. (observed and "observed" or "not-found")
        .. " rum_long_effect=" .. (rum_observed and "observed" or "not-found")
        .. " local_timed_buff=" .. tostring(buff_state)
        .. " paint_gate=" .. tostring(gate_state)
        .. " gate_reason=" .. tostring(gate_reason)
        .. " gate_source=" .. tostring(gate_source)
        .. " mode=" .. tostring(scan_mode)
        .. " path_candidates=" .. tostring(runtime_state.drunk_status_path_candidates)
        .. " text_reads=" .. tostring(runtime_state.drunk_status_text_reads)
        .. " stopped_early=" .. tostring(runtime_state.drunk_status_stopped_early)
    runtime_state.last_scan_time = os.date("%H:%M:%S")
    print_drunk_status_rows(rows, row_order)
    print(string.format("%s %s", LOG_PREFIX, rum_long_effect_line()))
    print(string.format("%s %s", LOG_PREFIX, local_timed_buff_line()))
    if rum_observed and buff_state == "active" then
        print(string.format(
            "%s drunk-status-scout local timed buff active; food_status_runtime_only=true remaining_seconds=%s ttl_seconds=%s paint_gate=%s",
            LOG_PREFIX,
            tostring(buff_remaining ~= nil and buff_remaining or "<none>"),
            tostring(buff_ttl),
            tostring(gate_state)
        ))
    elseif rum_observed and bool_enabled(config.RUM_LONG_EFFECT_ALLOW_PAINT) then
        print(string.format(
            "%s drunk-status-scout rum evidence observed but local timed buff was not active; rum_expires_in=%s rum_ttl_seconds=%s buff_state=%s",
            LOG_PREFIX,
            tostring(rum_expires_in ~= nil and rum_expires_in or "<none>"),
            tostring(rum_ttl),
            tostring(buff_state)
        ))
    elseif rum_observed then
        print(string.format("%s drunk-status-scout rum evidence observed but paint gate disabled by config", LOG_PREFIX))
    else
        print(string.format("%s drunk-status-scout no Rum Bottle long-effect trigger observed; paint gate=%s reason=%s", LOG_PREFIX, tostring(gate_state), tostring(gate_reason)))
    end
    log_info("drunk-status-scout complete reports=" .. tostring(total_reports)
        .. " rows=" .. tostring(#row_order)
        .. " candidate=" .. (observed and "observed" or "not-found")
        .. " rum_long_effect=" .. (rum_observed and "observed" or "not-found")
        .. " required_surface=long-effect-tooltip"
        .. " inventory_item_tooltip_allowed=false"
        .. " local_timed_buff=" .. tostring(buff_state)
        .. " local_timed_buff_remaining_seconds=" .. tostring(buff_remaining ~= nil and buff_remaining or "<none>")
        .. " paint_gate=" .. tostring(gate_state)
        .. " gate_reason=" .. tostring(gate_reason)
        .. " gate_source=" .. tostring(gate_source)
        .. " paint_allowed=" .. tostring(paint_allowed)
        .. " mode=" .. tostring(scan_mode)
        .. " path_candidates=" .. tostring(runtime_state.drunk_status_path_candidates)
        .. " text_reads=" .. tostring(runtime_state.drunk_status_text_reads)
        .. " stopped_early=" .. tostring(runtime_state.drunk_status_stopped_early)
        .. " food_status_runtime_only=true")
    print(string.format(
        "%s ==== drunk status ui scout end reports=%d rows=%d candidate=%s rum_long_effect=%s local_timed_buff=%s paint_gate=%s gate_source=%s mode=%s path_candidates=%d text_reads=%d stopped_early=%s ====",
        LOG_PREFIX,
        total_reports,
        #row_order,
        observed and "observed" or "not-found",
        rum_observed and "observed" or "not-found",
        tostring(buff_state),
        tostring(gate_state),
        tostring(gate_source),
        scan_mode,
        runtime_state.drunk_status_path_candidates,
        runtime_state.drunk_status_text_reads,
        tostring(runtime_state.drunk_status_stopped_early)
    ))
end

local function scan_ui_candidates(expected_target)
    local target_filter = treasure_target_filter(expected_target)
    runtime_state.last_action = "tooltip-paint"
    runtime_state.last_result = "running"
    runtime_state.last_display_paints = 0
    runtime_state.last_icon_paints = 0
    runtime_state.last_ui_scan_scanned = 0
    runtime_state.last_ui_scan_stopped_early = false
    local paint_allowed, gate_state, gate_reason, gate_source = paint_gate_state()
    if not paint_allowed then
        block_paint_for_trigger_gate("tooltip-paint", target_filter)
        return
    end
    log_info("ui scout start version=" .. MOD_VERSION)
    log_info("ui scout mode=guarded-display-and-slot-paint target=" .. (target_filter ~= "" and target_filter or "any") .. " no_inventory_writes=true")
    log_info("paint-gate allowed action=tooltip-paint state=" .. tostring(gate_state)
        .. " reason=" .. tostring(gate_reason)
        .. " source=" .. tostring(gate_source)
        .. " target=" .. (target_filter ~= "" and target_filter or "any")
        .. " " .. trigger_status_line()
        .. " " .. rum_long_effect_line())

    local total_matches = 0
    local context_matches = 0
    local target_matches = 0
    local seen_context = {}
    local target_roots = {}
    local seen_target_roots = {}
    local skipped_already_painted_roots = 0
    local stop_scan_after_roots = bool_enabled(config.STOP_UI_SCAN_AFTER_TARGET_ROOTS) and config.MAX_TOOLTIP_ROOTS > 0
    local stop_scan = false
    for _, class_name in ipairs(config.SCAN_CLASS_LIST or {}) do
        if stop_scan then break end
        local ok_find, objects = pcall(FindAllOf, class_name)
        if not ok_find or not objects then
            log_info("ui-class class=" .. class_name .. " unavailable")
        else
            local scanned = 0
            local matched = 0
            for _, obj in ipairs(objects) do
                if stop_scan then break end
                scanned = scanned + 1
                if scanned > config.MAX_OBJECTS_PER_CLASS then break end
                runtime_state.last_ui_scan_scanned = runtime_state.last_ui_scan_scanned + 1

                if is_live_object(obj) then
                    local fname = safe_fname(obj) or ""
                    local fullname = safe_fullname(obj) or ""
                    local klass = safe_class_name(obj) or class_name
                    local haystack = table.concat({ class_name, klass, fname, fullname }, " ")
                    local target_name_candidate = is_target_name_candidate(fname, fullname)
                    local needs_context_text = config.MAX_CONTEXT_MATCHES > 0
                    local should_collect_text = bool_enabled(config.PRINT_TEXT_VALUES) and (target_name_candidate or needs_context_text)
                    local text_values = should_collect_text and collect_text_values(obj) or {}
                    local text_haystack = ""
                    for _, item in ipairs(text_values) do
                        text_haystack = text_haystack .. " " .. tostring(item.text or "")
                    end
                    local name_match = matches_any(haystack, config.NAME_PATTERNS)
                    local focus_match = matches_any(haystack, config.FOCUS_PATH_PATTERNS)
                    local exclude_match = matches_any(haystack, config.EXCLUDE_PATH_PATTERNS)
                    local target_text_match = target_name_candidate and matches_any(text_haystack, config.TARGET_TEXT_PATTERNS)
                    local detected_target_item = target_text_match and target_item_from_text(text_haystack) or ""
                    local target_filter_match = target_filter == "" or detected_target_item == target_filter
                    local text_match = matches_any(text_haystack, config.TEXT_VALUE_PATTERNS)
                    local report_text_widget = bool_enabled(config.REPORT_ALL_TEXT_WIDGETS)
                        and is_text_widget(class_name, klass)
                        and #text_values > 0
                        and focus_match

                    local context_key = tostring(fname) .. "|" .. text_signature(text_values)
                    local context_duplicate = context_key ~= "|" and seen_context[context_key]
                    local can_report_target = target_text_match and target_filter_match and target_matches < config.MAX_TARGET_MATCHES
                    local can_report_context = context_matches < config.MAX_CONTEXT_MATCHES
                        and not context_duplicate
                        and ((text_match or name_match or report_text_widget) and focus_match and not exclude_match)
                    local should_report = can_report_target or can_report_context

                    if should_report then
                        if can_report_target then
                            target_matches = target_matches + 1
                            local root = tooltip_root(fullname)
                            if root and not seen_target_roots[root] then
                                local item_name = detected_target_item ~= "" and detected_target_item or target_item_from_text(text_haystack)
                                local amount_text, already_painted, amount_fullname, amount_state = tooltip_amount_info_for_root(root)
                                local surface_hint = tooltip_surface_hint(table.concat({ fullname, amount_fullname }, " "))
                                local name_state = widget_state_signature(obj)
                                local root_id = tooltip_root_id(root)
                                if bool_enabled(config.SKIP_ALREADY_PAINTED_TOOLTIP_ROOTS) and already_painted then
                                    skipped_already_painted_roots = skipped_already_painted_roots + 1
                                    print(string.format(
                                        "%s       target-tooltip-root-skip reason=already-painted item=%s root_id=%s surface_hint=%s name_state=%s amount_state=%s amount=%s root=%s",
                                        LOG_PREFIX,
                                        item_name,
                                        root_id,
                                        surface_hint,
                                        truncate(name_state, config.MAX_VALUE_LENGTH),
                                        truncate(amount_state, config.MAX_VALUE_LENGTH),
                                        truncate(amount_text ~= "" and amount_text or "<no amount text>", config.MAX_VALUE_LENGTH),
                                        root
                                    ))
                                else
                                    seen_target_roots[root] = true
                                    target_roots[#target_roots + 1] = {
                                        root = root,
                                        item = item_name,
                                        root_id = root_id,
                                        surface_hint = surface_hint,
                                        amount_before = amount_text,
                                        amount_fullname = amount_fullname,
                                        amount_state = amount_state,
                                        name_fullname = fullname,
                                        name_state = name_state,
                                    }
                                    print(string.format(
                                        "%s       target-tooltip-root %02d item=%s root_id=%s surface_hint=%s name_state=%s amount_state=%s amount=%s root=%s",
                                        LOG_PREFIX,
                                        #target_roots,
                                        item_name,
                                        root_id,
                                        surface_hint,
                                        truncate(name_state, config.MAX_VALUE_LENGTH),
                                        truncate(amount_state, config.MAX_VALUE_LENGTH),
                                        truncate(amount_text ~= "" and amount_text or "<no amount text>", config.MAX_VALUE_LENGTH),
                                        root
                                    ))
                                    if stop_scan_after_roots and #target_roots >= config.MAX_TOOLTIP_ROOTS then
                                        stop_scan = true
                                        runtime_state.last_ui_scan_stopped_early = true
                                    end
                                end
                            end
                        else
                            context_matches = context_matches + 1
                            seen_context[context_key] = true
                        end
                        matched = matched + 1
                        total_matches = total_matches + 1
                        local reason = can_report_target and "target-text"
                            or (text_match and "text")
                            or (exclude_match and "text-over-excluded-path")
                            or (focus_match and "focused-name" or "text-widget")
                        print(string.format(
                            "%s       ui-candidate %02d reason=%s class_query=%s class=%s name=%s full=%s",
                            LOG_PREFIX,
                            total_matches,
                            reason,
                            class_name,
                            klass,
                            fname ~= "" and fname or "<name>",
                            fullname ~= "" and fullname or "<full>"
                        ))
                        local label = class_name .. ":" .. tostring(total_matches)
                        for index, item in ipairs(text_values) do
                            print(string.format(
                                "%s       ui-text %02d [%s] %s = %s",
                                LOG_PREFIX,
                                index,
                                label,
                                item.source,
                                truncate(item.text, config.MAX_VALUE_LENGTH)
                            ))
                        end
                        print_property_names(label, obj)
                    end
                end
            end
            log_info(string.format(
                "ui-class class=%s scanned=%d matched=%d context=%d target=%d stopped_early=%s max_roots=%d",
                class_name,
                scanned,
                matched,
                context_matches,
                target_matches,
                tostring(stop_scan),
                config.MAX_TOOLTIP_ROOTS
            ))
        end
    end

    log_info("ui scout complete matches=" .. tostring(total_matches)
        .. " context=" .. tostring(context_matches)
        .. " target=" .. tostring(target_matches)
        .. " roots=" .. tostring(#target_roots)
        .. " skipped_already_painted_roots=" .. tostring(skipped_already_painted_roots)
        .. " scanned=" .. tostring(runtime_state.last_ui_scan_scanned)
        .. " stopped_early=" .. tostring(runtime_state.last_ui_scan_stopped_early)
        .. " max_roots=" .. tostring(config.MAX_TOOLTIP_ROOTS))
    runtime_state.last_target_matches = target_matches
    runtime_state.last_target_roots = #target_roots
    runtime_state.last_target_item = #target_roots > 0 and first_target_item(target_roots) or target_filter
    runtime_state.last_scan_time = os.date("%H:%M:%S")

    if #target_roots > 0 then
        log_info("display-paint armed reason=target-text target=" .. tostring(target_matches) .. " roots=" .. tostring(#target_roots))
        local _, tooltip_amount_counts = paint_display_amounts(target_roots)
        log_info("icon-count-paint armed reason=target-text target=" .. tostring(target_matches) .. " roots=" .. tostring(#target_roots))
        paint_icon_counts(target_roots, tooltip_amount_counts)
        runtime_state.last_result = "item=" .. tostring(runtime_state.last_target_item ~= "" and runtime_state.last_target_item or "any")
            .. " target=" .. tostring(target_matches)
            .. " roots=" .. tostring(#target_roots)
            .. " display_paints=" .. tostring(runtime_state.last_display_paints)
            .. " icon_paints=" .. tostring(runtime_state.last_icon_paints)
    elseif target_matches > 0 then
        log_info("display-paint skipped reason=no-fresh-tooltip-root target=" .. tostring(target_matches)
            .. " skipped_already_painted_roots=" .. tostring(skipped_already_painted_roots))
        log_info("icon-count-paint skipped reason=no-fresh-tooltip-root")
        runtime_state.last_result = "no-fresh-tooltip-root item=" .. tostring(target_filter ~= "" and target_filter or "any")
            .. " target=" .. tostring(target_matches)
            .. " skipped_already_painted_roots=" .. tostring(skipped_already_painted_roots)
    else
        log_info("display-paint skipped reason=no-target-text")
        log_info("icon-count-paint skipped reason=no-target-text")
        runtime_state.last_result = "no-target-tooltip item=" .. tostring(target_filter ~= "" and target_filter or "any")
    end
end

local function status_lines()
    return {
        MOD_NAME .. " " .. MOD_VERSION,
        "loaded_at=" .. tostring(runtime_state.loaded_at)
            .. " file_log=" .. tostring(runtime_state.file_log_status)
            .. " console=" .. tostring(runtime_state.console_status),
        "session=" .. tostring(runtime_state.session_label)
            .. " last_command_id=" .. tostring(runtime_state.last_command_id ~= "" and runtime_state.last_command_id or "<none>")
            .. " last_command=" .. tostring(runtime_state.last_command ~= "" and runtime_state.last_command or "<none>")
            .. " last_mark=" .. tostring(runtime_state.last_mark ~= "" and runtime_state.last_mark or "<none>"),
        "input=console-only hotkeys=removed commands=ptd help/status/cockpit/goals/route/effects/drunk/buff/cue/piastre/guinea/handoff",
        "last_action=" .. tostring(runtime_state.last_action)
            .. " last_result=" .. tostring(runtime_state.last_result)
            .. " at=" .. tostring(runtime_state.last_scan_time ~= "" and runtime_state.last_scan_time or "<none>"),
        "tooltip target_matches=" .. tostring(runtime_state.last_target_matches)
            .. " roots=" .. tostring(runtime_state.last_target_roots)
            .. " item=" .. tostring(runtime_state.last_target_item ~= "" and runtime_state.last_target_item or "<none>")
            .. " scan_scanned=" .. tostring(runtime_state.last_ui_scan_scanned)
            .. " scan_stopped_early=" .. tostring(runtime_state.last_ui_scan_stopped_early)
            .. " display_paints=" .. tostring(runtime_state.last_display_paints)
            .. " icon_paints=" .. tostring(runtime_state.last_icon_paints),
        "currency_lore=" .. tostring(runtime_state.currency_lore_status)
            .. " themes=" .. tostring(runtime_state.currency_lore_loaded_themes)
            .. " invalid_themes=" .. tostring(runtime_state.currency_lore_invalid_themes)
            .. " market=" .. tostring(runtime_state.currency_lore_market_state)
            .. " pool=" .. tostring(runtime_state.currency_lore_last_pool ~= "" and runtime_state.currency_lore_last_pool or "<none>")
            .. " id=" .. tostring(runtime_state.currency_lore_last_id ~= "" and runtime_state.currency_lore_last_id or "<none>")
            .. " message=" .. tostring(runtime_state.currency_lore_last_message ~= "" and runtime_state.currency_lore_last_message or "<none>"),
        "equipment=" .. tostring(runtime_state.last_equipment_status)
            .. " source=" .. tostring(runtime_state.last_equipment_source ~= "" and runtime_state.last_equipment_source or "<none>")
            .. " panel_reports=" .. tostring(runtime_state.last_panel_reports),
        "effects reports=" .. tostring(runtime_state.last_effect_reports)
            .. " rows=" .. tostring(runtime_state.last_effect_rows),
        trigger_status_line(),
        trigger_freshness_line(),
        helmet_identity_line(),
        drunk_status_line(),
        rum_long_effect_line(),
        local_timed_buff_line(),
        paint_gate_line(),
        "dashboard_bridge=" .. tostring(runtime_state.dashboard_bridge_status)
            .. " last_id=" .. tostring(runtime_state.last_dashboard_command_id ~= "" and runtime_state.last_dashboard_command_id or "<none>")
            .. " last_command=" .. tostring(runtime_state.last_dashboard_command ~= "" and runtime_state.last_dashboard_command or "<none>")
            .. " last_result=" .. tostring(runtime_state.last_dashboard_result ~= "" and runtime_state.last_dashboard_result or "<none>"),
        "delayed_paint=" .. (runtime_state.delayed_paint_pending and "pending" or "idle")
            .. " target=" .. tostring(runtime_state.delayed_paint_target or "any")
            .. " delay_seconds=" .. tostring(runtime_state.delayed_paint_delay_seconds or 0)
            .. " armed_at=" .. tostring(runtime_state.delayed_paint_armed_at ~= "" and runtime_state.delayed_paint_armed_at or "<none>")
            .. " last=" .. tostring(runtime_state.delayed_paint_last),
        "treasure_hunt=" .. (runtime_state.treasure_hunt_armed and "armed" or "idle")
            .. " remaining=" .. tostring(runtime_state.treasure_hunt_remaining)
            .. " successes=" .. tostring(runtime_state.treasure_hunt_successes)
            .. " last=" .. tostring(runtime_state.treasure_hunt_last),
        "file_log_path=" .. tostring(runtime_state.file_log_path ~= "" and runtime_state.file_log_path or "<none>"),
    }
end

local console_param

local function console_log(output_device, message)
    local line = tostring(message or "")
    local ok = false
    if output_device then
        ok = pcall(function() output_device:Log(line) end)
    end
    if not ok then
        print(LOG_PREFIX .. " console " .. line .. "\n")
    end
end

local function console_token(value)
    local text = tostring(value or "")
    text = text:gsub("[%c\r\n\t]", " ")
    text = trim(text)
    if text == "" then return "<none>" end
    return text:gsub("%s+", "_")
end

local function console_join_params(params, start_index)
    local parts = {}
    local index = start_index or 1
    while true do
        local value = console_param(params, index)
        if value == "" then break end
        parts[#parts + 1] = value
        index = index + 1
    end
    return trim(table.concat(parts, " "))
end

local function console_session_params(params, start_index)
    local parts = {}
    local reset_requested = false
    local index = start_index or 1
    while true do
        local value = console_param(params, index)
        if value == "" then break end
        local lowered = tostring(value):lower()
        if lowered == "reset" or lowered == "clear" or lowered == "fresh" or lowered == "--reset" then
            reset_requested = true
        else
            parts[#parts + 1] = value
        end
        index = index + 1
    end
    return trim(table.concat(parts, " ")), reset_requested
end

local function read_enabled_runtime_mods()
    local result = {}
    local mods_path = script_dir() .. "..\\..\\mods.txt"
    local f = io.open(mods_path, "r")
    if not f then
        mods_path = script_dir() .. "..\\..\\enabled.txt"
        f = io.open(mods_path, "r")
    end
    if not f then return result end
    for line in f:lines() do
        local name, enabled = line:match("^%s*([%w_]+)%s*:%s*([01])")
        if name and enabled == "1" then
            result[name] = true
        end
    end
    f:close()
    return result
end

local function enabled_runtime_mod_names(enabled_mods)
    local names = {}
    for name, enabled in pairs(enabled_mods or {}) do
        if enabled then names[#names + 1] = name end
    end
    table.sort(names)
    return names
end

local function next_console_command_id()
    runtime_state.console_sequence = runtime_state.console_sequence + 1
    return os.date("%Y%m%d-%H%M%S") .. "-" .. tostring(runtime_state.console_sequence)
end

local function console_event(kind, fields)
    local parts = {
        "console-event",
        "kind=" .. console_token(kind),
        "session=" .. console_token(runtime_state.session_label),
        "command_id=" .. console_token(runtime_state.last_command_id),
    }
    for key, value in pairs(fields or {}) do
        parts[#parts + 1] = tostring(key) .. "=" .. console_token(value)
    end
    log_info(table.concat(parts, " "))
end

local function console_status(output_device)
    for _, line in ipairs(status_lines()) do
        console_log(output_device, line)
    end
    console_event("status", { result = runtime_state.last_result, action = runtime_state.last_action })
end

local function print_status_to_log()
    for _, line in ipairs(status_lines()) do
        log_info("console-status " .. line)
    end
end

local treasure_hunt_busy = false

local function treasure_hunt_line()
    return "treasure_hunt=" .. (runtime_state.treasure_hunt_armed and "armed" or "idle")
        .. " target=" .. tostring(runtime_state.treasure_hunt_target or "any")
        .. " remaining=" .. tostring(runtime_state.treasure_hunt_remaining)
        .. " interval_ms=" .. tostring(config.TREASURE_HUNT_INTERVAL_MS)
        .. " successes=" .. tostring(runtime_state.treasure_hunt_successes)
        .. " last=" .. tostring(runtime_state.treasure_hunt_last)
end

local function delayed_paint_line()
    return "delayed_paint=" .. (runtime_state.delayed_paint_pending and "pending" or "idle")
        .. " target=" .. tostring(runtime_state.delayed_paint_target or "any")
        .. " delay_seconds=" .. tostring(runtime_state.delayed_paint_delay_seconds or 0)
        .. " armed_at=" .. tostring(runtime_state.delayed_paint_armed_at ~= "" and runtime_state.delayed_paint_armed_at or "<none>")
        .. " last=" .. tostring(runtime_state.delayed_paint_last)
end

local function delayed_paint_seconds(value)
    local delay = tonumber(value)
    if not delay then delay = tonumber(config.DELAYED_PAINT_SECONDS) or 5 end
    delay = math.floor(delay)
    local min_seconds = tonumber(config.DELAYED_PAINT_MIN_SECONDS) or 1
    local max_seconds = tonumber(config.DELAYED_PAINT_MAX_SECONDS) or 15
    if delay < min_seconds then delay = min_seconds end
    if delay > max_seconds then delay = max_seconds end
    return delay
end

local function clear_delayed_paint(reason)
    if runtime_state.delayed_paint_pending then
        log_info("delayed-paint canceled reason=" .. trigger_log_token(reason or "cleared")
            .. " target=" .. tostring(runtime_state.delayed_paint_target or "any"))
    end
    runtime_state.delayed_paint_pending = false
    runtime_state.delayed_paint_last = "canceled:" .. tostring(reason or "cleared")
end

local function schedule_treasure_hunt_tick(delay_ms)
    local delay = tonumber(delay_ms) or tonumber(config.TREASURE_HUNT_INTERVAL_MS) or 1000
    local ok, err = pcall(function()
        ExecuteWithDelay(delay, function()
            local runner = function()
                if not runtime_state.treasure_hunt_armed then return end
                if treasure_hunt_busy then
                    schedule_treasure_hunt_tick(config.TREASURE_HUNT_INTERVAL_MS)
                    return
                end
                if tonumber(runtime_state.treasure_hunt_remaining or 0) <= 0 then
                    runtime_state.treasure_hunt_armed = false
                    runtime_state.treasure_hunt_last = "expired"
                    log_info("treasure-hunt disarmed reason=expired target=" .. tostring(runtime_state.treasure_hunt_target or "any")
                        .. " successes=" .. tostring(runtime_state.treasure_hunt_successes))
                    return
                end

                treasure_hunt_busy = true
                runtime_state.treasure_hunt_remaining = runtime_state.treasure_hunt_remaining - 1
                local ok_scan, scan_err = pcall(scan_ui_candidates, runtime_state.treasure_hunt_target)
                if ok_scan then
                    local paints = tonumber(runtime_state.last_display_paints or 0) or 0
                    if paints > 0 then
                        runtime_state.treasure_hunt_successes = runtime_state.treasure_hunt_successes + 1
                        runtime_state.treasure_hunt_last = "painted:" .. tostring(runtime_state.last_result)
                        log_info("treasure-hunt tick result=painted remaining=" .. tostring(runtime_state.treasure_hunt_remaining)
                            .. " target=" .. tostring(runtime_state.treasure_hunt_target or "any")
                            .. " successes=" .. tostring(runtime_state.treasure_hunt_successes)
                            .. " " .. tostring(runtime_state.last_result))
                        if bool_enabled(config.TREASURE_HUNT_STOP_AFTER_PAINT) then
                            runtime_state.treasure_hunt_armed = false
                            runtime_state.treasure_hunt_last = "painted-stop:" .. tostring(runtime_state.last_result)
                            log_info("treasure-hunt disarmed reason=painted target=" .. tostring(runtime_state.treasure_hunt_target or "any")
                                .. " successes=" .. tostring(runtime_state.treasure_hunt_successes))
                        end
                    else
                        runtime_state.treasure_hunt_last = tostring(runtime_state.last_result)
                        log_info("treasure-hunt tick result=miss remaining=" .. tostring(runtime_state.treasure_hunt_remaining)
                            .. " target=" .. tostring(runtime_state.treasure_hunt_target or "any")
                            .. " last=" .. tostring(runtime_state.last_result))
                    end
                else
                    runtime_state.treasure_hunt_last = "failed"
                    runtime_state.last_error = tostring(scan_err)
                    log_info("treasure-hunt tick failed error=" .. tostring(scan_err))
                end
                treasure_hunt_busy = false

                if runtime_state.treasure_hunt_armed then
                    if tonumber(runtime_state.treasure_hunt_remaining or 0) > 0 then
                        schedule_treasure_hunt_tick(config.TREASURE_HUNT_INTERVAL_MS)
                    else
                        runtime_state.treasure_hunt_armed = false
                        runtime_state.treasure_hunt_last = "expired"
                        log_info("treasure-hunt disarmed reason=expired target=" .. tostring(runtime_state.treasure_hunt_target or "any")
                            .. " successes=" .. tostring(runtime_state.treasure_hunt_successes))
                    end
                end
            end
            if type(ExecuteInGameThread) == "function" then
                ExecuteInGameThread(runner)
            else
                runner()
            end
        end)
    end)
    if not ok then
        runtime_state.treasure_hunt_armed = false
        runtime_state.treasure_hunt_last = "schedule-failed"
        log_info("treasure-hunt schedule-failed error=" .. tostring(err))
    end
end

local function console_treasure_hunt(output_device, target)
    if runtime_state.delayed_paint_pending then
        clear_delayed_paint("direct-hunt")
    end
    local hunt_target = normalized_treasure_target(target)
    local paint_allowed, gate_state, gate_reason, gate_source = paint_gate_state()
    if not paint_allowed then
        runtime_state.treasure_hunt_armed = false
        runtime_state.treasure_hunt_remaining = 0
        runtime_state.treasure_hunt_successes = 0
        runtime_state.treasure_hunt_target = hunt_target
        runtime_state.treasure_hunt_last = "blocked-trigger-gate"
        block_paint_for_trigger_gate("treasure-hunt", hunt_target)
        console_log(output_device, "treasure hunt blocked: no fresh trigger; run ptd reset for a clean gate, ptd drunk after Rum Bottle to start the local timed buff, or deliberately refresh the older Conquistador route with ptd effects")
        console_event("treasure-hunt", {
            result = "blocked-trigger-gate",
            target = hunt_target,
            gate_state = gate_state,
            reason = gate_reason,
            source = gate_source,
            trigger_observed = runtime_state.trigger_observed and "true" or "false",
            rum_long_effect_observed = runtime_state.rum_long_effect_observed and "true" or "false",
            local_timed_buff_state = local_timed_buff_state(),
        })
        return
    end
    runtime_state.treasure_hunt_armed = true
    runtime_state.treasure_hunt_remaining = tonumber(config.TREASURE_HUNT_TICKS) or 15
    runtime_state.treasure_hunt_successes = 0
    runtime_state.treasure_hunt_target = hunt_target
    runtime_state.treasure_hunt_last = "armed"
    local hover_text = hunt_target == "any" and "Piastre or Guinea" or hunt_target
    local stop_after_paint = bool_enabled(config.TREASURE_HUNT_STOP_AFTER_PAINT)
    local stop_note = stop_after_paint and "; stops after first successful paint" or "; lab long-watch mode"
    console_log(output_device, "treasure hunt armed: hover " .. hover_text .. "; ticks=" .. tostring(runtime_state.treasure_hunt_remaining)
        .. " interval_ms=" .. tostring(config.TREASURE_HUNT_INTERVAL_MS) .. stop_note)
    log_info("treasure-hunt armed ticks=" .. tostring(runtime_state.treasure_hunt_remaining)
        .. " target=" .. tostring(hunt_target)
        .. " interval_ms=" .. tostring(config.TREASURE_HUNT_INTERVAL_MS)
        .. " stop_after_paint=" .. tostring(config.TREASURE_HUNT_STOP_AFTER_PAINT)
        .. " paint_gate=" .. tostring(gate_state))
    console_event("treasure-hunt", {
        result = "armed",
        target = hunt_target,
        ticks = runtime_state.treasure_hunt_remaining,
        stop_after_paint = stop_after_paint and "true" or "false",
    })
    schedule_treasure_hunt_tick(50)
end

local function console_treasure_stop(output_device)
    clear_delayed_paint("manual-stop")
    runtime_state.treasure_hunt_armed = false
    runtime_state.treasure_hunt_last = "stopped"
    console_log(output_device, "treasure hunt stopped")
    log_info("treasure-hunt disarmed reason=manual target=" .. tostring(runtime_state.treasure_hunt_target or "any")
        .. " successes=" .. tostring(runtime_state.treasure_hunt_successes))
    console_event("treasure-hunt", { result = "stopped", target = runtime_state.treasure_hunt_target, successes = runtime_state.treasure_hunt_successes })
end

local function console_delayed_treasure_hunt(output_device, target, delay_value)
    local hunt_target = normalized_treasure_target(target)
    local delay_seconds = delayed_paint_seconds(delay_value)
    local paint_allowed, gate_state, gate_reason, gate_source = paint_gate_state()
    if not paint_allowed then
        runtime_state.delayed_paint_pending = false
        runtime_state.delayed_paint_target = hunt_target
        runtime_state.delayed_paint_delay_seconds = delay_seconds
        runtime_state.delayed_paint_last = "blocked-trigger-gate"
        block_paint_for_trigger_gate("delayed-paint", hunt_target)
        console_log(output_device, "delayed paint blocked: no fresh trigger or active Rum Delusion buff")
        console_event("delayed-paint", {
            result = "blocked-trigger-gate",
            target = hunt_target,
            delay_seconds = tostring(delay_seconds),
            gate_state = gate_state,
            reason = gate_reason,
            source = gate_source,
        })
        return
    end

    runtime_state.delayed_paint_pending = true
    runtime_state.delayed_paint_target = hunt_target
    runtime_state.delayed_paint_delay_seconds = delay_seconds
    runtime_state.delayed_paint_armed_at = os.date("%H:%M:%S")
    runtime_state.delayed_paint_last = "armed"
    local hover_text = hunt_target == "any" and "Piastre or Guinea" or hunt_target
    console_log(output_device, "delayed paint armed: close console, hover " .. hover_text
        .. "; fires in " .. tostring(delay_seconds) .. " seconds")
    log_info("delayed-paint armed target=" .. tostring(hunt_target)
        .. " delay_seconds=" .. tostring(delay_seconds)
        .. " paint_gate=" .. tostring(gate_state)
        .. " source=" .. tostring(gate_source))
    console_event("delayed-paint", {
        result = "armed",
        target = hunt_target,
        delay_seconds = tostring(delay_seconds),
        gate_state = gate_state,
        source = gate_source,
    })

    local ok, err = pcall(function()
        ExecuteWithDelay(delay_seconds * 1000, function()
            local runner = function()
                if not runtime_state.delayed_paint_pending then return end
                local delayed_target = runtime_state.delayed_paint_target or hunt_target
                runtime_state.delayed_paint_pending = false
                runtime_state.delayed_paint_last = "firing"
                log_info("delayed-paint firing target=" .. tostring(delayed_target)
                    .. " delay_seconds=" .. tostring(delay_seconds))
                console_event("delayed-paint", {
                    result = "firing",
                    target = delayed_target,
                    delay_seconds = tostring(delay_seconds),
                })
                console_treasure_hunt(nil, delayed_target)
            end
            if type(ExecuteInGameThread) == "function" then
                ExecuteInGameThread(runner)
            else
                runner()
            end
        end)
    end)
    if not ok then
        runtime_state.delayed_paint_pending = false
        runtime_state.delayed_paint_last = "schedule-failed"
        runtime_state.last_error = tostring(err)
        console_log(output_device, "delayed paint schedule failed: " .. tostring(err))
        log_info("delayed-paint schedule-failed target=" .. tostring(hunt_target)
            .. " delay_seconds=" .. tostring(delay_seconds)
            .. " error=" .. tostring(err))
        console_event("delayed-paint", { result = "schedule-failed", target = hunt_target, error = err })
    end
end

function console_param(params, index)
    local value = params and params[index] or nil
    if value == nil then return "" end
    if type(value) == "string" then return value end
    local ok_get, got = pcall(function() return value:Get() end)
    if ok_get and got ~= nil then return tostring(got) end
    return tostring(value)
end

local function console_help(output_device)
    console_log(output_device, "Pirate Treasure Delusion console")
    console_log(output_device, "Current smoke path:")
    console_log(output_device, "ptd ping      - prove the console command path is alive")
    console_log(output_device, "ptd cockpit   - show loaded state, safety, evidence, and next commands")
    console_log(output_device, "ptd session X - label this test session; add reset to clear trigger/buff evidence")
    console_log(output_device, "ptd reset     - clear volatile Conquistador, Rum, and local buff evidence; paint blocks until a fresh signal")
    console_log(output_device, "ptd triggers  - show trigger targets, freshness, gate state, and last observed status row")
    console_log(output_device, "ptd helm      - disabled after v0.57 crash; logs a disabled marker only")
    console_log(output_device, "ptd effects   - manual trigger prep; shallow Character Info effects scout")
    console_log(output_device, "ptd drunk     - start/refresh only from the active Rum Bottle long-effect/status tooltip; inventory item tooltip alone does not count")
    console_log(output_device, "ptd buff      - show the local timed buff state and remaining seconds")
    console_log(output_device, "ptd piastre   - current low-impact Piastre tooltip watch; skips stale painted roots and stops after first paint")
    console_log(output_device, "ptd guinea    - matching Guinea control watch; stops after first paint")
    console_log(output_device, "ptd cue piastre 5 - delayed hover cue; close console and hover Piastre before it fires")
    console_log(output_device, "ptd piastre 5 - shorthand delayed Piastre cue for hover testing without hotkeys")
    console_log(output_device, "ptd handoff   - print status plus Workbench handoff markers")
    console_log(output_device, "No runtime hotkeys are registered in this testing build; use console or Workbench commands only.")
    console_log(output_device, "Reference and evidence helpers:")
    console_log(output_device, "ptd status    - show current mod state")
    console_log(output_device, "ptd goals     - show the current testing goals for this loaded build")
    console_log(output_device, "ptd route     - show the recommended evidence route")
    console_log(output_device, "ptd mark X    - write a timestamped marker into logs")
    console_log(output_device, "ptd currency  - show promoted Piastre/Guinea item paths and safety gates")
    console_log(output_device, "ptd research  - show static research targets behind tooltip/equipment/status routes")
    console_log(output_device, "ptd config    - show key safety settings")
    console_log(output_device, "ptd safe      - show mutation/safety switches")
    console_log(output_device, "ptd stop      - stop the treasure hunt watch")
    console_log(output_device, "Aliases still accepted: ptd now, ptd next, ptd awesome, ptd alcohol, ptd drink, ptd currencies, ptd coins, ptd wallet, ptd targets, ptd evidence")
    console_log(output_device, "Lab-only/manual scouts:")
    console_log(output_device, "ptd paint     - single hover paint attempt; requires fresh Conquistador trigger or active Rum buff by default")
    console_log(output_device, "ptd hunt      - broad Piastre/Guinea watch; prefer ptd piastre for current smoke")
    console_log(output_device, "ptd equipment - focused equipment marker")
    console_log(output_device, "ptd panel     - equipment panel scout")
    console_log(output_device, "ptd classes   - deep diagnostic class/function hunt")
    console_log(output_device, "dashboard bridge accepts these commands for compatibility; prefer the smoke path first")
end

local function console_goal_lines()
    local enabled_mods = read_enabled_runtime_mods()
    local enabled_names = enabled_runtime_mod_names(enabled_mods)
    local lines = {
        "Current PTD testing goals for the loaded game:",
        "Loaded build: " .. MOD_VERSION .. " session=" .. tostring(runtime_state.session_label),
        "Enabled UE4SS mods: " .. (#enabled_names > 0 and table.concat(enabled_names, ", ") or "unavailable from mods.txt"),
        "1. Prove the ptd console is alive and loggable with ptd ping and ptd cockpit.",
        "2. Label the run with ptd session <short-test-name>; use ptd session <short-test-name> reset when a clean gate matters.",
        "3. Use ptd triggers to review the current Conquistador and Rum trigger freshness before testing.",
        "4. Do not run the old direct helmet property scout; ptd helm now records disabled-after-crash only.",
        "5. For v0.75, first prove blocked/no-buff by hovering Piastre and running ptd piastre after a reset.",
        "6. Optional surface guard check: hover the ordinary Rum Bottle inventory item tooltip and run ptd drunk; it should not start the local buff.",
        "7. Drink/use Rum Bottle, open Inventory status buffs or Character Status effects, hover the active Rum Bottle effect tooltip, and run ptd drunk to start a PTD-local Rum Delusion buff.",
        "8. Use ptd buff or ptd triggers to confirm local_timed_buff state=active, ttl_seconds, and remaining_seconds before painting.",
        "9. While Rum Delusion is active, run ptd cue piastre 5, close the console, hover Piastre, and keep Windrose focused until the delayed cue fires; test toolbelt first, then inventory.",
        "10. For v0.75, take a screenshot if the painted tooltip is visible, then mark screenshot_toolbelt_visible, screenshot_inventory_visible, or screenshot_visible_missed after each tooltip test.",
        "11. Open Character Info and use ptd effects only for the already-proven Conquistador comparison route; this can visibly stall the UI, and its observation expires after 60 seconds.",
        "12. Use ptd guinea only as the matching currency control, and ptd hunt only for a deliberate broad Piastre/Guinea lab pass.",
        "13. Keep longer watch behavior as lab-only by changing TREASURE_HUNT_STOP_AFTER_PAINT=false deliberately.",
        "14. Use ptd currency when you need the save-facing item path and safety map behind the display-only route.",
        "15. Use ptd research when you need the static UI/equipment/status targets behind the current route.",
        "16. For long inventory/equipment holds, mark before_inventory_hold and after_inventory_exit, then record any rapid day/night/weather catch-up separately.",
        "17. Finish with ptd handoff, then Workbench Logs > Copy + Prepare Analysis.",
        "Decision gate: v0.75 helps if inventory paint becomes visible or the log proves stale/offscreen tooltip roots were skipped before no-fresh-tooltip-root.",
    }
    if enabled_mods.WR_EveryShipIsAWhale then
        lines[#lines + 1] = "Loaded companion goal: Every ship is a Whale - use its console/dashboard route and look for ARMED, piastre-tracking, REWARD-DETECTED, and grant-success."
    end
    if enabled_mods.WR_BoardingCompletionScout then
        lines[#lines + 1] = "Loaded companion goal: Boarding Completion Scout - use its console/dashboard capture route to prove boarding completion timing and reward objects without mutation."
    end
    if enabled_mods.TradeNetworkScout then
        lines[#lines + 1] = "Loaded companion goal: TradeNetworkScout - use its console/dashboard evidence route to prove vendor, recipe, price, stock, quantity, and authority signals."
    end
    return lines
end

local function console_goals(output_device)
    for _, line in ipairs(console_goal_lines()) do
        console_log(output_device, line)
        log_info("console-goals " .. line)
    end
    console_event("goals", { result = "printed", build = MOD_VERSION })
end

local function research_lines()
    return {
        "PTD research-backed targets:",
        "Dossier: _analysis/WindroseAssetLibrary/requests/20260517-035004-Pirate_Treasure_Delusion_tooltip_equipment_status_research.md",
        "Tooltip class: /Game/UI/META/Inventory/WBP_Tooltip_Item.WBP_Tooltip_Item_C",
        "Tooltip text widgets: txt_ItemName and txt_Amount",
        "Currency list widget: /Game/UI/META/Inventory/WBP_Currency_Item.WBP_Currency_Item_C, including txt_Amount and WBP_Tooltip_Item creation",
        "Coin icon paths: T_ItemIcon_Loot_T02_CoinPiastre_01, T_ItemIcon_Loot_T02_CoinGuinea_01, T_ItemIcon_Loot_T03_CoinGuinea_01",
        "Item data structs: ST_Inventory_Item_Data and ST_Inventory_RequiredItem_Data contain Amount and ItemName fields",
        "Currency itemParams are promoted separately by ptd currency so UI tests do not imply save mutation approval",
        "Equipment UI targets remain WBP_PlayerEquipment_Panel_C, WBP_InventorySlot_Default_C, WBP_InventorySlot_Base_C, WBP_VirtualSlot_C, and WBP_Inventory_Item_C",
        "Status targets remain WBP_CharacterStats_ScreenBig_C, WBP_CharacterBuff_C, WBP_CharacterBuffDescription_C, and ST_CharacterBuff",
        "Trigger target: Conquistador's Helmet itemParams /R5BusinessRules/InventoryItems/Equipments/Armor/DA_EID_Armor_Conquistador_Base_Head.DA_EID_Armor_Conquistador_Base_Head",
        "Trigger status evidence: v0.27/v0.29 Character Info rows showed Conquistador, Bulwark, and 15% damage resistance text.",
        "Drunk/consumable status evidence: v0.70 keeps the path-filtered Rum Bottle long-effect tooltip evidence route, then starts or refreshes a volatile 120-second PTD-local timed buff; use the active Rum Bottle tooltip in Inventory status buffs or Character Status effects, not the ordinary inventory item tooltip or combat HUD icon alone.",
        "Surface guard: ptd drunk accepts WBP_LongEffectsPanel/WBP_LongEffectEntity plus WBP_Tooltip_Item paths; the visible Rum item tooltip in inventory is useful context but should not start the local buff by itself.",
        "Message module evidence: false_treasure_directions is display-only humor; it gives fake dig directions and does not spawn, mark, reveal, or reward treasure.",
        "Safe next proof: prove v0.75 inventory-surface visibility by comparing toolbelt and inventory Piastre root_id/surface_hint traces; do not use direct equipment property walks.",
    }
end

local function currency_lines()
    return {
        "PTD currency target dossier:",
        "Currency catalog: " .. tostring(config.CURRENCY_RESEARCH_DOSSIER),
        "Character Editor research: " .. tostring(config.CHARACTER_EDITOR_RESEARCH_DOSSIER),
        "Agent Edit export: " .. tostring(config.CURRENCY_AGENT_EXPORT_LABEL),
        "Confirmed save-facing model: Piastre and Guinea are standard inventory stack items, not one proven wallet value.",
        "Piastre itemParams: " .. tostring(config.PIASTRE_ITEM_PARAMS),
        "Guinea itemParams: " .. tostring(config.GUINEA_ITEM_PARAMS),
        "Agent Edit enrichment: Piastre maxStackSize=" .. tostring(config.PIASTRE_CONFIRMED_MAX_STACK)
            .. " Guinea maxStackSize=" .. tostring(config.GUINEA_CONFIRMED_MAX_STACK),
        "Meaning for PTD: 9999 is now the researched display target because it matches both coin items' enriched max stack size.",
        "Observed save surfaces: character.inventory.modules[].slots[] and ships[].inventory.modules[].slots[]",
        "Slot reference field: item.itemParams",
        "Slot quantity field: count",
        "PTD rule: display-only UI paint; no slot count writes, no stack normalization, no merge/top-up, no ship inventory touch.",
        "9999 real-stack proof remains separate: throwaway local save, backup SaveProfiles, Steam Cloud off, one player slot only, reload/redump confirmation.",
        "Economy recipe leads are research-only: " .. tostring(config.PIASTRE_RECIPE_LEAD) .. " and " .. tostring(config.GUINEA_RECIPE_LEAD),
    }
end

local function console_research(output_device)
    for _, line in ipairs(research_lines()) do
        console_log(output_device, line)
        log_info("console-research " .. line)
    end
    console_event("research", { result = "printed", build = MOD_VERSION })
end

local function console_currency(output_device)
    for _, line in ipairs(currency_lines()) do
        console_log(output_device, line)
        log_info("console-currency " .. line)
    end
    console_event("currency", { result = "printed", build = MOD_VERSION })
end

function trigger_lines()
    local target = active_trigger_target()
    local lines = {
        "PTD trigger targets:",
        "Active trigger: " .. tostring(target.id) .. " (" .. tostring(target.name) .. ")",
        "Active itemParams: " .. tostring(target.item_params),
        "Active item tag: " .. tostring(target.item_tag),
        "Active slot tag: " .. tostring(target.slot_tag),
        "Active status text: " .. tostring(target.status_names) .. " / " .. tostring(target.status_descriptions),
        "Current observation: " .. trigger_status_line(),
        "Freshness: " .. trigger_freshness_line(),
        "Direct helmet identity: " .. helmet_identity_line(),
        "Drunk consumable scout: " .. drunk_status_line(),
        "Rum long-effect scout: " .. rum_long_effect_line(),
        "Rum freshness: " .. rum_long_effect_freshness_line(),
        "PTD local timed buff: " .. local_timed_buff_line(),
        "Gating: " .. paint_gate_line(),
    }
    for _, item in ipairs(trigger_targets) do
        lines[#lines + 1] = "Target registry: " .. tostring(item.id)
            .. " name=" .. tostring(item.name)
            .. " mode=" .. tostring(item.mode)
            .. " evidence=" .. tostring(item.evidence)
    end
    lines[#lines + 1] = "Backlog: Mask of the First Navigator is not in the exported item catalog yet."
    return lines
end

function console_triggers(output_device)
    local freshness, age, expires_in = trigger_freshness_state()
    local rum_freshness, rum_age, rum_expires_in = rum_long_effect_freshness_state()
    local buff_state, buff_age, buff_remaining = local_timed_buff_state()
    for _, line in ipairs(trigger_lines()) do
        console_log(output_device, line)
        log_info("console-triggers " .. line)
    end
    console_event("triggers", {
        result = "printed",
        target = runtime_state.trigger_target_id,
        observed = runtime_state.trigger_observed and "true" or "false",
        source = runtime_state.trigger_source,
        freshness = freshness,
        age_seconds = tostring(age ~= nil and age or ""),
        expires_in = tostring(expires_in ~= nil and expires_in or ""),
        helmet_identity_observed = runtime_state.helmet_identity_observed and "true" or "false",
        rum_long_effect_observed = runtime_state.rum_long_effect_observed and "true" or "false",
        rum_long_effect_freshness = rum_freshness,
        rum_long_effect_age_seconds = tostring(rum_age ~= nil and rum_age or ""),
        rum_long_effect_expires_in = tostring(rum_expires_in ~= nil and rum_expires_in or ""),
        local_timed_buff_state = buff_state,
        local_timed_buff_age_seconds = tostring(buff_age ~= nil and buff_age or ""),
        local_timed_buff_remaining_seconds = tostring(buff_remaining ~= nil and buff_remaining or ""),
    })
end

local function console_buff(output_device)
    local state, age, remaining, ttl = local_timed_buff_state()
    local line = local_timed_buff_line()
    console_log(output_device, line)
    console_log(output_device, "buff rule: ptd drunk starts or refreshes this local runtime-only timer; reset/session reset clears it; expiry blocks Rum-based coin messages")
    log_info("console-local-timed-buff " .. line)
    console_event("buff", {
        result = "printed",
        state = state,
        age_seconds = tostring(age ~= nil and age or ""),
        remaining_seconds = tostring(remaining ~= nil and remaining or ""),
        ttl_seconds = tostring(ttl),
        source = runtime_state.local_timed_buff_source,
        refresh_count = tostring(runtime_state.local_timed_buff_refresh_count or 0),
    })
end

local function console_trigger_reset(output_device, reason)
    clear_delayed_paint(reason or "console-reset")
    reset_trigger_observation(reason or "console-reset")
    runtime_state.last_action = "trigger-reset"
    runtime_state.last_result = "trigger_reset target=" .. tostring(runtime_state.trigger_target_id)
        .. " rum_trigger_reset=true local_timed_buff_reset=true"
    runtime_state.last_scan_time = os.date("%H:%M:%S")
    console_log(output_device, "volatile Conquistador trigger, Rum evidence, and PTD local timed buff reset; paint is blocked until a fresh observation")
    console_event("trigger-reset", {
        result = "cleared",
        target = runtime_state.trigger_target_id,
        ttl_seconds = tostring(trigger_ttl_seconds()),
        rum_ttl_seconds = tostring(rum_long_effect_ttl_seconds()),
        local_timed_buff_ttl_seconds = tostring(local_timed_buff_ttl_seconds()),
        rum_trigger_reset = "true",
        local_timed_buff_reset = "true",
    })
    console_triggers(output_device)
end

local function append_cockpit_step(lines, state, text)
    state.index = state.index + 1
    lines[#lines + 1] = tostring(state.index) .. ". " .. text
end

local function cockpit_lines()
    local enabled_mods = read_enabled_runtime_mods()
    local enabled_names = enabled_runtime_mod_names(enabled_mods)
    local row_fields_enabled = bool_enabled(config.ENABLE_STATUS_ROW_FIELD_SCOUT)
    local buff_widgets_enabled = bool_enabled(config.ENABLE_STATUS_BUFF_WIDGET_SCOUT)
    local struct_probe_enabled = bool_enabled(config.ENABLE_STATUS_STRUCT_PROBE)
    local effects_mode = (row_fields_enabled or buff_widgets_enabled or struct_probe_enabled)
        and "lab-deep-probes-enabled"
        or "shallow-safe"
    local session = tostring(runtime_state.session_label or "")
    local has_named_session = session ~= "" and session ~= "default"
    local lines = {
        "PTD test cockpit:",
        "Build: " .. MOD_VERSION .. " session=" .. tostring(runtime_state.session_label),
        "Loaded UE4SS mods: " .. (#enabled_names > 0 and table.concat(enabled_names, ", ") or "unavailable from mods.txt"),
        "Safety: no inventory/save mutation; effects_mode=" .. effects_mode
            .. " row_fields=" .. tostring(row_fields_enabled)
            .. " buff_widgets=" .. tostring(buff_widgets_enabled)
            .. " struct_probe=" .. tostring(struct_probe_enabled),
        "Last: action=" .. tostring(runtime_state.last_action)
            .. " result=" .. tostring(runtime_state.last_result)
            .. " at=" .. tostring(runtime_state.last_scan_time ~= "" and runtime_state.last_scan_time or "<none>"),
        "Evidence: equipment=" .. tostring(runtime_state.last_equipment_status)
            .. " panel_reports=" .. tostring(runtime_state.last_panel_reports)
            .. " effects_reports=" .. tostring(runtime_state.last_effect_reports)
            .. " effects_rows=" .. tostring(runtime_state.last_effect_rows)
            .. " tooltip_matches=" .. tostring(runtime_state.last_target_matches)
            .. " ui_scanned=" .. tostring(runtime_state.last_ui_scan_scanned)
            .. " ui_stopped_early=" .. tostring(runtime_state.last_ui_scan_stopped_early)
            .. " display_paints=" .. tostring(runtime_state.last_display_paints)
            .. " icon_paints=" .. tostring(runtime_state.last_icon_paints),
        "Trigger: " .. trigger_status_line(),
        "Trigger freshness: " .. trigger_freshness_line(),
        "Helmet identity: " .. helmet_identity_line(),
        "Drunk status: " .. drunk_status_line(),
        "Rum long effect: " .. rum_long_effect_line(),
        "PTD local timed buff: " .. local_timed_buff_line(),
        "Paint gate: " .. paint_gate_line(),
        "Research route: WBP_Tooltip_Item_C txt_ItemName -> txt_Amount; run ptd research for static targets.",
        "Dashboard bridge: " .. tostring(runtime_state.dashboard_bridge_status)
            .. " last=" .. tostring(runtime_state.last_dashboard_command ~= "" and runtime_state.last_dashboard_command or "<none>")
            .. " result=" .. tostring(runtime_state.last_dashboard_result ~= "" and runtime_state.last_dashboard_result or "<none>"),
        "Delayed hover cue: " .. delayed_paint_line(),
        "Treasure hunt: " .. treasure_hunt_line(),
    }
    if enabled_mods.WR_EveryShipIsAWhale then
        lines[#lines + 1] = "Companion loaded: WR_EveryShipIsAWhale - keep its console/dashboard boarding reward path in the run plan."
    end
    if enabled_mods.WR_BoardingCompletionScout then
        lines[#lines + 1] = "Companion loaded: WR_BoardingCompletionScout - capture boarding completion timing when relevant."
    end
    if enabled_mods.TradeNetworkScout then
        lines[#lines + 1] = "Companion loaded: TradeNetworkScout - capture vendor/recipe authority evidence when relevant."
    end
    lines[#lines + 1] = "Next best commands:"

    local step = { index = 0 }
    if runtime_state.last_command == "" or runtime_state.last_command == "help" then
        append_cockpit_step(lines, step, "ptd ping")
    end
    if not has_named_session then
        append_cockpit_step(lines, step, "ptd session <short-test-name> reset when you need a clean trigger gate")
    end
    if runtime_state.helmet_identity_last_result == "not-run" then
        append_cockpit_step(lines, step, "skip ptd helm; it is disabled after the v0.57 crash")
    elseif runtime_state.helmet_identity_observed then
        append_cockpit_step(lines, step, "ptd mark helmet_identity_ok")
    else
        append_cockpit_step(lines, step, "ptd triggers to review the proven status/effect gate")
    end
    if tonumber(runtime_state.last_panel_reports or 0) <= 0 then
        append_cockpit_step(lines, step, "skip ptd panel unless we deliberately start a new UI-only equipment evidence pass")
    else
        append_cockpit_step(lines, step, "ptd mark panel_ok")
    end
    if runtime_state.drunk_status_last_result == "not-run" then
        append_cockpit_step(lines, step, "for v0.75: use the proven Rum status tooltip route, then ptd cue piastre 5, close console, and hover Piastre before it fires")
    elseif runtime_state.drunk_status_observed then
        append_cockpit_step(lines, step, "ptd buff to review the local timed buff before painting")
    else
        append_cockpit_step(lines, step, "ptd mark rum_long_effect_missing")
    end
    if tonumber(runtime_state.last_effect_rows or 0) <= 0 and tonumber(runtime_state.last_effect_reports or 0) <= 0 then
            append_cockpit_step(lines, step, "optional comparison: open Character Info effects, then ptd effects once; the observation expires after 60 seconds")
    elseif not runtime_state.trigger_observed then
        append_cockpit_step(lines, step, "ptd triggers to review why the Conquistador status trigger was not observed; paint should stay blocked")
    elseif trigger_freshness_state() ~= "fresh" then
        append_cockpit_step(lines, step, "ptd reset for a clean blocked gate, or deliberately refresh with ptd effects")
    else
        append_cockpit_step(lines, step, "ptd mark trigger_ok")
    end
    if tonumber(runtime_state.last_target_matches or 0) <= 0 and tonumber(runtime_state.last_display_paints or 0) <= 0 then
        append_cockpit_step(lines, step, "paint check: after an active Rum Delusion buff, use ptd cue piastre 5 while hovering toolbelt Piastre first, then inventory Piastre; v0.75 logs root_id, surface_hint, and stale-root skips")
        if not runtime_state.treasure_hunt_armed then
            append_cockpit_step(lines, step, "keep longer hunts lab-only with TREASURE_HUNT_STOP_AFTER_PAINT=false")
        end
    else
        append_cockpit_step(lines, step, "ptd mark tooltip_ok")
    end
    append_cockpit_step(lines, step, "ptd currency if the Piastre/Guinea item path or safety gate needs static context")
    append_cockpit_step(lines, step, "ptd research if the tooltip/equipment target needs static context")
    append_cockpit_step(lines, step, "ptd mark before_inventory_hold, then ptd mark after_inventory_exit around long UI holds")
    append_cockpit_step(lines, step, "take a screenshot if the painted tooltip is visible, then mark screenshot_toolbelt_visible, screenshot_inventory_visible, or screenshot_visible_missed")
    append_cockpit_step(lines, step, "ptd handoff, then Workbench Logs > Copy + Prepare Analysis")
    return lines
end

local function console_cockpit(output_device)
    local freshness, age, expires_in = trigger_freshness_state()
    local rum_freshness, rum_age, rum_expires_in = rum_long_effect_freshness_state()
    local buff_state, buff_age, buff_remaining = local_timed_buff_state()
    for _, line in ipairs(cockpit_lines()) do
        console_log(output_device, line)
        log_info("console-cockpit " .. line)
    end
    console_event("cockpit", {
        result = "printed",
        build = MOD_VERSION,
        equipment = runtime_state.last_equipment_status,
        panel_reports = runtime_state.last_panel_reports,
        effects_rows = runtime_state.last_effect_rows,
        trigger_observed = runtime_state.trigger_observed and "true" or "false",
        trigger_freshness = freshness,
        trigger_age_seconds = tostring(age ~= nil and age or ""),
        trigger_expires_in = tostring(expires_in ~= nil and expires_in or ""),
        helmet_identity_observed = runtime_state.helmet_identity_observed and "true" or "false",
        drunk_status_observed = runtime_state.drunk_status_observed and "true" or "false",
        rum_long_effect_observed = runtime_state.rum_long_effect_observed and "true" or "false",
        rum_long_effect_freshness = rum_freshness,
        rum_long_effect_age_seconds = tostring(rum_age ~= nil and rum_age or ""),
        rum_long_effect_expires_in = tostring(rum_expires_in ~= nil and rum_expires_in or ""),
        local_timed_buff_state = buff_state,
        local_timed_buff_age_seconds = tostring(buff_age ~= nil and buff_age or ""),
        local_timed_buff_remaining_seconds = tostring(buff_remaining ~= nil and buff_remaining or ""),
        tooltip_matches = runtime_state.last_target_matches,
        tooltip_scan_scanned = runtime_state.last_ui_scan_scanned,
        tooltip_scan_stopped_early = runtime_state.last_ui_scan_stopped_early and "true" or "false",
    })
end

local function console_config(output_device)
    console_log(output_device, "display_paint=" .. tostring(config.ENABLE_DISPLAY_PAINT)
        .. " icon_count_paint=" .. tostring(config.ENABLE_ICON_COUNT_PAINT)
        .. " file_log=" .. tostring(config.ENABLE_FILE_LOG))
    console_log(output_device, "scan_classes=" .. tostring(config.SCAN_CLASSES)
        .. " target_text=" .. tostring(config.TARGET_TEXT_FILTER)
        .. " stop_after_roots=" .. tostring(config.STOP_UI_SCAN_AFTER_TARGET_ROOTS)
        .. " max_tooltip_roots=" .. tostring(config.MAX_TOOLTIP_ROOTS))
    console_log(output_device, "paint_text piastre=" .. tostring(config.PIASTRE_FULL_STACK_TEXT)
        .. " guinea=" .. tostring(config.GUINEA_FULL_STACK_TEXT)
        .. " max_display_paints=" .. tostring(config.MAX_DISPLAY_PAINTS)
        .. " repaint_ms=" .. tostring(config.DISPLAY_PAINT_RETRY_MS)
        .. " delayed_paint_seconds=" .. tostring(config.DELAYED_PAINT_SECONDS)
        .. " delayed_paint_range=" .. tostring(config.DELAYED_PAINT_MIN_SECONDS) .. "-" .. tostring(config.DELAYED_PAINT_MAX_SECONDS)
        .. " trace_tooltip_surfaces=" .. tostring(config.TRACE_TOOLTIP_SURFACES)
        .. " skip_already_painted_tooltip_roots=" .. tostring(config.SKIP_ALREADY_PAINTED_TOOLTIP_ROOTS))
    console_log(output_device, "currency_lore=" .. tostring(runtime_state.currency_lore_status)
        .. " enabled=" .. tostring(currency_lore_config.settings.enabled)
        .. " themes=" .. tostring(runtime_state.currency_lore_loaded_themes)
        .. " active=" .. tostring(runtime_state.currency_lore_active_themes ~= "" and runtime_state.currency_lore_active_themes or "<none>")
        .. " market_integration=" .. tostring(currency_lore_config.settings.enableDrownedMerchantIntegration)
        .. " rotation_seconds=" .. tostring(currency_lore_config.settings.rotationIntervalSeconds)
        .. " max_message_length=" .. tostring(currency_lore_config.settings.maxMessageLength))
    console_log(output_device, "currency_lore_last pool=" .. tostring(runtime_state.currency_lore_last_pool ~= "" and runtime_state.currency_lore_last_pool or "<none>")
        .. " id=" .. tostring(runtime_state.currency_lore_last_id ~= "" and runtime_state.currency_lore_last_id or "<none>")
        .. " market=" .. tostring(runtime_state.currency_lore_market_state)
        .. " provider=" .. tostring(runtime_state.currency_lore_market_provider ~= "" and runtime_state.currency_lore_market_provider or "<none>")
        .. " direct_message=" .. tostring(runtime_state.currency_lore_direct_message ~= "" and "yes" or "no")
        .. " theme_dir=" .. tostring(currency_lore_config.settings.themeDirectory or "<none>")
        .. " state_file=" .. tostring(currency_lore_config.settings.marketStateFile or "<none>"))
    console_log(output_device, "trigger_target=" .. tostring(config.TRIGGER_TARGET_ID)
        .. " trigger_require_for_paint=" .. tostring(config.TRIGGER_REQUIRE_FOR_PAINT)
        .. " trigger_ttl_seconds=" .. tostring(config.TRIGGER_OBSERVATION_TTL_SECONDS)
        .. " trigger_names=" .. tostring(config.TRIGGER_STATUS_NAME_FILTER)
        .. " trigger_descriptions=" .. tostring(config.TRIGGER_STATUS_DESCRIPTION_FILTER))
    console_log(output_device, "helmet_identity_enabled=" .. tostring(config.ENABLE_HELMET_IDENTITY_SCOUT)
        .. " target_filter=" .. tostring(config.HELMET_IDENTITY_TARGET_FILTER)
        .. " max_candidates=" .. tostring(config.MAX_HELMET_IDENTITY_CANDIDATES)
        .. " gated_for_paint=false")
    console_log(output_device, "drunk_status_scout mode=" .. tostring(config.DRUNK_STATUS_SCAN_MODE)
        .. " filters=" .. tostring(config.DRUNK_STATUS_TEXT_FILTER)
        .. " reports_cap=" .. tostring(config.MAX_DRUNK_STATUS_TEXT_REPORTS)
        .. " rows_cap=" .. tostring(config.MAX_DRUNK_STATUS_ROWS)
        .. " max_long_effect_text_reads=" .. tostring(config.MAX_DRUNK_LONG_EFFECT_TEXT_READS)
        .. " stop_after_observed=" .. tostring(config.DRUNK_LONG_EFFECT_STOP_AFTER_OBSERVED)
        .. " rum_long_effect_name_filter=" .. tostring(config.RUM_LONG_EFFECT_NAME_FILTER)
        .. " rum_long_effect_allow_paint=" .. tostring(config.RUM_LONG_EFFECT_ALLOW_PAINT)
        .. " rum_trigger_ttl_seconds=" .. tostring(config.RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS)
        .. " local_timed_buff_enabled=" .. tostring(config.RUM_DELUSION_TIMED_BUFF_ENABLED)
        .. " local_timed_buff_name=" .. tostring(config.RUM_DELUSION_TIMED_BUFF_NAME)
        .. " local_timed_buff_ttl_seconds=" .. tostring(local_timed_buff_ttl_seconds())
        .. " food_status_runtime_only=true")
    console_log(output_device, local_timed_buff_line())
    console_log(output_device, delayed_paint_line())
    console_log(output_device, paint_gate_line())
    console_log(output_device, "console_command=" .. tostring(config.CONSOLE_COMMAND)
        .. " hotkeys=removed dashboard_bridge=" .. tostring(runtime_state.dashboard_bridge_status))
    console_log(output_device, "effects_row_fields=" .. tostring(config.ENABLE_STATUS_ROW_FIELD_SCOUT)
        .. " effects_buff_widgets=" .. tostring(config.ENABLE_STATUS_BUFF_WIDGET_SCOUT)
        .. " effects_struct_probe=" .. tostring(config.ENABLE_STATUS_STRUCT_PROBE))
end

local function console_safe(output_device)
    local rum_freshness = rum_long_effect_freshness_state()
    local buff_state, _, buff_remaining = local_timed_buff_state()
    console_log(output_device, "startup_scan=false inventory_mutation=false save_mutation=false")
    console_log(output_device, "display_paint=" .. tostring(config.ENABLE_DISPLAY_PAINT)
        .. " icon_count_paint=" .. tostring(config.ENABLE_ICON_COUNT_PAINT)
        .. " bounded_scouts=true"
        .. " diagnostic_roots=" .. tostring(config.MAX_TOOLTIP_ROOTS)
        .. " repaint_ms=" .. tostring(config.DISPLAY_PAINT_RETRY_MS)
        .. " delayed_paint_seconds=" .. tostring(config.DELAYED_PAINT_SECONDS)
        .. " file_log=" .. tostring(config.ENABLE_FILE_LOG)
        .. " trace_tooltip_surfaces=" .. tostring(config.TRACE_TOOLTIP_SURFACES)
        .. " skip_already_painted_tooltip_roots=" .. tostring(config.SKIP_ALREADY_PAINTED_TOOLTIP_ROOTS))
    console_log(output_device, "effects_deep_probes=false row_fields=" .. tostring(config.ENABLE_STATUS_ROW_FIELD_SCOUT)
        .. " buff_widgets=" .. tostring(config.ENABLE_STATUS_BUFF_WIDGET_SCOUT)
        .. " struct_probe=" .. tostring(config.ENABLE_STATUS_STRUCT_PROBE))
    console_log(output_device, "trigger_gating=" .. tostring(bool_enabled(config.TRIGGER_REQUIRE_FOR_PAINT))
        .. " report_only=" .. tostring(not bool_enabled(config.TRIGGER_REQUIRE_FOR_PAINT))
        .. " active_target=" .. tostring(config.TRIGGER_TARGET_ID)
        .. " observed=" .. tostring(runtime_state.trigger_observed)
        .. " " .. trigger_freshness_line())
    console_log(output_device, "helmet_identity_scout=" .. tostring(bool_enabled(config.ENABLE_HELMET_IDENTITY_SCOUT) and "enabled" or "disabled-after-crash")
        .. " observed=" .. tostring(runtime_state.helmet_identity_observed)
        .. " gated_for_paint=false")
    console_log(output_device, "drunk_status_scout=manual-only observed=" .. tostring(runtime_state.drunk_status_observed)
        .. " rum_long_effect_observed=" .. tostring(runtime_state.rum_long_effect_observed)
        .. " mode=" .. tostring(config.DRUNK_STATUS_SCAN_MODE)
        .. " " .. rum_long_effect_freshness_line()
        .. " " .. local_timed_buff_line()
        .. " food_status_runtime_only=true")
    console_event("safe", {
        startup_scan = "false",
        inventory_mutation = "false",
        save_mutation = "false",
        display_paint = config.ENABLE_DISPLAY_PAINT,
        icon_count_paint = config.ENABLE_ICON_COUNT_PAINT,
        trigger_gating = tostring(bool_enabled(config.TRIGGER_REQUIRE_FOR_PAINT)),
        trigger_observed = runtime_state.trigger_observed and "true" or "false",
        trigger_freshness = trigger_freshness_state(),
        helmet_identity_observed = runtime_state.helmet_identity_observed and "true" or "false",
        drunk_status_observed = runtime_state.drunk_status_observed and "true" or "false",
        rum_long_effect_observed = runtime_state.rum_long_effect_observed and "true" or "false",
        rum_long_effect_freshness = rum_freshness,
        local_timed_buff_state = buff_state,
        local_timed_buff_remaining_seconds = tostring(buff_remaining ~= nil and buff_remaining or ""),
        effects_row_fields = config.ENABLE_STATUS_ROW_FIELD_SCOUT,
        effects_buff_widgets = config.ENABLE_STATUS_BUFF_WIDGET_SCOUT,
        effects_struct_probe = config.ENABLE_STATUS_STRUCT_PROBE,
    })
end

local function console_route(output_device)
    local lines = {
        "Recommended PTD evidence route:",
        "1. ptd ping",
        "2. ptd cockpit",
        "3. Optional CPU/memory capture from repo root: powershell -ExecutionPolicy Bypass -File .\\scripts\\Start-PTDPerfCapture.ps1 -Label ptd_v075_surface_guard -DurationSeconds 300",
        "4. ptd session ptd_v075_surface reset",
        "5. Blocked/no-buff proof: hover Piastre and run ptd piastre; expected blocked gate and zero paints.",
        "6. Surface guard proof: hover the ordinary Rum Bottle inventory item tooltip and run ptd drunk; expected rum_long_effect=not-found, inventory_item_tooltip_allowed=false, local_timed_buff missing/expired, and paint still blocked.",
        "7. Drink/use Rum Bottle, open Inventory status buffs or Character Status effects, hover the active Rum Bottle effect tooltip, then run ptd drunk. The combat HUD icon and ordinary item tooltip are context only.",
        "8. Use ptd buff and ptd triggers to confirm local_timed_buff state=active, ttl_seconds=120, and remaining_seconds near 120.",
        "9. First test toolbelt Piastre: run ptd cue piastre 5, close the console, hover toolbelt Piastre, and keep Windrose focused until the delayed cue fires.",
        "10. Expected markers: target-tooltip-root root_id/surface_hint, target-tooltip-root-skip reason=already-painted when stale roots remain, delayed-paint armed, delayed-paint firing, TimedBuff false_treasure_directions message, display_paints=1..2, display-repaint at 0/150/300/600ms, max_roots=2, ui scout stopped_early=true, and disarm reason=painted.",
        "11. Then test inventory Piastre with the same cue path while hovering a Piastre stack in the open inventory surface.",
        "12. If you prefer shorthand, use ptd piastre 5 for the same delayed Piastre cue.",
        "13. If visible, take a screenshot while the painted tooltip is open. Raw screenshots stay local-only; record only screenshot label, surface, and visible result in notes.",
        "14. Mark the screenshot result after each hover test: ptd mark screenshot_toolbelt_visible, ptd mark screenshot_inventory_visible, or ptd mark screenshot_visible_missed.",
        "15. Record feel immediately: tooltip delay, input freeze, stutter, no noticeable change, and whether the delayed cue made the message visible.",
        "16. ptd cockpit",
        "17. ptd handoff, then Workbench Logs > Copy + Prepare Analysis",
        "Pass target: v0.75 should preserve visible toolbelt paint and either visibly paint inventory Piastre or explain the miss with stale-root skip/no-fresh-tooltip-root evidence.",
        "Already proven route: fresh Conquistador status trigger, hover Piastre, ptd piastre, one successful tooltip paint, then disarm reason=painted",
        "Reference only: ptd goals/status/config/safe/buff/currency/research/mark/stop",
        "Lab only: ptd paint, ptd hunt, ptd equipment, ptd panel, ptd classes",
        "If inventory/equipment stayed open a long time, mark before_inventory_hold and after_inventory_exit, then record any rapid day/night/weather catch-up as environment evidence",
    }
    for _, line in ipairs(lines) do
        console_log(output_device, line)
        log_info("console-route " .. line)
    end
    console_event("route", { result = "printed" })
end

local function console_handoff(output_device)
    console_log(output_device, "Workbench handoff markers emitted. Use Logs > Copy + Prepare Analysis.")
    print_status_to_log()
    for _, line in ipairs(cockpit_lines()) do
        log_info("console-cockpit " .. line)
    end
    for _, line in ipairs(console_goal_lines()) do
        log_info("console-goals " .. line)
    end
    for _, line in ipairs(research_lines()) do
        log_info("console-research " .. line)
    end
    for _, line in ipairs(currency_lines()) do
        log_info("console-currency " .. line)
    end
    for _, line in ipairs(trigger_lines()) do
        log_info("console-triggers " .. line)
    end
    log_info("console-helmet " .. helmet_identity_line())
    log_info("console-drunk " .. drunk_status_line())
    log_info("console-rum-long-effect " .. rum_long_effect_line())
    log_info("console-local-timed-buff " .. local_timed_buff_line())
    log_info("console-delayed-paint " .. delayed_paint_line())
    log_info("console-handoff session=" .. console_token(runtime_state.session_label)
        .. " last_command_id=" .. console_token(runtime_state.last_command_id)
        .. " last_action=" .. console_token(runtime_state.last_action)
        .. " last_result=" .. console_token(runtime_state.last_result)
        .. " paint_gate=" .. console_token(runtime_state.last_paint_gate)
        .. " last_mark=" .. console_token(runtime_state.last_mark))
    log_info("console-handoff focus=ptd_console route status buff equipment panel effects drunk triggers paint errors crashes")
    console_event("handoff", { result = "ready" })
end

local function run_console_action(output_device, label, fn)
    console_log(output_device, "running " .. label .. "...")
    console_event("action-begin", { action = label })
    local ok, err = pcall(fn)
    if ok then
        console_log(output_device, "done " .. label .. ": " .. tostring(runtime_state.last_result))
        console_event("action-end", { action = label, result = runtime_state.last_result })
        console_status(output_device)
    else
        runtime_state.last_action = label
        runtime_state.last_result = "failed"
        runtime_state.last_error = tostring(err)
        console_log(output_device, "failed " .. label .. ": " .. tostring(err))
        console_event("action-failed", { action = label, error = err })
        log_info("console-action failed label=" .. tostring(label) .. " error=" .. tostring(err))
    end
end

local function handle_console_command(full_command, params, output_device)
    runtime_state.last_command_id = next_console_command_id()
    local command = console_param(params, 1):lower()
    local arg_start = 2
    if command == tostring(config.CONSOLE_COMMAND or "ptd"):lower() then
        command = console_param(params, 2):lower()
        arg_start = 3
    end
    runtime_state.last_command = command ~= "" and command or "help"
    console_event("command-begin", { command = runtime_state.last_command })
    if command == "" or command == "help" or command == "?" then
        console_help(output_device)
        console_event("command-end", { command = "help", result = "printed" })
    elseif command == "ping" then
        console_log(output_device, "pong " .. MOD_NAME .. " " .. MOD_VERSION .. " session=" .. tostring(runtime_state.session_label))
        console_event("command-end", { command = "ping", result = "pong" })
    elseif command == "cockpit" or command == "now" or command == "awesome" or command == "next" then
        console_cockpit(output_device)
    elseif command == "goals" or command == "goal" or command == "todo" then
        console_goals(output_device)
    elseif command == "research" or command == "targets" or command == "evidence" then
        console_research(output_device)
    elseif command == "currency" or command == "currencies" or command == "coins" or command == "wallet" then
        console_currency(output_device)
    elseif command == "trigger" or command == "triggers" then
        local trigger_action = console_param(params, arg_start):lower()
        if trigger_action == "reset" or trigger_action == "clear" or trigger_action == "fresh" then
            console_trigger_reset(output_device, "console-trigger-reset")
        else
            console_triggers(output_device)
        end
    elseif command == "helm" or command == "helmet" or command == "head" then
        run_console_action(output_device, "helmet-identity", scan_helmet_identity)
    elseif command == "drunk" or command == "alcohol" or command == "drink" or command == "booze" then
        run_console_action(output_device, "drunk-status", scan_drunk_status_ui)
    elseif command == "buff" or command == "timer" or command == "timed" then
        console_buff(output_device)
    elseif command == "route" or command == "plan" then
        console_route(output_device)
    elseif command == "session" then
        local label, reset_requested = console_session_params(params, arg_start)
        runtime_state.session_label = label ~= "" and label or tostring(config.CONSOLE_DEFAULT_SESSION or "default")
        console_log(output_device, "session=" .. tostring(runtime_state.session_label))
        if reset_requested then
            clear_delayed_paint("session-reset")
            reset_trigger_observation("session-reset")
            console_log(output_device, "volatile Conquistador trigger, Rum evidence, and PTD local timed buff reset for session=" .. tostring(runtime_state.session_label))
        else
            console_log(output_device, "trigger evidence and local timed buff unchanged; use ptd reset or ptd session <name> reset for a clean gate")
        end
        console_event("session", {
            label = runtime_state.session_label,
            trigger_reset = reset_requested and "true" or "false",
            local_timed_buff_reset = reset_requested and "true" or "false",
        })
    elseif command == "mark" then
        local label = console_join_params(params, arg_start)
        runtime_state.last_mark = label ~= "" and label or "mark"
        console_log(output_device, "marked " .. tostring(runtime_state.last_mark))
        log_info("console-mark session=" .. console_token(runtime_state.session_label)
            .. " label=" .. console_token(runtime_state.last_mark)
            .. " command_id=" .. console_token(runtime_state.last_command_id))
        console_event("mark", { label = runtime_state.last_mark })
    elseif command == "handoff" then
        console_handoff(output_device)
    elseif command == "status" then
        console_status(output_device)
    elseif command == "config" then
        console_config(output_device)
        console_event("config", { result = "printed" })
    elseif command == "safe" or command == "safety" then
        console_safe(output_device)
    elseif command == "reset" or command == "clear" then
        console_trigger_reset(output_device, "console-reset")
    elseif command == "cue" or command == "delay" or command == "delayed" then
        local target_arg = console_param(params, arg_start)
        local delay_arg = console_param(params, arg_start + 1)
        local target = normalized_treasure_target(target_arg)
        if target == "any" and tonumber(target_arg) then
            delay_arg = target_arg
        end
        console_delayed_treasure_hunt(output_device, target, delay_arg)
    elseif command == "hunt" or command == "arm" or command == "watch" or command == "treasure" then
        console_treasure_hunt(output_device, console_param(params, arg_start))
    elseif command == "piastre" or command == "piastres" then
        local cue_arg = console_param(params, arg_start):lower()
        if cue_arg == "delay" or cue_arg == "delayed" or cue_arg == "cue" or cue_arg == "in" then
            console_delayed_treasure_hunt(output_device, "piastre", console_param(params, arg_start + 1))
        elseif tonumber(cue_arg) then
            console_delayed_treasure_hunt(output_device, "piastre", cue_arg)
        else
            console_treasure_hunt(output_device, "piastre")
        end
    elseif command == "guinea" or command == "guineas" then
        local cue_arg = console_param(params, arg_start):lower()
        if cue_arg == "delay" or cue_arg == "delayed" or cue_arg == "cue" or cue_arg == "in" then
            console_delayed_treasure_hunt(output_device, "guinea", console_param(params, arg_start + 1))
        elseif tonumber(cue_arg) then
            console_delayed_treasure_hunt(output_device, "guinea", cue_arg)
        else
            console_treasure_hunt(output_device, "guinea")
        end
    elseif command == "stop" or command == "disarm" or command == "cease" then
        console_treasure_stop(output_device)
    elseif command == "paint" or command == "f4" then
        run_console_action(output_device, "tooltip-paint", scan_ui_candidates)
    elseif command == "equipment" or command == "f5" then
        run_console_action(output_device, "focused-equipment", scan_status_effects)
    elseif command == "panel" or command == "f6" then
        run_console_action(output_device, "equipment-panel", scan_equipment_ui_objects)
    elseif command == "effects" or command == "f7" then
        run_console_action(output_device, "status-effects", scan_status_effect_ui)
    elseif command == "classes" or command == "f8" then
        run_console_action(output_device, "class-hunt", scan_status_classes)
    else
        console_log(output_device, "unknown ptd command: " .. tostring(command))
        console_event("unknown", { command = command })
        console_help(output_device)
    end
    return true
end

local dashboard_bridge_busy = false

local dashboard_allowed_commands = {
    help = true,
    ping = true,
    cockpit = true,
    now = true,
    awesome = true,
    next = true,
    goals = true,
    goal = true,
    todo = true,
    research = true,
    targets = true,
    evidence = true,
    currency = true,
    currencies = true,
    coins = true,
    wallet = true,
    trigger = true,
    triggers = true,
    reset = true,
    clear = true,
    helm = true,
    helmet = true,
    head = true,
    drunk = true,
    alcohol = true,
    drink = true,
    booze = true,
    buff = true,
    timer = true,
    timed = true,
    cue = true,
    delay = true,
    delayed = true,
    hunt = true,
    piastre = true,
    piastres = true,
    guinea = true,
    guineas = true,
    arm = true,
    watch = true,
    treasure = true,
    stop = true,
    disarm = true,
    cease = true,
    paint = true,
    f4 = true,
    equipment = true,
    f5 = true,
    panel = true,
    f6 = true,
    effects = true,
    f7 = true,
    classes = true,
    f8 = true,
    route = true,
    plan = true,
    session = true,
    mark = true,
    handoff = true,
    status = true,
    config = true,
    safe = true,
    safety = true,
}

local dashboard_commands_with_args = {
    session = true,
    mark = true,
    cue = true,
    delay = true,
    delayed = true,
    hunt = true,
    piastre = true,
    piastres = true,
    guinea = true,
    guineas = true,
    trigger = true,
    triggers = true,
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
        if trimmed:match("^PTD%-DASHBOARD%-COMMAND%s+v1$") then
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
    runtime_state.dashboard_ack_file = ack_path
    local f = io.open(ack_path, "w")
    if not f then
        log_info("dashboard-bridge ack-failed id=" .. console_token(command_id) .. " status=" .. console_token(status))
        return false
    end
    f:write("PTD-DASHBOARD-ACK v1\n")
    f:write("id=" .. dashboard_field(command_id, 120) .. "\n")
    f:write("processed_at=" .. os.date("%Y-%m-%d %H:%M:%S") .. "\n")
    f:write("status=" .. dashboard_field(status, 80) .. "\n")
    f:write("command=" .. dashboard_field(command, 120) .. "\n")
    f:write("message=" .. dashboard_field(message, 240) .. "\n")
    f:write("last_command_id=" .. dashboard_field(runtime_state.last_command_id, 120) .. "\n")
    f:write("last_result=" .. dashboard_field(runtime_state.last_result, 240) .. "\n")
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
    local cmd = tostring(command or ""):lower()
    cmd = trim(cmd)
    if cmd == tostring(config.CONSOLE_COMMAND or "ptd"):lower() then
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
    local command_path = runtime_state.dashboard_command_file
    if command_path == "" then
        command_path, runtime_state.dashboard_ack_file = dashboard_bridge_paths()
        runtime_state.dashboard_command_file = command_path
    end
    runtime_state.last_dashboard_poll_time = os.date("%H:%M:%S")

    local envelope = read_dashboard_envelope(command_path)
    if not envelope then return end

    local command_id = dashboard_field(envelope.id, 120)
    if command_id == "" then command_id = "missing-id" end
    if command_id == runtime_state.last_dashboard_command_id then return end

    local command = dashboard_field(envelope.command, 80):lower()
    local args = dashboard_field(envelope.args, 120)
    local display_command = trim("ptd " .. command .. (args ~= "" and (" " .. args) or ""))

    if envelope.invalid then
        runtime_state.last_dashboard_command_id = command_id
        runtime_state.last_dashboard_command = display_command ~= "ptd" and display_command or "<invalid>"
        runtime_state.last_dashboard_result = "rejected:" .. tostring(envelope.invalid)
        log_info("dashboard-bridge command-rejected id=" .. console_token(command_id)
            .. " reason=" .. console_token(envelope.invalid))
        write_dashboard_ack(command_id, "rejected", runtime_state.last_dashboard_command, envelope.invalid, {})
        pcall(function() os.remove(command_path) end)
        return
    end

    local allowed, validation = validate_dashboard_command(command, args)
    if not allowed then
        runtime_state.last_dashboard_command_id = command_id
        runtime_state.last_dashboard_command = display_command
        runtime_state.last_dashboard_result = "rejected:" .. tostring(validation)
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

    runtime_state.last_dashboard_command_id = command_id
    runtime_state.last_dashboard_command = display_command
    runtime_state.last_dashboard_result = "running"
    log_info("dashboard-bridge command-received id=" .. console_token(command_id)
        .. " command=" .. console_token(display_command))

    local output_device = dashboard_output_device()
    local ok, err = pcall(function()
        handle_console_command("dashboard:" .. tostring(command_id), params, output_device)
    end)
    if ok then
        runtime_state.last_dashboard_result = "ok:" .. tostring(runtime_state.last_result)
        log_info("dashboard-bridge command-ack id=" .. console_token(command_id)
            .. " status=ok command=" .. console_token(display_command)
            .. " result=" .. console_token(runtime_state.last_result))
        write_dashboard_ack(command_id, "ok", display_command, runtime_state.last_result, output_device.lines)
    else
        runtime_state.last_dashboard_result = "failed:" .. tostring(err)
        log_info("dashboard-bridge command-ack id=" .. console_token(command_id)
            .. " status=failed command=" .. console_token(display_command)
            .. " error=" .. console_token(err))
        write_dashboard_ack(command_id, "failed", display_command, tostring(err), output_device.lines)
    end
    pcall(function() os.remove(command_path) end)
end

local function schedule_dashboard_bridge_poll(delay_ms)
    if not bool_enabled(config.ENABLE_DASHBOARD_COMMAND_BRIDGE) then
        runtime_state.dashboard_bridge_status = "disabled"
        return
    end
    if type(ExecuteWithDelay) ~= "function" then
        runtime_state.dashboard_bridge_status = "unavailable-no-delay"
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
                runtime_state.last_dashboard_result = "poll-failed:" .. tostring(poll_err)
                log_info("dashboard-bridge poll-failed error=" .. tostring(poll_err))
            end
            dashboard_bridge_busy = false
            schedule_dashboard_bridge_poll(config.DASHBOARD_COMMAND_POLL_MS)
        end)
    end)
    if not ok then
        runtime_state.dashboard_bridge_status = "failed"
        log_info("dashboard-bridge schedule-failed error=" .. tostring(err))
    end
end

local function start_dashboard_bridge()
    if not bool_enabled(config.ENABLE_DASHBOARD_COMMAND_BRIDGE) then
        runtime_state.dashboard_bridge_status = "disabled"
        return
    end
    runtime_state.dashboard_command_file, runtime_state.dashboard_ack_file = dashboard_bridge_paths()
    runtime_state.dashboard_bridge_status = "watching"
    log_info("dashboard-bridge watching command_file=" .. runtime_state.dashboard_command_file
        .. " ack_file=" .. runtime_state.dashboard_ack_file
        .. " poll_ms=" .. tostring(config.DASHBOARD_COMMAND_POLL_MS)
        .. " allowed=help,ping,cockpit,goals,research,currency,triggers,reset,helm,helmet,drunk,alcohol,drink,buff,timer,hunt,piastre,guinea,stop,paint,equipment,panel,effects,classes,route,session,mark,handoff,status,config,safe")
    schedule_dashboard_bridge_poll(config.DASHBOARD_COMMAND_POLL_MS)
end

local function register_console_interface()
    if not bool_enabled(config.ENABLE_CONSOLE_INTERFACE) then
        runtime_state.console_status = "disabled"
        return
    end
    if type(RegisterConsoleCommandHandler) ~= "function" then
        runtime_state.console_status = "unavailable"
        log_info("console-interface unavailable reason=RegisterConsoleCommandHandler-missing")
        return
    end
    local command_name = config.CONSOLE_COMMAND ~= "" and config.CONSOLE_COMMAND or "ptd"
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
open_log_file()
load_currency_lore_config()
register_console_interface()
start_dashboard_bridge()

log_info("runtime-hotkeys disabled reason=testing-console-only use_console_command=" .. tostring(config.CONSOLE_COMMAND))

log_info("loaded " .. MOD_VERSION
    .. " hotkeys=removed"
    .. " console_command=" .. tostring(config.CONSOLE_COMMAND)
    .. " dashboard_bridge=" .. tostring(runtime_state.dashboard_bridge_status)
    .. " dashboard_poll_ms=" .. tostring(config.DASHBOARD_COMMAND_POLL_MS)
    .. " treasure_hunt_ticks=" .. tostring(config.TREASURE_HUNT_TICKS)
    .. " treasure_hunt_interval_ms=" .. tostring(config.TREASURE_HUNT_INTERVAL_MS)
    .. " delayed_hover_cue=true"
    .. " delayed_paint_seconds=" .. tostring(config.DELAYED_PAINT_SECONDS)
    .. " visible_paint_tuning=true"
    .. " stale_root_surface_guard=true"
    .. " narrowed_from_v073=true")
log_info("loaded-safety startup_scan=false inventory_mutation=false focused_equipment=true"
    .. " head_trigger_candidate=true"
    .. " helmet_identity_scout=" .. tostring(config.ENABLE_HELMET_IDENTITY_SCOUT)
    .. " helmet_identity_disabled_after_crash=" .. tostring(not bool_enabled(config.ENABLE_HELMET_IDENTITY_SCOUT))
    .. " helmet_identity_gated_for_paint=false"
    .. " trigger_target=" .. tostring(config.TRIGGER_TARGET_ID)
    .. " trigger_require_for_paint=" .. tostring(config.TRIGGER_REQUIRE_FOR_PAINT)
    .. " trigger_observation_ttl_seconds=" .. tostring(config.TRIGGER_OBSERVATION_TTL_SECONDS)
    .. " drunk_status_scout=manual-only"
    .. " rum_long_effect_scout=true"
    .. " local_timed_buff_enabled=" .. tostring(config.RUM_DELUSION_TIMED_BUFF_ENABLED)
    .. " local_timed_buff_name=" .. trigger_log_token(config.RUM_DELUSION_TIMED_BUFF_NAME)
    .. " drunk_status_scan_mode=" .. tostring(config.DRUNK_STATUS_SCAN_MODE)
    .. " max_drunk_long_effect_text_reads=" .. tostring(config.MAX_DRUNK_LONG_EFFECT_TEXT_READS)
    .. " drunk_stop_after_observed=" .. tostring(config.DRUNK_LONG_EFFECT_STOP_AFTER_OBSERVED)
    .. " rum_long_effect_allow_paint=" .. tostring(config.RUM_LONG_EFFECT_ALLOW_PAINT)
    .. " rum_long_effect_trigger_ttl_seconds=" .. tostring(config.RUM_LONG_EFFECT_TRIGGER_TTL_SECONDS)
    .. " local_timed_buff_ttl_seconds=" .. tostring(local_timed_buff_ttl_seconds())
    .. " food_status_runtime_only=true"
    .. " drunk_status_gated_for_paint=local_timed_buff_only"
    .. " trigger_registry=true")
log_info("loaded-ui equipment_panel_widget_tree=true status_effect_ui=true"
    .. " status_row_field_scout=" .. tostring(config.ENABLE_STATUS_ROW_FIELD_SCOUT)
    .. " status_buff_widget_scout=" .. tostring(config.ENABLE_STATUS_BUFF_WIDGET_SCOUT)
    .. " struct_field_probe=" .. tostring(config.ENABLE_STATUS_STRUCT_PROBE)
    .. " console_interface=true display_paint=" .. tostring(config.ENABLE_DISPLAY_PAINT)
    .. " stop_ui_scan_after_target_roots=" .. tostring(config.STOP_UI_SCAN_AFTER_TARGET_ROOTS)
    .. " max_tooltip_roots=" .. tostring(config.MAX_TOOLTIP_ROOTS)
    .. " max_display_paints=" .. tostring(config.MAX_DISPLAY_PAINTS)
    .. " display_paint_retry_ms=" .. tostring(config.DISPLAY_PAINT_RETRY_MS)
    .. " trace_tooltip_surfaces=" .. tostring(config.TRACE_TOOLTIP_SURFACES)
    .. " skip_already_painted_tooltip_roots=" .. tostring(config.SKIP_ALREADY_PAINTED_TOOLTIP_ROOTS)
    .. " visibility_repaint_tuning=true"
    .. " delayed_hover_cue=true"
    .. " visible_paint_tuning=true"
    .. " stale_root_surface_guard=true"
    .. " narrowed_from_v073=true"
    .. " delayed_paint_seconds=" .. tostring(config.DELAYED_PAINT_SECONDS)
    .. " icon_count_paint=" .. tostring(config.ENABLE_ICON_COUNT_PAINT)
    .. " CurrencyLoreTooltipFramework=true currency_lore=" .. tostring(runtime_state.currency_lore_status)
    .. " currency_lore_themes=" .. tostring(runtime_state.currency_lore_loaded_themes)
    .. " activeThemeIds=" .. tostring(runtime_state.currency_lore_active_themes ~= "" and runtime_state.currency_lore_active_themes or "<none>")
    .. " drowned_market_integration=" .. tostring(currency_lore_config.settings.enableDrownedMerchantIntegration)
    .. " file_log=" .. tostring(config.ENABLE_FILE_LOG))
