-- The Shopping tab, in SkillUp Forever's style: what the route for the open profession still needs on the
-- left, grouped by where it comes from (SkillUpForever.API.ShoppingList), and the totals on the right.
-- SkillUp only plans tracked professions, so an untracked one offers "Track it" (API.SetTracked).
-- "Plan trip" is SkillUp's own shopping trip (API.ShoppingTrip): waypoints to the vendors, nothing bought.
local _, ns = ...

local SOURCES = { { "gather", "Gather" }, { "vendor", "Vendor" }, { "auction", "Auction house" }, { "unknown", "Unknown" } }

local Money = ns.Money

local function ItemEntry(row)
    local name = ns.ItemName(row.itemID, row.name)
    local missing = row.missing or 0
    return {
        icon = C_Item.GetItemIconByID(row.itemID) or 134400,
        text = missing > 0 and string.format("%d x %s", missing, name) or name,
        color = missing > 0 and HIGHLIGHT_FONT_COLOR or ns.Colors.grey,
        detail = string.format("%s / %d  %s", row.have and tostring(row.have) or "?", row.need or 0, Money(row.cost)),
        detailColor = missing == 0 and ns.Colors.green or HIGHLIGHT_FONT_COLOR,
        bar = row.have and { have = row.have, need = row.need or 0 } or nil,
        tooltip = function(tip) ns.ItemTooltip(tip, row.itemID) end,
        click = function()
            local _, link = C_Item.GetItemInfo(row.itemID)
            if link and IsModifiedClick() then HandleModifiedItemClick(link) end
        end,
    }
end

local function Show(page, items, summary, trackable)
    page.items.list:Set(items)
    page.summary.list:Set(summary)
    page.track:SetShown(trackable)
end

local function Refresh(page, skillLine)
    local api = ns.Source()
    local function Note(text) return { { kind = "message", text = text } } end
    if not (api and api.ShoppingList) then return Show(page, Note("SkillUp Forever isn't loaded."), {}, false) end
    if not skillLine then return Show(page, Note("Open a profession to see its shopping list."), {}, false) end
    if api.IsTracked and api.IsTracked(skillLine) == false then
        return Show(page, Note("SkillUp only plans tracked professions."),
            Note("Track this profession to get its shopping list."), api.SetTracked ~= nil)
    end
    local lists, fresh, why = ns.Ask("shopping" .. skillLine, function() return api.ShoppingList(skillLine) end)
    if not lists then return Show(page, Note(why == "planning" and ns.PLANNING or "SkillUp has no shopping list right now."), {}, false) end
    local list = lists[1]
    if not list then return Show(page, Note("SkillUp has no shopping list for this profession."), {}, false) end
    local items = {}
    for _, source in ipairs(SOURCES) do
        local first = true
        for _, item in ipairs(list.items or {}) do
            if item.source == source[1] then
                if first then items[#items + 1] = { kind = "heading", text = source[2] }; first = false end
                items[#items + 1] = ItemEntry(item)
            end
        end
    end
    if #items == 0 then items = Note("Nothing to buy or gather.") end
    local summary = {
        { kind = "heading", text = string.format("%s to %s", list.profession or "?", tostring(list.target or "?")) },
        { kind = "message", text = "Still to buy: " .. Money(list.total) },
    }
    if not fresh then summary[#summary + 1] = { kind = "message", text = "SkillUp is planning again: these are its last numbers." } end
    if (list.unpriced or 0) > 0 then
        summary[#summary + 1] = { kind = "message", text = list.unpriced .. " items have no price yet." }
    end
    Show(page, items, summary, false)
end

local function Button(parent, text, onClick)
    local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
    b:SetSize(90, 22)
    b:SetText(text)
    b:SetScript("OnClick", onClick)
    return b
end

ns.Tabs.Register({
    id = "shopping",
    title = "Shopping",
    create = function(host)
        local page = CreateFrame("Frame", nil, host)
        page:SetAllPoints()
        page.items = ns.List.Pane(page, "Shopping list  (have / need)")
        ns.Tabs.Left(page.items)
        page.summary = ns.List.Pane(page, "Summary", 30)
        ns.Tabs.Right(page.summary)
        local trip = Button(page.summary, "Plan trip", ns.PlanTrip)
        trip:SetPoint("BOTTOMRIGHT", -8, 5)
        page.track = Button(page.summary, "Track it", function()
            ns.Source().SetTracked(ns.OpenSkillLine(), true)
            ns.SkillUpTouched() -- it plans the new route by itself first
            ns.Tabs.Refresh()
        end)
        page.track:SetPoint("RIGHT", trip, "LEFT", -6, 0)
        return page
    end,
    refresh = Refresh,
})
