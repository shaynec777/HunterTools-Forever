local F={db={range={enabled=true,measuredDistance=false,showPetHealRange=true,x=44,y=-55},
 animals={target={enabled=true,info=true,role=true,abilities=true,diet=true,food=true},mouseover={enabled=true,info=false,location=true,role=false,abilities=false,diet=false,food=false}},
 petStatus={enabled=true,tooltipEnabled=true,windowFields={health=true},tooltipFields={diet=true}},legacy={bite=8},characterRulesetsV1={other={history={1,2,3}}}}}
local methods={};local widgets={}
local function widget(kind,name,parent)
 local w=setmetatable({kind=kind or 'Frame',name=name,parent=parent,children={},scripts={},shown=true,text='',width=245,height=94},{__index=function(_,k) if methods[k] then return methods[k] end;if k:match('^[A-Z]') then return function() end end end})
 if parent then parent.children[#parent.children+1]=w end;widgets[#widgets+1]=w;return w
end
function methods:SetScript(k,v) self.scripts[k]=v end
function methods:CreateTexture() return widget('Texture',nil,self) end
function methods:CreateFontString() return widget('FontString',nil,self) end
function methods:SetText(v) self.text=v end
function methods:SetTextColor(...) self.color={...} end
function methods:SetSize(w,h) self.width=w;self.height=h end
function methods:SetWidth(w) self.width=w end
function methods:SetHeight(h) self.height=h end
function methods:SetPoint(...) self.point={...} end
function methods:SetShown(v) self.shown=v end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false end
function methods:SetChecked(v) self.checked=v end
function methods:GetChecked() return self.checked end
function methods:GetStringHeight() return self.text=='' and 0 or 16 end
function methods:GetCenter() return 100,100 end
CreateFrame=widget;UIParent=widget();UISpecialFrames={}
local combat,now=false,100;local ranged=true
InCombatLockdown=function() return combat end;GetTime=function() return now end
UnitClass=function() return 'Hunter','HUNTER' end
UnitExists=function(unit) return unit=='target' or unit=='mouseover' end
UnitCanAttack=function() return true end;UnitIsDeadOrGhost=function() return false end
UnitIsPlayer=function() return false end;UnitPlayerControlled=function() return false end
UnitCreatureType=function() return 'Beast' end;UnitCreatureFamily=function() return 'Cat' end;UnitLevel=function() return 20 end
local guid='Creature-0-0-0-0-1-ABCD';UnitGUID=function() return guid end
local nameReads,portraits,loreReads=0,0,0
UnitName=function() nameReads=nameReads+1;return 'Wild cat' end
SetPortraitTexture=function() portraits=portraits+1 end
F.ClassicSpell={IsSpellInRange=function() return ranged end,GetSpellInfo=function() return {minRange=8,maxRange=35} end}
CheckInteractDistance=function() return false end
assert(loadfile('source/HunterToolsClassic/Range.lua'))('test',F)
assert(not F.RangeSettings().rangeOnly and F.RangeSettings().x==44)
assert(loadfile('source/HunterToolsClassic/TargetPetInfo.lua'))('test',F)
F.BeastRecord=function() return {family='Cat',zone='Test woods',sources={name='Verified fixture'}} end
F.AnimalLore=function() loreReads=loreReads+1;return 'Meat','Bite Rank 2' end
F.AnimalFoodCounts=function() return 'Meat (3)' end
F.classicFamilies={Cat={learnable={'Bite'},trainingReference='Fixture'}}
-- Grouped range controls must silence hidden leaf preferences, while independent tooltip leaves remain usable.
local target=F.AnimalSettings().target
for _,field in ipairs(F.animalFields) do target[field[1]]=false end
target.location=true;target.familyTraining=true;target.beastReference=true
assert(F.TargetPetDetails()==nil,'all available target fields off means no hidden metadata lines')
assert(F.AnimalDetails('mouseover',F.AnimalSettings().mouseover):find('Location: Test woods',1,true),'location-only mouseover remains independent')
target.role=true;assert(F.TargetPetDetails()=='Role: Offensive (Classic baseline)','unchecked parent hides target location/reference/training leaves')
assert(target.location and target.familyTraining and target.beastReference,'parent gating must not erase stored leaves')
for _,field in ipairs(F.animalFields) do target[field[1]]=true end
F.Print=function() end
assert(loadfile('source/HunterToolsClassic/ConfigUI.lua'))('test',F)
F.OpenRangeSettings();F.OpenAnimalSettings()
local rangeCheck=F.rangeSettingsPanel.checks.rangeOnly;local animalCheck=F.animalSettingsPanel.rangeOnly
assert(rangeCheck and animalCheck and not rangeCheck.checked and not animalCheck.checked)
local function copy(v) if type(v)~='table' then return v end;local t={};for k,x in pairs(v) do t[k]=copy(x) end;return t end
local function dump(v) if type(v)~='table' then return tostring(v) end;local keys={};for k in pairs(v) do keys[#keys+1]=k end;table.sort(keys,function(a,b) return tostring(a)<tostring(b) end);local out={};for _,k in ipairs(keys) do out[#out+1]=tostring(k)..'='..dump(v[k]) end;return '{'..table.concat(out,',')..'}' end
local animalBefore,petBefore,historyBefore=dump(F.db.animals),dump(F.db.petStatus),dump(F.db.characterRulesetsV1)
local heal
F.PetHealRangeWarning=function() return F.RangeSettings().showPetHealRange and heal or nil end
F.UpdateRangeWindow();local p=F.rangeWindow
assert(p.targetName.text=='Wild cat' and p.targetName.shown and p.portrait.shown and p.petDetails.shown and p.petDetails.text:find('Bite Rank 2',1,true))
assert(p.text.text=='In range' and p.distance.text=='Est. 8-35 yd')
-- Master and individual changes on the same GUID must clear cached details immediately.
target.enabled=false;F.UpdateRangeWindow();assert(not p.petDetails.shown and p.petDetails.text=='')
target.enabled=true;F.UpdateRangeWindow();assert(p.petDetails.shown)
local priorNames,priorPortraits,priorLore=nameReads,portraits,loreReads
rangeCheck:SetChecked(true);rangeCheck.scripts.OnClick()
assert(F.RangeSettings().rangeOnly and rangeCheck.checked and animalCheck.checked)
assert(not p.targetName.shown and not p.portrait.shown and not p.petDetails.shown and p.petDetails.text=='')
local compactHeight=p.height;local compactDistance=p.distance.point[3]
assert(p.text.text=='In range' and p.distance.text=='Est. 8-35 yd' and compactHeight>=50 and compactHeight<=100)
assert(p.text.point[1]=='TOP' and p.distance.point[3]<p.text.point[3])
F.targetRangeDetailsCache={text='stale wild animal'};assert(F.RangeTargetDetails(guid)==nil and not F.targetRangeDetailsCache)
F.UpdateRangeWindow();assert(nameReads==priorNames and portraits==priorPortraits and loreReads==priorLore,'range-only skips non-range work')
heal='Pet out of Mend Pet range';F.UpdateRangeWindow();assert(p.petHeal.shown and p.petHeal.text==heal and p.height>compactHeight,'Mend Pet is still a range readout')
F.RangeSettings().showPetHealRange=false;F.UpdateRangeWindow();assert(not p.petHeal.shown and p.height==compactHeight);F.RangeSettings().showPetHealRange=true;heal=nil
-- Targets and attack-range status remain live during range-only combat.
guid='Creature-0-0-0-0-2-DCBA';ranged=false;combat=true;F.UpdateRangeWindow()
assert(p.text.text=='Out of range' and p.distance.text=='Too close or beyond shooting range' and not p.petDetails.shown and not p.portrait.shown)
animalCheck:SetChecked(false);animalCheck.scripts.OnClick();assert(F.RangeSettings().rangeOnly and animalCheck.checked,'combat rejects/reverts changing view')
combat=false;guid='Creature-0-0-0-0-1-ABCD';ranged=true
-- Copied SavedVariables retain range-only and all individual preferences after reload.
local Fresh={db=copy(F.db)};assert(loadfile('source/HunterToolsClassic/Range.lua'))('test',Fresh)
assert(Fresh.RangeSettings().rangeOnly and dump(Fresh.db.animals)==animalBefore and Fresh.RangeSettings().x==44 and Fresh.RangeSettings().y==-55)
Fresh.ClassicSpell=F.ClassicSpell;Fresh.ClassicSpellBook=F.ClassicSpellBook;Fresh.UpdateRangeWindow();assert(not Fresh.rangeWindow.targetName.shown and not Fresh.rangeWindow.portrait.shown and Fresh.rangeWindow.text.text=='In range')
animalCheck:SetChecked(false);animalCheck.scripts.OnClick()
assert(not F.RangeSettings().rangeOnly and not rangeCheck.checked and p.targetName.shown and p.portrait.shown and p.petDetails.shown)
assert(p.targetName.text=='Wild cat' and p.petDetails.text:find('Location: Test woods',1,true) and p.petDetails.text:find('Bite Rank 2',1,true) and p.height>94)
assert(p.text.point[1]=='TOPLEFT' and p.distance.point[3]<compactDistance,'regular layout is restored')
assert(dump(F.db.animals)==animalBefore and dump(F.db.petStatus)==petBefore and dump(F.db.characterRulesetsV1)==historyBefore and F.db.legacy.bite==8)
F.db.range.rangeOnly='invalid';assert(not F.RangeSettings().rangeOnly,'legacy/malformed setting defaults to regular display')
print('PASS: wild-beast target parent/leaf/master hiding, immediate cache clearing, range-only name/portrait/details suppression, compact layout, live range/Mend Pet, combat guard, both UI entries, copied preference reload, regular restore and independent tooltips/pet/legacy/rulesets')

return {F=F,copy=copy,dump=dump,setCombat=function(v) combat=v end}
