local AddOnName, ns = ...
local COMM_PREFIX = "FOCUSED_VER"

local BROADCAST_COOLDOWN = 10
local CHECK_DELAY = 5

local lastBroadcastTime = 0
local hasWarned = false

local myVersionStr = GetAddOnMetadata(AddOnName, "Version") or "1.0.0"

C_ChatInfo.RegisterAddonMessagePrefix(COMM_PREFIX)

local function ParseVersion(v)
    if not v then
        return 0
    end
    local clean = v:match("^(%d+%.%d+%.%d+)") or v
    local major, minor, patch = strsplit(".", clean)

    major = tonumber(major) or 0
    minor = tonumber(minor) or 0
    patch = tonumber(patch) or 0

    return (major * 10000) + (minor * 100) + patch
end

local myVersionInt = ParseVersion(myVersionStr)

local function BroadcastVersion(isLogin)

    if not FocusedSettings or FocusedSettings.enabled == false then
        return
    end

    local now = GetTime()
    if not isLogin and (now - lastBroadcastTime < BROADCAST_COOLDOWN) then
        return
    end
    lastBroadcastTime = now

    if IsInGroup() then
        local channel = "PARTY"
        if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
            channel = "INSTANCE_CHAT"
        elseif IsInRaid() then
            channel = "RAID"
        end
        C_ChatInfo.SendAddonMessage(COMM_PREFIX, tostring(myVersionInt), channel)
    end

    if isLogin and IsInGuild() then
        C_ChatInfo.SendAddonMessage(COMM_PREFIX, tostring(myVersionInt), "GUILD")
    end
end

local function OnMessageReceived(text, sender)
    if not FocusedSettings or FocusedSettings.enabled == false then
        return
    end
    local myName = UnitName("player")
    if sender:find("-") then
        sender = strsplit("-", sender)
    end
    if sender == myName then
        return
    end
    if (tonumber(text) or 0) > myVersionInt then
        if not hasWarned then
            if not FocusedSettings.SuppressVersionWarnings then

                print("|cffff0000[Focused]|r " .. GetLocalizedText("MSG_NEW_VERSION") .. " (v" .. myVersionStr ..
                          " -> New detected)")
                print("|cffeda55f[Focused]|r " .. GetLocalizedText("MSG_UPDATE_INSTRUCTIONS"))
            end
            hasWarned = true
        end
    end
end

local f = CreateFrame("Frame")
f:RegisterEvent("PLAYER_ENTERING_WORLD")
f:RegisterEvent("GROUP_ROSTER_UPDATE")
f:RegisterEvent("CHAT_MSG_ADDON")

f:SetScript("OnEvent", function(self, event, prefix, text, channel, sender)
    if event == "CHAT_MSG_ADDON" then
        if prefix == COMM_PREFIX then
            OnMessageReceived(text, sender)
        end
    elseif event == "PLAYER_ENTERING_WORLD" then

        C_Timer.After(CHECK_DELAY, function()
            BroadcastVersion(true)
        end)
    elseif event == "GROUP_ROSTER_UPDATE" then
        BroadcastVersion(false)
    end
end)
