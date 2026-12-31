-- Bottom tabs on Skillet's window: "Recipes" is Skillet itself; every other tab is a bridge page drawn
-- in SkillUp Forever's own style over Skillet's recipe list and detail area, from SkillUp's public API.
-- Pages register with ns.Tabs.Register({ id, title, create = fn(host) -> frame,
-- refresh = fn(frame, skillLineID) }).
local _, ns = ...

ns.Tabs = {}
local pages, buttons = {}, {}
local host, current = nil, "recipes"

function ns.Tabs.Register(spec) pages[#pages + 1] = spec end

local function Refresh()
    if not (host and host:IsShown() and ns.SkilletOpen()) then return end
    local started = ns.LagRedrawStart and ns.LagRedrawStart()
    for _, p in ipairs(pages) do
        if p.id == current and p.frame then p.refresh(p.frame, ns.OpenSkillLine()) end
    end
    if ns.LagRedrawDone then ns.LagRedrawDone(started) end
end
ns.Tabs.Refresh = Refresh
function ns.Tabs.Showing() return host ~= nil and host:IsShown() and ns.SkilletOpen() end
function ns.Tabs.Current() return current end

function ns.Tabs.Select(id)
    current = id
    for tid, b in pairs(buttons) do
        if tid == id then PanelTemplates_SelectTab(b) else PanelTemplates_DeselectTab(b) end
    end
    if not host then return end
    host:SetShown(id ~= "recipes")
    for _, p in ipairs(pages) do
        if p.id == id and not p.frame then p.frame = p.create(host) end
        if p.frame then p.frame:SetShown(p.id == id) end
    end
    Refresh()
    ns.Log("verbose", "Skillet tab: " .. id)
end

local function Tab(id, title, previous)
    local b = CreateFrame("Button", "BridgeSkilletSUFTab" .. id, SkilletFrame, "PanelTabButtonTemplate")
    b:SetText(title)
    PanelTemplates_TabResize(b, 0)
    if previous then b:SetPoint("LEFT", previous, "RIGHT", 3, 0)
    else b:SetPoint("TOPLEFT", SkilletFrame, "BOTTOMLEFT", 11, 2) end
    b:SetScript("OnClick", function() ns.Tabs.Select(id) end)
    buttons[id] = b
    return b
end

-- Built at Skillet's first show, once its list and detail frames are laid out. The host is bare: each
-- page lays its own SkillUp-style panes over Skillet's recipe list and detail area (ns.Tabs.Left and
-- Right), and Skillet's craft buttons and queue below stay in reach.
local function Build()
    host = CreateFrame("Frame", "BridgeSkilletSUFHost", SkilletFrame)
    host:SetAllPoints(SkilletFrame)
    host:SetFrameLevel(SkilletFrame:GetFrameLevel() + 30)
    host:Hide()
    local previous = Tab("recipes", "Recipes")
    for _, p in ipairs(pages) do previous = Tab(p.id, p.title, previous) end
    ns.Tabs.Select(current)
end

-- Where a page's two panes go: over Skillet's recipe list, and over its recipe detail. The panes'
-- titles sit in the 18 pixels kept free above them. Under each pane an opaque cover fills the whole
-- region, title strip included, so Skillet's list header and recipe name never show behind a pane
-- title (screenshot sitting 2026-12-20). The cover is the page's child: it hides with the page, so the
-- Recipes tab shows Skillet untouched.
local TITLE_STRIP = 18
local placed = {} -- every pane placed so far, for the self-check
local function Place(pane, region)
    pane:SetPoint("TOPLEFT", region, "TOPLEFT", 0, -TITLE_STRIP)
    pane:SetPoint("BOTTOMRIGHT", region, "BOTTOMRIGHT")
    local cover = CreateFrame("Frame", nil, pane:GetParent())
    cover:SetAllPoints(region)
    cover:SetFrameLevel(math.max(0, pane:GetFrameLevel() - 1))
    cover:EnableMouse(true) -- clicks in the strip never reach Skillet's rows below
    local floor = cover:CreateTexture(nil, "BACKGROUND", nil, -8)
    floor:SetAllPoints()
    floor:SetColorTexture(0.1, 0.1, 0.1, 1) -- Skillet's own window colour, like the panes' floor
    pane.cover = cover
    placed[#placed + 1] = pane
end
function ns.Tabs.Left(pane) Place(pane, SkilletSkillListParent) end
function ns.Tabs.Right(pane) Place(pane, SkilletReagentParent) end

-- Self-check (/sksf status): each placed pane's cover reaches the top of its title strip and sits
-- below the pane.
function ns.Tabs.CoverOK()
    for _, pane in ipairs(placed) do
        local c = pane.cover
        local top, ctop = pane:GetTop(), c and c:GetTop()
        if not c or c:GetFrameLevel() >= pane:GetFrameLevel()
            or (top and ctop and ctop < top + TITLE_STRIP - 0.5) then return false end
    end
    return true
end
ns.features[#ns.features + 1] = function()
    if #placed == 0 then return "Tabs: no page opened yet" end
    return "Tabs: " .. (ns.Tabs.CoverOK() and "|cff33ff99Skillet's headers covered|r"
        or "|cffff5555Skillet's headers show through a tab page|r")
end

ns.installers[#ns.installers + 1] = function()
    if not (SkilletFrame and SkilletSkillListParent and SkilletReagentParent and PanelTemplates_SelectTab) then
        return ns.Problem("Skillet's window frames are missing: no SkillUp tabs on Skillet")
    end
    SkilletFrame:HookScript("OnShow", function()
        ns.SkillUpTouched() -- opening a profession can make SkillUp drop every route, in this very frame
        if not host then Build() else Refresh() end
    end)
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("TRADE_SKILL_DATA_SOURCE_CHANGED")
    ev:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
    ev:RegisterEvent("BAG_UPDATE_DELAYED")
    -- Item names and icons arrive one event per item: redraw once, a moment after the last, and only
    -- while a tab page shows (rows drawn before then read "item 765" or a fallback name).
    ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
    local pending
    ev:SetScript("OnEvent", function(_, event)
        if event ~= "GET_ITEM_INFO_RECEIVED" then
            if event ~= "BAG_UPDATE_DELAYED" then ns.SkillUpTouched() end
            return Refresh()
        end
        if pending or not (host and host:IsShown() and ns.SkilletOpen()) then return end
        pending = true
        C_Timer.After(0.2, function() pending = nil; Refresh() end)
    end)
    ns.WhenSkillUp(function(api)
        if api and api.Subscribe then api.Subscribe(function() ns.SkillUpChanged(); Refresh() end) end
    end)
end
