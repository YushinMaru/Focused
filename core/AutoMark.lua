local M = {}

local function HasMarkerPermission()
    if not IsInGroup() then
        return true
    end
    return UnitIsGroupLeader("player") or UnitIsGroupAssistant("player")
end

local function GetHelperIcon()
    return (FocusedSettings and FocusedSettings.AutoMarkHelperIcon) or 7 -- Default to Cross (7)
end

local currentMode = "off"
local currentFocusTargetGUID = nil
local currentMarkedGUID = nil
local lastTrackedUnit = nil
local lastMarkedUnitID = nil

local lastActiveMode = "target"

local _, playerClass = UnitClass("player")
local eventFrame = CreateFrame("Frame")

local spellListPVP = {
    ["Polymorph"] = true,
    ["Fear"] = true,
    ["Cyclone"] = true,
    ["Greater Heal"] = true,
    ["Healing Wave"] = true,
    ["Holy Light"] = true,
    ["Regrowth"] = true,
    ["Healing Touch"] = true,
    ["Nourish"] = true,
    ["Penance"] = true,
    ["Hex"] = true,
    ["Entangling Roots"] = true,
    ["Sleep"] = true,
    ["Chaos Bolt"] = true,
    ["Lava Burst"] = true,
    ["Unstable Affliction"] = true,
    ["Vampiric Touch"] = true,
    ["Haunt"] = true,
    ["Mind Control"] = true
}

local spellListPVE = {
    ["Shadow Bolt Volley"] = true,
    ["Dark Mending"] = true,
    ["Soul Tap"] = true,
    ["Fireball"] = true,
    ["Frostbolt"] = true,
    ["Shadow Bolt"] = true,
    ["Chain Lightning"] = true,
    ["Heal"] = true
}

local dispelCapabilities = {
    ["PRIEST"] = {
        ["Magic"] = true,
        ["Disease"] = true
    },
    ["MAGE"] = {
        ["Curse"] = true
    },
    ["PALADIN"] = {
        ["Magic"] = true,
        ["Poison"] = true,
        ["Disease"] = true
    },
    ["DRUID"] = {
        ["Curse"] = true,
        ["Poison"] = true
    },
    ["SHAMAN"] = {
        ["Poison"] = true,
        ["Disease"] = true
    },
    ["WARLOCK"] = {
        ["Magic"] = true
    }
}
local myDispels = dispelCapabilities[playerClass] or {}

local function ClearCurrentMark()
    if not HasMarkerPermission() then
        return
    end

    if lastMarkedUnitID and UnitExists(lastMarkedUnitID) then
        local currentMark = GetRaidTargetIndex(lastMarkedUnitID)
        -- Only clear if it's the icon WE put there
        if currentMark == GetHelperIcon() then
            SetRaidTarget(lastMarkedUnitID, 0)
        end
    end
    currentMarkedGUID = nil
    lastMarkedUnitID = nil
end

local function ApplyMark(unit, guid)
    if not HasMarkerPermission() then
        return
    end
    if currentMarkedGUID and currentMarkedGUID == guid then
        return
    end

    local helperIcon = GetHelperIcon()
    local currentMark = GetRaidTargetIndex(unit)

    if currentMark and currentMark ~= 0 and currentMark ~= helperIcon then
        return
    end

    SetRaidTarget(unit, helperIcon)
    currentMarkedGUID = guid
    lastMarkedUnitID = unit
end

local function CheckInterrupt(unit, spellName)
    if not spellName then
        return
    end
    if FocusedSettings.InterruptPVP and spellListPVP[spellName] then
        ApplyMark(unit, UnitGUID(unit))
        return
    end
    if FocusedSettings.InterruptPVE and spellListPVE[spellName] then
        ApplyMark(unit, UnitGUID(unit))
    end
end

local function AttemptAction()
    if currentMode == "off" then
        return
    end
    if not focusUnit or not UnitExists(focusUnit) then
        return
    end

    local targetUnit = focusUnit .. "target"
    if not UnitExists(targetUnit) then
        if FocusedSettings.EnableAutoMarkClear then
            ClearCurrentMark()
        end
        currentFocusTargetGUID = nil
        return
    end

    local targetGUID = UnitGUID(targetUnit)

    if currentFocusTargetGUID and currentFocusTargetGUID ~= targetGUID then
        if FocusedSettings.EnableAutoMarkClear then
            ClearCurrentMark()
        end
    end

    currentFocusTargetGUID = targetGUID

    if currentMode == "target" then
        ApplyMark(targetUnit, targetGUID)
    elseif currentMode == "dispel" then
        if UnitIsFriend("player", targetUnit) then
            local needsDispel = false
            for i = 1, 40 do
                local _, _, _, debuffType = UnitDebuff(targetUnit, i)
                if not debuffType then
                    break
                end
                if debuffType and myDispels[debuffType] then
                    needsDispel = true
                    break
                end
            end
            if needsDispel then
                ApplyMark(targetUnit, targetGUID)
            end
        end
    end
end

function M:RefreshIcons()
    currentMarkedGUID = nil
    AttemptAction()
end

local function OnCombatLogEvent(event, _, _, _, _, _, _, destGUID)
    if event == "UNIT_DIED" and destGUID == currentMarkedGUID then
        currentMarkedGUID = nil
        if currentMode == "target" then
            C_Timer.After(0.3, AttemptAction)
        end
    end
end

local function RefreshRegistrations()
    if currentMode == "off" then
        eventFrame:UnregisterAllEvents()
        lastTrackedUnit = nil
        return
    end

    eventFrame:RegisterEvent("COMBAT_LOG_EVENT_UNFILTERED")
    eventFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")

    if focusUnit ~= lastTrackedUnit then
        eventFrame:UnregisterEvent("UNIT_TARGET")
        eventFrame:UnregisterEvent("UNIT_AURA")
        eventFrame:UnregisterEvent("UNIT_SPELLCAST_START")
        eventFrame:UnregisterEvent("UNIT_SPELLCAST_CHANNEL_START")

        if focusUnit and UnitExists(focusUnit) then
            eventFrame:RegisterUnitEvent("UNIT_TARGET", focusUnit)

            if currentMode == "dispel" then
                eventFrame:RegisterEvent("UNIT_AURA")
            elseif currentMode == "interrupt" then
                eventFrame:RegisterUnitEvent("UNIT_SPELLCAST_START", focusUnit)
                eventFrame:RegisterUnitEvent("UNIT_SPELLCAST_CHANNEL_START", focusUnit)
            end

            currentFocusTargetGUID = nil
            currentMarkedGUID = nil

            C_Timer.After(0.1, AttemptAction)
        end
        lastTrackedUnit = focusUnit
    end
end

function M:SetMode(mode)
    currentMode = mode
    if mode ~= "off" then
        lastActiveMode = mode
    end

    currentFocusTargetGUID = nil
    currentMarkedGUID = nil
    lastTrackedUnit = nil
    RefreshRegistrations()
end

function M:Toggle(shouldEnable)
    if shouldEnable then
        local mode = FocusedSettings.FocusTargetHelperMode
        if not mode or mode == "off" then
            mode = lastActiveMode or "target"
            FocusedSettings.FocusTargetHelperMode = mode
        end
        self:SetMode(mode)
        FocusedSettings.AutoMarkEnabled = true
    else
        if FocusedSettings.EnableAutoMarkClear then
            ClearCurrentMark()
        end
        self:SetMode("off")
        FocusedSettings.AutoMarkEnabled = false
    end
end

if _G.Focused_CoreUpdate then
    hooksecurefunc("Focused_CoreUpdate", function()
        if currentMode ~= "off" and focusUnit ~= lastTrackedUnit then
            RefreshRegistrations()
        end
    end)
end

eventFrame:SetScript("OnEvent", function(self, event, ...)
    if event == "COMBAT_LOG_EVENT_UNFILTERED" then
        local _, subEvent, _, _, _, _, _, destGUID = ...
        OnCombatLogEvent(subEvent, nil, nil, nil, nil, nil, nil, destGUID)
    elseif event == "UNIT_TARGET" then
        local unit = ...
        if unit == focusUnit then
            AttemptAction()
        end
    elseif event == "UNIT_AURA" then
        local unit = ...
        if focusUnit and UnitIsUnit(unit, focusUnit .. "target") then
            AttemptAction()
        end
    elseif event == "PLAYER_FOCUS_CHANGED" then
        if focusUnit ~= lastTrackedUnit then
            RefreshRegistrations()
        end
    elseif event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" then
        local unit, _, spellID = ...
        if unit == focusUnit and currentMode == "interrupt" then
            if UnitExists(focusUnit .. "target") then
                local spellName = GetSpellInfo(spellID)
                CheckInterrupt(focusUnit .. "target", spellName)
            end
        end
    end
end)

C_Timer.After(1, function()
    if FocusedSettings then
        if FocusedSettings.FocusTargetHelperMode and FocusedSettings.FocusTargetHelperMode ~= "off" then
            lastActiveMode = FocusedSettings.FocusTargetHelperMode
        end

        if FocusedSettings.AutoMarkEnabled then
            M:SetMode(lastActiveMode)
        else
            M:SetMode("off")
        end
    end
end)

_G.FocusedMark = M
