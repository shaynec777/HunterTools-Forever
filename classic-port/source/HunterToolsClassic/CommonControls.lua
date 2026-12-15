local _,F=...
-- Presentation helpers only: values and action scopes remain owned by callers.
function F.BindMenuChoice(button,title,options,get,set,refresh)
    if not button.GetScript then return end
    local original=button:GetScript('OnClick')
    if type(original)~='function' then return end
    button:HookScript('OnHide',function() if F.menuChoicePopup and F.menuChoicePopup.owner==button then F.menuChoicePopup:Hide() end end)
    button.menuChoice={title=title,options=options,get=get,set=set,refresh=refresh}
    button:HookScript('OnEnter',function()
        if F.MenuUsesClassicLook() or not GameTooltip then return end
        GameTooltip:SetOwner(button,'ANCHOR_RIGHT');GameTooltip:SetText(title)
        for _,option in ipairs(options) do if option[1]==get() then GameTooltip:AddLine('Current: '..option[2],1,1,1,true) end end
        GameTooltip:AddLine('Click to choose.',1,1,1,true);GameTooltip:Show()
    end)
    button:HookScript('OnLeave',function() if GameTooltip then GameTooltip:Hide() end end)
    button:SetScript('OnClick',function(self,...)
        if F.MenuUsesClassicLook() then return original(self,...) end
        if InCombatLockdown() then return end
        F.OpenMenuChoice(button)
    end)
end
function F.OpenMenuChoice(owner)
    if InCombatLockdown() or not owner.menuChoice then return end
    local spec=owner.menuChoice
    local p=F.menuChoicePopup
    if not p then
        p=CreateFrame('Frame','HunterToolsClassicMenuChoice',UIParent,'BackdropTemplate');F.menuChoicePopup=p
        p:SetFrameStrata('FULLSCREEN_DIALOG');p:SetClampedToScreen(true)
        local close=CreateFrame('Button',nil,p,'UIPanelCloseButton');close:SetPoint('TOPRIGHT',-4,-4)
        p.title=F.MenuText(p,'',12,-12,280,'GameFontNormal');p.rows={}
        local cancel=CreateFrame('Button',nil,p,'UIPanelButtonTemplate');cancel:SetSize(120,24);cancel:SetPoint('BOTTOM',0,12);cancel:SetText('Close');cancel:SetScript('OnClick',function() p:Hide() end)
        table.insert(UISpecialFrames,'HunterToolsClassicMenuChoice')
        p:RegisterEvent('PLAYER_REGEN_DISABLED');p:SetScript('OnEvent',function() p:Hide() end)
    end
    p.owner=owner;p.spec=spec;p.root=F.db;p.context=F.characterContextKey;p.title:SetText(spec.title)
    for i,option in ipairs(spec.options) do
        local row=p.rows[i]
        if not row then
            row=CreateFrame('CheckButton',nil,p,'UICheckButtonTemplate');row:SetSize(24,24);p.rows[i]=row
            row:SetPoint('TOPLEFT',12,-36-(i-1)*24)
            row.label=F.MenuText(row,'',30,-7,245)
            row:SetScript('OnClick',function(self)
                if InCombatLockdown() or p.root~=F.db or p.context~=F.characterContextKey then p:Hide();return end
                local current=p.spec;current.set(self.value)
                if current.refresh then current.refresh() end
                p:Hide()
            end)
        end
        row.value=option[1];row.label:SetText(option[2]);row:SetChecked(spec.get()==option[1]);row:Show()
    end
    for i=#spec.options+1,#p.rows do p.rows[i]:Hide() end
    p:ClearAllPoints();p:SetPoint('TOPLEFT',owner,'BOTTOMLEFT',0,-8)
    F.FinishMenu(p,310,84+#spec.options*24);p:SetSize(310,84+#spec.options*24);p:Show()
end
function F.ConfirmMenuAction(title,message,action,owner)
    if InCombatLockdown() then return end
    local p=F.menuConfirmPopup
    if not p then
        p=CreateFrame('Frame','HunterToolsClassicMenuConfirm',UIParent,'BackdropTemplate');F.menuConfirmPopup=p
        p:SetSize(470,220);p:SetPoint('CENTER');p:SetFrameStrata('FULLSCREEN_DIALOG');p:SetClampedToScreen(true)
        p.title=F.MenuText(p,'',12,-12,430,'GameFontNormalLarge')
        p.message=F.MenuText(p,'',12,-48,446);p.message:SetHeight(110)
        local close=CreateFrame('Button',nil,p,'UIPanelCloseButton');close:SetPoint('TOPRIGHT',-4,-4)
        p.cancel=CreateFrame('Button',nil,p,'UIPanelButtonTemplate');p.cancel:SetSize(180,24);p.cancel:SetPoint('BOTTOMLEFT',12,12);p.cancel:SetText('Cancel');p.cancel:SetScript('OnClick',function() p.action=nil;p:Hide() end)
        p.delete=CreateFrame('Button',nil,p,'UIPanelButtonTemplate');p.delete:SetSize(180,24);p.delete:SetPoint('BOTTOMRIGHT',-12,12);p.delete:SetText('Delete')
        p.delete:SetScript('OnClick',function()
            if InCombatLockdown() then return end
            if p.root~=F.db or p.context~=F.characterContextKey then p.action=nil;p:Hide();F.Print('Character context changed. Select the record again.');return end
            local action=p.action;p.action=nil;p:Hide();if action then action() end
        end)
        table.insert(UISpecialFrames,'HunterToolsClassicMenuConfirm')
        p:RegisterEvent('PLAYER_REGEN_DISABLED');p:SetScript('OnEvent',function() p.action=nil;p:Hide() end)
        p:HookScript('OnHide',function() p.action=nil end)
    end
    if owner and not owner.menuConfirmHooked then
        owner.menuConfirmHooked=true;owner:HookScript('OnHide',function() if F.menuConfirmPopup and F.menuConfirmPopup.owner==owner then F.menuConfirmPopup:Hide() end end)
    end
    p.owner=owner;p.root=F.db;p.context=F.characterContextKey;p.action=action;p.title:SetText(title);p.message:SetText(message)
    F.FinishMenu(p,470,220);p:Show()
end
