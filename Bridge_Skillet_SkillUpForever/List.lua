-- Lists drawn the way SkillUp Forever draws its own (UI/List.lua there): a full-size icon in the stock
-- border, the name in its colour with the facts on the line under it, a gold bar on the next thing to do,
-- smaller gold lines for train and buy steps, stock-font headings and plain messages.
-- ns.List.Pane(parent, title) makes a framed pane; pane.list:Set(entries) fills it. An entry is
--   { kind = "row"|"line"|"heading"|"message", icon, text, color, detail, detailColor, current,
--     bar = { have, need }, tooltip = fn(tip), click = fn() }.
local _, ns = ...

ns.List = {}
local HEIGHT = { row = 46, bar = 58, line = 24, heading = 26, message = 22 }
local ICON = 37

local function Row(content)
    local r = CreateFrame("Button", nil, content)
    r:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    r.Current = r:CreateTexture(nil, "BACKGROUND")
    r.Current:SetTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight")
    r.Current:SetVertexColor(NORMAL_FONT_COLOR:GetRGB())
    r.Current:SetAlpha(0.55)
    r.Current:SetAllPoints()
    r.Icon = r:CreateTexture(nil, "ARTWORK")
    r.Border = r:CreateTexture(nil, "OVERLAY")
    r.Border:SetTexture("Interface\\Common\\WhiteIconFrame")
    r.Border:SetAllPoints(r.Icon)
    r.Text = r:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    r.Text:SetJustifyH("LEFT")
    r.Text:SetWordWrap(false)
    r.Detail = r:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    r.Detail:SetJustifyH("LEFT")
    r.Detail:SetWordWrap(false)
    r.Bar = CreateFrame("StatusBar", nil, r)
    r.Bar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    r.Bar:SetHeight(8)
    r.Bar.bg = r.Bar:CreateTexture(nil, "BACKGROUND")
    r.Bar.bg:SetAllPoints()
    r.Bar.bg:SetColorTexture(0, 0, 0, 0.5)
    r:SetScript("OnClick", function(self) if self.entry.click then self.entry.click() end end)
    r:SetScript("OnEnter", function(self)
        if not self.entry.tooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        self.entry.tooltip(GameTooltip)
        GameTooltip:Show()
    end)
    r:SetScript("OnLeave", function() GameTooltip:Hide() end)
    return r
end

local function Draw(r, e)
    local kind = e.kind or "row"
    local big = kind == "row"
    r.entry = e
    r:EnableMouse(kind == "row" or kind == "line")
    r.Current:SetShown(e.current == true)
    r.Icon:SetShown(e.icon ~= nil)
    r.Border:SetShown(big and e.icon ~= nil)
    r.Icon:ClearAllPoints()
    r.Icon:SetSize(big and ICON or 18, big and ICON or 18)
    r.Icon:SetPoint(big and "TOPLEFT" or "LEFT", big and 6 or 8, big and -4 or 0)
    if e.icon then r.Icon:SetTexture(e.icon) end
    r.Text:SetFontObject(kind == "message" and "GameFontHighlightSmall" or "GameFontNormal")
    r.Text:ClearAllPoints()
    if big then r.Text:SetPoint("TOPLEFT", r.Icon, "TOPRIGHT", 8, -3)
    elseif e.icon then r.Text:SetPoint("LEFT", r.Icon, "RIGHT", 6, 0)
    else r.Text:SetPoint("LEFT", 8, 0) end
    r.Text:SetPoint("RIGHT", -6, 0)
    r.Text:SetWordWrap(kind == "message")
    r.Text:SetText(e.text or "")
    local c = e.color or (kind == "message" and HIGHLIGHT_FONT_COLOR) or NORMAL_FONT_COLOR
    r.Text:SetTextColor(c:GetRGB())
    r.Detail:SetShown(big and e.detail ~= nil)
    r.Detail:ClearAllPoints()
    r.Detail:SetPoint("TOPLEFT", r.Text, "BOTTOMLEFT", 0, -4)
    r.Detail:SetPoint("RIGHT", -6, 0)
    r.Detail:SetText(e.detail or "")
    r.Detail:SetTextColor((e.detailColor or HIGHLIGHT_FONT_COLOR):GetRGB())
    r.Bar:SetShown(big and e.bar ~= nil)
    if big and e.bar then
        r.Bar:ClearAllPoints()
        r.Bar:SetPoint("TOPLEFT", r.Detail, "BOTTOMLEFT", 0, -5)
        r.Bar:SetPoint("RIGHT", -10, 0)
        r.Bar:SetMinMaxValues(0, math.max(1, e.bar.need))
        r.Bar:SetValue(math.min(e.bar.have or 0, e.bar.need))
        local done = (e.bar.have or 0) >= e.bar.need
        r.Bar:SetStatusBarColor(((done and ns.Colors.green) or ns.Colors.yellow):GetRGB())
    end
    return (big and e.bar) and HEIGHT.bar or HEIGHT[kind]
end

ns.Colors = {
    orange = DIFFICULT_DIFFICULTY_COLOR or CreateColor(1, 0.5, 0.25),
    yellow = FAIR_DIFFICULTY_COLOR or CreateColor(1, 1, 0),
    green = EASY_DIFFICULTY_COLOR or CreateColor(0.25, 0.75, 0.25),
    grey = TRIVIAL_DIFFICULTY_COLOR or CreateColor(0.5, 0.5, 0.5),
    gold = CreateColor(1, 0.82, 0),
}

-- A framed pane like SkillUp's insets, with its title above the frame and an opaque floor, so Skillet's
-- own frames underneath never show through. `footer` keeps that many pixels free at the bottom.
function ns.List.Pane(parent, title, footer)
    local pane = CreateFrame("Frame", nil, parent, "InsetFrameTemplate")
    local floor = pane:CreateTexture(nil, "BACKGROUND", nil, -8)
    floor:SetAllPoints()
    floor:SetColorTexture(0.1, 0.1, 0.1, 1) -- Skillet's own window colour
    pane:EnableMouse(true)
    pane.Title = pane:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    pane.Title:SetPoint("BOTTOMLEFT", pane, "TOPLEFT", 4, 4)
    pane.Title:SetText(title)
    local scroll = CreateFrame("ScrollFrame", nil, pane, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 4, -4)
    scroll:SetPoint("BOTTOMRIGHT", -26, 4 + (footer or 0))
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(1, 1)
    scroll:SetScrollChild(content)
    local rows, list = {}, {}
    function list:Set(entries)
        content:SetWidth(scroll:GetWidth())
        local y = 0
        for i, e in ipairs(entries) do
            rows[i] = rows[i] or Row(content)
            local r = rows[i]
            r:ClearAllPoints()
            r:SetPoint("TOPLEFT", 0, -y)
            r:SetPoint("RIGHT", content, "RIGHT")
            local h = Draw(r, e)
            r:SetHeight(h)
            r:Show()
            y = y + h
        end
        for i = #entries + 1, #rows do rows[i]:Hide() end
        content:SetHeight(math.max(1, y))
    end
    function list:Top() scroll:SetVerticalScroll(0) end
    pane.list = list
    return pane
end
