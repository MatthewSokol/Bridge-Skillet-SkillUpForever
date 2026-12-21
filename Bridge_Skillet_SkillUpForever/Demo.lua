-- The demo's made-up data (wow-mod-dev demo.md): an Alchemy route at 62 / 150 and its shopping list, in the
-- shape SkillUpForever.API returns. While the tour runs, ns.Source() hands the tabs this table instead of
-- SkillUp's API, so the real Route and Shopping tabs draw it. Nothing is saved, waypoints and trips are
-- refused, and the player's own route is back when the tour ends. Real recipes and items (names, icons),
-- but nothing relies on the player having them.
local _, ns = ...

local ALCHEMY = 171 -- SkillUp's skill line id for Alchemy

-- Every demo item carries its name, shown until the client has the real one cached (ns.ItemName), so a
-- row never reads "item 765" or "recipe 2337" (screenshot sitting 8, 2026-12-21).
local NAMES = {
    [2454] = "Elixir of Minor Strength", [858] = "Lesser Healing Potion", [2459] = "Swiftness Potion",
    [2457] = "Elixir of Minor Agility", [2449] = "Earthroot", [765] = "Silverleaf", [2450] = "Briarthorn",
    [2452] = "Swiftthistle", [118] = "Minor Healing Potion", [3371] = "Empty Vial",
}

local function Craft(spellID, itemID, count, from, to)
    local name = ns.ItemName(itemID, NAMES[itemID])
    return { kind = "craft", spellID = spellID, itemID = itemID, text = name .. " x" .. count, detail = from .. " - " .. to }
end

local function Reagent(itemID, need, have, source)
    return { itemID = itemID, name = NAMES[itemID], need = need, have = have, source = source }
end

local function Entry()
    return {
        name = "Alchemy", skillLineID = ALCHEMY, rank = 62, maxRank = 150, title = "Journeyman",
        steps = {
            Craft(2329, 2454, 6, 62, 70), -- Elixir of Minor Strength (its name on Forever)
            { kind = "buy", itemID = 3371, text = "Buy 25 Empty Vial", detail = "From an alchemy supplies vendor", nav = true },
            { kind = "train", text = "Train Journeyman Alchemy", detail = "At an Alchemy trainer, before skill 75", nav = true },
            Craft(2337, 858, 15, 70, 90), -- Lesser Healing Potion
            Craft(2335, 2459, 8, 90, 100), -- Swiftness Potion
            Craft(3230, 2457, 6, 100, 110), -- Elixir of Minor Agility
        },
        recipes = {
            { spellID = 2329, color = "orange" }, { spellID = 2337, color = "orange" },
            { spellID = 2335, color = "yellow" }, { spellID = 3230, color = "green" },
        },
        reagents = {
            Reagent(2449, 6, 6, "gather"), -- Earthroot
            Reagent(765, 12, 7, "gather"), -- Silverleaf
            Reagent(2450, 23, 4, "auction"), -- Briarthorn
            Reagent(2452, 14, 0, "auction"), -- Swiftthistle
            Reagent(118, 15, 15, "auction"), -- Minor Healing Potion
            Reagent(3371, 35, 10, "vendor"), -- Empty Vial
        },
    }
end

-- The shopping list: what the route above still needs, priced in copper.
local function Shopping()
    local items, total = {}, 0
    local cost = { [2450] = 1200, [2452] = 3000, [118] = 800, [3371] = 4 }
    for _, r in ipairs(Entry().reagents) do
        local missing = math.max(0, r.need - r.have)
        local c = cost[r.itemID] and missing * cost[r.itemID] or nil
        total = total + (c or 0)
        items[#items + 1] = { itemID = r.itemID, name = r.name, need = r.need, have = r.have, missing = missing, cost = c, source = r.source }
    end
    return { profession = "Alchemy", target = 110, total = total, unpriced = 0, items = items }
end

local function Refuse()
    ns.Print("Not in the tour: waypoints and shopping trips are for your own route.")
    return true
end

local function DemoAPI(demo)
    return {
        Professions = function() return { Entry() } end,
        ShoppingList = function() return { Shopping() } end,
        IsTracked = function() return demo.tracked end,
        SetTracked = function(_, on) demo.tracked = on and true or false; ns.Tabs.Refresh() end,
        Navigate = Refuse, ShoppingTrip = Refuse,
        Recipe = function() return nil end, Subscribe = function() end,
    }
end

-- Skillet's own title names the character and its rank bar shows the real profession: while the tour
-- runs, they say "Demo Crafter" and the made-up Alchemy rank instead. Only what's drawn changes, never
-- Skillet's data; Skillet's next window update puts its own text back.
local function SkilletText()
    if not ns.demo then return end
    local title = _G.SkilletTitleText
    if title then title:SetText("Skillet: Demo Crafter / Alchemy") end
    local bar, label = _G.SkilletRankFrame, _G.SkilletRankFrameSkillRank
    if bar then
        bar:SetMinMaxValues(0, 150); bar:SetValue(62)
        for _, b in pairs(bar.subRanks or {}) do b:Hide() end
    end
    if label then label:SetText("Alchemy    62/150") end
end
ns.DemoSkilletText = SkilletText

local hooked
-- Returns false and why when the tour can't start.
function ns.DemoDataOn()
    if not ns.SkilletOpen() then return false, "open any profession first: the tour runs in Skillet's window." end
    if not hooked and Skillet and type(Skillet.UpdateTradeSkillWindow) == "function" then
        hooksecurefunc(Skillet, "UpdateTradeSkillWindow", SkilletText)
        hooked = true
    end
    ns.demo = { skillLine = ALCHEMY, tracked = true }
    ns.demo.api = DemoAPI(ns.demo)
    for id in pairs(NAMES) do ns.ItemName(id) end -- ask the client for every name up front
    SkilletText()
    ns.Tabs.Refresh()
    return true
end

function ns.DemoDataOff()
    ns.demo = nil
    local bar = _G.SkilletRankFrame
    for _, b in pairs(bar and bar.subRanks or {}) do b:Show() end
    if Skillet and Skillet.UpdateTradeSkillWindow and ns.SkilletOpen() then pcall(Skillet.UpdateTradeSkillWindow, Skillet) end
    ns.Tabs.Refresh()
end
