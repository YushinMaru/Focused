local addonName, addon = ...

if not addon then
    addon = {}
end

function addon:GetText(key)
    return GetLocalizedText(key)
end

_G[addonName] = addon

local function InitDB()
    if ns and ns.Database and ns.Database.Init then
        ns.Database:Init()
    else

        if not FocusedDB then
            FocusedDB = {}
        end
        _G.FocusedSettings = FocusedDB
    end
end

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

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")

eventFrame:SetScript("OnEvent", function(self, event, arg1)
    if event == "ADDON_LOADED" and arg1 == addonName then
        InitDB()
        self:UnregisterEvent("ADDON_LOADED")

    elseif event == "PLAYER_LOGIN" then

        if not FocusedSettings then
            InitDB()
        end

        local version = GetAddOnMetadata(addonName, "Version") or "1.0"

        if not FocusedSettings.SuppressLoginMessage then
            local msg = (GetLocalizedText and GetLocalizedText("WELCOME_MESSAGE")) or
                            "Version %s loaded. Type /fc for options."
            print("|cff00ff00[Focused]|r " .. string.format(msg, version))
        end

        if Focused_ApplyLayout then
            Focused_ApplyLayout(FocusedSettings.UIStyle or "classic")
        end
        if FocusedTargeting and FocusedTargeting.UpdateRealMacro then
            FocusedTargeting.UpdateRealMacro()
        end
        if FocusedTargeting and FocusedTargeting.UpdateClassCCMacros then
            FocusedTargeting.UpdateClassCCMacros()
        end
    end
end)
