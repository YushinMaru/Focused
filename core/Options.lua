local AddOnName, ns = ...
local M = {}
_G.FocusedOptions = M

local WIN_WIDTH, WIN_HEIGHT = 700, 650
local HEADER_HEIGHT = 80
local TAB_HEIGHT = 30
local FOOTER_HEIGHT = 40

local COLORS = {
    HEADER = {1, 0.82, 0},
    SUB = {0.8, 0.8, 0.8},
    TIP = "|cff888888(?)|r"
}

local function GetText(key)
    return (GetLocalizedText and GetLocalizedText(key)) or key
end

local function HasMarkerPermission()

    if not IsInGroup() then
        return true
    end

    return UnitIsGroupLeader("player") or UnitIsGroupAssistant("player")
end

function M:InitializeDefaults()
    if not FocusedSettings then
        if ns.Database and ns.Database.Init then
            ns.Database:Init()
        else

            if not FocusedDB then
                FocusedDB = {}
            end
            _G.FocusedSettings = FocusedDB
        end
    end
end

function M:LoadOptions()
    local frame = _G["FocusedUIFrame"]
    if frame and FocusedSettings then
        frame:SetBackdropBorderColor(1, 1, 1, FocusedSettings.BorderOpacity or 0.8)
        local r, g, b = frame:GetBackdropColor()
        frame:SetBackdropColor(r, g, b, FocusedSettings.BackgroundOpacity or 0.8)
    end

    if type(_G.Focused_ApplyLayout) == "function" then
        _G.Focused_ApplyLayout(FocusedSettings.UIStyle or "classic")
    end

    if type(_G.Focused_ApplyClickThrough) == "function" then
        _G.Focused_ApplyClickThrough()
    end
    if type(_G.Focused_ApplyLockFrame) == "function" then
        _G.Focused_ApplyLockFrame()
    end
    if type(_G.Focused_ApplyFrameScale) == "function" then
        _G.Focused_ApplyFrameScale()
    end

    if _G.Focused_CheckThresholds then
        _G.Focused_CheckThresholds()
    end
end

local optionsFrame = nil
local isOptionsVisible = false
local widgets = {}

function M:RefreshOptions()
    if not widgets or not FocusedSettings then
        return
    end

    for key, widget in pairs(widgets) do
        if widget:IsObjectType("CheckButton") then
            local val = FocusedSettings[key]
            if key == "ShowMinimapIcon" then

                val = not (FocusedDB.Minimap and FocusedDB.Minimap.hide)
            elseif key == "UIStyle" then
                val = (val == "modern")
            end
            widget:SetChecked(val)
        elseif widget:IsObjectType("Slider") then
            local val = FocusedSettings[key]
            if val then
                widget:SetValue(val)
            end
        elseif widget:IsObjectType("Frame") and widget.items then
            local val = FocusedSettings[key]
            UIDropDownMenu_SetSelectedValue(widget, val)
            local currentText = ""
            for _, item in ipairs(widget.items) do
                if item.value == val then
                    currentText = item.text;
                    break
                end
            end
            UIDropDownMenu_SetText(widget, currentText)
        end
    end

    local mmLib = LibStub("LibDBIcon-1.0", true)
    if mmLib then
        if FocusedDB.Minimap and FocusedDB.Minimap.hide then
            mmLib:Hide("Focused")
        else
            mmLib:Show("Focused")
        end
    end

    M:UpdateDependencies()
end

function M:CreateOptionsPanel()
    M:InitializeDefaults()

    if optionsFrame then
        if optionsFrame:IsShown() then
            optionsFrame:Hide()
            isOptionsVisible = false
        else
            M:RefreshOptions()
            optionsFrame:Show()
            isOptionsVisible = true
        end
        return
    end

    local f = CreateFrame("Frame", "FocusedOptionsFrame", UIParent, "BackdropTemplate")
    f:Hide()
    optionsFrame = f

    f:SetSize(WIN_WIDTH, WIN_HEIGHT)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:EnableMouse(true)
    f:SetMovable(true)
    f:SetClampedToScreen(true)
    f:SetResizable(true)
    if f.SetResizeBounds then
        f:SetResizeBounds(600, 500)
    else
        f:SetMinResize(600, 500)
    end

    f:SetBackdrop({
        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile = true,
        tileSize = 32,
        edgeSize = 32,
        insets = {
            left = 11,
            right = 12,
            top = 12,
            bottom = 11
        }
    })
    f:SetBackdropColor(0, 0, 0, 0.9)

    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)

    f:SetScript("OnHide", function()
        isOptionsVisible = false
        if _G.Focused_StopTestMode then
            _G.Focused_StopTestMode()
        end
    end)

    local resizeBtn = CreateFrame("Button", nil, f)
    resizeBtn:SetSize(16, 16)
    resizeBtn:SetPoint("BOTTOMRIGHT", -12, 12)
    resizeBtn:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    resizeBtn:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    resizeBtn:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    resizeBtn:SetScript("OnMouseDown", function()
        f:StartSizing()
    end)
    resizeBtn:SetScript("OnMouseUp", function()
        f:StopMovingOrSizing()
    end)

    local header = CreateFrame("Frame", nil, f, "BackdropTemplate")
    header:SetPoint("TOPLEFT", 20, -20)
    header:SetPoint("TOPRIGHT", -20, -20)
    header:SetHeight(HEADER_HEIGHT)
    header:SetBackdrop({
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
    header:SetBackdropColor(0, 0, 0, 0.6)
    header:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)

    local logo = header:CreateTexture(nil, "ARTWORK")
    logo:SetSize(48, 48)
    logo:SetPoint("LEFT", 20, 0)
    logo:SetTexture("Interface\\AddOns\\Focused\\resources\\FCLOGO.blp")

    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 15, -5)
    title:SetText("|cffffcc00" .. (GetText("ADDON_TITLE") or "Focused") .. "|r")

    local version = header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    version:SetPoint("BOTTOMLEFT", title, "BOTTOMRIGHT", 8, 2)
    local verNum = GetAddOnMetadata("Focused", "Version") or "1.0"
    version:SetText("|cffaaaaaa" .. (GetText("VERSION_PREFIX") or "v") .. " " .. verNum .. "|r")

    local desc = header:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -5)
    desc:SetText(GetText("DESC_ADDON_SUBTITLE") or "Streamlined Focus Targeting and Management")

    local scrollFrame = CreateFrame("ScrollFrame", "FocusedOptionsScroll", f, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", 25, -(HEADER_HEIGHT + TAB_HEIGHT + 40))
    scrollFrame:SetPoint("BOTTOMRIGHT", -45, FOOTER_HEIGHT + 20)

    local content = CreateFrame("Frame", nil, scrollFrame)
    content:SetSize(scrollFrame:GetWidth(), 1)
    scrollFrame:SetScrollChild(content)
    scrollFrame:SetScript("OnSizeChanged", function(self, w, h)
        content:SetWidth(w)
    end)

    local lastElem = nil
    local function ResetLayout()
        lastElem = nil
    end

    local function UpdateButtonWidth(btn)
        if not btn or not btn.GetFontString then
            return
        end
        local textWidth = btn:GetFontString():GetStringWidth()
        if textWidth < 60 then
            textWidth = 60
        end
        btn:SetWidth(textWidth + 40)
    end

    local function CreateButton(parent, text, width, height, callback)
        local btn = CreateFrame("Button", nil, parent, "UIPanelButtonGrayTemplate")
        btn:SetSize(width or 100, height or 25)
        btn:SetText(text)
        btn:GetFontString():SetTextColor(1, 0.82, 0)
        btn:SetScript("OnClick", function(self)
            if callback then
                callback(self)
            end
        end)
        if not width then
            UpdateButtonWidth(btn)
        end
        return btn
    end

    local function CreateHeader(parent, text)
        local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
        fs:SetText(text)
        fs:SetJustifyH("LEFT")
        fs:SetTextColor(unpack(COLORS.HEADER))
        if lastElem then
            fs:SetPoint("TOP", lastElem, "BOTTOM", 0, -25)
            fs:SetPoint("LEFT", parent, "LEFT", 0, 0)
        else
            fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -10)
        end
        lastElem = fs
        return fs
    end

    local function CreateText(parent, text, isSub)
        local fs = parent:CreateFontString(nil, "OVERLAY", isSub and "GameFontHighlightSmall" or "GameFontHighlight")
        fs:SetText(text)
        fs:SetJustifyH("LEFT")
        fs:SetWidth(parent:GetWidth() - 20)
        if isSub then
            fs:SetTextColor(unpack(COLORS.SUB))
        end
        if lastElem then
            fs:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", 0, -8)
        else
            fs:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, -10)
        end
        lastElem = fs
        return fs
    end

    local function CreateCheckbox(parent, label, dbKey, tooltip, callback, xOffset)
        local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
        local displayText = label .. (tooltip and (" " .. COLORS.TIP) or "")
        cb.text = cb:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        cb.text:SetPoint("LEFT", cb, "RIGHT", 5, 0)
        cb.text:SetText(displayText)

        local x = xOffset or 0

        if lastElem then
            cb:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", x, -5)
        else
            cb:SetPoint("TOPLEFT", parent, "TOPLEFT", x, -10)
        end

        local dbVal = FocusedSettings[dbKey]
        if dbKey == "ShowMinimapIcon" then
            dbVal = not (FocusedDB.Minimap and FocusedDB.Minimap.hide)
        end

        if dbVal ~= nil then
            cb:SetChecked(dbVal)
        end

        cb:SetScript("OnClick", function(self)
            local val = self:GetChecked()
            if dbKey == "ShowMinimapIcon" then
                if not FocusedDB.Minimap then
                    FocusedDB.Minimap = {}
                end
                FocusedDB.Minimap.hide = not val
            else
                FocusedSettings[dbKey] = val
            end

            if callback then
                callback(val)
            end
            M:UpdateDependencies()
            if FocusedTargeting and FocusedTargeting.UpdateClassCCMacros then
                FocusedTargeting.UpdateClassCCMacros()
            end
            if Focused_CoreUpdate then
                Focused_CoreUpdate()
            end

            if dbKey == "TextAlertsEnabled" and _G.Focused_CheckThresholds then
                _G.Focused_CheckThresholds(true)
            end
        end)
        if tooltip then
            cb:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(label, 1, 0.82, 0)
                GameTooltip:AddLine(tooltip, 1, 1, 1, true)
                GameTooltip:Show()
            end)
            cb:SetScript("OnLeave", GameTooltip_Hide)
        end
        if dbKey then
            widgets[dbKey] = cb
        end
        lastElem = cb
        return cb
    end

    local function CreateSlider(parent, label, dbKey, minVal, maxVal, step, callback, valFormat)
        local sliderName = "FocusedOptionSlider_" .. (dbKey or GetTime())
        local slider = CreateFrame("Slider", sliderName, parent, "OptionsSliderTemplate")
        slider:SetWidth(200)
        slider:SetMinMaxValues(minVal, maxVal)
        slider:SetValueStep(step)
        slider:SetObeyStepOnDrag(true)
        _G[sliderName .. "Text"]:SetText(label)
        _G[sliderName .. "Low"]:SetText(minVal)
        _G[sliderName .. "High"]:SetText(maxVal)

        if lastElem then
            slider:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", 20, -25)
        else
            slider:SetPoint("TOPLEFT", parent, "TOPLEFT", 20, -30)
        end

        local valText = slider:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
        valText:SetPoint("TOP", slider, "BOTTOM", 0, 0)
        local function UpdateText(val)
            if type(valFormat) == "function" then
                valText:SetText(valFormat(val))
            else
                valText:SetText(string.format(valFormat or "%.1f", val))
            end
        end

        local current = FocusedSettings[dbKey] or minVal
        slider:SetValue(current)
        UpdateText(current)

        slider:SetScript("OnValueChanged", function(self, value)
            local val = math.floor(value * 100 + 0.5) / 100
            FocusedSettings[dbKey] = val
            UpdateText(val)
            if callback then
                callback(val)
            end
        end)
        widgets[dbKey] = slider
        lastElem = slider
        return slider
    end

    local function CreateDropdown(parent, labelText, items, dbKey, callback, xOffset, yOffset, labelXOffset, tooltip)
        local label = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetText(labelText .. (tooltip and (" " .. COLORS.TIP) or ""))
        label:SetTextColor(1, 0.82, 0)
        local offY = yOffset or -25
        local labX = labelXOffset or 0

        if lastElem then
            label:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", labX, offY)
        else
            label:SetPoint("TOPLEFT", parent, "TOPLEFT", labX, -10)
        end
        if tooltip then
            label:SetScript("OnEnter", function(self)
                GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
                GameTooltip:SetText(labelText, 1, 0.82, 0)
                GameTooltip:AddLine(tooltip, 1, 1, 1, true)
                GameTooltip:Show()
            end)
            label:SetScript("OnLeave", GameTooltip_Hide)
        end

        local dd = CreateFrame("Frame", "FocusedDropdown_" .. (dbKey or GetTime()), parent, "UIDropDownMenuTemplate")
        local offX = xOffset or -15
        dd:SetPoint("TOPLEFT", label, "BOTTOMLEFT", offX, -5)
        UIDropDownMenu_SetWidth(dd, 180)
        UIDropDownMenu_JustifyText(dd, "LEFT")

        local function Init(self, level)
            local info = UIDropDownMenu_CreateInfo()
            for _, item in ipairs(items) do
                info.text = item.text
                info.arg1 = item.value
                info.func = function(_, arg)
                    FocusedSettings[dbKey] = arg
                    UIDropDownMenu_SetSelectedValue(dd, arg)
                    UIDropDownMenu_SetText(dd, item.text)
                    if callback then
                        callback(arg)
                    end
                    M:UpdateDependencies()
                end
                info.checked = (FocusedSettings[dbKey] == item.value)
                UIDropDownMenu_AddButton(info, level)
            end
        end
        UIDropDownMenu_Initialize(dd, Init)

        local val = FocusedSettings[dbKey]
        UIDropDownMenu_SetSelectedValue(dd, val)
        local currentText = ""
        for _, item in ipairs(items) do
            if item.value == val then
                currentText = item.text;
                break
            end
        end
        UIDropDownMenu_SetText(dd, currentText)
        local textObj = _G[dd:GetName() .. "Text"]
        if textObj then
            textObj:SetText(currentText)
        end
        widgets[dbKey] = dd
        dd.items = items

        local alignmentFrame = CreateFrame("Frame", nil, parent)
        alignmentFrame:SetSize(1, 1)
        alignmentFrame:SetPoint("TOPLEFT", label, "BOTTOMLEFT", 0, -32)
        lastElem = alignmentFrame
        return dd
    end

    local Panels = {}

    Panels["Intro"] = function(p)
        ResetLayout()
        CreateHeader(p, GetText("INTRO_WELCOME_HEADER"))
        CreateText(p, GetText("INTRO_WELCOME_TEXT"))
        CreateHeader(p, GetText("INTRO_CORE_HEADER"))
        CreateText(p, GetText("INTRO_CORE_TEXT_1"))
        CreateText(p, GetText("INTRO_CORE_TEXT_2"))

        local spacer = CreateFrame("Frame", nil, p)
        spacer:SetSize(1, 20)
        spacer:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", 0, 0)
        lastElem = spacer

        local suppressCb = CreateCheckbox(p, GetText("OPTION_SUPPRESS_WELCOME"), "SuppressLoginMessage",
            GetText("OPTION_SUPPRESS_WELCOME_TOOLTIP"))

        CreateHeader(p, GetText("INTRO_MACROS_HEADER"))
        CreateText(p, GetText("INTRO_MACROS_TEXT_1"))
        CreateText(p, GetText("INTRO_MACROS_TEXT_2"))

        CreateHeader(p, GetText("INTRO_CLIQUE_WHAT_HEADER"))
        CreateText(p, GetText("INTRO_CLIQUE_WHAT_TEXT"))
        CreateText(p, GetText("INTRO_CLIQUE_BENEFIT_TEXT"))

        CreateHeader(p, GetText("INTRO_CLIQUE_HEADER"))
        CreateText(p, GetText("INTRO_CLIQUE_TEXT_1"))
        CreateText(p, GetText("INTRO_CLIQUE_TEXT_2"))
        CreateText(p, GetText("INTRO_CLIQUE_TEXT_3"))
        CreateText(p, GetText("INTRO_CLIQUE_TEXT_4"))

        CreateText(p, "|cffffd100" .. GetText("INTRO_CLIQUE_EXAMPLE_HEADER") .. "|r")
        CreateText(p, GetText("INTRO_CLIQUE_EXAMPLE_1"))
        CreateText(p, GetText("INTRO_CLIQUE_EXAMPLE_2"))
        CreateText(p, GetText("INTRO_CLIQUE_EXAMPLE_3"))
        CreateText(p, GetText("INTRO_CLIQUE_EXAMPLE_4"))

        CreateHeader(p, GetText("INTRO_ONEBUTTON_HEADER"))
        CreateText(p, GetText("INTRO_ONEBUTTON_TEXT_1"))
        CreateText(p, GetText("INTRO_ONEBUTTON_TEXT_2"))
        CreateText(p, GetText("INTRO_ONEBUTTON_TEXT_3"))
        CreateText(p, GetText("INTRO_ONEBUTTON_TEXT_4"))
        CreateHeader(p, GetText("INTRO_TRACKING_HEADER"))
        CreateText(p, GetText("INTRO_TRACKING_TEXT_1"))
        CreateText(p, GetText("INTRO_TRACKING_TEXT_2"))
        CreateText(p, GetText("INTRO_TRACKING_TEXT_3"))
    end

    Panels["Frame"] = function(p)
        ResetLayout()
        CreateHeader(p, GetText("HEADER_FRAME_CONTROL"))

        CreateCheckbox(p, GetText("CHECKBOX_LOCK_FRAME"), "LockFrame", GetText("TOOLTIP_LOCKFRAME_LINE1"), function()
            if _G.Focused_ApplyLockFrame then
                _G.Focused_ApplyLockFrame()
            end
        end)
        CreateText(p, GetText("TIP_DRAG_INSTRUCTION"), true)
        CreateCheckbox(p, GetText("CHECKBOX_CLICKTHROUGH"), "ClickThrough", GetText("TOOLTIP_CLICKTHROUGH_LINE1"),
            function()
                if _G.Focused_ApplyClickThrough then
                    _G.Focused_ApplyClickThrough()
                end
            end)

        CreateHeader(p, GetText("HEADER_VISIBILITY"))
        local function GetTimeoutItems(defaultSec, maxMin)
            local t = {}
            local maxSec = maxMin * 60
            for sec = 0, maxSec, 15 do
                local label
                if sec == 0 then
                    label = "0 sec (Instant)"
                elseif sec < 60 then
                    label = sec .. " sec"
                elseif (sec % 60) == 0 then
                    label = (sec / 60) .. " min"
                else
                    label = math.floor(sec / 60) .. "m " .. (sec % 60) .. "s"
                end
                if sec == defaultSec then
                    label = label .. " (Default)"
                end
                table.insert(t, {
                    text = label,
                    value = sec
                })
            end
            return t
        end

        CreateCheckbox(p, GetText("CHECKBOX_HIDE_STALE"), "HideStaleFocus", GetText("TOOLTIP_HIDE_STALE"), function()
            M:UpdateDependencies()
        end)
        local lostItems = GetTimeoutItems(30, 3)
        local lostDD = CreateDropdown(p, "", lostItems, "HideStaleFocusDuration", nil, 1, -2)
        local lostDesc = CreateText(p, "Recommended: 30 sec", true)
        lostDesc:ClearAllPoints()
        lostDesc:SetPoint("TOPLEFT", lostDD, "BOTTOMLEFT", 20, 0)
        lastElem = lostDesc

        local clearCB = CreateCheckbox(p, GetText("CHECKBOX_HIDE_CLEARED"), "HideClearedFocus",
            GetText("TOOLTIP_HIDE_CLEARED"), function()
                M:UpdateDependencies()
            end)
        clearCB:ClearAllPoints()
        clearCB:SetPoint("TOP", lostDesc, "BOTTOM", 0, -25)
        clearCB:SetPoint("LEFT", p, "LEFT", 0, 0)
        local clearedItems = GetTimeoutItems(120, 3)
        local clearDD = CreateDropdown(p, "", clearedItems, "HideClearedFocusDuration", nil, 10, -2)
        local clearDesc = CreateText(p, "Recommended: 2 min", true)
        clearDesc:ClearAllPoints()
        clearDesc:SetPoint("TOPLEFT", clearDD, "BOTTOMLEFT", 20, 0)
        lastElem = clearDesc

        CreateHeader(p, GetText("HEADER_INTERFACE_BUTTONS"))
        CreateCheckbox(p, GetText("CHECKBOX_SHOW_SET_BUTTON"), "ShowSetButton", GetText("TOOLTIP_SHOW_SET_BUTTON"),
            function()
                if _G.Focused_ApplyLayout then
                    _G.Focused_ApplyLayout(FocusedSettings.UIStyle)
                end
                M:UpdateDependencies()
            end)
        CreateCheckbox(p, GetText("CHECKBOX_SHOW_SETTINGS_BUTTON"), "EnableSettingsButton",
            GetText("TOOLTIP_SHOW_SETTINGS_BUTTON"), function()
                if _G.Focused_ApplyLayout then
                    _G.Focused_ApplyLayout(FocusedSettings.UIStyle)
                end
                M:UpdateDependencies()
            end)

        local modItems = {{
            text = GetText("SET_MOD_NONE"),
            value = "NONE"
        }, {
            text = GetText("SET_MOD_SHIFT"),
            value = "SHIFT"
        }, {
            text = GetText("SET_MOD_ALT"),
            value = "ALT"
        }, {
            text = GetText("SET_MOD_CTRL"),
            value = "CTRL"
        }, {
            text = GetText("SET_MOD_DISABLED"),
            value = "DISABLED"
        }}
        CreateDropdown(p, GetText("DROPDOWN_SETTINGS_MODIFIER"), modItems, "SettingsClickModifier", nil, nil, -5)

        CreateCheckbox(p, GetText("CHECKBOX_SWAP_CLASSIC_BUTTONS"), "SwapClassicButtons",
            GetText("TOOLTIP_SWAP_BUTTONS"), function()
                if _G.Focused_ApplyLayout then
                    _G.Focused_ApplyLayout(FocusedSettings.UIStyle)
                end
            end)
        CreateCheckbox(p, GetText("CHECKBOX_HIDE_IN_COMBAT"), "HideInCombat", GetText("TOOLTIP_HIDE_IN_COMBAT"))

        CreateHeader(p, GetText("HEADER_CLICK_ZONES"))

        local tgtModItems = {{
            text = GetText("TGT_MOD_NONE"),
            value = "NONE"
        }, {
            text = GetText("TGT_MOD_SHIFT"),
            value = "SHIFT"
        }, {
            text = GetText("TGT_MOD_ALT"),
            value = "ALT"
        }, {
            text = GetText("TGT_MOD_CTRL"),
            value = "CTRL"
        }, {
            text = GetText("TGT_MOD_DISABLED"),
            value = "DISABLED"
        }}
        CreateDropdown(p, GetText("DROPDOWN_TARGET_MODIFIER"), tgtModItems, "TargetingClickModifier", function()
            if Focused_CoreUpdate then
                Focused_CoreUpdate()
            end
        end)

        CreateCheckbox(p, GetText("CHECKBOX_BAR_TARGETING"), "EnableBarTargeting", GetText("TOOLTIP_BAR_TARGETING"),
            function()
                if _G.Focused_ApplyLayout then
                    _G.Focused_ApplyLayout(FocusedSettings.UIStyle)
                end
            end)
        CreateCheckbox(p, GetText("CHECKBOX_TOF_TARGETING"), "EnableToFTargeting", GetText("TOOLTIP_TOF_TARGETING"),
            function()
                if _G.Focused_ApplyLayout then
                    _G.Focused_ApplyLayout(FocusedSettings.UIStyle)
                end
            end)

        widgets["HideStaleFocusDuration"] = lostDD
        widgets["HideClearedFocusDuration"] = clearDD
    end

    Panels["Display"] = function(p)
        ResetLayout()
        CreateHeader(p, GetText("HEADER_DISPLAY_OPTIONS"))
        CreateCheckbox(p, GetText("CHECKBOX_CLASSCOLOR_HEALTH"), "ClassColorHealthbar", nil, function()
            if Focused_CoreUpdate then
                Focused_CoreUpdate()
            end
        end)
        CreateCheckbox(p, GetText("CHECKBOX_SHOW_CASTBAR"), "ShowCastBar", nil, function()
            if _G.UpdateFocusCastBar then
                _G.UpdateFocusCastBar(focusUnit)
            end
        end)

        local styleItems = {{
            text = GetText("OPTION_PORTRAIT_STYLE_3D") or "3D Portrait",
            value = "3D"
        }, {
            text = GetText("OPTION_PORTRAIT_STYLE_CLASS") or "Class Icon (2D)",
            value = "2D"
        }}
        local ddPortrait = CreateDropdown(p, GetText("OPTION_PORTRAIT_STYLE") or "Portrait Style", styleItems,
            "PortraitStyle", function()
                if _G.Focused_ApplyLayout then
                    _G.Focused_ApplyLayout(FocusedSettings.UIStyle)
                end
                M:UpdateDependencies()
            end)

        local cbOverlay = CreateCheckbox(p, GetText("OPTION_CLASS_ICON_OVERLAY") or "Show Class Icon Overlay",
            "ShowClassIconOverlay", GetText("OPTION_CLASS_ICON_OVERLAY_TOOLTIP"), function()
                if _G.Focused_ApplyLayout then
                    _G.Focused_ApplyLayout(FocusedSettings.UIStyle)
                end
            end, 15)

        lastElem = cbOverlay

        local cbPVP = CreateCheckbox(p, GetText("CHECKBOX_SHOW_PVP") or "Show PVP Icon", "ShowPVPIcon", GetText(
            "CHECKBOX_SHOW_PVP_TOOLTIP") or "Displays a faction icon next to the portrait if the unit is PVP flagged.",
            function()
                if _G.Focused_CoreUpdate then
                    _G.Focused_CoreUpdate(true)
                end
            end, 0)

        lastElem = cbPVP

        -- [NEW] Leader Icon Checkbox
        local cbLeader = CreateCheckbox(p, GetText("CHECKBOX_SHOW_LEADER") or "Show Group Leader Icon",
            "ShowLeaderIcon", GetText("CHECKBOX_SHOW_LEADER_TOOLTIP") or
                "Displays a crown icon if the unit is the group leader.", function()
                if _G.Focused_ApplyLayout then
                    _G.Focused_ApplyLayout(FocusedSettings.UIStyle)
                end
            end, 0)

        lastElem = cbLeader

        CreateHeader(p, GetText("HEADER_THRESHOLDS"))

        CreateCheckbox(p, GetText("CHECKBOX_WARN_ICON"), "WarningIconEnabled", GetText("CHECKBOX_WARN_ICON_TOOLTIP"),
            function()
                if _G.Focused_CheckThresholds then
                    _G.Focused_CheckThresholds()
                end
            end)
        CreateCheckbox(p, GetText("CHECKBOX_PULSE_ICON"), "WarningFlashEnabled", GetText("TOOLTIP_PULSE_ICON"),
            function()
                if _G.Focused_CheckThresholds then
                    _G.Focused_CheckThresholds()
                end
            end)
        CreateCheckbox(p, GetText("CHECKBOX_PULSE_BORDER"), "BorderFlashEnabled", GetText("TOOLTIP_PULSE_BORDER"),
            function()
                if _G.Focused_CheckThresholds then
                    _G.Focused_CheckThresholds()
                end
            end)

        local speedItems = {{
            text = GetText("SPEED_FAST"),
            value = 0.5
        }, {
            text = GetText("SPEED_MEDIUM"),
            value = 1.0
        }, {
            text = GetText("SPEED_SLOW"),
            value = 2.0
        }}
        local speedDD = CreateDropdown(p, GetText("DROPDOWN_FLASH_SPEED"), speedItems, "FlashSpeed", function()
            if _G.Focused_CheckThresholds then
                _G.Focused_CheckThresholds()
            end
        end, -15, -5, 0)

        local testBtn = CreateButton(p, GetText("BUTTON_TEST_MODE_OFF"), 130, 26, function(self)
            if _G.Focused_CycleTestMode then
                local state = _G.Focused_CycleTestMode()
                if state == 1 then
                    self:SetText(GetText("BUTTON_TEST_MODE_FIXED"))
                elseif state == 2 then
                    self:SetText(GetText("BUTTON_TEST_MODE_CYCLING"))
                else
                    self:SetText(GetText("BUTTON_TEST_MODE_OFF"))
                end
            end
        end)

        testBtn:SetScript("OnShow", function(self)
            local isTesting = _G.Focused_IsTestMode and _G.Focused_IsTestMode()
            if isTesting then
            else
                self:SetText(GetText("BUTTON_TEST_MODE_OFF"))
            end
            UpdateButtonWidth(self)
        end)

        testBtn:SetPoint("LEFT", speedDD, "RIGHT", 15, 3)

        local cbTextAlert = CreateCheckbox(p, GetText("OPTION_TEXT_ALERTS"), "TextAlertsEnabled",
            GetText("OPTION_TEXT_ALERTS_TOOLTIP"), nil, 15)

        local threatCB = CreateCheckbox(p, GetText("CHECKBOX_THREAT_WARN"), "ThreatWarningEnabled",
            GetText("TOOLTIP_THREAT_WARN"), function()
                if _G.Focused_CheckThresholds then
                    _G.Focused_CheckThresholds()
                end
            end)

        threatCB:ClearAllPoints()
        threatCB:SetPoint("TOPLEFT", cbTextAlert, "BOTTOMLEFT", -15, -10)
        lastElem = threatCB

        CreateText(p, GetText("LEGEND_HEADER"), true)
        CreateText(p, GetText("LEGEND_AGGRO"), true)
        CreateText(p, GetText("LEGEND_WARNING"), true)
        CreateText(p, GetText("LEGEND_HEALTH"), true)

        local spacer = CreateFrame("Frame", nil, p)
        spacer:SetSize(1, 10)
        spacer:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", 0, 0)
        lastElem = spacer

        local healthCB = CreateCheckbox(p, GetText("CHECKBOX_WARN_HEALTH"), "HealthWarningEnabled",
            GetText("CHECKBOX_WARN_HEALTH_TOOLTIP"), function()
                if _G.Focused_CheckThresholds then
                    _G.Focused_CheckThresholds()
                end
            end)

        local hSlider = CreateSlider(p, GetText("SLIDER_WARN_HEALTH"), "HealthWarningThreshold", 0.05, 0.95, 0.05,
            function()
                if _G.Focused_CheckThresholds then
                    _G.Focused_CheckThresholds()
                end
            end, function(val)
                return string.format("%.0f%%", val * 100)
            end)
        hSlider:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(GetText("SLIDER_WARN_HEALTH_TOOLTIP"), nil, nil, nil, nil, true)
            GameTooltip:Show()
        end)
        hSlider:SetScript("OnLeave", GameTooltip_Hide)
        lastElem = hSlider

        local manaCB = CreateCheckbox(p, GetText("CHECKBOX_WARN_MANA"), "ManaWarningEnabled",
            GetText("CHECKBOX_WARN_MANA_TOOLTIP"), function()
                if _G.Focused_CheckThresholds then
                    _G.Focused_CheckThresholds()
                end
            end)

        manaCB:ClearAllPoints()
        manaCB:SetPoint("TOPLEFT", hSlider, "BOTTOMLEFT", -20, -10)
        lastElem = manaCB

        local mSlider = CreateSlider(p, GetText("SLIDER_WARN_MANA"), "ManaWarningThreshold", 0.05, 0.95, 0.05,
            function()
                if _G.Focused_CheckThresholds then
                    _G.Focused_CheckThresholds()
                end
            end, function(val)
                return string.format("%.0f%%", val * 100)
            end)
        mSlider:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(GetText("SLIDER_WARN_MANA_TOOLTIP"), nil, nil, nil, nil, true)
            GameTooltip:Show()
        end)
        mSlider:SetScript("OnLeave", GameTooltip_Hide)

        CreateHeader(p, GetText("HEADER_TEXT_MARKERS"))
        CreateCheckbox(p, GetText("CHECKBOX_SHOW_NUMBERS"), "ShowNumericValues", nil, function()
            if Focused_CoreUpdate then
                Focused_CoreUpdate()
            end
        end)
        CreateCheckbox(p, GetText("CHECKBOX_SHOW_PERCENT"), "ShowPercentageValues", GetText("TOOLTIP_SHOW_PERCENT"),
            function()
                if Focused_CoreUpdate then
                    Focused_CoreUpdate()
                end
            end)
        CreateCheckbox(p, GetText("CHECKBOX_SHOW_MARKERS"), "ShowRaidMarkers", nil, function()
            if Focused_CoreUpdate then
                Focused_CoreUpdate()
            end
        end)
        CreateHeader(p, GetText("HEADER_MINIMAP"))
        local mmLib = LibStub("LibDBIcon-1.0", true)
        local mmCb = CreateCheckbox(p, GetText("CHECKBOX_MINIMAP_ICON"), "ShowMinimapIcon", nil, function(val)
            if not FocusedDB.Minimap then
                FocusedDB.Minimap = {}
            end
            FocusedDB.Minimap.hide = not val
            if mmLib then
                if val then
                    mmLib:Show("Focused")
                else
                    mmLib:Hide("Focused")
                end
            end
        end)
        if FocusedDB.Minimap then
            mmCb:SetChecked(not FocusedDB.Minimap.hide)
        else
            mmCb:SetChecked(true)
        end
    end

    Panels["Appearance"] = function(p)
        ResetLayout()
        CreateHeader(p, GetText("HEADER_THEME"))
        CreateCheckbox(p, GetText("CHECKBOX_MODERN_STYLE"), "UIStyle", nil, function(val)
            FocusedSettings.UIStyle = val and "modern" or "classic"
            if _G.Focused_ApplyLayout then
                _G.Focused_ApplyLayout(FocusedSettings.UIStyle)
            end
            M:UpdateDependencies()
        end)
        if widgets["UIStyle"] then
            widgets["UIStyle"]:SetChecked(FocusedSettings.UIStyle == "modern")
        end
        CreateHeader(p, GetText("HEADER_ORIENTATION"))
        CreateCheckbox(p, GetText("CHECKBOX_FLIP_MODERN"), "ModernLayoutFlipped", GetText("TOOLTIP_FLIP_MODERN_LINE1"),
            function()
                if _G.Focused_ApplyLayout then
                    _G.Focused_ApplyLayout(FocusedSettings.UIStyle)
                end
            end)
        CreateCheckbox(p, GetText("CHECKBOX_FLIP_CLASSIC"), "ClassicLayoutFlipped", GetText("TOOLTIP_FLIP_CLASSIC"),
            function()
                if _G.Focused_ApplyLayout then
                    _G.Focused_ApplyLayout(FocusedSettings.UIStyle)
                end
            end)
        CreateHeader(p, GetText("HEADER_SCALING"))
        local scalePanel = CreateFrame("Frame", nil, p, "BackdropTemplate")
        scalePanel:SetBackdrop({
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
        scalePanel:SetBackdropColor(0, 0, 0, 0.3)
        scalePanel:SetBackdropBorderColor(0.5, 0.5, 0.5, 0.5)
        scalePanel:SetSize(280, 190)
        if lastElem then
            scalePanel:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", 0, -10)
        else
            scalePanel:SetPoint("TOPLEFT", p, "TOPLEFT", 10, -10)
        end

        local panelWidth = scalePanel:GetWidth()
        local sliderWidth = 200
        local centerX = (panelWidth - sliderWidth) / 2

        local s1 = CreateSlider(scalePanel, GetText("SLIDER_FRAME_SCALE"), "FrameScale", 0.5, 2.0, 0.05, function(val)
            if _G.Focused_ApplyFrameScale then
                _G.Focused_ApplyFrameScale(val)
            end
        end, function(val)
            return string.format("%d%% (Default: 100%%)", val * 100)
        end)
        s1:ClearAllPoints()
        s1:SetPoint("TOPLEFT", scalePanel, "TOPLEFT", centerX, -30)

        local s2 = CreateSlider(scalePanel, GetText("SLIDER_BG_OPACITY"), "BackgroundOpacity", 0, 1, 0.1, function()
            M:LoadOptions()
        end, function(val)
            return string.format("%d%% (Default: 80%%)", val * 100)
        end)
        s2:ClearAllPoints()
        s2:SetPoint("TOP", s1, "BOTTOM", 0, -35)

        local s3 = CreateSlider(scalePanel, GetText("SLIDER_BORDER_OPACITY"), "BorderOpacity", 0, 1, 0.1, function()
            M:LoadOptions()
        end, function(val)
            return string.format("%d%% (Default: 80%%)", val * 100)
        end)
        s3:ClearAllPoints()
        s3:SetPoint("TOP", s2, "BOTTOM", 0, -35)

        lastElem = scalePanel
    end

    Panels["Macros"] = function(p)
        ResetLayout()
        CreateHeader(p, GetText("HEADER_TARGETING_LOGIC"))
        CreateCheckbox(p, GetText("CHECKBOX_ENABLE_FOCUS_MOUSEOVER"), "EnableFocusMouseover",
            GetText("TOOLTIP_FOCUS_MOUSEOVER_LINE1") .. "\n\n" .. GetText("TOOLTIP_FOCUS_MOUSEOVER_LINE2"))
        CreateCheckbox(p, GetText("CHECKBOX_ENABLE_TARGET_MOUSEOVER"), "EnableTargetMouseover",
            GetText("TOOLTIP_TARGET_MOUSEOVER_LINE1") .. "\n\n" .. GetText("TOOLTIP_TARGET_MOUSEOVER_LINE2"))
        CreateHeader(p, GetText("HEADER_FOCUS_MODIFIER"))
        local modItems = {{
            text = GetText("MACRO_NO_MOD"),
            value = "NONE"
        }, {
            text = GetText("MACRO_MOD_ALT"),
            value = "ALT"
        }, {
            text = GetText("MACRO_MOD_SHIFT"),
            value = "SHIFT"
        }, {
            text = GetText("MACRO_MOD_CTRL"),
            value = "CTRL"
        }}
        CreateDropdown(p, GetText("DROPDOWN_MODIFIER_LABEL"), modItems, "FocusCastModifier", function()
            if FocusedTargeting then
                FocusedTargeting.UpdateClassCCMacros()
            end
        end, nil, nil, nil, GetText("TOOLTIP_MACRO_MODIFIER_TOOLTIP"))
        CreateText(p, "|cffffd100" .. GetText("MACRO_HELP_HEADER") .. "|r")
        CreateText(p, GetText("MACRO_HELP_LINE1"), true)
        CreateText(p, GetText("MACRO_HELP_LINE2"), true)
        CreateText(p, GetText("MACRO_HELP_LINE3"), true)
        CreateHeader(p, GetText("HEADER_MACRO_MANAGEMENT"))

        local genBtn = CreateButton(p, GetText("BUTTON_UPDATE_MACRO"), nil, 25, function()
            if FocusedTargeting and FocusedTargeting.UpdateClassCCMacros then
                FocusedTargeting.UpdateClassCCMacros(true)
            end
        end)

        if lastElem then
            genBtn:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", 0, -20)
        else
            genBtn:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -10)
        end
    end

    Panels["Automation"] = function(p)
        ResetLayout()
        CreateHeader(p, GetText("HEADER_AUTOMATION"))

        CreateHeader(p, GetText("HEADER_AUTOMARK_HELPER"))
        CreateText(p, GetText("DESC_AUTOMARK_HELPER"), true)

        CreateCheckbox(p, GetText("CHECKBOX_ENABLE_AUTOMARK"), "AutoMarkEnabled", GetText("TOOLTIP_AUTOMARK_ENABLED"),
            function(val)
                if _G.FocusedMark then
                    _G.FocusedMark:Toggle(val)
                end
            end)

        CreateCheckbox(p, GetText("CHECKBOX_AUTOMARK_CLEAR"), "EnableAutoMarkClear", GetText("TOOLTIP_AUTOMARK_CLEAR"),
            nil, 15)

        local raidIconItems = {{
            text = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_8:0|t " .. GetText("ICON_SKULL"),
            value = 8
        }, {
            text = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_7:0|t " .. GetText("ICON_CROSS"),
            value = 7
        }, {
            text = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_6:0|t " .. GetText("ICON_SQUARE"),
            value = 6
        }, {
            text = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_5:0|t " .. GetText("ICON_MOON"),
            value = 5
        }, {
            text = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_4:0|t " .. GetText("ICON_TRIANGLE"),
            value = 4
        }, {
            text = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_3:0|t " .. GetText("ICON_DIAMOND"),
            value = 3
        }, {
            text = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_2:0|t " .. GetText("ICON_CIRCLE"),
            value = 2
        }, {
            text = "|TInterface\\TargetingFrame\\UI-RaidTargetingIcon_1:0|t " .. GetText("ICON_STAR"),
            value = 1
        }}

        CreateDropdown(p, GetText("DROPDOWN_HELPER_ICON"), raidIconItems, "AutoMarkHelperIcon", function()
            if _G.FocusedMark and _G.FocusedMark.RefreshIcons then
                _G.FocusedMark:RefreshIcons()
            end
        end, nil, nil, 15, GetText("TOOLTIP_HELPER_ICON"))

        CreateHeader(p, GetText("HEADER_AUTOFOCUS_MARK"))
        CreateText(p, GetText("DESC_AUTOFOCUS_MARK"), true)

        CreateCheckbox(p, GetText("CHECKBOX_ENABLE_AUTOFOCUS"), "EnableAutoTargetMark",
            GetText("TOOLTIP_AUTOFOCUS_ENABLED"))

        CreateDropdown(p, GetText("DROPDOWN_TRIGGER_ICON"), raidIconItems, "AutoMarkTriggerIcon", nil, nil, -5, 15,
            GetText("TOOLTIP_TRIGGER_ICON"))

        local warning = p:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        warning:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", 15, -15)
        warning:SetTextColor(1, 0.2, 0.2)
        warning:SetWidth(p:GetWidth() - 40)
        warning:SetJustifyH("LEFT")

        p:SetScript("OnUpdate", function(self, elapsed)
            self.timer = (self.timer or 0) + elapsed
            if self.timer > 0.5 then

                if FocusedSettings and FocusedSettings.AutoMarkHelperIcon == FocusedSettings.AutoMarkTriggerIcon then
                    warning:SetText("|cffff0000" .. GetText("WARNING_ICON_CONFLICT") .. "|r")
                else
                    warning:SetText("")
                end
                self.timer = 0
            end
        end)

        CreateHeader(p, GetText("HEADER_GROUP_SYNC"))
        CreateCheckbox(p, GetText("CHECKBOX_ADOPTION"), "EnableFocusAdoption", GetText("TOOLTIP_ADOPTION_LINE1"))

        local npItems = {{
            text = GetText("DISABLED"),
            value = "off"
        }, {
            text = GetText("ENEMIES_ONLY"),
            value = "enemies"
        }, {
            text = GetText("FRIENDS_ONLY"),
            value = "friends"
        }, {
            text = GetText("ALL_UNITS"),
            value = "all"
        }}
        CreateDropdown(p, GetText("NAMEPLATE_VISIBILITY_LABEL"), npItems, "NameplateMode", function(val)
            if not InCombatLockdown() then
                SetCVar("nameplateShowFriends", (val == "friends" or val == "all") and 1 or 0)
                SetCVar("nameplateShowEnemies", (val == "enemies" or val == "all") and 1 or 0)
            end
        end)

        CreateText(p, GetText("TEXT_NAMEPLATE_CRITICAL"), true)
        CreateText(p, GetText("TEXT_NAMEPLATE_REC"), true)

        local helpItems = {{
            text = GetText("HELPER_MARK_TARGET"),
            value = "target"
        }, {
            text = GetText("HELPER_DISPEL"),
            value = "dispel"
        }, {
            text = GetText("HELPER_INTERRUPT"),
            value = "interrupt"
        }}
        CreateDropdown(p, GetText("HELPER_MODE_LABEL"), helpItems, "FocusTargetHelperMode", function(val)
            if _G.FocusedMark then
                _G.FocusedMark:SetMode(val)
            end
        end)

        CreateHeader(p, GetText("HEADER_INTERRUPT_FILTERS"))
        CreateText(p, GetText("TEXT_INTERRUPT_EXPLAIN"), true)
        CreateCheckbox(p, GetText("CHECKBOX_PVP_SPELLS"), "InterruptPVP", GetText("TOOLTIP_PVP_SPELLS"))
        CreateCheckbox(p, GetText("CHECKBOX_PVE_SPELLS"), "InterruptPVE", GetText("TOOLTIP_PVE_SPELLS"))
    end

    Panels["Profiles"] = function(p)
        ResetLayout()
        local db = ns.Database or _G[AddOnName].Database

        CreateHeader(p, GetText("HEADER_PROFILES") or "Profile Management")
        local currentName = db:GetCurrentProfileName()
        local label = p:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        label:SetText(GetText("LABEL_CURRENT_PROFILE") or "Current Profile")
        label:SetTextColor(1, 0.82, 0)

        if lastElem then
            label:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", 0, -15)
        else
            label:SetPoint("TOPLEFT", p, "TOPLEFT", 0, -10)
        end

        local dd = CreateFrame("Frame", "FocusedProfileSelectDD", p, "UIDropDownMenuTemplate")
        dd:SetPoint("TOPLEFT", label, "BOTTOMLEFT", -15, -5)
        UIDropDownMenu_SetWidth(dd, 180)
        UIDropDownMenu_JustifyText(dd, "LEFT")

        local function InitDD(self, level)
            local info = UIDropDownMenu_CreateInfo()
            local list = db:GetProfileList()
            for _, name in ipairs(list) do
                info.text = name
                info.arg1 = name
                info.func = function(_, arg)
                    db:SetProfile(arg)
                    UIDropDownMenu_SetSelectedValue(dd, arg)
                    UIDropDownMenu_SetText(dd, arg)
                    M:RefreshOptions()
                end
                info.checked = (name == db:GetCurrentProfileName())
                UIDropDownMenu_AddButton(info, level)
            end
        end
        UIDropDownMenu_Initialize(dd, InitDD)
        UIDropDownMenu_SetSelectedValue(dd, currentName)
        UIDropDownMenu_SetText(dd, currentName)

        local resetBtn = CreateButton(p, GetText("BUTTON_RESET_PROFILE") or "Reset Profile", 120, 25, function()
            db:ResetProfile()
            M:RefreshOptions()
        end)
        resetBtn:SetPoint("LEFT", dd, "RIGHT", -5, 2)

        resetBtn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(GetText("BUTTON_RESET_PROFILE"), 1, 0.82, 0)
            GameTooltip:AddLine(GetText("RESET_PROFILE_DESC"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        resetBtn:SetScript("OnLeave", GameTooltip_Hide)

        lastElem = dd

        local spacer = CreateFrame("Frame", nil, p)
        spacer:SetSize(1, 20)
        spacer:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", 0, 0)
        lastElem = spacer

        CreateHeader(p, GetText("HEADER_CREATE_PROFILE") or "Create New Profile")
        local editBox = CreateFrame("EditBox", "FocusedNewProfileEdit", p, "InputBoxTemplate")
        editBox:SetSize(180, 30)
        editBox:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", 5, -10)
        editBox:SetAutoFocus(false)
        editBox:SetText(GetText("EDITBOX_NEW_PROFILE") or "New Profile Name")
        editBox:SetScript("OnEnterPressed", function(self)
            self:ClearFocus()
        end)
        editBox:SetScript("OnEditFocusGained", function(self)
            self:SetText("");
            self:SetTextColor(1, 1, 1)
        end)

        local createBtn = CreateButton(p, GetText("BUTTON_CREATE") or "Create", 100, 25, function()
            local text = editBox:GetText()
            if text and text ~= "" and text ~= "New Profile Name" then
                db:CreateProfile(text)
                UIDropDownMenu_Initialize(dd, InitDD)
                UIDropDownMenu_SetSelectedValue(dd, text)
                UIDropDownMenu_SetText(dd, text)
                M:RefreshOptions()
            end
        end)
        createBtn:SetPoint("LEFT", editBox, "RIGHT", 10, 0)

        createBtn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(GetText("HEADER_CREATE_PROFILE"), 1, 0.82, 0)
            GameTooltip:AddLine(GetText("CREATE_PROFILE_DESC"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        createBtn:SetScript("OnLeave", GameTooltip_Hide)

        lastElem = editBox

        local spacer2 = CreateFrame("Frame", nil, p)
        spacer2:SetSize(1, 20)
        spacer2:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", 0, 0)
        lastElem = spacer2

        CreateHeader(p, GetText("HEADER_DELETE_PROFILE") or "Delete Profile")
        local delDD = CreateFrame("Frame", "FocusedProfileDeleteDD", p, "UIDropDownMenuTemplate")
        delDD:SetPoint("TOPLEFT", lastElem, "BOTTOMLEFT", -15, -10)
        UIDropDownMenu_SetWidth(delDD, 180)
        UIDropDownMenu_JustifyText(delDD, "LEFT")

        delDD:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(GetText("HEADER_DELETE_PROFILE"), 1, 0.82, 0)
            GameTooltip:AddLine(GetText("DELETE_PROFILE_TOOLTIP") or "You cannot delete the active profile.", 1, 1, 1,
                true)
            GameTooltip:Show()
        end)
        delDD:SetScript("OnLeave", GameTooltip_Hide)

        local selectedDel = nil
        local function InitDelDD(self, level)
            local info = UIDropDownMenu_CreateInfo()
            local list = db:GetProfileList()
            local active = db:GetCurrentProfileName()
            local count = 0
            for _, name in ipairs(list) do
                if name ~= "Default" and name ~= active then
                    count = count + 1
                    info.text = name
                    info.arg1 = name
                    info.func = function()
                        selectedDel = name
                        UIDropDownMenu_SetSelectedValue(delDD, name)
                        UIDropDownMenu_SetText(delDD, name)
                        CloseDropDownMenus()
                    end
                    info.checked = (name == selectedDel)
                    UIDropDownMenu_AddButton(info, level)
                end
            end
            if count == 0 then
                info.text = "|cff888888" .. (GetText("NO_PROFILES_TO_DELETE") or "No eligible profiles") .. "|r"
                info.func = nil;
                info.isTitle = true;
                info.notCheckable = true;
                info.checked = false
                UIDropDownMenu_AddButton(info, level)
            end
        end
        UIDropDownMenu_Initialize(delDD, InitDelDD)
        UIDropDownMenu_SetText(delDD, GetText("SELECT_TO_DELETE") or "Select Profile")

        local deleteBtn = CreateButton(p, GetText("BUTTON_DELETE") or "Delete", 100, 25, function()
            if selectedDel then
                if not p.confirmDialog then
                    local cd = CreateFrame("Frame", nil, optionsFrame, "BackdropTemplate")
                    cd:SetWidth(380);
                    cd:SetPoint("CENTER", optionsFrame, "CENTER", 0, 0);
                    cd:SetFrameStrata("FULLSCREEN_DIALOG");
                    cd:EnableMouse(true)
                    cd:SetBackdrop({
                        bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
                        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
                        tile = true,
                        tileSize = 32,
                        edgeSize = 32,
                        insets = {
                            left = 11,
                            right = 12,
                            top = 12,
                            bottom = 11
                        }
                    })
                    cd:SetBackdropColor(0, 0, 0, 1)
                    cd.icon = cd:CreateTexture(nil, "ARTWORK");
                    cd.icon:SetTexture("Interface\\DialogFrame\\UI-Dialog-Icon-AlertNew");
                    cd.icon:SetSize(48, 48);
                    cd.icon:SetPoint("TOPLEFT", 20, -30)
                    cd.text = cd:CreateFontString(nil, "OVERLAY", "GameFontHighlight");
                    cd.text:SetPoint("TOPLEFT", cd, "TOPLEFT", 78, -30);
                    cd.text:SetWidth(270);
                    cd.text:SetJustifyH("CENTER");
                    cd.text:SetWordWrap(true)
                    local buttonOffset = 20
                    cd.yes = CreateButton(cd, YES, 80, 25, function()
                        if cd.data then
                            db:DeleteProfile(cd.data);
                            selectedDel = nil;
                            UIDropDownMenu_SetText(delDD, GetText("SELECT_TO_DELETE") or "Select Profile");
                            UIDropDownMenu_Initialize(delDD, InitDelDD);
                            UIDropDownMenu_Initialize(dd, InitDD)
                        end
                        cd:Hide()
                    end)
                    cd.yes:SetPoint("BOTTOMRIGHT", cd, "BOTTOM", -5 + buttonOffset, 15)
                    cd.no = CreateButton(cd, NO, 80, 25, function()
                        cd:Hide()
                    end);
                    cd.no:SetPoint("BOTTOMLEFT", cd, "BOTTOM", 5 + buttonOffset, 15)
                    p.confirmDialog = cd
                end
                p.confirmDialog.text:SetText(GetText("CONFIRM_DELETE_PROFILE"):format(selectedDel))
                local textHeight = p.confirmDialog.text:GetStringHeight()
                local newHeight = textHeight + 90;
                if newHeight < 120 then
                    newHeight = 120
                end
                p.confirmDialog:SetHeight(newHeight);
                p.confirmDialog.data = selectedDel;
                p.confirmDialog:Show()
            end
        end)
        deleteBtn:SetPoint("LEFT", delDD, "RIGHT", -5, 2)

        deleteBtn:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(GetText("BUTTON_DELETE"), 1, 0.82, 0)
            GameTooltip:AddLine(GetText("BUTTON_DELETE_TOOLTIP"), 1, 1, 1, true)
            GameTooltip:Show()
        end)
        deleteBtn:SetScript("OnLeave", GameTooltip_Hide)
    end

    local currentTabFrame = nil
    local tabButtons = {}

    local function ShowTab(id)
        if currentTabFrame then
            currentTabFrame:Hide()
        end
        if not f.TabContent then
            f.TabContent = {}
        end
        if not f.TabContent[id] then
            local c = CreateFrame("Frame", nil, content)
            c:SetSize(WIN_WIDTH - 80, 600)
            c:SetPoint("TOPLEFT", 10, -10)
            if Panels[id] then
                Panels[id](c)
            end
            f.TabContent[id] = c
        end
        currentTabFrame = f.TabContent[id];
        currentTabFrame:Show();
        scrollFrame:SetVerticalScroll(0);
        M:UpdateDependencies()
    end

    local Tabs = {{
        id = "Intro",
        text = "Intro"
    }, {
        id = "Frame",
        text = "Frame"
    }, {
        id = "Display",
        text = "Display"
    }, {
        id = "Appearance",
        text = "Visuals"
    }, {
        id = "Macros",
        text = "Macros"
    }, {
        id = "Automation",
        text = "Automation"
    }, {
        id = "Profiles",
        text = "Profiles"
    }}
    local btnWidth = 90;
    local btnGap = 5;
    local totalTabWidth = (#Tabs * btnWidth) + ((#Tabs - 1) * btnGap);
    local startX = (WIN_WIDTH - totalTabWidth) / 2

    for i, t in ipairs(Tabs) do
        local btn = CreateFrame("Button", nil, f, "UIPanelButtonGrayTemplate")
        btn:SetSize(btnWidth, 24);
        btn:SetText(t.text);
        btn:GetFontString():SetTextColor(1, 0.82, 0)
        if i == 1 then
            btn:SetPoint("TOPLEFT", f, "TOPLEFT", startX, -110)
        else
            btn:SetPoint("LEFT", tabButtons[i - 1], "RIGHT", btnGap, 0)
        end
        btn:SetScript("OnClick", function()
            for _, b in ipairs(tabButtons) do
                b:Enable();
                b:GetFontString():SetTextColor(1, 0.82, 0)
            end
            btn:Disable();
            btn:GetFontString():SetTextColor(0.6, 0.6, 0.6);
            ShowTab(t.id)
        end)
        table.insert(tabButtons, btn)
    end

    local divider = f:CreateTexture(nil, "ARTWORK")
    divider:SetHeight(1);
    divider:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 5, -38);
    divider:SetPoint("TOPRIGHT", header, "BOTTOMRIGHT", -5, -38);
    divider:SetColorTexture(1, 1, 1, 0.2)

    local closeBtn = CreateButton(f, GetText("BUTTON_CLOSE"), nil, 25, function()
        f:Hide()
    end)
    closeBtn:SetPoint("BOTTOMRIGHT", -20, 15)

    local resetBtn = CreateButton(f, GetText("BUTTON_RESET"), nil, 25, function()
        local db = ns.Database or _G[AddOnName].Database;
        db:ResetProfile();
        M:RefreshOptions();
        print("|cff00ff00[Focused]|r " .. GetText("SETTINGS_RESET_MSG"))
    end)
    resetBtn:SetPoint("BOTTOMLEFT", 20, 15)

    local testBtnGlobal = CreateButton(f, GetText("BUTTON_TEST_MODE_OFF"), 130, 26, function(self)
        if _G.Focused_CycleTestMode then
            local state = _G.Focused_CycleTestMode();
            if state == 1 then
                self:SetText(GetText("BUTTON_TEST_MODE_FIXED"))
            elseif state == 2 then
                self:SetText(GetText("BUTTON_TEST_MODE_CYCLING"))
            else
                self:SetText(GetText("BUTTON_TEST_MODE_OFF"))
            end
        end
    end)
    testBtnGlobal:SetPoint("LEFT", resetBtn, "RIGHT", 10, 0)
    testBtnGlobal:SetScript("OnShow", function(self)
        local isTesting = _G.Focused_IsTestMode and _G.Focused_IsTestMode();
        if not isTesting then
            self:SetText(GetText("BUTTON_TEST_MODE_OFF"))
        end
        UpdateButtonWidth(self)
    end)

    tabButtons[1]:Click();
    optionsFrame = f;
    optionsFrame:Show()
end

function M:UpdateDependencies()
    if not optionsFrame or not FocusedSettings then
        return
    end
    local function Enable(key, enabled)
        if widgets[key] then
            if widgets[key].SetEnabled then
                widgets[key]:SetEnabled(enabled)
            end
            local name = widgets[key]:GetName()
            if name and _G[name .. "Button"] then
                local text = _G[name .. "Text"]
                if enabled then
                    UIDropDownMenu_EnableDropDown(widgets[key]);
                    if text then
                        text:SetFontObject("GameFontHighlightSmall")
                    end
                else
                    UIDropDownMenu_DisableDropDown(widgets[key]);
                    if text then
                        text:SetFontObject("GameFontDisableSmall")
                    end
                end
            end
            widgets[key]:SetAlpha(enabled and 1 or 0.5)
        end
    end

    local isModern = (FocusedSettings.UIStyle == "modern")
    local showSet = (FocusedSettings.ShowSetButton ~= false)
    local showSettings = (FocusedSettings.EnableSettingsButton ~= false)
    local is3DPortrait = (FocusedSettings.PortraitStyle == "3D")

    Enable("ShowClassIconOverlay", is3DPortrait)
    Enable("ModernLayoutFlipped", isModern)
    Enable("ClassicLayoutFlipped", not isModern)
    Enable("SwapClassicButtons", not isModern and showSet and showSettings)
    Enable("ClassColorHealthbar", FocusedSettings.HealthBarEnabled)
    Enable("EnableTargetMouseover", (FocusedSettings.FocusCastModifier ~= "NONE"))
    Enable("EnableSettingsButton", showSet)
    Enable("HideInCombat", not isModern and showSet)
    Enable("HideStaleFocusDuration", FocusedSettings.HideStaleFocus)
    Enable("HideClearedFocusDuration", FocusedSettings.HideClearedFocus)
    Enable("WarningFlashEnabled", FocusedSettings.WarningIconEnabled)
    Enable("HealthWarningThreshold", FocusedSettings.HealthWarningEnabled)
    Enable("ManaWarningThreshold", FocusedSettings.ManaWarningEnabled)
    Enable("BackgroundOpacity", isModern)
    Enable("BorderOpacity", isModern)
    Enable("ShowLeaderIcon", is3DPortrait or not is3DPortrait)

    Enable("EnableAutoMarkClear", FocusedSettings.AutoMarkEnabled)
    Enable("AutoMarkHelperIcon", FocusedSettings.AutoMarkEnabled)
end

local settingsMenuFrame = CreateFrame("Frame", "FocusedDBMenuFrame", UIParent, "UIDropDownMenuTemplate")

function M.SettingsDropDown_Initialize(self, level, menuList)
    if not level then
        level = 1
    end
    local info = UIDropDownMenu_CreateInfo()

    if level == 1 then
        info.text = GetText("DROPDOWN_CLEAR_FOCUS") .. " |cff888888[|r|cffffd100X|r|cff888888]|r"
        info.notCheckable = true;
        info.func = function()
            if InCombatLockdown() then
                print("|cffff0000[Focused]|r " .. (GetText("CANNOT_CLEAR_FOCUS_COMBAT")));
                return
            end
            if _G.Focused_ClearData then
                _G.Focused_ClearData()
            end
        end;
        UIDropDownMenu_AddButton(info, level)

        UIDropDownMenu_AddSeparator()

        local canMark = HasMarkerPermission()
        local lockIcon = "  |TInterface\\LFGFrame\\UI-LFG-ICON-LOCK:14:14:0:0|t |cff888888" .. GetText("LOCKED") .. "|r"

        info = UIDropDownMenu_CreateInfo()
        info.text = GetText("DROPDOWN_RAID_MARKERS") .. (canMark and "" or lockIcon)
        info.notCheckable = true;
        info.hasArrow = canMark;
        info.disabled = not canMark;
        info.menuList = "RAID_MARKERS"
        UIDropDownMenu_AddButton(info, level)

        info = UIDropDownMenu_CreateInfo()
        info.text = GetText("DROPDOWN_CLEAR_MARKERS") .. (canMark and "" or lockIcon)
        info.notCheckable = true;
        info.disabled = not canMark;
        info.func = function()
            if _G.Focused_SetFocusRaidMarker then
                _G.Focused_SetFocusRaidMarker(0)
            end
            local ft = focusUnit and (focusUnit .. "target")
            if ft and UnitExists(ft) then
                SetRaidTarget(ft, 0)
            end
        end;
        UIDropDownMenu_AddButton(info, level)

        info = UIDropDownMenu_CreateInfo()
        info.text = (GetText("DROPDOWN_AUTOMARK_PREFIX")) .. ": " ..
                        (FocusedSettings.AutoMarkEnabled and "|cff00ff00" .. GetText("ON") .. "|r" or "|cffff0000" ..
                            GetText("OFF") .. "|r")
        info.notCheckable = true;
        info.func = function()
            if _G.FocusedMark then
                _G.FocusedMark:Toggle(not FocusedSettings.AutoMarkEnabled)
            end
            if _G.DropDownList1 and _G.DropDownList1:IsShown() then
                UIDropDownMenu_Initialize(_G.DropDownList1, M.SettingsDropDown_Initialize)
            end
        end;
        UIDropDownMenu_AddButton(info, level)

        UIDropDownMenu_AddSeparator()
        info = UIDropDownMenu_CreateInfo();
        info.text = GetText("DROPDOWN_OPTIONS");
        info.notCheckable = true;
        info.func = function()
            M:CreateOptionsPanel()
        end;
        UIDropDownMenu_AddButton(info, level)
        UIDropDownMenu_AddSeparator()
        info = UIDropDownMenu_CreateInfo();
        info.text = GetText("DROPDOWN_HIDE");
        info.notCheckable = true;
        info.func = function()

            FocusedSettings.ManuallyHidden = true;
            FocusedSettings.ShowUI = false;
            if _G["FocusedUIFrame"] then
                _G["FocusedUIFrame"]:Hide()
            end
        end;
        UIDropDownMenu_AddButton(info, level)

    elseif level == 2 and menuList == "RAID_MARKERS" then
        local icons = {GetText("ICON_STAR"), GetText("ICON_CIRCLE"), GetText("ICON_DIAMOND"), GetText("ICON_TRIANGLE"),
                       GetText("ICON_MOON"), GetText("ICON_SQUARE"), GetText("ICON_CROSS"), GetText("ICON_SKULL")}
        for i, iconName in ipairs(icons) do
            info = UIDropDownMenu_CreateInfo();
            info.text = iconName;
            info.func = function()
                if _G.Focused_SetFocusRaidMarker then
                    _G.Focused_SetFocusRaidMarker(i)
                end
            end
            local currentIndex = (_G.focusUnit and UnitExists(_G.focusUnit)) and GetRaidTargetIndex(_G.focusUnit) or 0
            info.checked = (currentIndex == i);
            UIDropDownMenu_AddButton(info, level)
        end
    end
end

function M:ToggleSettingsMenu(anchor, x, y)
    if InCombatLockdown() then
        return
    end
    if _G.DropDownList1 and _G.DropDownList1:IsShown() then
        _G.DropDownList1:Hide();
        return
    end
    UIDropDownMenu_Initialize(settingsMenuFrame, M.SettingsDropDown_Initialize)
    ToggleDropDownMenu(1, nil, settingsMenuFrame, anchor or "cursor", x or 0, y or 0)
end

function M:CheckVersionAndShowNews()
    if not FocusedDB then
        return
    end
    local currentVer = GetAddOnMetadata("Focused", "Version")
    if FocusedDB.lastSeenVersion == nil then
        self:ShowNewsWindow(true);
        FocusedDB.lastSeenVersion = currentVer;
        return
    end
    if FocusedDB.lastSeenVersion ~= currentVer then
        self:ShowNewsWindow(false);
        FocusedDB.lastSeenVersion = currentVer
    end
end

local LDB = LibStub("LibDataBroker-1.1", true)
local LibDBIcon = LibStub("LibDBIcon-1.0", true)
local ldbObject = nil

function M:UpdateLDB()
    if not ldbObject then
        return
    end
    if focusGUID and focusName then
        local cS = FocusSeen and FocusSeen.classColor and
                       string.format("|cff%02x%02x%02x", FocusSeen.classColor.r * 255, FocusSeen.classColor.g * 255,
                FocusSeen.classColor.b * 255) or "|cffffffff";
        ldbObject.text = cS .. focusName .. "|r" .. (FocusSeen and FocusSeen.stale and "|cffffaaaa*|r" or "")
    else
        ldbObject.text = "|cffaaaaaa" .. (GetText("NONE")) .. "|r"
    end
end

if LDB then
    ldbObject = LDB:NewDataObject("Focused", {
        type = "data source",
        text = "None",
        icon = "Interface\\AddOns\\Focused\\resources\\FCLOGO.blp",
        OnClick = function(self, button)
            if button == "LeftButton" then
                M:ToggleSettingsMenu(self, 0, 0)
            elseif button == "RightButton" then
                M:CreateOptionsPanel()
            end
        end,
        OnTooltipShow = function(tooltip)
            if not tooltip or not tooltip.AddLine then
                return
            end
            tooltip:AddLine(GetText("ADDON_TITLE"))
            tooltip:AddLine(" ")
            if focusGUID and focusName then
                local cS = "|cffffffff"
                if FocusSeen and FocusSeen.classColor then
                    cS = string.format("|cff%02x%02x%02x", FocusSeen.classColor.r * 255, FocusSeen.classColor.g * 255,
                        FocusSeen.classColor.b * 255)
                end
                tooltip:AddLine((GetText("TOOLTIP_LDB_CURRENT_FOCUS")) .. ": " .. cS .. focusName .. "|r")
                if FocusSeen and FocusSeen.lastTargetName then
                    local tColor = "|cffffffff"
                    local ftUnit = focusUnit and (focusUnit .. "target")
                    if ftUnit and UnitExists(ftUnit) and _G.Focused_GetUnitColor then
                        tColor = _G.Focused_GetUnitColor(ftUnit)
                    end
                    tooltip:AddLine(
                        (GetText("TOOLTIP_LDB_FOCUS_TARGET")) .. ": " .. tColor .. FocusSeen.lastTargetName .. "|r")
                end
                if FocusSeen and FocusSeen.stale then
                    tooltip:AddLine("|cffffaaaa(" .. (GetText("STALE")) .. ")|r")
                end
            else
                tooltip:AddLine(GetText("TOOLTIP_LDB_NO_FOCUS"))
            end
            tooltip:AddLine(" ")
            tooltip:AddLine("|cffeda55f" .. (GetText("L_CLICK")) .. ":|r " .. (GetText("TOOLTIP_SETTINGS")))
            tooltip:AddLine("|cffeda55f" .. (GetText("R_CLICK")) .. ":|r " .. (GetText("DROPDOWN_OPTIONS")))
        end
    })
end

local ldbUpdateFrame = CreateFrame("Frame")
ldbUpdateFrame:RegisterEvent("PLAYER_ENTERING_WORLD")
ldbUpdateFrame:SetScript("OnEvent", function(self)
    M:InitializeDefaults()
    M:LoadOptions()
    if LibDBIcon and ldbObject then
        if not FocusedDB.Minimap then
            FocusedDB.Minimap = {
                hide = false
            }
        end
        LibDBIcon:Register("Focused", ldbObject, FocusedDB.Minimap)
    end
    if M.UpdateLDB then
        C_Timer.After(1, function()
            M:UpdateLDB()
        end)
    end
    self:UnregisterAllEvents()
end)

local NewsFrame = nil
local lastElement = nil

local function FormatLine(text)
    if not text then
        return ""
    end
    return text:gsub("%*%*(.-)%*%*", "|cffffd100%1|r")
end

local function ResetNewsLayout(contentFrame)
    contentFrame:SetHeight(1) -- Reset height
    for _, child in ipairs({contentFrame:GetRegions()}) do
        if child:IsObjectType("FontString") then
            child:Hide()
        end
    end
    lastElement = nil
end

local function AddElement(contentFrame, fontObject, text, topPadding, colorR, colorG, colorB)
    local fs = contentFrame:CreateFontString(nil, "ARTWORK", fontObject)
    fs:SetWidth(contentFrame:GetWidth() - 10) -- Padding
    fs:SetJustifyH("LEFT")
    fs:SetWordWrap(true)
    fs:SetText(text)

    if colorR then
        fs:SetTextColor(colorR, colorG, colorB)
    end

    fs:Show()

    fs:ClearAllPoints()
    if not lastElement then
        fs:SetPoint("TOPLEFT", contentFrame, "TOPLEFT", 5, -10)
    else
        fs:SetPoint("TOPLEFT", lastElement, "BOTTOMLEFT", 0, -topPadding)
    end

    lastElement = fs

    local height = fs:GetStringHeight()
    contentFrame:SetHeight(contentFrame:GetHeight() + height + topPadding)

    return fs
end

local function AddHeader(contentFrame, text)
    AddElement(contentFrame, "GameFontNormalHuge", text, 20, 1, 0.82, 0)
end

local function AddSubHeader(contentFrame, text)
    AddElement(contentFrame, "GameFontNormalLarge", text, 15, 1, 0.82, 0)
end

local function AddParagraph(contentFrame, text)
    AddElement(contentFrame, "GameFontHighlight", FormatLine(text), 6, 1, 1, 1)
end

local function RenderChangelog(content, rawText)
    ResetNewsLayout(content)
    if not rawText then
        rawText = "No changelog found."
    end

    rawText = rawText:gsub("\r\n", "\n")

    for line in rawText:gmatch("[^\n]+") do
        local clean = line:match("^%s*(.-)%s*$")
        if clean ~= "" then
            if clean:sub(1, 2) == "# " then
                AddHeader(content, clean:sub(3))
            elseif clean:sub(1, 3) == "## " then
                AddSubHeader(content, clean:sub(4))
            elseif clean:sub(1, 4) == "### " then

                AddElement(content, "GameFontNormalLarge", clean:sub(5), 15, 0.2, 0.8, 1)
            elseif clean:sub(1, 2) == "* " then
                AddParagraph(content, "• " .. clean:sub(3))
            else
                AddParagraph(content, clean)
            end
        end
    end
end

function M:ShowNewsWindow(isWelcome)
    if not NewsFrame then
        NewsFrame = CreateFrame("Frame", "FocusedNewsFrame", UIParent, "BackdropTemplate")
        NewsFrame:SetSize(550, 600)
        NewsFrame:SetPoint("CENTER")
        NewsFrame:SetFrameStrata("DIALOG")
        NewsFrame:SetMovable(true)
        NewsFrame:EnableMouse(true)
        NewsFrame:RegisterForDrag("LeftButton")
        NewsFrame:SetScript("OnDragStart", NewsFrame.StartMoving)
        NewsFrame:SetScript("OnDragStop", NewsFrame.StopMovingOrSizing)

        NewsFrame:SetBackdrop({
            bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
            edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
            tile = true,
            tileSize = 32,
            edgeSize = 32,
            insets = {
                left = 11,
                right = 12,
                top = 12,
                bottom = 11
            }
        })
        NewsFrame:SetBackdropColor(0, 0, 0, 0.95)

        NewsFrame.title = NewsFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
        NewsFrame.title:SetPoint("TOP", 0, -20)

        local scrollFrame = CreateFrame("ScrollFrame", nil, NewsFrame, "UIPanelScrollFrameTemplate")
        scrollFrame:SetPoint("TOPLEFT", 25, -60)
        scrollFrame:SetPoint("BOTTOMRIGHT", -45, 50)

        local content = CreateFrame("Frame", nil, scrollFrame)
        content:SetWidth(480)
        content:SetHeight(10)

        scrollFrame:SetScrollChild(content)
        NewsFrame.content = content
        NewsFrame.scrollFrame = scrollFrame

        scrollFrame:EnableMouseWheel(true)
        scrollFrame:SetScript("OnMouseWheel", function(self, delta)
            local current = self:GetVerticalScroll()
            local new = current - (delta * 20)
            if new < 0 then
                new = 0
            end
            if new > self:GetVerticalScrollRange() then
                new = self:GetVerticalScrollRange()
            end
            self:SetVerticalScroll(new)
        end)

        local closeBtn = CreateFrame("Button", nil, NewsFrame, "UIPanelButtonGrayTemplate")
        closeBtn:SetSize(120, 25)
        closeBtn:SetPoint("BOTTOM", 0, 15)
        closeBtn:SetText("Close")
        closeBtn:SetNormalFontObject("GameFontNormal")
        closeBtn:SetHighlightFontObject("GameFontHighlight")
        closeBtn:GetFontString():SetTextColor(1, 0.82, 0)
        closeBtn:SetScript("OnClick", function()
            NewsFrame:Hide()
            if FocusedDB then
                FocusedDB.lastSeenVersion = GetAddOnMetadata("Focused", "Version")
            end
        end)
    end

    local titleText = isWelcome and "Welcome to Focused!" or "Focused Update Notes"
    NewsFrame.title:SetText(titleText)

    local rawLog = _G.Focused_LatestChangelog or "# Changelog Missing"
    RenderChangelog(NewsFrame.content, rawLog)

    NewsFrame.scrollFrame:UpdateScrollChildRect()
    NewsFrame.scrollFrame:SetVerticalScroll(0)
    NewsFrame:Show()
end

M:InitializeDefaults()
