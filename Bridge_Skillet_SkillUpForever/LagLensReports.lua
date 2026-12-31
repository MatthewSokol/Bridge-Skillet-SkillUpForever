-- Context for LagLens (optional; its API.md), so a hitch in Skillet's window can be read after logoff:
-- how often the Route and Shopping tabs redraw (each redraw asks SkillUp for the whole route) and how long
-- the worst one took, recipe selections, and the moments Blizzard's window takes over from Skillet.
-- Every call is guarded: without LagLens, or with an older one, these helpers do nothing. Keys are fixed
-- words; no names or game strings go to LagLens.
local _, ns = ...
local LL = LagLens
local ADDON = "Bridge_Skillet_SkillUpForever"

function ns.LagCount(key, n) if LL and LL.Count then LL.Count(ADDON, key, n) end end
function ns.LagMark(text) if LL and LL.Mark then LL.Mark(ADDON, text) end end

-- The worst tab redraw in the last minute: the worst per 10 s slot, 6 slots, made at load, so redraws
-- build nothing and reading changes nothing (LagLens review of PR 15). Every redraw of the last 50 s
-- counts; the value given is always a real redraw of the last 60 s, with its age.
local Now = GetTimePreciseSec or function() return debugprofilestop() / 1000 end
local slotN, slotMs, slotAt = { -1, -1, -1, -1, -1, -1 }, { 0, 0, 0, 0, 0, 0 }, { 0, 0, 0, 0, 0, 0 }
function ns.LagRedrawStart() return LL and Now() end
function ns.LagRedrawDone(started)
    if not started then return end
    local now = Now()
    local ms = (now - started) * 1000
    local n = math.floor(now / 10)
    local i = n % 6 + 1
    if slotN[i] ~= n then slotN[i], slotMs[i], slotAt[i] = n, 0, now end
    if ms >= slotMs[i] then slotMs[i], slotAt[i] = ms, now end
    ns.LagCount("tab_redraw")
end

if LL and LL.Provide then
    LL.Provide(ADDON, function()
        local now, worst, at = Now(), 0, nil
        for i = 1, 6 do
            if slotN[i] >= 0 and now - slotAt[i] <= 60 and slotMs[i] >= worst then worst, at = slotMs[i], slotAt[i] end
        end
        return {
            tab = ns.Tabs.Current and ns.Tabs.Current() or "none",
            demo = ns.demo ~= nil,
            skilletOpen = ns.SkilletOpen(),
            redrawWorstMs = math.floor(worst * 10 + 0.5) / 10,
            redrawWorstAgeS = at and math.floor(now - at) or nil,
            flipsSaved = BridgeSkilletSUFDB and BridgeSkilletSUFDB.flips and #BridgeSkilletSUFDB.flips or 0,
            problems = #ns.problems,
            skillUpIdle = ns.SkillUpIdle(),
            askWorstMs = math.floor(ns.ask.worst * 10 + 0.5) / 10, -- the slowest answer since the login
            askHeld = ns.ask.held, -- how often a page waited instead of asking
        }
    end)
end
