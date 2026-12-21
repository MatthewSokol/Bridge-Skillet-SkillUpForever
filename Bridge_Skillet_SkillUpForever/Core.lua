-- Integration: Skillet + SkillUp Forever. Core: chat logging, the settings window and /sksf.
-- The bridge only reads the other two addons' data and calls or wraps their own functions; it
-- never edits their saved data, and never crafts.
local ADDON_NAME, ns = ...
_G.BridgeSkilletSUF = ns -- for /dump; not an API

function ns.Print(msg) print("|cff33ff99Skillet + SkillUp|r: " .. msg) end

-- Chat logging: off, basic or verbose (/sksf log, the settings dropdown). Routine lines only:
-- warnings and replies to commands always print. Default off on every build; only an explicit
-- choice is saved.
local LOG_LEVEL = { off = 0, basic = 1, verbose = 2 }
local GetMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
function ns.Version() return (GetMeta and GetMeta(ADDON_NAME, "Version")) or "" end
function ns.IsDevBuild()
    local v = (GetMeta and GetMeta(ADDON_NAME, "Version")) or ""
    return v == "" or v:find("@project%-version@") ~= nil or v:find("%-g%x+") ~= nil
        or v:find("^candidate/") ~= nil
end
function ns.ChatLevel()
    local v = BridgeSkilletSUFDB and BridgeSkilletSUFDB.chatLog
    return LOG_LEVEL[v] and v or "off"
end
function ns.SetChatLevel(level)
    if not LOG_LEVEL[level] then return false end
    BridgeSkilletSUFDB.chatLog = level
    return true
end
function ns.Log(level, msg)
    if LOG_LEVEL[ns.ChatLevel()] >= LOG_LEVEL[level] then ns.Print(msg) end
end

-- Each feature file adds a status line and, when a hook can't be placed, a problem.
ns.features, ns.problems = {}, {}
function ns.Problem(msg)
    ns.problems[#ns.problems + 1] = msg
    ns.Print("|cffff5555" .. msg .. "|r")
end
-- SkillUp runs its files from its own PLAYER_LOGIN or later (ForeverCoreRun.lua), after this addon
-- loads, so its API is waited for: once a second, for up to a minute. `fn` gets the API, or nil.
function ns.WhenSkillUp(fn, tries)
    local api = SkillUpForever and SkillUpForever.API
    if api then return fn(api) end
    tries = tries or 0
    if tries >= 60 then return fn(nil) end
    C_Timer.After(1, function() ns.WhenSkillUp(fn, tries + 1) end)
end

-- Where the tabs read SkillUp's data: its public API, or the tour's made-up copy while the demo runs
-- (Demo.lua), so the real tabs draw either one.
function ns.Source()
    if ns.demo then return ns.demo.api end
    return SkillUpForever and SkillUpForever.API
end

-- An item's name. When the client hasn't cached it yet, its data is requested (the tabs redraw on
-- GET_ITEM_INFO_RECEIVED) and `fallback` shows meanwhile, so a row never reads "item 765" when the
-- caller knows the name (the demo always does).
function ns.ItemName(itemID, fallback)
    local name = C_Item.GetItemNameByID(itemID)
    if name then return name end
    if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(itemID) end
    return fallback or ("item " .. itemID)
end

-- Coins as text with icons. Forever has the formatter in C_CurrencyInfo only (as SkillUp uses it).
function ns.Money(copper)
    local fmt = (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString) or GetCoinTextureString
    return copper and fmt and fmt(math.floor(copper + 0.5)) or ""
end

-- An item's tooltip. In the demo it's drawn from the name alone, so no other addon adds real prices or
-- counts to made-up rows (demo.md, section 4).
function ns.ItemTooltip(tip, itemID)
    if not ns.demo then return tip:SetItemByID(itemID) end
    tip:SetText(ns.ItemName(itemID))
    tip:AddLine("Made-up tour data", 0.6, 0.6, 0.6)
end

-- The profession the client has open (SkillUp's skill line ids), or nil. The demo's, while it runs.
function ns.OpenSkillLine()
    if ns.demo then return ns.demo.skillLine end
    local info = C_TradeSkillUI.GetBaseProfessionInfo and C_TradeSkillUI.GetBaseProfessionInfo()
    return info and info.professionID
end

function ns.SkilletOpen()
    local f = Skillet and Skillet.tradeSkillFrame
    return f ~= nil and f:IsShown()
end

function ns.StatusLines()
    local lines = {
        "Skillet: " .. ((Skillet and Skillet.SetSelectedSkill) and "|cff33ff99ready|r" or "|cffff5555missing|r"),
        "SkillUp Forever: " .. ((SkillUpForever and SkillUpForever.API) and "|cff33ff99ready|r" or "|cffff5555missing|r"),
    }
    for _, f in ipairs(ns.features) do lines[#lines + 1] = f() end
    for _, p in ipairs(ns.problems) do lines[#lines + 1] = "|cffff5555" .. p .. "|r" end
    return lines
end

local function Dropdown(parent, name, y, values, get, set)
    if not UIDropDownMenu_Initialize then return nil end
    local dd = CreateFrame("Frame", name, parent, "UIDropDownMenuTemplate")
    dd:SetPoint("TOPLEFT", 0, y)
    UIDropDownMenu_SetWidth(dd, 160)
    local function Text(v) return v:sub(1, 1):upper() .. v:sub(2) end
    UIDropDownMenu_Initialize(dd, function()
        for _, v in ipairs(values()) do
            local info = UIDropDownMenu_CreateInfo()
            info.text, info.value, info.checked = Text(v), v, get() == v
            info.func = function() set(v); UIDropDownMenu_SetText(dd, Text(get())) end
            UIDropDownMenu_AddButton(info)
        end
    end)
    UIDropDownMenu_SetText(dd, Text(get()))
    return dd
end

-- Feature files add their own settings rows below the logging dropdown.
ns.settingRows = {}
-- The settings page: Esc > Options > AddOns > "Integration: Skillet + SkillUp Forever". It's named after the
-- TOC title, so the Integrations hub (when installed) can show it on this bridge's tab. Registered at
-- PLAYER_LOGIN, after every addon's files have run, so the hub's hooks see it.
local TITLE = "Integration: Skillet + SkillUp Forever"
local panel, category
local function BuildPanel()
    local f = CreateFrame("Frame")
    f.name = TITLE
    local title = f:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText(TITLE)
    local label = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    label:SetPoint("TOPLEFT", 16, -50)
    label:SetText("Chat logging")
    Dropdown(f, "BridgeSkilletSUFLogDropDown", -66, function()
        local list = { "off", "basic" }
        if ns.IsDevBuild() or ns.ChatLevel() == "verbose" then list[3] = "verbose" end
        return list
    end, ns.ChatLevel, ns.SetChatLevel)
    local y = -104
    for _, build in ipairs(ns.settingRows) do y = build(f, y) end
    local status = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    status:SetPoint("TOPLEFT", 16, y - 8)
    status:SetWidth(560)
    status:SetJustifyH("LEFT")
    status:SetSpacing(3)
    f:SetScript("OnShow", function() status:SetText(table.concat(ns.StatusLines(), "\n")) end)
    if Settings and Settings.RegisterCanvasLayoutCategory then
        category = Settings.RegisterCanvasLayoutCategory(f, TITLE)
        Settings.RegisterAddOnCategory(category)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(f)
    end
    return f
end
-- /sksf settings: this bridge's tab in Integrations when that's loaded, else the Options page.
function ns.OpenOptions()
    if Integrations and Integrations.Open then return Integrations.Open(ADDON_NAME) end
    if category and Settings and Settings.OpenToCategory then
        Settings.OpenToCategory(category.GetID and category:GetID() or category.ID)
    elseif panel and InterfaceOptionsFrame_OpenToCategory then
        InterfaceOptionsFrame_OpenToCategory(panel)
    end
end

ns.commands = {}
local HELP = {
    "/sksf - open the settings (also: /sksf settings, /sksf options)",
    "/sksf status - what the bridge can see",
    "/sksf log off||basic||verbose - chat logging",
}
function ns.AddCommand(word, help, fn)
    ns.commands[word] = fn
    HELP[#HELP + 1] = help
end
SLASH_BRIDGESKILLETSUF1 = "/sksf"
SLASH_BRIDGESKILLETSUF2 = "/skillbridge"
SlashCmdList.BRIDGESKILLETSUF = function(msg)
    local cmd, arg = (msg or ""):lower():match("^%s*(%S*)%s*(%S*)")
    if cmd == "" or cmd == "settings" or cmd == "options" then
        ns.OpenOptions()
    elseif cmd == "status" then
        for _, l in ipairs(ns.StatusLines()) do ns.Print(l) end
    elseif cmd == "log" then
        if ns.SetChatLevel(arg) then ns.Print("Chat logging: " .. arg)
        else ns.Print("Chat logging is " .. ns.ChatLevel() .. ". Choose off, basic or verbose.") end
    elseif ns.commands[cmd] then
        ns.commands[cmd](arg)
    elseif cmd == "help" then
        for _, l in ipairs(HELP) do ns.Print(l) end
    else
        ns.Print("Unknown command: /sksf help lists them")
    end
end

-- Feature files register installers; they run once both saved data and the other addons are in.
ns.installers = {}
local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:RegisterEvent("PLAYER_LOGIN")
ev:SetScript("OnEvent", function(_, event, name)
    if event == "PLAYER_LOGIN" then
        panel = panel or BuildPanel()
        return
    end
    if name ~= ADDON_NAME then return end
    ns.freshInstall = BridgeSkilletSUFDB == nil -- no saved data at all: the Welcome popup (WhatsNew.lua)
    BridgeSkilletSUFDB = BridgeSkilletSUFDB or {}
    ev:UnregisterEvent("ADDON_LOADED")
    for _, install in ipairs(ns.installers) do install() end
end)
