-- The Shopping tab: what SkillUp's route for the open profession still needs, from its public
-- SkillUpForever.API.ShoppingList, grouped by where it comes from. SkillUp only plans tracked
-- professions, so an untracked one offers "Track it" (API.SetTracked). "Plan trip" is SkillUp's own
-- shopping trip (API.ShoppingTrip): waypoints to the vendors, nothing bought.
local _, ns = ...

local SOURCES = { { "gather", "Gather" }, { "vendor", "Vendor" }, { "auction", "Auction house" }, { "unknown", "Unknown" } }

local function Money(copper)
    return copper and GetCoinTextureString and GetCoinTextureString(copper) or ""
end

local function ItemRow(row)
    local name = C_Item.GetItemNameByID(row.itemID)
    if not name then
        if C_Item.RequestLoadItemDataByID then C_Item.RequestLoadItemDataByID(row.itemID) end
        name = "item " .. row.itemID
    end
    local missing = row.missing or row.need
    local color = (missing or 0) > 0 and "ffffffff" or "ff808080"
    return {
        text = string.format("|c%s%d x %s|r", color, missing or 0, name),
        right = string.format("have %s of %d  %s", row.have and tostring(row.have) or "?", row.need or 0, Money(row.cost)),
        tooltip = function(tip) tip:SetItemByID(row.itemID) end,
    }
end

local function Refresh(page, skillLine)
    local api = SkillUpForever and SkillUpForever.API
    page.track:Hide()
    if not (api and api.ShoppingList) then
        page.header:SetText("SkillUp Forever isn't loaded."); return page.list:Set({})
    end
    if not skillLine then page.header:SetText("Open a profession to see its shopping list."); return page.list:Set({}) end
    if api.IsTracked and api.IsTracked(skillLine) == false then
        page.header:SetText("SkillUp only plans tracked professions.")
        page.track:SetShown(api.SetTracked ~= nil)
        return page.list:Set({})
    end
    local list = api.ShoppingList(skillLine)[1]
    if not list then page.header:SetText("SkillUp has no shopping list for this profession."); return page.list:Set({}) end
    page.header:SetText(string.format("%s to %s  -  total %s%s", list.profession or "?", tostring(list.target or "?"),
        Money(list.total), (list.unpriced or 0) > 0 and ("  (" .. list.unpriced .. " unpriced)") or ""))
    local rows = {}
    for _, source in ipairs(SOURCES) do
        local first = true
        for _, item in ipairs(list.items or {}) do
            if item.source == source[1] then
                if first then rows[#rows + 1] = { text = "|cffffd100" .. source[2] .. "|r" }; first = false end
                rows[#rows + 1] = ItemRow(item)
            end
        end
    end
    if #rows == 0 then rows[1] = { text = "Nothing to buy or gather." } end
    page.list:Set(rows)
end

local function Button(parent, text, onClick)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(90, 20)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
end

ns.Tabs.Register({
    id = "shopping",
    title = "Shopping",
    create = function(parent)
        local page = CreateFrame("Frame", nil, parent)
        page:SetAllPoints()
        page.trip = Button(page, "Plan trip", function()
            local api = SkillUpForever and SkillUpForever.API
            if api and api.ShoppingTrip then api.ShoppingTrip(ns.OpenSkillLine()) end
        end)
        page.trip:SetPoint("TOPRIGHT", -10, -6)
        page.track = Button(page, "Track it", function()
            SkillUpForever.API.SetTracked(ns.OpenSkillLine(), true)
            ns.Tabs.Refresh()
        end)
        page.track:SetPoint("RIGHT", page.trip, "LEFT", -6, 0)
        page.header = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        page.header:SetPoint("TOPLEFT", 12, -10)
        page.header:SetPoint("RIGHT", page.track, "LEFT", -8, 0)
        page.header:SetJustifyH("LEFT")
        page.list = ns.Tabs.List(page, -30)
        return page
    end,
    refresh = Refresh,
})
