-- The Welcome and What's new popups (wow-mod-dev whats-new.md). Once per version, after login settles and
-- never in combat: Welcome on a fresh install, What's new after an upgrade that brought highlights.
-- BridgeSkilletSUFDB.lastSeenVersion is written when the popup closes, or at once when there's nothing to
-- show. /sksf whatsnew shows it again.
local _, ns = ...

local NAME = "Integration: Skillet + SkillUp Forever"

-- Highlights, newest first: at most three short lines per version, from CHANGELOG.md's Added/Changed bold
-- leads. A fix-only patch adds none.
ns.WhatsNew = {
    { v = "1.0.0",
        "Route tab in Skillet: SkillUp's route, with the next craft already selected.",
        "Shopping tab: what the route still needs, by gather, vendor and auction house.",
        "SkillUp clicks select the recipe in Skillet, and the window stops flipping." },
}
local MAX_LINES = 8

-- "1.2.0" from "v1.2.0", "candidate/v1.2.0-3-gabc1234"; nil for "" and "@project-version@".
function ns.CoreVersion(v)
    return type(v) == "string" and v:gsub("^candidate/", ""):match("^v?(%d+%.%d+%.%d+)") or nil
end
-- -1, 0 or 1, comparing X.Y.Z strings by number.
function ns.CompareVersions(a, b)
    local x, y = { a:match("^(%d+)%.(%d+)%.(%d+)$") }, { b:match("^(%d+)%.(%d+)%.(%d+)$") }
    for i = 1, 3 do
        local p, q = tonumber(x[i]), tonumber(y[i])
        if p ~= q then return p < q and -1 or 1 end
    end
    return 0
end

-- The version the popup is for. A dev build (git describe, before its version is tagged) counts as the
-- newest highlighted version when that's ahead of its tag, so a dev install shows the popup once.
function ns.RunningVersion()
    local core = ns.CoreVersion(ns.Version())
    local newest = ns.WhatsNew[1] and ns.WhatsNew[1].v
    if newest and ns.IsDevBuild() and (not core or ns.CompareVersions(newest, core) > 0) then return newest end
    return core
end

-- The highlight lines for versions after `since` (nil: all) up to `upto`, newest first, capped.
function ns.WhatsNewLines(since, upto)
    local lines, more = {}, false
    for _, e in ipairs(ns.WhatsNew) do
        if (not since or ns.CompareVersions(e.v, since) > 0) and (not upto or ns.CompareVersions(e.v, upto) <= 0) then
            for _, l in ipairs(e) do
                if #lines < MAX_LINES then lines[#lines + 1] = { v = e.v, text = l } else more = true end
            end
        end
    end
    return lines, more
end

local popup, pending -- pending: the version saved as seen when the popup closes (nil for /sksf whatsnew)
local function CreatePopup()
    popup = CreateFrame("Frame", "BridgeSkilletSUFWhatsNew", UIParent, "BasicFrameTemplateWithInset")
    popup:SetSize(440, 230); popup:SetPoint("CENTER", 0, 120)
    popup:SetFrameStrata("DIALOG"); popup:SetClampedToScreen(true)
    popup:SetMovable(true); popup:EnableMouse(true); popup:RegisterForDrag("LeftButton")
    popup:SetScript("OnDragStart", popup.StartMoving)
    popup:SetScript("OnDragStop", popup.StopMovingOrSizing)
    tinsert(UISpecialFrames, "BridgeSkilletSUFWhatsNew") -- Esc closes it
    popup.title = popup.TitleText or popup:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    if not popup.TitleText then popup.title:SetPoint("TOP", 0, -5) end
    local icon = popup:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\AddOns\\Bridge_Skillet_SkillUpForever\\Icon")
    icon:SetSize(32, 32); icon:SetPoint("TOPLEFT", 16, -32)
    popup.heading = popup:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    popup.heading:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    popup.body = popup:CreateFontString(nil, "ARTWORK", "GameFontHighlight")
    popup.body:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -10)
    popup.body:SetWidth(400); popup.body:SetJustifyH("LEFT"); popup.body:SetJustifyV("TOP")
    local function Button(text, x, onClick)
        local b = CreateFrame("Button", nil, popup, "UIPanelButtonTemplate")
        b:SetSize(120, 24); b:SetPoint("BOTTOM", x, 14); b:SetText(text); b:SetScript("OnClick", onClick)
        return b
    end
    Button("Take the tour", -66, function() popup:Hide(); ns.DemoStart() end)
    Button("Close", 66, function() popup:Hide() end)
    popup:SetScript("OnHide", function()
        if pending then BridgeSkilletSUFDB.lastSeenVersion = pending; pending = nil end
    end)
end

-- The title's version: the running X.Y.Z, or the newest entry shown when that's newer (a dev build).
local function TitleVersion(lines)
    local version = ns.CoreVersion(ns.Version())
    local newest = lines and lines[1] and lines[1].v
    if newest and (not version or ns.CompareVersions(newest, version) > 0) then version = newest end
    return version or ""
end

local function Show(kind, lines, more, version)
    if not popup then CreatePopup() end
    if version or not popup:IsShown() then pending = version end
    popup.title:SetText(NAME .. " " .. TitleVersion(lines))
    if kind == "welcome" then
        popup.heading:SetText("Welcome")
        popup.body:SetText("Keeps you in Skillet while you level with SkillUp Forever: its route and shopping list " ..
            "are tabs along the bottom of Skillet's window.\n\nOpen a profession and click Route, or take the short tour.")
    else
        popup.heading:SetText("What's new")
        local text, last = {}, nil
        for _, l in ipairs(lines) do
            if l.v ~= last then text[#text + 1] = (last and "\n" or "") .. "|cffffd100" .. l.v .. "|r"; last = l.v end
            text[#text + 1] = "- " .. l.text
        end
        if more then text[#text + 1] = "...and more: see the changelog." end
        popup.body:SetText(table.concat(text, "\n"))
    end
    popup:Show()
end

-- forced: /sksf whatsnew (shows the current highlights, saves nothing).
function ns.WhatsNewShow(forced)
    local running = ns.RunningVersion()
    if forced then
        local lines, more = ns.WhatsNewLines(nil, running)
        if #lines == 0 then return Show("welcome") end
        return Show("whatsnew", lines, more, nil)
    end
    local db = BridgeSkilletSUFDB
    if not running or not db or ns.demo then return end
    if popup and popup:IsShown() then return end
    local last = db.lastSeenVersion
    if last and ns.CompareVersions(last, running) >= 0 then return end
    if ns.freshInstall and not last then return Show("welcome", nil, nil, running) end
    local lines, more = ns.WhatsNewLines(last, running)
    if #lines == 0 then db.lastSeenVersion = running; return end
    Show("whatsnew", lines, more, running)
end

ns.AddCommand("whatsnew", "/sksf whatsnew - what's new in this version", function() ns.WhatsNewShow(true) end)

-- Once after login settles, and out of combat.
local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:SetScript("OnEvent", function(self, event)
    self:UnregisterEvent(event)
    if InCombatLockdown() then return self:RegisterEvent("PLAYER_REGEN_ENABLED") end
    if event == "PLAYER_ENTERING_WORLD" then C_Timer.After(4, function()
        if InCombatLockdown() then return self:RegisterEvent("PLAYER_REGEN_ENABLED") end
        ns.WhatsNewShow(false)
    end) else ns.WhatsNewShow(false) end
end)
