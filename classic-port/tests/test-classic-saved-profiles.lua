local F={}
local current='Player-7-00AB'
UnitGUID=function() return current end;UnitName=function() return 'Alt' end;GetRealmName=function() return 'Realm' end
local combat=false;InCombatLockdown=function() return combat end
HunterToolsClassicDB={foodOrder='high',legacy={keep=7},range={x=23,autoSize=false,fixedWidth=500,fixedHeight=250},petFoodLists={bear={whitelist={[1]=true}}}}
HunterToolsDB={sentinel='other edition'}
assert(loadfile('source/HunterToolsClassic/AccountProfiles.lua'))('HunterToolsClassic',F)
local profile=F.LoadAccountProfile();F.db=profile
assert(profile~=HunterToolsClassicDB and profile.range.fixedWidth==500)
profile.legacy.keep=8;assert(HunterToolsClassicDB.legacy.keep==7)
current='Player-7-00AC';HunterToolsClassicDB={foodOrder='low',other={keep=true}}
local active=F.LoadAccountProfile();F.db=active
assert(active.foodOrder=='low')
local printed={};F.Print=function(v) printed[#printed+1]=v end
local request,owner
F.OpenMenuChoice=function(o) owner=o end
F.ConfirmMenuAction=function(title,message,action) request={title=title,message=message,action=action} end
UIParent={}
assert(loadfile('source/HunterToolsClassic/ClassicSavedCharacters.lua'))('test',F)
local list=F.SavedCharactersList();assert(#list==1 and list[1].guid=='Player-7-00AB')
F.OpenSavedCharacters();owner.menuChoice.set(list[1].guid)
assert(request.title=='Delete saved alt' and request.message:find('Alt (Realm)',1,true))
assert(HunterToolsClassicAccountDB.profiles['Player-7-00AB'],'opening or abandoning confirmation does not delete')
local original=HunterToolsClassicAccountDB.profiles['Player-7-00AB']
HunterToolsClassicAccountDB.profiles['Player-7-00AB']={guid='Player-7-00AB',settings={newer=true}}
request.action();assert(HunterToolsClassicAccountDB.profiles['Player-7-00AB'].settings.newer,'stale confirmation retains replacement')
HunterToolsClassicAccountDB.profiles['Player-7-00AB']=original
F.OpenSavedCharacters();owner.menuChoice.set('Player-7-00AB');request.action()
assert(not HunterToolsClassicAccountDB.profiles['Player-7-00AB'] and F.LoadAccountProfile()==active and active.other.keep)
assert(HunterToolsDB.sentinel=='other edition' and HunterToolsClassicDB.other.keep)
current='Player-7-00AB';HunterToolsClassicDB={foodOrder='high',legacy={keep=7}}
assert(F.LoadAccountProfile().foodOrder==nil,'deletion tombstone prevents legacy resurrection')
combat=true;owner=nil;F.OpenSavedCharacters();assert(not owner)
print('PASS: copied legacy/profile migration, exact GUID deletion, active/stale protection, abandoned confirmation, no resurrection and other-edition preservation')
