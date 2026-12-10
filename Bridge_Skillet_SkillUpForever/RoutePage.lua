-- The Route tab: SkillUp's skill-up route for the profession open in Skillet, from its public
-- SkillUpForever.API.Professions. A craft step selects that recipe on Skillet's Recipes tab; a train,
-- buy or quest step with a place sets SkillUp's waypoint (API.Navigate), as SkillUp's tracker does.
local _, ns = ...

local KIND_COLOR = { craft = "ffffffff", train = "ffffd100", buy = "ff66ccff", gather = "ff99ff99" }

local function Message(page, text)
    page.header:SetText(text)
    page.list:Set({})
end

local function StepRow(api, skillLine, index, step)
    local row = {
        text = "|c" .. (KIND_COLOR[step.kind] or "ffcccccc") .. index .. ". " .. (step.text or "?") .. "|r",
        right = step.detail,
    }
    if step.kind == "craft" and step.spellID then
        row.onClick = function()
            if ns.SelectInSkillet(step.spellID) then ns.Tabs.Select("recipes") end
        end
        row.tooltip = function(tip)
            tip:SetText(step.text or "")
            tip:AddLine("Click: show this recipe in Skillet", 0.6, 0.8, 1)
        end
    elseif step.nav and api.Navigate then
        row.onClick = function()
            if not api.Navigate(skillLine, index) then ns.Print("SkillUp couldn't set a waypoint for that step.") end
        end
        row.tooltip = function(tip)
            tip:SetText(step.text or "")
            if step.detail then tip:AddLine(step.detail, 1, 1, 1, true) end
            tip:AddLine("Click: set a waypoint", 0.6, 0.8, 1)
        end
    end
    return row
end

local function Refresh(page, skillLine)
    local api = SkillUpForever and SkillUpForever.API
    if not (api and api.Professions) then return Message(page, "SkillUp Forever isn't loaded.") end
    if not skillLine then return Message(page, "Open a profession to see its route.") end
    local list, reason = api.Professions({ steps = 25, recipes = 25 })
    if not list then
        return Message(page, reason == "loading" and "SkillUp is still loading..." or "SkillUp has no route right now.")
    end
    local entry
    for _, e in ipairs(list) do if e.skillLineID == skillLine then entry = e end end
    if not entry then return Message(page, "SkillUp has no route for this profession.") end
    page.header:SetText(string.format("%s  %d / %d  -  %d steps", entry.name or "?", entry.rank or 0,
        entry.maxRank or 0, #entry.steps))
    if #entry.steps == 0 then
        return Message(page, string.format("%s: nothing left to do for %s.", entry.name or "?", entry.title or "this rank"))
    end
    local rows = {}
    for i, step in ipairs(entry.steps) do rows[i] = StepRow(api, skillLine, i, step) end
    page.list:Set(rows)
end

ns.Tabs.Register({
    id = "route",
    title = "Route",
    create = function(parent)
        local page = CreateFrame("Frame", nil, parent)
        page:SetAllPoints()
        page.header = page:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        page.header:SetPoint("TOPLEFT", 12, -10)
        page.header:SetPoint("RIGHT", -12, 0)
        page.header:SetJustifyH("LEFT")
        page.list = ns.Tabs.List(page, -30)
        return page
    end,
    refresh = Refresh,
})
