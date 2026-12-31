-- The Route tab, laid out like SkillUp Forever's own Route page: the route on the left (over Skillet's
-- recipe list), the reagents it needs with have / need on the right (over Skillet's recipe detail), from
-- SkillUpForever.API.Professions. The next craft is selected in Skillet, so Skillet's own Create button
-- below makes it, as SkillUp's Craft button would; clicking another craft step selects that one instead.
-- A train, buy or quest step sets SkillUp's waypoint (API.Navigate).
local _, ns = ...

local TRAIN_ICON = "Interface\\Icons\\INV_Misc_Book_11"
local SOURCE_TEXT = { gather = "gather", vendor = "vendor", auction = "AH", unknown = "no price" }
local autoSelected -- the recipe last selected for the next step, so a refresh never overrides your pick

-- The crafted item's icon first: on Forever a recipe spell's own texture can be the generic
-- question mark (screenshot sitting 8, 2026-12-21).
local QUESTION_MARK = 134400
local function Icon(step)
    local icon = step.itemID and C_Item.GetItemIconByID(step.itemID)
    if icon and icon ~= QUESTION_MARK then return icon end
    local spell = step.spellID and C_Spell.GetSpellTexture and C_Spell.GetSpellTexture(step.spellID)
    if spell and spell ~= QUESTION_MARK then return spell end
    return icon or spell or TRAIN_ICON
end

local function StepEntry(api, skillLine, index, step, colors, isCurrent)
    if step.kind == "craft" and step.spellID then
        return {
            icon = Icon(step), text = step.text, color = ns.Colors[colors[step.spellID] or ""] or NORMAL_FONT_COLOR,
            detail = step.detail and ("Skill " .. step.detail), current = isCurrent,
            click = function() ns.SelectInSkillet(step.spellID) end,
            tooltip = function(tip)
                if step.itemID then ns.ItemTooltip(tip, step.itemID) else tip:SetText(step.text or "") end
                tip:AddLine("Click: select it for Skillet's Create button", 0.6, 0.8, 1)
            end,
        }
    end
    return {
        kind = "line", icon = step.itemID and C_Item.GetItemIconByID(step.itemID) or TRAIN_ICON,
        text = step.text, color = ns.Colors.gold,
        click = step.nav and function()
            if not ns.RouteFresh() then return ns.StillPlanning() end
            if not api.Navigate(skillLine, index) then ns.Print("SkillUp couldn't set a waypoint for that step.") end
        end or nil,
        tooltip = function(tip)
            tip:SetText(step.text or "")
            if step.detail then tip:AddLine(step.detail, 1, 1, 1, true) end
            if step.nav then tip:AddLine("Click: set a waypoint", 0.6, 0.8, 1) end
        end,
    }
end

local function ReagentEntry(item)
    local name = ns.ItemName(item.itemID, item.name)
    local enough = item.have ~= nil and item.have >= item.need
    return {
        icon = C_Item.GetItemIconByID(item.itemID) or 134400, text = name, color = HIGHLIGHT_FONT_COLOR,
        detail = string.format("%s / %d  %s", item.have and tostring(item.have) or "?", item.need,
            SOURCE_TEXT[item.source] or ""),
        detailColor = enough and ns.Colors.green or HIGHLIGHT_FONT_COLOR,
        bar = item.have and { have = item.have, need = item.need } or nil,
        tooltip = function(tip) ns.ItemTooltip(tip, item.itemID) end,
        click = function()
            local _, link = C_Item.GetItemInfo(item.itemID)
            if link and IsModifiedClick() then HandleModifiedItemClick(link) end
        end,
    }
end

local function Message(page, text)
    page.route.Title:SetText("Route")
    page.route.list:Set({ { kind = "message", text = text } })
    page.reagents.list:Set({})
end

local function Refresh(page, skillLine)
    local api = ns.Source()
    if not (api and api.Professions) then return Message(page, "SkillUp Forever isn't loaded.") end
    if not skillLine then return Message(page, "Open a profession to see its route.") end
    local list, fresh, why = ns.Ask("professions", function() return api.Professions({ steps = 25, recipes = 25 }) end)
    if not list then
        return Message(page, why == "planning" and ns.PLANNING or why == "loading" and "SkillUp is still loading..." or "SkillUp has no route right now.")
    end
    local entry
    for _, e in ipairs(list) do if e.skillLineID == skillLine then entry = e end end
    if not entry then return Message(page, "SkillUp has no route for this profession.") end
    page.route.Title:SetText(string.format("Route  -  %s %d / %d%s", entry.name or "", entry.rank or 0, entry.maxRank or 0,
        fresh and "" or "  |cffffd200(SkillUp is planning again)|r"))
    local colors = {}
    for _, r in ipairs(entry.recipes or {}) do colors[r.spellID] = r.color end
    local rows, currentCraft = {}, nil
    for i, step in ipairs(entry.steps) do
        local isCurrent = step.kind == "craft" and not currentCraft
        if isCurrent then currentCraft = step.spellID end
        rows[#rows + 1] = StepEntry(api, skillLine, i, step, colors, isCurrent)
    end
    if #rows == 0 then rows[1] = { kind = "message", text = "Nothing left to do for " .. (entry.title or "this rank") .. "." } end
    page.route.list:Set(rows)
    local reagents = {}
    for _, item in ipairs(entry.reagents or {}) do reagents[#reagents + 1] = ReagentEntry(item) end
    if #reagents == 0 then reagents[1] = { kind = "message", text = "Nothing to buy for this route." } end
    page.reagents.list:Set(reagents)
    page.track:SetChecked(api.IsTracked and api.IsTracked(skillLine) == true)
    if currentCraft and currentCraft ~= autoSelected then
        autoSelected = currentCraft
        ns.SelectInSkillet(currentCraft, true)
    end
end

ns.Tabs.Register({
    id = "route",
    title = "Route",
    create = function(host)
        local page = CreateFrame("Frame", nil, host)
        page:SetAllPoints()
        page.route = ns.List.Pane(page, "Route", 30)
        ns.Tabs.Left(page.route)
        page.reagents = ns.List.Pane(page, "Reagents  (have / need)")
        ns.Tabs.Right(page.reagents)
        page.track = CreateFrame("CheckButton", nil, page.route, "UICheckButtonTemplate")
        page.track:SetSize(24, 24)
        page.track:SetPoint("BOTTOMLEFT", 6, 4)
        local label = page.route:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        label:SetPoint("LEFT", page.track, "RIGHT", 2, 0)
        label:SetText("Track")
        page.track:SetScript("OnClick", function(cb)
            local api = ns.Source()
            if api and api.SetTracked then api.SetTracked(ns.OpenSkillLine(), cb:GetChecked() and true or false) end
            ns.SkillUpTouched()
        end)
        local vendor = CreateFrame("Button", nil, page.route, "UIPanelButtonTemplate")
        vendor:SetSize(80, 22)
        vendor:SetPoint("BOTTOMRIGHT", -8, 5)
        vendor:SetText("Vendor")
        vendor:SetScript("OnClick", ns.PlanTrip)
        page:SetScript("OnShow", function() page.route.list:Top() end)
        return page
    end,
    refresh = Refresh,
})
