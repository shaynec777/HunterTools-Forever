local fixture=assert(loadfile('test-range-only.lua'))()
local F=fixture.F
local p=F.rangeWindow
p.GetWidth=function(self) return self.width end
p.GetHeight=function(self) return self.height end
p.petHeal.SetTextColor=function(self,r,g,b) self.color={r,g,b} end
local s=F.RangeSettings()
assert(s.autoSize and not s.showPetHealStatus,'legacy defaults preserve the previous presentation')
F.OpenRangeSettings()
local checks=F.rangeSettingsPanel.checks
local function click(c,on) c:SetChecked(on);c.scripts.OnClick() end
local state=true
F.PetHealRangeState=function() return state end
click(checks.showPetHealStatus,true)
assert(p.petHeal.shown and p.petHeal.text=='Mend Pet: In range' and p.petHeal.color[2]==1)
local width,height=p.width,p.height
state=false;F.UpdateRangeWindow()
assert(p.petHeal.text=='Mend Pet: Out of range' and p.petHeal.color[1]==1)
assert(p.width==width and p.height==height,'Mend range color/text transitions reserve the same row')
click(checks.autoSize,false)
assert(not s.autoSize and s.fixedWidth==width and s.fixedHeight==height)
UnitName=function() return string.rep('Long beast name ',30) end
F.targetRangeDetailsCache=nil;F.UpdateRangeWindow()
assert(p.width==width and p.height==height,'fixed dimensions survive changed content')
local Fresh={db=fixture.copy(F.db)}
assert(loadfile('HunterTools/Range.lua'))('test',Fresh)
local saved=Fresh.RangeSettings();assert(not saved.autoSize and saved.fixedWidth==width and saved.fixedHeight==height and saved.showPetHealStatus)
fixture.setCombat(true);click(checks.autoSize,true);click(checks.showPetHealStatus,false)
assert(not s.autoSize and s.showPetHealStatus and not checks.autoSize.checked and checks.showPetHealStatus.checked)
fixture.setCombat(false);click(checks.autoSize,true);assert(s.autoSize)
click(checks.showPetHealStatus,false);assert(not s.showPetHealStatus)
assert(F.db.legacy.bite==8 and s.x==44 and s.y==-55)
print('PASS: independent status checkbox, green/red range, stable status dimensions, fixed sizing, content changes, reload, combat guards, restore automatic sizing and legacy/position retention')

-- Exercise actual resize handlers and content fitting, rather than mocking the helper.
assert(loadfile('HunterTools/RangeSizing.lua'))('test',F)
p.content.SetScale=function(self,value) self.scale=value end
F.SetupRangeSizing(p);p.renderState=nil;F.UpdateRangeWindow()
local naturalW,naturalH=p.naturalWidth,p.naturalHeight
assert(p.content.scale==1 and naturalW and naturalH)
local grip=p.resizeGrip
fixture.setCombat(true);grip.scripts.OnMouseDown(grip,'LeftButton');assert(not p.rangeResizing)
fixture.setCombat(false);grip.scripts.OnMouseDown(grip,'LeftButton');assert(p.rangeResizing and not s.autoSize)
p.scripts.OnSizeChanged(p,600,300)
assert(s.fixedWidth==600 and s.fixedHeight==300 and p.content.scale==math.min(600/naturalW,300/naturalH))
grip.scripts.OnMouseUp();assert(not p.rangeResizing and p.width==600 and p.height==300)
local saved=fixture.copy(F.db)
assert(saved.range.fixedWidth==600 and saved.range.fixedHeight==300)
F.ResetRangeSizing();assert(s.autoSize and p.content.scale==1 and s.x==44 and s.y==-55 and F.db.legacy.bite==8)
assert(F.RangeContentScale(400,200,200,100)==2)
assert(F.RangeContentScale(100,50,200,100)==0.5)
print('PASS: real resize grip, live proportional largest-fit scale, saved dimensions, combat-start guard and original-size reset')

F.OpenRangeSettings();local panel=F.rangeSettingsPanel
assert(panel.width==460 and panel.height==600,'actual page size must match the declared layout size, even without theme helpers')
local original,reset
for _,child in ipairs(panel.children) do
 if child.text=='Restore original size & text' then original=child end
 if child.text=='Reset window position' or child.text=='Reset position' then reset=child end
end
assert(original and reset)
assert(original.point[1]=='TOP' and original.point[3]==-462)
assert(reset.point[1]=='TOP' and reset.point[3]==-500)
assert(462+24<500 and 500+26<600-25-26,'top-anchored reset actions leave separate rows above the standalone Back button')
print('PASS: range settings actual dimensions and non-overlapping reset action rows')
