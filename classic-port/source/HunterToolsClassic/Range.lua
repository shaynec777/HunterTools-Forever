local _,F=...
local function safe(v) return not issecretvalue or not issecretvalue(v) end
function F.RangeSettings()
    if type(F.db.range)~='table' then F.db.range={} end
    local s=F.db.range
    if type(s.measuredDistance)~='boolean' then s.measuredDistance=false end
    if type(s.enabled)~='boolean' then s.enabled=true end
    if type(s.rangeOnly)~='boolean' then s.rangeOnly=false end
    for _,key in ipairs({'showTargetName','showPortrait','showStatus','showDistance'}) do if type(s[key])~='boolean' then s[key]=true end end
    for _,key in ipairs({'showPetAbilities','showPetDiet'}) do if type(s[key])~='boolean' then s[key]=true end end
    if type(s.showPetHealRange)~='boolean' then s.showPetHealRange=true end
    if type(s.showPetHealStatus)~='boolean' then s.showPetHealStatus=false end
    if type(s.autoSize)~='boolean' then s.autoSize=true end
    for key,default in pairs({fixedWidth=245,fixedHeight=120}) do
        if type(s[key])~='number' or s[key]~=s[key] or s[key]<36 or s[key]>2000 then s[key]=default end
    end
    for key,default in pairs({x=0,y=-230}) do
        if type(s[key])~='number' or s[key]~=s[key] or math.abs(s[key])>10000 then s[key]=default end
    end
    return s
end
function F.SetRangeOnly(value)
    if InCombatLockdown() then return false end
    F.RangeSettings().rangeOnly=value==true
    F.targetRangeDetailsCache=nil
    if F.rangeDetailsPanel then F.rangeDetailsPanel.only:SetChecked(F.RangeSettings().rangeOnly) end
    if F.rangeSettingsPanel and F.rangeSettingsPanel.checks.rangeOnly then F.rangeSettingsPanel.checks.rangeOnly:SetChecked(F.RangeSettings().rangeOnly) end
    if F.animalSettingsPanel and F.animalSettingsPanel.rangeOnly then F.animalSettingsPanel.rangeOnly:SetChecked(F.RangeSettings().rangeOnly) end
    F.UpdateRangeWindow()
    return true
end
-- No timing clock, protected-call wrapper or per-call labels while profiling is off.
local function timed(label,fn,...)
    if F.IsPerformanceTestActive and F.IsPerformanceTestActive() then return F.PerformanceCallback(label,fn,...) end
    return fn(...)
end
local function ui(label,object,method,...)
    if F.IsPerformanceTestActive and F.IsPerformanceTestActive() then
        return F.PerformanceCallback('range native: '..label,object[method],object,...)
    end
    return object[method](object,...)
end
local function query(fn,...)
    if type(fn)~='function' then return end
    local ok,value
    if F.IsPerformanceTestActive and F.IsPerformanceTestActive() then
        local label='query'
        if fn==UnitGUID then label='UnitGUID'
        elseif fn==GetTime then label='GetTime'
        elseif fn==UnitExists then label='UnitExists'
        elseif fn==UnitCanAttack then label='UnitCanAttack'
        elseif fn==UnitIsDeadOrGhost then label='UnitIsDeadOrGhost'
        elseif fn==CheckInteractDistance then label='CheckInteractDistance'
        elseif F.ClassicSpell and fn==F.ClassicSpell.GetSpellInfo then label='GetSpellInfo'
        elseif F.ClassicSpell and fn==F.ClassicSpell.IsSpellInRange then label='IsSpellInRange'
        elseif F.ClassicSpellBook and fn==F.ClassicSpellBook.IsSpellKnown then label='IsSpellKnown'
        elseif fn==debugprofilestop then label='debugprofilestop' end
        ok,value=pcall(F.PerformanceCallback,'range native: '..label,fn,...)
    else ok,value=pcall(fn,...) end
    if ok and safe(value) then return value end
end
-- Cache learned/static spell data, never the live attack/heal range result.
function F.RangeSpellInfo()
    local now=query(GetTime)
    local cache=F.rangeSpellInfoCache
    if type(now)=='number' and cache and now>=cache.at and now-cache.at<5 then return cache.info end
    local info=query(F.ClassicSpell and F.ClassicSpell.GetSpellInfo,75)
    if type(now)=='number' then F.rangeSpellInfoCache={at=now,info=info} end
    return info
end
function F.InvalidateRangeData(event,unit)
    if not event or event=='PLAYER_ENTERING_WORLD' or event=='SPELLS_CHANGED'
        or (event=='UNIT_AURA' and unit=='player') then
        F.rangeSpellInfoCache=nil;F.mendPetRangeAt=nil
    end
    if not event or not event:match('^UNIT_') or unit=='target'
        or (event=='UNIT_SPELLCAST_SUCCEEDED' and unit=='player') then F.targetRangeDetailsCache=nil end
end
function F.RangeTargetDetails(guid)
    if F.RangeSettings().rangeOnly then F.targetRangeDetailsCache=nil;return end
    if not F.TargetPetDetails then return end
    if InCombatLockdown() then F.targetRangeDetailsCache=nil;return end
    local now=query(GetTime)
    if type(guid)~='string' or type(now)~='number' or not F.AnimalSettings then return F.TargetPetDetails() end
    local settings=F.AnimalSettings().target
    local signature={}
    for _,key in ipairs({'enabled','info','role','abilities','diet','food','location','abilityReference',
        'learned','familyTraining','dietReference','beastReference','baseline'}) do
        signature[#signature+1]=key..'='..tostring(settings[key])
    end
    if type(settings.linesV1)=='table' then for _,field in ipairs(F.rangeAnimalFields) do signature[#signature+1]=field[1]..'='..tostring(settings.linesV1[field[1]]) end end
    signature=table.concat(signature,';')
    local c=F.targetRangeDetailsCache
    if c and c.guid==guid and c.settings==signature and now>=c.at and now-c.at<2 then return c.text end
    local text=F.TargetPetDetails()
    F.targetRangeDetailsCache={guid=guid,settings=signature,at=now,text=text}
    return text
end
local function interactRange(index)
    -- Era blocks this API in combat even for hostile targets.
    if InCombatLockdown and InCombatLockdown() then return end
    return query(CheckInteractDistance,'target',index)
end
-- Classic Era hunter Mend Pet ranks; native range checks include applicable modifiers.
local mendRanks={136,3111,3661,3662,13542,13543,13544}
function F.PetHealRangeState()
    if query(UnitExists,'pet')~=true then return end
    local dead=query(UnitIsDeadOrGhost,'pet')
    if dead~=false then return end
    local now=query(GetTime)
    if not InCombatLockdown() and (type(now)~='number' or not F.mendPetRangeAt or now<F.mendPetRangeAt or now-F.mendPetRangeAt>=5) then
        F.mendPetRangeAt=now
        F.mendPetRangeSpell=nil
        for _,id in ipairs(mendRanks) do
            if query(F.ClassicSpellBook and F.ClassicSpellBook.IsSpellKnown,id)==true then F.mendPetRangeSpell=id end
        end
    end
    local id=F.mendPetRangeSpell
    if not id then return end
    local inRange
    if F.ClassicSpell and F.ClassicSpell.IsSpellInRange then inRange=query(F.ClassicSpell.IsSpellInRange,id,'pet')
    elseif IsSpellInRange then
        local name=query(F.ClassicSpell and F.ClassicSpell.GetSpellName,id)
        if type(name)=='string' then inRange=query(IsSpellInRange,name,'pet') end
    end
    if inRange==false or inRange==0 then return false end
    if inRange==true or inRange==1 then return true end
    -- Missing/secret results never establish either range state.
end
function F.PetHealRangeWarning(ignoreDisplaySetting)
    if not ignoreDisplaySetting and not F.RangeSettings().showPetHealRange then return end
    if F.PetHealRangeState()==false then return 'Pet too far to heal (Mend Pet)' end
end
function F.SetRangeAutoSize(value)
    if InCombatLockdown() then return false end
    local s=F.RangeSettings();local p=F.rangeWindow
    if not value and s.autoSize and p then
        local w=p.GetWidth and p:GetWidth();local h=p.GetHeight and p:GetHeight()
        if safe(w) and type(w)=='number' and w>=120 and w<=2000 then s.fixedWidth=w end
        if safe(h) and type(h)=='number' and h>=36 and h<=2000 then s.fixedHeight=h end
    end
    s.autoSize=value==true;F.UpdateRangeWindow();return true
end
-- Keep false (out of range) distinct from nil (this check cannot answer).
local function rangeResult(value)
    if value==true or value==1 then return true end
    if value==false or value==0 then return false end
end
function F.ClassicTargetShotRange()
    local result=rangeResult(query(F.ClassicSpell and F.ClassicSpell.IsSpellInRange,75,'target'))
    if result~=nil then return result end
    local name=query(F.ClassicSpell and F.ClassicSpell.GetSpellName,75)
    if type(name)=='string' then
        result=rangeResult(query(IsSpellInRange,name,'target'))
        if result~=nil then return result end
    end
    -- Auto Shot's action slot can expose a range result when the spell API does not.
    if GetActionInfo and IsActionInRange then
        for slot=1,120 do
            local ok,kind,id=pcall(GetActionInfo,slot)
            if ok and kind=='spell' and id==75 then
                result=rangeResult(query(IsActionInRange,slot))
                if result~=nil then return result end
            end
        end
    end
    -- These shots share Era Auto Shot's min/max range and range talent modifiers.
    for _,id in ipairs({3044,1978,5116}) do
        if query(F.ClassicSpellBook and F.ClassicSpellBook.IsSpellKnown,id)==true then
            result=rangeResult(query(F.ClassicSpell and F.ClassicSpell.IsSpellInRange,id,'target'))
            if result~=nil then return result end
        end
    end
end
-- Auto Shot metadata can contain invalid bounds (observed min=35/max=0).
-- Use a learned shot's validated bounds rather than guessing or swapping fields.
function F.ClassicShotRangeInfo()
    local api=F.ClassicSpell
    for _,id in ipairs({75,3044,1978,5116}) do
        if id==75 or query(F.ClassicSpellBook and F.ClassicSpellBook.IsSpellKnown,id)==true then
            local info=query(api and api.GetSpellInfo,id)
            if safe(info) and type(info)=='table' then
                local low,high=info.minRange,info.maxRange
                if safe(low) and safe(high) and type(low)=='number' and type(high)=='number'
                    and low>=0 and high>low and high>=28 then return info,id end
            end
        end
    end
end
function F.DebugClassicRange()
    if InCombatLockdown() then F.Print('Run rangedebug outside combat.');return end
    local info=query(F.ClassicSpell and F.ClassicSpell.GetSpellInfo,75)
    F.Print('Auto Shot: range='..tostring(query(F.ClassicSpell and F.ClassicSpell.IsSpellInRange,75,'target'))..
        '; min='..tostring(type(info)=='table' and info.minRange)..'; max='..tostring(type(info)=='table' and info.maxRange))
    local bounds,source=F.ClassicShotRangeInfo()
    F.Print('Shooting bounds: source='..tostring(source)..'; min='..tostring(bounds and bounds.minRange)..'; max='..tostring(bounds and bounds.maxRange))
    F.Print('Interact follow='..tostring(interactRange(4))..
        '; legacy='..tostring(query(IsSpellInRange,query(F.ClassicSpell and F.ClassicSpell.GetSpellName,75),'target'))..
        '; resolved='..tostring(F.ClassicTargetShotRange()))
end
function F.TargetRangeStatus()
    F.rangeNonEnemy=false
    if not UnitExists('target') then return 'No target',0.7,0.7,0.7 end
    local enemy=UnitCanAttack('player','target')
    local dead=UnitIsDeadOrGhost('target')
    if not safe(enemy) or not safe(dead) then return 'Range unavailable',0.7,0.7,0.7 end
    F.rangeNonEnemy=not enemy or dead
    -- A corpse/friendly unit is not a valid test of shooting eligibility.
    if F.rangeNonEnemy then return 'Range uncertain',0.7,0.7,0.7 end
    local ranged=F.ClassicTargetShotRange()
    if not safe(ranged) then return 'Range unavailable',0.7,0.7,0.7 end
    if ranged==true or ranged==1 then return 'In range',0.2,1,0.3 end
    if ranged~=false and ranged~=0 then
        if F.rangeNonEnemy then
            local low,high=F.NonEnemyDistanceBand()
            local info=F.ClassicShotRangeInfo()
            local minimum=info and info.minRange
            local maximum=info and info.maxRange
            if safe(minimum) and safe(maximum) and type(minimum)=='number' and type(maximum)=='number' then
                if high and high<minimum then return 'Too close',1,0.3,0.15 end
                if low and low>maximum then return 'Too far',1,0.8,0.2 end
                if low and high and low>=minimum and high<=maximum then return 'In range',0.2,1,0.3 end
            end
            return 'Range uncertain',0.7,0.7,0.7
        end
        return 'Range unavailable',0.7,0.7,0.7
    end
    -- Follow-distance is inside Auto Shot's normal maximum range, so a failed
    -- ranged check inside that distance means the target is too close.
    local info=F.ClassicShotRangeInfo()
    local maximum=info and info.maxRange
    local near=interactRange(4)
    if not safe(near) then return 'Out of range',1,0.8,0.2 end
    -- Era Auto Shot's base maximum exceeds follow distance. Its malformed
    -- metadata must not suppress a valid live shot/follow classification.
    -- If valid metadata explicitly contradicts that relationship, stay uncertain.
    if maximum and (not safe(maximum) or maximum<28) then return 'Out of range',1,0.8,0.2 end
    if near==true or near==1 then return 'Too close',1,0.3,0.15 end
    if near==false or near==0 then return 'Too far',1,0.8,0.2 end
    return 'Out of range',1,0.8,0.2
end
function F.NonEnemyDistanceBand()
    local close=interactRange(3)
    local near=interactRange(4)
    if not safe(close) or not safe(near) then return nil end
    if close==true or close==1 then return 0,10 end
    if near==true or near==1 then return (close==false or close==0) and 10 or 0,28 end
    if near==false or near==0 then return 28,nil end
end
local function finiteNumber(value)
    return safe(value) and type(value)=='number' and value==value and math.abs(value)<math.huge
end
-- Bounded per-query diagnostics are character data; no target names/positions are saved.
local function distanceQuery(label,fn,now,...)
    local runtime=F.distanceRuntime
    if now<(runtime.slowUntil[label] or 0) then return nil end
    local start=query(debugprofilestop)
    local ok,a,b,c,d=pcall(timed,'range native: '..label,fn,...)
    local finish=query(debugprofilestop)
    local cost=finiteNumber(start) and finiteNumber(finish) and math.max(0,finish-start) or 0
    local logs=F.db.distanceQueryDiagnostics
    if type(logs)~='table' or logs.version~=1 then logs={version=1};F.db.distanceQueryDiagnostics=logs end
    local row=logs[label]
    if type(row)~='table' then row={count=0,total=0,max=0,errors=0,unavailable=0,slow=0};logs[label]=row end
    row.count=row.count+1;row.total=row.total+cost;row.max=math.max(row.max,cost)
    if not ok then row.errors=row.errors+1 end
    if cost>=2 then
        row.slow=row.slow+1;runtime.slowUntil[label]=now+60
        return nil,nil,nil,nil,true
    end
    if ok then return a,b,c,d end
end
local function unavailable(label)
    local row=F.db.distanceQueryDiagnostics and F.db.distanceQueryDiagnostics[label]
    if row then row.unavailable=row.unavailable+1 end
end
function F.MeasuredTargetDistance()
    if not F.RangeSettings().measuredDistance or query(UnitExists,'target')~=true then
        F.distanceRuntime=nil;return
    end
    local now=query(GetTime)
    if not finiteNumber(now) then return end
    local guid=query(UnitGUID,'target')
    -- Without a stable public identity, cached measurements cannot safely be reused.
    if type(guid)~='string' then return end
    local r=F.distanceRuntime
    if not r or now<r.at then r={at=now,slowUntil={}};F.distanceRuntime=r end
    if r.guid~=guid then r.guid=guid;r.value=nil;r.nextAt=nil;r.squaredAt=nil;r.positionAt=nil end
    if r.nextAt and now<r.nextAt then return r.value end
    r.at=now;r.nextAt=now+1;r.value=nil
    if type(UnitDistanceSquared)=='function' and now>=(r.squaredAt or 0) then
        local squared,checked,_,__,slow=distanceQuery('UnitDistanceSquared:target',UnitDistanceSquared,now,'target')
        if slow then return end
        if safe(checked) and checked==true and finiteNumber(squared) and squared>=0 then
            r.value=math.sqrt(squared);return r.value
        end
        unavailable('UnitDistanceSquared:target');r.squaredAt=now+5
    end
    if type(UnitPosition)~='function' or now<(r.positionAt or 0) then return end
    local function position(unit)
        local x,y,z,map,slow=distanceQuery('UnitPosition:'..unit,UnitPosition,now,unit)
        if finiteNumber(x) and finiteNumber(y) and finiteNumber(z) and finiteNumber(map)
            and not (x==0 and y==0 and z==0) then return x,y,z,map end
        if not slow then unavailable('UnitPosition:'..unit) end
    end
    -- Avoid querying player coordinates when the target exposes no coordinates.
    local tx,ty,tz,tm=position('target')
    if not tx then r.positionAt=now+5;return end
    local px,py,pz,pm=position('player')
    if px and pm==tm then
        local squared=(px-tx)^2+(py-ty)^2+(pz-tz)^2
        if finiteNumber(squared) then r.value=math.sqrt(squared);return r.value end
    end
    r.positionAt=now+5
end
function F.DistanceQueryReport()
    local logs=F.db.distanceQueryDiagnostics
    F.Print('Distance query timings (cumulative; milliseconds). Slow queries pause for 60 seconds.')
    for _,label in ipairs({'UnitDistanceSquared:target','UnitPosition:target','UnitPosition:player'}) do
        local r=type(logs)=='table' and logs[label]
        if type(r)=='table' then F.Print(('%s: %d calls; %.3f ms total; %.3f ms max; %d unavailable; %d errors; %d slow'):format(label,r.count,r.total,r.max,r.unavailable,r.errors,r.slow)) end
    end
end
function F.TargetDistanceEstimate(status)
    local measured=F.MeasuredTargetDistance()
    if measured then return ('Measured: %.1f yd'):format(measured) end
    if status=='Out of range' then return 'Too close or beyond shooting range' end
    if F.rangeNonEnemy and status~='No target' and status~='Range unavailable' then
        local low,high=F.NonEnemyDistanceBand()
        if low and high then return ('Est. %g-%g yd'):format(low,high) end
        if low then return ('Est. > %g yd'):format(low) end
        return 'Distance unavailable'
    end
    if status~='In range' and status~='Too close' and status~='Too far' then
        return 'Distance unavailable'
    end
    local info=F.ClassicShotRangeInfo()
    if not safe(info) or type(info)~='table' then return 'Distance unavailable' end
    local minimum,maximum=info.minRange,info.maxRange
    if not safe(minimum) or not safe(maximum) or type(minimum)~='number'
        or type(maximum)~='number' or minimum<0 or maximum<=minimum then
        return 'Distance unavailable'
    end
    if status=='Too close' then
        if minimum==0 then return 'Distance unavailable' end
        return ('Est. < %g yd'):format(minimum)
    elseif status=='Too far' then
        return ('Est. > %g yd'):format(maximum)
    end
    return ('Est. %g-%g yd'):format(minimum,maximum)
end

local function renderPortrait(p,cache,changed,exists,guid,name,now)
    local portraitKey=exists and (guid or name) or false
    local portraitChanged=changed('portrait',portraitKey)
    if exists and SetPortraitTexture then
        if portraitChanged or (type(now)=='number' and (not cache.portraitAt or now<cache.portraitAt or now-cache.portraitAt>=5)) then
            timed('range native: SetPortraitTexture',SetPortraitTexture,p.portrait,'target');cache.portraitAt=type(now)=='number' and now or nil
        end
        if portraitChanged then ui('portrait.Show',p.portrait,'Show') end
    elseif portraitChanged then ui('portrait.Hide',p.portrait,'Hide') end
    return exists and SetPortraitTexture~=nil and true or false
end
local function renderDetails(p,cache,changed,details,heal,identity,portrait,status,distance,text,distanceText)
    if changed('heal',heal) then
        ui('petHeal.SetText',p.petHeal,'SetText',heal or '');ui('petHeal.SetShown',p.petHeal,'SetShown',heal~=nil)
    end
    if changed('details',details) then
        ui('petDetails.SetText',p.petDetails,'SetText',details or '');ui('petDetails.SetShown',p.petDetails,'SetShown',details~=nil)
    end
    local settings=F.RangeSettings()
    local screen=UIParent and UIParent.GetWidth and UIParent:GetWidth()
    local maxWidth=safe(screen) and type(screen)=='number' and math.min(420,math.max(120,screen-30)) or 420
    local name=identity and cache.name and cache.name.value or ''
    local signature=table.concat({tostring(identity),tostring(portrait),tostring(status),tostring(distance),name,
        status and text or '',distance and distanceText or '',heal or '',details or '',tostring(maxWidth),tostring(settings.autoSize),tostring(settings.fixedWidth),tostring(settings.fixedHeight)},'\n')
    if not changed('contentLayout',signature) then return end
    local function width(key,object,value,average)
        local valueWidth=ui(key..'.GetUnboundedStringWidth',object,'GetUnboundedStringWidth')
        if safe(valueWidth) and type(valueWidth)=='number' and valueWidth==valueWidth and valueWidth>=0 and valueWidth<100000 then return valueWidth end
        local longest=0
        for line in (value or ''):gsub('|c%x%x%x%x%x%x%x%x',''):gsub('|r',''):gmatch('[^\n]+') do longest=math.max(longest,#line) end
        return longest*average
    end
    local header=math.max(identity and width('targetName',p.targetName,name,7) or 0,status and width('status',p.text,text,10) or 0)
    local desired=math.max(120,header+24+(portrait and 52 or 0),
        distance and width('distance',p.distance,distanceText,7)+24 or 0,
        heal and (settings.showPetHealStatus and 280 or width('petHeal',p.petHeal,heal,10))+24 or 0,
        details and width('petDetails',p.petDetails,details,7)+24 or 0)
    local w=math.ceil(math.min(maxWidth,desired))
    local function height(key,object,minimum)
        local h=ui(key..'.GetStringHeight',object,'GetStringHeight')
        return safe(h) and type(h)=='number' and h==h and h>=0 and h<100000 and math.max(minimum,h) or minimum
    end
    local function position(key,object,anchor,x,y,available,align)
        ui(key..'.SetWidth',object,'SetWidth',available);ui(key..'.SetWordWrap',object,'SetWordWrap',true)
        ui(key..'.SetJustifyH',object,'SetJustifyH',align or 'LEFT');ui(key..'.ClearAllPoints',object,'ClearAllPoints')
        ui(key..'.SetPoint',object,'SetPoint',anchor,x,-y)
    end
    local y,headerHeight=12,0;local left=portrait and 64 or 12
    if portrait then ui('portrait.ClearAllPoints',p.portrait,'ClearAllPoints');ui('portrait.SetPoint',p.portrait,'SetPoint','TOPLEFT',12,-12) end
    if identity then
        position('targetName',p.targetName,'TOPLEFT',left,y,w-left-12)
        headerHeight=height('targetName',p.targetName,16)
    end
    if status then
        if identity then headerHeight=headerHeight+4 end
        position('status',p.text,(identity or portrait) and 'TOPLEFT' or 'TOP',(identity or portrait) and left or 0,y+headerHeight,w-left-12,(identity or portrait) and 'LEFT' or 'CENTER')
        headerHeight=headerHeight+height('status',p.text,22)
    end
    if portrait then headerHeight=math.max(42,headerHeight) end
    y=y+headerHeight
    local function row(key,object,minimum,align)
        if y>12 then y=y+8 end
        position(key,object,align=='CENTER' and 'TOP' or 'TOPLEFT',align=='CENTER' and 0 or 12,y,w-24,align)
        local h=height(key,object,minimum);y=y+h;return h
    end
    if distance then row('distance',p.distance,14,'CENTER') end
    if heal then row('petHeal',p.petHeal,22,'CENTER') end
    if details then row('petDetails',p.petDetails,14) end
    local h=math.ceil(math.max(36,y+12))
    if F.ApplyRangeContentSize then F.ApplyRangeContentSize(p,w,h)
    else ui('window.SetWidth',p,'SetWidth',settings.autoSize and w or settings.fixedWidth);ui('window.SetHeight',p,'SetHeight',settings.autoSize and h or settings.fixedHeight) end
end
local function renderStatus(p,cache,changed,muted,heal,text,r,g,b,distance,visible)
    if changed('muted',muted) then
        ui('portrait.SetDesaturated',p.portrait,'SetDesaturated',muted)
        ui('targetName.SetTextColor',p.targetName,'SetTextColor',muted and 0.7 or 1,muted and 0.7 or 0.82,muted and 0.7 or 0)
        ui('distance.SetTextColor',p.distance,'SetTextColor',muted and 0.65 or 1,muted and 0.65 or 1,muted and 0.65 or 1)
    end
    local alpha=(muted and not heal) and 0.65 or 1
    if changed('alpha',alpha) then ui('window.SetAlpha',p,'SetAlpha',alpha) end
    if changed('distance',distance) then ui('distance.SetText',p.distance,'SetText',distance) end
    if changed('text',text) then ui('status.SetText',p.text,'SetText',text) end
    local red,green,blue=muted and 0.7 or r,muted and 0.7 or g,muted and 0.7 or b
    if changed('color',table.concat({red,green,blue},':')) then ui('status.SetTextColor',p.text,'SetTextColor',red,green,blue) end
    if visible then ui('window.Show',p,'Show') else ui('window.Hide',p,'Hide') end
end
function F.UpdateRangeWindow()
    local s=F.RangeSettings()
    local _,class=timed('range native: UnitClass',UnitClass,'player')
    if class~='HUNTER' or not s.enabled then
        if F.rangeWindow then ui('window.Hide',F.rangeWindow,'Hide') end
        return
    end
    if not F.rangeWindow then
        if InCombatLockdown() then return end
        local p=CreateFrame('Frame','HunterToolsClassicRange',UIParent,'BackdropTemplate'); F.rangeWindow=p
        p:SetSize(245,94); p:SetPoint('CENTER',UIParent,'CENTER',s.x,s.y)
        p.content=CreateFrame('Frame',nil,p);p.content:SetPoint('CENTER',p,'CENTER');p.content:SetSize(245,94)
        p:SetMovable(true); p:EnableMouse(true); p:SetClampedToScreen(true); p:RegisterForDrag('LeftButton')
        p:SetBackdrop({bgFile='Interface\\DialogFrame\\UI-DialogBox-Background',edgeFile='Interface\\Tooltips\\UI-Tooltip-Border',edgeSize=12})
        p.portrait=p.content:CreateTexture(nil,'ARTWORK')
        p.portrait:SetSize(42,42); p.portrait:SetPoint('TOPLEFT',10,-10)
        p.targetName=p.content:CreateFontString(nil,'OVERLAY','GameFontNormal')
        p.targetName:SetPoint('TOPLEFT',p.content,'TOPLEFT',60,-15); p.targetName:SetWidth(175)
        p.targetName:SetJustifyH('LEFT'); p.targetName:SetWordWrap(false)
        p.text=p.content:CreateFontString(nil,'OVERLAY','GameFontNormalLarge'); p.text:SetPoint('TOPLEFT',60,-37)
        p.distance=p.content:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall'); p.distance:SetPoint('TOP',0,-69)
        p.petHeal=p.content:CreateFontString(nil,'OVERLAY','GameFontNormalLarge');p.petHeal:SetPoint('TOP',0,-91);p.petHeal:SetWidth(221);p.petHeal:SetJustifyH('CENTER');p.petHeal:SetTextColor(1,0.2,0.15)
        p.petDetails=p.content:CreateFontString(nil,'OVERLAY','GameFontHighlightSmall'); p.petDetails:SetPoint('TOPLEFT',12,-96); p.petDetails:SetWidth(221); p.petDetails:SetJustifyH('LEFT')
        p:SetScript('OnDragStart',function() if IsShiftKeyDown() and not InCombatLockdown() then p:StartMoving() end end)
        p:SetScript('OnDragStop',function()
            p:StopMovingOrSizing()
            local x,y=p:GetCenter(); local px,py=UIParent:GetCenter()
            s.x,s.y=x-px,y-py
        end)
        p:SetScript('OnMouseUp',function(_,button)
            if button=='RightButton' then F.OpenConfig() end
        end)
        p:SetScript('OnEnter',function()
            GameTooltip:SetOwner(p,'ANCHOR_RIGHT'); GameTooltip:SetText('Hunter range')
            GameTooltip:AddLine('Drag the bottom-right corner to resize and fit text. Right-click: settings. Shift + left-drag to move outside combat. /ht range toggles this window.',1,1,1,true)
            GameTooltip:AddLine('Checks Auto Shot range; does not check line of sight, ammunition, or cooldowns.',0.7,0.7,0.7,true)
            GameTooltip:AddLine('Pet warning uses Mend Pet range. Line of sight and healing resources are not checked.',0.7,0.7,0.7,true);GameTooltip:Show()
        end)
        p:SetScript('OnLeave',function() GameTooltip:Hide() end)
        if F.SetupRangeSizing then F.SetupRangeSizing(p) end
    end
    local p=F.rangeWindow
    if type(p.renderState)~='table' then p.renderState={} end
    local cache=p.renderState
    local function changed(key,value)
        local old=cache[key]
        if not old or old.value~=value then cache[key]={value=value};return true end
        return false
    end
    local rangeOnly=s.rangeOnly==true
    local identity=(not rangeOnly and s.showTargetName) and true or false
    local portrait=(not rangeOnly and s.showPortrait) and true or false
    local modeChanged=changed('rangeOnly',rangeOnly)
    local identityChanged=changed('identityLayout',tostring(identity)..':'..tostring(portrait))
    if modeChanged or identityChanged then
        ui('targetName.SetShown',p.targetName,'SetShown',identity)
        ui('portrait.Hide',p.portrait,'Hide');cache.portrait=nil;cache.portraitAt=nil
    end
    local details;local portraitVisible=false
    if rangeOnly then F.targetRangeDetailsCache=nil
    else
        local exists=timed('range native: UnitExists',UnitExists,'target')
        local name=(identity or portrait) and exists and timed('range native: UnitName',UnitName,'target')
        if not safe(name) or type(name)~='string' then name=exists and 'Target' or 'No target' end
        if changed('name',name) then ui('targetName.SetText',p.targetName,'SetText',name) end
        local guid=query(UnitGUID,'target')
        local now=query(GetTime)
        if portrait then portraitVisible=timed('range render: portrait',renderPortrait,p,cache,changed,exists,guid,name,now) end
        details=F.RangeTargetDetails(guid)
    end
    local heal,hr,hg,hb
    if s.showPetHealStatus then
        local state=F.PetHealRangeState()
        if state==true then heal='Mend Pet: In range';hr,hg,hb=0.2,1,0.3
        elseif state==false then heal='Mend Pet: Out of range';hr,hg,hb=1,0.2,0.15
        elseif query(UnitExists,'pet')==true and query(UnitIsDeadOrGhost,'pet')==false then
            heal='Mend Pet: Range unknown';hr,hg,hb=0.7,0.7,0.7
        end
    else heal=F.PetHealRangeWarning();hr,hg,hb=1,0.2,0.15 end
    if heal and changed('healColor',table.concat({hr,hg,hb},':')) then ui('petHeal.SetTextColor',p.petHeal,'SetTextColor',hr,hg,hb) end
    local text,r,g,b=F.TargetRangeStatus()
    local muted=F.rangeNonEnemy and true or false
    local distance=s.showDistance and F.TargetDistanceEstimate(text) or ''
    if changed('showStatus',s.showStatus) then ui('status.SetShown',p.text,'SetShown',s.showStatus) end
    if changed('showDistance',s.showDistance) then ui('distance.SetShown',p.distance,'SetShown',s.showDistance) end
    local visible=identity or portraitVisible or s.showStatus or s.showDistance or details~=nil or heal~=nil
    timed('range render: status/visibility',renderStatus,p,cache,changed,muted,heal,text,r,g,b,distance,visible)
    timed('range render: details/layout',renderDetails,p,cache,changed,details,heal,identity,portraitVisible,s.showStatus,s.showDistance,text,distance)
end

