local addonName, ns = ...

local function GetFocusUnit()
    return _G.focusUnit
end

local function GetSettings()
    if _G.FocusedSettings then
        return _G.FocusedSettings
    elseif _G.FocusedDB and _G.FocusedDB.profiles and _G.FocusedDB.currentProfile then
        return _G.FocusedDB.profiles[_G.FocusedDB.currentProfile]
    end
    return {}
end

local function SetTextIfChanged(fs, text)
    if fs and fs:GetText() ~= text then
        fs:SetText(text)
    end
end

local function SetValueIfChanged(bar, value)
    if bar and bar:GetValue() ~= value then
        bar:SetValue(value)
    end
end

local function SetWidthIfChanged(frame, width)
    if frame and frame:GetWidth() ~= width then
        frame:SetWidth(width)
    end
end

FocusedLayouts = {}
local M = FocusedLayouts
M.modern = {}
M.classic = {}

local sharedFont, sharedSize, sharedOutline = GameFontNormal:GetFont(), 11, "OUTLINE"

local CLASS_ICON_TCOORDS = {
    ["WARRIOR"] = {0, 0.25, 0, 0.25},
    ["MAGE"] = {0.25, 0.49609375, 0, 0.25},
    ["ROGUE"] = {0.49609375, 0.7421875, 0, 0.25},
    ["DRUID"] = {0.7421875, 0.98828125, 0, 0.25},
    ["HUNTER"] = {0, 0.25, 0.25, 0.5},
    ["SHAMAN"] = {0.25, 0.49609375, 0.25, 0.5},
    ["PRIEST"] = {0.49609375, 0.7421875, 0.25, 0.5},
    ["WARLOCK"] = {0.7421875, 0.98828125, 0.25, 0.5},
    ["PALADIN"] = {0, 0.25, 0.5, 0.75},
    ["DEATHKNIGHT"] = {0.25, 0.5, 0.5, 0.75}
}

local function CreateClassicAuraButton(name, parent, isDebuff)
    local btn = CreateFrame("Button", name, parent, "BackdropTemplate")
    btn:SetSize(17, 17)
    btn:Hide()

    btn:SetFrameLevel(parent:GetFrameLevel() + 5)

    local icon = btn:CreateTexture(name .. "Icon", "BACKGROUND")
    icon:SetAllPoints(true)

    local cd = CreateFrame("Cooldown", name .. "Cooldown", btn, "CooldownFrameTemplate")
    cd:SetAllPoints(true)
    cd:SetReverse(true)
    if cd.SetHideCountdownNumbers then
        cd:SetHideCountdownNumbers(true)
    end
    cd:Hide()

    local count = btn:CreateFontString(name .. "Count", "OVERLAY", "NumberFontNormalSmall")
    count:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 1, 0)
    count:SetJustifyH("RIGHT")

    local border = btn:CreateTexture(name .. "Border", "OVERLAY")
    border:SetTexture("Interface\\Buttons\\UI-Debuff-Overlays")
    border:SetTexCoord(0.296875, 0.5703125, 0, 0.515625)
    border:SetPoint("TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", 1, -1)
    border:Hide()

    local stealable = btn:CreateTexture(name .. "Stealable", "OVERLAY")
    stealable:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Stealable")
    stealable:SetPoint("TOPLEFT", -3, 3)
    stealable:SetPoint("BOTTOMRIGHT", 3, -3)
    stealable:SetBlendMode("ADD")
    stealable:Hide()

    btn:EnableMouse(true)
    btn:SetScript("OnEnter", function(self)
        if not self.unit then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT", 15, -25)
        if isDebuff then
            GameTooltip:SetUnitDebuff(self.unit, self:GetID())
        else
            GameTooltip:SetUnitBuff(self.unit, self:GetID())
        end
    end)
    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return btn
end

local function CreateModernAuraButton(name, parent)
    local btn = CreateFrame("Button", name, parent, "BackdropTemplate")
    btn:SetSize(14, 14)
    btn:Hide()

    btn:SetFrameLevel(parent:GetFrameLevel() + 5)

    local icon = btn:CreateTexture(name .. "Icon", "BACKGROUND")
    icon:SetAllPoints(true)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    local cd = CreateFrame("Cooldown", name .. "Cooldown", btn, "CooldownFrameTemplate")
    cd:SetAllPoints(true)
    cd:SetReverse(true)
    cd:SetDrawEdge(true)
    if cd.SetHideCountdownNumbers then
        cd:SetHideCountdownNumbers(true)
    end
    cd:Hide()

    local count = btn:CreateFontString(name .. "Count", "OVERLAY", "NumberFontNormalSmall")
    count:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 1, -1)
    count:SetJustifyH("RIGHT")
    count:SetFont(GameFontNormal:GetFont(), 10, "OUTLINE")

    local border = btn:CreateTexture(name .. "Border", "OVERLAY")
    border:SetTexture("Interface\\Buttons\\UI-Debuff-Overlays")
    border:SetTexCoord(0.296875, 0.5703125, 0, 0.515625)
    border:SetPoint("TOPLEFT", -1, 1)
    border:SetPoint("BOTTOMRIGHT", 1, -1)
    border:Hide()

    local stealable = btn:CreateTexture(name .. "Stealable", "OVERLAY")
    stealable:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame-Stealable")
    stealable:SetPoint("TOPLEFT", -2, 2)
    stealable:SetPoint("BOTTOMRIGHT", 2, -2)
    stealable:SetBlendMode("ADD")
    stealable:Hide()

    btn:EnableMouse(true)
    btn:SetScript("OnEnter", function(self)
        if not self.unit then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT", 15, -20)
        if self.filter == "HARMFUL" then
            GameTooltip:SetUnitDebuff(self.unit, self:GetID())
        else
            GameTooltip:SetUnitBuff(self.unit, self:GetID())
        end
    end)
    btn:SetScript("OnLeave", function()
        GameTooltip:Hide()
    end)
    return btn
end

function M:CreateLayout_Classic(parent)
    local layout = CreateFrame("Frame", "FocusedClassicLayoutGroup", parent)
    layout:SetAllPoints(true)

    local mainOverlay = CreateFrame("Frame", nil, layout)
    mainOverlay:SetAllPoints(true)
    mainOverlay:SetFrameLevel(layout:GetFrameLevel() + 4)

    local bg = mainOverlay:CreateTexture("FocusedBG_Classic", "ARTWORK")
    bg:SetSize(200, 90)
    bg:SetPoint("TOPLEFT", 0, 0)
    bg:SetTexture("Interface\\TargetingFrame\\UI-TargetingFrame")
    bg:SetTexCoord(0.1, 0.87, 0, 0.7)
    M.classic.backdrop = bg

    local portrait = layout:CreateTexture("FocusedPortrait_Classic", "BACKGROUND")
    portrait:SetSize(60, 60)
    portrait:SetPoint("TOPRIGHT", -13, -14)
    M.classic.portrait = portrait

    local mask = layout:CreateMaskTexture()
    mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
    mask:SetAllPoints(portrait)
    portrait:AddMaskTexture(mask)

    local portraitOverlay = mainOverlay:CreateTexture("FocusedPortraitOverlay_Classic", "OVERLAY")
    portraitOverlay:SetSize(20, 20)
    portraitOverlay:SetPoint("BOTTOMLEFT", portrait, "BOTTOMLEFT", 2, 2)
    portraitOverlay:Hide()
    M.classic.portraitOverlay = portraitOverlay

    local iconFrame = CreateFrame("Frame", "FocusedIcons_Classic", layout)
    iconFrame:SetAllPoints(true)
    iconFrame:SetFrameLevel(layout:GetFrameLevel() + 10)

    local leaderIcon = iconFrame:CreateTexture("FocusedLeaderIcon_Classic", "OVERLAY")
    leaderIcon:SetSize(16, 16)
    leaderIcon:SetPoint("TOPLEFT", portrait, "TOPLEFT", 0, 0)
    leaderIcon:SetTexture("Interface\\GroupFrame\\UI-Group-LeaderIcon")
    leaderIcon:Hide()
    M.classic.leaderIcon = leaderIcon

    local pvpIcon = iconFrame:CreateTexture("FocusedPVPIcon_Classic", "OVERLAY")
    pvpIcon:SetSize(64, 64)
    pvpIcon:SetPoint("CENTER", portrait, "RIGHT", -4, 0)
    pvpIcon:Hide()
    M.classic.pvpIcon = pvpIcon

    local nameFrame = CreateFrame("Frame", "FocusedNameFrame_Classic", layout)
    nameFrame:SetSize(120, 17)
    nameFrame:SetPoint("TOPLEFT", 5, -23)
    M.classic.nameFrame = nameFrame

    local nameBG = nameFrame:CreateTexture(nil, "BACKGROUND")
    nameBG:SetAllPoints(true)
    nameBG:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    M.classic.nameBG = nameBG

    local nameText = mainOverlay:CreateFontString("FocusedNameText_Classic", "OVERLAY", "TextStatusBarText")
    nameText:SetFont("Fonts\\FRIZQT__.TTF", 10, "THINOUTLINE")
    nameText:SetTextColor(1, 1, 1)
    nameText:SetSize(100, 20)
    nameText:SetPoint("CENTER", nameFrame, "CENTER", 0, 0)
    M.classic.name = nameText

    local levelFrame = CreateFrame("Frame", "FocusedLevelFrame_Classic", mainOverlay)
    levelFrame:SetSize(20, 20)
    levelFrame:SetPoint("BOTTOMRIGHT", -9.5, 13.3)
    M.classic.levelFrame = levelFrame

    local levelText = levelFrame:CreateFontString("FocusedLevelText_Classic", "OVERLAY", "TextStatusBarText")
    levelText:SetFont("Fonts\\FRIZQT__.TTF", 11, "THINOUTLINE")
    levelText:SetTextColor(1, 0.8, 0)
    levelText:SetSize(20, 20)
    levelText:SetPoint("CENTER", 1, 0)
    M.classic.level = levelText

    local healthFrame = CreateFrame("Frame", "FocusedHealthFrame_Classic", layout)
    healthFrame:SetSize(120, 10)
    healthFrame:SetPoint("TOPLEFT", 5, -42)
    M.classic.healthFrame = healthFrame

    local healthBG = healthFrame:CreateTexture(nil, "BACKGROUND")
    healthBG:SetAllPoints(true)
    healthBG:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    healthBG:SetVertexColor(0.1, 0.1, 0.1, 1)

    local healthBar = healthFrame:CreateTexture("FocusedHealthBar_Classic", "BACKGROUND")
    healthBar:SetPoint("TOPLEFT")
    healthBar:SetPoint("BOTTOMLEFT")
    healthBar:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    healthBar:SetVertexColor(0.0, 1.0, 0.0, 1.0)
    M.classic.healthBar = healthBar

    local healthText = mainOverlay:CreateFontString("FocusedHealthText_Classic", "OVERLAY", "TextStatusBarText")
    healthText:SetFont("Fonts\\ARIALN.TTF", 13, "THINOUTLINE")
    healthText:SetTextColor(1, 1, 1)
    healthText:SetPoint("CENTER", healthFrame, "CENTER", 0, 0)
    healthText:SetSize(120, 10)
    M.classic.healthText = healthText

    local powerFrame = CreateFrame("Frame", "FocusedPowerFrame_Classic", layout)
    powerFrame:SetSize(120, 8)
    powerFrame:SetPoint("TOPLEFT", 5, -54)
    M.classic.powerFrame = powerFrame

    local powerBG = powerFrame:CreateTexture(nil, "BACKGROUND")
    powerBG:SetAllPoints(true)
    powerBG:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    powerBG:SetVertexColor(0.1, 0.1, 0.1, 1)

    local powerBar = powerFrame:CreateTexture("FocusedPowerBar_Classic", "BACKGROUND")
    powerBar:SetPoint("TOPLEFT")
    powerBar:SetPoint("BOTTOMLEFT")
    powerBar:SetTexture("Interface\\TargetingFrame\\UI-StatusBar")
    powerBar:SetVertexColor(0.0, 0.0, 1.0, 1.0)
    M.classic.manaBar = powerBar

    local powerText = mainOverlay:CreateFontString("FocusedPowerText_Classic", "OVERLAY", "TextStatusBarText")
    powerText:SetFont("Fonts\\ARIALN.TTF", 13, "THINOUTLINE")
    powerText:SetTextColor(1, 1, 1)
    powerText:SetPoint("CENTER", powerFrame, "CENTER", 0, 0)
    powerText:SetSize(120, 8)
    M.classic.manaText = powerText

    local targetText = mainOverlay:CreateFontString("FocusedTargetText_Classic", "OVERLAY", "GameFontNormalSmall")
    targetText:SetPoint("TOP", powerFrame, "BOTTOM", 0, -5)
    M.classic.target = targetText
    targetText:Hide()

    local focusMarkerIcon = mainOverlay:CreateTexture("focusMarkerIcon_Classic", "OVERLAY", nil, 7)
    focusMarkerIcon:SetSize(26, 26)
    focusMarkerIcon:SetPoint("TOP", portrait, "TOP", 0, 12)
    focusMarkerIcon:Hide()
    M.classic.focusMarker = focusMarkerIcon

    local targetMarkerIcon = mainOverlay:CreateTexture("targetMarkerIcon_Classic", "OVERLAY", nil, 7)
    targetMarkerIcon:SetSize(24, 24)
    targetMarkerIcon:SetPoint("LEFT", targetText, "LEFT", -16, -1)
    targetMarkerIcon:Hide()
    M.classic.targetMarker = targetMarkerIcon

    M.classic.targetLevel = nil

    local castFrame = CreateFrame("Frame", "FocusedCastFrame_Classic", layout)
    castFrame:SetSize(150, 10)
    castFrame:SetPoint("TOP", -3, -130)

    local castIcon = castFrame:CreateTexture(nil, "ARTWORK")
    castIcon:SetSize(16, 16)
    castIcon:SetPoint("RIGHT", castFrame, "LEFT", -5, 0)
    castIcon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    M.classic.castIcon = castIcon

    local castBG = castFrame:CreateTexture(nil, "BACKGROUND")
    castBG:SetPoint("TOPLEFT", 1, -1)
    castBG:SetPoint("BOTTOMRIGHT", -1, 1)
    castBG:SetColorTexture(0, 0, 0, 0.5)

    local castBar = CreateFrame("StatusBar", "FocusedCastBar_Classic", castFrame)
    castBar:SetPoint("TOPLEFT", 1, -1)
    castBar:SetPoint("BOTTOMRIGHT", -1, 1)
    castBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    castBar:SetStatusBarColor(1.0, 0.7, 0.0)
    M.classic.castBar = castBar

    local border = castBar:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\CastingBar\\UI-CastingBar-Border-Small")
    border:SetSize(197, 49)
    border:SetPoint("CENTER", 0, 0)
    M.classic.castBorder = border

    local castText = castBar:CreateFontString("FocusedCastText_Classic", "OVERLAY", "GameFontHighlight")
    castText:SetSize(145, 14)
    castText:SetPoint("TOP", castFrame, "TOP", 0, 2)
    M.classic.castText = castText

    local castTimer = castBar:CreateFontString("FocusedCastTimer_Classic", "OVERLAY", "GameFontHighlight")
    castTimer:SetPoint("RIGHT", castBar, "RIGHT", -2, 0)
    M.classic.castTimer = castTimer

    local spark = castBar:CreateTexture(nil, "OVERLAY")
    spark:SetTexture("Interface\\CastingBar\\UI-CastingBar-Spark")
    spark:SetBlendMode("ADD")
    spark:SetSize(32, 32)
    spark:SetPoint("CENTER", castBar, "LEFT", 0, 0)
    M.classic.castSpark = spark

    local flash = castBar:CreateTexture(nil, "OVERLAY")
    flash:SetTexture("Interface\\CastingBar\\UI-CastingBar-Flash-Small")
    flash:SetBlendMode("ADD")
    flash:SetSize(197, 49)
    flash:SetPoint("CENTER", 0, 0)
    flash:Hide()
    M.classic.castFlash = flash

    castFrame:Hide()
    M.classic.castFrame = castFrame

    local targetFrame = CreateFrame("Frame", "FocusedTargetFrame_Classic", layout)
    targetFrame:SetSize(93, 45)
    targetFrame:SetPoint("TOPLEFT", bg, "TOPLEFT", 85, -54)
    targetFrame:SetScale(0.98)

    targetFrame:SetFrameLevel(layout:GetFrameLevel() + 20)
    M.classic.targetFrame = targetFrame

    local tfOverlay = CreateFrame("Frame", nil, targetFrame)
    tfOverlay:SetAllPoints(true)
    tfOverlay:SetFrameLevel(targetFrame:GetFrameLevel() + 5)

    local tfBG = tfOverlay:CreateTexture("FocusedTargetFrame_Classic_BG", "ARTWORK")
    tfBG:SetAllPoints(true)
    tfBG:SetTexture("Interface\\TargetingFrame\\UI-TargetofTargetFrame")
    tfBG:SetTexCoord(0.015625, 0.7265625, 0, 0.703125)
    M.classic.targetFrameBG = tfBG

    local tp = targetFrame:CreateTexture("FocusedTargetPortrait_Classic", "BACKGROUND")
    tp:SetSize(42, 42)
    tp:SetPoint("TOPLEFT", targetFrame, "TOPLEFT", 2, -2)
    tp:SetTexCoord(0, 1, 0, 1)
    M.classic.targetPortrait = tp

    local tpb = tfOverlay:CreateTexture("FocusedTargetPortrait_Classic_Border", "ARTWORK", nil, 2)
    tpb:SetTexture("Interface\\TargetingFrame\\UI-Target-Portrait-Frame")
    tpb:SetSize(40, 40)
    tpb:SetPoint("CENTER", tp, "CENTER")

    local targetLevelFrame = CreateFrame("Frame", "FocusedTargetLevelFrame_Classic", tfOverlay)
    targetLevelFrame:SetFrameLevel(tfOverlay:GetFrameLevel() + 10)
    targetLevelFrame:SetSize(25, 25)
    targetLevelFrame:SetPoint("CENTER", tpb, "BOTTOMLEFT", 8, 7)
    M.classic.targetLevelFrame = targetLevelFrame

    local tltBorder = targetLevelFrame:CreateTexture("FocusedTargetLevelBorder_Classic", "BACKGROUND")
    tltBorder:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    tltBorder:SetTexCoord(0, 0.6, 0, 0.6)
    tltBorder:SetSize(22, 22)
    tltBorder:SetPoint("CENTER", 1, 1)
    M.classic.targetLevelBorder = tltBorder

    local tlt = targetLevelFrame:CreateFontString("FocusedTargetLevelText_Classic_New", "OVERLAY", "TextStatusBarText")
    tlt:SetFont("Fonts\\FRIZQT__.TTF", 8, "THINOUTLINE")
    tlt:SetTextColor(1, 0.8, 0)
    tlt:SetPoint("CENTER", 2, 2)
    M.classic.targetLevel = tlt

    local thb = CreateFrame("StatusBar", "FocusedTargetHealthBar_Classic", targetFrame)
    thb:SetSize(46, 7)
    thb:SetPoint("TOPRIGHT", -2, -15)
    thb:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    thb:SetFrameLevel(targetFrame:GetFrameLevel() + 1)

    local thbBG = thb:CreateTexture(nil, "BACKGROUND")
    thbBG:SetAllPoints(true)
    thbBG:SetColorTexture(0, 0, 0, 0.6)

    M.classic.targetHealthBar = thb

    local thbt = tfOverlay:CreateFontString("FocusedTargetHealthBarText_Classic", "OVERLAY", "TextStatusBarText")
    thbt:SetPoint("CENTER", thb, "CENTER", 0, 0)
    thbt:SetFont(sharedFont, 8, sharedOutline)
    thbt:SetShadowColor(0, 0, 0, 1)
    thbt:SetShadowOffset(1, -1)
    thbt:SetTextColor(1, 1, 1, 1)
    thbt:Hide()

    M.classic.targetHealthText = thbt

    local tmb = CreateFrame("StatusBar", "FocusedTargetManaBar_Classic", targetFrame)
    tmb:SetSize(46, 7)
    tmb:SetPoint("TOPRIGHT", -2, -23)
    tmb:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    tmb:SetFrameLevel(targetFrame:GetFrameLevel() + 1)

    local tmbBG = tmb:CreateTexture(nil, "BACKGROUND")
    tmbBG:SetAllPoints(true)
    tmbBG:SetColorTexture(0, 0, 0, 0.8)

    M.classic.targetManaBar = tmb

    local tmbt = tfOverlay:CreateFontString("FocusedTargetManaBarText_Classic", "OVERLAY", "TextStatusBarText")
    tmbt:SetPoint("CENTER", tmb, "CENTER", 0, 0)
    tmbt:SetFont(sharedFont, 8, sharedOutline)
    tmbt:SetShadowColor(0, 0, 0, 1)
    tmbt:SetShadowOffset(1, -1)
    tmbt:SetTextColor(1, 1, 1, 1)
    tmbt:Hide()

    M.classic.targetManaText = tmbt

    local tnt = tfOverlay:CreateFontString("FocusedTargetNameText_Classic", "OVERLAY", "GameFontNormalSmall")
    tnt:SetFont("Fonts\\FRIZQT__.TTF", 10, nil)
    tnt:SetPoint("BOTTOMLEFT", tp, "BOTTOMRIGHT", -3, 2)
    M.classic.targetNameText = tnt

    targetMarkerIcon:ClearAllPoints()
    targetMarkerIcon:SetParent(tfOverlay)
    targetMarkerIcon:SetPoint("RIGHT", tnt, "RIGHT", 10, 0)
    targetMarkerIcon:SetSize(8, 8)

    targetFrame:Hide()

    for i = 1, 12 do
        CreateClassicAuraButton("FocusedClassicBuff" .. i, layout, false)
    end

    for i = 1, 12 do
        CreateClassicAuraButton("FocusedClassicDebuff" .. i, layout, true)
    end

    layout:Hide()
end

function M:CreateLayout_Modern(parent)
    local layout = CreateFrame("Frame", "FocusedModernLayoutGroup", parent)
    layout:SetAllPoints(true)
    layout.backdrop = parent

    local portrait = layout:CreateTexture("FocusedPortrait_Modern", "ARTWORK")
    portrait:SetSize(56, 56)
    portrait:SetTexCoord(0, 1, 0, 1)
    M.modern.portrait = portrait

    local mask = layout:CreateMaskTexture()
    mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask")
    mask:SetAllPoints(portrait)
    portrait:AddMaskTexture(mask)
    M.modern.mask = mask

    local portraitOverlay = layout:CreateTexture("FocusedPortraitOverlay_Modern", "OVERLAY")
    portraitOverlay:SetSize(18, 18)
    portraitOverlay:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", -2, 2)
    portraitOverlay:Hide()
    M.modern.portraitOverlay = portraitOverlay

    local portraitBG = layout:CreateTexture("FocusedPortrait_Modern_BG", "BACKGROUND")
    portraitBG:SetSize(56, 56)
    portraitBG:SetPoint("CENTER", portrait, "CENTER", 0, 0)
    portraitBG:SetTexture("Interface\\AddOns\\Focused\\resources\\PORTRAITBG.blp")
    M.modern.portraitBG = portraitBG

    local border = CreateFrame("Frame", "FocusedPortrait_Modern_Border", layout, "BackdropTemplate")
    border:SetPoint("CENTER", portrait, "CENTER", 0, 0)
    border:SetSize(62, 62)
    border:SetFrameLevel(layout:GetFrameLevel() + 5)
    border:SetBackdrop({
        bgFile = nil,
        edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize = 12,
        insets = {
            left = 4,
            right = 4,
            top = 4,
            bottom = 4
        }
    })

    local settings = GetSettings()
    border:SetBackdropBorderColor(0.5, 0.5, 0.5, settings.BorderOpacity or 1)
    M.modern.portraitBorder = border

    local iconFrame = CreateFrame("Frame", "FocusedIcons_Modern", layout)
    iconFrame:SetAllPoints(true)
    iconFrame:SetFrameLevel(layout:GetFrameLevel() + 10)

    local leaderIcon = iconFrame:CreateTexture("FocusedLeaderIcon_Modern", "OVERLAY")
    leaderIcon:SetSize(12, 12)
    leaderIcon:SetPoint("TOPLEFT", portrait, "TOPLEFT", 0, 0)
    leaderIcon:SetTexture("Interface\\GroupFrame\\UI-Group-LeaderIcon")
    leaderIcon:Hide()
    M.modern.leaderIcon = leaderIcon

    local pvpIcon = iconFrame:CreateTexture("FocusedPVPIcon_Modern", "OVERLAY")
    pvpIcon:SetSize(32, 32)
    pvpIcon:SetPoint("BOTTOMRIGHT", portrait, "BOTTOMRIGHT", 4, -4)
    pvpIcon:Hide()
    M.modern.pvpIcon = pvpIcon

    local infoGroup = CreateFrame("Frame", "FocusedModernInfoGroup", layout)
    infoGroup:SetSize(128, 133)
    M.modern.infoGroup = infoGroup

    local focusNameText = infoGroup:CreateFontString("FocusedNameText_Modern", "OVERLAY", "GameFontNormal")
    focusNameText:SetPoint("TOPLEFT", 10, -12)
    focusNameText:SetJustifyH("LEFT")
    M.modern.name = focusNameText
    _G.FocusNameText = focusNameText

    local focusLevelText = infoGroup:CreateFontString("FocusedLevelText_Modern", "OVERLAY", "GameFontNormalSmall")
    focusLevelText:SetJustifyH("LEFT")
    M.modern.level = focusLevelText

    local focusMarkerIcon = layout:CreateTexture("focusMarkerIcon_Modern", "OVERLAY", nil, 7)
    focusMarkerIcon:SetSize(10, 10)
    focusMarkerIcon:Hide()
    M.modern.focusMarker = focusMarkerIcon
    _G.focusMarkerIcon = focusMarkerIcon

    local healthBar = CreateFrame("StatusBar", "FocusHealthBar_Modern", infoGroup)
    healthBar:SetSize(118, 19)
    healthBar:SetPoint("TOPLEFT", focusNameText, "BOTTOMLEFT", 0, -4)
    healthBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    healthBar:SetStatusBarColor(0, 1, 0)
    healthBar:SetFrameLevel(parent:GetFrameLevel() + 1)
    M.modern.healthBar = healthBar
    _G.FocusHealthBar = healthBar

    local healthText = healthBar:CreateFontString("FocusedHealthText_Modern", "OVERLAY", "TextStatusBarText")
    healthText:SetPoint("CENTER", healthBar, "CENTER", 0, 0)
    healthText:SetFont(sharedFont, sharedSize, sharedOutline)
    healthText:SetShadowColor(0, 0, 0, 1)
    healthText:SetShadowOffset(1, -1)
    healthText:SetTextColor(1, 1, 1, 1)
    M.modern.healthText = healthText

    local healthBG = healthBar:CreateTexture(nil, "BACKGROUND")
    healthBG:SetAllPoints(true)
    healthBG:SetColorTexture(0, 0, 0, 0.8)

    local manaBar = CreateFrame("StatusBar", "FocusManaBar_Modern", infoGroup)
    manaBar:SetSize(118, 12)
    manaBar:SetPoint("TOP", healthBar, "BOTTOM", 0, -1)
    manaBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    manaBar:SetStatusBarColor(0, 0, 0.8)
    manaBar:SetFrameLevel(parent:GetFrameLevel() + 1)
    M.modern.manaBar = manaBar
    _G.FocusManaBar = manaBar

    local manaText = manaBar:CreateFontString("FocusedManaText_Modern", "OVERLAY", "TextStatusBarText")
    manaText:SetPoint("CENTER", manaBar, "CENTER", 0, 0)
    manaText:SetFont(sharedFont, sharedSize, sharedOutline)
    manaText:SetShadowColor(0, 0, 0, 1)
    manaText:SetShadowOffset(1, -1)
    manaText:SetTextColor(1, 1, 1, 1)
    M.modern.manaText = manaText

    local manaBG = manaBar:CreateTexture(nil, "BACKGROUND")
    manaBG:SetAllPoints(true)
    manaBG:SetColorTexture(0, 0, 0, 0.6)

    local castBar = CreateFrame("StatusBar", "FocusCastBar_Modern", infoGroup)
    castBar:SetSize(184, 12)
    castBar:SetPoint("TOP", focusNameText, "BOTTOM", 4, -81)
    castBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    castBar:SetStatusBarColor(1, 0.7, 0)
    castBar:Hide()
    M.modern.castBar = castBar

    local castText = castBar:CreateFontString("FocusedCastText_Modern", "OVERLAY", "GameFontNormalSmall")
    castText:SetPoint("CENTER", castBar, "CENTER", 0, 0)
    castText:SetFont(GameFontNormal:GetFont(), 10, "OUTLINE")
    castText:SetTextColor(1, 0.82, 0)
    M.modern.castText = castText

    local castTimer = castBar:CreateFontString("FocusedCastTimer_Modern", "OVERLAY", "GameFontHighlight")
    castTimer:SetPoint("RIGHT", castBar, "RIGHT", -2, 0)
    castTimer:SetFont(GameFontNormal:GetFont(), 10, "OUTLINE")
    castTimer:SetTextColor(1, 1, 1)
    M.modern.castTimer = castTimer

    local castBG = castBar:CreateTexture(nil, "BACKGROUND")
    castBG:SetAllPoints(true)
    castBG:SetColorTexture(0, 0, 0, 0.6)

    local focusTargetText = infoGroup:CreateFontString("FocusedTargetText_Modern", "OVERLAY", "GameFontNormalSmall")
    focusTargetText:SetPoint("TOP", manaBar, "BOTTOM", 0, -4)
    M.modern.target = focusTargetText
    _G.FocusedTargetText = focusTargetText

    local targetMarkerIcon = infoGroup:CreateTexture("targetMarkerIcon_Modern", "OVERLAY", nil, 7)
    targetMarkerIcon:SetParent(infoGroup)
    targetMarkerIcon:SetSize(10, 10)
    targetMarkerIcon:SetPoint("LEFT", focusTargetText, "LEFT", -14, 0)
    targetMarkerIcon:Hide()
    M.modern.targetMarker = targetMarkerIcon
    _G.targetMarkerIcon = targetMarkerIcon

    local focusTargetLevelText = infoGroup:CreateFontString("FocusedTargetLevelText_Modern", "OVERLAY",
        "GameFontNormalSmall")
    focusTargetLevelText:SetJustifyH("LEFT")
    M.modern.targetLevel = focusTargetLevelText

    local targetHealthBar = CreateFrame("StatusBar", "FocusTargetHealthBar_Modern", infoGroup)
    targetHealthBar:SetSize(118, 12)
    targetHealthBar:SetPoint("BOTTOM", focusTargetText, "BOTTOM", 0, -15)
    targetHealthBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    targetHealthBar:SetStatusBarColor(0, 1, 0)
    targetHealthBar:SetFrameLevel(parent:GetFrameLevel() + 1)
    M.modern.targetHealthBar = targetHealthBar

    local targetHealthText = targetHealthBar:CreateFontString("FocusedTargetHealthText_Modern", "OVERLAY",
        "TextStatusBarText")
    targetHealthText:SetPoint("CENTER", targetHealthBar, "CENTER", 0, 1)
    targetHealthText:SetFont(sharedFont, 10, sharedOutline)
    targetHealthText:SetShadowColor(0, 0, 0, 1)
    targetHealthText:SetShadowOffset(1, -1)
    targetHealthText:SetTextColor(1, 1, 1, 1)
    M.modern.targetHealthText = targetHealthText

    local targetHealthBG = targetHealthBar:CreateTexture(nil, "BACKGROUND")
    targetHealthBG:SetAllPoints(true)
    targetHealthBG:SetColorTexture(0, 0, 0, 0.8)

    local targetManaBar = CreateFrame("StatusBar", "FocusTargetManaBar_Modern", infoGroup)
    targetManaBar:SetSize(118, 10)
    targetManaBar:SetPoint("TOP", targetHealthBar, "BOTTOM", 0, -1)
    targetManaBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
    targetManaBar:SetStatusBarColor(0, 0, 1)
    targetManaBar:SetFrameLevel(parent:GetFrameLevel() + 1)
    M.modern.targetManaBar = targetManaBar

    local targetManaText =
        targetManaBar:CreateFontString("FocusedTargetManaText_Modern", "OVERLAY", "TextStatusBarText")
    targetManaText:SetPoint("CENTER", targetManaBar, "CENTER", 0, 1)
    targetManaText:SetFont(sharedFont, 8, sharedOutline)
    targetManaText:SetShadowColor(0, 0, 0, 1)
    targetManaText:SetShadowOffset(1, -1)
    targetManaText:SetTextColor(1, 1, 1, 1)
    M.modern.targetManaText = targetManaText

    local targetManaBG = targetManaBar:CreateTexture(nil, "BACKGROUND")
    targetManaBG:SetAllPoints(true)
    targetManaBG:SetColorTexture(0, 0, 0, 0.8)

    for i = 1, 6 do
        CreateModernAuraButton("FocusedModernAura" .. i, layout)
    end

    layout:Hide()
end

local function PositionModernAuras(settingsBtn)
    local m1 = _G["FocusedModernAura1"]
    if m1 and settingsBtn then
        m1:ClearAllPoints()

        if settingsBtn:IsShown() then
            m1:SetPoint("TOP", settingsBtn, "BOTTOM", 0, -3)
        else
            m1:SetPoint("TOP", settingsBtn, "TOP", 0, -5)
        end

        for i = 2, 6 do
            local m = _G["FocusedModernAura" .. i]
            local mPrev = _G["FocusedModernAura" .. (i - 1)]
            if m and mPrev then
                m:ClearAllPoints()
                m:SetPoint("TOP", mPrev, "BOTTOM", 0, -2)
            end
        end
    end
end

function M:ApplyStyle(style)
    if InCombatLockdown() then
        print("|cffff0000[Focused]|r Cannot change layout during combat.")
        return
    end
    local classicGroup = _G.FocusedClassicLayoutGroup
    local modernGroup = _G.FocusedModernLayoutGroup
    local parent = _G.FocusedUIFrame
    if not classicGroup or not modernGroup or not parent then
        return
    end

    local targetBtn = _G.FC_Target
    local setBtn = _G.FocusedSetFocus
    local settingsBtn = _G.FocusedDBButton

    if not targetBtn or not setBtn or not settingsBtn then
        return
    end

    local settings = GetSettings()

    if style == "modern" then
        classicGroup:Hide()
        modernGroup:Show()

        setBtn:Show()
        setBtn:SetSize(62, 26)

        if settings.EnableSettingsButton ~= false then
            settingsBtn:Show()
        else
            settingsBtn:Hide()
        end
        settingsBtn:SetSize(22, 22)

        parent:SetSize(230, 120)
        parent:SetBackdrop({
            bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
            edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
            tile = true,
            tileSize = 16,
            edgeSize = 16,
            insets = {
                left = 4,
                right = 4,
                top = 4,
                bottom = 4
            }
        })
        parent:SetBackdropColor(0, 0, 0, settings.BackgroundOpacity or 0.8)
        parent:SetBackdropBorderColor(0.5, 0.5, 0.5, settings.BorderOpacity or 1)

        if M.modern.healthBar then
            M.modern.healthBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
            M.modern.healthBar:GetStatusBarTexture():SetHorizTile(false)
        end
        if M.modern.manaBar then
            M.modern.manaBar:SetStatusBarTexture("Interface\\TargetingFrame\\UI-StatusBar")
            M.modern.manaBar:GetStatusBarTexture():SetHorizTile(false)
        end

        targetBtn:ClearAllPoints()
        targetBtn:SetSize(58, 58)
        targetBtn:SetText(nil)
        targetBtn:SetAlpha(0)

        if settings.ModernLayoutFlipped then
            M.modern.portrait:ClearAllPoints()
            M.modern.portrait:SetPoint("TOPRIGHT", -10, -10)
            M.modern.portraitBG:ClearAllPoints()
            M.modern.portraitBG:SetPoint("CENTER", M.modern.portrait, "CENTER")
            M.modern.portraitBorder:ClearAllPoints()
            M.modern.portraitBorder:SetPoint("CENTER", M.modern.portrait, "CENTER")
            M.modern.focusMarker:ClearAllPoints()
            M.modern.focusMarker:SetPoint("TOPLEFT", M.modern.portrait, "TOPLEFT", 2, -2)
            M.modern.level:ClearAllPoints()
            M.modern.level:SetPoint("TOPRIGHT", M.modern.portrait, "TOPRIGHT", -2, -2)
            M.modern.portraitOverlay:ClearAllPoints()
            M.modern.portraitOverlay:SetPoint("BOTTOMLEFT", M.modern.portrait, "BOTTOMLEFT", 2, 2)
            if M.modern.pvpIcon then
                M.modern.pvpIcon:ClearAllPoints()
                M.modern.pvpIcon:SetPoint("BOTTOMRIGHT", M.modern.portrait, "BOTTOMRIGHT", 13, -10)
            end

            setBtn:ClearAllPoints()
            setBtn:SetPoint("BOTTOM", M.modern.portrait, "BOTTOM", 0, -30)

            settingsBtn:ClearAllPoints()
            settingsBtn:SetPoint("TOPLEFT", parent, "TOPLEFT", 11, -8)

            M.modern.infoGroup:ClearAllPoints()
            M.modern.infoGroup:SetPoint("LEFT", settingsBtn, "RIGHT", -5, -43)

            targetBtn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -9, -10)

            M.modern.targetLevel:ClearAllPoints()
            M.modern.targetLevel:SetPoint("LEFT", M.modern.target, "RIGHT", -1, 0)

            if M.modern.castBar then
                M.modern.castBar:ClearAllPoints()
                M.modern.castBar:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -9, 8)
            end
        else
            M.modern.portrait:ClearAllPoints()
            M.modern.portrait:SetPoint("TOPLEFT", 10, -10)
            M.modern.portraitBG:ClearAllPoints()
            M.modern.portraitBG:SetPoint("CENTER", M.modern.portrait, "CENTER")
            M.modern.portraitBorder:ClearAllPoints()
            M.modern.portraitBorder:SetPoint("CENTER", M.modern.portrait, "CENTER")
            M.modern.focusMarker:ClearAllPoints()
            M.modern.focusMarker:SetPoint("TOPLEFT", M.modern.portrait, "TOPLEFT", 2, -2)
            M.modern.level:ClearAllPoints()
            M.modern.level:SetPoint("TOPRIGHT", M.modern.portrait, "TOPRIGHT", -2, -2)
            M.modern.portraitOverlay:ClearAllPoints()
            M.modern.portraitOverlay:SetPoint("BOTTOMRIGHT", M.modern.portrait, "BOTTOMRIGHT", -2, 2)
            if M.modern.pvpIcon then
                M.modern.pvpIcon:ClearAllPoints()
                M.modern.pvpIcon:SetPoint("BOTTOMLEFT", M.modern.portrait, "BOTTOMLEFT", -3, -10)
            end

            setBtn:ClearAllPoints()
            setBtn:SetPoint("BOTTOM", M.modern.portrait, "BOTTOM", 0, -30)

            settingsBtn:ClearAllPoints()
            settingsBtn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -11, -8)

            M.modern.infoGroup:ClearAllPoints()
            M.modern.infoGroup:SetPoint("RIGHT", settingsBtn, "LEFT", -5, -43)

            targetBtn:SetPoint("TOPLEFT", parent, "TOPLEFT", 9, -10)

            M.modern.targetLevel:ClearAllPoints()
            M.modern.targetLevel:SetPoint("LEFT", M.modern.target, "RIGHT", -1, 0)

            if M.modern.castBar then
                M.modern.castBar:ClearAllPoints()
                M.modern.castBar:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", 9, 8)
            end
        end

        PositionModernAuras(settingsBtn)

        _G.FocusNameText = M.modern.name
        _G.FocusHealthBar = M.modern.healthBar
        _G.FocusManaBar = M.modern.manaBar
        _G.FocusedTargetText = M.modern.target
        _G.focusMarkerIcon = M.modern.focusMarker
        _G.targetMarkerIcon = M.modern.targetMarker
    else

        modernGroup:Hide()
        classicGroup:Show()

        parent:SetSize(200, 90)
        parent:SetBackdrop(nil)

        M.classic.portrait:ClearAllPoints()
        M.classic.nameFrame:ClearAllPoints()
        M.classic.healthFrame:ClearAllPoints()
        M.classic.powerFrame:ClearAllPoints()
        M.classic.levelFrame:ClearAllPoints()
        M.classic.targetFrame:ClearAllPoints()
        setBtn:ClearAllPoints()
        settingsBtn:ClearAllPoints()
        targetBtn:ClearAllPoints()

        local showSet = (settings.ShowSetButton ~= false)
        local showSettings = (settings.EnableSettingsButton ~= false)

        if not showSet then
            showSettings = false
        end

        if showSet then
            setBtn:Show()
        else
            setBtn:Hide()
        end
        if showSettings then
            settingsBtn:Show()
        else
            settingsBtn:Hide()
        end

        local setWidth = showSettings and 100 or 128
        setBtn:SetSize(setWidth, 26)
        settingsBtn:SetSize(26, 26)

        local SPACING = 3

        if settings.ClassicLayoutFlipped then
            M.classic.backdrop:SetTexCoord(0.87, 0.1, 0, 0.7)
            M.classic.portrait:SetPoint("TOPLEFT", 13, -14)
            M.classic.portraitOverlay:ClearAllPoints()
            M.classic.portraitOverlay:SetPoint("BOTTOMRIGHT", M.classic.portrait, "BOTTOMRIGHT", -2, 2)
            if M.classic.pvpIcon then
                M.classic.pvpIcon:ClearAllPoints()
                M.classic.pvpIcon:SetPoint("CENTER", M.classic.portrait, "RIGHT", -55, -6)
            end

            if M.classic.leaderIcon then
                M.classic.leaderIcon:ClearAllPoints()
                M.classic.leaderIcon:SetPoint("TOPLEFT", M.classic.portrait, "TOPLEFT", 0, 5)
            end

            targetBtn:SetPoint("TOPLEFT", parent, "TOPLEFT", 16, -14)

            M.classic.nameFrame:SetPoint("TOPRIGHT", -5, -23)
            M.classic.healthFrame:SetPoint("TOPRIGHT", -5, -42)
            M.classic.powerFrame:SetPoint("TOPRIGHT", -5, -54)
            M.classic.levelFrame:SetPoint("BOTTOMLEFT", 9.5, 13.3)

            M.classic.targetFrame:SetPoint("TOPRIGHT", M.classic.backdrop, "TOPRIGHT", -107, -64)

            M.classic.targetFrameBG:SetTexCoord(0.7265625, 0.015625, 0, 0.703125)
            M.classic.targetPortrait:ClearAllPoints()
            M.classic.targetPortrait:SetPoint("TOPRIGHT", -2, -2)
            M.classic.targetHealthBar:ClearAllPoints()
            M.classic.targetHealthBar:SetPoint("TOPLEFT", 2, -15)
            M.classic.targetManaBar:ClearAllPoints()
            M.classic.targetManaBar:SetPoint("TOPLEFT", 2, -23)
            M.classic.targetNameText:ClearAllPoints()
            M.classic.targetNameText:SetPoint("BOTTOMRIGHT", M.classic.targetPortrait, "BOTTOMLEFT", 1, 1)
            M.classic.targetNameText:SetJustifyH("RIGHT")

            if M.classic.targetLevelFrame then
                M.classic.targetLevelFrame:ClearAllPoints()
                M.classic.targetLevelFrame:SetPoint("CENTER", M.classic.targetPortrait, "BOTTOMRIGHT", -8, 7)
            end

            M.classic.targetMarker:ClearAllPoints()
            M.classic.targetMarker:SetPoint("RIGHT", M.classic.targetNameText, "LEFT", -2, 0)

            if settings.SwapClassicButtons then
                if showSettings then
                    settingsBtn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -2, 7)
                    setBtn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -30, 7)
                else
                    setBtn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -2, 7)
                end
            else
                if showSettings then
                    setBtn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -2, 7)
                    settingsBtn:SetPoint("TOP", parent, "TOP", -16, 7)
                else
                    setBtn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -2, 7)
                end
            end

            M:UpdateCastBarPosition()

            local b1 = _G["FocusedClassicBuff1"]
            if b1 then
                b1:ClearAllPoints()
                b1:SetPoint("TOPLEFT", classicGroup, "BOTTOMLEFT", 100, 20)
                for i = 2, 12 do
                    local b = _G["FocusedClassicBuff" .. i]
                    if b then
                        b:ClearAllPoints()
                        if i == 7 then
                            b:SetPoint("TOPLEFT", _G["FocusedClassicBuff1"], "BOTTOMLEFT", 0, -2)
                        else
                            b:SetPoint("TOPLEFT", _G["FocusedClassicBuff" .. (i - 1)], "TOPRIGHT", SPACING, 0)
                        end
                    end
                end
            end

            local d1 = _G["FocusedClassicDebuff1"]
            if d1 then
                d1:ClearAllPoints()
                local anchor = _G["FocusedClassicBuff7"]
                if anchor and anchor:IsShown() then
                    d1:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
                elseif b1 and b1:IsShown() then
                    d1:SetPoint("TOPLEFT", b1, "BOTTOMLEFT", 0, -2)
                else
                    d1:SetPoint("TOPLEFT", classicGroup, "BOTTOMLEFT", 100, 20)
                end

                for i = 2, 12 do
                    local d = _G["FocusedClassicDebuff" .. i]
                    if d then
                        d:ClearAllPoints()
                        if i == 7 then
                            d:SetPoint("TOPLEFT", _G["FocusedClassicDebuff1"], "BOTTOMLEFT", 0, -2)
                        else
                            d:SetPoint("TOPLEFT", _G["FocusedClassicDebuff" .. (i - 1)], "TOPRIGHT", SPACING, 0)
                        end
                    end
                end
            end

        else
            M.classic.backdrop:SetTexCoord(0.1, 0.87, 0, 0.7)

            M.classic.portrait:SetPoint("TOPRIGHT", -13, -14)
            M.classic.portraitOverlay:ClearAllPoints()
            M.classic.portraitOverlay:SetPoint("BOTTOMLEFT", M.classic.portrait, "BOTTOMLEFT", 2, 2)
            if M.classic.pvpIcon then
                M.classic.pvpIcon:ClearAllPoints()
                M.classic.pvpIcon:SetPoint("CENTER", M.classic.portrait, "RIGHT", 16, -7)
            end

            if M.classic.leaderIcon then
                M.classic.leaderIcon:ClearAllPoints()
                M.classic.leaderIcon:SetPoint("TOPLEFT", M.classic.portrait, "TOPLEFT", 45, 5)
            end

            targetBtn:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -16, -14)

            M.classic.nameFrame:SetPoint("TOPLEFT", 5, -23)
            M.classic.healthFrame:SetPoint("TOPLEFT", 5, -42)
            M.classic.powerFrame:SetPoint("TOPLEFT", 5, -54)
            M.classic.levelFrame:SetPoint("BOTTOMRIGHT", -10, 13.3)

            M.classic.targetFrame:SetPoint("TOPLEFT", M.classic.backdrop, "TOPLEFT", 107, -64)

            M.classic.targetFrameBG:SetTexCoord(0.015625, 0.7265625, 0, 0.703125)
            M.classic.targetPortrait:ClearAllPoints()
            M.classic.targetPortrait:SetPoint("TOPLEFT", 2, -2)
            M.classic.targetHealthBar:ClearAllPoints()
            M.classic.targetHealthBar:SetPoint("TOPRIGHT", -2, -15)
            M.classic.targetManaBar:ClearAllPoints()
            M.classic.targetManaBar:SetPoint("TOPRIGHT", -2, -23)
            M.classic.targetNameText:ClearAllPoints()
            M.classic.targetNameText:SetPoint("BOTTOMLEFT", M.classic.targetPortrait, "BOTTOMRIGHT", -3, 1)
            M.classic.targetNameText:SetJustifyH("LEFT")

            if M.classic.targetLevelFrame then
                M.classic.targetLevelFrame:ClearAllPoints()
                M.classic.targetLevelFrame:SetPoint("CENTER", M.classic.targetPortrait, "BOTTOMLEFT", 8, 7)
            end

            M.classic.targetMarker:ClearAllPoints()
            M.classic.targetMarker:SetPoint("LEFT", M.classic.targetNameText, "RIGHT", 2, 0)

            if settings.SwapClassicButtons then
                if showSettings then
                    settingsBtn:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, 7)
                    setBtn:SetPoint("TOPLEFT", parent, "TOPLEFT", 30, 7)
                else
                    setBtn:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, 7)
                end
            else
                if showSettings then
                    setBtn:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, 7)
                    settingsBtn:SetPoint("TOP", parent, "TOP", 16, 7)
                else
                    setBtn:SetPoint("TOPLEFT", parent, "TOPLEFT", 2, 7)
                end
            end

            M:UpdateCastBarPosition()

            local b1 = _G["FocusedClassicBuff1"]
            if b1 then
                b1:ClearAllPoints()
                b1:SetPoint("TOPLEFT", classicGroup, "BOTTOMLEFT", 3, 20)

                for i = 2, 12 do
                    local b = _G["FocusedClassicBuff" .. i]
                    if b then
                        b:ClearAllPoints()
                        if i == 7 then
                            b:SetPoint("TOPLEFT", _G["FocusedClassicBuff1"], "BOTTOMLEFT", 0, -2)
                        else
                            b:SetPoint("TOPLEFT", _G["FocusedClassicBuff" .. (i - 1)], "TOPRIGHT", SPACING, 0)
                        end
                    end
                end
            end

            local d1 = _G["FocusedClassicDebuff1"]
            if d1 then
                d1:ClearAllPoints()
                local anchor = _G["FocusedClassicBuff7"]
                if anchor and anchor:IsShown() then
                    d1:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -2)
                elseif b1 and b1:IsShown() then
                    d1:SetPoint("TOPLEFT", b1, "BOTTOMLEFT", 0, -2)
                else
                    d1:SetPoint("TOPLEFT", classicGroup, "BOTTOMLEFT", 3, 20)
                end

                for i = 2, 12 do
                    local d = _G["FocusedClassicDebuff" .. i]
                    if d then
                        d:ClearAllPoints()
                        if i == 7 then
                            d:SetPoint("TOPLEFT", _G["FocusedClassicDebuff1"], "BOTTOMLEFT", 0, -2)
                        else
                            d:SetPoint("TOPLEFT", _G["FocusedClassicDebuff" .. (i - 1)], "TOPRIGHT", SPACING, 0)
                        end
                    end
                end
            end
        end

        targetBtn:SetSize(60, 60)
        targetBtn:SetText(nil)
        targetBtn:SetAlpha(0)

        _G.FocusNameText = M.classic.name
        _G.FocusHealthBar = nil
        _G.FocusManaBar = nil
        _G.FocusedTargetText = M.classic.target
        _G.focusMarkerIcon = M.classic.focusMarker
        _G.targetMarkerIcon = M.classic.targetMarker
    end
end

function M:UpdateUI_Modern(focusNameStr, targetNameStr, isStale, focusColor, savedLevel)
    local l = M.modern
    if not l.name then
        return
    end

    local settings = GetSettings()
    local unit = _G.focusUnit or "focus"

    if _G.FocusSeen and _G.FocusSeen.expired then
        focusNameStr = GetLocalizedText("INVALID_LOST") or "LOST"
        if l.healthBar then
            l.healthBar:Hide()
        end
        if l.manaBar then
            l.manaBar:Hide()
        end
        if l.healthText then
            l.healthText:Hide()
        end
        if l.manaText then
            l.manaText:Hide()
        end

        for i = 1, 6 do
            local btn = _G["FocusedModernAura" .. i]
            if btn then
                btn:Hide()
            end
        end

        if l.portrait then
            l.portrait:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
            l.portrait:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            l.portrait:SetVertexColor(0.5, 0.5, 0.5)
            if l.portraitBG then
                l.portraitBG:Show()
            end
            if l.mask then
                l.mask:Hide()
            end
        end

        if l.pvpIcon then
            l.pvpIcon:Hide()
        end
        if l.portraitOverlay then
            l.portraitOverlay:Hide()
        end
        if l.leaderIcon then
            l.leaderIcon:Hide()
        end
        if l.focusMarker then
            l.focusMarker:Hide()
        end
        if l.targetMarker then
            l.targetMarker:Hide()
        end

        if l.targetHealthBar then
            l.targetHealthBar:Hide()
        end
        if l.targetManaBar then
            l.targetManaBar:Hide()
        end
        if l.targetLevel then
            l.targetLevel:Hide()
        end

        if _G.FocusSeen and _G.FocusSeen.expired then
            focusNameStr = "|cffffffff" .. focusNameStr .. "|r"
        end
        SetTextIfChanged(l.name, focusNameStr)
        l.name:Show()
        return
    end

    if l.name then
        l.name:Show()
    end
    if l.level then
        l.level:Show()
    end
    if l.target then
        l.target:Show()
    end
    if l.portrait then
        l.portrait:Show()
    end
    if l.portraitBG then
        l.portraitBG:Show()
    end
    if l.portraitBorder then
        l.portraitBorder:Show()
    end
    if l.infoGroup then
        l.infoGroup:Show()
    end

    local portraitStyle = settings.PortraitStyle or "3D"
    local showOverlay = settings.ShowClassIconOverlay

    if unit and UnitExists(unit) and not isStale then
        l.portrait:SetVertexColor(1, 1, 1)
        local _, classFilename = UnitClass(unit)
        local classCoords = classFilename and CLASS_ICON_TCOORDS[classFilename]

        if portraitStyle == "2D" then
            if l.mask then
                l.mask:Hide()
            end
            if classCoords then
                l.portrait:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes")
                l.portrait:SetTexCoord(unpack(classCoords))
            else
                l.portrait:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
                l.portrait:SetTexCoord(0, 1, 0, 1)
            end
            l.portraitBG:Show()
            l.portraitOverlay:Hide()
        else
            if l.mask then
                l.mask:Show()
            end
            SetPortraitTexture(l.portrait, unit)
            l.portrait:SetTexCoord(0, 1, 0, 1)
            l.portraitBG:Show()
            if showOverlay and classCoords then
                l.portraitOverlay:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes")
                l.portraitOverlay:SetTexCoord(unpack(classCoords))
                l.portraitOverlay:Show()
                l.portraitOverlay:SetVertexColor(1, 1, 1)
            else
                l.portraitOverlay:Hide()
            end
        end
    elseif not isStale and not _G.FocusSeen.expired then
        if _G.Focused_IsTestMode and _G.Focused_IsTestMode() then
            l.portrait:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
            l.portrait:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            l.portrait:SetVertexColor(1, 1, 1)
            l.portraitBG:Show()
            l.portraitOverlay:Hide()
            if l.mask then
                l.mask:Hide()
            end
        else
            l.portrait:SetTexCoord(0, 1, 0, 1)
            l.portrait:SetTexture(nil)
            l.portraitOverlay:Hide()
        end
    end

    if l.leaderIcon then
        local showLeader = (settings.ShowLeaderIcon ~= false)

        local isLeader = (_G.FocusSeen and _G.FocusSeen.isLeader) or false

        if _G.Focused_IsTestMode and _G.Focused_IsTestMode() then
            isLeader = _G.FocusSeen and _G.FocusSeen.isLeader

        elseif unit and not isStale then

            local rawName = focusNameStr:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            local updateFound = false
            local liveStatus = false

            if rawName and rawName ~= "" then

                if rawName == UnitName("target") then
                    liveStatus = UnitIsGroupLeader("target")
                    if not liveStatus and _G.TargetFrameTextureFrameLeaderIcon then
                        liveStatus = _G.TargetFrameTextureFrameLeaderIcon:IsShown()
                    end
                    updateFound = true

                elseif rawName == UnitName("mouseover") then
                    liveStatus = UnitIsGroupLeader("mouseover")
                    updateFound = true

                elseif UnitExists(unit) and UnitIsGroupLeader(unit) then
                    liveStatus = true
                    updateFound = true
                end
            end

            if updateFound then
                isLeader = liveStatus
                if _G.FocusSeen then
                    _G.FocusSeen.isLeader = isLeader
                end
            end
        end

        if showLeader and isLeader then
            l.leaderIcon:Show()
        else
            l.leaderIcon:Hide()
        end
    end

    if l.pvpIcon then
        local showPVP = (settings.ShowPVPIcon ~= false)
        local isPVP = _G.FocusSeen and _G.FocusSeen.isPVP
        local faction = _G.FocusSeen and _G.FocusSeen.faction

        if _G.Focused_IsTestMode and _G.Focused_IsTestMode() and showPVP then
            local myFaction = UnitFactionGroup("player") or "Horde"
            l.pvpIcon:SetTexture("Interface\\TargetingFrame\\UI-PVP-" .. myFaction)
            l.pvpIcon:Show()
            l.pvpIcon:SetVertexColor(1, 1, 1)
        elseif showPVP and isPVP and faction and faction ~= "Neutral" then
            l.pvpIcon:SetTexture("Interface\\TargetingFrame\\UI-PVP-" .. faction)
            l.pvpIcon:Show()
            if isStale then
                l.pvpIcon:SetVertexColor(0.5, 0.5, 0.5)
            else
                l.pvpIcon:SetVertexColor(1, 1, 1)
            end
        else
            l.pvpIcon:Hide()
        end
    end

    SetTextIfChanged(l.name, focusNameStr)
    SetTextIfChanged(l.target, targetNameStr)
    SetTextIfChanged(l.level, M:GetLevelString(isStale, false, savedLevel))

    local targetUnit = unit and (unit .. "target")
    if targetUnit and UnitExists(targetUnit) then
        local level = UnitLevel(targetUnit)
        if level and (level > 0 or level == -1) then
            local color = GetQuestDifficultyColor(level)
            local levelStr = ""
            if level == -1 then
                levelStr = " |cffff0000??|r"
            else
                levelStr = string.format(" |cff%02x%02x%02x%d|r", color.r * 255, color.g * 255, color.b * 255, level)
            end
            SetTextIfChanged(l.targetLevel, levelStr)
            l.targetLevel:Show()
        else
            l.targetLevel:Hide()
        end
    else
        l.targetLevel:Hide()
    end

    if isStale then
        if l.portrait then
            l.portrait:SetVertexColor(0.5, 0.5, 0.5)
        end
        if l.portraitOverlay then
            l.portraitOverlay:SetVertexColor(0.5, 0.5, 0.5)
        end
        if l.healthBar:IsShown() then
            l.healthBar:SetStatusBarColor(0.5, 0.5, 0.5)
        end
        if l.manaBar:IsShown() then
            l.manaBar:SetStatusBarColor(0.4, 0.4, 0.4)
        end
        if l.healthText:IsShown() then
            l.healthText:SetTextColor(0.7, 0.7, 0.7)
        end
        if l.manaText:IsShown() then
            l.manaText:SetTextColor(0.7, 0.7, 0.7)
        end
        if l.targetHealthBar and l.targetHealthBar:IsShown() then
            l.targetHealthBar:SetStatusBarColor(0.5, 0.5, 0.5)
        end
        if l.targetHealthText and l.targetHealthText:IsShown() then
            l.targetHealthText:SetTextColor(0.7, 0.7, 0.7)
        end
        if l.level then
            l.level:SetTextColor(0.7, 0.7, 0.7)
        end
        if l.leaderIcon then
            l.leaderIcon:SetVertexColor(0.5, 0.5, 0.5)
        end
    else
        if l.portraitOverlay then
            l.portraitOverlay:SetVertexColor(1, 1, 1)
        end
        if l.leaderIcon then
            l.leaderIcon:SetVertexColor(1, 1, 1)
        end

        if settings.HealthBarEnabled and _G.FocusSeen.lastHealthMax and _G.FocusSeen.lastHealthMax > 0 then
            l.healthBar:SetMinMaxValues(0, _G.FocusSeen.lastHealthMax)
            SetValueIfChanged(l.healthBar, _G.FocusSeen.lastHealth)
            if settings.ClassColorHealthbar and focusColor then
                l.healthBar:SetStatusBarColor(focusColor.r, focusColor.g, focusColor.b)
            else
                l.healthBar:SetStatusBarColor(0, 1, 0)
            end

            local showNum = settings.ShowNumericValues
            local showPct = settings.ShowPercentageValues
            local current, max = _G.FocusSeen.lastHealth, _G.FocusSeen.lastHealthMax
            local pct = (max > 0) and (current / max) * 100 or 0
            local text = ""

            if showNum and showPct then
                text = string.format("%d / %d (%.0f%%)", current, max, pct)
            elseif showNum then
                text = string.format("%d / %d", current, max)
            elseif showPct then
                text = string.format("%.0f%%", pct)
            end

            if text ~= "" then
                SetTextIfChanged(l.healthText, text)
                l.healthText:SetTextColor(1, 1, 1)
                l.healthText:Show()
            else
                l.healthText:Hide()
            end
            l.healthBar:Show()
        else
            l.healthBar:Hide()
            l.healthText:Hide()
        end

        if settings.ResourceBarEnabled and _G.FocusSeen.lastPowerMax and _G.FocusSeen.lastPowerMax > 0 then
            l.manaBar:SetMinMaxValues(0, _G.FocusSeen.lastPowerMax)
            SetValueIfChanged(l.manaBar, _G.FocusSeen.lastPower)
            local pType = (unit and UnitPowerType(unit)) or 0
            if pType == 0 then
                l.manaBar:SetStatusBarColor(0, 0, 1)
            elseif pType == 1 then
                l.manaBar:SetStatusBarColor(1, 0, 0)
            elseif pType == 3 then
                l.manaBar:SetStatusBarColor(1, 1, 0)
            else
                l.manaBar:SetStatusBarColor(.5, .5, .5)
            end

            local showNum = settings.ShowNumericValues
            local showPct = settings.ShowPercentageValues
            local current, max = _G.FocusSeen.lastPower, _G.FocusSeen.lastPowerMax
            local pct = (max > 0) and (current / max) * 100 or 0
            local text = ""

            if showNum and showPct then
                text = string.format("%d / %d (%.0f%%)", current, max, pct)
            elseif showNum then
                text = string.format("%d / %d", current, max)
            elseif showPct then
                text = string.format("%.0f%%", pct)
            end

            if text ~= "" then
                SetTextIfChanged(l.manaText, text)
                l.manaText:SetTextColor(1, 1, 1)
                l.manaText:Show()
            else
                l.manaText:Hide()
            end
            l.manaBar:Show()
        else
            l.manaBar:Hide()
            l.manaText:Hide()
        end

        if targetUnit and UnitExists(targetUnit) and settings.HealthBarEnabled then
            local tHealth, tHealthMax = UnitHealth(targetUnit), UnitHealthMax(targetUnit)
            if tHealthMax and tHealthMax > 0 then
                l.targetHealthBar:SetMinMaxValues(0, tHealthMax)
                SetValueIfChanged(l.targetHealthBar, tHealth)

                local _, tClass = UnitClass(targetUnit)
                local tColor = tClass and RAID_CLASS_COLORS[tClass] or nil
                if settings.ClassColorHealthbar and tColor then
                    l.targetHealthBar:SetStatusBarColor(tColor.r, tColor.g, tColor.b)
                else
                    l.targetHealthBar:SetStatusBarColor(0, 1, 0)
                end

                local showNum = settings.ShowNumericValues
                local showPct = settings.ShowPercentageValues
                local pct = (tHealthMax > 0) and (tHealth / tHealthMax) * 100 or 0
                local text = ""

                if showNum and showPct then
                    text = string.format("%d / %d (%.0f%%)", tHealth, tHealthMax, pct)
                elseif showNum then
                    text = string.format("%d / %d", tHealth, tHealthMax)
                elseif showPct then
                    text = string.format("%.0f%%", pct)
                end

                if text ~= "" then
                    SetTextIfChanged(l.targetHealthText, text)
                    l.targetHealthText:SetTextColor(1, 1, 1)
                    l.targetHealthText:Show()
                else
                    l.targetHealthText:Hide()
                end
                l.targetHealthBar:Show()
            else
                l.targetHealthBar:Hide()
                l.targetHealthText:Hide()
            end

            local tPower, tPowerMax = UnitPower(targetUnit), UnitPowerMax(targetUnit)
            if tPowerMax and tPowerMax > 0 then
                l.targetManaBar:SetMinMaxValues(0, tPowerMax)
                SetValueIfChanged(l.targetManaBar, tPower)
                local pType = UnitPowerType(targetUnit) or 0
                if pType == 0 then
                    l.targetManaBar:SetStatusBarColor(0, 0, 1)
                elseif pType == 1 then
                    l.targetManaBar:SetStatusBarColor(1, 0, 0)
                elseif pType == 3 then
                    l.targetManaBar:SetStatusBarColor(1, 1, 0)
                else
                    l.targetManaBar:SetStatusBarColor(.5, .5, .5)
                end

                if settings.ShowNumericValues or settings.ShowPercentageValues then
                    local pct = math.ceil((tPower / tPowerMax) * 100)
                    SetTextIfChanged(l.targetManaText, pct .. "%")
                    l.targetManaText:Show()
                else
                    l.targetManaText:Hide()
                end
                l.targetManaBar:Show()
            else
                l.targetManaBar:Hide()
                if l.targetManaText then
                    l.targetManaText:Hide()
                end
            end
        else
            l.targetHealthBar:Hide()
            l.targetHealthText:Hide()
            if l.targetManaBar then
                l.targetManaBar:Hide()
                l.targetManaText:Hide()
            end
        end
    end
end

function M:UpdateUI_Classic(focusNameStr, targetNameStr, isStale, focusColor, savedLevel)
    local l = M.classic
    if not l.name then
        return
    end
    local settings = GetSettings()
    local unit = _G.focusUnit or "focus"

    if _G.FocusSeen and _G.FocusSeen.expired then
        focusNameStr = GetLocalizedText("INVALID_LOST") or "LOST"
        SetWidthIfChanged(l.healthBar, 0.001)
        SetWidthIfChanged(l.manaBar, 0.001)
        l.healthBar:GetParent():Hide()
        l.manaBar:GetParent():Hide()
        l.healthText:Hide()
        l.manaText:Hide()
        l.level:SetText("")

        for i = 1, 12 do
            local buff = _G["FocusedClassicBuff" .. i]
            local debuff = _G["FocusedClassicDebuff" .. i]
            if buff then
                buff:Hide()
            end
            if debuff then
                debuff:Hide()
            end
        end
        SetTextIfChanged(l.name, "|cffffffff" .. focusNameStr .. "|r")
        l.nameBG:SetVertexColor(0.5, 0.5, 0.5)
        l.portrait:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
        l.portrait:SetTexCoord(0.07, 0.93, 0.07, 0.93)
        l.portrait:SetVertexColor(0.5, 0.5, 0.5)

        l.portraitOverlay:Hide()
        if l.pvpIcon then
            l.pvpIcon:Hide()
        end
        if l.leaderIcon then
            l.leaderIcon:Hide()
        end
        if l.focusMarker then
            l.focusMarker:Hide()
        end
        if l.targetMarker then
            l.targetMarker:Hide()
        end

        l.targetFrame:Hide()

        if M.classic.castFrame then
            M.classic.castFrame:ClearAllPoints()
            local xOffset = settings.ClassicLayoutFlipped and 3 or -3
            M.classic.castFrame:SetPoint("TOP", _G.FocusedClassicLayoutGroup, "TOP", xOffset, -110)
        end

        if l.name then
            l.name:Show()
        end
        if l.portrait then
            l.portrait:Show()
        end
        if l.backdrop then
            l.backdrop:Show()
        end

        return
    end

    if l.backdrop then
        l.backdrop:Show()
    end
    if l.portrait then
        l.portrait:Show()
    end
    if l.nameFrame then
        l.nameFrame:Show()
    end
    if l.nameBG then
        l.nameBG:Show()
    end
    if l.name then
        l.name:Show()
    end
    if l.levelFrame then
        l.levelFrame:Show()
    end
    if l.level then
        l.level:Show()
    end
    if l.healthFrame then
        l.healthFrame:Show()
    end
    if l.powerFrame then
        l.powerFrame:Show()
    end

    local portraitStyle = settings.PortraitStyle or "3D"
    local showOverlay = settings.ShowClassIconOverlay

    if unit and UnitExists(unit) and not isStale then
        l.portrait:SetVertexColor(1, 1, 1)
        local _, classFilename = UnitClass(unit)
        local classCoords = classFilename and CLASS_ICON_TCOORDS[classFilename]
        if portraitStyle == "2D" then
            if classCoords then
                l.portrait:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes")
                l.portrait:SetTexCoord(unpack(classCoords))
            else
                l.portrait:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
                l.portrait:SetTexCoord(0, 1, 0, 1)
            end
            l.portraitOverlay:Hide()
        else
            l.portrait:SetTexCoord(0, 1, 0, 1)
            SetPortraitTexture(l.portrait, unit)
            if showOverlay and classCoords then
                l.portraitOverlay:SetTexture("Interface\\Glues\\CharacterCreate\\UI-CharacterCreate-Classes")
                l.portraitOverlay:SetTexCoord(unpack(classCoords))
                l.portraitOverlay:Show()
                l.portraitOverlay:SetVertexColor(1, 1, 1)
            else
                l.portraitOverlay:Hide()
            end
        end
    elseif not isStale and not _G.FocusSeen.expired then
        if _G.Focused_IsTestMode and _G.Focused_IsTestMode() then
            l.portrait:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
            l.portrait:SetTexCoord(0.07, 0.93, 0.07, 0.93)
            l.portrait:SetVertexColor(1, 1, 1)
            l.portraitOverlay:Hide()
        else
            l.portrait:SetTexCoord(0, 1, 0, 1)
            l.portrait:SetTexture(nil)
            l.portraitOverlay:Hide()
        end
    end

    if l.leaderIcon then
        local showLeader = (settings.ShowLeaderIcon ~= false)
        local isLeader = (_G.FocusSeen and _G.FocusSeen.isLeader) or false

        if _G.Focused_IsTestMode and _G.Focused_IsTestMode() then
            isLeader = _G.FocusSeen and _G.FocusSeen.isLeader

        elseif unit and not isStale then

            local rawName = focusNameStr:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", "")
            local updateFound = false
            local liveStatus = false

            if rawName and rawName ~= "" then

                if rawName == UnitName("target") then
                    liveStatus = UnitIsGroupLeader("target")
                    if not liveStatus and _G.TargetFrameTextureFrameLeaderIcon then
                        liveStatus = _G.TargetFrameTextureFrameLeaderIcon:IsShown()
                    end
                    updateFound = true

                elseif rawName == UnitName("mouseover") then
                    liveStatus = UnitIsGroupLeader("mouseover")
                    updateFound = true

                elseif UnitExists(unit) and UnitIsGroupLeader(unit) then
                    liveStatus = true
                    updateFound = true
                end
            end

            if updateFound then
                isLeader = liveStatus
                if _G.FocusSeen then
                    _G.FocusSeen.isLeader = isLeader
                end
            end
        end

        if showLeader and isLeader then
            l.leaderIcon:Show()
        else
            l.leaderIcon:Hide()
        end
    end

    if l.pvpIcon then
        local showPVP = (settings.ShowPVPIcon ~= false)
        local isPVP = _G.FocusSeen and _G.FocusSeen.isPVP
        local faction = _G.FocusSeen and _G.FocusSeen.faction

        if _G.Focused_IsTestMode and _G.Focused_IsTestMode() and showPVP then
            local myFaction = UnitFactionGroup("player") or "Horde"
            l.pvpIcon:SetTexture("Interface\\TargetingFrame\\UI-PVP-" .. myFaction)
            l.pvpIcon:Show()
            l.pvpIcon:SetVertexColor(1, 1, 1)
        elseif showPVP and isPVP and faction and faction ~= "Neutral" then
            l.pvpIcon:SetTexture("Interface\\TargetingFrame\\UI-PVP-" .. faction)
            l.pvpIcon:Show()
            if isStale then
                l.pvpIcon:SetVertexColor(0.5, 0.5, 0.5)
            else
                l.pvpIcon:SetVertexColor(1, 1, 1)
            end
        else
            l.pvpIcon:Hide()
        end
    end

    SetTextIfChanged(l.name, focusNameStr)
    SetTextIfChanged(l.level, M:GetLevelString(isStale, true, savedLevel))

    local level = (not isStale) and focusUnit and UnitLevel(focusUnit)
    if not level and isStale then
        level = savedLevel
    end
    if level and level > 0 then
        local color = GetQuestDifficultyColor(level)
        l.level:SetTextColor(color.r, color.g, color.b)
    else
        l.level:SetTextColor(1, 0.8, 0)
    end

    local hasToF = false
    local targetUnit = unit and (unit .. "target")
    if targetUnit and UnitExists(targetUnit) and not isStale then
        l.targetFrame:Show()
        hasToF = true
        local targetColor = "|cffffffff"
        if _G.Focused_GetUnitColor then
            targetColor = Focused_GetUnitColor(targetUnit)
        end
        SetTextIfChanged(l.targetNameText, targetColor .. UnitName(targetUnit) .. "|r")
        SetPortraitTexture(l.targetPortrait, targetUnit)
        local level = UnitLevel(targetUnit)
        if level and (level > 0 or level == -1) then
            local color = GetQuestDifficultyColor(level)
            l.targetLevel:SetTextColor(color.r, color.g, color.b)
            if level == -1 then
                SetTextIfChanged(l.targetLevel, "??")
                l.targetLevel:SetTextColor(1, 0.1, 0.1)
            else
                SetTextIfChanged(l.targetLevel, level)
            end
            if l.targetLevelFrame then
                l.targetLevelFrame:Show()
            end
            if l.targetLevelBorder then
                l.targetLevelBorder:SetVertexColor(0.8, 0.8, 0.8, 1)
            end
        else
            if l.targetLevelFrame then
                l.targetLevelFrame:Hide()
            end
            if l.targetLevel then
                l.targetLevel:SetTextColor(1, 0.8, 0)
            end
        end
        local tHealth, tHealthMax = UnitHealth(targetUnit), UnitHealthMax(targetUnit)
        if tHealthMax and tHealthMax > 0 then
            l.targetHealthBar:SetMinMaxValues(0, tHealthMax)
            SetValueIfChanged(l.targetHealthBar, tHealth)
            local r, g, b = 0.2, 0.9, 0.2
            if UnitIsPlayer(targetUnit) and settings.ClassColorHealthbar then
                local _, tClass = UnitClass(targetUnit)
                local tColor = tClass and RAID_CLASS_COLORS[tClass] or nil
                if tColor then
                    r, g, b = tColor.r, tColor.g, tColor.b
                end
            else
                local reaction = UnitReaction("player", targetUnit)
                if reaction then
                    if reaction == 4 then
                        r, g, b = 1.0, 0.85, 0.1
                    elseif reaction <= 3 then
                        r, g, b = 0.9, 0.1, 0.1
                    end
                end
            end
            l.targetHealthBar:SetStatusBarColor(r, g, b)
            if settings.ShowNumericValues or settings.ShowPercentageValues then
                local pct = math.ceil((tHealth / tHealthMax) * 100)
                SetTextIfChanged(l.targetHealthText, pct .. "%")
                l.targetHealthText:Show()
            else
                l.targetHealthText:Hide()
            end
            l.targetHealthBar:Show()
        else
            l.targetHealthBar:Hide()
            if l.targetHealthText then
                l.targetHealthText:Hide()
            end
        end
        local tPower, tPowerMax = UnitPower(targetUnit), UnitPowerMax(targetUnit)
        if tPowerMax and tPowerMax > 0 then
            l.targetManaBar:SetMinMaxValues(0, tPowerMax)
            SetValueIfChanged(l.targetManaBar, tPower)
            local pType = UnitPowerType(targetUnit) or 0
            if pType == 0 then
                l.targetManaBar:SetStatusBarColor(0, 0, 1)
            elseif pType == 1 then
                l.targetManaBar:SetStatusBarColor(1, 0, 0)
            elseif pType == 3 then
                l.targetManaBar:SetStatusBarColor(1, 1, 0)
            else
                l.targetManaBar:SetStatusBarColor(.5, .5, .5)
            end
            if settings.ShowNumericValues or settings.ShowPercentageValues then
                local pct = math.ceil((tPower / tPowerMax) * 100)
                SetTextIfChanged(l.targetManaText, pct .. "%")
                l.targetManaText:Show()
            else
                l.targetManaText:Hide()
            end
            l.targetManaBar:Show()
        else
            l.targetManaBar:Hide()
            if l.targetManaText then
                l.targetManaText:Hide()
            end
        end
    else
        l.targetFrame:Hide()
    end

    local health = _G.FocusSeen.lastHealth
    local maxHealth = _G.FocusSeen.lastHealthMax
    local power = _G.FocusSeen.lastPower
    local maxPower = _G.FocusSeen.lastPowerMax
    local barWidth = 119

    if isStale then
        if l.portrait then
            l.portrait:SetVertexColor(0.5, 0.5, 0.5)
        end
        if l.portraitOverlay then
            l.portraitOverlay:SetVertexColor(0.5, 0.5, 0.5)
        end
        l.healthBar:SetVertexColor(0.5, 0.5, 0.5, 1)
        l.manaBar:SetVertexColor(0.4, 0.4, 0.4, 1)
        l.nameBG:SetVertexColor(0.3, 0.3, 0.3, 1)
        l.healthText:SetTextColor(0.7, 0.7, 0.7)
        l.manaText:SetTextColor(0.7, 0.7, 0.7)
        l.level:SetTextColor(0.7, 0.7, 0.7)
        if l.leaderIcon then
            l.leaderIcon:SetVertexColor(0.5, 0.5, 0.5)
        end
    else
        if l.portraitOverlay then
            l.portraitOverlay:SetVertexColor(1, 1, 1)
        end
        if l.leaderIcon then
            l.leaderIcon:SetVertexColor(1, 1, 1)
        end
        if settings.ClassColorHealthbar and focusColor then
            l.healthBar:SetVertexColor(focusColor.r, focusColor.g, focusColor.b)
        else
            l.healthBar:SetVertexColor(0, 1, 0)
        end
        local pType = (unit and UnitPowerType(unit)) or 0
        if pType == 0 then
            l.manaBar:SetVertexColor(0, 0, 1)
        elseif pType == 1 then
            l.manaBar:SetVertexColor(1, 0, 0)
        elseif pType == 3 then
            l.manaBar:SetVertexColor(1, 1, 0)
        else
            l.manaBar:SetVertexColor(.5, .5, .5)
        end
        if focusColor then
            l.nameBG:SetVertexColor(focusColor.r, focusColor.g, focusColor.b)
        else
            l.nameBG:SetVertexColor(0.5, 0.5, 0.5)
        end
        l.healthText:SetTextColor(1, 1, 1)
        l.manaText:SetTextColor(1, 1, 1)
    end

    if settings.HealthBarEnabled and maxHealth and maxHealth > 0 then
        local pct = (maxHealth > 0) and (health / maxHealth) or 0
        SetWidthIfChanged(l.healthBar, math.max(1, pct * barWidth))
        local showNum = settings.ShowNumericValues
        local showPct = settings.ShowPercentageValues
        local pctVal = pct * 100
        local text = ""
        if showNum and showPct then
            text = string.format("%d / %d (%.0f%%)", health or 0, maxHealth, pctVal)
        elseif showNum then
            text = string.format("%d / %d", health or 0, maxHealth)
        elseif showPct then
            text = string.format("%.0f%%", pctVal)
        end
        if text ~= "" then
            SetTextIfChanged(l.healthText, text)
            l.healthText:Show()
        else
            l.healthText:Hide()
        end
        l.healthBar:GetParent():Show()
    else
        l.healthBar:GetParent():Hide()
    end

    if settings.ResourceBarEnabled and maxPower and maxPower > 0 then
        local pct = (maxPower > 0) and (power / maxPower) or 0
        SetWidthIfChanged(l.manaBar, math.max(1, pct * barWidth))
        local showNum = settings.ShowNumericValues
        local showPct = settings.ShowPercentageValues
        local pctVal = pct * 100
        local text = ""
        if showNum and showPct then
            text = string.format("%d / %d (%.0f%%)", power or 0, maxPower, pctVal)
        elseif showNum then
            text = string.format("%d / %d", power or 0, maxPower)
        elseif showPct then
            text = string.format("%.0f%%", pctVal)
        end
        if text ~= "" then
            SetTextIfChanged(l.manaText, text)
            l.manaText:Show()
        else
            l.manaText:Hide()
        end
        l.manaBar:GetParent():Show()
    else
        l.manaBar:GetParent():Hide()
    end
end

function M:UpdateCastBarPosition()
    if not M.classic.castFrame then
        return
    end

    local settings = GetSettings()
    local isFlipped = settings and settings.ClassicLayoutFlipped
    local xOffset = isFlipped and 23 or -3
    local defaultY = -120

    local function GetRowCount(typePrefix)
        local focusUnit = _G.focusUnit or "focus"
        local hasToF = UnitExists(focusUnit .. "target")

        local count = 0
        local largeInFirstRow = 0
        local cap = hasToF and 5 or 6

        for i = 1, 12 do
            local b = _G[typePrefix .. i]
            if b and b:IsShown() then
                count = count + 1
                if i <= cap and (b.isLarge or b:GetWidth() > 19) then
                    largeInFirstRow = largeInFirstRow + 1
                end
            end
        end

        if count == 0 then
            return 0
        end

        if largeInFirstRow >= 2 then
            cap = cap - 1
        end

        return math.ceil(count / cap)
    end

    local buffRows = GetRowCount("FocusedClassicBuff")
    local debuffRows = GetRowCount("FocusedClassicDebuff")

    local totalRows = buffRows
    if debuffRows > 0 then
        if buffRows > 0 then
            totalRows = buffRows + debuffRows
        else
            totalRows = debuffRows
        end
    end

    local extraRows = 0
    if totalRows > 2 then
        extraRows = totalRows - 2
    end

    local finalY = defaultY - (extraRows * 20)

    M.classic.castFrame:ClearAllPoints()
    M.classic.castFrame:SetPoint("TOP", _G.FocusedClassicLayoutGroup, "TOP", xOffset, finalY)
end

function M:EnforceCrowding()
    if not _G.FocusedClassicLayoutGroup or not _G.FocusedClassicLayoutGroup:IsShown() then
        return
    end

    local settings = GetSettings()
    local focusUnit = _G.focusUnit or "focus"
    local hasToF = UnitExists(focusUnit .. "target")
    local SPACING = 3

    local isFlipped = settings and settings.ClassicLayoutFlipped
    local startX = 4

    if isFlipped then
        if hasToF then
            startX = 100
        else
            startX = 79
        end
    end

    local startY = 20

    local buff1 = _G["FocusedClassicBuff1"]
    if buff1 then
        buff1:ClearAllPoints()
        buff1:SetPoint("TOPLEFT", _G.FocusedClassicLayoutGroup, "BOTTOMLEFT", startX, startY)
    end

    local function ReflowGroup(typePrefix)
        local rowCap = hasToF and 5 or 6

        local largeCount = 0
        for i = 1, math.min(12, rowCap) do
            local btn = _G[typePrefix .. i]
            if btn and btn:IsShown() and (btn.isLarge or btn:GetWidth() > 19) then
                largeCount = largeCount + 1
            end
        end

        if largeCount >= 2 then
            rowCap = rowCap - 1
        end

        local currentColumn = 1
        local currentRowStart = _G[typePrefix .. "1"]

        local rowStarts = {}
        local buttonRowMap = {}
        local currentRowIndex = 1

        if currentRowStart then
            rowStarts[1] = currentRowStart
            buttonRowMap[1] = 1
        end

        for i = 2, 12 do
            local btn = _G[typePrefix .. i]
            local prevBtn = _G[typePrefix .. (i - 1)]

            if btn then
                btn:ClearAllPoints()
                if currentColumn < rowCap then

                    btn:SetPoint("TOPLEFT", prevBtn, "TOPRIGHT", SPACING, 0)
                    currentColumn = currentColumn + 1
                else

                    btn:SetPoint("TOPLEFT", currentRowStart, "BOTTOMLEFT", 0, -2)
                    currentRowStart = btn
                    currentColumn = 1
                    currentRowIndex = currentRowIndex + 1
                    rowStarts[currentRowIndex] = btn
                end
                buttonRowMap[i] = currentRowIndex
            end
        end

        local maxVisibleRow = 0
        for i = 1, 12 do
            local btn = _G[typePrefix .. i]
            if btn and btn:IsShown() then
                local rowIndex = buttonRowMap[i]
                if rowIndex and rowIndex > maxVisibleRow then
                    maxVisibleRow = rowIndex
                end
            end
        end

        if maxVisibleRow > 0 then
            return rowStarts[maxVisibleRow]
        else
            return nil
        end
    end

    local lastBuffRowStart = ReflowGroup("FocusedClassicBuff")

    local debuff1 = _G["FocusedClassicDebuff1"]
    if debuff1 then
        debuff1:ClearAllPoints()
        if lastBuffRowStart then

            debuff1:SetPoint("TOPLEFT", lastBuffRowStart, "BOTTOMLEFT", 0, -2)
        else

            debuff1:SetPoint("TOPLEFT", _G.FocusedClassicLayoutGroup, "BOTTOMLEFT", startX, startY)
        end
    end

    ReflowGroup("FocusedClassicDebuff")

    if M.UpdateCastBarPosition then
        M:UpdateCastBarPosition()
    end
end

function M:GetLevelString(isStale, isClassic, savedLevel)
    local level = (not isStale) and focusUnit and UnitLevel(focusUnit)

    if (not level or level <= 0) then
        level = savedLevel
    end

    if level and level > 0 then
        if isClassic then
            return level
        else
            local color = GetQuestDifficultyColor(level)
            return string.format(" |cff%02x%02x%02x%d|r", color.r * 255, color.g * 255, color.b * 255, level)
        end
    elseif level == -1 then
        return isClassic and "??" or " |cffff0000??|r"
    end
    return ""
end

_G.FocusedLayouts = FocusedLayouts

_G.Focused_ApplyLayout = function(style)
    M:ApplyStyle(style)
end
