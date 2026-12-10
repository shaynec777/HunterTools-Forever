local s={autoSize=true,fixedWidth=245,fixedHeight=120,x=13,y=17,other={preserve=true}}
local combat=false
InCombatLockdown=function() return combat end
local F={RangeSettings=function() return s end}
local scripts={}
local function widget()
 local w={scripts={},width=245,height=120}
 function w:SetScript(k,v) self.scripts[k]=v end
 function w:HookScript(k,v) self.scripts[k]=v end
 function w:SetSize(a,b) self.width=a;self.height=b end
 function w:SetWidth(a) self.width=a end
 function w:SetHeight(a) self.height=a end
 function w:SetScale(v) self.scale=v end
 function w:CreateTexture() return widget() end
 setmetatable(w,{__index=function(_,key) if key:match('^[A-Z]') then return function() end end end})
 return w
end
CreateFrame=widget
local p=widget();p.content=widget();F.rangeWindow=p
F.SetRangeAutoSize=function(v) s.autoSize=v end
F.UpdateRangeWindow=function() F.ApplyRangeContentSize(p,200,100) end
assert(loadfile('HunterTools/RangeSizing.lua'))('test',F)
F.SetupRangeSizing(p);F.UpdateRangeWindow();assert(p.width==200 and p.height==100 and p.content.scale==1)
local grip=p.resizeGrip
grip.scripts.OnMouseDown(grip,'RightButton');assert(not p.rangeResizing)
combat=true;grip.scripts.OnMouseDown(grip,'LeftButton');assert(not p.rangeResizing)
combat=false;grip.scripts.OnMouseDown(grip,'LeftButton');assert(p.rangeResizing and not s.autoSize)
p.scripts.OnSizeChanged(p,600,300);assert(p.content.scale==3 and s.fixedWidth==600 and s.fixedHeight==300)
grip.scripts.OnMouseUp();assert(p.width==600 and p.height==300 and not p.rangeResizing)
F.ResetRangeSizing();assert(s.autoSize and p.content.scale==1 and s.x==13 and s.y==17 and s.other.preserve)
grip.scripts.OnMouseDown(grip,'LeftButton');combat=true;p.scripts.OnSizeChanged(p,500,500);assert(not p.rangeResizing and s.fixedWidth==245)
print('PASS: shared resize bounds, mouse buttons, proportional text/content fitting, saved dimensions, original reset and combat interruption')
