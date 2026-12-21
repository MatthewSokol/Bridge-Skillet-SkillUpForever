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

-- The worst tab redraw in the last minute, kept without building anything (read by Provide).
local Now = GetTimePreciseSec or function() return debugprofilestop() / 1000 end
local worstMs, worstAt = 0, 0
function ns.LagRedrawStart() return LL and Now() end
function ns.LagRedrawDone(started)
    if not started then return end
    local now = Now()
    local ms = (now - started) * 1000
    if ms >= worstMs or now - worstAt > 60 then worstMs, worstAt = ms, now end
    ns.LagCount("tab_redraw")
end

if LL and LL.Provide then
    LL.Provide(ADDON, function()
        local age = worstAt > 0 and (Now() - worstAt) or nil
        return {
            tab = ns.Tabs.Current and ns.Tabs.Current() or "none",
            demo = ns.demo ~= nil,
            skilletOpen = ns.SkilletOpen(),
            redrawWorstMs = (age and age <= 60) and math.floor(worstMs * 10 + 0.5) / 10 or 0,
            redrawWorstAgeS = (age and age <= 60) and math.floor(age) or nil,
            flipsSaved = BridgeSkilletSUFDB and BridgeSkilletSUFDB.flips and #BridgeSkilletSUFDB.flips or 0,
            problems = #ns.problems,
        }
    end)
end
