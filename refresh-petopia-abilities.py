from pathlib import Path
import re,json,html,sys,hashlib,datetime
root=Path(__file__).resolve().parent;sys.path.insert(0,str(root.parent/'.test-tools'))
from lupa.lua51 import LuaRuntime
cache=root/'reference-data/petopia-refresh'
def plain(s):return ' '.join(html.unescape(re.sub('<[^>]*>',' ',s)).split())
def py(v):
 if hasattr(v,'items'):
  d={k:py(x) for k,x in v.items()}
  if d and set(d)==set(range(1,len(d)+1)):return [d[i] for i in range(1,len(d)+1)]
  return d
 return v
def lua(v):
 if v is None:return 'nil'
 if isinstance(v,bool):return str(v).lower()
 if isinstance(v,str):return json.dumps(v,ensure_ascii=False)
 if isinstance(v,(int,float)):return str(v)
 if isinstance(v,list):return '{'+','.join(lua(x) for x in v)+'}'
 return '{'+','.join('['+lua(k)+']='+lua(x) for k,x in v.items())+'}'
def load(path):
 l=LuaRuntime();f=l.table();l.execute('return function(...) '+path.read_text(encoding='utf-8-sig')+' end')('HunterTools',f);return py(f)
reports=[]
for ed,folder in [('forever','HunterTools'),('classic','classic-port/source/HunterToolsClassic')]:
 dest=root/folder;s=(cache/(ed+'.html')).read_text();groups={};teachers={};creatures={}
 if ed=='forever':
  for b in re.findall(r"<table\b[^>]*id='ability_table_[^']+'[^>]*>(.*?)</table>",s,re.S):
   nm=re.search(r"colspan='3'>([^<]+)",b);lv=re.search(r'Usable at pet level (\d+)',b);sp=re.search(r'/forever/spell=(\d+)',b)
   assert nm and sp, b[:1200]
   match=re.fullmatch(r'(.+?) (\d+)',plain(nm[1]));assert match
   name,r=match[1],int(match[2]);animals=[]
   for tr in re.findall(r"<tr class='petstats[^']*'>(.*?)</tr>",b,re.S):
    npc=re.search(r'/forever/npc=(\d+)[^\']*\'>(.*?)</a>',tr,re.S)
    cells={k:plain(v) for k,v in re.findall(r"<td class='(family|level|zone)'>(.*?)</td>",tr,re.S)}
    assert npc and len(cells)==3
    animals.append(dict(id=int(npc[1]),name=plain(npc[2]),family=cells['family'],levels=cells['level'],zone=cells['zone'],reference='Petopia Forever'))
   groups.setdefault(name.lower(),dict(key=name.lower(),name=name,ranks=[]))['ranks'].append(dict(rank=r,spellID=int(sp[1]),petLevel=int(lv[1]) if lv else None,animals=animals,classicSource='t' if 'Learned from trainers' in plain(b) or 'learned from trainers' in plain(b) else 'w'))
 else:
  heads=list(re.finditer(r"class='abilityrankname classic'>(.*?)</span>: Pet Level (\d+)",s,re.S));old=load(dest/'PetBrowserData.lua')['petBrowserAbilities'];ids={(g['key'],r['rank']):r.get('spellID') for g in old for r in g['ranks']}
  for i,h in enumerate(heads):
   m=re.fullmatch(r'(.+?) (\d+)',plain(h[1]));assert m;name,r=m[1],int(m[2]);b=s[h.end():heads[i+1].start() if i+1<len(heads) else len(s)];animals=[]
   for a in re.finditer(r"class='npclink classic' href='https://classic.wowhead.com/npc=(\d+)'>(.*?)</a>\s*\((.*?)\)</li>",b,re.S):
    bits=plain(a[3]).split(', ',2);assert len(bits)==3
    animals.append(dict(id=int(a[1]),name=plain(a[2]),family=bits[0],levels=bits[1],zone=bits[2],reference='Petopia Classic'))
   entry=dict(rank=r,petLevel=int(h[2]),animals=animals,classicSource='t' if 'Can be learned from trainers' in b else 'w');sid=ids.get((name.lower(),r));
   if sid:entry['spellID']=sid
   groups.setdefault(name.lower(),dict(key=name.lower(),name=name,ranks=[]))['ranks'].append(entry)
 assert len(groups)>=21
 for key,g in groups.items():
  g['ranks'].sort(key=lambda x:x['rank']);assert len({r['rank'] for r in g['ranks']})==len(g['ranks'])
  for r in g['ranks']:
   teachers.setdefault(key,{})[r['rank']]=r['animals']
   for a in r['animals']:
    c=creatures.setdefault(a['id'],dict(name=a['name'],family=a['family'],zone=a['zone'],source='https://www.wow-petopia.com/'+ed+'/abilities.php',abilityRanks={}))
    c['abilityRanks'][key]=dict(name=g['name'],rank=r['rank'],petLevel=r['petLevel'],reference='Petopia '+ed.title())
    nums=re.fullmatch(r'(\d+)(?:-(\d+))?',a['levels'])
    if nums:c.update(minLevel=int(nums[1]),maxLevel=int(nums[2] or nums[1]))
 for c in creatures.values():c['abilities']='; '.join(f"{a['name']} {a['rank']} (pet level {a['petLevel']})" for a in c['abilityRanks'].values());c['abilityReference']='Petopia '+ed.title()
 abilities=sorted(groups.values(),key=lambda g:g['name'])
 (dest/'PetBrowserData.lua').write_text('local _,F=...\n-- Factual edition-specific Petopia ability ranks and teaching animals; refreshed '+str(datetime.date.today())+'.\nF.petBrowserAbilities='+lua(abilities)+'\n',encoding='utf-8')
 if ed=='forever':
  path=dest/'PetopiaForeverData.lua';data=load(path);data['petopiaForeverTeachers']=teachers;data['petopiaForeverDate']=str(datetime.date.today())
  for c in data['petopiaForeverCreatures'].values():
   for k in ['abilities','abilityRanks','abilityReference']:c.pop(k,None)
  for id,c in creatures.items():data['petopiaForeverCreatures'].setdefault(id,{}).update(c)
  path.write_text('local _,F=...\n-- Petopia Forever; teaching data refreshed independently of Classic.\n'+'\n'.join('F.'+k+'='+lua(v) for k,v in data.items())+'\n',encoding='utf-8')
 else:
  path=dest/'PetDatabase.lua';data=load(path);data['petCreatureDB']=creatures;data['petDatabaseSource']='Petopia Classic ability reference';path.write_text('local _,F=...\n-- Petopia Classic teaching animals; Classic edition only.\n'+'\n'.join('F.'+k+'='+lua(v) for k,v in data.items())+'\n',encoding='utf-8')
 reports.append(dict(edition=ed,abilities=len(groups),ranks=sum(len(g['ranks']) for g in abilities),teachingLinks=sum(len(r['animals']) for g in abilities for r in g['ranks']),creatures=len(creatures),source='https://www.wow-petopia.com/'+ed+'/abilities.php',sha256=hashlib.sha256(s.encode()).hexdigest()))
(cache/'coverage.json').write_text(json.dumps(reports,indent=2));print(json.dumps(reports,indent=2))

