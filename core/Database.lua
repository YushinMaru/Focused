local AddOnName, ns = ...
local M = {}
ns.Database = M

local SV_NAME = "FocusedDB"
local DEFAULT_PROFILE_NAME = "Default"

local DEFAULTS = {

    enabled = true,
    ShowUI = true,
    LockFrame = false,
    ClickThrough = false,
    FrameScale = 1.0,
    UIStyle = "classic",
    debug = false,

    HealthWarningEnabled = true,
    HealthWarningThreshold = 0.25,
    ManaWarningEnabled = true,
    ManaWarningThreshold = 0.20,
    ThreatWarningEnabled = false,
    WarningIconEnabled = true,
    WarningFlashEnabled = true,
    BorderFlashEnabled = true,
    FlashSpeed = 1.0,
    TextAlertsEnabled = false,

    EnableFocusMouseover = true,
    EnableTargetMouseover = false,
    TargetingClickModifier = "NONE",
    SettingsClickModifier = "NONE",
    FocusCastModifier = "NONE",
    EnableFocusAdoption = true,
    EnableBarTargeting = true,
    EnableToFTargeting = true,
    ShowSetButton = true,
    EnableSettingsButton = true,
    HideInCombat = false,
    InterruptPVP = true,
    InterruptPVE = true,

    HideStaleFocus = true,
    HideStaleFocusDuration = 30,
    HideClearedFocus = true,
    HideClearedFocusDuration = 120,
    ManuallyHidden = false,
    ManuallyCleared = false,

    PortraitStyle = "3D",
    ShowClassIconOverlay = false,
    ShowPVPIcon = true,
    ShowLeaderIcon = true,
    HealthBarEnabled = true,
    ResourceBarEnabled = true,
    ClassColorHealthbar = true,
    ShowNumericValues = true,
    ShowPercentageValues = true,
    ShowCastBar = true,
    ShowRaidMarkers = true,
    BorderOpacity = 0.8,
    BackgroundOpacity = 0.8,
    ModernLayoutFlipped = false,
    ClassicLayoutFlipped = false,
    SwapClassicButtons = false,

    NameplateMode = "off",
    AutoMarkEnabled = false,
    AutoMarkHelperIcon = 7,
    AutoMarkTriggerIcon = 8,
    FocusTargetHelperMode = "dispel",
    EnableAutoTargetMark = false,
    EnableAutoMarkClear = false,

    SuppressLoginMessage = false,
    SuppressVersionWarnings = false,
    lastSeenVersion = nil,

    Minimap = {
        hide = false
    }
}

local function EnsureDatabaseStructure()
    if not _G[SV_NAME] then
        _G[SV_NAME] = {}
    end
    local db = _G[SV_NAME]

    if not db.profiles then
        db.profiles = {}
    end
    if not db.charToProfile then
        db.charToProfile = {}
    end
    if not db.global then
        db.global = {}
    end

    if not db.profiles[DEFAULT_PROFILE_NAME] then
        db.profiles[DEFAULT_PROFILE_NAME] = CopyTable(DEFAULTS)
    end

    return db
end

function M:Init()
    local db = EnsureDatabaseStructure()

    if db.ShowUI ~= nil or db.UIStyle ~= nil or db.enabled ~= nil then
        local msg = GetLocalizedText and GetLocalizedText("MIGRATION_MSG") or "Migrating settings to Profile system..."
        print("|cffffcc00[Focused]|r " .. msg)

        local oldData = {}
        local keysToMove = {}

        for k, v in pairs(db) do
            if k ~= "profiles" and k ~= "charToProfile" and k ~= "global" and k ~= "Minimap" then
                oldData[k] = v
                table.insert(keysToMove, k)
            end
        end

        for k, v in pairs(oldData) do
            db.profiles[DEFAULT_PROFILE_NAME][k] = v
        end

        for _, k in ipairs(keysToMove) do
            db[k] = nil
        end
    end

    local charKey = UnitName("player") .. " - " .. GetRealmName()
    local profileName = db.charToProfile[charKey] or DEFAULT_PROFILE_NAME

    if not db.profiles[profileName] then
        profileName = DEFAULT_PROFILE_NAME
    end

    db.charToProfile[charKey] = profileName
    self.activeProfileName = profileName
    self.profile = db.profiles[profileName]

    for k, v in pairs(DEFAULTS) do
        if self.profile[k] == nil then
            self.profile[k] = v
        end
    end

    ns.Settings = self.profile
    _G.FocusedSettings = self.profile
end

function M:GetProfileList()
    local db = EnsureDatabaseStructure()
    local list = {}
    for name, _ in pairs(db.profiles) do
        table.insert(list, name)
    end
    table.sort(list)
    return list
end

function M:GetCurrentProfileName()
    return self.activeProfileName or DEFAULT_PROFILE_NAME
end

function M:CreateProfile(name)
    local db = EnsureDatabaseStructure()
    if db.profiles[name] then

        print("|cffff0000[Focused]|r " .. string.format(GetLocalizedText("MSG_PROFILE_EXISTS"), name))
        return
    end
    db.profiles[name] = CopyTable(self.profile)
    self:SetProfile(name)

    print("|cff00ff00[Focused]|r " .. string.format(GetLocalizedText("MSG_PROFILE_CREATED"), name))
end

function M:DeleteProfile(name)
    local db = EnsureDatabaseStructure()
    if name == DEFAULT_PROFILE_NAME or name == self.activeProfileName then
        return
    end
    if db.profiles[name] then
        db.profiles[name] = nil

        print("|cff00ff00[Focused]|r " .. GetLocalizedText("FOCUS_CLEARED_MSG"))
    end
end

function M:SetProfile(name)
    local db = EnsureDatabaseStructure()

    if not db.profiles[name] then
        db.profiles[name] = CopyTable(DEFAULTS)
    end

    local charKey = UnitName("player") .. " - " .. GetRealmName()
    db.charToProfile[charKey] = name

    self.activeProfileName = name
    self.profile = db.profiles[name]

    _G.FocusedSettings = self.profile
    ns.Settings = self.profile

    if _G.FocusedOptions and _G.FocusedOptions.RefreshOptions then
        _G.FocusedOptions:RefreshOptions()
    end

    if _G.Focused_CoreUpdate then
        _G.Focused_CoreUpdate(true)
    end

    if _G.FocusedAuras and _G.FocusedAuras.UpdateAuras and UnitExists("focus") then
        _G.FocusedAuras.UpdateAuras("focus")
    end
end

function M:ResetProfile()
    local db = EnsureDatabaseStructure()
    db.profiles[self.activeProfileName] = CopyTable(DEFAULTS)
    self.profile = db.profiles[self.activeProfileName]
    _G.FocusedSettings = self.profile
    ns.Settings = self.profile
    if _G.FocusedOptions and _G.FocusedOptions.RefreshOptions then
        _G.FocusedOptions:RefreshOptions()
    end
    if _G.Focused_CoreUpdate then
        _G.Focused_CoreUpdate(true)
    end

    print("|cff00ff00[Focused]|r " .. GetLocalizedText("SETTINGS_RESET_MSG"))
end
