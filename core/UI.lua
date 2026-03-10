local addonName, ns = ...

local CreateFrame = CreateFrame
local UIParent = UIParent
local InCombatLockdown = InCombatLockdown
local C_Timer = C_Timer
local GetTime = GetTime
local UnitExists = UnitExists
local UnitGUID = UnitGUID
local UnitName = UnitName
local UnitHealth = UnitHealth
local UnitHealthMax = UnitHealthMax
local UnitPower = UnitPower
local UnitPowerMax = UnitPowerMax
local UnitIsDeadOrGhost = UnitIsDeadOrGhost
local UnitIsConnected = UnitIsConnected
local UnitThreatSituation = UnitThreatSituation
local UnitClass = UnitClass
local UnitIsUnit = UnitIsUnit
local IsInGroup = IsInGroup
local IsInRaid = IsInRaid
local GetNumGroupMembers = GetNumGroupMembers
local GetRaidRosterInfo = GetRaidRosterInfo
local GetPartyAssignment = GetPartyAssignment
local UnitIsGroupLeader = UnitIsGroupLeader

local Focused_CheckThresholds
local Focused_RenderUI
local Focused_ApplyLayout

local focusFrame = CreateFrame("Frame", "FocusedUIFrame", UIParent, "BackdropTemplate")

focusFrame:SetPoint("CENTER", UIParent, "CENTER", 0, 200)
focusFrame:SetSize(140, 60)
focusFrame:Hide()

focusFrame:SetMovable(true)
focusFrame:EnableMouse(true)
focusFrame:RegisterForDrag("LeftButton")

focusFrame:SetBackdrop({
    bgFile = "Interface\\Buttons\\WHITE8X8",
    edgeFile = nil,
    tile = false,
    tileSize = 16,
    edgeSize = 16,
    insets = {
        left = 4,
        right = 4,
        top = 4,
        bottom = 4
    }
})
focusFrame:SetBackdropColor(0, 0, 0, 0.8)

local Focused_TestState = _G.Focused_TestState

if type(Focused_TestState) ~= "table" then
    Focused_TestState = {
        active = false,
        mode = (type(Focused_TestState) == "number" and Focused_TestState) or 0
    }
end

if type(Focused_TestState.active) ~= "boolean" then
    Focused_TestState.active = false
end
if type(Focused_TestState.mode) ~= "number" then
    Focused_TestState.mode = 0
end

_G.Focused_TestState = Focused_TestState

local TestTicker = nil
local CurrentTestStep = 1
local Original_UpdateAuras = nil

local TEST_CLASS_R, TEST_CLASS_G, TEST_CLASS_B = 1.0, 0.49, 0.04

local Focused_Debug = {
    scanTicks = 0,
    coreUpdates = 0,
    renders = 0,
    markerTicks = 0,
    deferredSyncSecurePos = 0
}
_G.Focused_Debug = Focused_Debug

local function DebugEnabled()
    return FocusedSettings and FocusedSettings.debug == true
end

local function DebugInc(key)
    if not DebugEnabled() then
        return
    end
    local v = Focused_Debug[key]
    if type(v) == "number" then
        Focused_Debug[key] = v + 1
    end
end

local function SetTextIfChanged(fs, text)
    if not fs then
        return
    end
    if fs.__Focused_lastText ~= text then
        fs:SetText(text)
        fs.__Focused_lastText = text
    end
end

local function HideIfShown(f)
    if f and f:IsShown() then
        f:Hide()
    end
end

local function ShowIfHidden(f)
    if f and not f:IsShown() then
        f:Show()
    end
end

local function Focused_ResetUI()

    if TestTicker then
        TestTicker:Cancel()
        TestTicker = nil
    end

    Focused_TestState.active = false
    Focused_TestState.mode = 0
    CurrentTestStep = 1

    lastKnownHealth, lastKnownMaxHealth = 0, 0
    lastKnownPower, lastKnownMaxPower = 0, 0
    lastKnownTargetColor = "|cffffffff"
    lastKnownFocusLevel = nil
    lastBorderState = "NORMAL"
    lastIconState = "NONE"
    lastMessageState = "NORMAL"

    if FocusedAuras and FocusedAuras.ClearAuras then
        FocusedAuras.ClearAuras()
    end

    if _G.focusMarkerIcon then
        _G.focusMarkerIcon:Hide()
    end

    if FocusedLayouts then
        if FocusedLayouts.classic then
            if FocusedLayouts.classic.name then
                FocusedLayouts.classic.name.__Focused_lastText = nil
            end
            if FocusedLayouts.classic.level then
                FocusedLayouts.classic.level.__Focused_lastText = nil
            end
        end
        if FocusedLayouts.modern then
            if FocusedLayouts.modern.name then
                FocusedLayouts.modern.name.__Focused_lastText = nil
            end
            if FocusedLayouts.modern.level then
                FocusedLayouts.modern.level.__Focused_lastText = nil
            end
        end
    end

    if Focused_RenderUI then
        Focused_RenderUI(GetLocalizedText("NONE"), GetLocalizedText("NONE"))
    end

    if Focused_CheckThresholds then
        Focused_CheckThresholds(true)
    end
end

_G.Focused_ResetUI = Focused_ResetUI

local TestScenarios = {{
    descKey = "TEST_SCENARIO_NORMAL",
    health = 10000,
    maxHealth = 10000,
    power = 10000,
    maxPower = 10000,
    threat = 0,
    marker = nil,
    isLeader = true
}, {
    descKey = "TEST_SCENARIO_HEALTH",
    health = 2000,
    maxHealth = 10000, -- 20%
    power = 8000,
    maxPower = 10000,
    threat = 0,
    marker = nil
}, {
    descKey = "TEST_SCENARIO_MANA",
    health = 9000,
    maxHealth = 10000,
    power = 1000,
    maxPower = 10000, -- 10%
    threat = 0,
    marker = nil
}, {
    descKey = "TEST_SCENARIO_AGGRO",
    health = 8000,
    maxHealth = 10000,
    power = 8000,
    maxPower = 10000,
    threat = 3,
    marker = 8
}, {
    descKey = "TEST_SCENARIO_THREAT",
    health = 9000,
    maxHealth = 10000,
    power = 9000,
    maxPower = 10000,
    threat = 1,
    marker = nil
}}

local function SavePosition(self)
    local point, relativeTo, relativePoint, xOfs, yOfs = self:GetPoint()
    if FocusedSettings then
        FocusedSettings.FramePosition = {
            point = point or "CENTER",
            relativeTo = relativeTo and relativeTo:GetName() or "UIParent",
            relativePoint = relativePoint or "CENTER",
            x = xOfs or 0,
            y = yOfs or 0
        }
    end
end

focusFrame:SetScript("OnDragStart", function(self)
    if not FocusedSettings then
        return
    end

    if not FocusedSettings.LockFrame or IsAltKeyDown() then
        self:SetMovable(true)
        self:StartMoving()
    end
end)

focusFrame:SetScript("OnDragStop", function(self)
    self:StopMovingOrSizing()
    if FocusedSettings and FocusedSettings.LockFrame then
        self:SetMovable(false)
    end
    C_Timer.After(0.01, function()
        SavePosition(self)
    end)
end)

C_Timer.After(0.5, function()
    if FocusedSettings and FocusedSettings.FramePosition then
        local pos = FocusedSettings.FramePosition
        focusFrame:ClearAllPoints()
        focusFrame:SetPoint(pos.point, pos.relativeTo or UIParent, pos.relativePoint, pos.x, pos.y)
    end
end)

local lastKnownHealth, lastKnownMaxHealth = 0, 0
local lastKnownPower, lastKnownMaxPower = 0, 0
local lastKnownTargetColor = "|cffffffff"
local lastKnownFocusLevel = nil
local warningFrame = nil
local warningIcon = nil
local borderFrame = nil
local classicOverlayGroup = nil
local classicOverlay1 = nil
local classicOverlay2 = nil
local classicOverlay3 = nil
local lastBorderState = "NORMAL"
local lastIconState = "NONE"
local lastMessageState = "NORMAL"

local function GetThreatState(unit)
    if Focused_IsTestMode() then
        return TestScenarios[CurrentTestStep].threat or 0
    end

    if not UnitExists(unit) then
        return 0
    end
    local _, status = UnitDetailedThreatSituation("player", unit)
    if not status then
        status = UnitThreatSituation("player", unit)
    end
    return status or 0
end

local function PopulateTestAuras()
    local settings = FocusedSettings or {}
    local style = settings.UIStyle or "classic"

    if style == "modern" then

        for i = 1, 6 do
            local btn = _G["FocusedModernAura" .. i]
            if btn then
                btn:Show()
                local icon = _G[btn:GetName() .. "Icon"]
                if icon then
                    icon:SetTexture("Interface\\Icons\\Spell_Holy_WordFortitude")
                end
                local border = _G[btn:GetName() .. "Border"]
                if border then
                    border:Show()
                    border:SetVertexColor(1, 0, 0)
                end
            end
        end
    else

        for i = 1, 12 do
            local buff = _G["FocusedClassicBuff" .. i]
            if buff then
                buff:Show()
                local icon = _G[buff:GetName() .. "Icon"]
                if icon then
                    icon:SetTexture("Interface\\Icons\\Spell_Holy_WordFortitude")
                end
            end
        end

        for i = 1, 12 do
            local debuff = _G["FocusedClassicDebuff" .. i]
            if debuff then
                debuff:Show()
                local icon = _G[debuff:GetName() .. "Icon"]
                if icon then
                    icon:SetTexture("Interface\\Icons\\Spell_Shadow_ShadowWordPain")
                end
                local border = _G[debuff:GetName() .. "Border"]
                if border then
                    border:Show()
                    border:SetVertexColor(1, 0, 0)
                end
            end
        end

        if FocusedLayouts and FocusedLayouts.EnforceCrowding then
            FocusedLayouts:EnforceCrowding()
        end
    end
end

local function RunTestCycle()
    CurrentTestStep = CurrentTestStep + 1
    if CurrentTestStep > #TestScenarios then
        CurrentTestStep = 1
    end

    if Focused_RenderUI then
        Focused_RenderUI("Test Unit", "Test Target")
    end
    if Focused_CheckThresholds then
        Focused_CheckThresholds(true)
    end

    PopulateTestAuras()
end

function Focused_CycleTestMode()

    if type(Focused_TestState) ~= "table" then
        Focused_TestState = {
            active = false,
            mode = (type(Focused_TestState) == "number" and Focused_TestState) or 0
        }
        _G.Focused_TestState = Focused_TestState
    end
    if type(Focused_TestState.mode) ~= "number" then
        Focused_TestState.mode = 0
    end
    if type(Focused_TestState.active) ~= "boolean" then
        Focused_TestState.active = false
    end

    local mode = Focused_TestState.mode + 1
    if mode > 2 then
        mode = 0
    end

    if mode == 0 then
        Focused_StopTestMode()
        return 0
    end

    Focused_TestState.mode = mode
    Focused_TestState.active = true
    _G.Focused_TestState = Focused_TestState

    if _G.FocusedAuras and _G.FocusedAuras.UpdateAuras then
        if not Original_UpdateAuras then
            Original_UpdateAuras = _G.FocusedAuras.UpdateAuras
        end

        _G.FocusedAuras.UpdateAuras = function()
            PopulateTestAuras()
        end
    end

    if mode == 1 then

        if TestTicker then
            TestTicker:Cancel();
            TestTicker = nil
        end
        CurrentTestStep = 1

        if _G.FocusedUIFrame then
            _G.FocusedUIFrame:Show()
            _G.FocusedUIFrame:SetAlpha(1)
        end

        if Focused_RenderUI then
            Focused_RenderUI("Test Unit", "Test Target")
        end

        PopulateTestAuras()

        if Focused_CheckThresholds then
            Focused_CheckThresholds(true)
        end

        return 1
    end

    if _G.FocusedUIFrame then
        _G.FocusedUIFrame:Show()
        _G.FocusedUIFrame:SetAlpha(1)
    end

    if TestTicker then
        TestTicker:Cancel();
        TestTicker = nil
    end

    PopulateTestAuras()

    if C_Timer and C_Timer.NewTicker then
        TestTicker = C_Timer.NewTicker(3, RunTestCycle)
    end
    RunTestCycle()

    return 2
end
_G.Focused_CycleTestMode = Focused_CycleTestMode

function Focused_IsTestMode()
    if type(Focused_TestState) == "number" then
        return Focused_TestState > 0
    end
    if type(Focused_TestState) == "table" then
        return (Focused_TestState.mode or 0) > 0 or Focused_TestState.active == true
    end
    return false
end
_G.Focused_IsTestMode = Focused_IsTestMode

function Focused_StopTestMode()
    if not Focused_IsTestMode() then
        return
    end

    if Original_UpdateAuras and _G.FocusedAuras then
        _G.FocusedAuras.UpdateAuras = Original_UpdateAuras
        Original_UpdateAuras = nil

        if _G.focusUnit then
            _G.FocusedAuras.UpdateAuras(_G.focusUnit)
        else
            _G.FocusedAuras.ClearAuras()
        end
    end

    if type(Focused_TestState) ~= "table" then
        Focused_TestState = {
            active = false,
            mode = 0
        }
        _G.Focused_TestState = Focused_TestState
    end

    Focused_TestState.active = false
    Focused_TestState.mode = 0

    if TestTicker then
        TestTicker:Cancel()
        TestTicker = nil
    end

    if type(Focused_ResetUI) == "function" then
        Focused_ResetUI()
    else
        if type(Focused_ClearAuras) == "function" then
            Focused_ClearAuras()
        end
        if type(Focused_RenderUI) == "function" then
            Focused_RenderUI("NONE")
        end
    end
end

_G.Focused_StopTestMode = Focused_StopTestMode

function Focused_ApplyClickThrough()
    if FocusedSettings then
        if FocusedSettings.ClickThrough then
            FocusedUIFrame:EnableMouse(false)
        else
            FocusedUIFrame:EnableMouse(true)
        end
    end
end
_G.Focused_ApplyClickThrough = Focused_ApplyClickThrough
function Focused_ApplyLockFrame()
    if FocusedSettings then
        if FocusedSettings.LockFrame then
            FocusedUIFrame:SetMovable(false)
        else
            FocusedUIFrame:SetMovable(true)
        end
    end
end
_G.Focused_ApplyLockFrame = Focused_ApplyLockFrame
function Focused_ApplyFrameScale(scale)
    if not focusFrame then
        return
    end
    scale = scale or (FocusedSettings and FocusedSettings.FrameScale) or 1.0
    focusFrame:SetScale(scale)
end
_G.Focused_ApplyFrameScale = Focused_ApplyFrameScale
Focused_CheckThresholds = function(force)
    if not FocusedSettings then
        return
    end

    local frame = _G.FocusedUIFrame
    if not frame then
        return
    end

    if not warningFrame then
        warningFrame = CreateFrame("Frame", nil, frame)
        warningFrame:SetFrameLevel(frame:GetFrameLevel() + 10)
        warningFrame:SetSize(60, 60)
        warningFrame:Hide()

        warningIcon = warningFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
        local fontPath = GameFontNormal:GetFont()
        warningIcon:SetFont(fontPath, 45, "THICKOUTLINE")
        warningIcon:SetText("!")
        warningIcon:SetTextColor(1, 0.82, 0, 1)
        warningIcon:SetShadowColor(0, 0, 0, 1)
        warningIcon:SetShadowOffset(2, -2)
        warningIcon:SetPoint("CENTER", warningFrame, "CENTER", 0, 0)
    end

    if not borderFrame then
        borderFrame = CreateFrame("Frame", nil, frame, "BackdropTemplate")
        borderFrame:SetFrameLevel(frame:GetFrameLevel() + 2)
        borderFrame:SetAllPoints(frame)
        borderFrame:SetBackdrop({
            bgFile = nil,
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = false,
            tileSize = 16,
            edgeSize = 16,
            insets = {
                left = 5,
                right = 5,
                top = 5,
                bottom = 5
            }
        })
        borderFrame:Hide()
    end

    if not classicOverlayGroup then
        classicOverlayGroup = CreateFrame("Frame", nil, frame)
        classicOverlayGroup:SetAllPoints(frame)

        classicOverlay1 = classicOverlayGroup:CreateTexture(nil, "OVERLAY")
        classicOverlay1:SetBlendMode("ADD")
        classicOverlay2 = classicOverlayGroup:CreateTexture(nil, "OVERLAY")
        classicOverlay2:SetBlendMode("ADD")
        classicOverlay3 = classicOverlayGroup:CreateTexture(nil, "OVERLAY")
        classicOverlay3:SetBlendMode("ADD")

        classicOverlayGroup:Hide()
    end

    local isModern = (FocusedSettings.UIStyle == "modern")
    local portrait = nil

    if isModern and FocusedLayouts and FocusedLayouts.modern then
        portrait = FocusedLayouts.modern.portrait
    elseif FocusedLayouts and FocusedLayouts.classic then
        portrait = FocusedLayouts.classic.portrait
    end

    warningFrame:ClearAllPoints()

    if portrait and portrait:IsShown() and portrait:GetParent() then
        if warningFrame:GetParent() ~= portrait:GetParent() then
            warningFrame:SetParent(portrait:GetParent())
            warningFrame:SetFrameLevel(portrait:GetParent():GetFrameLevel() + 10)
        end
        warningFrame:SetPoint("CENTER", portrait, "CENTER", -1, -2)
    else
        if warningFrame:GetParent() ~= frame then
            warningFrame:SetParent(frame)
            warningFrame:SetFrameLevel(frame:GetFrameLevel() + 10)
        end
        warningFrame:SetPoint("CENTER", frame, "CENTER", 0, 0)
    end

    local borderState = "NORMAL"
    local iconState = "NONE"
    local userBgAlpha = FocusedSettings.BackgroundOpacity or 0.8

    local tHP, tMaxHP, tPow, tMaxPow, tThreat = 1, 1, 1, 1, 0
    local pType = 0

    if Focused_IsTestMode() then
        local data = TestScenarios[CurrentTestStep]
        tHP, tMaxHP = data.health, data.maxHealth
        tPow, tMaxPow = data.power, data.maxPower
        tThreat = GetThreatState("test")
    elseif focusUnit and UnitExists(focusUnit) and not UnitIsDeadOrGhost(focusUnit) then
        tHP, tMaxHP = UnitHealth(focusUnit), UnitHealthMax(focusUnit)
        tPow, tMaxPow = UnitPower(focusUnit), UnitPowerMax(focusUnit)
        pType = UnitPowerType(focusUnit)
        tThreat = GetThreatState(focusUnit)
    else

    end

    if Focused_IsTestMode() or (focusUnit and UnitExists(focusUnit) and not UnitIsDeadOrGhost(focusUnit)) then
        local hPct = (tMaxHP > 0) and (tHP / tMaxHP) or 1
        local mPct = (tMaxPow > 0) and (tPow / tMaxPow) or 1

        local hThreshold = FocusedSettings.HealthWarningThreshold or 0.25
        local mThreshold = FocusedSettings.ManaWarningThreshold or 0.20
        local warnHealth = (FocusedSettings.HealthWarningEnabled ~= false)
        local warnMana = (FocusedSettings.ManaWarningEnabled ~= false)

        local warnThreat = (FocusedSettings.ThreatWarningEnabled == true)

        if warnThreat and tThreat >= 2 then
            borderState = "AGGRO"
            iconState = "AGGRO"

        elseif warnThreat and tThreat == 1 then
            borderState = "THREAT_WARN"
        end

        if hPct <= hThreshold then
            if iconState == "NONE" and FocusedSettings.WarningIconEnabled then
                iconState = "HEALTH"
            end
            if borderState == "NORMAL" and warnHealth then
                borderState = "HEALTH"
            end
        end

        if pType == 0 and mPct <= mThreshold then
            if iconState == "NONE" and FocusedSettings.WarningIconEnabled then
                iconState = "MANA"
            end
            if borderState == "NORMAL" and warnMana then
                borderState = "MANA"
            end
        end
    end

    if force or borderState ~= lastBorderState or iconState ~= lastIconState then
        lastBorderState = borderState
        lastIconState = iconState

        if FocusedSettings.TextAlertsEnabled and borderState ~= "NORMAL" then
            local msg = nil
            local color = ChatTypeInfo["RAID_WARNING"]

            if borderState == "AGGRO" then
                msg = GetLocalizedText("ALERT_AGGRO")
            elseif borderState == "THREAT_WARN" then
                msg = GetLocalizedText("ALERT_THREAT")
                color = {
                    r = 1,
                    g = 1,
                    b = 0
                }
            elseif borderState == "HEALTH" then
                msg = GetLocalizedText("ALERT_HEALTH")
            elseif borderState == "MANA" then
                msg = GetLocalizedText("ALERT_MANA")
                color = {
                    r = 0.5,
                    g = 0.5,
                    b = 1
                }
            end

            if msg and (borderState ~= lastMessageState) then
                RaidNotice_AddMessage(RaidWarningFrame, msg, color)
            end
        end
        lastMessageState = borderState

        if UIFrameFlashStop then
            UIFrameFlashStop(warningFrame)
        end
        if UIFrameFlashStop then
            UIFrameFlashStop(borderFrame)
        end
        if UIFrameFlashStop then
            UIFrameFlashStop(classicOverlayGroup)
        end

        warningFrame:Hide()
        borderFrame:Hide()
        classicOverlayGroup:Hide()

        borderFrame:SetAlpha(1.0)
        classicOverlayGroup:SetAlpha(1.0)
        frame:SetAlpha(1.0)

        if isModern then
            frame:SetBackdropColor(0, 0, 0, userBgAlpha)
        end

        local r, g, b = 1, 1, 1
        local shouldPulse = false
        local showBorder = false

        if borderState == "AGGRO" then
            r, g, b = 1.0, 0.7, 0.0
            shouldPulse = true
            showBorder = true
        elseif borderState == "THREAT_WARN" then
            r, g, b = 1.0, 1.0, 0.0
            shouldPulse = false
            showBorder = true
        elseif borderState == "HEALTH" then
            r, g, b = 1.0, 0.0, 0.0
            shouldPulse = FocusedSettings.BorderFlashEnabled
            showBorder = true
        elseif borderState == "MANA" then
            r, g, b = 0.0, 0.0, 1.0
            shouldPulse = FocusedSettings.BorderFlashEnabled
            showBorder = true
        end

        if showBorder then
            if isModern then
                borderFrame:SetBackdropBorderColor(r, g, b, 1)
                borderFrame:Show()
                if shouldPulse and UIFrameFlash then
                    local speed = FocusedSettings.FlashSpeed or 1.0
                    UIFrameFlash(borderFrame, speed, speed, -1, true, 0, 0)
                end
            else
                local source = FocusedLayouts and FocusedLayouts.classic and FocusedLayouts.classic.backdrop
                if source then
                    if classicOverlayGroup:GetParent() ~= source:GetParent() then
                        classicOverlayGroup:SetParent(source:GetParent())
                        classicOverlayGroup:SetFrameLevel(source:GetParent():GetFrameLevel() + 2)
                    end

                    local tex, coords = source:GetTexture(), {source:GetTexCoord()}

                    classicOverlay1:SetTexture(tex);
                    classicOverlay1:SetTexCoord(unpack(coords))
                    classicOverlay1:ClearAllPoints();
                    classicOverlay1:SetAllPoints(source)
                    classicOverlay1:SetVertexColor(r, g, b, 1.0)

                    classicOverlay2:SetTexture(tex);
                    classicOverlay2:SetTexCoord(unpack(coords))
                    classicOverlay2:ClearAllPoints()
                    classicOverlay2:SetPoint("TOPLEFT", source, "TOPLEFT", -1, 1)
                    classicOverlay2:SetPoint("BOTTOMRIGHT", source, "BOTTOMRIGHT", 1, -1)
                    classicOverlay2:SetVertexColor(r, g, b, 1.0)

                    classicOverlay3:SetTexture(tex);
                    classicOverlay3:SetTexCoord(unpack(coords))
                    classicOverlay3:ClearAllPoints()
                    classicOverlay3:SetPoint("TOPLEFT", source, "TOPLEFT", -2, 2)
                    classicOverlay3:SetPoint("BOTTOMRIGHT", source, "BOTTOMRIGHT", 2, -2)
                    classicOverlay3:SetVertexColor(r, g, b, 1.0)

                    classicOverlayGroup:Show()

                    if shouldPulse and UIFrameFlash then
                        local speed = FocusedSettings.FlashSpeed or 1.0
                        UIFrameFlash(classicOverlayGroup, speed, speed, -1, true, 0, 0)
                    end
                end
            end
        else
            if isModern then
                borderFrame:Hide()
            else
                classicOverlayGroup:Hide()
            end
        end
        if iconState ~= "NONE" and FocusedSettings.WarningIconEnabled then
            local ir, ig, ib = 1, 1, 1
            local iconPulse = false

            if iconState == "AGGRO" then
                ir, ig, ib = 1.0, 0.8, 0.0
                iconPulse = true
            elseif iconState == "HEALTH" then
                ir, ig, ib = 1.0, 0.0, 0.0
                iconPulse = FocusedSettings.WarningFlashEnabled
            elseif iconState == "MANA" then
                ir, ig, ib = 0.0, 0.0, 1.0
                iconPulse = FocusedSettings.WarningFlashEnabled
            end

            warningIcon:SetTextColor(ir, ig, ib, 1)
            warningFrame:Show()

            if iconPulse and UIFrameFlash then
                local speed = FocusedSettings.FlashSpeed or 1.0
                UIFrameFlash(warningFrame, speed, speed, -1, true, 0, 0)
            end
        else
            warningFrame:Hide()
        end
    end
end
_G.Focused_CheckThresholds = Focused_CheckThresholds

local function ApplySecureAttributes(btn, macroText, unitID)
    if InCombatLockdown() then
        return
    end
    if not btn then
        return
    end

    btn:SetAttribute("unit", unitID)

    local mod = FocusedSettings and FocusedSettings.TargetingClickModifier or "NONE"

    local function ClearIfMacro(attr)
        local v = btn:GetAttribute(attr)
        if v == "macro" then
            btn:SetAttribute(attr, nil)
            btn:SetAttribute(attr:gsub("type", "macrotext"), nil)
        end
    end

    ClearIfMacro("type")
    ClearIfMacro("type1")
    ClearIfMacro("shift-type1")
    ClearIfMacro("alt-type1")
    ClearIfMacro("ctrl-type1")

    if mod == "DISABLED" then
        return
    end

    if mod == "NONE" then
        btn:SetAttribute("type", "macro")
        btn:SetAttribute("macrotext", macroText)
    else
        local prefix = ""
        if mod == "SHIFT" then
            prefix = "shift-"
        elseif mod == "ALT" then
            prefix = "alt-"
        elseif mod == "CTRL" then
            prefix = "ctrl-"
        end
        btn:SetAttribute(prefix .. "type1", "macro")
        btn:SetAttribute(prefix .. "macrotext1", macroText)
    end
end

local function ApplySettingsClickBlock(btn)
    if InCombatLockdown() then
        return
    end
    if not btn then
        return
    end

    local mod = FocusedSettings and FocusedSettings.SettingsClickModifier or "NONE"
    if mod == "DISABLED" then

        local candidates = {"type2", "shift-type2", "alt-type2", "ctrl-type2"}
        for _, attr in ipairs(candidates) do
            local v = btn:GetAttribute(attr)
            if v == "macro" then
                btn:SetAttribute(attr, nil)
                btn:SetAttribute(attr:gsub("type", "macrotext"), nil)
            end
        end
        return
    end

    local prefix = ""
    if mod == "SHIFT" then
        prefix = "shift-"
    elseif mod == "ALT" then
        prefix = "alt-"
    elseif mod == "CTRL" then
        prefix = "ctrl-"
    end

    local typeAttr = (mod == "NONE") and "type2" or (prefix .. "type2")
    local macroAttr = (mod == "NONE") and "macrotext2" or (prefix .. "macrotext2")

    local candidates = {"type2", "shift-type2", "alt-type2", "ctrl-type2"}
    for _, attr in ipairs(candidates) do
        if attr ~= typeAttr then
            local v = btn:GetAttribute(attr)
            if v == "macro" then
                btn:SetAttribute(attr, nil)
                btn:SetAttribute(attr:gsub("type", "macrotext"), nil)
            end
        end
    end

    btn:SetAttribute(typeAttr, "macro")
    btn:SetAttribute(macroAttr, "/stopmacro")
end

local __Focused_lastSettingsMod = nil
local function MaybeRefreshSettingsClickBlock()
    local mod = FocusedSettings and FocusedSettings.SettingsClickModifier or "NONE"
    if mod == __Focused_lastSettingsMod then
        return
    end
    __Focused_lastSettingsMod = mod
    ApplySettingsClickBlock(_G.FC_Target)
    ApplySettingsClickBlock(_G.FC_Focus_Zone)
    ApplySettingsClickBlock(_G.FC_TargetOfFocus)
end

local function ClearSetFocusOverrides(btn)
    if not btn then
        return
    end

    local mt1 = btn:GetAttribute("macrotext1")
    local t1 = btn:GetAttribute("type1")
    if t1 == "macro" and mt1 and mt1:find("/click FocusedSetFocus", 1, true) then
        btn:SetAttribute("type1", nil)
        btn:SetAttribute("macrotext1", nil)
    end

    local mt2 = btn:GetAttribute("macrotext2")
    local t2 = btn:GetAttribute("type2")
    if t2 == "macro" and mt2 and mt2:find("/click FocusedSetFocus", 1, true) then
        btn:SetAttribute("type2", nil)
        btn:SetAttribute("macrotext2", nil)
    end

    local mt = btn:GetAttribute("macrotext")
    local t = btn:GetAttribute("type")
    if t == "macro" and mt and mt:find("/click FocusedSetFocus", 1, true) then
        btn:SetAttribute("type", nil)
        btn:SetAttribute("macrotext", nil)
    end
end

local function Focused_ShouldWarnCliqueUnstableFocus()
    if not _G.Clique then
        return false
    end
    if not focusGUID then
        return false
    end
    if focusName == GetLocalizedText("NONE") or focusName == GetLocalizedText("INVALID_LOST") then
        return false
    end
    if type(Focused_FindUnitByGUID) ~= "function" then
        return false
    end
    local stable = Focused_FindUnitByGUID(focusGUID)

    return stable == nil
end

local function SetTooltipTargetFocus(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("|cffffcc00" .. GetLocalizedText("TOOLTIP_TARGET_FOCUS") .. "|r", 1, 1, 1)
    GameTooltip:AddLine("|cffeda55f" .. GetLocalizedText("TOOLTIP_RIGHT_CLICK_OPTIONS") .. "|r", 0.8, 0.8, 0.8)
    if Focused_ShouldWarnCliqueUnstableFocus() then
        GameTooltip:AddLine(GetLocalizedText("WARN_CLIQUE_UNSTABLE"), 0.8, 0.8, 0.8, true)
    end
    GameTooltip:Show()
end

local function SetTooltipTargetToF(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText("|cffffcc00" .. GetLocalizedText("TOOLTIP_TARGET_TOF") .. "|r", 1, 1, 1)
    GameTooltip:AddLine("|cffeda55f" .. GetLocalizedText("TOOLTIP_RIGHT_CLICK_OPTIONS") .. "|r", 0.8, 0.8, 0.8)
    if Focused_ShouldWarnCliqueUnstableFocus() then
        GameTooltip:AddLine(GetLocalizedText("WARN_CLIQUE_UNSTABLE"), 0.8, 0.8, 0.8, true)
    end
    GameTooltip:Show()
end

local Focused_NoFocusActive

local function SetTooltipSetFocus(self)
    if not Focused_NoFocusActive() then
        SetTooltipTargetFocus(self)
        return
    end
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(GetLocalizedText("TOOLTIP_SETFOCUS_HEADER"), 1, 1, 1)
    GameTooltip:AddLine(GetLocalizedText("TOOLTIP_SETFOCUS_LINE1"), 0.8, 0.8, 0.8)
    if _G.Clique and Focused_NoFocusActive() then

        GameTooltip:AddLine(GetLocalizedText("WARN_CLIQUE_BINDING"), 0.8, 0.8, 0.8, true)
    end
    GameTooltip:Show()
end

local function SetTooltipClearFocus(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(GetLocalizedText("TOOLTIP_CLEAR_FOCUS"), 1, 1, 1)
    GameTooltip:Show()
end

Focused_NoFocusActive = function()
    if Focused_TestState and Focused_TestState.active then
        return false
    end
    return not focusGUID or focusGUID == "" or focusGUID == "NONE"
end

local function ApplyGenericTypeModifierBlocks(btn)
    if not btn then
        return
    end
    local stop = "/stopmacro"

    btn:SetAttribute("shift-type", "macro")
    btn:SetAttribute("shift-macrotext", stop)
    btn:SetAttribute("alt-type", "macro")
    btn:SetAttribute("alt-macrotext", stop)
    btn:SetAttribute("ctrl-type", "macro")
    btn:SetAttribute("ctrl-macrotext", stop)

    if not btn:GetAttribute("shift-type1") then
        btn:SetAttribute("shift-type1", "macro")
        btn:SetAttribute("shift-macrotext1", stop)
    end
    if not btn:GetAttribute("alt-type1") then
        btn:SetAttribute("alt-type1", "macro")
        btn:SetAttribute("alt-macrotext1", stop)
    end
    if not btn:GetAttribute("ctrl-type1") then
        btn:SetAttribute("ctrl-type1", "macro")
        btn:SetAttribute("ctrl-macrotext1", stop)
    end
end

local function Focused_OnClickClearFocus()
    if InCombatLockdown() then
        print("|cffff0000[Focused]|r " .. GetLocalizedText("CANNOT_CLEAR_FOCUS_COMBAT"))
        return
    end
    if type(Focused_ClearData) == "function" then
        Focused_ClearData()
    end
    if type(Focused_ResetUI) == "function" then
        Focused_ResetUI()
    else
        if type(Focused_ClearAuras) == "function" then
            Focused_ClearAuras()
        end
        if type(Focused_RenderUI) == "function" then
            Focused_RenderUI("NONE")
        end
    end
end

local function Focused_OnClickSetFocus()
    if type(Focused_SetFocusOnTarget) == "function" then
        Focused_SetFocusOnTarget()
    else
        print("|cffff0000[Focused]|r Error: SetFocus function not found!")
    end
end

local function Focused_OnMouseDownSetFocus(self)
    local icon = _G.FocusedSetFocusIcon
    if icon then
        icon:SetPoint("CENTER", self, "CENTER", -1, -1)
    end
end

local function Focused_OnMouseUpSetFocus(self)
    local icon = _G.FocusedSetFocusIcon
    if icon then
        icon:SetPoint("CENTER", self, "CENTER", 0, 0)
    end
end

local function Focused_OnLeaveHideTooltip()
    GameTooltip:Hide()
end

local function SetupSecureButtons(btn)
    btn:RegisterForClicks("AnyUp")
    btn:RegisterForDrag("LeftButton")

    ClickCastFrames = ClickCastFrames or {}
    ClickCastFrames[btn] = true

    btn:SetScript("OnDragStart", function(self)
        if IsAltKeyDown() then
            focusFrame:SetMovable(true)
            focusFrame:StartMoving()
        end
    end)

    btn:SetScript("OnDragStop", function(self)
        focusFrame:StopMovingOrSizing()
        if FocusedSettings and FocusedSettings.LockFrame then
            focusFrame:SetMovable(false)
        end
        C_Timer.After(0.01, function()
            SavePosition(focusFrame)
        end)
    end)

    btn:SetScript("PostClick", function(self, button, down)

        if down then
            return
        end

        if button == "RightButton" and not InCombatLockdown() then
            local reqMod = FocusedSettings and FocusedSettings.SettingsClickModifier or "NONE"
            local allowed = false

            if reqMod == "NONE" then
                allowed = true
            elseif reqMod == "SHIFT" then
                allowed = IsShiftKeyDown()
            elseif reqMod == "ALT" then
                allowed = IsAltKeyDown()
            elseif reqMod == "CTRL" then
                allowed = IsControlKeyDown()
            end

            if allowed and FocusedOptions and FocusedOptions.ToggleSettingsMenu then
                FocusedOptions:ToggleSettingsMenu("cursor", 0, 0)
            end
        end
    end)

    ApplySettingsClickBlock(btn)
end

local targetFocusButton = CreateFrame("Button", "FC_Target", focusFrame, "SecureActionButtonTemplate")
targetFocusButton:SetSize(60, 60)
targetFocusButton:SetText(nil)
targetFocusButton:SetAlpha(0)
targetFocusButton:SetFrameLevel(100)
targetFocusButton:SetScript("OnEnter", SetTooltipTargetFocus)
targetFocusButton:SetScript("OnLeave", GameTooltip_Hide)
SetupSecureButtons(targetFocusButton)
_G.FC_Target = targetFocusButton

local fcFocusZone = CreateFrame("Button", "FC_Focus_Zone", focusFrame, "SecureActionButtonTemplate")
fcFocusZone:SetAlpha(0)
fcFocusZone:SetFrameLevel(100)
fcFocusZone:SetScript("OnEnter", SetTooltipTargetFocus)
fcFocusZone:SetScript("OnLeave", GameTooltip_Hide)
SetupSecureButtons(fcFocusZone)
_G.FC_Focus_Zone = fcFocusZone

local fcTofBtn = CreateFrame("Button", "FC_TargetOfFocus", focusFrame, "SecureActionButtonTemplate")
fcTofBtn:SetAlpha(0)
fcTofBtn:SetFrameLevel(100)
fcTofBtn:SetScript("OnEnter", SetTooltipTargetToF)
fcTofBtn:SetScript("OnLeave", GameTooltip_Hide)
SetupSecureButtons(fcTofBtn)
_G.FC_TargetOfFocus = fcTofBtn

local pendingSyncSecurePos = false

local needsSyncSecurePos = false
local function SyncSecureButtonPositions()
    if InCombatLockdown() then
        needsSyncSecurePos = true
        DebugInc("deferredSyncSecurePos")
        if not focusFrame.__Focused_syncCombatHooked then
            focusFrame.__Focused_syncCombatHooked = true
            focusFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        end
        return
    end

    if FocusedSettings then
        if FocusedSettings.EnableBarTargeting == nil then
            FocusedSettings.EnableBarTargeting = true
        end
        if FocusedSettings.EnableToFTargeting == nil then
            FocusedSettings.EnableToFTargeting = true
        end
    end

    local style = (FocusedSettings and FocusedSettings.UIStyle) or "classic"
    local frame = _G.FocusedUIFrame
    if not frame then
        return
    end

    if style == "modern" and FocusedLayouts and FocusedLayouts.modern then
        local m = FocusedLayouts.modern

        if FocusedSettings and FocusedSettings.EnableBarTargeting then
            fcFocusZone:ClearAllPoints()
            fcFocusZone:SetParent(frame)
            if FocusedSettings.ModernLayoutFlipped then
                fcFocusZone:SetPoint("TOPLEFT", frame, "TOPLEFT", 37, -10)
                fcFocusZone:SetSize(118, 50)
            else
                fcFocusZone:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -37, -10)
                fcFocusZone:SetSize(118, 50)
            end
            fcFocusZone:Show()
        else
            fcFocusZone:Hide()
        end

        if FocusedSettings and FocusedSettings.EnableToFTargeting then
            fcTofBtn:ClearAllPoints()
            fcTofBtn:SetParent(frame)
            if m.targetHealthBar and m.targetHealthBar:IsShown() then
                local width = 118
                local height = 35
                if FocusedSettings.ModernLayoutFlipped then
                    fcTofBtn:SetPoint("TOPLEFT", frame, "TOPLEFT", 37, -60)
                else
                    fcTofBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -37, -62)
                end
                fcTofBtn:SetSize(width, height)
                fcTofBtn:Show()
            else
                fcTofBtn:Hide()
            end
        else
            fcTofBtn:Hide()
        end

    elseif style == "classic" then
        local c = FocusedLayouts.classic

        if FocusedSettings and FocusedSettings.EnableBarTargeting then
            fcFocusZone:ClearAllPoints()
            fcFocusZone:SetParent(frame)
            if FocusedSettings.ClassicLayoutFlipped then
                fcFocusZone:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -5, -20)
            else
                fcFocusZone:SetPoint("TOPLEFT", frame, "TOPLEFT", 5, -20)
            end
            fcFocusZone:SetSize(125, 50)
            fcFocusZone:Show()
        else
            fcFocusZone:Hide()
        end

        if FocusedSettings and FocusedSettings.EnableToFTargeting then
            fcTofBtn:ClearAllPoints()
            fcTofBtn:SetParent(frame)
            if c.targetFrame and c.targetFrame:IsShown() then
                if FocusedSettings.ClassicLayoutFlipped then
                    fcTofBtn:SetPoint("TOPRIGHT", frame, "TOPRIGHT", -100, -65)
                else
                    fcTofBtn:SetPoint("TOPLEFT", frame, "TOPLEFT", 100, -65)
                end
                fcTofBtn:SetSize(111.6, 54)
                fcTofBtn:Show()
            else
                fcTofBtn:Hide()
            end
        else
            fcTofBtn:Hide()
        end
    end
end

focusFrame:SetScript("OnShow", function()
    if not pendingSyncSecurePos then
        pendingSyncSecurePos = true
        C_Timer.After(0.1, function()
            pendingSyncSecurePos = false
            SyncSecureButtonPositions()
        end)
    end
end)
focusFrame:SetScript("OnSizeChanged", function()
    if not pendingSyncSecurePos then
        pendingSyncSecurePos = true
        C_Timer.After(0.1, function()
            pendingSyncSecurePos = false
            SyncSecureButtonPositions()
        end)
    end
end)

focusFrame:SetScript("OnEvent", function(self, event)
    if event == "PLAYER_REGEN_ENABLED" then
        self:UnregisterEvent("PLAYER_REGEN_ENABLED")
        self.__Focused_syncCombatHooked = false
        if needsSyncSecurePos then
            needsSyncSecurePos = false

            if not pendingSyncSecurePos then
                pendingSyncSecurePos = true
                C_Timer.After(0.1, function()
                    pendingSyncSecurePos = false
                    SyncSecureButtonPositions()
                end)
            end
        end
    end
end)

local function GetSecureUnitID(u)
    if not u then
        return nil
    end
    if u == "player" or u == "target" or u == "pet" or u == "focus" then
        return u
    end
    if u:match("^party%d+$") or u:match("^raid%d+$") or u:match("^arena%d+$") or u:match("^boss%d+$") then
        return u
    end
    return nil
end

Focused_RenderUI = function(focusNameParam, targetName)
    DebugInc("renders")

    if Focused_IsTestMode() then
        local data = TestScenarios[CurrentTestStep]

        focusNameParam = (data.descKey and GetLocalizedText(data.descKey)) or data.desc or
                             GetLocalizedText("TEST_UNIT_NAME")
        targetName = GetLocalizedText("TEST_TARGET_NAME")

        if FocusSeen then
            FocusSeen.lastHealth = data.health
            FocusSeen.lastHealthMax = data.maxHealth
            FocusSeen.lastPower = data.power
            FocusSeen.lastPowerMax = data.maxPower

            FocusSeen.isLeader = data.isLeader or false

            if not FocusSeen.classColor then
                FocusSeen.classColor = {
                    r = TEST_CLASS_R,
                    g = TEST_CLASS_G,
                    b = TEST_CLASS_B
                }
            else
                local cc = FocusSeen.classColor
                cc.r, cc.g, cc.b = TEST_CLASS_R, TEST_CLASS_G, TEST_CLASS_B
            end
            FocusSeen.stale = false
        end

        if _G.focusMarkerIcon then
            if data.marker then
                SetRaidTargetIconTexture(_G.focusMarkerIcon, data.marker)
                _G.focusMarkerIcon:Show()
            else
                _G.focusMarkerIcon:Hide()
            end
        end

        if FocusedSettings then
            local portrait = nil
            if FocusedSettings.UIStyle == "modern" and FocusedLayouts and FocusedLayouts.modern then
                portrait = FocusedLayouts.modern.portrait
            elseif FocusedLayouts and FocusedLayouts.classic then
                portrait = FocusedLayouts.classic.portrait
            end

            if portrait then
                if not focusUnit or not UnitExists(focusUnit) then
                    portrait:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
                    portrait:SetTexCoord(0.07, 0.93, 0.07, 0.93)
                end
            end
        end
    end

    local layout = (FocusedSettings and FocusedSettings.UIStyle) or "classic"
    local focusColor = (FocusSeen and FocusSeen.classColor) or nil
    local isStale = (FocusSeen and FocusSeen.stale) or false

    local btn = _G.FocusedSetFocus
    local icon = _G.FocusedSetFocusIcon
    if not btn or not icon then
        return
    end

    local hasRealFocus =
        (focusName and focusName ~= "" and focusName ~= GetLocalizedText("INVALID_LOST") and focusName ~=
            GetLocalizedText("NONE"))
    local shouldRenderActive = Focused_IsTestMode() or hasRealFocus

    if shouldRenderActive then

        icon:SetTexture("Interface\\AddOns\\Focused\\resources\\CLEAR.blp")
        icon:SetSize(12, 12)
        if btn.__Focused_ClickMode ~= "CLEAR" then
            btn:SetScript("OnClick", Focused_OnClickClearFocus)
            btn:SetScript("OnEnter", SetTooltipClearFocus)
            btn:SetScript("OnLeave", GameTooltip_Hide)
            btn.__Focused_ClickMode = "CLEAR"
        end

        local displayNameSource = focusNameParam or focusName or "Unknown"
        local displayTargetSource = targetName or ""

        local maxLenName = 16
        local maxLenTarget = 16
        local displayFocusName = (strlen(displayNameSource) > maxLenName) and
                                     (strsub(displayNameSource, 1, maxLenName - 3) .. "...") or displayNameSource
        local displayTargetName = (strlen(displayTargetSource) > maxLenTarget) and
                                      (strsub(displayTargetSource, 1, maxLenTarget - 3) .. "...") or displayTargetSource

        local targetColor = "|cffffffff"
        local targetUnit = focusUnit and (focusUnit .. "target")
        if targetUnit and UnitExists(targetUnit) then
            if _G.Focused_GetUnitColor then
                targetColor = Focused_GetUnitColor(targetUnit)
            else
                targetColor = "|cffffffff"
            end
            lastKnownTargetColor = targetColor
        elseif not isStale then
            targetColor = "|cffffffff"
            lastKnownTargetColor = "|cffffffff"
        else
            targetColor = lastKnownTargetColor
        end

        local focusColorStr = focusColor and
                                  string.format("|cff%02x%02x%02x", focusColor.r * 255, focusColor.g * 255,
                focusColor.b * 255) or "|cffffffff"
        local focusNameStr = focusColorStr .. displayFocusName .. "|r"
        local targetNameStr = targetColor .. displayTargetName .. "|r"

        if not isStale then
            lastKnownHealth = FocusSeen.lastHealth
            lastKnownMaxHealth = FocusSeen.lastHealthMax
            lastKnownPower = FocusSeen.lastPower
            lastKnownMaxPower = FocusSeen.lastPowerMax
            lastKnownFocusLevel = (focusUnit and UnitLevel(focusUnit)) or nil
        else
            FocusSeen.lastHealth = lastKnownHealth
            FocusSeen.lastHealthMax = lastKnownMaxHealth
            FocusSeen.lastPower = lastKnownPower
            FocusSeen.lastPowerMax = lastKnownMaxPower
        end

        if layout == "modern" then
            if FocusedLayouts and FocusedLayouts.UpdateUI_Modern then
                if FocusedLayouts.modern.name then
                    FocusedLayouts.modern.name:ClearAllPoints()
                    FocusedLayouts.modern.name:SetPoint("TOPLEFT", 10, -12)
                end
                FocusedLayouts:UpdateUI_Modern(focusNameStr, targetNameStr, isStale, focusColor, lastKnownFocusLevel)
            end
        else
            if FocusedLayouts and FocusedLayouts.UpdateUI_Classic then
                FocusedLayouts:UpdateUI_Classic(focusNameStr, targetNameStr, isStale, focusColor, lastKnownFocusLevel)
            end
        end

        if not InCombatLockdown() then
            C_Timer.After(0.05, SyncSecureButtonPositions)

            if hasRealFocus then
                local rawName = focusName or StripColorCodes(focusNameParam)
                local targetMacro = rawName and ("/targetexact " .. rawName) or nil

                local cliqueUnit = GetSecureUnitID(focusUnit)
                local cliqueToF = GetSecureUnitID(focusUnit and (focusUnit .. "target"))

                if _G.FC_Target then
                    ClearSetFocusOverrides(_G.FC_Target)

                    if _G.FC_Target and _G.FC_Target.__Focused_TooltipMode ~= "TARGET" then
                        _G.FC_Target:SetScript("OnEnter", SetTooltipTargetFocus)
                        _G.FC_Target:SetScript("OnLeave", GameTooltip_Hide)
                        _G.FC_Target.__Focused_TooltipMode = "TARGET"
                    end
                    if _G.FC_Focus_Zone and _G.FC_Focus_Zone.__Focused_TooltipMode ~= "TARGET" then
                        _G.FC_Focus_Zone:SetScript("OnEnter", SetTooltipTargetFocus)
                        _G.FC_Focus_Zone:SetScript("OnLeave", GameTooltip_Hide)
                        _G.FC_Focus_Zone.__Focused_TooltipMode = "TARGET"
                    end
                    if _G.FC_TargetOfFocus and _G.FC_TargetOfFocus.__Focused_TooltipMode ~= "TOF" then
                        _G.FC_TargetOfFocus:SetScript("OnEnter", SetTooltipTargetToF)
                        _G.FC_TargetOfFocus:SetScript("OnLeave", GameTooltip_Hide)
                        _G.FC_TargetOfFocus.__Focused_TooltipMode = "TOF"
                    end

                    if not InCombatLockdown() and FocusedSettings and FocusedSettings.TargetingClickModifier == "NONE" then
                        ApplyGenericTypeModifierBlocks(_G.FC_Target)
                        ApplyGenericTypeModifierBlocks(_G.FC_Focus_Zone)
                        ApplyGenericTypeModifierBlocks(_G.FC_TargetOfFocus)
                    end

                    ApplySecureAttributes(_G.FC_Target, targetMacro, cliqueUnit)
                end

                if _G.FC_Focus_Zone then
                    ClearSetFocusOverrides(_G.FC_Focus_Zone)
                    ApplySecureAttributes(_G.FC_Focus_Zone, targetMacro, cliqueUnit)
                end

                if _G.FC_TargetOfFocus then
                    ClearSetFocusOverrides(_G.FC_TargetOfFocus)
                    ApplySecureAttributes(_G.FC_TargetOfFocus, targetMacro .. "\n/assist", cliqueToF)
                end

                if FocusedTargeting and FocusedTargeting.UpdateSecureButtons then
                    FocusedTargeting.UpdateSecureButtons()
                end
            end
        end

    else
        if FocusedAuras and FocusedAuras.ClearAuras then
            FocusedAuras.ClearAuras()
        end

        icon:SetTexture("Interface\\AddOns\\Focused\\resources\\ADD.blp")
        icon:SetSize(13, 13)
        if btn.__Focused_ClickMode ~= "SET" then
            btn:SetScript("OnClick", Focused_OnClickSetFocus)
            btn:SetScript("OnEnter", SetTooltipSetFocus)
            btn:SetScript("OnLeave", GameTooltip_Hide)
            btn.__Focused_ClickMode = "SET"
        end
        local noneOrInvalid =
            (focusNameParam == GetLocalizedText("INVALID_LOST")) and GetLocalizedText("INVALID_LOST") or
                GetLocalizedText("NONE")
        local invalidStr = "|cffffffff" .. noneOrInvalid .. "|r"

        if layout == "modern" and FocusedLayouts and FocusedLayouts.modern.name then

            FocusedLayouts.modern.name:ClearAllPoints()
            FocusedLayouts.modern.name:SetPoint("CENTER", 0, 0)

            SetTextIfChanged(FocusedLayouts.modern.name, invalidStr)
            SetTextIfChanged(FocusedLayouts.modern.level, "")
            HideIfShown(FocusedLayouts.modern.target)
            if FocusedLayouts.modern.targetLevel then
                HideIfShown(FocusedLayouts.modern.targetLevel)
            end
            HideIfShown(FocusedLayouts.modern.healthBar)
            HideIfShown(FocusedLayouts.modern.healthText)
            HideIfShown(FocusedLayouts.modern.manaBar)
            HideIfShown(FocusedLayouts.modern.manaText)
            if FocusedLayouts.modern.castBar then
                HideIfShown(FocusedLayouts.modern.castBar)
            end
            if FocusedLayouts.classic.castFrame then
                HideIfShown(FocusedLayouts.classic.castFrame)
            end
            if FocusedLayouts.modern.targetHealthBar then
                HideIfShown(FocusedLayouts.modern.targetHealthBar)
            end
            if FocusedLayouts.modern.targetHealthText then
                HideIfShown(FocusedLayouts.modern.targetHealthText)
            end
            if FocusedLayouts.modern.targetManaBar then
                HideIfShown(FocusedLayouts.modern.targetManaBar)
            end
            if FocusedLayouts.modern.targetManaText then
                HideIfShown(FocusedLayouts.modern.targetManaText)
            end
            if FocusedLayouts.modern.portrait then
                FocusedLayouts.modern.portrait:SetTexture("Interface\\Icons\\INV_Misc_GroupNeedMore")
                FocusedLayouts.modern.portrait:SetTexCoord(0, 1, 0, 1)
                if FocusedLayouts.modern.mask then
                    FocusedLayouts.modern.mask:Hide()
                end
            end
            if FocusedLayouts.modern.portraitBG then
                ShowIfHidden(FocusedLayouts.modern.portraitBG)
            end
            if FocusedLayouts.modern.portraitOverlay then
                HideIfShown(FocusedLayouts.modern.portraitOverlay)
            end
            if FocusedLayouts.classic and FocusedLayouts.classic.portraitOverlay then
                HideIfShown(FocusedLayouts.classic.portraitOverlay)
            end

            if FocusedLayouts.modern.leaderIcon then
                HideIfShown(FocusedLayouts.modern.leaderIcon)
            end

            if FocusedLayouts.modern.pvpIcon then
                HideIfShown(FocusedLayouts.modern.pvpIcon)
            end

        elseif FocusedLayouts and FocusedLayouts.classic.name then
            SetTextIfChanged(FocusedLayouts.classic.name, invalidStr)
            SetTextIfChanged(FocusedLayouts.classic.level, "")
            if FocusedLayouts.classic.targetFrame then
                HideIfShown(FocusedLayouts.classic.targetFrame)
            end
            if FocusedLayouts.classic.healthBar then
                HideIfShown(FocusedLayouts.classic.healthBar:GetParent())
            end
            if FocusedLayouts.classic.manaBar then
                HideIfShown(FocusedLayouts.classic.manaBar:GetParent())
            end
            if FocusedLayouts.classic.healthBar then
                FocusedLayouts.classic.healthBar:SetWidth(0)
            end
            if FocusedLayouts.classic.manaBar then
                FocusedLayouts.classic.manaBar:SetWidth(0)
            end
            if FocusedLayouts.classic.healthText then
                FocusedLayouts.classic.healthText:SetText("0/0")
                FocusedLayouts.classic.healthText:SetTextColor(0.5, 0.5, 0.5)
                FocusedLayouts.classic.healthText:Show()
            end
            if FocusedLayouts.classic.manaText then
                FocusedLayouts.classic.manaText:SetText("0/0")
                FocusedLayouts.classic.manaText:SetTextColor(0.5, 0.5, 0.5)
                FocusedLayouts.classic.manaText:Show()
            end
            if FocusedLayouts.classic.portrait then
                FocusedLayouts.classic.portrait:SetTexture("Interface\\AddOns\\Focused\\resources\\NONE.blp")
                FocusedLayouts.classic.portrait:SetTexCoord(0, 1, 0, 1)
            end
            if FocusedLayouts.classic.portraitOverlay then
                HideIfShown(FocusedLayouts.classic.portraitOverlay)
            end
            if FocusedLayouts.modern and FocusedLayouts.modern.portraitOverlay then
                HideIfShown(FocusedLayouts.modern.portraitOverlay)
            end
            if FocusedLayouts.classic.nameBG then
                FocusedLayouts.classic.nameBG:SetVertexColor(0.5, 0.5, 0.5)
            end
            if FocusedLayouts.classic.castFrame then
                HideIfShown(FocusedLayouts.classic.castFrame)
            end
            if FocusedLayouts.modern.castBar then
                HideIfShown(FocusedLayouts.modern.castBar)
            end

            if FocusedLayouts.classic.leaderIcon then
                HideIfShown(FocusedLayouts.classic.leaderIcon)
            end

            if FocusedLayouts.classic.pvpIcon then
                HideIfShown(FocusedLayouts.classic.pvpIcon)
            end
        end

        local text = _G.FocusedTargetText
        if text then
            text:SetScript("OnEnter", nil)
            text:SetScript("OnLeave", nil)
        end

        lastKnownTargetColor = "|cffffffff"
        lastKnownFocusLevel = nil

        if not InCombatLockdown() then

            C_Timer.After(0.05, SyncSecureButtonPositions)

            local setFocusMacro = "/click FocusedSetFocus"

            if _G.FC_Target then
                local b = _G.FC_Target
                b:SetAttribute("unit", "focus")
                b:SetAttribute("type", "macro")
                b:SetAttribute("macrotext", setFocusMacro)

                if b:GetAttribute("type1") == "macro" then
                    b:SetAttribute("type1", nil)
                    b:SetAttribute("macrotext1", nil)
                end
                b.focusedDirty = true
                b:SetScript("OnEnter", SetTooltipSetFocus)
            end

            if _G.FC_Focus_Zone then
                local b = _G.FC_Focus_Zone
                b:SetAttribute("unit", "focus")
                b:SetAttribute("type", "macro")
                b:SetAttribute("macrotext", setFocusMacro)
                if b:GetAttribute("type1") == "macro" then
                    b:SetAttribute("type1", nil)
                    b:SetAttribute("macrotext1", nil)
                end
                b.focusedDirty = true
                b:SetScript("OnEnter", SetTooltipSetFocus)
            end

            if _G.FC_TargetOfFocus then
                local b = _G.FC_TargetOfFocus
                b:SetAttribute("unit", "focus")
                b:SetAttribute("type", "macro")
                b:SetAttribute("macrotext", setFocusMacro)
                if b:GetAttribute("type1") == "macro" then
                    b:SetAttribute("type1", nil)
                    b:SetAttribute("macrotext1", nil)
                end
                b.focusedDirty = true
                b:SetScript("OnEnter", SetTooltipSetFocus)
            end
        end
        return
    end

    if UpdateFocusCastBar then
        UpdateFocusCastBar(focusUnit)
    end
end
_G.Focused_RenderUI = Focused_RenderUI

local function RefreshTargeting()
    if _G.Focused_IsEnabled and not _G.Focused_IsEnabled() then
        return
    end

    if not FocusedTargeting then
        return
    end

    if FocusedTargeting.UpdateSecureButtons then
        FocusedTargeting.UpdateSecureButtons()
    elseif FocusedTargeting.UpdateTargetButton then
        local btn = _G["FC_Target"]
        if btn then
            FocusedTargeting.UpdateTargetButton(btn)
        end
    end

    if FocusedTargeting.UpdateRealMacro then
        FocusedTargeting.UpdateRealMacro()
    end
    if FocusedTargeting.UpdateClassCCMacros then
        FocusedTargeting.UpdateClassCCMacros()
    end
end

hooksecurefunc("Focused_CoreUpdate", RefreshTargeting)
local tgtEvt = CreateFrame("Frame")
tgtEvt:RegisterEvent("PLAYER_LOGIN")
tgtEvt:RegisterEvent("GROUP_ROSTER_UPDATE")
tgtEvt:RegisterEvent("NAME_PLATE_UNIT_ADDED")
tgtEvt:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
tgtEvt:RegisterEvent("PLAYER_REGEN_ENABLED")
tgtEvt:SetScript("OnEvent", RefreshTargeting)

local setFocusButton = CreateFrame("Button", "FocusedSetFocus", focusFrame, "UIPanelButtonGrayTemplate")
setFocusButton:SetSize(58, 26)
setFocusButton:SetText(nil)
setFocusButton:SetFrameLevel(200)

local icon = setFocusButton:CreateTexture(nil, "OVERLAY")
icon:SetTexture("Interface\\AddOns\\Focused\\resources\\ADD.blp")
icon:SetSize(13, 13)
icon:SetPoint("CENTER", setFocusButton, "CENTER", 0, -2)
icon:SetTexCoord(0, 1, 0, 1)

_G.FocusedSetFocus = setFocusButton
_G.FocusedSetFocusIcon = icon

setFocusButton:SetScript("OnMouseDown", Focused_OnMouseDownSetFocus)
setFocusButton:SetScript("OnMouseUp", Focused_OnMouseUpSetFocus)

-- Default state is "SET" (no focus)
setFocusButton:SetScript("OnClick", Focused_OnClickSetFocus)
setFocusButton:SetScript("OnEnter", SetTooltipSetFocus)
setFocusButton:SetScript("OnLeave", Focused_OnLeaveHideTooltip)
setFocusButton.__Focused_ClickMode = "SET"
local settingsButton = CreateFrame("Button", "FocusedDBButton", focusFrame, "UIPanelButtonGrayTemplate")
settingsButton:SetSize(22, 22)
settingsButton:SetText(nil)
settingsButton:SetFrameLevel(200)

_G.FocusedDBButton = settingsButton

settingsButton:HookScript("OnShow", function()
    if FocusedAuras and FocusedAuras.UpdateAuras and focusUnit then
        FocusedAuras.UpdateAuras(focusUnit)
    end
end)
settingsButton:HookScript("OnHide", function()
    if FocusedAuras and FocusedAuras.UpdateAuras and focusUnit then
        FocusedAuras.UpdateAuras(focusUnit)
    end
end)

local settingsIcon = settingsButton:CreateTexture(nil, "OVERLAY")
settingsIcon:SetTexture("Interface\\AddOns\\Focused\\resources\\SETTINGS.blp")
settingsIcon:SetSize(12, 12)
settingsIcon:SetPoint("CENTER", settingsButton, "CENTER", 0, -1)
settingsIcon:SetTexCoord(0, 1, 0, 1)

local function FocusedDB_OnMouseDown(self)
    settingsIcon:SetPoint("CENTER", self, "CENTER", -1, -1)
end

local function FocusedDB_OnMouseUp(self)
    settingsIcon:SetPoint("CENTER", self, "CENTER", 0, 0)
end

settingsButton:SetScript("OnMouseDown", FocusedDB_OnMouseDown)
settingsButton:SetScript("OnMouseUp", FocusedDB_OnMouseUp)

local function FocusedDB_OnClick(self, button)
    if button == "LeftButton" then
        if FocusedOptions and FocusedOptions.ToggleSettingsMenu then
            FocusedOptions:ToggleSettingsMenu("cursor", 0, 0)
        end
    end
end

settingsButton:SetScript("OnClick", FocusedDB_OnClick)
local function FocusedDB_OnEnter(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(GetLocalizedText("TOOLTIP_SETTINGS"), 1, 1, 1)
    GameTooltip:Show()
end

local function FocusedDB_OnLeave(self)
    GameTooltip:Hide()
end

settingsButton:SetScript("OnEnter", FocusedDB_OnEnter)
settingsButton:SetScript("OnLeave", FocusedDB_OnLeave)

Focused_ApplyLayout = function(style)
    if FocusedLayouts and FocusedLayouts.ApplyStyle then
        FocusedLayouts:ApplyStyle(style)

        if style == "modern" then
            _G.FocusedUIFrame:SetBackdrop({
                bgFile = "Interface\\Buttons\\WHITE8X8",
                edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
                tile = false,
                tileSize = 16,
                edgeSize = 16,
                insets = {
                    left = 4,
                    right = 4,
                    top = 4,
                    bottom = 4
                }
            })

            local bgAlpha = (FocusedSettings and FocusedSettings.BackgroundOpacity) or 0.8
            local borderAlpha = (FocusedSettings and FocusedSettings.BorderOpacity) or 0.8
            _G.FocusedUIFrame:SetBackdropColor(0, 0, 0, bgAlpha)
            _G.FocusedUIFrame:SetBackdropBorderColor(1, 1, 1, borderAlpha)
        else

            _G.FocusedUIFrame:SetBackdrop(nil)
        end

        SyncSecureButtonPositions()

        if type(Focused_RenderUI) == "function" then
            local name = focusName or GetLocalizedText("NONE")
            local target = (FocusSeen and FocusSeen.lastTargetName) or GetLocalizedText("NO_TARGET")
            Focused_RenderUI(name, target)
        end

        if type(Focused_CheckThresholds) == "function" then
            Focused_CheckThresholds(true)
        end
    end
end
_G.Focused_ApplyLayout = Focused_ApplyLayout

hooksecurefunc("Focused_RenderUI", function()
end)

local combatVisFrame = CreateFrame("Frame")
combatVisFrame:RegisterEvent("PLAYER_REGEN_DISABLED")
combatVisFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
combatVisFrame:SetScript("OnEvent", function(self, event)
    if not FocusedSettings then
        return
    end

    if _G.Focused_IsEnabled and not _G.Focused_IsEnabled() then
        return
    end

    if event == "PLAYER_REGEN_DISABLED" then

        if FocusedSettings.HideInCombat then
            if _G.FocusedSetFocus then
                _G.FocusedSetFocus:Hide()
            end
            if _G.FocusedDBButton then
                _G.FocusedDBButton:Hide()
            end
        end
    elseif event == "PLAYER_REGEN_ENABLED" then

        if Focused_ApplyLayout then
            Focused_ApplyLayout(FocusedSettings.UIStyle or "classic")
        end
    end
end)

local scanFrame = CreateFrame("Frame")
local scanElapsed = 0
local staleTimer = 0
local staleStart = nil
local clearedStart = nil
local markerScanElapsed = 0
local MARKER_STALE_TICK_INTERVAL = 1.0

local function MaybeRunMarkerStaleTick(elapsed)
    if not _G.Focused_RaidMarkers_OnStaleTick then
        return
    end
    if not _G.FocusedUIFrame or not _G.FocusedUIFrame:IsShown() then
        return
    end
    if not FocusSeen or not FocusSeen.stale then
        return
    end

    markerScanElapsed = markerScanElapsed + elapsed
    if markerScanElapsed > MARKER_STALE_TICK_INTERVAL then
        _G.Focused_RaidMarkers_OnStaleTick()
        DebugInc("markerTicks")
        markerScanElapsed = 0
    end
end

local function Focused_IsEnabled()
    if not FocusedSettings then
        return false
    end
    if FocusedSettings.enabled == false then
        return false
    end
    if FocusedSettings.ShowUI == false then
        return false
    end
    return true
end
_G.Focused_IsEnabled = Focused_IsEnabled

local function GetStaleMarkerTickInterval()
    local v = (FocusedSettings and FocusedSettings.StaleMarkerTickInterval) or 0.5
    if type(v) ~= "number" then
        return 0.5
    end
    if v < 0.2 then
        v = 0.2
    end
    return v
end

local function Focused_ScanOnUpdate(self, elapsed)
    if not FocusedSettings then
        return
    end
    if not Focused_IsEnabled() then
        if focusFrame and focusFrame:IsShown() then
            focusFrame:Hide()
        end
        return
    end

    if Focused_IsTestMode() then
        return
    end

    if not focusGUID then
        staleStart = nil
        if FocusedSettings and FocusedSettings.HideClearedFocus and FocusedSettings.HideClearedFocusDuration and
            FocusedSettings.HideClearedFocusDuration >= 0 then
            if not clearedStart then
                clearedStart = GetTime()
            end
            if (GetTime() - clearedStart) > FocusedSettings.HideClearedFocusDuration then
                if _G.FocusedUIFrame:IsShown() then
                    _G.FocusedUIFrame:Hide()
                end
            end
        else
            clearedStart = nil
        end
        return
    else

        if clearedStart then
            clearedStart = nil

            if FocusedSettings and FocusedSettings.ShowUI and not _G.FocusedUIFrame:IsShown() and
                not FocusedSettings.ManuallyHidden then
                _G.FocusedUIFrame:Show()
            end
        end
    end

    local isLost = (FocusSeen and FocusSeen.expired)

    if FocusedSettings and FocusedSettings.HideStaleFocus and FocusedSettings.HideStaleFocusDuration and
        FocusedSettings.HideStaleFocusDuration >= 0 then
        if isLost then
            if not staleStart then
                staleStart = GetTime()
            end

            if (GetTime() - staleStart) > FocusedSettings.HideStaleFocusDuration then
                if _G.FocusedUIFrame:IsShown() then
                    _G.FocusedUIFrame:Hide()
                end
                return
            else

                MaybeRunMarkerStaleTick(elapsed)
            end
        else

            staleStart = nil
            if FocusedSettings and FocusedSettings.ShowUI and not _G.FocusedUIFrame:IsShown() and
                not FocusedSettings.ManuallyHidden then
                _G.FocusedUIFrame:Show()
            end
        end
    else

        if isLost then
            MaybeRunMarkerStaleTick(elapsed)
        end
        staleStart = nil
    end

    if _G.FocusedUIFrame and not _G.FocusedUIFrame:IsShown() then
        return
    end

    scanElapsed = scanElapsed + elapsed
    if scanElapsed < 0.2 then
        return
    end
    scanElapsed = 0
    DebugInc("scanTicks")

    if not focusUnit or not UnitExists(focusUnit) or UnitGUID(focusUnit) ~= focusGUID then
        local stable, visual = Focused_FindUnitByGUID(focusGUID)
        local u = stable or visual
        if u and UnitExists(u) then
            focusUnit = u
            if type(Focused_CoreUpdate) == "function" then
                Focused_CoreUpdate()
                DebugInc("coreUpdates")
            end
        end
    end
end

function Focused_EnableScanning()
    if scanFrame and scanFrame:GetScript("OnUpdate") ~= Focused_ScanOnUpdate then
        scanFrame:SetScript("OnUpdate", Focused_ScanOnUpdate)
    end
end
_G.Focused_EnableScanning = Focused_EnableScanning

function Focused_DisableScanning()
    if scanFrame and scanFrame:GetScript("OnUpdate") then
        scanFrame:SetScript("OnUpdate", nil)
    end

    scanElapsed = 0
    DebugInc("scanTicks")
    markerScanElapsed = 0
    staleStart = nil
    clearedStart = nil
end
_G.Focused_DisableScanning = Focused_DisableScanning

Focused_EnableScanning()

_G.FocusedUIFrame = focusFrame
_G.FocusedUI = focusFrame

local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
initFrame:SetScript("OnEvent", function(self)
    if not FocusedSettings then
        if ns and ns.Database and ns.Database.Init then
            ns.Database:Init()
        end
    end

    if FocusedLayouts then
        FocusedLayouts:CreateLayout_Modern(focusFrame)
        FocusedLayouts:CreateLayout_Classic(focusFrame)

        local style = (FocusedSettings and FocusedSettings.UIStyle) or "classic"

        if Focused_ApplyLayout then
            Focused_ApplyLayout(style)
        elseif _G.Focused_ApplyLayout then
            _G.Focused_ApplyLayout(style)
        end
    end

    if FocusedOptions and FocusedOptions.CheckVersionAndShowNews then
        C_Timer.After(2.0, function()
            FocusedOptions:CheckVersionAndShowNews()
        end)
    end

    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
end)
