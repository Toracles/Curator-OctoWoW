"""Annual winter case availability and retained stock, native Lua 5.0."""
from pathlib import Path
from datetime import datetime,timezone
import calendar,re,subprocess
repo=Path(__file__).resolve().parents[1]
addon=repo/"curator-test"
setup=re.findall(r'lua.execute\(r"""(.*?)"""\)',(repo/"tools/verify_full_port.py").read_text(encoding="utf-8"),re.S)[0].replace("math.mod = math.fmod", "")
files=[s.replace("\\","/") for s in (addon/"Curator.toc").read_text(encoding="utf-8").splitlines() if s.endswith(".lua")]
load="\n".join("assert(loadfile(%r))()"%(addon/s).as_posix() for s in files)
checks=['assert(traceEvent("ADDON_LOADED","Curator")=="")','assert(traceEvent("PLAYER_LOGIN")=="")','local ns=CuratorOctoFull; local CS=ns.Cases']
for year in [2026,2027,2028,2032,2099]:
 start=int(datetime(year,12,1,4,tzinfo=timezone.utc).timestamp())
 end=int(datetime(year+1,1,2,4,tzinfo=timezone.utc).timestamp())
 for stamp,on in [(start-1,False),(start,True),(end-1,True),(end,False),(end+86400,False)]:
  checks.append('ns.ServerTime=function() return %d end; time=ns.ServerTime; CS:Refresh(); assert((CS:WinterWindow()~=nil)==%s); assert((CS:Drops("veil1")~=nil)==%s); assert((CS.EDITION=="veil1")==%s)'%(stamp,str(on).lower(),str(on).lower(),str(on).lower()))
  checks.append('assert(CS:Drops("arms1") and CS:Drops("paladin1")); local era=CS.era; CS:Refresh(); assert(CS.era==era)')
  if not on:
   checks.append('local before=CS:Count("veil1"); assert(CS:Chance(1,"test",1,"veil1")==0); assert(not CS:Give("ach",1,"veil1",true)); assert(CS:Count("veil1")==before)')
  else:
   checks.append('local before=CS:Count("veil1"); assert(CS:Give("test",1,"veil1",true)); assert(CS:Count("veil1")==before+1); assert(not CS:LimitedOver("veil1"))')
checks+=['assert(CS:LimitedOver("veil1")); assert(CS:KeyOnSale("veil1")); CS:Add("veil1",1); CS:MoveKeys("veil1",1); assert(CS:CanOpen("veil1"),"Owned cases must remain openable outside the season")','print("Winter Veil 1: annual boundaries, cross-year season, drops, natural rewards, stable era, keys and saved stock passed")']
script=repo/"full-port-work/winter-case-season-test.lua"
script.write_text("\n".join([setup,load,*checks]),encoding="utf-8")
subprocess.run([repo/".port-runtime/lua50x64/luac50.exe","-p",addon/"Cases.lua"],check=True)
subprocess.run([repo/".port-runtime/lua50x64/lua50.exe",script],check=True)
