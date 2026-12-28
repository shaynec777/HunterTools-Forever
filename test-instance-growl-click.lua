-- Model native secure-button phase selection. UI-only mocks previously tested
-- macro text but never dispatched a physical mouse down/up pair.
local F={db={instanceChecks={}},ReminderPetName=function() return 'Bear' end}
local now,combat,enabled=100,false,true
GetTime=function() return now end;InCombatLockdown=function() return combat end
UnitClass=function() return 'Hunter','HUNTER' end
IsInInstance=function() return true,'party' end
C_Spell={GetSpellName=function(id) if id==2649 or id==6795 then return 'Growl' end;return 'Aspect of the Pack' end}
C_UnitAuras={GetAuraDataBySpellName=function() end}
GetPetActionInfo=function(slot) if slot==4 then return 'Growl',nil,false,false,true,enabled end end
RegisterStateDriver=function() end
local cv,override,executions=false,false,0
local methods={}
local function widget(_,name,parent,templates)
    local w={name=name,parent=parent,attributes={},scripts={},shown=true}
    setmetatable(w,{__index=function(_,key) if methods[key] then return methods[key] end;if key:match('^[A-Z]') then return function() end end end})
    if templates and templates:find('SecureActionButtonTemplate',1,true) then
        w.scripts.OnClick=function(self,button,down)
            local use=cv
            if override and self.attributes.useOnKeyDown~=nil then use=self.attributes.useOnKeyDown end
            if down~=use then return end
            assert(self.attributes.type=='macro' and self.attributes.macrotext=='/petautocastoff Growl')
            executions=executions+1;enabled=false
        end
    end
    return w
end
function methods:CreateFontString() return widget() end
function methods:SetText(v) self.text=v end
function methods:SetAttribute(k,v) assert(not combat);self.attributes[k]=v end
function methods:RegisterForClicks(...) self.clicks={...} end
function methods:SetScript(k,v) self.scripts[k]=v end
function methods:Show() self.shown=true end
function methods:Hide() self.shown=false end
function methods:SetShown(v) self.shown=v end
CreateFrame=widget;UIParent=widget()
assert(loadfile('HunterTools/InstanceCheck.lua'))('test',F)
F.BuildInstancePrompt();local p=F.instancePrompt;local b=p.buttons.growl
assert(b.scripts.OnClick,'secure template handler must remain installed')
assert(b.clicks[1]=='LeftButtonDown' and b.clicks[2]=='LeftButtonUp')
for _,usesOverride in ipairs({false,true}) do
 for _,onDown in ipairs({false,true}) do
    override,cv=usesOverride,onDown;enabled=true;executions=0
    F.QueueInstanceCheck();now=now+1;F.CheckInstancePrompt();assert(p.shown)
    -- Appearance and Keep Growl are ordinary UI scripts; only this secure
    -- native phase invokes the macro. No global CVar is changed by addon code.
    for _,phase in ipairs({true,false}) do
        b.scripts.OnClick(b,'LeftButton',phase)
        b.scripts.PostClick(b,'LeftButton',phase)
    end
    assert(not enabled and executions==1,'one physical click disables Growl for either client click-phase policy')
    now=now+0.5;F.CheckInstancePrompt();assert(not p.shown and not F.instanceCheckPending)
 end
end
-- Clicking in combat must not execute the prompt's out-of-combat PostClick work.
combat=true;local deadline=F.instanceCheckAt;b.scripts.PostClick(b,'LeftButton',false);assert(F.instanceCheckAt==deadline)
print('PASS: physical down/up dispatch under both CVar/override policies, secure macro retained, one execution, verified prompt close and combat guard')
