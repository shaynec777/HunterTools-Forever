-- Compare actual placement with the exact installed LibDBIcon function, not a rewritten expected formula.
local F={db={minimapLauncher={show=true,shape='square',angle=121,custom='keep'},legacy={bite=8},otherRuleset={history={4,5}}}}
local combat=false;InCombatLockdown=function() return combat end
CreateFrame=function() return {RegisterEvent=function() end,SetScript=function(self,k,v) self[k]=v end} end
Minimap={width=140,height=140,scale=1}
function Minimap:GetWidth() return self.width end
function Minimap:GetHeight() return self.height end
function Minimap:GetEffectiveScale() return self.scale end
local parent=Minimap
local button={GetParent=function() return parent end,ClearAllPoints=function() end,SetPoint=function(self,...) self.point={...} end}
F.minimapLauncher=button
assert(loadfile('HunterTools/MinimapLauncher.lua'))('test',F)
local reference=assert(loadfile('tests/fixtures/LibDBIcon-position.lua'))()
local expected={SetPoint=function(self,...) self.point={...} end}
local shapes={'ROUND','SQUARE','CORNER-TOPLEFT','CORNER-TOPRIGHT','CORNER-BOTTOMLEFT','CORNER-BOTTOMRIGHT','SIDE-LEFT','SIDE-RIGHT','SIDE-TOP','SIDE-BOTTOM','TRICORNER-TOPLEFT','TRICORNER-TOPRIGHT','TRICORNER-BOTTOMLEFT','TRICORNER-BOTTOMRIGHT'}
local tested=0
for _,shape in ipairs(shapes) do
 GetMinimapShape=function() return shape end
 for _,size in ipairs({{140,140},{180,120},{200,300}}) do
  Minimap.width,Minimap.height=size[1],size[2]
  for _,scale in ipairs({0.64,1,1.5}) do
   Minimap.scale=scale
   for _,radius in ipairs({5,0,12,-5}) do
    LibStub={GetLibrary=function(self,name,silent) assert(name=='LibDBIcon-1.0' and silent==true);return {radius=radius} end}
    for _,angle in ipairs({0,17,30,45,90,120,135,180,225,270,315,359}) do
     reference(expected,angle,radius)
     for _,art in ipairs({'square','round'}) do
      F.db.minimapLauncher.shape=art;F.PositionMinimapLauncher(angle)
      for _,axis in ipairs({4,5}) do assert(math.abs(button.point[axis]-expected.point[axis])<1e-9,shape..' geometry mismatch at '..angle) end
      assert(button.point[1]=='CENTER' and button.point[2]==Minimap and button.point[3]=='CENTER')
      tested=tested+1
     end
    end
   end
  end
 end
end
Minimap.width,Minimap.height=140,140;GetMinimapShape=function() return 'ROUND' end
for _,stub in ipairs({false,{},function() error('missing library') end,{GetLibrary=function() return {radius=0/0} end},{GetLibrary=function() return {radius=10000} end},{GetLibrary=function() return {radius=-100} end}}) do
 LibStub=stub;F.PositionMinimapLauncher(0);assert(button.point[4]==75 and button.point[5]==0,'missing/invalid library radius defaults to five')
end
LibStub=function(name,silent) return {radius=8} end;F.PositionMinimapLauncher(0);assert(button.point[4]==78,'optional callable LibStub works')
LibStub=nil;GetMinimapShape=function() return 'UNKNOWN' end;F.PositionMinimapLauncher(45)
local x,y=button.point[4],button.point[5];GetMinimapShape=function() error('unavailable') end;F.PositionMinimapLauncher(45);assert(button.point[4]==x and button.point[5]==y)
local secret={};issecretvalue=function(v) return v==secret end
LibStub={GetLibrary=function() return {radius=secret} end};GetMinimapShape=function() return secret end;F.PositionMinimapLauncher(0);assert(button.point[4]==75)
issecretvalue=nil
local old=button.point;parent={};F.PositionMinimapLauncher(90);assert(button.point==old,'button-manager parent/anchors are preserved')
parent=Minimap;combat=true;F.PositionMinimapLauncher(90);assert(button.point==old);combat=false
LibStub=nil;GetMinimapShape=function() return 'ROUND' end
F.minimapLauncherEvents.OnEvent(nil,'ADDON_LOADED');assert(math.abs(button.point[4]-math.cos(math.rad(121))*75)<1e-9,'late library/minimap-shape loads refresh placement')
assert(F.db.minimapLauncher.angle==121 and F.db.minimapLauncher.show and F.db.minimapLauncher.custom=='keep' and F.db.legacy.bite==8 and F.db.otherRuleset.history[2]==5)
print('PASS: '..tested..' LibDBIcon reference comparisons across 14 map shapes, axes, angles, UI scales, radii and both icon shapes; optional library/error/secret fallbacks, manager anchors, combat, late loads and preference retention')
