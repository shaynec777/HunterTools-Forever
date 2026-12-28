for _,edition in ipairs({'Forever','Classic'}) do
 local tick,frames,strings=nil,{},{}
 local class,exists,result='MAGE',true,true
 UnitClass=function() return 'Mage',class end;UnitExists=function() return exists end
 UIParent={GetCenter=function() return 500,500 end};SlashCmdList={}
 InCombatLockdown=function() return false end;IsShiftKeyDown=function() return true end
 C_Timer={NewTicker=function(_,fn) tick=fn;return {} end}
 GetActionInfo=function(slot) if slot==2 then return 'spell',133 end end
 local info=function() return {name='Fireball',maxRange=30} end
 C_Spell={GetSpellInfo=info};C_ActionBar={IsActionInRange=function() return result end}
 local function widget()
  local w={scripts={},shown=true};frames[#frames+1]=w
  function w:SetScript(k,v) self.scripts[k]=v end
  function w:CreateTexture() return widget() end
  function w:SetSize(x,y) self.width=x;self.height=y end
  function w:GetWidth() return self.width or 330 end
  function w:GetHeight() return self.height or 100 end
  function w:SetText(v) self.value=v end
  function w:GetFont() return 'TestFont',self.fontSize or 18,'' end
  function w:SetFont(_,size) self.fontSize=size end
  function w:GetStringHeight() local _,count=(self.value or ''):gsub('\n','');return (count+1)*(self.fontSize or 18)*1.2 end
  function w:SetShown(v) self.shown=v end
  function w:IsShown() return self.shown end
  function w:Show() self.shown=true end
  function w:Hide() self.shown=false end
  function w:SetChecked(v) self.checked=v end
  function w:GetChecked() return self.checked end
  function w:CreateFontString() local f=widget();strings[#strings+1]=f;return f end
  setmetatable(w,{__index=function() return function() end end})
  return w
 end
 CreateFrame=function() local w=widget();w.TitleText=widget();w.text=widget();return w end
 local F={db={range={enabled=true}},VERSION='test',ClassicSpell={GetSpellInfo=info}}
 local path=edition=='Classic' and 'classic-port/source/HunterToolsClassic/ClassRange.lua' or 'HunterTools/ClassRange.lua'
 assert(loadfile(path))('test',F)
 assert(F.StartClassRange());assert(F.db.range.classEnabled==false and not F.classRangeWindow.shown,'fresh non-hunter defaults off');F.db.range.classEnabled=true;tick();assert(F.db.range.classAutoSize==false);F.classRangeWindow:SetSize(450,160);tick();assert(F.classRangeWindow:GetWidth()==450,'manual size must remain stable');assert(F.db.range.classEnabled and strings[2].value=='In Range |cffffd100Fireball|r')
 GetActionInfo=function(slot) if slot==2 or slot==4 then return 'spell',133 elseif slot==3 then return 'spell',116 end end
 local infos=function(id) return {name=id==116 and 'Frostbolt' or 'Fireball',maxRange=id==116 and 20 or 30} end
 F.classRangeSpellInfo=infos;F.classRangeActionCheck=function(slot) return slot~=3 end
 tick();assert(strings[2].value=='In Range |cffffd100Fireball|r','deduplicate and exclude out-of-range Frostbolt')
 F.classRangeActionCheck=function() return true end;tick();assert(strings[2].value=='In Range |cffffd100Fireball|r\nIn Range |cffffd100Frostbolt|r','list both spells');assert(strings[2]:GetStringHeight()<=120,'scaled list must fit fixed window')
 F.classRangeActionCheck=function() return result end
 result=false;tick();assert(strings[2].value=='No ranged abilities in range')
 result=nil;tick();assert(strings[2].value=='Range unavailable')
 exists=false;tick();assert(strings[2].value=='No target')
 F.db.range.classEnabled=false;tick();assert(not F.classRangeWindow.shown)
 SlashCmdList[F.classRangeSlash]();assert(F.db.range.classEnabled==false,'opening settings preserves enable choice')
 assert(F.StartClassRange() and F.db.range.classEnabled==false,'saved off survives startup');F.db.range.classEnabled=true;assert(F.StartClassRange() and F.db.range.classEnabled==true,'saved on survives startup');class='HUNTER';local count=#frames;assert(not F.StartClassRange() and #frames==count,'hunter workflow untouched')
end
print('PASS: both editions, native bool/nil range, no target, persistent toggle, menu and hunter exclusion')
