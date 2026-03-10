local AddOnName, ns = ...

SLASH_FOCUSED1 = "/focused"
SLASH_FOCUSED2 = "/fc"

local function PrintHelp()

    local isLocked = (FocusedSettings and FocusedSettings.LockFrame)

    print("|cff00ff00" .. GetLocalizedText("MSG_COMMANDS_HEADER") .. "|r")
    print(" /fc options  - " .. GetLocalizedText("HELP_OPTIONS"))
    print(" /fc set      - " .. GetLocalizedText("HELP_SET"))
    print(" /fc clear    - " .. GetLocalizedText("HELP_CLEAR"))
    print(" /fc macro    - " .. GetLocalizedText("HELP_MACRO"))
    print(" /fc toggle   - " .. GetLocalizedText("HELP_TOGGLE"))
    print(" /fc debug    - Debug counters (stats/on/off/reset)")
    print(" /fc lock     - " .. GetLocalizedText("FRAME_LOCK_PREFIX") .. " " ..
              (isLocked and GetLocalizedText("FRAME_LOCKED_SUFFIX") or GetLocalizedText("FRAME_UNLOCKED_SUFFIX")))
    print(" /fc reset    - " .. GetLocalizedText("HELP_RESET"))
end

local function ToggleFocusFrame()
    local frame = _G["FocusedUIFrame"]
    if not frame or not FocusedSettings then
        return
    end

    FocusedSettings.ShowUI = not FocusedSettings.ShowUI

    if FocusedSettings.ShowUI then
        frame:Show()
        FocusedSettings.ManuallyHidden = false
        if type(_G.Focused_EnableScanning) == "function" then
            _G.Focused_EnableScanning()
        end
        print("|cff00ff00[Focused]|r " .. GetLocalizedText("FRAME_SHOWN_MSG"))
    else
        frame:Hide()
        FocusedSettings.ManuallyHidden = true
        if type(_G.Focused_DisableScanning) == "function" then
            _G.Focused_DisableScanning()
        end
        print("|cffff0000[Focused]|r " .. GetLocalizedText("FRAME_HIDDEN_MSG"))
    end
end

local function ToggleLockFrame()
    if not FocusedSettings then
        return
    end

    FocusedSettings.LockFrame = not FocusedSettings.LockFrame
    if type(_G.Focused_ApplyLockFrame) == "function" then
        _G.Focused_ApplyLockFrame()
    end
    print("|cff00ff00[Focused]|r " .. GetLocalizedText("FRAME_LOCK_PREFIX") .. " " ..
              (FocusedSettings.LockFrame and GetLocalizedText("FRAME_LOCKED_SUFFIX") or
                  GetLocalizedText("FRAME_UNLOCKED_SUFFIX")))
end

local function ResetDefaults()

    local db = ns.Database or (ns.M and ns.M.Database)
    if db and db.ResetProfile then
        db:ResetProfile()
        print("|cff00ff00[Focused]|r " .. GetLocalizedText("SETTINGS_RESET_MSG"))
    elseif FocusedOptions then

        FocusedOptions:InitializeDefaults()
        FocusedOptions:LoadOptions()
        local optionsFrame = _G["FocusedOptionsFrame"]
        if optionsFrame and optionsFrame:IsShown() then
            optionsFrame:Hide();
            if FocusedOptions.CreateOptionsPanel then
                FocusedOptions:CreateOptionsPanel()
            end
        end
        print("|cff00ff00[Focused]|r " .. GetLocalizedText("SETTINGS_RESET_MSG"))
    end
end

local function CreateMacroButton()
    if InCombatLockdown() then
        print("|cffff0000[Focused]|r " .. GetLocalizedText("CANNOT_CREATE_MACROS_COMBAT"))
        return
    end

    if FocusedTargeting and FocusedTargeting.UpdateClassCCMacros then
        FocusedTargeting.UpdateClassCCMacros(true)
    else
        print("|cffff0000[Focused]|r " .. GetLocalizedText("MSG_TARGETING_NOT_LOADED"))
    end
end

SlashCmdList["FOCUSED"] = function(msg)
    msg = string.lower(msg or "")

    if msg == "options" or msg == "config" then
        if FocusedOptions and FocusedOptions.CreateOptionsPanel then
            FocusedOptions:CreateOptionsPanel()
        else
            print("|cffff0000[Focused]|r " .. GetLocalizedText("OPTIONS_UNAVAILABLE_MSG"))
        end

    elseif msg == "set" then
        if type(Focused_SetFocusOnTarget) == "function" then
            Focused_SetFocusOnTarget()
        else
            print("|cffff0000[Focused]|r " .. GetLocalizedText("MSG_SETFOCUS_NOT_FOUND"))
        end

    elseif msg == "toggle" then
        ToggleFocusFrame()
    elseif msg == "lock" then
        ToggleLockFrame()

    elseif msg == "clear" then
        if InCombatLockdown() then
            print("|cffff0000[Focused]|r " .. GetLocalizedText("CANNOT_CLEAR_FOCUS_COMBAT"))
            return
        end
        if type(Focused_ClearData) == "function" then
            Focused_ClearData()
        end

    elseif msg == "reset" then
        ResetDefaults()

    elseif msg == "macro" then
        CreateMacroButton()

    elseif string.match(msg, "^debug") then
        local arg = string.match(msg, "^debug%s+(.*)$")
        arg = string.lower(arg or "stats")

        if not FocusedSettings then
            return
        end

        if arg == "on" then
            FocusedSettings.debug = true
            print("|cff00ff00[Focused]|r Debug counters enabled.")
        elseif arg == "off" then
            FocusedSettings.debug = false
            print("|cff00ff00[Focused]|r Debug counters disabled.")
        elseif arg == "reset" then
            if _G.Focused_Debug then
                for k, _ in pairs(_G.Focused_Debug) do
                    _G.Focused_Debug[k] = 0
                end
            end
            print("|cff00ff00[Focused]|r Debug counters reset.")
        else
            local d = _G.Focused_Debug
            if not d then
                print("|cffff0000[Focused]|r Debug counters not available.")
            else
                print("|cff00ff00[Focused]|r Debug=" .. tostring(FocusedSettings.debug == true))
                print(string.format(
                    " scanTicks=%d, renders=%d, coreUpdates=%d, markerTicks=%d, deferredSyncSecurePos=%d",
                    d.scanTicks or 0, d.renders or 0, d.coreUpdates or 0, d.markerTicks or 0,
                    d.deferredSyncSecurePos or 0))
            end
        end

    elseif msg == "help" or msg == "?" or msg == "" then
        PrintHelp()
    else
        print("|cffff0000[Focused]|r " .. GetLocalizedText("UNKNOWN_COMMAND_MSG") .. " " .. msg)
        PrintHelp()
    end
end
