local _, addon = ...
local isForever = true -- Saved-variable globals deliberately retain their legacy names.

local function plain(value)
    if not issecretvalue or not issecretvalue(value) then return value end
end

local function identity()
    local guid = plain(UnitGUID("player"))
    if type(guid) ~= "string" or not guid:match("^Player%-%d+%-%x+$") then return end
    if isForever then
        local key = addon.CharacterContextIdentity and addon.CharacterContextIdentity()
        if not key then return end
        return guid, key
    end
    return guid, guid
end

local function copy(value)
    if type(value) ~= "table" then return value end
    local result = {}
    for key, field in pairs(value) do result[key] = copy(field) end
    return result
end

local temporaryProfile = {}

function addon.LoadAccountProfile()
    local guid, key = identity()
    local legacy = HunterToolsDB
    if not key then return type(legacy) == "table" and legacy or temporaryProfile end

    if HunterToolsAccountDB == nil then HunterToolsAccountDB = {} end
    local account = HunterToolsAccountDB
    if type(account) ~= "table" then return temporaryProfile end
    account.profiles = account.profiles or {}
    account.migrated = account.migrated or {}
    if type(account.profiles) ~= "table" or type(account.migrated) ~= "table" then return temporaryProfile end

    local entry = account.profiles[key]
    if not entry then
        local settings = {}
        if not account.migrated[key] and type(legacy) == "table" then
            settings = copy(legacy)
            if isForever then
                local byRule = settings.characterRulesetsV1
                settings.characterRulesetsV1 = type(byRule) == "table" and { [key] = byRule[key] } or {}
            end
        end
        entry = { guid = guid, settings = settings }
        account.profiles[key] = entry
        account.migrated[key] = true
    end
    entry.name = plain(UnitName("player")) or entry.name
    entry.realm = plain(GetRealmName()) or entry.realm
    return entry.settings
end

function addon.FindOfflineAccountProfile(guid)
    local active, key = identity()
    if not key or guid == active or type(guid) ~= "string" or not guid:match("^Player%-%d+%-%x+$") then return end
    if isForever then key = key:match("^rules:%d+:") .. guid else key = guid end
    local account = HunterToolsAccountDB
    local entry = account and account.profiles and account.profiles[key]
    if type(entry) == "table" and entry.guid == guid then return entry, key end
end

function addon.DeleteOfflineAccountProfile(guid, expected)
    local entry, key = addon.FindOfflineAccountProfile(guid)
    if not entry or entry ~= expected then return false end
    HunterToolsAccountDB.profiles[key] = nil
    return true
end

HunterToolsAltProfiles = {
    Find = addon.FindOfflineAccountProfile,
    Delete = addon.DeleteOfflineAccountProfile,
}
