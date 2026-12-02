local fixture=assert(loadfile('test-range-only.lua'))()
local F,copy,dump=fixture.F,fixture.copy,fixture.dump
local old=F.AnimalSettings().target
local previous=copy(old)
local mouseover,pet,history=dump(F.db.animals.mouseover),dump(F.db.petStatus),dump(F.db.characterRulesetsV1)
F.OpenRangeDetailsSettings();local p=F.rangeDetailsPanel;local window=F.rangeWindow;local lines=F.RangeAnimalSettings()
assert(p.windowChecks.showTargetName and p.windowChecks.showPortrait and p.windowChecks.showStatus and p.windowChecks.showDistance and p.windowChecks.showPetHealRange)
assert(#F.rangeAnimalFields==14 and p.animalChecks.family and p.animalChecks.level and p.animalChecks.tameability)
local legacy=copy(old);legacy.linesV1=nil;assert(dump(legacy)==dump(previous),'opening individual controls retains grouped settings')
local record={family='Cat',zone='Test woods',tameable=true,abilities='Bite Rank 2',diet='Meat',sources={name='Verified beasts',abilities='Verified teachers',diet='Verified diet'}}
F.BeastRecord=function() return record end
local function toggle(c,value) c:SetChecked(value);c.scripts.OnClick();assert(c.checked==value) end
for _,field in ipairs(F.rangeAnimalFields) do toggle(p.animalChecks[field[1]],false) end
assert(not window.petDetails.shown and window.petDetails.text=='','all individual animal lines off clears old details immediately')
local expected={family='Family:',level='Level:',tameability='Tameability:',location='Location:',role='Role:',abilities='Abilities:',diet='Eats:',food='In bags:',abilityReference='Ability reference:',dietReference='Diet reference:',beastReference='Beast reference:'}
for key,prefix in pairs(expected) do
 toggle(p.animalChecks[key],true)
 assert(window.petDetails.shown and window.petDetails.text:sub(1,#prefix)==prefix,key..' selected line')
 assert(not window.petDetails.text:find('\n',1,true),key..' must not enable another line')
 toggle(p.animalChecks[key],false);assert(not window.petDetails.shown)
end
record.abilities=nil;toggle(p.animalChecks.familyTraining,true);assert(window.petDetails.text:find('Family training options:',1,true));toggle(p.animalChecks.familyTraining,false)
record.abilities='Bite Rank 2';local sources=record.sources;record.sources=nil
 toggle(p.animalChecks.baseline,true);assert(window.petDetails.text=='Classic baseline - Forever may differ.');toggle(p.animalChecks.baseline,false);record.sources=sources
-- Learned status modifies the ability line independently rather than creating a phantom line.
F.MarkTargetAbilities=function(text) return text..' (Learned)' end
toggle(p.animalChecks.abilities,true);assert(not window.petDetails.text:find('(Learned)',1,true))
toggle(p.animalChecks.learned,true);assert(window.petDetails.text:find('(Learned)',1,true))
toggle(p.animalChecks.learned,false);assert(not window.petDetails.text:find('(Learned)',1,true))
toggle(p.animalChecks.abilities,false)
-- Identity, portrait and range readouts are independently selectable.
toggle(p.windowChecks.showTargetName,false);assert(not window.targetName.shown and window.portrait.shown)
toggle(p.windowChecks.showPortrait,false);assert(not window.portrait.shown and window.text.point[1]=='TOP')
toggle(p.windowChecks.showStatus,false);assert(not window.text.shown and window.distance.shown)
toggle(p.windowChecks.showDistance,false);assert(not window.distance.shown and not window.shown,'no visible parts means no empty panel')
toggle(p.windowChecks.showDistance,true);assert(window.shown and window.distance.shown and not window.text.shown)
toggle(p.windowChecks.showTargetName,true);assert(window.targetName.shown and not window.portrait.shown and window.targetName.point[2]==12)
toggle(p.windowChecks.showPortrait,true);assert(window.portrait.shown and window.targetName.point[2]==64)
toggle(p.windowChecks.showStatus,true)
local priorWarning=F.PetHealRangeWarning
F.PetHealRangeWarning=function() return F.RangeSettings().showPetHealRange and 'Out of Mend Pet range' or nil end
toggle(p.windowChecks.showPetHealRange,false);assert(not window.petHeal.shown)
toggle(p.windowChecks.showPetHealRange,true);assert(window.petHeal.shown and window.petHeal.text=='Out of Mend Pet range')
F.PetHealRangeWarning=priorWarning;F.UpdateRangeWindow()
-- Master only hides animal lines; it does not clear their individual choices.
toggle(p.animalChecks.family,true);toggle(p.animalChecks.level,true)
local selected=dump(lines);toggle(p.master,false);assert(not window.petDetails.shown and dump(lines)==selected)
toggle(p.master,true);assert(window.petDetails.shown and window.petDetails.text:find('Family:',1,true) and window.petDetails.text:find('Level:',1,true))
-- Range only overrides identity and animal parts but keeps per-line preferences and range checkboxes.
local ranges=copy(F.RangeSettings());toggle(p.only,true)
assert(not window.targetName.shown and not window.portrait.shown and not window.petDetails.shown and window.text.shown and window.distance.shown and dump(lines)==selected)
toggle(p.windowChecks.showDistance,false);assert(not window.distance.shown and window.text.shown)
toggle(p.only,false);assert(window.targetName.shown and window.portrait.shown and window.petDetails.shown and not window.distance.shown and dump(lines)==selected)
-- Controls reject combat edits and restore their checked state.
fixture.setCombat(true);p.animalChecks.diet:SetChecked(true);p.animalChecks.diet.scripts.OnClick();assert(not p.animalChecks.diet.checked and not lines.diet)
p.windowChecks.showDistance:SetChecked(true);p.windowChecks.showDistance.scripts.OnClick();assert(not p.windowChecks.showDistance.checked and not F.RangeSettings().showDistance)
fixture.setCombat(false)
local Fresh={db=copy(F.db)};assert(loadfile('HunterTools/Range.lua'))('test',Fresh);assert(loadfile('HunterTools/TargetPetInfo.lua'))('test',Fresh)
assert(dump(Fresh.RangeAnimalSettings())==selected and Fresh.RangeSettings().showTargetName and Fresh.RangeSettings().showPortrait and not Fresh.RangeSettings().showDistance)
assert(dump(F.db.animals.mouseover)==mouseover and dump(F.db.petStatus)==pet and dump(F.db.characterRulesetsV1)==history and F.db.legacy.bite==8)
local legacyFresh={db={animals={target={enabled=false,info=false,role=true,abilities=false,diet=false,food=false,location=true,custom='preserve'}}}}
legacyFresh.RangeSettings=function() return {} end
assert(loadfile('HunterTools/TargetPetInfo.lua'))('test',legacyFresh)
local migrated=legacyFresh.RangeAnimalSettings()
assert(migrated.role and not migrated.family and not migrated.level and not migrated.tameability and not migrated.location and not migrated.abilities)
assert(legacyFresh.db.animals.target.location and legacyFresh.db.animals.target.custom=='preserve' and not legacyFresh.db.animals.target.enabled)
print('PASS: all 14 individual animal controls, learned modifier, independent name/portrait/status/distance, master/Range only restoration, instant same-target updates, hidden empty panel, combat rejection, legacy migration, reload and separate displays/scopes')
