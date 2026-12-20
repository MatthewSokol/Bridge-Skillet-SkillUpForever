-- SkillUp's ways to a recipe (Route, Gear, the shopping list, the tracker menu) need Blizzard's
-- Professions window open. Under Skillet it's hidden, so SkillUp calls its public
-- SkillUpForever.API.OpenRecipes, which prints "Open X from your spellbook". When Skillet is open on
-- that profession, the bridge answers instead: it selects the recipe in Skillet.
--
-- OpenRecipes is only given the skill line. SkillUp looks the recipe up with
-- C_TradeSkillUI.GetRecipeInfo just before (ns.ShowRecipe), so the bridge remembers the last recipe
-- looked up in this frame and uses it when it belongs to that profession.
local _, ns = ...

local original, installed
local lastRecipe, lastAt

-- `quiet`: the Route tab's own pick of the next step, which only logs.
function ns.SelectInSkillet(recipeID, quiet)
    if ns.demo then -- the tour's recipes are made up: show what the click does, select nothing
        if not quiet then ns.Print("In the tour this only shows the click: on your own route it selects the recipe in Skillet.") end
        return false
    end
    local lookup = Skillet.data and Skillet.data.skillIndexLookup
    local index = lookup and lookup[recipeID]
    local name = C_Spell.GetSpellName(recipeID) or ("recipe " .. recipeID)
    if not index then
        local why = name .. " isn't in Skillet's list: not learned yet, or hidden by a filter."
        if quiet then ns.Log("verbose", why) else ns.Print(why) end
        return false
    end
    if Skillet.selectedSkill ~= index then Skillet:SetSelectedSkill(index) end
    ns.Log(quiet and "verbose" or "basic", "Selected " .. name .. " in Skillet")
    return true
end

local function OpenRecipes(skillLineID, ...)
    if not ns.SkilletOpen() or ns.OpenSkillLine() ~= skillLineID then
        return original(skillLineID, ...)
    end
    local recipeID = lastAt == GetTime() and lastRecipe or nil
    local recipe = recipeID and SkillUpForever.API.Recipe and SkillUpForever.API.Recipe(recipeID)
    if recipe and recipe.skillLineID == skillLineID then
        ns.SelectInSkillet(recipeID)
    else
        ns.Log("verbose", "SkillUp asked for profession " .. tostring(skillLineID) .. ": Skillet already shows it")
    end
    return true
end

ns.features[#ns.features + 1] = function()
    return "SkillUp clicks open in Skillet: " .. (installed and "|cff33ff99on|r" or "|cffff5555not active|r")
end

local function Install(api)
    if not (api and type(api.OpenRecipes) == "function") then
        return ns.Problem("SkillUpForever.API.OpenRecipes is missing: SkillUp clicks don't reach Skillet")
    end
    if not (C_TradeSkillUI and C_TradeSkillUI.GetRecipeInfo) then
        return ns.Problem("C_TradeSkillUI.GetRecipeInfo is missing: SkillUp clicks don't reach Skillet")
    end
    hooksecurefunc(C_TradeSkillUI, "GetRecipeInfo", function(recipeID)
        if type(recipeID) == "number" then lastRecipe, lastAt = recipeID, GetTime() end
    end)
    original = api.OpenRecipes
    api.OpenRecipes = OpenRecipes
    installed = true
    ns.Log("verbose", "SkillUp clicks now open in Skillet")
end

ns.installers[#ns.installers + 1] = function() ns.WhenSkillUp(Install) end
