local addonName, addon = ...

if not addon then
    addon = {}
end
_G[addonName] = addon

_G.FocusSeen = {
    lastUnit = nil,
    lastName = nil,
    lastSeen = 0,
    lastTargetName = nil,
    timeout = 30,
    isCurrentlyValid = false,
    lastHealth = 0,
    lastPower = 0,
    lastHealthMax = 100,
    lastPowerMax = 100,
    lastUpdateSource = nil,
    lastUpdateTime = 0,
    stale = false,
    classColor = {
        r = 1,
        g = 1,
        b = 1
    },
    expired = false,

    isPVP = false,
    faction = nil
}

_G.focusGUID = nil
_G.focusName = nil
_G.focusUnit = nil
_G.focusUnitStable = nil
_G.focusUnitVisual = nil
_G.isFocusValid = false

_G.FOCUSED_NEUTRAL_COLOR = {
    r = 0.5,
    g = 0.5,
    b = 0.5
}

local clientLocale = GetLocale()
local L = {}

local L_EN = _G.L_EN or {}

if clientLocale == "frFR" and _G.L_FR then
    L = _G.L_FR
elseif clientLocale == "deDE" and _G.L_DE then
    L = _G.L_DE
elseif clientLocale == "esES" and _G.L_ES then
    L = _G.L_ES
elseif clientLocale == "itIT" and _G.L_IT then
    L = _G.L_IT
elseif clientLocale == "ruRU" and _G.L_RU then
    L = _G.L_RU
elseif clientLocale == "ptBR" and _G.L_PT then
    L = _G.L_PT
elseif clientLocale == "koKR" and _G.L_KR then
    L = _G.L_KR
elseif clientLocale == "zhCN" and _G.L_CN then
    L = _G.L_CN
else
    L = L_EN
end

function addon:GetText(key)
    return GetLocalizedText(key)
end

function GetLocalizedText(key)
    if L and L[key] then
        return L[key]
    elseif L_EN and L_EN[key] then
        return L_EN[key]
    else

        return key
    end
end

_G.GetLocalizedText = GetLocalizedText

function Focused_GetUnitColor(unit)
    if not unit or not UnitExists(unit) then
        return "|cffffffff"
    end

    if UnitIsPlayer(unit) then
        local _, class = UnitClass(unit)
        if class then
            local c = RAID_CLASS_COLORS[class]
            if c then
                return string.format("|cff%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255)
            end
        end
    else
        local reaction = UnitReaction(unit, "player")
        if reaction then
            local c = FACTION_BAR_COLORS[reaction]
            if c then
                return string.format("|cff%02x%02x%02x", c.r * 255, c.g * 255, c.b * 255)
            end
        end
    end
    return "|cffffffff"
end
_G.Focused_GetUnitColor = Focused_GetUnitColor
