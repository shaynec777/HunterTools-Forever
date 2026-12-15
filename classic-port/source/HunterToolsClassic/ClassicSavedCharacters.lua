local _,F=...
-- Era manages its own saved profiles. Never use another edition's provider bus.
function F.SavedCharactersList()
    local rows={}
    local profiles=HunterToolsClassicAccountDB and HunterToolsClassicAccountDB.profiles
    if type(profiles)~='table' then return rows end
    for _,entry in pairs(profiles) do
        if type(entry)=='table' and type(entry.guid)=='string' and F.FindOfflineAccountProfile(entry.guid)==entry then
            local name=type(entry.name)=='string' and entry.name or entry.guid
            local realm=type(entry.realm)=='string' and entry.realm or ''
            rows[#rows+1]={guid=entry.guid,label=name..(realm~='' and (' ('..realm..')') or ''),entry=entry}
        end
    end
    table.sort(rows,function(a,b) if a.label==b.label then return a.guid<b.guid end;return a.label<b.label end)
    return rows
end
function F.OpenSavedCharacters(owner,page)
    if InCombatLockdown() then return end
    local rows=F.SavedCharactersList()
    if #rows==0 then F.Print('No saved offline characters. A character must log in with this build before its profile is available.');return end
    owner=owner or F.settingsShell or UIParent
    page=math.max(1,math.min(math.ceil(#rows/8),page or 1))
    local options,entries={},{}
    for i=(page-1)*8+1,math.min(page*8,#rows) do
        local row=rows[i];entries[row.guid]=row
        options[#options+1]={row.guid,row.label}
    end
    if page>1 then options[#options+1]={'previous','Previous'} end
    if page*8<#rows then options[#options+1]={'next','Next'} end
    owner.menuChoice={title='Character - Delete saved alt',options=options,get=function() return nil end,set=function(key)
        -- CommonControls closes its chooser after invoking this callback, so
        -- defer only navigation until that close has completed.
        if key=='previous' or key=='next' then
            if C_Timer and C_Timer.After then C_Timer.After(0,function() F.OpenSavedCharacters(owner,page+(key=='next' and 1 or -1)) end) end
            return
        end
        local row=entries[key]
        if not row then return end
        F.ConfirmMenuAction('Delete saved alt',row.label..'\n\nDelete this offline character\'s HunterTools Classic profile? Other characters, legacy records and other addons are kept.',function()
            if F.DeleteOfflineAccountProfile(row.guid,row.entry) then F.Print('Deleted saved alt: '..row.label)
            else F.Print('The saved character changed. Select the record again.') end
        end,owner)
    end}
    F.OpenMenuChoice(owner)
end
