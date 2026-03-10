local function SafeSetFocus(unit)
    if InCombatLockdown() then
        print("|cffff0000[Focused]|r " .. GetLocalizedText("CANNOT_SET_FOCUS_COMBAT"))
        return
    end
    if not unit or not UnitExists(unit) then
        print("|cffff0000[Focused]|r " .. GetLocalizedText("INVALID_UNIT"))
        return
    end

    focusGUID = UnitGUID(unit)
    focusName = UnitName(unit)

    if UnitIsUnit(unit, "player") then
        focusUnit = "player"
    elseif UnitIsUnit(unit, "target") then
        focusUnit = "target"
    end

    local token
    if UnitInParty(unit) or UnitInRaid(unit) then
        for i = 1, 4 do
            if UnitIsUnit("party" .. i, unit) then
                token = "party" .. i
                break
            end
        end
        if not token and IsInRaid() then
            for i = 1, 40 do
                if UnitIsUnit("raid" .. i, unit) then
                    token = "raid" .. i
                    break
                end
            end
        end
    end

    if token then
        focusUnit = token
    end

    FocusedSettings.ManuallyCleared = false
    FocusedSettings.ManuallyHidden = false
    FocusedSettings.ShowUI = true

    if type(Focused_CoreUpdate) == "function" then
        Focused_CoreUpdate(true)
    end
    if type(Focused_BroadcastFocus) == "function" then
        Focused_BroadcastFocus(true)
    end

    local frame = _G["FocusedUI"]
    if frame then
        frame:Show()
    end

    print("|cff00ff00[Focused]|r " .. GetLocalizedText("FOCUS_SET_MSG") .. " " ..
              (focusName or GetLocalizedText("UNKNOWN")))
end

local function SafeClearFocus()
    if type(Focused_ClearData) == "function" then
        Focused_ClearData()
    else
        if SlashCmdList["CLEARFOCUS"] then
            SlashCmdList["CLEARFOCUS"]()
        end
    end
end

local function ModifyMenu(_, parent, data)
    if parent and parent.CreateDivider then
        parent:CreateDivider()
    else
        return
    end

    local unit = data and data.unit
    if not unit or not UnitExists(unit) then
        return
    end

    if parent.CreateButton then
        parent:CreateButton(GetLocalizedText("MENU_SET_FOCUS"), function()
            SafeSetFocus(unit)
        end)

        if focusGUID then
            parent:CreateButton(GetLocalizedText("MENU_CLEAR_FOCUS"), function()
                SafeClearFocus()
            end)
        end
    end
end

local menuTags = {"MENU_UNIT_ENEMY_PLAYER", "MENU_UNIT_FRIEND", "MENU_UNIT_PARTY", "MENU_UNIT_PLAYER",
                  "MENU_UNIT_RAID_PLAYER", "MENU_UNIT_TARGET"}
if Menu and Menu.ModifyMenu then
    for _, tag in ipairs(menuTags) do
        Menu.ModifyMenu(tag, ModifyMenu)
    end
else
    print("|cffff0000[Focused]|r Error: Cannot modify unit menus (Menu API not found).")
end
