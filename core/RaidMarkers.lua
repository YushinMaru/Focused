local addonName, ns = ...
local M = {}

local markerCacheFocus = {
    index = nil,
    lastUpdate = 0,
    wasStale = false,
    isFrozen = false
}
local markerCacheTarget = {
    index = nil,
    lastUpdate = 0,
    wasStale = false,
    isFrozen = false
}

local UPDATE_INTERVAL = 0.1
local BURST_INTERVAL = 0.3
local lastBurst = 0

Focused_RaidMarkerMap = Focused_RaidMarkerMap or {
    byGUID = {},
    byName = {},
    byMarker = {},
    _cleanupTicker = nil
}

local function Now()
    return GetTime()
end

local function NormalizeName(unit)
    local name, realm = UnitName(unit)
    if not name then
        return nil, nil
    end
    local base = string.lower(name)
    local full = base
    if realm and realm ~= "" then
        full = base .. "-" .. string.lower(realm)
    end
    return full, base
end

local function ApplyIcon(tex, idx)
    if not tex then
        return
    end
    if idx then
        tex:SetTexture("Interface\\TargetingFrame\\UI-RaidTargetingIcons")
        SetRaidTargetIconTexture(tex, idx)
        tex:Show()
    else
        tex:Hide()
    end
end

local function Tracker_UpdateUnit(unit)
    if not UnitExists(unit) then
        return
    end
    local guid = UnitGUID(unit)
    local full, base = NormalizeName(unit)
    local idx = GetRaidTargetIndex(unit)
    local ts = Now()

    if guid then
        Focused_RaidMarkerMap.byGUID[guid] = {
            index = idx,
            name = full or base,
            lastSeen = ts
        }
    end
    local k = full or base
    if k then
        Focused_RaidMarkerMap.byName[k] = {
            index = idx,
            guid = guid,
            lastSeen = ts
        }
    end
    if idx then
        Focused_RaidMarkerMap.byMarker[idx] = guid
    else
        for markerIndex, mappedGuid in pairs(Focused_RaidMarkerMap.byMarker) do
            if mappedGuid == guid then
                Focused_RaidMarkerMap.byMarker[markerIndex] = nil
            end
        end
    end
end

local function Tracker_ScanAllVisible()
    wipe(Focused_RaidMarkerMap.byMarker)
    for i = 1, 40 do
        local u = "raid" .. i;
        if UnitExists(u) then
            Tracker_UpdateUnit(u)
        end
    end
    Tracker_UpdateUnit("player")
    for i = 1, 4 do
        local u = "party" .. i;
        if UnitExists(u) then
            Tracker_UpdateUnit(u)
        end
    end
    if UnitExists("target") then
        Tracker_UpdateUnit("target")
    end
    if focusUnit and UnitExists(focusUnit) then
        Tracker_UpdateUnit(focusUnit)
    end
    if focusUnit and UnitExists(focusUnit .. "target") then
        Tracker_UpdateUnit(focusUnit .. "target")
    end
    for i = 1, 40 do
        local u = "nameplate" .. i;
        if UnitExists(u) then
            Tracker_UpdateUnit(u)
        end
    end
end

local function Tracker_LookupByGUIDOrName(guid, nameKey)
    if guid and Focused_RaidMarkerMap.byGUID[guid] then
        return Focused_RaidMarkerMap.byGUID[guid].index
    end
    if nameKey and Focused_RaidMarkerMap.byName[nameKey] then
        return Focused_RaidMarkerMap.byName[nameKey].index
    end
    return nil
end

if C_Timer and not Focused_RaidMarkerMap._cleanupTicker then
    Focused_RaidMarkerMap._cleanupTicker = C_Timer.NewTicker(60, function()
        local cutoff = Now() - 300
        for g, e in pairs(Focused_RaidMarkerMap.byGUID) do
            if (e.lastSeen or 0) < cutoff then
                Focused_RaidMarkerMap.byGUID[g] = nil
            end
        end
        for n, e in pairs(Focused_RaidMarkerMap.byName) do
            if (e.lastSeen or 0) < cutoff then
                Focused_RaidMarkerMap.byName[n] = nil
            end
        end
    end)
end

local function MarkerIndexVisibleElsewhere(idx, origGuid)
    if not idx then
        return false
    end
    local currentGuidForMarker = Focused_RaidMarkerMap.byMarker[idx]
    if currentGuidForMarker and currentGuidForMarker ~= origGuid then
        return true
    end
    local function check(u)
        if UnitExists(u) then
            local g = UnitGUID(u)
            local i = GetRaidTargetIndex(u)
            if g and i == idx and g ~= origGuid then
                return true
            end
        end
        return false
    end
    for i = 1, 40 do
        if check("raid" .. i) then
            return true
        end
    end
    if check("player") then
        return true
    end
    for i = 1, 4 do
        if check("party" .. i) then
            return true
        end
    end
    if check("target") then
        return true
    end
    for i = 1, 40 do
        if check("nameplate" .. i) then
            return true
        end
    end
    return false
end

local function ValidateAndRedraw_FromTracker()
    if not focusMarkerIcon or not targetMarkerIcon then
        return
    end
    if not focusUnit or not UnitExists(focusUnit) then
        return
    end
    local g = UnitGUID(focusUnit)
    if not (g and focusGUID and g == focusGUID) then
        return
    end
    local fFull, fBase = NormalizeName(focusUnit)
    local fKey = fFull or fBase
    local fIdx = Tracker_LookupByGUIDOrName(g, fKey)
    if fIdx == nil then
        fIdx = GetRaidTargetIndex(focusUnit)
    end
    if markerCacheFocus.index and Focused_RaidMarkerMap.byMarker[markerCacheFocus.index] and
        Focused_RaidMarkerMap.byMarker[markerCacheFocus.index] ~= g then
        fIdx = nil
    end
    ApplyIcon(focusMarkerIcon, fIdx)
    markerCacheFocus.index = fIdx
    local tu = focusUnit .. "target"
    if UnitExists(tu) then
        local tg = UnitGUID(tu)
        local tFull, tBase = NormalizeName(tu)
        local tIdx = Tracker_LookupByGUIDOrName(tg, tFull or tBase) or GetRaidTargetIndex(tu)
        if markerCacheTarget.index and Focused_RaidMarkerMap.byMarker[markerCacheTarget.index] and
            Focused_RaidMarkerMap.byMarker[markerCacheTarget.index] ~= tg then
            tIdx = nil
        end
        ApplyIcon(targetMarkerIcon, tIdx)
        markerCacheTarget.index = tIdx
    else
        ApplyIcon(targetMarkerIcon, nil)
        markerCacheTarget.index = nil
    end
end

local function UpdateFocus()
    local now = GetTime()
    if not focusMarkerIcon or (now - markerCacheFocus.lastUpdate) < UPDATE_INTERVAL then
        return
    end
    markerCacheFocus.lastUpdate = now

    if not FocusedSettings or not FocusedSettings.ShowRaidMarkers or not focusUnit or not UnitExists(focusUnit) or
        markerCacheFocus.isFrozen then
        return
    end
    local idx = GetRaidTargetIndex(focusUnit)
    if idx ~= markerCacheFocus.index then
        markerCacheFocus.index = idx
        ApplyIcon(focusMarkerIcon, idx)
    end
end

local function UpdateTarget()
    local now = GetTime()
    if not targetMarkerIcon or (now - markerCacheTarget.lastUpdate) < UPDATE_INTERVAL then
        return
    end
    markerCacheTarget.lastUpdate = now

    if not FocusedSettings or not FocusedSettings.ShowRaidMarkers or markerCacheTarget.isFrozen then
        return
    end
    local tu = focusUnit and (focusUnit .. "target") or nil
    local idx = (tu and UnitExists(tu)) and GetRaidTargetIndex(tu) or nil
    if idx ~= markerCacheTarget.index then
        markerCacheTarget.index = idx
        ApplyIcon(targetMarkerIcon, idx)
    end
end

local function HideMarkerIcons()
    if focusMarkerIcon then
        focusMarkerIcon:Hide()
    end
    if targetMarkerIcon then
        targetMarkerIcon:Hide()
    end
    markerCacheFocus.index, markerCacheTarget.index = nil, nil
end

function Focused_RaidMarkers_BurstRefresh()
    local now = GetTime()
    if not focusMarkerIcon or not targetMarkerIcon or (now - lastBurst) < BURST_INTERVAL then
        return
    end
    lastBurst = now
    markerCacheFocus.lastUpdate, markerCacheTarget.lastUpdate = 0, 0
    UpdateFocus();
    UpdateTarget()
end

function Focused_RaidMarkers_OnStaleTick()
    if not (FocusSeen and FocusSeen.stale) or not (markerCacheFocus.isFrozen or markerCacheTarget.isFrozen) then
        return
    end
    if focusGUID and markerCacheFocus.index and MarkerIndexVisibleElsewhere(markerCacheFocus.index, focusGUID) then
        ApplyIcon(focusMarkerIcon, nil);
        markerCacheFocus.index = nil
    end
    if focusGUID and markerCacheTarget.index then
        local targetGuidProxy = Focused_RaidMarkerMap.byMarker[markerCacheTarget.index] or focusGUID
        if MarkerIndexVisibleElsewhere(markerCacheTarget.index, targetGuidProxy) then
            ApplyIcon(targetMarkerIcon, nil);
            markerCacheTarget.index = nil
        end
    end
end
_G.Focused_RaidMarkers_OnStaleTick = Focused_RaidMarkers_OnStaleTick

function M.SetFocusRaidMarker(index)
    if focusUnit and UnitExists(focusUnit) then
        SetRaidTarget(focusUnit, index)
    end
end
_G.Focused_SetFocusRaidMarker = M.SetFocusRaidMarker

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("RAID_TARGET_UPDATE")
eventFrame:RegisterEvent("PLAYER_TARGET_CHANGED")
eventFrame:SetScript("OnEvent", function(self, event)
    Tracker_ScanAllVisible()

    if event == "PLAYER_TARGET_CHANGED" then

        if FocusedSettings and FocusedSettings.EnableAutoTargetMark and not InCombatLockdown() then
            local iconIndex = GetRaidTargetIndex("target")
            local triggerIcon = FocusedSettings.AutoMarkTriggerIcon or 8

            if iconIndex == triggerIcon then

                local helperTarget = focusUnit and (focusUnit .. "target")
                if helperTarget and UnitIsUnit("target", helperTarget) and FocusedSettings.AutoMarkHelperIcon ==
                    triggerIcon then
                    return
                end

                if _G.Focused_SetFocusOnTarget then
                    _G.Focused_SetFocusOnTarget()
                end
            end
        end
    end

    if focusUnit then
        markerCacheFocus.lastUpdate, markerCacheTarget.lastUpdate = 0, 0
        UpdateFocus();
        UpdateTarget()
    end
end)

local function HideBlizzardRaidIcon()
    if FocusFrame and FocusFrame.RaidTargetIcon then
        FocusFrame.RaidTargetIcon:Hide()
    end
end

hooksecurefunc("Focused_CoreUpdate", function()

    if not FocusedSettings or not FocusedSettings.ShowRaidMarkers then
        HideMarkerIcons();
        return
    end
    if focusUnit and UnitExists(focusUnit) then
        if markerCacheFocus.wasStale or markerCacheTarget.wasStale then
            markerCacheFocus.isFrozen, markerCacheTarget.isFrozen = false, false
            markerCacheFocus.wasStale, markerCacheTarget.wasStale = false, false
            ValidateAndRedraw_FromTracker()
        else
            local fIndex = GetRaidTargetIndex(focusUnit)
            ApplyIcon(focusMarkerIcon, fIndex);
            markerCacheFocus.index = fIndex
            Tracker_UpdateUnit(focusUnit)
            local tu = focusUnit .. "target"
            local tIndex = UnitExists(tu) and GetRaidTargetIndex(tu) or nil
            ApplyIcon(targetMarkerIcon, tIndex);
            markerCacheTarget.index = tIndex
            if UnitExists(tu) then
                Tracker_UpdateUnit(tu)
            end
        end
    elseif FocusSeen and FocusSeen.stale then
        markerCacheFocus.isFrozen, markerCacheTarget.isFrozen = true, true
        markerCacheFocus.wasStale, markerCacheTarget.wasStale = true, true
        ApplyIcon(focusMarkerIcon, markerCacheFocus.index)
        ApplyIcon(targetMarkerIcon, markerCacheTarget.index)
    else
        HideMarkerIcons()
    end
    HideBlizzardRaidIcon()
end)

_G.FocusedRaidMarkers = M
