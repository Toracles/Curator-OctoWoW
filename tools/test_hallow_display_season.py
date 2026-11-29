"""Annual display sale boundaries and retained stock, native Lua 5.0."""
from pathlib import Path
from datetime import datetime,timezone
import calendar,re,subprocess
repo=Path(__file__).resolve().parents[1]
addon=repo/"curator-test"
setup=re.findall(r'lua.execute\(r"""(.*?)"""\)',(repo/"tools/verify_full_port.py").read_text(encoding="utf-8"),re.S)[0].replace("math.mod = math.fmod", "")
files=[s.replace("\\","/") for s in (addon/"Curator.toc").read_text(encoding="utf-8").splitlines() if s.endswith(".lua")]
load="\n".join("assert(loadfile(%r))()"%(addon/s).as_posix() for s in files)
checks=['assert(traceEvent("ADDON_LOADED","Curator")=="")','assert(traceEvent("PLAYER_LOGIN")=="")','local ns=CuratorOctoFull; local D=ns.Displays; local s=ns.SeriesByKey("hallow"); assert(s)']
checks += ['ns.Level:MarkDropped(s); ns.Reseller.here=true; ns.Rubies.Has=function() return true end']
for year in [2023,2026,2027,2028,2032,2100]:
 last=31-(calendar.weekday(year,10,31)+1)%7
 start=int(datetime(year,10,15,22,tzinfo=timezone.utc).timestamp())
 end=int(datetime(year,10,29,4 if last<=29 else 3,tzinfo=timezone.utc).timestamp())
 for stamp,on in [(start-1,False),(start,True),(end-1,True),(end,False),(end+86400,False)]:
  checks.append('ns.ServerTime=function() return %d end; assert(D.HallowSeason()==%s); assert(D.EventOn(s)==%s); assert(D.BonusEligible(s)==%s)'%(stamp,str(on).lower(),str(on).lower(),str(on).lower()))
  checks.append('assert((D:InShop(s) and true or false)==%s)'%str(on).lower())
  if on:checks.append('local ok,why=D:CanBuy(s); assert(ok,tostring(why))')
  if not on:checks.append('local ok,why=D:CanBuy(s); assert(not ok and why=="event",tostring(why))')
checks+=['assert(D:Add(s,1,"gift")==1)','assert(D:CanOpen(s),"Owned display must remain openable outside the sale season")','assert(not D.EventOn(nil)); assert(not D.EventOn({event="unknown"}))','print("Annual Hallow display: six years, inclusive/exclusive boundaries, Paris DST, purchase gate and owned stock passed")']
script=repo/"full-port-work/hallow-display-season-test.lua"
script.write_text("\n".join([setup,load,*checks]),encoding="utf-8")
subprocess.run([repo/".port-runtime/lua50x64/luac50.exe","-p",addon/"Displays.lua"],check=True)
subprocess.run([repo/".port-runtime/lua50x64/lua50.exe",script],check=True)
