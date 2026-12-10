-- Bottom tabs on Skillet's window: "Recipes" is Skillet itself; every other tab is a bridge page drawn
-- over Skillet's recipe list and detail area from SkillUp Forever's public API. Pages register with
-- ns.Tabs.Register({ id, title, create = fn(parent) -> frame, refresh = fn(frame, skillLineID) }).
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

-- Built at Skillet's first show, once its list and detail frames are laid out.
local function Build()
    host = CreateFrame("Frame", "BridgeSkilletSUFHost", SkilletFrame, "BackdropTemplate")
    host:SetPoint("TOPLEFT", SkilletSkillListParent, "TOPLEFT")
    host:SetPoint("BOTTOMRIGHT", SkilletReagentParent, "BOTTOMRIGHT")
    host:SetFrameLevel(SkilletFrame:GetFrameLevel() + 30)
    host:EnableMouse(true) -- Skillet's list underneath doesn't take clicks through a page
    if host.SetBackdrop then
        host:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize = 12, insets = { left = 3, right = 3, top = 3, bottom = 3 } })
        host:SetBackdropColor(0.08, 0.08, 0.08, 0.97)
    end
    host:Hide()
    local previous = Tab("recipes", "Recipes")
    for _, p in ipairs(pages) do previous = Tab(p.id, p.title, previous) end
    ns.Tabs.Select(current)
end

-- A scrolling list of text rows for pages: list:Set(rows), each row { text, right, onClick, tooltip }.
function ns.Tabs.List(parent, top)
    local scroll = CreateFrame("ScrollFrame", nil, parent, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 8, top or -8)
    scroll:SetPoint("BOTTOMRIGHT", -28, 8)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    local rows, list = {}, { scroll = scroll }
    function list:Set(data)
        content:SetWidth(scroll:GetWidth())
        for i, d in ipairs(data) do
            local r = rows[i]
            if not r then
                r = CreateFrame("Button", nil, content)
                r:SetHeight(18)
                r:SetPoint("TOPLEFT", 0, -(i - 1) * 18)
                r:SetPoint("RIGHT", content, "RIGHT")
                r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
                r.left = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
                r.left:SetPoint("LEFT", 4, 0)
                r.left:SetJustifyH("LEFT")
                r.right = r:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
                r.right:SetPoint("RIGHT", -4, 0)
                r.left:SetPoint("RIGHT", r.right, "LEFT", -8, 0)
                r:SetScript("OnClick", function(self) if self.data.onClick then self.data.onClick() end end)
                r:SetScript("OnEnter", function(self)
                    if not self.data.tooltip then return end
                    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                    self.data.tooltip(GameTooltip)
                    GameTooltip:Show()
                end)
                r:SetScript("OnLeave", function() GameTooltip:Hide() end)
                rows[i] = r
            end
            r.data = d
            r.left:SetText(d.text or "")
            r.right:SetText(d.right or "")
            r:Show()
        end
        for i = #data + 1, #rows do rows[i]:Hide() end
        content:SetHeight(math.max(1, #data * 18))
    end
    return list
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
    ev:SetScript("OnEvent", Refresh)
    ns.WhenSkillUp(function(api)
        if api and api.Subscribe then api.Subscribe(Refresh) end
    end)
end
