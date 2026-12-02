local fixture=assert(loadfile('test-range-only.lua'))()
local F=fixture.F
UIParent:SetSize(1280,900);UIParent.GetWidth=function(self) return self.width end
F.OpenRangeDetailsSettings();local controls=F.rangeDetailsPanel;local p=F.rangeWindow
local reads=0
local function plain(text) return (text or ''):gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r','') end
for _,spec in ipairs({{p.targetName,7,16},{p.text,10,22},{p.distance,7,14},{p.petHeal,10,22},{p.petDetails,6,12}}) do
 local object,average,lineHeight=spec[1],spec[2],spec[3]
 object.GetUnboundedStringWidth=function(self) reads=reads+1;local longest=0;for line in plain(self.text):gmatch('[^\n]+') do longest=math.max(longest,#line*average) end;return longest end
 object.GetStringHeight=function(self) local count=0;for line in plain(self.text):gmatch('[^\n]+') do count=count+math.max(1,math.ceil(#line*average/math.max(1,self.width or 9999))) end;return count*lineHeight end
 object.SetWordWrap=function(self,value) self.wordWrap=value end
end
p.SetScale=function() error('content resizing must not shrink fonts') end
local rootAnchor=p.point
local function toggle(c,value) c:SetChecked(value);c.scripts.OnClick() end
for _,field in ipairs(F.rangeAnimalFields) do toggle(controls.animalChecks[field[1]],false) end
p.renderState.contentLayout=nil;toggle(controls.only,true)
assert(p.width==120 and p.height==68 and p.text.wordWrap and p.distance.wordWrap,'simple range readouts get a compact, readable box')
local narrowHeight=p.height;local before=reads;F.UpdateRangeWindow();F.UpdateRangeWindow();assert(reads==before,'unchanged content does not repeat text measurements')
toggle(controls.windowChecks.showDistance,false);assert(p.height<narrowHeight,'hidden distance collapses its row')
toggle(controls.windowChecks.showStatus,false);assert(not p.shown,'no selected content leaves no empty window')
toggle(controls.only,false);toggle(controls.windowChecks.showTargetName,false);toggle(controls.windowChecks.showPortrait,true)
assert(p.shown and p.height==66 and p.width==120,'portrait-only layout fits its 42px image')
toggle(controls.windowChecks.showPortrait,false);toggle(controls.windowChecks.showTargetName,true)
assert(p.shown and p.height==40 and p.width==120,'name-only layout removes the portrait gap')
local shortHeight=p.height
UnitName=function() return string.rep('Long target name ',35) end;F.UpdateRangeWindow()
assert(p.width==420 and p.height>shortHeight and p.targetName.width==396 and p.targetName.wordWrap,'long names wrap at the width limit')
UnitName=function() return 'Wild cat' end
local abilities=string.rep('Long ability description ',60)
F.AnimalLore=function() return 'Meat',abilities end
F.targetRangeDetailsCache=nil;toggle(controls.animalChecks.abilities,true)
assert(p.width==420 and p.petDetails.wordWrap and p.height>=-p.petDetails.point[3]+p.petDetails:GetStringHeight()+12,'long selected detail lines grow downward without clipping')
local tall=p.height
abilities='Bite Rank 2';F.targetRangeDetailsCache=nil;F.UpdateRangeWindow()
assert(p.width<420 and p.height<tall,'shorter content shrinks width and height again')
UIParent:SetSize(350,700);abilities=string.rep('Long ',100);F.targetRangeDetailsCache=nil;F.UpdateRangeWindow();assert(p.width==320,'small screens reduce the width cap')
assert(p.point==rootAnchor and F.RangeSettings().x==44 and F.RangeSettings().y==-55,'resizing does not rewrite window position')
print('PASS: content-based width/height, hidden-row collapse, no empty box, portrait/name-only layouts, native font metrics, wrapping and screen-width cap, shrink after long text, unchanged-position and cached measurements')
