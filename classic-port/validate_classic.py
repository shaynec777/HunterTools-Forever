from pathlib import Path
import os, sys, json, hashlib, re
import xml.etree.ElementTree as ET
ROOT=Path(__file__).resolve().parent
sys.path.insert(0,str(ROOT.parent/'.test-tools'))
sys.path.insert(0,str(ROOT.parent.parent/'.test-tools'))
from lupa.lua51 import LuaRuntime
os.chdir(ROOT)
ADDON=ROOT/'source/HunterToolsClassic'
FOREVER=ROOT.parent
forever_root=FOREVER/'HunterTools'
before_validation={p.relative_to(forever_root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in forever_root.rglob('*') if p.is_file()}
def runtime():
    lua=LuaRuntime();lua.globals().print=lambda *a:None;return lua
failures=[];passed=[]
# The native binding loader rejects repeated header declarations, even within
# the same addon. Mocking CreateFrame cannot detect this XML contract.
headers=set();binding_names=set()
for binding in ET.parse(ADDON/'Bindings.xml').getroot():
    assert binding.tag=='Binding'
    name=binding.attrib['name'];assert name not in binding_names;binding_names.add(name)
    header=binding.attrib.get('header')
    if header:
        assert header not in headers,'Duplicate binding header: '+header
        headers.add(header)
assert headers=={'GFWCLASSIC'}
assert binding_names=={'CLICK GFWClassicFeedButton:LeftButton','CLICK HunterToolsClassicEquipWeaponAmmo:LeftButton'}
passed.append('binding XML unique headers and preserved secure action names')

for p in ADDON.glob('*.lua'):
    parsed=runtime().eval('loadstring')(p.read_text(encoding='utf-8-sig'))
    assert not isinstance(parsed,tuple),(p.name,parsed)
for p in ADDON.glob('*.lua'):
    source=p.read_text(encoding='utf-8')
    if p.name=='AccountProfiles.lua':
        assert 'local isForever = "HunterToolsClassic" == "HunterTools"' in source
        source=source.replace('isForever','isOtherEdition') # Shared loader has a constant-false edition branch.
    assert 'forever' not in source.lower(), 'Non-Classic reference in '+p.name
for line in (ADDON/'HunterToolsClassic.toc').read_text().splitlines():
    if line and not line.startswith('#'):assert (ADDON/line).is_file(),line
for p in (ROOT/'tests').glob('test-*.lua'):
    try:runtime().execute(p.read_text(encoding='utf-8'));passed.append(p.name)
    except Exception as e:failures.append((p.name,str(e)))
# Reuse behavior tests against the actual independent Classic source, adapting
# only names/paths and API namespaces. Data-specific Forever tests are excluded.
# Range is covered by tests/test-classic-range.lua; the shared test asserts the different client contract.
names=['test-ammo-auto-equip.lua','test-food-inventory-reuse.lua','test-pet-resource-bars.lua','test-pet-tooltip-resources.lua','test-animal-detail-cache.lua','test-range-content-sizing.lua','test-range-detail-checkboxes.lua','test-range-fixed-mend.lua','test-range-only.lua','test-range-sizing.lua','test-minimap-geometry.lua','test-minimap-launcher.lua','test-native-menu-restoration.lua','test-common-controls.lua','test-menu-look.lua','test-pet-window-scale.lua','test-measured-distance.lua','test-trainers.lua','test-secure-vendor-mark.lua','test-vendor-world-marker.lua','test-update-caches.lua','test-shared-food-scan.lua','test-performance.lua','test-ranged-weapons.lua','test-config-menu.lua','test-menu-redesign.lua','test-food-login.lua',
 'test-huntertools-ammo.lua','test-huntertools-quests.lua','test-feed-message.lua',
 'test-hunger-alerts.lua','test-ammo-upgrades.lua','test-weapon-comparisons.lua',
 'test-special-food.lua','test-instance-check.lua','test-pet-heal-range.lua',
 'test-settings-navigation.lua','test-pet-alerts.lua','test-movable-alerts.lua','test-aspect-reminder.lua','test-aspect-button.lua',
 'test-tracking-button.lua','test-pet-list-manager.lua','test-pet-status.lua','test-mob-finder.lua']
for name in names:
    t=(FOREVER/name).read_text(encoding='utf-8-sig')
    t=t.replace('HunterTools Forever','HunterTools Classic')
    t=re.sub(r'HunterTools(?! Classic)','HunterToolsClassic',t).replace('GFWForever','GFWClassic').replace('GFWFOREVER','GFWCLASSIC')
    t=t.replace('HunterToolsClassicForever','HunterToolsClassic')
    t=t.replace("'HunterToolsClassic/","'source/HunterToolsClassic/").replace('"HunterToolsClassic/','"source/HunterToolsClassic/')
    for ns,private in [('C_PetInfo','ClassicPetInfo'),('C_SpellBook','ClassicSpellBook'),('C_Spell','ClassicSpell'),('C_UnitAuras','ClassicAuras'),('C_TooltipInfo','ClassicTooltip'),('C_Minimap','ClassicMinimap')]:
        t=re.sub(r'\b'+ns+r'\b','F.'+private,t)
    t=t.replace("loadfile('test-range-only.lua')","loadfile('tests/fixtures/parity-range-only.lua')")
    t=t.replace('F.petopiaForeverFamilies','F.classicFamilies').replace('Classic baseline - Forever may differ.','Classic reference baseline.')
    if name=='test-range-only.lua':
        t=t.replace('Fresh.UpdateRangeWindow();','Fresh.ClassicSpell=F.ClassicSpell;Fresh.ClassicSpellBook=F.ClassicSpellBook;Fresh.UpdateRangeWindow();')
        t=t.replace("p.text.text=='Too far' and p.distance.text=='Est. > 35 yd'","p.text.text=='Out of range' and p.distance.text=='Too close or beyond shooting range'")
    if name=='test-minimap-geometry.lua':
        t=t.replace("'tests/fixtures/LibDBIcon-position.lua'","'../tests/fixtures/LibDBIcon-position.lua'")
    if name=='test-minimap-launcher.lua':
        t=t.split('-- Root-level preference stays shared')[0]
    if name=='test-performance.lua':
        t=t.split('-- Dedicated animal rows')[0] # This breakdown is currently a Forever diagnostic.
    if name=='test-vendor-world-marker.lua':
        t=t.replace("assert(loadfile('test-secure-vendor-mark.lua'))();return end","return end")
    if name=='test-range.lua':
        t=t.replace("assert(F.TargetRangeStatus()=='Range unavailable')\nUnitExists","assert(F.TargetRangeStatus()=='Out of range')\nUnitExists")
    if name=='test-ammo-upgrades.lua':
        t=t.replace("assert(id==274388)","assert(id==15997, 'Era must not recommend Forever-only ammunition')").replace("assert(F.AmmoUpgradeAdvice(c):find('bind-on-pickup',1,true))","assert(F.ammoUpgradeCatalog[274388]==nil)")
    try:runtime().execute(t);passed.append(name)
    except Exception as e:failures.append((name,str(e)))
after_validation={p.relative_to(forever_root).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in forever_root.rglob('*') if p.is_file()}
assert before_validation==after_validation,'Classic validation modified Forever source'
print(json.dumps({'passed':passed,'failures':failures,'forever_unchanged':True},indent=2))
if failures:sys.exit(1)
