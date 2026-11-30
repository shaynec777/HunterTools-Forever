-- Native UIPanelButtonNoTooltipTemplate uses three background slices and only a highlight state.
-- Contracts checked against both native SecureUIPanelTemplates.xml and SimpleButtonAPI documentation.
local F={db={}}
local combat=false
InCombatLockdown=function() return combat end
local function texture(path)
 local t={path=path,atlas='',color={0.8,0.9,1,1},coords={0.1,0.2,0.1,0.8,0.9,0.2,0.9,0.8}}
 function t:SetTexture(path) self.path=path;self.atlas='' end
 function t:GetAtlas() return self.atlas end
 function t:SetAtlas(atlas) assert(type(atlas)=='string' and atlas~='','invalid empty atlas');self.atlas=atlas;self.path='atlas-sheet' end
 function t:GetTexture() return self.path end
 function t:GetTexCoord() return unpack(self.coords) end
 function t:GetVertexColor() return unpack(self.color) end
 function t:SetTexCoord(...) self.coords={...} end
 function t:SetVertexColor(...) self.color={...} end
 return t
end
local function frame(kind,_,parent)
 local p={children={},scripts={},kind=kind or 'Frame',width=200,height=100,parent=parent}
 setmetatable(p,{__index=function(_,key) if key:match('^[A-Z]') then return function() end end end})
 if parent and parent.children then table.insert(parent.children,p) end
 function p:SetText(v) self.text=v end
 function p:GetText() return self.text end
 function p:SetSize(w,h) self.width=w;self.height=h end
 function p:SetHeight(h) self.height=h end
 function p:IsEnabled() return self.enabled~=false end
 function p:SetEnabled(v)
  self.enabled=v
  for _,part in ipairs({'Left','Middle','Right'}) do if self[part] and type(self[part])=='table' then self[part]:SetTexture(v and 'native-up' or 'native-disabled') end end
 end
 if kind=='Button' then
  p.Left=texture('native-up');p.Middle=texture('native-up');p.Right=texture('native-up')
 end
 function p:GetChildren() return unpack(self.children) end
 function p:GetParent() return self.parent end
 function p:GetObjectType() return self.kind end
 function p:GetWidth() return self.width end
 function p:GetHeight() return self.height end
 function p:SetBackdrop(v)
  self.backdrop=v;self.Center=rawget(self,'Center') or texture(nil);self.TopEdge=rawget(self,'TopEdge') or texture(nil)
  self.Center:SetTexture(v and v.bgFile);self.TopEdge:SetTexture(v and v.edgeFile)
 end
 function p:SetBackdropColor(...) self.color={...};if self.Center then self.Center:SetVertexColor(...) end end
 function p:SetScript(k,v) self.scripts[k]=v end
 function p:SetChecked(v) self.checked=v end
 function p:GetChecked() return self.checked end
 function p:CreateFontString() return frame('FontString') end
 for _,state in ipairs({'Normal','Pushed','Highlight','Disabled'}) do
  if state=='Highlight' then p[state]=texture('native-highlight') end
  p['Get'..state..'Texture']=function(self) return rawget(self,state) end
  p['Set'..state..'Texture']=function(self,path) assert(path~=nil,'Button:Set'..state..'Texture rejects nil');self[state]=rawget(self,state) or texture(nil);self[state]:SetTexture(path) end
 end
 p.normalFont='NativeNormal';p.disabledFont='NativeDisabled'
 function p:GetNormalFontObject() return self.normalFont end
 function p:GetDisabledFontObject() return self.disabledFont end
 function p:SetNormalFontObject(v) self.normalFont=v end
 function p:SetDisabledFontObject(v) self.disabledFont=v end
 return p
end

CreateFrame=frame;UIParent=frame();UIParent.width=1280;UIParent.height=900
local keep={pet={name='Preserve'},rulesets={one={history={1,2}},two={history={3,4}}},legacy={bite=8}}
F.db=keep
assert(loadfile('HunterTools/MenuStyle.lua'))('test',F)
local p=frame('Frame');local b=frame('Button',nil,p);b:SetText('Feeding')
local disabled=frame('Button',nil,p);disabled:SetText('Unavailable');disabled:SetEnabled(false)
local atlasButton=frame('Button',nil,p);atlasButton:SetText('Atlas')
atlasButton.Normal=texture('atlas-sheet');atlasButton.Normal:SetAtlas('native-button-atlas')
local imageButton=frame('Button',nil,p);imageButton:SetText('Image')
imageButton.Normal=texture(12345)
local body=frame('Frame',nil,p);F.settingsShell=p;p.body=body
local child=frame('Frame',nil,body);local inner=frame('Button',nil,child);inner:SetText('Food order')
local section=F.MenuSection(p,10,-50,100,60)
local c=F.AddMenuLookControl(p,0,0,180)
F.FinishMenu(child,400,300);F.FinishMenu(p,900,700)
local normalRegion,highlightRegion,center
local function toggle(value)
 c:SetChecked(value);c.scripts.OnClick()
 assert(c:GetChecked()==value and F.MenuUsesClassicLook()==value)
 for _,button in ipairs({b,disabled,inner,atlasButton,imageButton}) do assert(button.menuSkin==(value and 'classic' or 'wow')) end
end
for iteration=1,5 do
 toggle(true)
 assert(b.Normal.path:find('WHITE8X8',1,true) and p.Center.path:find('Tooltip',1,true))
 normalRegion=normalRegion or b.Normal;highlightRegion=highlightRegion or b.Highlight;center=center or p.Center
 assert(normalRegion==b.Normal and highlightRegion==b.Highlight and center==p.Center,'WoW retains texture regions')
 assert(child.Center.path==nil,'embedded page stays transparent')
 toggle(false)
 assert(b.Normal.path==nil and b.Pushed.path==nil and b.Disabled.path==nil,'remove temporary green assets without nil button setters')
 assert(inner.Normal.path==nil and disabled.Normal.path==nil)
 assert(b.Highlight.path=='native-highlight' and b.Highlight.atlas=='','plain texture must not call SetAtlas with empty string')
 assert(b.Highlight.coords[8]==0.8 and b.Highlight.color[1]==0.8,'restore eight coordinates and vertex tint')
 assert(atlasButton.Normal.atlas=='native-button-atlas' and imageButton.Normal.path==12345)
 assert(b.Left.path=='native-up' and disabled.Left.path=='native-disabled','native slices and disabled appearance remain owned by Blizzard')
 assert(b.normalFont=='NativeNormal' and disabled.disabledFont=='NativeDisabled')
 assert(p.Center.path:find('UI-DialogBox-Background',1,true) and p.Center.color[4]==1,'restore shell background, not only preference')
 assert(section.Center.path:find('UI-DialogBox-Background',1,true) and section.Center.color[4]==1)
 assert(child.Center.path==nil,'embedded background stays cleared after both themes')
 assert(normalRegion==b.Normal and highlightRegion==b.Highlight and center==p.Center)
 disabled:SetEnabled(true);assert(disabled.Left.path=='native-up');disabled:SetEnabled(false)
end
combat=true;c:SetChecked(true);c.scripts.OnClick();assert(not c.checked and not F.db.classicMenuLook);combat=false
assert(keep.pet.name=='Preserve' and keep.rulesets.one.history[2]==2 and keep.rulesets.two.history[2]==4 and keep.legacy.bite==8)
-- A saved Classic preference at login must also restore successfully on its first switch.
local fresh=frame('Frame');local freshButton=frame('Button',nil,fresh);freshButton:SetText('Fresh')
F.db.classicMenuLook=true;F.FinishMenu(fresh,300,200);assert(freshButton.Normal.path:find('WHITE8X8',1,true))
F.SetClassicMenuLook(false);assert(freshButton.Normal.path==nil and fresh.Center.path:find('DialogBox',1,true))
print('PASS: real-template missing texture states, nil-rejecting Button setters, persistent texture/backdrop regions, empty atlas, eight UVs, file IDs, native slices, disabled/re-enable, five toggle cycles, saved Classic startup, embedded pages, combat and data preservation')
