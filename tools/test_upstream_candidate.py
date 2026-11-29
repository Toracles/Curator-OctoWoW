"""Exercise an isolated upstream candidate without installing it or reading player saves."""
from pathlib import Path
import argparse,re,sys
repo=Path(__file__).resolve().parents[1]
sys.path.insert(0,str(repo/".test-runtime"))
from lupa.lua51 import LuaRuntime
parser=argparse.ArgumentParser();parser.add_argument("--root",type=Path,default=repo/"full-port-work/upgrade-1.15.7/candidate");args=parser.parse_args()
lua=LuaRuntime()
blocks=re.findall(r'lua.execute\(r"""(.*?)"""\)',(repo/"tools/verify_full_port.py").read_text(encoding="utf-8"),re.S)
lua.execute(blocks[0]);lua.execute("math.randomseed(42)")
errors=[]
files=[s.strip().replace("\\","/") for s in (args.root/"Curator.toc").read_text(encoding="utf-8").splitlines() if s.strip().endswith(".lua")]
for n in files:
 try:lua.execute((args.root/n).read_text(encoding="utf-8"),name="@"+n)
 except Exception as e:errors.append((n,str(e)))
for name,err in errors:print(name,err)
print("Loaded",len(files)-len(errors),"/",len(files),flush=True)
assert not errors
for event,arg in [("ADDON_LOADED","Curator"),("PLAYER_LOGIN",None)]:
 result=lua.globals().traceEvent(event,arg);print(event,result or "OK",flush=True);assert not result,result
print("Candidate initial runtime passed",flush=True)

commands=["", "inventory", "album", "profile", "level", "talents", "quests", "achievements", "inns", "cases", "contract", "options", "stats", "veil", "souvenirs", "packages", "social", "gift", "catchup"]
failed=[]
for command in commands:
 try:
  lua.globals().SlashCmdList.CURATOR(command)
  error=lua.globals().stepFrames(1)
  assert error is None or error=="",error
  print("UI",repr(command),"OK",lua.eval("CuratorOctoFull.Album.frame and CuratorOctoFull.Album.frame:IsShown()"),flush=True)
 except Exception as e:
  failed.append(command);print("UI",repr(command),str(e),flush=True)
assert not failed,failed
lua.execute(r'''
local ns=CuratorOctoFull
for _, key in ipairs({"paladin1","arms1","veil1"}) do
 assert(ns.Crates[key] and ns.Cases:Known(key),key)
end
assert(table.getn(ns.Talents.SPECS)==3)
assert(ns.Pallets and ns.Souvenirs)
print("Three collections, three talent trees, pallets and souvenirs registered")
''')

lua.execute(r'''
local ns=CuratorOctoFull
local oldTime=time
time=function() return 1796500800 end
local cs=ns.Cases
for _, key in ipairs({"paladin1","arms1","veil1"}) do
 cs:Add(key,20);cs:MoveKeys(key,20)
 local n,k=cs:Count(key),cs:Keys(key)
 local rec,why=cs:Open(key)
 assert(rec, key..":"..tostring(why))
 assert(cs:Count(key)==n-1 and cs:Keys(key)==k-1)
 ns.CrateUI:Show(key)
 ns.CrateUI:Stop()
 print("Case reward and UI",key,"OK")
end
local n=cs:Count("arms1")
assert(ns.Pallets:Add("arms1",1,"test"))
assert(ns.Pallets:Open("arms1"))
assert(cs:Count("arms1")==n+16)
print("Pallet credits sixteen cases")
ns.CrateUI:Show("paladin1")
stepFrames(80)
local stock, openedBefore = cs:Count("paladin1"), cs:Opened("paladin1")
local oldAdd, credits = cs.Add, 0
cs.Add=function(self,edition,n)
 if edition=="paladin1" then credits=credits+(tonumber(n) or 0) end
 return oldAdd(self,edition,n)
end
ns.CrateUI:StartBatch(5)
for i=1,100 do
 stepFrames(40)
 if ns.CrateUI.batch and ns.CrateUI.batch.opened==5 and ns.CrateUI.state=="out" then break end
end
cs.Add=oldAdd
print("Case accounting includes bonus credits", credits)
assert(cs:Opened("paladin1")==openedBefore+5 and cs:Count("paladin1")==stock+credits-5, "Legacy queue did not complete: state="..tostring(ns.CrateUI.state).." opened="..tostring(ns.CrateUI.batch and ns.CrateUI.batch.opened).." stock="..tostring(cs:Count("paladin1")))
assert(ns.CrateUI.batch and ns.CrateUI.batch.opened==5)
ns.CrateUI:Stop()
print("Legacy accelerated five-case queue preserved")

ns.CrateUI:Show("arms1")
stepFrames(80)
local stock, keys, before = cs:Count("arms1"), cs:Keys("arms1"), cs:Opened("arms1")
local oldAdd, credits = cs.Add, 0
cs.Add=function(self,edition,n)
 if edition=="arms1" then credits=credits+(tonumber(n) or 0) end
 return oldAdd(self,edition,n)
end
ns.CrateUI:OpenMany(5)
assert(cs:Opened("arms1")==before+5 and cs:Count("arms1")==stock+credits-5 and cs:Keys("arms1")==keys-5)
cs.Add=oldAdd
stepFrames(900)
assert(ns.CrateUI.state=="out", tostring(ns.CrateUI.state))
ns.CrateUI:Stop()
print("Five parallel cases complete and consume exactly five keys")

assert(ns.Souvenirs:AddPacks(20261129,{"elwynn"},1,"test")==1)
local packs=ns.Souvenirs:Packs()
assert(table.getn(packs)==1)
local won,why=ns.Souvenirs:Open(packs[1].i)
assert(won,tostring(why))
print("Souvenir package reward OK")
assert(traceEvent("PLAYER_LOGOUT")=="")
assert(CuratorOctoFullDB)
time=oldTime
''')
