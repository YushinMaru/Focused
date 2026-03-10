local FOCUS_PREFIX = "Focused"
local DEBUG = false

C_ChatInfo.RegisterAddonMessagePrefix(FOCUS_PREFIX)

local focusCommFrame = CreateFrame("Frame")
focusCommFrame:RegisterEvent("CHAT_MSG_ADDON")
focusCommFrame:RegisterEvent("CHAT_MSG_SAY")

local function dbg(msg)
    if DEBUG then
        DEFAULT_CHAT_FRAME:AddMessage("|cff00ff00[Focused-Share]|r " .. tostring(msg))
    end
end

local FULL_PLAYER_NAME = nil

local function InitSelfName()
    local name, realm = UnitFullName("player")
    if realm and realm ~= "" then
        FULL_PLAYER_NAME = name .. "-" .. realm
    else
        FULL_PLAYER_NAME = name
    end
    dbg("Self name set to: " .. tostring(FULL_PLAYER_NAME))
end

local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("PLAYER_LOGIN")
initFrame:SetScript("OnEvent", function()
    InitSelfName()
    initFrame:UnregisterEvent("PLAYER_LOGIN")
end)

local function GetPlayerZone()
    return GetRealZoneText() or "?"
end

local lastBroadcastGUID, lastBroadcastTime = nil, 0
local BROADCAST_INTERVAL = 1.0

function Focused_BroadcastFocus(force)
    if not focusGUID or not focusName or focusName == "" then
        return
    end
    local now = GetTime()

    if not force and (now - lastBroadcastTime) < BROADCAST_INTERVAL then
        return
    end

    lastBroadcastGUID = focusGUID
    lastBroadcastTime = now

    local payload = focusGUID .. "|" .. focusName .. "|" .. GetPlayerZone()
    local channel
    if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
        channel = "INSTANCE_CHAT"
    elseif IsInRaid() then
        channel = "RAID"
    elseif IsInGroup() then
        channel = "PARTY"
    else
        channel = "SAY"
    end

    dbg("Broadcasting (" .. (channel or "?") .. "): " .. payload)
    C_ChatInfo.SendAddonMessage(FOCUS_PREFIX, payload, channel)
end

local lastReceivedGUID, lastReceivedTime = nil, 0
local RECEIVE_SUPPRESS = 3

focusCommFrame:SetScript("OnEvent", function(_, event, prefix, msg, _, sender)
    if event == "CHAT_MSG_ADDON" and prefix == FOCUS_PREFIX then
        if not FULL_PLAYER_NAME then
            InitSelfName()
        end
        if FULL_PLAYER_NAME and sender == FULL_PLAYER_NAME then
            dbg("Skipped our own broadcast: " .. tostring(sender))
            return
        end

        local guid, name, zone = strsplit("|", msg)
        if not guid or guid == "" then
            return
        end

        local myZone = GetPlayerZone()
        if zone and zone ~= "" and zone ~= myZone then
            dbg("Ignored focus from " .. (sender or "?") .. " (zone mismatch: " .. tostring(zone) .. " vs " ..
                    tostring(myZone) .. ")")
            return
        end

        local now = GetTime()
        if lastReceivedGUID == guid and (now - lastReceivedTime) < RECEIVE_SUPPRESS then
            dbg("Ignored duplicate focus from " .. (sender or "?"))
            return
        end

        lastReceivedGUID = guid
        lastReceivedTime = now

        dbg("Received focus from " .. tostring(sender) .. ": " .. tostring(name) .. " (" .. tostring(guid) ..
                ") in zone " .. tostring(zone))

        local adoptionEnabled = FocusedSettings and FocusedSettings.EnableFocusAdoption
        if adoptionEnabled then

            local shouldAdopt = (not focusGUID or not UnitExists(focusUnit)) and
                                    not (FocusedSettings and FocusedSettings.ManuallyCleared) and
                                    not (FocusedSettings and FocusedSettings.ManuallyHidden)

            if shouldAdopt then
                focusGUID = guid
                focusName = name or "Unknown"

                local function FindUnitByGUID(g)
                    if UnitGUID("target") == g then
                        return "target"
                    end
                    if UnitGUID("mouseover") == g then
                        return "mouseover"
                    end
                    for i = 1, 4 do
                        if UnitGUID("party" .. i) == g then
                            return "party" .. i
                        end
                        if UnitGUID("party" .. i .. "target") == g then
                            return "party" .. i .. "target"
                        end
                    end
                    if IsInRaid() then
                        for i = 1, 40 do
                            if UnitGUID("raid" .. i) == g then
                                return "raid" .. i
                            end
                            if UnitGUID("raid" .. i .. "target") == g then
                                return "raid" .. i .. "target"
                            end
                        end
                    end
                    return nil
                end

                focusUnit = FindUnitByGUID(guid)

                dbg("Adopting focus from " .. (sender or "?") .. ": " .. (name or "Unknown"))

                if type(Focused_CoreUpdate) == "function" then
                    Focused_CoreUpdate()
                end
            else
                dbg("Skipping adoption (manual clear/hide or already have focus)")
            end
        else
            dbg("Focus adoption disabled in options; ignoring broadcast.")
        end
    end
end)
