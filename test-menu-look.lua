local F={db={}}
local combat=false
InCombatLockdown=function() return combat end
local function texture(path)
 local t={path=path,color={0.8,0.9,1,1},coords={0.1,0.9,0.2,0.8}}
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
 function p:GetChildren() return unpack(self.children) end
 function p:GetParent() return self.parent end
 function p:GetObjectType() return self.kind end
 function p:GetWidth() return self.width end
 function p:GetHeight() return self.height end
 function p:SetBackdrop(v) self.backdrop=v end
 function p:SetBackdropColor(...) self.color={...} end
 function p:SetScript(k,v) self.scripts[k]=v end
 function p:SetChecked(v) self.checked=v end
 function p:GetChecked() return self.checked end
 function p:CreateFontString() return frame('FontString') end
 for _,state in ipairs({'Normal','Pushed','Highlight','Disabled'}) do
  p[state]=texture('native-'..state)
  p['Get'..state..'Texture']=function(self) return self[state] end
  p['Set'..state..'Texture']=function(self,path) self[state]=path and texture(path) or nil end
 end
 p.normalFont='NativeNormal';p.disabledFont='NativeDisabled'
 function p:GetNormalFontObject() return self.normalFont end
 function p:GetDisabledFontObject() return self.disabledFont end
 function p:SetNormalFontObject(v) self.normalFont=v end
 function p:SetDisabledFontObject(v) self.disabledFont=v end
 return p
end
CreateFrame=frame;UIParent=frame();UIParent.width=1280;UIParent.height=900
assert(loadfile('HunterTools/MenuStyle.lua'))('test',F)
assert(not F.MenuUsesClassicLook(),'missing preference defaults to native WoW look')
local p=frame('Frame');local b=frame('Button',nil,p)
local close=frame('Button',nil,p);close.width=24
F.FinishMenu(p,500,300)
assert(p.backdrop.bgFile:find('UI-DialogBox-Background',1,true))
assert(b.Normal.path=='native-Normal' and b.normalFont=='NativeNormal' and close.menuStyled~=true)
local c=F.AddMenuLookControl(p,0,0,180);assert(not c.checked)
c:SetChecked(true);c.scripts.OnClick();assert(F.db.classicMenuLook and b.menuSkin=='classic')
assert(p.color[4]==0.8 and b.Normal.path:find('WHITE8X8',1,true))
c:SetChecked(false);c.scripts.OnClick();assert(not F.db.classicMenuLook and b.menuSkin=='wow')
assert(b.Normal.path=='native-Normal' and b.Normal.coords[1]==0.1 and b.Normal.color[1]==0.8 and b.normalFont=='NativeNormal')
c:SetChecked(true);c.scripts.OnClick();c:SetChecked(false);c.scripts.OnClick()
assert(b.Normal.path=='native-Normal','repeated toggles preserve original textures')
local root=F.db;F.db={classicMenuLook=true};assert(F.MenuUsesClassicLook());F.db=root
combat=true;c:SetChecked(true);c.scripts.OnClick();assert(not F.db.classicMenuLook and not c.checked,'combat rejects and resets checkbox')
combat=false
local body=frame();F.settingsShell={body=body};local child=frame('Frame',nil,body)
F.FinishMenu(child,400,200);F.SetClassicMenuLook(true);assert(child.backdrop==nil,'embedded page must not gain a stacked background')
local source=assert(io.open('HunterTools/SettingsNavigation.lua')):read('*a')
assert(source:find('F.AddMenuLookControl(p,24,-610,175)',1,true),'checkbox is on the main shell')
print('PASS: WoW menu default, saved Classic checkbox, live reversible textures/fonts, repeat toggles, close-button preservation, combat guard and embedded-page background')
