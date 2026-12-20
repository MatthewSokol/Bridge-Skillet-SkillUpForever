-- The demo tour: /sksf demo walks through the bridge on a made-up Alchemy route (Demo.lua) in Skillet's real
-- window and the real Route and Shopping tabs. A small panel beside Skillet has each step's lines, Back, Next
-- and End tour; the same lines go to chat. A DEMO label sits on Skillet's window while the tour runs, and
-- closing Skillet ends it.
local _, ns = ...

local function Tab(id) return function() ns.Tabs.Select(id) end end

local STEPS = {
    { id = "tabs", run = Tab("recipes"), lines = {
        "Skillet now has Recipes, Route and Shopping tabs along its bottom edge.",
        "Recipes is Skillet as you know it. The other two are SkillUp Forever's pages, drawn in Skillet's window, so Blizzard's Professions window never has to open.",
        "The route in this tour is made up: Alchemy at 62 / 150." } },
    { id = "route", run = Tab("route"), lines = {
        "Route is SkillUp's route for the open profession, as on SkillUp's own page: one row per step, recipes in their skill-up colours.",
        "The next craft is highlighted gold." } },
    { id = "craft", run = Tab("route"), lines = {
        "On your own route the highlighted craft is already selected in Skillet, so Skillet's Create button makes it: no window switch.",
        "Click another craft step to pick that one. Buy and train steps set a waypoint (off in the tour)." } },
    { id = "reagents", run = Tab("route"), lines = {
        "Reagents, on the right, lists what the route needs with have / need bars. A row turns green once you have enough.",
        "Track, at the bottom left, puts the profession on SkillUp's tracker." } },
    { id = "shopping", run = Tab("shopping"), lines = {
        "Shopping is what the route still needs, grouped by Gather, Vendor and Auction house, with prices.",
        "Summary adds it up. Plan trip asks SkillUp for waypoints to the vendors (off in the tour)." } },
    { id = "clicks", run = Tab("recipes"), lines = {
        "Clicking a recipe in SkillUp's tracker or its own pages selects it here in Skillet, instead of \"Open it from your spellbook\".",
        "If Blizzard's window ever takes over again, /sksf flips shows when and what caused it." } },
    { id = "done", run = Tab("recipes"), lines = {
        "That's the tour. For real: open a profession SkillUp Forever has a route for, then click Route.",
        "/sksf demo replays this tour." } },
}

local panel, marker, step
local function Marker()
    if not marker and SkilletFrame then
        marker = CreateFrame("Frame", nil, SkilletFrame)
        marker:SetSize(80, 20); marker:SetPoint("TOP", 0, -28); marker:SetFrameLevel(SkilletFrame:GetFrameLevel() + 60)
        local t = marker:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        t:SetPoint("CENTER"); t:SetText("|cffff3333DEMO|r")
    end
    return marker
end

local function Button(text, x, fn)
    local b = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    b:SetSize(72, 22); b:SetPoint("BOTTOMLEFT", x, 10); b:SetText(text); b:SetScript("OnClick", fn)
    return b
end
local function Panel()
    if panel then return panel end
    panel = CreateFrame("Frame", "BridgeSkilletSUFTour", UIParent, "BackdropTemplate")
    panel:SetSize(300, 150); panel:SetFrameStrata("DIALOG"); panel:SetClampedToScreen(true)
    panel:SetBackdrop({ bgFile = "Interface\\Buttons\\WHITE8x8", edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 14,
        insets = { left = 3, right = 3, top = 3, bottom = 3 } })
    panel:SetBackdropColor(0.05, 0.05, 0.08, 0.95)
    panel:EnableMouse(true); panel:SetMovable(true); panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", panel.StartMoving)
    panel:SetScript("OnDragStop", function(f) f:StopMovingOrSizing(); f.moved = true end)
    panel.title = panel:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    panel.title:SetPoint("TOPLEFT", 12, -10); panel.title:SetText("Skillet + SkillUp tour")
    panel.count = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall"); panel.count:SetPoint("TOPRIGHT", -12, -11)
    panel.text = panel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    panel.text:SetPoint("TOPLEFT", 12, -30); panel.text:SetWidth(276); panel.text:SetJustifyH("LEFT")
    Button("Back", 10, function() ns.DemoGo(step - 1) end)
    Button("Next", 86, function() ns.DemoGo(step + 1) end)
    local e = Button("End tour", 0, function() ns.DemoEnd() end); e:ClearAllPoints(); e:SetPoint("BOTTOMRIGHT", -10, 10); e:SetWidth(84)
    return panel
end

local function Place()
    if panel.moved then return end
    panel:ClearAllPoints()
    if SkilletFrame and SkilletFrame:IsShown() then panel:SetPoint("TOPLEFT", SkilletFrame, "TOPRIGHT", 8, 0)
    else panel:SetPoint("TOP", UIParent, "TOP", 0, -120) end
end

function ns.DemoShow()
    local on = ns.demo ~= nil and not ns.demo.shots
    if panel then panel:SetShown(on) end
    local m = Marker(); if m then m:SetShown(on) end
end

function ns.DemoGo(n)
    if not ns.demo then
        local ok, why = ns.DemoDataOn()
        if not ok then ns.Print("The tour can't start: " .. why) return end
        ns.Print("Tour started: the route below is made up. Yours is back when it ends.")
    end
    step = math.max(1, math.min(#STEPS, n or 1))
    local s = STEPS[step]
    local ok, err = pcall(s.run)
    if not ok then ns.Log("verbose", "Tour step " .. s.id .. ": " .. tostring(err)) end
    ns.DemoSkilletText()
    Panel(); Place()
    panel.count:SetText(step .. "/" .. #STEPS)
    panel.text:SetText(table.concat(s.lines, "\n\n"))
    panel:SetHeight(math.max(120, panel.text:GetStringHeight() + 76))
    for _, l in ipairs(s.lines) do ns.Print(l) end
    ns.DemoShow()
end

function ns.DemoEnd(quiet)
    if not ns.demo then return end
    ns.DemoDataOff()
    ns.DemoShow()
    if not quiet then ns.Print("Tour ended: your own route is back.") end
end

-- Start the tour, from /sksf demo or a popup's Take the tour. It runs in Skillet's window, so with no
-- profession open it waits: the next time Skillet opens, the tour starts.
local waiting
function ns.DemoStart()
    if ns.SkilletOpen() then return ns.DemoGo(1) end
    waiting = true
    ns.Print("Open any profession: the tour starts in Skillet's window.")
end

ns.installers[#ns.installers + 1] = function()
    if not SkilletFrame then return end
    SkilletFrame:HookScript("OnHide", function() waiting = nil; ns.DemoEnd() end)
    SkilletFrame:HookScript("OnShow", function()
        if waiting then waiting = nil; C_Timer.After(0.3, function() ns.DemoGo(1) end) end
    end)
end
ns.AddCommand("demo", "/sksf demo - a short tour on a made-up route (also: demo next, back, off)", function(arg)
    if arg == "" then return ns.DemoStart() end
    if arg == "off" or arg == "end" then return ns.DemoEnd() end
    if arg == "next" then return ns.DemoGo((step or 0) + 1) end
    if arg == "back" then return ns.DemoGo((step or 2) - 1) end
    if arg == "shots" and ns.DemoShots then return ns.DemoShots() end
    local ids = {}
    for i, s in ipairs(STEPS) do
        if s.id == arg then return ns.DemoGo(i) end
        ids[i] = s.id
    end
    ns.Print("Tour steps: " .. table.concat(ids, ", ") .. ". Also: next, back, off.")
end)
