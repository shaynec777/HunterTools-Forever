local F={}
local frames={}
CreateFrame=function(kind)
 assert(kind=='Frame','compatibility loader must create only its event listener')
 local f={events={}};frames[#frames+1]=f
 function f:RegisterEvent(e) assert(e=='ADDON_LOADED' or e=='PLAYER_LOGOUT');self.events[e]=true end
 function f:UnregisterEvent(e) self.events[e]=nil end
 function f:SetScript(k,fn) assert(k=='OnEvent');self.handler=fn end
 return f
end
local function copy(v)
 if type(v)~='table' then return v end
 local r={};for k,x in pairs(v) do r[k]=copy(x) end;return r
end
local function equal(a,b)
 if type(a)~=type(b) then return false end
 if type(a)~='table' then return a==b end
 for k,v in pairs(a) do if not equal(v,b[k]) then return false end end
 for k in pairs(b) do if a[k]==nil then return false end end
 return true
end
assert(loadfile('HunterTools/LegacySettingsMigration.lua'))('HunterToolsForever',F)
local function login(oldAccount,oldCharacter,newAccount,newCharacter)
 HunterToolsAccountDB=copy(oldAccount);HunterToolsDB=copy(oldCharacter)
 local count=#frames
 assert(loadfile('forever-compat/HunterTools/LegacySettings.lua'))('HunterTools',{})
 assert(#frames==count+1)
 local f=frames[#frames];f.handler(f,'ADDON_LOADED','AnotherAddon');assert(f.handler)
 f.handler(f,'ADDON_LOADED','HunterTools');assert(f.handler and not f.events.ADDON_LOADED and f.events.PLAYER_LOGOUT)
 assert(HunterToolsAccountDB==nil and HunterToolsDB==nil)
 -- WoW then loads only the new-name saved globals that actually exist.
 HunterToolsAccountDB=copy(newAccount);HunterToolsDB=copy(newCharacter)
 F.ApplyLegacyFolderMigration();assert(HunterToolsLegacySettingsBridge==nil)
 local a,c=HunterToolsAccountDB,HunterToolsDB;F.ApplyLegacyFolderMigration()
 assert(a==HunterToolsAccountDB and c==HunterToolsDB,'migration is idempotent')
 return a,c
end
local oldA={profiles={['rules:000:Player-1-AA']={settings={foodOrder='high',ammo={preferredAmmo={gun=2516}},beastJournal={records={rare=true}}}},['rules:100:Player-1-BB']={settings={knownPetAbilities={bite=3}}}},unknown={future=99}}
local oldC={enabled=false,characterRulesetsV1={['rules:000:Player-1-AA']={knownPetAbilities={claw=2}},['rules:100:Player-1-AA']={ammoVendors={keep=1}}},window={x=19,y=22},whitelist={['1']=true}}
local a,c=login(oldA,oldC,nil,nil)
assert(a.legacyFolderMigrationV1.imported and c.legacyFolderMigrationV1.imported)
local function originalRetained(actual,old) for k,v in pairs(old) do assert(equal(actual[k],v),k) end end
originalRetained(a,oldA);originalRetained(c,oldC)
-- Round trip: both addon TOCs save the same resolved globals; returning users
-- and alts skipped for months use the same path without another gameplay load.
local a2,c2=login(a,c,a,c);assert(equal(a2,a) and equal(c2,c))
local newerA={profiles={},deleted={['rules:100:Player-1-BB']=true}}
local newerC={enabled=true,window={x=77},characterRulesetsV1={['rules:100:Player-1-AA']={ammoVendors={new=2}}}}
a,c=login(oldA,oldC,newerA,newerC)
originalRetained(a,newerA);originalRetained(c,newerC)
assert(equal(a.legacyFolderMigrationV1.previous,oldA))
assert(equal(c.legacyFolderMigrationV1.previous,oldC))
assert(not next(a.profiles),'must not resurrect deleted alt profiles')
local a3,c3=login(oldA,oldC,a,c);assert(equal(a3,a) and equal(c3,c),'no repeated backup nesting')
a,c=login(oldA,{alt=true},a,nil);assert(c.alt and c.legacyFolderMigrationV1.imported);assert(equal(a,a3))
a,c=login(nil,nil,{profiles={}}, {enabled=false});assert(not c.enabled)
a,c=login(nil,nil,nil,nil);assert(a==nil and c==nil,'fresh install does not invent settings')
print('PASS: legacy account/character/ruleset data, unknown fields, newer settings, deleted alts, late alt, repeat login, logout roundtrip, fresh install and settings-only loader')

HunterToolsAccountDB={keep=99};HunterToolsDB={keep=88};assert(loadfile('forever-compat/HunterTools/LegacySettings.lua'))('HunterTools',{});local failed=frames[#frames];failed.handler(failed,'ADDON_LOADED','HunterTools');failed.handler(failed,'PLAYER_LOGOUT');assert(HunterToolsAccountDB.keep==99 and HunterToolsDB.keep==88,'failed main load must never erase legacy saves')
