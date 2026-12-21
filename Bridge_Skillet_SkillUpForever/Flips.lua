-- Flip log: every time Blizzard's Professions window shows, or Skillet hands over to it, the bridge
-- saves when, what was going on (Skillet open, a cast, the last profession events) and the Lua stack
-- that did it. That answers "why did the window flip?" from SavedVariables, without guessing.
local _, ns = ...

local MAX_FLIPS, MAX_EVENTS = 20, 6
local recent = {} -- the last few profession and cast events, newest first

local function Note(what)
    table.insert(recent, 1, string.format("%.1f %s", GetTime(), what))
    if #recent > MAX_EVENTS then table.remove(recent) end
end

local function Record(why, stack)
    local db = BridgeSkilletSUFDB
    db.flips = db.flips or {}
    local spell = UnitCastingInfo and UnitCastingInfo("player")
    table.insert(db.flips, 1, {
        when = date("%Y-%m-%d %H:%M:%S"),
        why = why,
        skilletOpen = ns.SkilletOpen(),
        casting = spell,
        events = { unpack(recent) },
        stack = stack or debugstack(3, 14, 0),
    })
    while #db.flips > MAX_FLIPS do table.remove(db.flips) end
    if ns.LagMark then ns.LagMark("Blizzard's window took over from Skillet") end
    ns.Log("basic", why .. (ns.SkilletOpen() and " while Skillet was open" or "")
        .. ". /sksf flips shows why.")
end

local function HookNative()
    if not ProfessionsFrame then return end
    -- Opening any profession shows the window for a moment before Skillet hides it again, so only a
    -- window still up a moment later counts. The stack is taken now, while it names who showed it.
    ProfessionsFrame:HookScript("OnShow", function()
        local stack = debugstack(2, 14, 0)
        C_Timer.After(0.3, function()
            if ProfessionsFrame:IsVisible() then Record("Blizzard's Professions window opened", stack) end
        end)
    end)
end

-- Only lines from addon files help; FrameXML lines are the same every time.
local function AddonLines(stack, max)
    local out = {}
    for line in (stack or ""):gmatch("[^\n]+") do
        local file, rest = line:match("Interface[/\\]AddOns[/\\]([^\"%]]+)%]?:(%d+)")
        if file and not file:find("^Bridge_Skillet") then
            out[#out + 1] = file .. ":" .. rest
            if #out >= max then break end
        end
    end
    return #out > 0 and table.concat(out, " < ") or "no addon in the stack (the game itself)"
end

ns.AddCommand("flips", "/sksf flips - the last times the window flipped to Blizzard's, and why", function()
    local flips = BridgeSkilletSUFDB.flips or {}
    if #flips == 0 then return ns.Print("No flips recorded yet.") end
    for i = 1, math.min(5, #flips) do
        local f = flips[i]
        ns.Print(string.format("%d. %s - %s%s%s", i, f.when, f.why, f.skilletOpen and ", Skillet open" or "",
            f.casting and (", casting " .. f.casting) or ""))
        ns.Print("    by: " .. AddonLines(f.stack, 3))
    end
end)

ns.features[#ns.features + 1] = function()
    local n = BridgeSkilletSUFDB and BridgeSkilletSUFDB.flips and #BridgeSkilletSUFDB.flips or 0
    return "Flip log: " .. n .. " saved (/sksf flips)"
end

ns.installers[#ns.installers + 1] = function()
    local ev = CreateFrame("Frame")
    for _, e in ipairs({ "TRADE_SKILL_SHOW", "TRADE_SKILL_CLOSE", "TRADE_SKILL_DATA_SOURCE_CHANGED" }) do
        ev:RegisterEvent(e)
    end
    ev:RegisterUnitEvent("UNIT_SPELLCAST_START", "player")
    ev:RegisterUnitEvent("UNIT_SPELLCAST_SUCCEEDED", "player")
    ev:SetScript("OnEvent", function(_, e) Note(e) end)

    if Skillet and Skillet.EnableBlizzardFrame then
        hooksecurefunc(Skillet, "EnableBlizzardFrame", function() Record("Skillet handed over to Blizzard's window") end)
    else
        ns.Problem("Skillet.EnableBlizzardFrame is missing: handovers aren't logged")
    end
    if EventUtil and EventUtil.ContinueOnAddOnLoaded then
        EventUtil.ContinueOnAddOnLoaded("Blizzard_Professions", HookNative)
    else
        ns.Problem("EventUtil.ContinueOnAddOnLoaded is missing: native window shows aren't logged")
    end
end
