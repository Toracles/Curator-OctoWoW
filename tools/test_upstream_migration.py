"""Old OctoWoW save -> isolated new candidate, using synthetic data only."""
from pathlib import Path
import re,sys
repo=Path(__file__).resolve().parents[1];sys.path.insert(0,str(repo/".test-runtime"))
from lupa.lua51 import LuaRuntime
setup=re.findall(r'lua.execute\(r"""(.*?)"""\)',(repo/"tools/verify_full_port.py").read_text(encoding="utf-8"),re.S)[0]
def engine(root,save=None):
 lua=LuaRuntime();lua.execute(setup)
 for line in (root/"Curator.toc").read_text(encoding="utf-8").splitlines():
  if line.endswith(".lua"):lua.execute((root/line.replace("\\","/")).read_text(encoding="utf-8"))
 if save is not None:lua.globals().CuratorOctoFullDB=lua.table_from(save,recursive=True)
 assert lua.globals().traceEvent("ADDON_LOADED","Curator")==""
 assert lua.globals().traceEvent("PLAYER_LOGIN")==""
 return lua
old=engine(repo/"full-port-work/upgrade-1.15.7/ours")
old.execute('''
local n=CuratorOctoFull
local c=n.SeriesByKey("elwynn").list[1]
n.Collection:Add(c);n.Collection:Add(c,"holo")
n.AddPacks(c.series,7,true)
n.Rubies:Gain(1234,"admin")
n.Cases:Add("paladin1",3);n.Cases:MoveKeys("paladin1",4)
n.db.migrationSentinel={value="preserve",receipt=123}
assert(traceEvent("PLAYER_LOGOUT")=="")
''')
def plain(t):
 if hasattr(t,"items"):return {k:plain(v) for k,v in t.items()}
 return t
saved=plain(old.globals().CuratorOctoFullDB)
new=engine(repo/"curator-test",saved)
new.execute('''
local n=CuratorOctoFull
local c=n.SeriesByKey("elwynn").list[1]
assert(n.Collection:Entry(c).n==2)
assert(n.Packs(c.series)==7)
assert(n.Rubies:Balance()==1234)
assert(n.Cases:Count("paladin1")==3 and n.Cases:Keys("paladin1")==4)
assert(n.db.migrationSentinel.value=="preserve" and n.db.migrationSentinel.receipt==123)
assert(not n.db.edited,"Synthetic old save rejected by new seal")
assert(traceEvent("PLAYER_LOGOUT")=="")
print("Old save preserved: cards, finish, packs, rubies, cases, keys, receipt sentinel and valid seal")
''')
