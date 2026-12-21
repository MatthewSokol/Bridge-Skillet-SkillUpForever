-- On Forever, Skillet also selects every recipe you pick in Blizzard's hidden Professions window, from
-- addon code. SkillUp Forever's own notes (UI/Route.lua, ns.ShowRecipe) say that selection writes the
-- schematic the craft path reads, so some crafts (potions, conversions) are refused until /reload,
-- and the way out is the native window. The bridge keeps Skillet's selection and drops the mirror.
-- "Also select in Blizzard's window" in /sksf turns Skillet's own behavior back on.
local _, ns = ...

local NEEDED = { "SetSelectedSkill", "HideNotesWindow", "ConfigureRecipeControls", "ScrollToSkillIndex",
    "UpdateDetailWindow", "ClickSkillButton" }
local original, installed

local function Mirror() return BridgeSkilletSUFDB.mirrorNative == true end

-- Skillet 5.70's SetSelectedSkill, step for step, without the native window's selection.
local function SetSelectedSkill(self, skillIndex)
    if not skillIndex or Mirror() or self.BlizzardUIshowing then
        return original(self, skillIndex)
    end
    self:HideNotesWindow()
    self:ConfigureRecipeControls(false)
    self.selectedSkill = skillIndex
    if ns.LagCount then ns.LagCount("select") end
    self:ScrollToSkillIndex(skillIndex)
    self:UpdateDetailWindow(skillIndex)
    self:ClickSkillButton(skillIndex)
    ns.Log("verbose", "Selected recipe " .. tostring(skillIndex) .. " in Skillet only")
end

ns.settingRows[#ns.settingRows + 1] = function(f, y)
    local cb = CreateFrame("CheckButton", "BridgeSkilletSUFMirror", f, "UICheckButtonTemplate")
    cb:SetPoint("TOPLEFT", 12, y)
    local text = cb.Text or _G[cb:GetName() .. "Text"]
    if text then text:SetText("Also select recipes in Blizzard's window (Skillet's default)") end
    cb:SetScript("OnShow", function() cb:SetChecked(Mirror()) end)
    cb:SetScript("OnClick", function()
        BridgeSkilletSUFDB.mirrorNative = cb:GetChecked() and true or nil
        ns.Log("basic", "Select in Blizzard's window: " .. (Mirror() and "on" or "off"))
    end)
    return y - 32
end

ns.features[#ns.features + 1] = function()
    if not installed then return "Skillet-only selection: |cffff5555not active|r" end
    return "Skillet-only selection: " .. (Mirror() and "off (mirroring to Blizzard's window)" or "|cff33ff99on|r")
end

ns.installers[#ns.installers + 1] = function()
    if not (Skillet and Skillet.isForever) then return end
    for _, name in ipairs(NEEDED) do
        if type(Skillet[name]) ~= "function" then
            return ns.Problem("Skillet." .. name .. " is missing: recipes are still selected in Blizzard's window")
        end
    end
    original = Skillet.SetSelectedSkill
    Skillet.SetSelectedSkill = SetSelectedSkill
    installed = true
end
