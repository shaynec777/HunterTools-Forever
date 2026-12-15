local F={db={instanceChecks={}},ReminderPetName=function() return 'Bear' end}
local now,combat,enabled,slot=100,false,true,4
GetTime=function() return now end;InCombatLockdown=function() return combat end
UnitClass=function() return 'Hunter','HUNTER' end;IsInInstance=function() return true,'party' end
F.ClassicSpell={GetSpellName=function(id) return id==2649 and 'Growl' or 'Aspect of the Pack' end}
F.ClassicAuras={GetAuraDataBySpellName=function() end}
GetPetActionInfo=function(i) if i==slot then return 'Growl',nil,false,false,true,enabled end end
local calls=0
TogglePetAutocast=function() error('forbidden direct API') end
for i=1,10 do _G['PetActionButton'..i]={slot=i} end
local function widget(_,name,parent,templates)
 local w={scripts={},text='',shown=true,templates=templates,attributes={}}
 function w:SetAttribute(k,v) self.attributes[k]=v end
 function w:SetScript(k,v) self.scripts[k]=v end
 function w:SetText(v) self.text=v end
 function w:CreateFontString() return widget() end
 function w:Hide() self.shown=false end
 function w:Show() self.shown=true end
 function w:SetShown(v) self.shown=v end
 setmetatable(w,{__index=function(_,k) if k:match('^[A-Z]') then return function() end end end})
 return w
end
CreateFrame=widget;UIParent=widget();RegisterStateDriver=function() end
assert(loadfile('source/HunterToolsClassic/InstanceCheck.lua'))('test',F)
F.QueueInstanceCheck();now=101;F.CheckInstancePrompt()
local p=F.instancePrompt;local button=p.buttons.growl
assert(button.templates:find('SecureActionButtonTemplate',1,true) and not button.scripts.OnClick)
local function click(mouse)
 if combat then return end -- secure parent state driver hides it in combat
 for _,down in ipairs({true,false}) do
  button.scripts.PreClick(button,mouse,down)
  if not down and button.attributes.type=='click' then
   assert(button.attributes.unit=='pet' and button.attributes['*helpbutton1']=='RightButton')
   local target=button.attributes.clickbutton
   assert(target and target.slot==slot,'delegate must follow current slot')
   calls=calls+1;enabled=not enabled
  end
  button.scripts.PostClick(button,mouse,down)
 end
end
slot=7;click('LeftButton');assert(calls==1 and not enabled)
click('LeftButton');assert(calls==1,'repeat cannot re-enable Growl')
now=102;F.CheckInstancePrompt();assert(not p.shown and not F.instanceCheckPending)
enabled=true;F.QueueInstanceCheck();now=103;F.CheckInstancePrompt()
click('RightButton');assert(calls==1 and enabled)
combat=true;click('LeftButton');assert(calls==1 and enabled)
combat=false;_G.PetActionButton7=nil;click('LeftButton');assert(calls==1 and enabled)
now=105;F.CheckInstancePrompt();assert(p.shown and p.message.text:find('Growl is still on',1,true))
print('PASS: secure right-click delegation, current slot, no direct protected API, no re-enable, combat/right-click guards, missing native button and verified closure')
