-- This is deliberately the ONLY script in the legacy HunterTools TOC.
-- Capture the old file's globals after its saved variables have loaded, then
-- clear them before the new addon's independent saved files are read.
local name = ...
local frame = CreateFrame('Frame')
frame:RegisterEvent('ADDON_LOADED')
frame:RegisterEvent('PLAYER_LOGOUT')
frame:SetScript('OnEvent', function(self, event, loaded)
    if event=='PLAYER_LOGOUT' then
        local b=HunterToolsLegacySettingsBridge
        if b and b.captured then HunterToolsAccountDB=b.account;HunterToolsDB=b.character end
        return
    end
    if loaded ~= name then return end
    HunterToolsLegacySettingsBridge = {
        account = HunterToolsAccountDB,
        character = HunterToolsDB,
        captured = true,
    }
    HunterToolsAccountDB = nil
    HunterToolsDB = nil
    self:UnregisterEvent('ADDON_LOADED')

end)
