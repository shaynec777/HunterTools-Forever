from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parent.parent/'.test-tools'))
from lupa.lua51 import LuaRuntime

for name, version in (("HunterTools", "3.2.65"), ("HunterToolsClassic", "3.2.65")):
    root = Path(__file__).resolve().parent / ("HunterTools" if name == "HunterTools" else "classic-port/source/HunterToolsClassic")
    lua = LuaRuntime()
    addon = lua.table()
    g = lua.globals()
    g.guid = "Player-999-0001"
    g.UnitGUID = lua.eval("function() return guid end")
    g.UnitName = lua.eval("function() return 'Tester' end")
    g.GetRealmName = lua.eval("function() return 'Example' end")
    addon.CharacterContextIdentity = lua.eval("function() return 'rules:000:' .. guid end")
    g[name + "DB"] = lua.eval("{foodOrder='high', nested={value=7}, characterRulesetsV1={['rules:000:Player-999-0001']={ammoVendors={12}}, ['rules:100:Player-999-0001']={ammoVendors={13}}}}")
    loader = lua.eval("function(code, name, addon) assert(loadstring(code))(name, addon) end")
    loader((root / "AccountProfiles.lua").read_text(), name, addon)
    load = addon.LoadAccountProfile
    first = load()
    assert first.foodOrder == "high"
    first.nested.value = 8
    assert g[name + "DB"].nested.value == 7
    assert load().nested.value == 8
    if name == "HunterTools":
        assert first.characterRulesetsV1["rules:000:Player-999-0001"].ammoVendors[1] == 12
        assert first.characterRulesetsV1["rules:100:Player-999-0001"] is None
    assert addon.FindOfflineAccountProfile(g.guid) is None
    g.guid = "Player-999-0002"
    g[name + "DB"] = None
    load().foodOrder = "low"
    entry, key = addon.FindOfflineAccountProfile("Player-999-0001")
    assert not addon.DeleteOfflineAccountProfile("Player-999-0001", lua.table())
    assert addon.DeleteOfflineAccountProfile("Player-999-0001", entry)
    assert addon.FindOfflineAccountProfile("Player-999-0001") is None
    assert load().foodOrder == "low"
    g.guid = "Player-999-0001"
    g[name + "DB"] = lua.eval("{foodOrder='high'}")
    assert load().foodOrder is None
    for file in root.rglob("*.lua"):
        lua.compile(file.read_text(encoding="utf-8-sig"))
    assert f"## Version: {version}" in (root / ("HunterToolsForever.toc" if name == "HunterTools" else "HunterToolsClassic.toc")).read_text()
    print(f"{name} {version}: Lua syntax, migration, reload, active protection, exact deletion, and no resurrection passed")
