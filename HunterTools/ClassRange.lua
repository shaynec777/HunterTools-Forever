local _, F = ...
F.classRangeSpellInfo=C_Spell and C_Spell.GetSpellInfo
F.classRangeActionCheck=(C_ActionBar and C_ActionBar.IsActionInRange) or IsActionInRange
F.classRangeSlash='HUNTERTOOLSFOREVER'
local function read(fn,...)
 if type(fn)~='function' then return end
 local ok,v=pcall(fn,...)
 if ok and (not issecretvalue or not issecretvalue(v)) then return v end
end
function F.StartClassRange()
 local _,class=UnitClass('player');if class=='HUNTER' then return false end
 local s=F.db.range or {};F.db.range=s
 if s.classEnabled==nil then s.classEnabled=false end
 local window=CreateFrame('Frame',nil,UIParent,'BackdropTemplate')
 if s.classAutoSize==nil then s.classAutoSize=false end
 s.classWidth=tonumber(s.classWidth) or 330;s.classHeight=tonumber(s.classHeight) or 100
 window:SetResizable(true)
 if window.SetResizeBounds then window:SetResizeBounds(160,70,1000,800) end
 window:SetSize(s.classWidth,s.classHeight);window:SetPoint('CENTER',s.x or 0,s.y or -230)
 window:SetBackdrop({bgFile='Interface\\DialogFrame\\UI-DialogBox-Background',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=12})
 window:SetMovable(true);window:EnableMouse(true);window:RegisterForDrag('LeftButton')
 window:SetScript('OnDragStart',function(self) if IsShiftKeyDown() and not InCombatLockdown() then self:StartMoving() end end)
 window:SetScript('OnDragStop',function(self) self:StopMovingOrSizing();local x,y=self:GetCenter();local ux,uy=UIParent:GetCenter();s.x=x-ux;s.y=y-uy end)
 local title=window:CreateFontString(nil,'OVERLAY','GameFontNormal');title:SetPoint('TOP',0,-12);title:SetText('Target Range')
 local text=window:CreateFontString(nil,'OVERLAY','GameFontHighlightLarge');text:SetPoint('CENTER',0,-8)
 local fit
 local grip=CreateFrame('Button',nil,window);grip:SetSize(18,18);grip:SetPoint('BOTTOMRIGHT');grip:EnableMouse(true)
 local art=grip:CreateTexture(nil,'OVERLAY');art:SetAllPoints();art:SetTexture('Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up')
 grip:SetScript('OnMouseDown',function(_,button) if button=='LeftButton' and not InCombatLockdown() then s.classAutoSize=false;window:StartSizing('BOTTOMRIGHT') end end)
 grip:SetScript('OnMouseUp',function() window:StopMovingOrSizing();s.classWidth=window:GetWidth();s.classHeight=window:GetHeight();if fit then fit() end end)
 fit=function()
  local width=window:GetWidth();local height=window:GetHeight()
  if type(width)~='number' or type(height)~='number' then return end
  text:SetWidth(math.max(80,width-30))
  local font,_,flags=text:GetFont()
  if type(font)~='string' then return end
  for size=math.min(36,math.floor(height-40)),1,-1 do
   text:SetFont(font,size,flags)
   local measured=text:GetStringHeight()
   if type(measured)~='number' or measured<=height-40 then break end
  end
 end
 window:SetScript('OnSizeChanged',function() if fit then fit() end end)
 local function update()
  window:SetShown(s.classEnabled~=false)
  if not s.classEnabled then return end
  if read(UnitExists,'target')~=true then text:SetText('No target');text:SetTextColor(.7,.7,.7);fit();return end
  local available,seen,readable={}, {},false
  for slot=1,120 do
   local ok,kind,id=pcall(GetActionInfo,slot)
   if ok and (not issecretvalue or (not issecretvalue(kind) and not issecretvalue(id))) and kind=='spell' and type(id)=='number' then
    local info=read(F.classRangeSpellInfo,id)
    local maximum=info and read(function() return info.maxRange end)
    local name=info and read(function() return info.name end)
    if type(maximum)=='number' and maximum>5 and type(name)=='string' then
     local value=read(F.classRangeActionCheck,slot)
     if value==true or value==1 or value==false or value==0 then readable=true end
     if (value==true or value==1) and not seen[name] then
      seen[name]=true;available[#available+1]=name
     end
    end
   end
  end
  table.sort(available)
  if #available>0 then
   for i,name in ipairs(available) do available[i]='In Range |cffffd100'..name..'|r' end
   text:SetText(table.concat(available,'\n'));text:SetTextColor(.2,1,.2)
  elseif readable then text:SetText('No ranged abilities in range');text:SetTextColor(1,.5,.2)
  else text:SetText('Range unavailable');text:SetTextColor(.7,.7,.7) end
  if s.classAutoSize then window:SetSize(330,math.max(100,40+22*math.max(1,#available))) end
  fit()
 end
 local panel=CreateFrame('Frame',nil,UIParent,'BasicFrameTemplateWithInset');panel:SetSize(390,225);panel:SetPoint('CENTER');panel:Hide()
 panel.TitleText:SetText('HunterTools '..F.VERSION..' - range only')
 local check=CreateFrame('CheckButton',nil,panel,'UICheckButtonTemplate');check:SetPoint('TOPLEFT',16,-38)
 local label=check:CreateFontString(nil,'OVERLAY','GameFontHighlight');label:SetPoint('LEFT',check,'RIGHT',4,0);label:SetText('Show target range window');check:SetChecked(s.classEnabled)
 check:SetScript('OnClick',function(self) s.classEnabled=self:GetChecked() and true or false;update() end)
 local auto=CreateFrame('CheckButton',nil,panel,'UICheckButtonTemplate');auto:SetPoint('TOPLEFT',16,-72);auto:SetChecked(s.classAutoSize)
 local autoLabel=auto:CreateFontString(nil,'OVERLAY','GameFontHighlight');autoLabel:SetPoint('LEFT',auto,'RIGHT',4,0);autoLabel:SetText('Autoscale window to content')
 auto:SetScript('OnClick',function(self) s.classAutoSize=self:GetChecked() and true or false;if not s.classAutoSize then window:SetSize(s.classWidth,s.classHeight) end;update() end)
 local help=panel:CreateFontString(nil,'OVERLAY','GameFontHighlight');help:SetPoint('TOPLEFT',20,-112);help:SetWidth(350);help:SetText('Put a ranged spell or Shoot/Throw on an action bar. Lists all applicable abilities currently in range. Outside range may mean too close or too far. Shift-drag to move. Drag the bottom-right corner to resize; text fits your size. /ht opens these settings.')
 SlashCmdList[F.classRangeSlash]=function() check:SetChecked(s.classEnabled);panel:SetShown(not panel:IsShown()) end
 window:SetScript('OnMouseUp',function(_,button) if button=='RightButton' then panel:Show() end end)
 F.classRangeTicker=C_Timer.NewTicker(.5,update);F.classRangeWindow=window;update();return true
end
