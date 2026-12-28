local _, F = ...
-- Called after HunterToolsForever saved variables load and before any defaults,
-- account-profile migration or ruleset binding. Existing new-name data wins.
function F.ApplyLegacyFolderMigration()
    local bridge = HunterToolsLegacySettingsBridge
    if type(bridge) ~= 'table' or not bridge.captured then return end
    local function migrate(current, old)
        if current == nil then
            if type(old) == 'table' and old.legacyFolderMigrationV1 == nil then
                old.legacyFolderMigrationV1 = { imported = true }
            end
            return old
        end
        if type(current) == 'table' and current.legacyFolderMigrationV1 == nil then
            -- Preserve a conflicting legacy snapshot without merging stale
            -- records back into deleted profiles or crossing ruleset boundaries.
            current.legacyFolderMigrationV1 = { retainedExisting = true, previous = old }
        end
        return current
    end
    HunterToolsAccountDB = migrate(HunterToolsAccountDB, bridge.account)
    HunterToolsDB = migrate(HunterToolsDB, bridge.character)
    HunterToolsLegacySettingsBridge = nil
end
