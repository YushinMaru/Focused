local addonName, addon = ...

_G.FocusedTargeting = _G.FocusedTargeting or {}
local M = _G.FocusedTargeting

local DEBUG_MODE = false

local function dbg(msg)
    if DEBUG_MODE then
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ffff[FC-Debug]|r " .. tostring(msg))
    end
end

local function GetClientVersionType()
    local version, build, date, tocVersion = GetBuildInfo()
    if tocVersion >= 11500 and tocVersion < 20000 then
        return "ERA"
    elseif tocVersion >= 20000 and tocVersion < 30000 then
        return "TBC"
    elseif tocVersion >= 30000 then
        return "MODERN"
    end
    return "ERA"
end

local SpellDB = {
    ["ERA"] = {
        ["WARRIOR"] = {6552, 72, 5246, 12809, 20252, 3411, 676},
        ["ROGUE"] = {1766, 6770, 1833, 1776, 2094, 408},
        ["HUNTER"] = {19503, 19386, 19577, 3034},
        ["MAGE"] = {2139, 118, 475},
        ["WARLOCK"] = {19647, 5782, 6358, 710, 1098, 1714, 19505},
        ["PRIEST"] = {9484, 605, 527, 552, 528, 15487},
        ["DRUID"] = {339, 2637, 16979, 9005, 8946, 2782, 2893},
        ["PALADIN"] = {853, 20066, 10326, 4987, 1152, 1044, 10278},
        ["SHAMAN"] = {8042, 8056, 370, 526, 2870}
    },
    ["TBC"] = {
        ["WARRIOR"] = {6552, 72, 5246, 12809, 20252, 3411, 676},
        ["ROGUE"] = {1766, 6770, 1833, 1776, 2094, 408, 26679},
        ["HUNTER"] = {34490, 19503, 19386, 19577, 3034},
        ["MAGE"] = {2139, 118, 475},
        ["WARLOCK"] = {19647, 5782, 6358, 710, 1098, 1714, 19505},
        ["PRIEST"] = {9484, 605, 527, 552, 528, 15487, 32375},
        ["DRUID"] = {339, 2637, 16979, 9005, 33786, 8946, 2782, 2893},
        ["PALADIN"] = {853, 20066, 10326, 4987, 1152, 1044, 10278},
        ["SHAMAN"] = {8042, 8056, 370, 526, 2870}
    }
}

M.HelpfulSpells = {
    [3411] = true, -- Intervene
    [475] = true, -- Remove Lesser Curse
    [552] = true, -- Abolish Disease
    [528] = true, -- Cure Disease
    [8946] = true, -- Cure Poison
    [2782] = true, -- Remove Curse
    [2893] = true, -- Abolish Poison
    [4987] = true, -- Cleanse
    [1152] = true, -- Purify
    [1044] = true, -- Blessing of Freedom
    [10278] = true, -- Blessing of Protection
    [2870] = true, -- Cure Disease
    [526] = true -- Cure Poison
}

M.DualSpells = {
    [527] = true, -- Dispel Magic
    [19505] = true -- Devour Magic
}

local CLIENT_VERSION = GetClientVersionType()
M.ClassCCSpells = SpellDB[CLIENT_VERSION] or SpellDB["ERA"]

local MACRO_SET_FOCUS = (GetLocalizedText and GetLocalizedText("MACRO_NAME_SET_FOCUS")) or "Set Focus"
local MACRO_TARGET_FOCUS = (GetLocalizedText and GetLocalizedText("MACRO_NAME_TARGET_FOCUS")) or "Target Focus"

if MACRO_SET_FOCUS == "MACRO_NAME_SET_FOCUS" then
    MACRO_SET_FOCUS = "Set Focus"
end
if MACRO_TARGET_FOCUS == "MACRO_NAME_TARGET_FOCUS" then
    MACRO_TARGET_FOCUS = "Target Focus"
end

local lastMacroText = nil
local CORE_MACROS = {MACRO_SET_FOCUS, MACRO_TARGET_FOCUS}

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

local function GetLearnedSpellName(baseID)
    local name = GetSpellInfo(baseID)
    if not name then
        return nil
    end

    if type(name) ~= "string" or tonumber(name) then
        return nil
    end

    local slot = GetSpellBookItemInfo(name)
    if slot then
        return name
    end
    return nil
end

local function ResolveFocusNameForMacro()

    if focusUnit and UnitExists(focusUnit) then
        local full = GetFullName(focusUnit)
        if full then
            return full
        end
    end

    return focusName
end

local lastMacroWarnTime = 0

function M.MacrosNeedCreation(verbose)
    local missingCount = 0
    local missingList = {}

    for _, name in ipairs(CORE_MACROS) do
        if GetMacroIndexByName(name) == 0 then
            if not verbose then
                return true
            end
            missingCount = missingCount + 1
            table.insert(missingList, name)
        end
    end

    local _, class = UnitClass("player")
    if class and M.ClassCCSpells[class] then
        for _, baseID in ipairs(M.ClassCCSpells[class]) do
            local name = GetLearnedSpellName(baseID)
            if name and type(name) == "string" and not tonumber(name) then
                if GetMacroIndexByName("FC " .. name) == 0 then
                    if not verbose then
                        return true
                    end
                    missingCount = missingCount + 1
                    table.insert(missingList, "FC " .. name)
                end
            end
        end
    end

    if verbose and missingCount > 0 then
        local now = GetTime()
        if (now - lastMacroWarnTime) > 5 then
            lastMacroWarnTime = now

            local listStr = table.concat(missingList, ", ")
            local msg = string.format("|cff00ffff[Focused]|r |cffff0000%s %s|r",
                GetLocalizedText("MSG_MISSING_MACROS_DETECTED") or "Missing macros", listStr)
            print(msg)

            print("|cff00ffff[Focused]|r " ..
                      (GetLocalizedText("MSG_OPEN_SETTINGS_TO_FIX") or "Open Settings > Update Macros to fix"))
        end
    end

    return missingCount > 0
end

function M.EnsureBaseMacros()
    if InCombatLockdown() then
        return
    end

    local created = false

    if GetMacroIndexByName(MACRO_SET_FOCUS) == 0 then
        CreateMacro(MACRO_SET_FOCUS, "Inv_misc_eye_02", "/fc set", nil)
        dbg("Created Base Macro: " .. MACRO_SET_FOCUS)
        print("  - " .. MACRO_SET_FOCUS)
        created = true
    end

    if GetMacroIndexByName(MACRO_TARGET_FOCUS) == 0 then
        CreateMacro(MACRO_TARGET_FOCUS, "Inv_misc_grouplooking", "/target focus", 1)
        dbg("Created Base Macro: " .. MACRO_TARGET_FOCUS)
        print("  - " .. MACRO_TARGET_FOCUS)
        created = true
    end

    if M.UpdateRealMacro then
        M.UpdateRealMacro()
    end

    return created
end

function M.UpdateClassCCMacros(createMissing)
    if InCombatLockdown() then
        return
    end

    local createdCount = 0
    local createdNames = {}

    if createMissing then

        if M.MacrosNeedCreation(false) then
            print("|cff00ff00[Focused]|r " .. GetLocalizedText("MACRO_CREATED_MSG"))
        end

        if M.EnsureBaseMacros() then
            createdCount = createdCount + 1
        end
    end

    if not M.ClassCCSpells then
        return
    end

    local _, class = UnitClass("player")
    if not class or not M.ClassCCSpells[class] then
        return
    end

    local token = focusUnitStable

    local safeFocusName = ResolveFocusNameForMacro()

    local hasName = (safeFocusName and safeFocusName ~= "" and safeFocusName ~= GetLocalizedText("INVALID_LOST") and
                        safeFocusName ~= GetLocalizedText("NONE") and safeFocusName ~= GetLocalizedText("NO_FOCUS_SET"))

    local focusMouseover = FocusedSettings and FocusedSettings.EnableFocusMouseover
    local targetMouseover = FocusedSettings and FocusedSettings.EnableTargetMouseover
    local modKey = FocusedSettings and FocusedSettings.FocusCastModifier or "NONE"

    for _, baseID in ipairs(M.ClassCCSpells[class]) do
        local spellName = GetLearnedSpellName(baseID)

        if spellName and type(spellName) == "string" and not tonumber(spellName) then
            local macroName = "FC " .. spellName
            local idx = GetMacroIndexByName(macroName)
            local logicText = ""

            local condition = "harm"
            if M.HelpfulSpells[baseID] then
                condition = "help"
            elseif M.DualSpells[baseID] then
                condition = "exists"
            end

            local moCond = string.format("@mouseover,%s", condition)

            if not hasName then
                logicText = "/use " .. spellName

            elseif modKey ~= "NONE" then
                local mod = "mod:" .. modKey:lower()
                local nomod = "nomod"

                local targetPart = ""
                if targetMouseover then
                    targetPart = string.format("/use [%s,%s]%s;[%s]%s", moCond, nomod, spellName, nomod, spellName)
                else
                    targetPart = string.format("/use [%s]%s", nomod, spellName)
                end

                if token then
                    local tokenCond = string.format("[@%s,%s]", token, mod)
                    local moPart = focusMouseover and string.format("[%s][%s]%s;", mod, moCond, spellName) or ""
                    logicText = string.format("/use %s%s%s;%s", moPart, tokenCond, spellName, targetPart:sub(6))
                else
                    local focusPart = ""
                    if focusMouseover then
                        local line1 = string.format("/use [%s,%s]%s", mod, moCond, spellName)
                        local line2 = string.format("/stopmacro [%s,%s][nomod]", mod, moCond)
                        local line3 = string.format("/targetexact %s\n/use %s\n/targetlasttarget", safeFocusName,
                            spellName)
                        focusPart = string.format("%s\n%s\n%s", line1, line2, line3)
                    else
                        focusPart = string.format("/stopmacro [nomod]\n/targetexact %s\n/use %s\n/targetlasttarget",
                            safeFocusName, spellName)
                    end
                    logicText = string.format("%s\n%s", targetPart, focusPart)
                end

            else
                if token then
                    if focusMouseover then
                        logicText = string.format("/use [%s]%s;[@%s]%s", moCond, spellName, token, spellName)
                    else
                        logicText = string.format("/use [@%s]%s", token, spellName)
                    end
                else
                    if focusMouseover then
                        logicText = string.format(
                            "/use [%s]%s\n/stopmacro [%s]\n/targetexact %s\n/use %s\n/targetlasttarget", moCond,
                            spellName, moCond, safeFocusName, spellName)
                    else
                        logicText = string.format("/targetexact %s\n/use %s\n/targetlasttarget", safeFocusName,
                            spellName)
                    end
                end
            end

            local finalBody = "#showtooltip\n" .. logicText
            if string.len(finalBody) > 255 then
                finalBody = logicText
            end

            if idx > 0 then
                local _, _, body = GetMacroInfo(idx)
                if body ~= finalBody then
                    EditMacro(idx, macroName, "INV_Misc_QuestionMark", finalBody)
                    dbg("Updated [" .. macroName .. "]")
                end
            elseif createMissing then
                CreateMacro(macroName, "INV_Misc_QuestionMark", finalBody, 1)
                dbg("Created [" .. macroName .. "]")

                createdCount = createdCount + 1
                table.insert(createdNames, macroName)
            end
        end
    end

    if #createdNames > 0 then
        for _, name in ipairs(createdNames) do
            print("  - " .. name)
        end
    end
end

local pendingRealMacroUpdate = false
local realMacroUpdateFrame

local function ScheduleRealMacroUpdate()
    pendingRealMacroUpdate = true
    if not realMacroUpdateFrame then
        realMacroUpdateFrame = CreateFrame("Frame")
        realMacroUpdateFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        realMacroUpdateFrame:SetScript("OnEvent", function(self)
            if not pendingRealMacroUpdate then
                self:UnregisterEvent("PLAYER_REGEN_ENABLED")
                return
            end
            pendingRealMacroUpdate = false
            if M.UpdateRealMacro then
                M.UpdateRealMacro()
            end
            self:UnregisterEvent("PLAYER_REGEN_ENABLED")
        end)
    else
        realMacroUpdateFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
    end
end

local function UpdateRealMacro()
    if InCombatLockdown() then
        ScheduleRealMacroUpdate()
        return
    end

    local safeFocusName = ResolveFocusNameForMacro()

    local noFocus =
        (not safeFocusName) or (safeFocusName == "") or (safeFocusName == GetLocalizedText("INVALID_LOST")) or
            (safeFocusName == GetLocalizedText("NONE")) or (safeFocusName == GetLocalizedText("NO_FOCUS_SET"))

    local token = (not noFocus) and focusUnitStable or nil

    local newText
    if noFocus then
        newText = "/stopmacro"
    elseif token then
        newText = string.format("/target [@%s]", token)
    else
        newText = string.format("/targetexact %s", safeFocusName)
    end

    if newText ~= lastMacroText then
        local idx = GetMacroIndexByName(MACRO_TARGET_FOCUS)
        if idx > 0 then
            EditMacro(idx, MACRO_TARGET_FOCUS, nil, newText, 1, 1)
        end
        lastMacroText = newText
    end
end

M.UpdateRealMacro = UpdateRealMacro

local loginScan = CreateFrame("Frame")
loginScan:RegisterEvent("PLAYER_ENTERING_WORLD")
loginScan:SetScript("OnEvent", function(self)
    C_Timer.After(3, function()
        if M.MacrosNeedCreation then
            M.MacrosNeedCreation(true)
        end

        if M.UpdateClassCCMacros then
            M.UpdateClassCCMacros(false)
        end
    end)
    self:UnregisterAllEvents()
end)

_G.FocusedTargeting = M
