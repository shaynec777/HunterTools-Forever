local addonName,F=...
local controls={}
local function number(v)
    return (not issecretvalue or not issecretvalue(v)) and type(v)=='number' and v==v and math.abs(v)<100000
end
function F.MinimapLauncherSettings()
    if not F.db then return end
    if type(F.db.minimapLauncher)~='table' then F.db.minimapLauncher={} end
    local s=F.db.minimapLauncher
    if type(s.show)~='boolean' then s.show=false end
    if s.shape~='round' and s.shape~='square' then s.shape='square' end
    if not number(s.angle) then s.angle=225 end
    s.angle=s.angle%360
    return s
end
local function refreshControls()
    local s=F.MinimapLauncherSettings();if not s then return end
    for _,parent in ipairs(controls) do
        parent.minimapShow:SetChecked(s.show)
        parent.minimapShape.value:SetText(s.shape=='round' and 'Round' or 'Square')
    end
end
-- LibDBIcon-1.0 minor 52 (installed Dejunk copy): per-axis radii and quadrant clipping.
local mapQuadrants={
    ROUND={true,true,true,true},SQUARE={false,false,false,false},
    ['CORNER-TOPLEFT']={false,false,false,true},['CORNER-TOPRIGHT']={false,false,true,false},
    ['CORNER-BOTTOMLEFT']={false,true,false,false},['CORNER-BOTTOMRIGHT']={true,false,false,false},
    ['SIDE-LEFT']={false,true,false,true},['SIDE-RIGHT']={true,false,true,false},
    ['SIDE-TOP']={false,false,true,true},['SIDE-BOTTOM']={true,true,false,false},
    ['TRICORNER-TOPLEFT']={false,true,true,true},['TRICORNER-TOPRIGHT']={true,false,true,true},
    ['TRICORNER-BOTTOMLEFT']={true,true,false,true},['TRICORNER-BOTTOMRIGHT']={true,true,true,false},
}
local function libraryRadius(width,height)
    local ok,lib
    if type(LibStub)=='table' and type(LibStub.GetLibrary)=='function' then ok,lib=pcall(LibStub.GetLibrary,LibStub,'LibDBIcon-1.0',true)
    elseif type(LibStub)=='function' then ok,lib=pcall(LibStub,'LibDBIcon-1.0',true) end
    local r=ok and type(lib)=='table' and rawget(lib,'radius')
    if number(r) and math.abs(r)<=1000 and width/2+r>0 and height/2+r>0 then return r end
    return 5
end
function F.PositionMinimapLauncher(angle)
    local b=F.minimapLauncher;if not b or InCombatLockdown() or b:GetParent()~=Minimap then return end
    local s=F.MinimapLauncherSettings();if not s then return end
    local width,height=Minimap:GetWidth(),Minimap:GetHeight()
    if not number(width) or width<=0 then width=140 end
    if not number(height) or height<=0 then height=140 end
    local r=libraryRadius(width,height);local w,h=width/2+r,height/2+r
    local radians=math.rad(number(angle) and angle or s.angle)
    local x,y,q=math.cos(radians),math.sin(radians),1
    if x<0 then q=q+1 end;if y>0 then q=q+2 end
    local shape='ROUND'
    if type(GetMinimapShape)=='function' then
        local ok,value=pcall(GetMinimapShape)
        if ok and (not issecretvalue or not issecretvalue(value)) and type(value)=='string' and mapQuadrants[value] then shape=value end
    end
    if mapQuadrants[shape][q] then x,y=x*w,y*h
    else
        x=math.max(-w,math.min(x*(math.sqrt(2*w*w)-10),w))
        y=math.max(-h,math.min(y*(math.sqrt(2*h*h)-10),h))
    end
    b:ClearAllPoints();b:SetPoint('CENTER',Minimap,'CENTER',x,y)
end
local function inside(b)
    local s=F.MinimapLauncherSettings();if not s or s.shape=='square' then return true end
    local x,y=GetCursorPosition();local cx,cy=b:GetCenter();local scale=b:GetEffectiveScale()
    if not number(x) or not number(y) or not number(cx) or not number(cy) or not number(scale) or scale<=0 then return false end
    return (x/scale-cx)^2+(y/scale-cy)^2<=10^2
end
local function cursorAngle()
    local x,y=GetCursorPosition();local cx,cy=Minimap:GetCenter();local scale=Minimap:GetEffectiveScale()
    if not number(x) or not number(y) or not number(cx) or not number(cy) or not number(scale) or scale<=0 then return end
    x,y=x/scale-cx,y/scale-cy
    if x==0 and y==0 then return end
    local radians
    if math.atan2 then radians=math.atan2(y,x)
    elseif x==0 then radians=y>0 and math.pi/2 or -math.pi/2
    else radians=math.atan(y/x);if x<0 then radians=radians+math.pi end end
    return math.deg(radians)%360
end
local function stopDrag(b,save)
    b:SetScript('OnUpdate',nil)
    if not b.dragging then return end
    if save and not InCombatLockdown() then
        local angle=cursorAngle();if angle then b.dragAngle=angle end
        if number(b.dragAngle) then F.MinimapLauncherSettings().angle=b.dragAngle end
    end
    b.dragging=nil;b.dragAngle=nil
    F.PositionMinimapLauncher()
end
function F.UpdateMinimapLauncher()
    if InCombatLockdown() then return end
    local s=F.MinimapLauncherSettings();if not s or not Minimap then return end
    local b=F.minimapLauncher
    if not b then
        b=CreateFrame('Button','HunterToolsClassicMinimapLauncher',Minimap);F.minimapLauncher=b
        b:SetSize(30,30);b:EnableMouse(true);b:SetMovable(true);b:SetFrameStrata('MEDIUM');b:SetFrameLevel(Minimap:GetFrameLevel()+8)
        b:RegisterForClicks('LeftButtonUp','RightButtonUp');b:RegisterForDrag('LeftButton')
        b.icon=b:CreateTexture(nil,'ARTWORK');b.icon:SetTexture('Interface\\AddOns\\HunterToolsClassic\\Artwork\\HunterToolsClassicLogo')
        b.icon:SetSize(20,20);b.icon:SetPoint('CENTER')
        b.highlight=b:CreateTexture(nil,'HIGHLIGHT');b.highlight:SetAllPoints(b.icon);b.highlight:SetColorTexture(1,1,1,0.18)
        if b.CreateMaskTexture and b.icon.AddMaskTexture then
            b.mask=b:CreateMaskTexture();b.mask:SetTexture('Interface\\CHARACTERFRAME\\TempPortraitAlphaMask','CLAMPTOBLACKADDITIVE','CLAMPTOBLACKADDITIVE');b.mask:SetAllPoints(b.icon)
        end
        b:SetHitRectInsets(5,5,5,5)
        b:SetScript('OnMouseDown',function(self) self.suppressClick=nil end)
        b:SetScript('OnClick',function(self)
            if self.dragging or self.suppressClick or not inside(self) then return end
            if InCombatLockdown() then F.Print('Open HunterToolsClassic after combat.');return end
            F.OpenConfig()
        end)
        b:SetScript('OnDragStart',function(self,button)
            if button and button~='LeftButton' then return end
            if InCombatLockdown() or not inside(self) then return end
            self.suppressClick=true
            if self:GetParent()~=Minimap then return end
            self.dragging=true
            if GameTooltip then GameTooltip:Hide() end
            self:SetScript('OnUpdate',function()
                if InCombatLockdown() then stopDrag(self,false);return end
                local angle=cursorAngle();if angle then self.dragAngle=angle;F.PositionMinimapLauncher(angle) end
            end)
            local angle=cursorAngle();if angle then self.dragAngle=angle;F.PositionMinimapLauncher(angle) end
        end)
        b:SetScript('OnDragStop',function(self) stopDrag(self,true) end)
        b:SetScript('OnHide',function(self) stopDrag(self,true);if GameTooltip then GameTooltip:Hide() end end)
        b:SetScript('OnEnter',function(self)
            if not GameTooltip or self.dragging then return end
            GameTooltip:SetOwner(self,'ANCHOR_LEFT');GameTooltip:SetText('HunterTools Classic')
            GameTooltip:AddLine('Click: open settings. Left-drag: move around the minimap.',1,1,1,true)
            GameTooltip:AddLine('Visibility and Square/Round shape are saved in the main menu.',1,1,1,true);GameTooltip:Show()
        end)
        b:SetScript('OnLeave',function() if GameTooltip then GameTooltip:Hide() end end)
    end
    if b.dragging then stopDrag(b,true) end
    local round=s.shape=='round'
    if b.mask then
        if round and not b.maskApplied then b.icon:AddMaskTexture(b.mask);b.highlight:AddMaskTexture(b.mask);b.maskApplied=true
        elseif not round and b.maskApplied then b.icon:RemoveMaskTexture(b.mask);b.highlight:RemoveMaskTexture(b.mask);b.maskApplied=nil end
    end
    F.PositionMinimapLauncher();b:SetShown(s.show);refreshControls()
end
function F.SetMinimapLauncherShown(value)
    if InCombatLockdown() then refreshControls();return false end
    local s=F.MinimapLauncherSettings();if not s then return false end
    s.show=value==true;F.UpdateMinimapLauncher();return true
end
function F.SetMinimapLauncherShape(value)
    if InCombatLockdown() or (value~='square' and value~='round') then return false end
    local s=F.MinimapLauncherSettings();if not s then return false end
    s.shape=value;F.UpdateMinimapLauncher();return true
end
function F.HideMinimapShapeMenu()
    if F.minimapShapeMenu then F.minimapShapeMenu:Hide() end
end
function F.OpenMinimapShapeMenu(owner)
    if InCombatLockdown() then return end
    local p=F.minimapShapeMenu
    if p and p:IsShown() and p.owner==owner then p:Hide();return end
    if not p then
        local shield=CreateFrame('Button',nil,UIParent);shield:SetAllPoints(UIParent);shield:SetFrameStrata('FULLSCREEN_DIALOG');shield:SetFrameLevel(100);shield:EnableMouse(true)
        shield:RegisterForClicks('LeftButtonUp','RightButtonUp');shield:SetScript('OnClick',F.HideMinimapShapeMenu);shield:Hide()
        p=CreateFrame('Frame','HunterToolsClassicMinimapShapeMenu',UIParent,'BackdropTemplate');F.minimapShapeMenu=p;p.shield=shield
        p:SetSize(216,56);p:SetClampedToScreen(true);p:SetFrameStrata('FULLSCREEN_DIALOG');p:SetFrameLevel(101);p:EnableMouse(true)
        p:SetBackdrop({bgFile='Interface\\DialogFrame\\UI-DialogBox-Background',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=12,insets={left=3,right=3,top=3,bottom=3}})
        p:SetBackdropColor(0.12,0.12,0.12,1);p.rows={}
        for i,shape in ipairs({'square','round'}) do
            local key=shape
            local row=CreateFrame('Button',nil,p);row:SetSize(208,24);row:SetPoint('TOPLEFT',4,-4-(i-1)*24);p.rows[i]=row;row.shape=key;row.menuKeepNative=true;row:EnableMouse(true);row:RegisterForClicks('LeftButtonUp')
            row.selected=row:CreateTexture(nil,'ARTWORK');row.selected:SetTexture('Interface\\Buttons\\UI-CheckBox-Check');row.selected:SetSize(16,16);row.selected:SetPoint('LEFT',2,0)
            row.caption=F.MenuText(row,i==1 and 'Square' or 'Round',24,-6,170)
            row:SetHighlightTexture('Interface\\Buttons\\WHITE8X8');row:GetHighlightTexture():SetVertexColor(1,0.82,0,0.25)
            row:SetScript('OnClick',function()
                local valid=not InCombatLockdown() and p.root==F.db and p.context==F.characterContextKey
                p:Hide();if valid then F.SetMinimapLauncherShape(key) end
            end)
        end
        p:SetScript('OnHide',function() shield:Hide() end)
        table.insert(UISpecialFrames,'HunterToolsClassicMinimapShapeMenu')
    end
    p.owner=owner;p.root=F.db;p.context=F.characterContextKey
    local s=F.MinimapLauncherSettings();if not s then return end
    for _,row in ipairs(p.rows) do row.selected:SetShown(row.shape==s.shape) end
    local own,base=owner:GetEffectiveScale(),UIParent:GetEffectiveScale()
    if number(own) and number(base) and base>0 then p:SetScale(own/base) end
    p:ClearAllPoints();p:SetPoint('TOPLEFT',owner,'BOTTOMLEFT',0,-4);p.shield:Show();p:Show()
end
function F.AddMinimapLauncherControls(parent)
    local c=CreateFrame('CheckButton',nil,parent,'UICheckButtonTemplate');c:SetSize(24,24);c:SetPoint('TOPLEFT',24,-660)
    F.MenuText(c,'Show minimap button',30,-7,180)
    parent.minimapShow=c;c:SetScript('OnClick',function() F.SetMinimapLauncherShown(c:GetChecked() and true or false) end)
    F.MenuText(parent,'Minimap button shape',27,-692,210)
    local choice=CreateFrame('Button',nil,parent,'BackdropTemplate');choice.menuKeepNative=true;choice:EnableMouse(true);choice:RegisterForClicks('LeftButtonUp');choice:SetSize(216,24);choice:SetPoint('TOPLEFT',24,-714);parent.minimapShape=choice
    choice:SetBackdrop({bgFile='Interface\\DialogFrame\\UI-DialogBox-Background',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=12,insets={left=3,right=3,top=3,bottom=3}})
    choice:SetBackdropColor(0.12,0.12,0.12,1);choice.value=F.MenuText(choice,'',8,-6,176)
    choice.arrow=choice:CreateTexture(nil,'ARTWORK');choice.arrow:SetTexture('Interface\\ChatFrame\\UI-ChatIcon-ScrollDown-Up');choice.arrow:SetSize(16,16);choice.arrow:SetPoint('RIGHT',-6,0)
    choice:SetScript('OnClick',function() F.OpenMinimapShapeMenu(choice) end)
    choice:HookScript('OnHide',function() if F.minimapShapeMenu and F.minimapShapeMenu.owner==choice then F.HideMinimapShapeMenu() end end)
    controls[#controls+1]=parent;parent:HookScript('OnShow',refreshControls);refreshControls()
end
local events=CreateFrame('Frame')
for _,event in ipairs({'PLAYER_LOGIN','PLAYER_ENTERING_WORLD','PLAYER_REGEN_ENABLED','PLAYER_REGEN_DISABLED','ADDON_LOADED','MINIMAP_UPDATE_ZOOM','DISPLAY_SIZE_CHANGED'}) do events:RegisterEvent(event) end
events:SetScript('OnEvent',function(_,event)
    if event=='ADDON_LOADED' or event=='MINIMAP_UPDATE_ZOOM' or event=='DISPLAY_SIZE_CHANGED' then
        F.PositionMinimapLauncher(F.minimapLauncher and F.minimapLauncher.dragAngle);return
    end
    if event=='PLAYER_REGEN_DISABLED' then F.HideMinimapShapeMenu();if F.minimapLauncher then stopDrag(F.minimapLauncher,false) end;return end
    F.UpdateMinimapLauncher()
end)
F.minimapLauncherEvents=events
