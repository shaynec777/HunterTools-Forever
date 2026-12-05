local F={db={legacy={pet='keep'},otherRuleset={history={1,2,3}}}}
local methods={};local frames={}
local function widget(kind,name,parent)
 local w=setmetatable({kind=kind or 'Frame',name=name,parent=parent,scripts={},children={},shown=true,width=140,height=140,scale=1,cx=100,cy=100},{__index=function(_,k) if methods[k] then return methods[k] end;if k:match('^[A-Z]') then return function() end end end})
 if parent then parent.children[#parent.children+1]=w end;frames[#frames+1]=w;return w
end
function methods:CreateTexture() return widget('Texture',nil,self) end
function methods:CreateMaskTexture() return widget('MaskTexture',nil,self) end
function methods:CreateFontString() return widget('FontString',nil,self) end
function methods:EnableMouse(v) self.mouse=v end
function methods:SetMovable(v) self.movable=v end
function methods:RegisterForClicks(...) self.clickButtons={...} end
function methods:RegisterForDrag(...) self.dragButtons={...} end
function methods:SetScript(k,v) self.scripts[k]=v end
function methods:HookScript(k,v) local old=self.scripts[k];self.scripts[k]=function(...) if old then old(...) end;v(...) end end
function methods:SetSize(w,h) self.width=w;self.height=h end
function methods:GetParent() return self.parent end
function methods:GetWidth() return self.width end
function methods:GetHeight() return self.height end
function methods:GetCenter() return self.cx,self.cy end
function methods:GetEffectiveScale() return self.scale end
function methods:GetFrameLevel() return 5 end
function methods:SetAllPoints(target) self.allPoints=target end
function methods:SetPoint(...) self.point={...} end
function methods:IsShown() return self.shown end
function methods:SetHighlightTexture(v) self.highlightTexture=widget('Texture',nil,self);self.highlightTexture.texture=v end
function methods:GetHighlightTexture() return self.highlightTexture end
function methods:SetTexture(v) self.texture=v end
function methods:SetBackdrop(v) self.backdrop=v end
function methods:SetHitRectInsets(...) self.hit={...} end
function methods:SetShown(v) if v then self:Show() else self:Hide() end end
function methods:Show() self.shown=true;if self.scripts.OnShow then self.scripts.OnShow(self) end end
function methods:Hide() self.shown=false;if self.scripts.OnHide then self.scripts.OnHide(self) end end
function methods:SetText(v) self.text=v end
function methods:GetText() return self.text or '' end
function methods:SetChecked(v) self.checked=v end
function methods:GetChecked() return self.checked end
function methods:AddMaskTexture(v) self.mask=v end
function methods:RemoveMaskTexture(v) assert(self.mask==v);self.mask=nil end
CreateFrame=widget;Minimap=widget();UIParent=widget();UISpecialFrames={};local combat,shift,clock=false,false,100
local cursorX,cursorY=100,100
GetCursorPosition=function() return cursorX,cursorY end
InCombatLockdown=function() return combat end;IsShiftKeyDown=function() return shift end;GetTime=function() return clock end
local opened,prints=0,0
F.OpenConfig=function() opened=opened+1 end;F.Print=function() prints=prints+1 end
F.MenuText=function(parent,text,x,y) local t=widget('FontString',nil,parent);t:SetText(text);t:SetPoint('TOPLEFT',x,y);return t end
F.OpenMenuChoice=function(owner) F.menuChoiceOwner=owner end
assert(loadfile('HunterTools/MinimapLauncher.lua'))('test',F)
local s=F.MinimapLauncherSettings();assert(s.shape=='square' and not s.show and s.angle==225,'new launchers are hidden, Square by default')
F.minimapLauncherEvents.scripts.OnEvent(nil,'PLAYER_LOGIN')
local b=F.minimapLauncher;assert(b and not b.shown and not b.backdrop and b.icon.texture:find('HunterToolsLogo',1,true))
assert(b.width==30 and b.height==30 and b.icon.width==20 and b.icon.height==20 and b.highlight.allPoints==b.icon,'compact 30px button / 20px icon; hover uses icon anchors')
assert(b.hit[1]==5 and not b.ring and not b.maskApplied)
assert(b.mouse==true and b.movable==true and b.dragButtons[1]=='LeftButton','native mouse and drag registration are explicit')
assert(b.clickButtons[1]=='LeftButtonUp' and b.clickButtons[2]=='RightButtonUp')
local function click(button)
 assert(b.mouse and b.clickButtons[button=='RightButton' and 2 or 1]==button..'Up')
 b.scripts.OnMouseDown(b,button);b.scripts.OnClick(b,button)
end
local function dragStart(button)
 if not b.mouse or not b.movable then return end
 for _,registered in ipairs(b.dragButtons) do if registered==button then b.scripts.OnMouseDown(b,button);b.scripts.OnDragStart(b,button);return end end
end
F.SetMinimapLauncherShown(true);assert(b.shown and s.show)
click('LeftButton');assert(opened==1,'left click opens normal UI')
click('RightButton');assert(opened==2,'right click opens normal UI')
F.SetMinimapLauncherShape('round');assert(s.shape=='round' and not b.ring and b.maskApplied and b.hit[1]==5 and not b.backdrop)
assert(b.icon.mask==b.mask and b.highlight.mask==b.mask)
cursorX,cursorY=108,108;click('LeftButton');assert(opened==2,'round corner does not activate')
cursorX,cursorY=100,100;click('LeftButton');assert(opened==3)
-- Cursor is divided by effective scale, independently of minimap/button shape.
b.scale=2;cursorX,cursorY=200,200;click('LeftButton');assert(opened==4);b.scale=1
F.SetMinimapLauncherShape('square');assert(not b.maskApplied and b.icon.mask==nil and b.highlight.mask==nil and not b.backdrop and b.hit[1]==5)
cursorX,cursorY=108,108;click('LeftButton');assert(opened==5,'square corners activate')
local oldAngle=s.angle
dragStart('RightButton');assert(not b.dragging,'only registered left drag starts')
shift=false;dragStart('LeftButton');assert(b.dragging,'ordinary unmodified left drag starts')
cursorX,cursorY=200,100;b.scripts.OnUpdate(b,0.1);assert(math.abs(b.point[4]-75)<0.001 and math.abs(b.point[5])<0.001)
assert(s.angle==oldAngle,'drag stages angle until release');b.scripts.OnDragStop(b);assert(s.angle==0 and not b.dragging and not b.scripts.OnUpdate)
b.scripts.OnClick(b);assert(opened==5,'drag release does not open settings');click('LeftButton');assert(opened==6,'next real click works immediately without a suppression timer')
-- UI scaling when dragging; same ring position for both button shapes.
shift=true;Minimap.scale=2;cursorX,cursorY=200,400;dragStart('LeftButton');b.scripts.OnUpdate(b,0.1);b.scripts.OnDragStop(b);assert(math.abs(s.angle-90)<0.001);Minimap.scale=1
F.SetMinimapLauncherShape('round');local x,y=b.point[4],b.point[5];F.SetMinimapLauncherShape('square');assert(x==b.point[4] and y==b.point[5])
cursorX,cursorY=200,100;dragStart('LeftButton');assert(b.dragAngle==0);cursorX,cursorY=100,200;b.scripts.OnDragStop(b);assert(s.angle==90,'release samples the final cursor even between updates')
clock=102;combat=true;local before=opened;click('LeftButton');assert(opened==before and prints==1,'combat menu guard is independent of drag-click suppression')
assert(not F.SetMinimapLauncherShown(false) and b.shown and s.show)
assert(not F.SetMinimapLauncherShape('round') and s.shape=='square');b.scripts.OnDragStart(b);assert(not b.dragging)
combat=false;clock=102;F.SetMinimapLauncherShape('round');cursorX,cursorY=100,100;b.scripts.OnDragStart(b);cursorX,cursorY=0,100;b.scripts.OnUpdate(b,0.1)
local saved=s.angle;combat=true;F.minimapLauncherEvents.scripts.OnEvent(nil,'PLAYER_REGEN_DISABLED');assert(not b.dragging and not b.scripts.OnUpdate and s.angle==saved)
combat=false;F.minimapLauncherEvents.scripts.OnEvent(nil,'PLAYER_REGEN_ENABLED');assert(s.angle==saved)
-- Persistent controls on the main menu work for either menu skin.
local page=widget();F.AddMinimapLauncherControls(page);assert(page.minimapShow.checked and page.minimapShape.value.text=='Round')
page.minimapShow:SetChecked(false);page.minimapShow.scripts.OnClick();assert(not s.show and not b.shown)
page.minimapShape.scripts.OnClick();local menu=F.minimapShapeMenu
assert(menu.shown and menu.shield.shown and menu.point[2]==page.minimapShape and menu.point[3]=='BOTTOMLEFT' and #menu.rows==2)
assert(menu.width==216 and menu.height==56 and not menu.cancel and not menu.close,'compact anchored menu has no modal actions')
assert(menu.rows[1].caption.text=='Square' and menu.rows[2].caption.text=='Round' and menu.rows[2].selected.shown and not menu.rows[1].selected.shown)
menu.rows[1].scripts.OnClick();assert(s.shape=='square' and page.minimapShape.value.text=='Square' and not menu.shown and not menu.shield.shown,'selection closes popup')
page.minimapShape.scripts.OnClick();assert(menu.shown);page.minimapShape.scripts.OnClick();assert(not menu.shown,'click toggles chooser')
page.minimapShape.scripts.OnClick();menu.shield.scripts.OnClick();assert(not menu.shown and not menu.shield.shown,'outside click dismisses without changing preference')
page.minimapShape.scripts.OnClick();page.minimapShape:Hide();assert(not menu.shown and not menu.shield.shown,'owner hiding dismisses chooser')
page.minimapShape:Show();page.minimapShape.scripts.OnClick();menu:Hide();assert(not menu.shield.shown and UISpecialFrames[1]=='HunterToolsMinimapShapeMenu','Escape closes named popup and click shield')
page.minimapShape.scripts.OnClick();combat=true;F.minimapLauncherEvents.scripts.OnEvent(nil,'PLAYER_REGEN_DISABLED');assert(not menu.shown and not menu.shield.shown);combat=false
page.minimapShape.scripts.OnClick();local oldRoot=F.db;F.db={};menu.rows[2].scripts.OnClick();assert(s.shape=='square' and not menu.shown,'stale character root cannot change shape');F.db=oldRoot
assert(loadfile('HunterTools/MenuStyle.lua'))('test',F)
F.db.classicMenuLook=true;F.StyleMenuButton(page.minimapShape);assert(page.minimapShape.backdrop.bgFile:find('DialogBox',1,true) and page.minimapShape.menuSkin==nil,'shape face stays dark in Classic green theme')
page.minimapShape.scripts.OnClick();assert(menu.shown and menu.rows[1].selected.shown);menu.rows[2].scripts.OnClick();assert(s.shape=='round' and not menu.shown and page.minimapShape.value.text=='Round');F.db.classicMenuLook=nil
F.SetMinimapLauncherShape('square')
assert(not F.SetMinimapLauncherShape('triangle') and s.shape=='square')
-- Serialize/reload into a second addon instance, preserving both show=false and nondefault angle.
s.shape='round';s.angle=37;s.show=false;s.custom='preserve'
local function copy(v) if type(v)~='table' then return v end;local t={};for k,value in pairs(v) do t[k]=copy(value) end;return t end
local F2={db=copy(F.db)};assert(loadfile('HunterTools/MinimapLauncher.lua'))('test',F2)
local reloaded=F2.MinimapLauncherSettings();assert(reloaded~=s and not reloaded.show and reloaded.shape=='round' and reloaded.angle==37 and reloaded.custom=='preserve')
F2.minimapLauncherEvents.scripts.OnEvent(nil,'PLAYER_ENTERING_WORLD');assert(not F2.minimapLauncher.shown and F2.minimapLauncher.maskApplied)
assert(F2.db.legacy.pet=='keep' and F2.db.otherRuleset.history[3]==3)
F2.db.minimapLauncher={show=true,shape='square',angle=-15};assert(F2.MinimapLauncherSettings().angle==345 and F2.MinimapLauncherSettings().show)
F2.db.minimapLauncher={show='bad',shape='triangle',angle=0/0};local repaired=F2.MinimapLauncherSettings();assert(not repaired.show and repaired.shape=='square' and repaired.angle==225)
F2.db.minimapLauncher={show=false,shape='round',angle=math.huge};assert(F2.MinimapLauncherSettings().angle==225)
F2.db.minimapLauncher=false;assert(F2.MinimapLauncherSettings().shape=='square')
-- Root-level preference stays shared across exact character rulesets; legacy/other scope data stay intact.
local Scoped={};UnitGUID=UnitGUID or function() return nil end;UnitName=UnitName or function() return 'Tester' end;GetRealmName=GetRealmName or function() return 'Test Realm' end;assert(loadfile('HunterTools/AccountProfiles.lua'))('test',Scoped);Scoped.LoadAccountProfile=function() return HunterToolsDB end;assert(loadfile('HunterTools/Core.lua'))('test',Scoped)
Enum={GameRule={HardcoreRuleset=1,RPRuleset=2,PvPRuleset=3}}
local pvp=false;C_GameRules={IsGameRuleActive=function(id) return id==3 and pvp or false end}
UnitGUID=function() return 'Player-1-ABC' end
assert(loadfile('HunterTools/CharacterContext.lua'))('test',Scoped)
HunterToolsDB={minimapLauncher={show=true,shape='round',angle=123},knownPetAbilities={legacy=8},characterRulesetsV1={unrelated={history={9,8,7}}}}
Scoped.LoadSettings();assert(loadfile('HunterTools/MinimapLauncher.lua'))('test',Scoped)
local pref=Scoped.MinimapLauncherSettings();local key=Scoped.characterContextKey
pvp=true;Scoped.db=Scoped.BindCharacterSettings(HunterToolsDB);assert(Scoped.characterContextKey~=key and Scoped.MinimapLauncherSettings()==pref)
assert(pref.show and pref.shape=='round' and pref.angle==123 and HunterToolsDB.knownPetAbilities.legacy==8 and HunterToolsDB.characterRulesetsV1.unrelated.history[3]==7)
print('PASS: minimap hidden/Square defaults; both shapes/art/masks/hit checks; normal main UI clicks; plain and Shift left-ring drag/scaling/persistence; combat interruption/guards; frameless art; mouse/left-drag registration; controls; reload; invalid settings; shared preference and preserved legacy/other rulesets')
