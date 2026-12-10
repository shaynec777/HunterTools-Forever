local _,F=...
-- Resize only the range display; preference/data scopes are unchanged.
function F.RangeContentScale(width,height,naturalWidth,naturalHeight)
    return math.min(width/math.max(1,naturalWidth),height/math.max(1,naturalHeight))
end
function F.ApplyRangeContentSize(p,width,height)
    p.naturalWidth,p.naturalHeight=width,height
    local s=F.RangeSettings()
    p.content:SetSize(width,height)
    p.content:SetScale(s.autoSize and 1 or F.RangeContentScale(s.fixedWidth,s.fixedHeight,width,height))
    p:SetWidth(s.autoSize and width or s.fixedWidth)
    p:SetHeight(s.autoSize and height or s.fixedHeight)
end
function F.ResetRangeSizing()
    if InCombatLockdown() then return false end
    local s=F.RangeSettings();s.autoSize=true;s.fixedWidth=245;s.fixedHeight=120
    if F.rangeWindow then F.rangeWindow.renderState=nil end
    F.UpdateRangeWindow();return true
end
function F.SetupRangeSizing(p)
    p:SetResizable(true)
    if p.SetResizeBounds then p:SetResizeBounds(120,60,1200,1000)
    else if p.SetMinResize then p:SetMinResize(120,60) end;if p.SetMaxResize then p:SetMaxResize(1200,1000) end end
    local grip=CreateFrame('Button',nil,p);p.resizeGrip=grip
    grip:SetSize(18,18);grip:SetPoint('BOTTOMRIGHT',-2,2)
    local art=grip:CreateTexture(nil,'OVERLAY');art:SetAllPoints();art:SetTexture('Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up')
    local function stop()
        if not p.rangeResizing then return end
        p.rangeResizing=nil;p:StopMovingOrSizing();p.renderState=nil;F.UpdateRangeWindow()
    end
    grip:SetScript('OnMouseDown',function(_,button)
        if button~='LeftButton' or InCombatLockdown() then return end
        F.SetRangeAutoSize(false);p.rangeResizing=true;p:StartSizing('BOTTOMRIGHT')
    end)
    grip:SetScript('OnMouseUp',stop)
    p:HookScript('OnHide',function() if p.rangeResizing then p.rangeResizing=nil;p:StopMovingOrSizing() end end)
    p:SetScript('OnSizeChanged',function(_,w,h)
        if not p.rangeResizing then return end
        if InCombatLockdown() then p.rangeResizing=nil;p:StopMovingOrSizing();return end
        if type(w)~='number' or type(h)~='number' or w~=w or h~=h then return end
        local s=F.RangeSettings();s.fixedWidth=math.max(120,math.min(1200,w));s.fixedHeight=math.max(60,math.min(1000,h))
        if p.naturalWidth and p.naturalHeight then p.content:SetScale(F.RangeContentScale(s.fixedWidth,s.fixedHeight,p.naturalWidth,p.naturalHeight)) end
    end)
end
