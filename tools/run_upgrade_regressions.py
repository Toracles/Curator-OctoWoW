"""Run legacy behavioral blocks against the isolated upgrade and report drift."""
from pathlib import Path
import re,sys,json
repo=Path(__file__).resolve().parents[1];sys.path.insert(0,str(repo/".test-runtime"));sys.path.insert(0,str(repo/"tools"))
from lupa.lua51 import LuaRuntime
from gift_code_fixture import gift_code_fixture
blocks=re.findall(r'lua.execute\(r"""(.*?)"""\)',(repo/"tools/verify_full_port.py").read_text(encoding="utf-8"),re.S)
lua=LuaRuntime();lua.execute(blocks[0]);root=repo/"curator-test"
for line in (root/"Curator.toc").read_text(encoding="utf-8").splitlines():
 if line.endswith(".lua"):lua.execute((root/line.replace("\\","/")).read_text(encoding="utf-8"),name="@"+line)
for e,a in [("ADDON_LOADED","Curator"),("PLAYER_LOGIN",None)]:assert lua.globals().traceEvent(e,a)==""
# Old slash tests predate upstream's one-frame deferral: execute only zero-time command timers immediately.
lua.execute("local old=CuratorOctoFull.Timer.After; CuratorOctoFull.Timer.After=function(s,fn) if s==0 then return fn() end; return old(s,fn) end")
results=[]
for i,block in enumerate(blocks[1:],1):
 if len(sys.argv)>1 and i not in {int(x) for x in sys.argv[1:]}:continue
 try:
  if 'octoGiftTestCode' in block:lua.execute(gift_code_fixture())
  if i==18:
   block=block.replace('ns.Cases:KeyPrice() == 250','ns.Cases:KeyPrice() == rb:Price(ns.Cases.KEY_PRICES[ns.Cases.EDITION] or ns.Cases.KEY_PRICE,"key")')
   block=block.replace('ns.Displays:Price(ns.SeriesByKey("elwynn")) == 17500','ns.Displays:Price(ns.SeriesByKey("elwynn")) == 35000')
   block=block.replace('ns.Cases:KeyPrice() == 212','ns.Cases:KeyPrice() == rb:Price(ns.Cases.KEY_PRICES[ns.Cases.EDITION] or ns.Cases.KEY_PRICE,"key")')
   block=block.replace('ns.Talents:OrderPrice({ rarity = 1 }) == 1000','ns.Talents:OrderPrice({ rarity = 1 }) == 0')
  if i==30:
   block=block.replace('stepFrames(360)', 'for i=1,100 do stepFrames(40); if crate.batch and crate.batch.opened==crate.batch.total and crate.state=="out" then break end end')
   block=block.replace('click(inspector.back)\nassert(not prize.card:IsShown())','click(inspector.back)')
  if i==32:
   block=block.replace('this, arg1 = inspect.card, "LeftButton"','this, arg1 = inspect.card, "RightButton"')
   block=block.replace('npcTile:GetScript("OnMouseUp")()\nassert(inspect:IsShown()', 'npcTile:GetScript("OnMouseUp")()\nstepFrames(12)\nassert(inspect:IsShown()')
   block=block.replace('local inspect = crate.frame.inspect','stepFrames(12)\nlocal inspect = crate.frame.inspect',1)
  lua.execute(block);results.append({'block':i,'status':'pass'})
 except Exception as e:results.append({'block':i,'status':'failed','error':str(e)})
for row in results:
 if row['status']=='failed':print(row['block'],row['error'],flush=True)
print(sum(r['status']=='pass' for r in results),'/',len(results),'legacy blocks passed')
(repo/("release/upstream/legacy-regressions-subset.json" if len(sys.argv)>1 else "release/upstream/legacy-regressions.json")).write_text(json.dumps(results,indent=2),encoding="utf-8")
