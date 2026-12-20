-- The demo's made-up data (wow-mod-dev demo.md): an Alchemy route at 62 / 150 and its shopping list, in the
-- shape SkillUpForever.API returns. While the tour runs, ns.Source() hands the tabs this table instead of
-- SkillUp's API, so the real Route and Shopping tabs draw it. Nothing is saved, waypoints and trips are
-- refused, and the player's own route is back when the tour ends. Real recipes and items (names, icons),
-- but nothing relies on the player having them.
local _, ns = ...

local ALCHEMY = 171 -- SkillUp's skill line id for Alchemy

local function Craft(spellID, itemID, count, from, to)
    local name = C_Item.GetItemNameByID(itemID) or C_Spell.GetSpellName(spellID) or ("recipe " .. spellID)
    return { kind = "craft", spellID = spellID, itemID = itemID, text = name .. " x" .. count, detail = from .. " - " .. to }
end

local function Entry()
    return {
        name = "Alchemy", skillLineID = ALCHEMY, rank = 62, maxRank = 150, title = "Journeyman",
        steps = {
            Craft(2329, 2454, 6, 62, 70), -- Elixir of Lion's Strength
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
            { itemID = 2449, need = 6, have = 6, source = "gather" }, -- Earthroot
            { itemID = 765, need = 12, have = 7, source = "gather" }, -- Silverleaf
            { itemID = 2450, need = 23, have = 4, source = "auction" }, -- Briarthorn
            { itemID = 2452, need = 14, have = 0, source = "auction" }, -- Swiftthistle
            { itemID = 118, need = 15, have = 15, source = "auction" }, -- Minor Healing Potion
            { itemID = 3371, need = 35, have = 10, source = "vendor" }, -- Empty Vial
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
        items[#items + 1] = { itemID = r.itemID, need = r.need, have = r.have, missing = missing, cost = c, source = r.source }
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
