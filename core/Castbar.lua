if FocusedDebug == nil then
    FocusedDebug = false
end
local function dbg(msg)
    if FocusedDebug and DEFAULT_CHAT_FRAME then
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[FC-Cast]|r " .. tostring(msg))
    end
end

local staticUnits = {
    ["player"] = true,
    ["pet"] = true,
    ["party1"] = true,
    ["party2"] = true,
    ["party3"] = true,
    ["party4"] = true,
    ["partypet1"] = true,
    ["partypet2"] = true,
    ["partypet3"] = true,
    ["partypet4"] = true,
    ["target"] = true,
    ["targettarget"] = true,
    ["pettarget"] = true,
    ["party1target"] = true,
    ["party2target"] = true,
    ["party3target"] = true,
    ["party4target"] = true
}

local function IsStaticUnit(unit)
    return unit and staticUnits[unit] or false
end

local castStartTime, castEndTime = nil, nil
local castRawStartTime = nil
local castSpellName = nil
local isInterrupt = false

local castBarDisabled = false

local function HideCastBar()
    castStartTime, castEndTime, castSpellName = nil, nil, nil
    castRawStartTime = nil
    isInterrupt = false

    if FocusedLayouts and FocusedLayouts.modern and FocusedLayouts.modern.castBar then
        FocusedLayouts.modern.castBar:Hide()
    end

    if FocusedLayouts and FocusedLayouts.classic and FocusedLayouts.classic.castFrame then
        FocusedLayouts.classic.castFrame:Hide()
    end
end

function Focused_Castbar_Reset()
    HideCastBar()
end

local function ShowInterrupt()
    if castBarDisabled then
        return
    end

    local style = FocusedSettings.UIStyle or "classic"
    local localizedText = "|cffffffff" .. GetLocalizedText("CAST_INTERRUPTED") .. "|r"
    isInterrupt = true
    castStartTime, castEndTime = nil, nil
    castRawStartTime = nil

    if style == "modern" then
        local bar = FocusedLayouts.modern.castBar
        local text = FocusedLayouts.modern.castText
        if not bar or not text then
            return
        end

        bar:SetStatusBarColor(1, 0, 0)
        text:SetText(localizedText)
        if FocusedLayouts.modern.castTimer then
            FocusedLayouts.modern.castTimer:SetText("")
        end
        bar:Show()
    else
        local frame = FocusedLayouts.classic.castFrame
        local bar = FocusedLayouts.classic.castBar
        local text = FocusedLayouts.classic.castText
        if not frame or not bar or not text then
            return
        end

        bar:SetStatusBarColor(1, 0, 0)
        text:SetText(localizedText)
        if FocusedLayouts.classic.castTimer then
            FocusedLayouts.classic.castTimer:SetText("")
        end
        frame:Show()
    end

    C_Timer.After(1.2, function()
        if isInterrupt then
            HideCastBar()
            isInterrupt = false
        end
    end)
end

local function StartCast(name, texture, startSec, endSec, uninterruptible)
    if castBarDisabled then
        return
    end

    local duration = endSec - startSec
    if duration <= 0 then
        HideCastBar();
        return
    end

    castRawStartTime = startSec
    castSpellName = name
    isInterrupt = false

    local now = GetTime()
    if startSec > now then
        castStartTime = now
        castEndTime = now + duration
    else
        castStartTime = startSec
        castEndTime = endSec
    end

    local style = FocusedSettings.UIStyle or "classic"

    if style == "modern" then
        local bar = FocusedLayouts.modern.castBar
        local text = FocusedLayouts.modern.castText
        if not bar or not text then
            return
        end

        bar:SetMinMaxValues(0, duration)
        bar:SetValue(now - castStartTime)
        text:SetText(name)

        if uninterruptible then
            bar:SetStatusBarColor(1, 1, 0, 1)
        else
            bar:SetStatusBarColor(1, 0.7, 0, 1)
        end
        bar:Show()
    else
        local frame = FocusedLayouts.classic.castFrame
        local bar = FocusedLayouts.classic.castBar
        local text = FocusedLayouts.classic.castText
        local timer = FocusedLayouts.classic.castTimer
        local icon = FocusedLayouts.classic.castIcon

        if not frame or not bar then
            return
        end

        bar:SetMinMaxValues(0, duration)
        bar:SetValue(now - castStartTime)

        if text then
            text:SetText(name)
        end
        if timer then
            timer:SetText("")
        end

        if icon and texture then
            icon:SetTexture(texture)
            icon:Show()
        elseif icon then
            icon:Hide()
        end

        if uninterruptible then
            bar:SetStatusBarColor(1, 1, 0)
        else
            bar:SetStatusBarColor(1, 0.7, 0)
        end
        frame:Show()
    end
end

local function ReadCastInfo(unit)
    if not unit or not UnitExists(unit) then
        return nil
    end

    local name, _, texture, startMS, endMS, _, _, uninterruptible = UnitCastingInfo(unit)
    local isChannel = false

    if not name then
        name, _, texture, startMS, endMS, _, _, uninterruptible = UnitChannelInfo(unit)
        if name then
            isChannel = true
        end
    end

    if name and startMS and endMS then
        return name, texture, startMS / 1000, endMS / 1000, isChannel, uninterruptible
    end
    return nil
end

local function ModernCastBar_OnUpdate(self, elapsed)
    if _G.Focused_IsEnabled and not _G.Focused_IsEnabled() then
        HideCastBar()
        return
    end
    if not castStartTime or not castEndTime then
        return
    end
    local now = GetTime()
    if now >= castEndTime then
        HideCastBar()
    else
        local val = now - castStartTime
        if val < 0 then
            val = 0
        end
        self:SetValue(val)

        if FocusedLayouts and FocusedLayouts.modern and FocusedLayouts.modern.castTimer then
            local timeLeft = castEndTime - now
            if timeLeft < 0 then
                timeLeft = 0
            end
            FocusedLayouts.modern.castTimer:SetText(string.format("%.1f", timeLeft))
        end
    end
end

function ClassicCastFrame_OnUpdate(self, elapsed)
    if _G.Focused_IsEnabled and not _G.Focused_IsEnabled() then
        HideCastBar()
        return
    end
    if not castStartTime or not castEndTime then
        return
    end
    local now = GetTime()

    if now >= castEndTime then
        HideCastBar()
    else
        local bar = FocusedLayouts.classic.castBar
        local text = FocusedLayouts.classic.castText
        local timer = FocusedLayouts.classic.castTimer
        local spark = FocusedLayouts.classic.castSpark

        if not bar then
            return
        end

        local duration = castEndTime - castStartTime
        local value = now - castStartTime
        if value < 0 then
            value = 0
        end

        local timeLeft = castEndTime - now
        if timeLeft < 0 then
            timeLeft = 0
        end

        bar:SetValue(value)

        if timer then
            timer:SetText(string.format("%.1f", timeLeft))
        elseif text then
            text:SetText(string.format("%s (%.1fs)", castSpellName, timeLeft))
        end

        if spark then
            local width = bar:GetWidth()
            local pct = 0
            if duration > 0 then
                pct = value / duration
            end
            if pct > 1 then
                pct = 1
            end
            if pct < 0 then
                pct = 0
            end
            spark:SetPoint("CENTER", bar, "LEFT", width * pct, 0)
        end
    end
end

local castFrame = CreateFrame("Frame")
castFrame:RegisterEvent("UNIT_SPELLCAST_START")
castFrame:RegisterEvent("UNIT_SPELLCAST_STOP")
castFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_START")
castFrame:RegisterEvent("UNIT_SPELLCAST_CHANNEL_STOP")
castFrame:RegisterEvent("UNIT_SPELLCAST_INTERRUPTED")
castFrame:RegisterEvent("PLAYER_FOCUS_CHANGED")

castFrame:SetScript("OnEvent", function(_, event, unit)
    if event == "PLAYER_FOCUS_CHANGED" then
        HideCastBar()
        return
    end

    if not FocusedSettings or not FocusedSettings.ShowCastBar or not focusGUID then
        HideCastBar()
        return
    end

    local currentFocusUnit = _G.focusUnit or focusUnit
    if unit and unit == currentFocusUnit and IsStaticUnit(currentFocusUnit) then

        if focusGUID and UnitGUID(currentFocusUnit) ~= focusGUID then
            HideCastBar()
            return
        end

        if event == "UNIT_SPELLCAST_START" or event == "UNIT_SPELLCAST_CHANNEL_START" then
            local name, texture, startSec, endSec, _, uninterruptible = ReadCastInfo(unit)
            if name and startSec and endSec then
                StartCast(name, texture, startSec, endSec, uninterruptible)
            end

        elseif event == "UNIT_SPELLCAST_STOP" or event == "UNIT_SPELLCAST_CHANNEL_STOP" then
            if castStartTime and GetTime() < castEndTime then
                HideCastBar()
            end

        elseif event == "UNIT_SPELLCAST_INTERRUPTED" then
            ShowInterrupt()
        end
    end
end)

function UpdateFocusCastBar(unit)

    if castBarDisabled then
        return
    end

    if not FocusedSettings or not FocusedSettings.ShowCastBar then
        HideCastBar()
        return
    end

    if IsStaticUnit(unit) then
        if isInterrupt then
            return
        end
        local name, texture, startSec, endSec, _, uninterruptible = ReadCastInfo(unit)
        if name and startSec and endSec then

            if not castRawStartTime or abs(castRawStartTime - startSec) > 0.01 then
                StartCast(name, texture, startSec, endSec, uninterruptible)
            end
        else
            if not isInterrupt then
                HideCastBar()
            end
        end
        return
    end

    if unit and UnitExists(unit) then
        local name, texture, startSec, endSec, _, uninterruptible = ReadCastInfo(unit)
        if name and startSec and endSec then

            if not castRawStartTime or abs(castRawStartTime - startSec) > 0.01 then
                StartCast(name, texture, startSec, endSec, uninterruptible)
            end
        else
            HideCastBar()
        end
    else
        HideCastBar()
    end
end

local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
initFrame:SetScript("OnEvent", function(self)

    if C_AddOns.IsAddOnLoaded("Quartz") or C_AddOns.IsAddOnLoaded("Quartz3") then

        castBarDisabled = true

        local warningMsg = "|cffff0000[Focused]|r " .. GetLocalizedText("QUARTZ_DETECTED")
        print(warningMsg)

        HideCastBar()
        castFrame:UnregisterAllEvents()
        castFrame:SetScript("OnEvent", nil)

        if FocusedLayouts.classic.castFrame then
            FocusedLayouts.classic.castFrame:Hide()
        end
        if FocusedLayouts.modern.castBar then
            FocusedLayouts.modern.castBar:Hide()
        end

        self:UnregisterEvent("PLAYER_ENTERING_WORLD")
        return
    end

    if FocusedLayouts and FocusedLayouts.modern.castBar then
        FocusedLayouts.modern.castBar:SetScript("OnUpdate", ModernCastBar_OnUpdate)
    end

    if FocusedLayouts and FocusedLayouts.classic.castFrame then
        FocusedLayouts.classic.castFrame:SetScript("OnUpdate", ClassicCastFrame_OnUpdate)
    end

    self:UnregisterEvent("PLAYER_ENTERING_WORLD")
end)
