local addonName, addon = ...

local lastHealth, lastHealthMax = nil, nil
local lastPower, lastPowerMax = nil, nil

local lastHealthUpdate, lastPowerUpdate = 0, 0
local DEBOUNCE_INTERVAL = 0.2

local function GetFullName(unit)
    if not unit then
        return nil
    end
    local name, realm = UnitName(unit)
    if not name then
        return nil
    end
    if realm and realm ~= "" then
        return name .. "-" .. realm
    end
    return name
end

local function _tryUnit(guid, unit)
    local ug = unit and UnitGUID(unit)
    if ug and ug == guid then
        return unit
    end
end

function Focused_FindUnitByGUID(guid)
    if not guid then
        return nil, nil
    end
    local stable, visual = nil, nil
    stable = _tryUnit(guid, "player") or _tryUnit(guid, "target") or _tryUnit(guid, "targettarget") or
                 _tryUnit(guid, "mouseover")
    if not stable then
        for i = 1, 4 do
            if _tryUnit(guid, "party" .. i) then
                stable = "party" .. i;
                break
            end
        end
    end
    if not stable then
        for i = 1, 40 do
            if _tryUnit(guid, "raid" .. i) then
                stable = "raid" .. i;
                break
            end
        end
    end
    if not stable then
        for i = 1, 5 do
            if _tryUnit(guid, "boss" .. i) then
                stable = "boss" .. i;
                break
            end
        end
    end
    if not stable then
        for i = 1, 5 do
            if _tryUnit(guid, "arena" .. i) then
                stable = "arena" .. i;
                break
            end
        end
    end

    if C_NamePlate and C_NamePlate.GetNamePlates then
        for _, plate in pairs(C_NamePlate.GetNamePlates() or {}) do
            if plate.namePlateUnitToken and UnitGUID(plate.namePlateUnitToken) == guid then
                visual = plate.namePlateUnitToken;
                break
            end
        end
    end
    return stable, visual
end
_G.Focused_FindUnitByGUID = Focused_FindUnitByGUID

local FocusColorGuard = {
    hooked = false,
    allow = false
}
local FocusNameText_OrigSetTextColor = nil
local function EnsureFocusNameTextGuard()
    if FocusColorGuard.hooked then
        return
    end
    local l = _G["FocusNameText"];
    if not l then
        return
    end
    FocusNameText_OrigSetTextColor = l.SetTextColor;
    l.SetTextColor = function(s, r, g, b, a)
        if not FocusColorGuard.allow then
            if FocusSeen and FocusSeen.classColor then
                return FocusNameText_OrigSetTextColor(s, FocusSeen.classColor.r, FocusSeen.classColor.g,
                    FocusSeen.classColor.b, a)
            else
                return FocusNameText_OrigSetTextColor(s, r, g, b, a)
            end
        end
        return FocusNameText_OrigSetTextColor(s, r, g, b, a)
    end;
    FocusColorGuard.hooked = true
end
local function ApplyFocusNameColorNextFrame()
    if not FocusSeen or not FocusSeen.classColor then
        return
    end
    local l = _G["FocusNameText"];
    if not l or not FocusNameText_OrigSetTextColor then
        return
    end
    EnsureFocusNameTextGuard();
    FocusColorGuard.allow = true;
    FocusNameText_OrigSetTextColor(l, FocusSeen.classColor.r, FocusSeen.classColor.g, FocusSeen.classColor.b);
    FocusColorGuard.allow = false;
    if C_Timer and C_Timer.After then
        C_Timer.After(0, function()
            local l2 = _G["FocusNameText"];
            if l2 and FocusSeen and FocusSeen.classColor then
                FocusColorGuard.allow = true;
                FocusNameText_OrigSetTextColor(l2, FocusSeen.classColor.r, FocusSeen.classColor.g,
                    FocusSeen.classColor.b);
                FocusColorGuard.allow = false
            end
        end)
    end
end

---
function Focused_CoreUpdate(force)

    if FocusedSettings then
        FocusedSettings.UseLooseFocus = nil;
        FocusedSettings.TrackingMode = nil
    end

    if not focusGUID then
        return
    end

    local stableUnit, visualUnit = Focused_FindUnitByGUID(focusGUID)
    focusUnitStable = stableUnit
    focusUnitVisual = visualUnit or stableUnit
    local unitForDisplay = focusUnitVisual or focusUnitStable
    focusUnit = unitForDisplay
    local now = GetTime()

    if unitForDisplay and UnitExists(unitForDisplay) then

        local health, healthMax = UnitHealth(unitForDisplay), UnitHealthMax(unitForDisplay)
        local power, powerMax = UnitPower(unitForDisplay), UnitPowerMax(unitForDisplay)
        local source = (unitForDisplay == stableUnit) and "stable" or "visual"

        local accept = false;
        if not FocusSeen.lastUpdateSource then
            accept = true
        elseif source == "stable" then
            accept = true
        elseif source == "visual" and (now - FocusSeen.lastUpdateTime) > 0.3 then
            accept = true
        end
        local becameValid = not FocusSeen.isCurrentlyValid or FocusSeen.stale

        if accept or force then

            local forceData = (FocusSeen.lastHealth == nil) or becameValid

            if forceData or (now - lastHealthUpdate >= DEBOUNCE_INTERVAL) then
                FocusSeen.lastHealth = health;
                FocusSeen.lastHealthMax = healthMax;
                lastHealthUpdate = now
            end
            if forceData or (now - lastPowerUpdate >= DEBOUNCE_INTERVAL) then
                FocusSeen.lastPower = power;
                FocusSeen.lastPowerMax = powerMax;
                lastPowerUpdate = now
            end

            FocusSeen.lastUnit = unitForDisplay

            FocusSeen.stale = nil
            FocusSeen.expired = nil

            FocusSeen.lastName = GetFullName(unitForDisplay) or GetLocalizedText("UNKNOWN")
            FocusSeen.lastSeen = now
            FocusSeen.isCurrentlyValid = true
            FocusSeen.lastUpdateSource = source
            FocusSeen.lastUpdateTime = now

            FocusSeen.isPVP = UnitIsPVP(unitForDisplay)
            FocusSeen.faction = UnitFactionGroup(unitForDisplay)

            local targetUnit = unitForDisplay .. "target"
            if UnitExists(targetUnit) then
                FocusSeen.lastTargetName = GetFullName(targetUnit)
            else
                FocusSeen.lastTargetName = GetLocalizedText("NO_TARGET")
            end

            if focusGUID and FocusSeen.lastName and type(Focused_BroadcastFocus) == "function" then
                if force then
                    Focused_BroadcastFocus(force)
                else
                    Focused_BroadcastFocus()
                end
            end

            if (becameValid or FocusSeen.lastGUID ~= focusGUID or not FocusSeen.classColor) and focusGUID and
                UnitExists(unitForDisplay) then

                local classColorSet = false
                if UnitIsPlayer(unitForDisplay) then
                    local _, classToken = UnitClass(unitForDisplay)
                    if classToken and RAID_CLASS_COLORS[classToken] then

                        FocusSeen.classColor = RAID_CLASS_COLORS[classToken]
                        classColorSet = true
                    end
                end

                if not classColorSet then
                    local r = UnitReaction("player", unitForDisplay)
                    local reactionColor = {
                        r = 1,
                        g = 1,
                        b = 1
                    }
                    if r then
                        if r >= 5 then
                            reactionColor = {
                                r = 0.2,
                                g = 0.9,
                                b = 0.2
                            }
                        elseif r == 4 then
                            reactionColor = {
                                r = 1.0,
                                g = 0.85,
                                b = 0.1
                            }
                        elseif r <= 3 then
                            reactionColor = {
                                r = 0.9,
                                g = 0.1,
                                b = 0.1
                            }
                        end
                    end
                    FocusSeen.classColor = reactionColor
                end

                if FocusedAuras and FocusedAuras.UpdateAuras then
                    FocusedAuras.UpdateAuras(unitForDisplay)
                end

                EnsureFocusNameTextGuard();
                ApplyFocusNameColorNextFrame()
            end

            FocusSeen.lastGUID = focusGUID

            -- Update UI
            if Focused_RenderUI then
                Focused_RenderUI(FocusSeen.lastName, FocusSeen.lastTargetName or GetLocalizedText("NO_TARGET"), --
                becameValid)
            end
            if FocusedOptions and FocusedOptions.UpdateLDB then
                FocusedOptions:UpdateLDB()
            end
            isFocusValid = true

        end

    else
        local now = GetTime()
        if FocusSeen.isCurrentlyValid then
            FocusSeen.isCurrentlyValid = false
            FocusSeen.lastSeen = now
            FocusSeen.stale = true
            FocusSeen.expired = nil
        end

        local elapsed = now - FocusSeen.lastSeen
        if elapsed <= FocusSeen.timeout then

            EnsureFocusNameTextGuard();
            ApplyFocusNameColorNextFrame()

            if Focused_RenderUI then
                Focused_RenderUI(FocusSeen.lastName or GetLocalizedText("UNKNOWN"), FocusSeen.lastTargetName or "")
            end

            return
        end

        if isFocusValid then
            isFocusValid = false
        end

        FocusSeen.stale = nil
        FocusSeen.expired = true

        FocusSeen.lastHealth = nil
        FocusSeen.lastHealthMax = nil
        FocusSeen.lastPower = nil
        FocusSeen.lastPowerMax = nil
        FocusSeen.classColor = nil

        FocusSeen.isPVP = false
        FocusSeen.faction = nil

        if Focused_RenderUI then
            Focused_RenderUI(GetLocalizedText("INVALID_LOST"), GetLocalizedText("INVALID_LOST"))
            local healthBar = _G["FocusHealthBar"];
            if healthBar then
                healthBar:Hide()
            end
            local manaBar = _G["FocusManaBar"];
            if manaBar then
                manaBar:Hide()
            end
        end

        if type(Focused_RaidMarkers_OnFocusCleared) == "function" then
            Focused_RaidMarkers_OnFocusCleared()
        end

    end

    if FocusedTargeting and FocusedTargeting.UpdateRealMacro then
        FocusedTargeting.UpdateRealMacro()
    end
    if FocusedTargeting and FocusedTargeting.UpdateClassCCMacros then
        FocusedTargeting.UpdateClassCCMacros()
    end
end

function Focused_ClearData()
    focusGUID, focusName, focusUnitStable, focusUnitVisual = nil, nil, nil, nil

    focusUnit = nil

    isFocusValid = false
    lastHealth, lastHealthMax, lastPower, lastPowerMax = nil, nil, nil, nil
    FocusSeen.stale = nil
    FocusSeen.expired = nil
    FocusSeen.classColor = nil
    FocusSeen.lastTargetName = nil
    -- Clear PVP cache
    FocusSeen.isPVP = false
    FocusSeen.faction = nil

    if type(Focused_RaidMarkers_OnFocusCleared) == "function" then
        Focused_RaidMarkers_OnFocusCleared() --
    else
        local fmI = _G["focusMarkerIcon"];
        if fmI then
            fmI:Hide()
        end
        local tmI = _G["targetMarkerIcon"];
        if tmI then
            tmI:Hide()
        end
    end

    if FocusedAuras and FocusedAuras.ClearAuras then
        FocusedAuras.ClearAuras()
    end

    if type(Focused_Castbar_Reset) == "function" then
        Focused_Castbar_Reset()
    end

    if type(_G.Focused_ResetUI) == "function" then
        _G.Focused_ResetUI()
    elseif Focused_RenderUI then
        Focused_RenderUI("NONE")
    end
    if FocusedOptions and FocusedOptions.UpdateLDB then
        FocusedOptions:UpdateLDB()
    end

    if type(RefreshTargeting) == "function" then
        RefreshTargeting()
    end

    if _G.FocusedTargeting and type(_G.FocusedTargeting.UpdateRealMacro) == "function" then
        _G.FocusedTargeting.UpdateRealMacro()
    end

    EnsureFocusNameTextGuard()
    local label = _G["FocusNameText"];
    if label and FocusNameText_OrigSetTextColor then
        FocusColorGuard.allow = true;
        FocusNameText_OrigSetTextColor(label, FOCUSED_NEUTRAL_COLOR.r, FOCUSED_NEUTRAL_COLOR.g, FOCUSED_NEUTRAL_COLOR.b);
        FocusColorGuard.allow = false
    end

    print("|cffff0000[Focused]|r " .. GetLocalizedText("FOCUS_CLEARED_MSG") .. "|r")
end
_G.Focused_ClearData = Focused_ClearData

function Focused_SetFocusOnTarget()
    if InCombatLockdown() then

        print("|cffff0000[Focused]|r " .. GetLocalizedText("CANNOT_SET_FOCUS_COMBAT"))
        return
    end

    if not UnitExists("target") then

        print("|cffff0000[Focused]|r " .. GetLocalizedText("NO_TARGET_ERROR"))
        return
    end

    focusGUID = UnitGUID("target")
    focusName = GetFullName("target")

    if UnitIsUnit("target", "player") then
        focusUnit = "player"
    elseif UnitIsUnit("target", "target") then
        focusUnit = "target"
    else
        local token;
        if UnitInParty("target") or UnitInRaid("target") then
            for i = 1, 4 do
                if UnitIsUnit("party" .. i, "target") then
                    token = "party" .. i;
                    break
                end
            end
            if not token and IsInRaid() then
                for i = 1, 40 do
                    if UnitIsUnit("raid" .. i, "target") then
                        token = "raid" .. i;
                        break
                    end
                end
            end
        end
        focusUnit = token or "target"
    end

    if FocusedSettings then
        FocusedSettings.ManuallyCleared = false
        FocusedSettings.ManuallyHidden = false
        FocusedSettings.ShowUI = true
    end

    local frame = _G["FocusedUIFrame"]
    if frame then
        frame:Show()
    end

    print("|cff00ff00[Focused]|r " .. GetLocalizedText("FOCUS_SET_MSG") .. " " ..
              (focusName or GetLocalizedText("UNKNOWN")))

    if type(Focused_BroadcastFocus) == "function" then
        Focused_BroadcastFocus(true)
    end

    if type(Focused_CoreUpdate) == "function" then
        C_Timer.After(0.1, function()
            Focused_CoreUpdate(true)
        end)
    end
end

_G.Focused_SetFocusOnTarget = Focused_SetFocusOnTarget

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_TARGET_CHANGED")
f:RegisterEvent("UNIT_TARGET")
f:RegisterEvent("GROUP_ROSTER_UPDATE")
f:RegisterEvent("NAME_PLATE_UNIT_ADDED")
f:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
f:RegisterEvent("UNIT_HEALTH_FREQUENT")
f:RegisterEvent("UNIT_POWER_FREQUENT")
f:SetScript("OnEvent", function(self, event, unit)
    if not focusGUID then
        return
    end
    if (event == "UNIT_HEALTH_FREQUENT" or event == "UNIT_POWER_FREQUENT") then
        if unit and (unit == focusUnitStable or unit == focusUnitVisual) then
            Focused_CoreUpdate();
            return
        end
    end
    Focused_CoreUpdate()
end)

local ticker = CreateFrame("Frame");
local elapsed = 0;
local UPDATE_INTERVAL = 0.5
ticker:SetScript("OnUpdate", function(_, delta)
    elapsed = elapsed + delta;
    if elapsed >= UPDATE_INTERVAL then
        elapsed = 0;
        if focusGUID then
            Focused_CoreUpdate()
        end
    end
end)

if not _G.FindUnitByGUID and Focused_FindUnitByGUID then
    function FindUnitByGUID(guid)
        local s, v = Focused_FindUnitByGUID(guid);
        return s or v
    end
    _G.FindUnitByGUID = FindUnitByGUID
end
