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
    if not (host and host:IsShown()) then return end
    for _, p in ipairs(pages) do
        if p.id == current and p.frame then p.refresh(p.frame, ns.OpenSkillLine()) end
    end
end
ns.Tabs.Refresh = Refresh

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
-- titles sit in the 18 pixels kept free above them.
function ns.Tabs.Left(pane)
    pane:SetPoint("TOPLEFT", SkilletSkillListParent, "TOPLEFT", 0, -18)
    pane:SetPoint("BOTTOMRIGHT", SkilletSkillListParent, "BOTTOMRIGHT")
end
function ns.Tabs.Right(pane)
    pane:SetPoint("TOPLEFT", SkilletReagentParent, "TOPLEFT", 0, -18)
    pane:SetPoint("BOTTOMRIGHT", SkilletReagentParent, "BOTTOMRIGHT")
end

ns.installers[#ns.installers + 1] = function()
    if not (SkilletFrame and SkilletSkillListParent and SkilletReagentParent and PanelTemplates_SelectTab) then
        return ns.Problem("Skillet's window frames are missing: no SkillUp tabs on Skillet")
    end
    SkilletFrame:HookScript("OnShow", function()
        if not host then Build() else Refresh() end
    end)
    local ev = CreateFrame("Frame")
    ev:RegisterEvent("TRADE_SKILL_DATA_SOURCE_CHANGED")
    ev:RegisterEvent("TRADE_SKILL_LIST_UPDATE")
    ev:RegisterEvent("BAG_UPDATE_DELAYED")
    ev:SetScript("OnEvent", Refresh)
    ns.WhenSkillUp(function(api)
        if api and api.Subscribe then api.Subscribe(Refresh) end
    end)
end
