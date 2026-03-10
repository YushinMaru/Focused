local addonName, ns = ...
local M = {}
_G.FocusedAuras = M

local _, playerClass = UnitClass("player")

local MAX_BUFFS_CLASSIC = 12
local MAX_DEBUFFS_CLASSIC = 12
local MAX_AURAS_MODERN = 6

local SIZE_CLASSIC_NORMAL = 17
local SIZE_CLASSIC_LARGE = 20
local SIZE_MODERN_NORMAL = 14
local SIZE_MODERN_LARGE = 18

local collectedBuffs = {}
local collectedDebuffs = {}
local allModernAuras = {}

local dispelTypes = {
    ["PRIEST"] = {
        Magic = 6,
        Disease = 6
    },
    ["MAGE"] = {
        Curse = 6
    },
    ["PALADIN"] = {
        Magic = 6,
        Disease = 6,
        Poison = 6
    },
    ["DRUID"] = {
        Curse = 6,
        Poison = 6
    },
    ["SHAMAN"] = {
        Disease = 6,
        Poison = 6
    },
    ["WARLOCK"] = {
        Magic = 6
    }
}
local myDispelTypes = dispelTypes[playerClass] or {}

local spellPriorities = {
    ["Polymorph"] = 10,
    ["Fear"] = 10,
    ["Sap"] = 10,
    ["Repentance"] = 10,
    ["Hibernate"] = 10,
    ["Shackle Undead"] = 10,
    ["Mind Control"] = 10,
    ["Kidney Shot"] = 8,
    ["Cheap Shot"] = 8,
    ["Hammer of Justice"] = 8,
    ["Blind"] = 8,
    ["Gouge"] = 8,
    ["Bash"] = 8,
    ["Counterspell"] = 8,
    ["Silence"] = 8,
    ["Spell Lock"] = 8,
    ["Psychic Scream"] = 8,
    ["Intimidating Shout"] = 8,
    ["Freezing Trap"] = 8,
    ["Frost Nova"] = 7,
    ["Entangling Roots"] = 7,
    ["Hamstring"] = 5,
    ["Wing Clip"] = 5,
    ["Curse of Tongues"] = 5,
    ["Curse of Exhaustion"] = 5
}

local function HideAuraIcons(prefix, count)
    for i = 1, count do
        local btn = _G[prefix .. i]
        if btn then
            btn:Hide()
        end
    end
end

local function ApplySize(btn, isMine, isModern)
    if isModern then
        local currentW, currentH = btn:GetSize()
        if math.abs(currentW - SIZE_MODERN_NORMAL) > 0.1 then
            btn:SetSize(SIZE_MODERN_NORMAL, SIZE_MODERN_NORMAL)
        end
        return
    end

    local size = isMine and SIZE_CLASSIC_LARGE or SIZE_CLASSIC_NORMAL
    local currentW, currentH = btn:GetSize()
    if math.abs(currentW - size) > 0.1 then
        btn:SetSize(size, size)
    end
end

function M.UpdateAuras(unit)
    if not unit or not UnitExists(unit) then
        M.ClearAuras()
        return
    end

    local style = (FocusedSettings and FocusedSettings.UIStyle) or "classic"

    table.wipe(collectedBuffs)
    for i = 1, 40 do
        local name, icon, count, debuffType, duration, expirationTime, source, _, _, spellId = UnitBuff(unit, i)
        if not name then
            break
        end

        local isMine = (source == "player")
        local priority = 0
        if isMine then
            priority = priority + 1
        end

        table.insert(collectedBuffs, {
            name = name,
            icon = icon,
            count = count,
            debuffType = debuffType,
            duration = duration,
            expirationTime = expirationTime,
            isMine = isMine,
            priority = priority,
            index = i,
            filter = "HELPFUL"
        })
    end

    table.wipe(collectedDebuffs)
    for i = 1, 40 do
        local name, icon, count, debuffType, duration, expirationTime, source, _, _, spellId = UnitDebuff(unit, i)
        if not name then
            break
        end

        local isMine = (source == "player")
        local priority = 0

        if spellPriorities[name] then
            priority = spellPriorities[name]
        end
        if isMine then
            priority = priority + 2
        end
        if debuffType and myDispelTypes[debuffType] then
            priority = priority + myDispelTypes[debuffType]
        end

        table.insert(collectedDebuffs, {
            name = name,
            icon = icon,
            count = count,
            debuffType = debuffType,
            duration = duration,
            expirationTime = expirationTime,
            isMine = isMine,
            priority = priority,
            index = i,
            filter = "HARMFUL"
        })
    end

    local function AuraSort(a, b)
        return a.priority > b.priority
    end
    table.sort(collectedBuffs, AuraSort)
    table.sort(collectedDebuffs, AuraSort)

    if style == "modern" then
        table.wipe(allModernAuras)
        for _, d in ipairs(collectedDebuffs) do
            table.insert(allModernAuras, d)
        end
        for _, b in ipairs(collectedBuffs) do
            table.insert(allModernAuras, b)
        end
        table.sort(allModernAuras, AuraSort)

        local showSettings = true
        if FocusedSettings and FocusedSettings.EnableSettingsButton == false then
            showSettings = false
        end
        local modernCap = showSettings and 5 or 6

        for i = 1, MAX_AURAS_MODERN do
            local btn = _G["FocusedModernAura" .. i]
            local aura = allModernAuras[i]

            if i > modernCap or not aura or not btn then
                if btn then
                    btn:Hide()
                end
            else
                btn.unit = unit
                btn.filter = aura.filter
                btn:SetID(aura.index)
                btn.isLarge = false

                ApplySize(btn, aura.isMine, true)

                local icon = _G[btn:GetName() .. "Icon"]
                local count = _G[btn:GetName() .. "Count"]
                local cd = _G[btn:GetName() .. "Cooldown"]
                local border = _G[btn:GetName() .. "Border"]

                if icon then
                    icon:SetTexture(aura.icon)
                end
                if count then
                    count:SetText(aura.count > 1 and aura.count or "")
                    if aura.count > 1 then
                        count:Show()
                    else
                        count:Hide()
                    end
                end
                if cd then
                    if aura.duration and aura.duration > 0 then
                        cd:SetCooldown(aura.expirationTime - aura.duration, aura.duration)
                        cd:Show()
                    else
                        cd:Hide()
                    end
                end
                if border then
                    if aura.filter == "HARMFUL" then
                        local color = DebuffTypeColor[aura.debuffType] or DebuffTypeColor["none"]
                        border:SetVertexColor(color.r, color.g, color.b)
                        border:Show()
                    else
                        border:Hide()
                    end
                end
                btn:Show()
            end
        end

        HideAuraIcons("FocusedClassicBuff", MAX_BUFFS_CLASSIC)
        HideAuraIcons("FocusedClassicDebuff", MAX_DEBUFFS_CLASSIC)

    else
        -- CLASSIC
        for i = 1, MAX_BUFFS_CLASSIC do
            local btn = _G["FocusedClassicBuff" .. i]
            local aura = collectedBuffs[i]

            if not aura or not btn then
                if btn then
                    btn:Hide()
                end
            else
                btn.unit = unit
                btn:SetID(aura.index)
                btn.isLarge = aura.isMine

                ApplySize(btn, aura.isMine, false)

                local icon = _G[btn:GetName() .. "Icon"]
                local count = _G[btn:GetName() .. "Count"]
                local cd = _G[btn:GetName() .. "Cooldown"]

                if icon then
                    icon:SetTexture(aura.icon)
                end
                if count then
                    count:SetText(aura.count > 1 and aura.count or "")
                    if aura.count > 1 then
                        count:Show()
                    else
                        count:Hide()
                    end
                end
                if cd then
                    if aura.duration and aura.duration > 0 then
                        cd:SetCooldown(aura.expirationTime - aura.duration, aura.duration)
                        cd:Show()
                    else
                        cd:Hide()
                    end
                end
                btn:Show()
            end
        end

        for i = 1, MAX_DEBUFFS_CLASSIC do
            local btn = _G["FocusedClassicDebuff" .. i]
            local aura = collectedDebuffs[i]

            if not aura or not btn then
                if btn then
                    btn:Hide()
                end
            else
                btn.unit = unit
                btn:SetID(aura.index)
                btn.isLarge = aura.isMine

                ApplySize(btn, aura.isMine, false)

                local icon = _G[btn:GetName() .. "Icon"]
                local count = _G[btn:GetName() .. "Count"]
                local cd = _G[btn:GetName() .. "Cooldown"]
                local border = _G[btn:GetName() .. "Border"]

                if icon then
                    icon:SetTexture(aura.icon)
                end
                if count then
                    count:SetText(aura.count > 1 and aura.count or "")
                    if aura.count > 1 then
                        count:Show()
                    else
                        count:Hide()
                    end
                end
                if cd then
                    if aura.duration and aura.duration > 0 then
                        cd:SetCooldown(aura.expirationTime - aura.duration, aura.duration)
                        cd:Show()
                    else
                        cd:Hide()
                    end
                end
                if border then
                    local color = DebuffTypeColor[aura.debuffType] or DebuffTypeColor["none"]
                    border:SetVertexColor(color.r, color.g, color.b)
                    border:Show()
                end
                btn:Show()
            end
        end

        HideAuraIcons("FocusedModernAura", MAX_AURAS_MODERN)

        if FocusedLayouts and FocusedLayouts.EnforceCrowding then
            FocusedLayouts:EnforceCrowding()
        end
    end
end

function M.ClearAuras()
    HideAuraIcons("FocusedClassicBuff", MAX_BUFFS_CLASSIC)
    HideAuraIcons("FocusedClassicDebuff", MAX_DEBUFFS_CLASSIC)
    HideAuraIcons("FocusedModernAura", MAX_AURAS_MODERN)
end

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("UNIT_AURA")
eventFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
eventFrame:SetScript("OnEvent", function(self, event, unit)
    if event == "UNIT_AURA" then
        if focusUnit and UnitIsUnit(unit, focusUnit) then
            M.UpdateAuras(focusUnit)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then
        M.ClearAuras()
    end
end)

if Focused_CoreUpdate then
    hooksecurefunc("Focused_CoreUpdate", function()
        if focusUnit then
            M.UpdateAuras(focusUnit)
        end
    end)
end
