-- Native menu controls: real handlers with client widgets mocked; no live SavedVariables.
local F={db={foodOrder='low',ammo={mode='screen'},petFoodLists={keep={blacklist={[1]=true}}},legacy={bite=8},otherRuleset={pet={food=117}}}}
local combat=false
InCombatLockdown=function() return combat end
local methods={}
local widgets={}
local function widget(kind,name,parent,template)
 local w=setmetatable({kind=kind or 'Frame',name=name,parent=parent,template=template,children={},scripts={},shown=false,text='',width=32,height=32},{__index=function(_,k) if methods[k] then return methods[k] end;if k:match('^[A-Z]') then return function() end end end})
 if parent then parent.children[#parent.children+1]=w end
 widgets[#widgets+1]=w;return w
end
function methods:SetScript(k,v) self.scripts[k]=v end
function methods:GetScript(k) return self.scripts[k] end
function methods:HookScript(k,v) local old=self.scripts[k];self.scripts[k]=function(...) if old then old(...) end;v(...) end end
function methods:Hide() self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self) end end
function methods:Show() self.shown=true end
function methods:IsShown() return self.shown end
function methods:SetShown(v) if v then self:Show() else self:Hide() end end
function methods:SetText(v) self.text=v end
function methods:GetText() return self.text end
function methods:SetSize(w,h) self.width=w;self.height=h end
function methods:SetHeight(h) self.height=h end
function methods:GetWidth() return self.width end
function methods:GetHeight() return self.height end
function methods:GetChildren() return unpack(self.children) end
function methods:GetParent() return self.parent end
function methods:GetObjectType() return self.kind end
function methods:SetChecked(v) self.checked=v end
function methods:GetChecked() return self.checked end
function methods:CreateFontString() return widget('FontString',nil,self) end
function methods:SetBackdrop(v) self.backdrop=v end
for _,state in ipairs({'Normal','Pushed','Highlight','Disabled'}) do
 methods['Set'..state..'Texture']=function(self,path) self[state]=widget('Texture');self[state].path=path end
 methods['Get'..state..'Texture']=function(self) return rawget(self,state) end
end
function methods:GetTexture() return self.path end
function methods:GetTexCoord() return 0,1,0,1 end
function methods:GetVertexColor() return 1,1,1,1 end
CreateFrame=widget;UIParent=widget();UIParent:SetSize(1280,900);UISpecialFrames={}
NORMAL_FONT_COLOR={r=1,g=.82,b=0};HIGHLIGHT_FONT_COLOR={r=1,g=1,b=1}
F.Print=function() end
assert(loadfile('HunterTools/MenuStyle.lua'))('test',F)
assert(loadfile('HunterTools/CommonControls.lua'))('test',F)
local function snapshot(value)
 if type(value)~='table' then return tostring(value) end
 local keys={};for k in pairs(value) do keys[#keys+1]=k end;table.sort(keys,function(a,b) return tostring(a)<tostring(b) end)
 local t={};for _,k in ipairs(keys) do t[#t+1]=tostring(k)..'='..snapshot(value[k]) end;return '{'..table.concat(t,',')..'}'
end
local original=snapshot(F.db);local root=F.db
local owner=widget('Button',nil,UIParent,'UIPanelButtonTemplate');owner:SetSize(180,26);owner:SetText('Back to tools')
local cycles,refreshes=0,0
owner:SetScript('OnClick',function() cycles=cycles+1 end)
F.BindMenuChoice(owner,'Food order',{{'low','Low to high'},{'high','High to low'}},function() return F.db.foodOrder end,function(v) F.db.foodOrder=v end,function() refreshes=refreshes+1 end)
owner.scripts.OnClick(owner);local choice=F.menuChoicePopup
assert(choice.shown and choice.rows[1].checked and not choice.rows[2].checked and cycles==0)
assert(snapshot(F.db)==original,'opening must not edit data')
choice.rows[2].scripts.OnClick(choice.rows[2]);assert(F.db.foodOrder=='high' and refreshes==1 and not choice.shown)
F.db.foodOrder='low';assert(snapshot(F.db)==original,'only the chosen setting changed')
owner.scripts.OnClick(owner);owner:Hide();assert(not choice.shown,'closing owner closes choices')
owner.scripts.OnClick(owner);F.db={foodOrder='low'};choice.rows[2].scripts.OnClick(choice.rows[2]);assert(F.db.foodOrder=='low' and root.foodOrder=='low','stale root cannot write either character');F.db=root
owner.scripts.OnClick(owner);F.characterContextKey='other';choice.rows[2].scripts.OnClick(choice.rows[2]);assert(F.db.foodOrder=='low');F.characterContextKey=nil
combat=true;owner.scripts.OnClick(owner);assert(not choice.shown);combat=false
owner.scripts.OnClick(owner);choice.scripts.OnEvent(choice,'PLAYER_REGEN_DISABLED');assert(not choice.shown)
assert(UISpecialFrames[1]=='HunterToolsMenuChoice','Escape closes choice')
-- False is a valid exclusive choice, not a missing value.
F.BindMenuChoice(owner,'Zone',{{false,'Current'},{true,'All'}},function() return false end,function(v) assert(v==false) end)
owner.scripts.OnClick(owner);assert(choice.rows[1].checked and not choice.rows[2].checked);choice.rows[1].scripts.OnClick(choice.rows[1])
local actions=0
local function confirm() F.ConfirmMenuAction('Delete Test Wolf','Only Test Wolf food rules; current pet is protected.',function() actions=actions+1 end,owner) end
confirm();local p=F.menuConfirmPopup;assert(p.shown and p.title.text=='Delete Test Wolf' and p.cancel.text=='Cancel' and p.delete.text=='Delete')
p.cancel.scripts.OnClick();assert(actions==0 and not p.shown and p.action==nil and snapshot(root)==original)
confirm();p:Hide();assert(p.action==nil,'Escape/close discards staged action')
confirm();owner:Hide();assert(not p.shown and p.action==nil)
confirm();F.characterContextKey='new';p.delete.scripts.OnClick();assert(actions==0 and not p.shown);F.characterContextKey=nil
confirm();F.db={};p.delete.scripts.OnClick();assert(actions==0);F.db=root
confirm();combat=true;p.delete.scripts.OnClick();assert(actions==0);p.scripts.OnEvent();combat=false;assert(not p.shown)
confirm();p.delete.scripts.OnClick();assert(actions==1 and not p.shown and p.action==nil);p.delete.scripts.OnClick();assert(actions==1,'confirmation executes once')
assert(snapshot(root)==original,'UI staging preserves other rulesets, legacy, current pet lists and settings')
F.StyleMenuButton(owner);assert(owner.text=='Back' and owner.height==24)
-- Theme switching preserves data; existing skin has original labels and dimensions.
F.db.classicMenuLook=true;F.StyleMenuButton(owner);assert(owner.text=='Back to tools' and owner.height==26)
owner.scripts.OnClick(owner);assert(cycles==1 and not choice.shown,'Classic retains cycling handler')
F.db.classicMenuLook=nil;assert(snapshot(root)==original)
print('PASS: native exclusive choices, false values, selected state, one-time confirmation, Cancel/close/Escape, owner hide, combat and root/ruleset changes; unrelated fixture data preserved; reversible labels and dimensions')
