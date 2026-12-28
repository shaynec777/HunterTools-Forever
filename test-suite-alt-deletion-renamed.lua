local current, target, sibling = "Player-123-0001", "Player-123-0002", "Player-123-0003"
function UnitGUID() return current end
function IsLoggedIn() return true end
function InCombatLockdown() return false end
DELETE, CANCEL = "Delete", "Cancel"
StaticPopupDialogs, SlashCmdList = {}, {}
local selected
function StaticPopup_Show(_, _, _, request) selected = request end
local addonList = {
    AltTools="ALTTOOLS",BagTools="BAGTOOLS",CommunicationToolsForever="FOREVERCOMMUNICATIONS",
    CraftingTools="CRAFTINGTOOLS",HunterToolsForever="HUNTERTOOLSFOREVER",MailToolsForever="MAILTOOLSFOREVER",MiniMapTools="MINIMAPTOOLS",
}
local mainCalls = 0
for _, command in pairs(addonList) do SlashCmdList[command] = function() mainCalls = mainCalls + 1 end end
local buttons = {}
MenuUtil = { CreateContextMenu=function(_,callback)
    buttons = {}
    callback(nil,{CreateTitle=function() end,CreateButton=function(_,label,action) buttons[label]=action end})
end }
local scope="pve:Alliance"
WoWToolsSnapshots={Scope=function() return scope end}
WoWToolsSnapshotsDB={[scope]={[target]={name="Barret"},[sibling]={name="Barrett"}},other={[target]={}}}
AltToolsDB={foreverScopes={[scope]={compare=target}},unrelated=true}
local hunter={guid=target,name="Barret"}
HunterToolsAccountDB={profiles={target=hunter}}
local hunterAPI={
    FindOfflineAccountProfile=function(key) if key==target then return HunterToolsAccountDB.profiles.target end end,
    DeleteOfflineAccountProfile=function(key,expected)
        assert(key==target and expected==hunter);HunterToolsAccountDB.profiles.target=nil;return true
    end,
}
local crafting={foreverScope=scope,savedData={characters={[target]={firstName="Barret"},[sibling]={firstName="Barrett"}}}}
crafting.DeleteSuiteAlt=function(key,saved)
    assert(crafting.savedData.characters[key]==saved);crafting.savedData.characters[key]=nil;return true
end
local comm={buffMessagesRoot={buffMessagesByCharacterV1={test={}}}}
function comm:ListThanksCharacters() return self.buffMessagesRoot.buffMessagesByCharacterV1.test and {{guid=target,key="test",name="Barret"}} or {} end
function comm:RequestThanksCharacterDelete(key) return key=="test" end
function comm:ConfirmThanksCharacterDelete(key) self.buffMessagesRoot.buffMessagesByCharacterV1[key]=nil;return true end
local mail={db={alts={Barret={toolsCharacterGUID=target},Barrett={},Legacy={}}},player="Online"}
function mail:DeleteAlt(name) self.db.alts[name]=nil;return name end
MiniMapToolsDB={characters={Barret={toolsCharacterGUID=target,toolsScope=scope},Barrett={},Legacy={}},shared={keep=true}}
local adapters={HunterToolsForever=hunterAPI,CraftingTools=crafting,CommunicationToolsForever=comm,MailToolsForever=mail}
for name in pairs(addonList) do assert(loadfile("HunterTools/SuiteAltDeletion.lua"))(name,adapters[name] or {}) end
for _, command in pairs(addonList) do
    SlashCmdList[command]("")
    SlashCmdList[command](" deletealt ")
    assert(next(buttons)~=nil)
end
assert(mainCalls==7)
for label, button in pairs(buttons) do if label:find(target,1,true) then button() end end
assert(selected.key==target)
assert(selected.plan.HunterToolsForever and selected.plan.CraftingTools and selected.plan.AltTools and selected.plan.BagTools)
assert(selected.plan.CommunicationToolsForever and selected.plan.MailToolsForever and selected.plan.MiniMapTools)
local original=crafting.savedData.characters[target]
crafting.savedData.characters[target]={}
StaticPopupDialogs.TOOLS_DELETE_OFFLINE_ALT.OnAccept(nil,selected)
assert(WoWToolsSnapshotsDB[scope][target] and mail.db.alts.Barret)
crafting.savedData.characters[target]=original
StaticPopupDialogs.TOOLS_DELETE_OFFLINE_ALT.OnAccept(nil,selected)
assert(not WoWToolsSnapshotsDB[scope][target] and WoWToolsSnapshotsDB[scope][sibling] and WoWToolsSnapshotsDB.other[target])
assert(not crafting.savedData.characters[target] and crafting.savedData.characters[sibling])
assert(not comm.buffMessagesRoot.buffMessagesByCharacterV1.test and not HunterToolsAccountDB.profiles.target)
assert(not mail.db.alts.Barret and mail.db.alts.Barrett and mail.db.alts.Legacy)
assert(not MiniMapToolsDB.characters.Barret and MiniMapToolsDB.characters.Barrett and MiniMapToolsDB.shared.keep)
print("Seven entry points, seven providers, stale confirmation, exact GUID, scoped deletion and legacy preservation passed")
