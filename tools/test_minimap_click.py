"""Minimap click routing and integration, native Lua 5.0."""
from pathlib import Path
from datetime import datetime,timezone
import calendar,re,subprocess
repo=Path(__file__).resolve().parents[1]
addon=repo/"curator-test"
setup=re.findall(r'lua.execute\(r"""(.*?)"""\)',(repo/"tools/verify_full_port.py").read_text(encoding="utf-8"),re.S)[0].replace("math.mod = math.fmod", "")
files=[s.replace("\\","/") for s in (addon/"Curator.toc").read_text(encoding="utf-8").splitlines() if s.endswith(".lua")]
load="\n".join("assert(loadfile(%r))()"%(addon/s).as_posix() for s in files)
checks=r'''
assert(traceEvent("ADDON_LOADED","Curator")=="")
assert(traceEvent("PLAYER_LOGIN")=="")
local ns=CuratorOctoFull; local M=ns.MinimapButton; local b=M.button
assert(b and b:GetScript("OnClick"))
local toggle,booster=ns.Album.ToggleFromMinimap,ns.OpenBooster
local left,right=0,0
ns.Album.ToggleFromMinimap=function() left=left+1 end
ns.OpenBooster=function() right=right+1 end
this,arg1=b,"RightButton"; b:GetScript("OnClick")(b,"LeftButton")
assert(left==1 and right==0,"Explicit left must override stale global right")
this,arg1=b,"LeftButton"; b:GetScript("OnClick")(b,"RightButton")
assert(left==1 and right==1,"Explicit right must override stale global left")
this,arg1=b,"LeftButton"; b:GetScript("OnClick")()
assert(left==2 and right==1,"Vanilla no-argument click")
b.oclick=b:GetScript("OnClick")
local wrapper=function() this.oclick() end
b:SetScript("OnClick",wrapper)
b.EnableMouse=function(self,on) self.mouseEnabled=on end
b.Enable=function(self) self.enabled=true end
M:Build()
assert(b:GetScript("OnClick")==wrapper and b.mouseEnabled and b.enabled)
this,arg1=b,"LeftButton"; wrapper()
this,arg1=b,"RightButton"; wrapper()
assert(left==3 and right==2,"MinimapButtonBag forwarding must stay intact")
b.oclick=nil; M:BindClick(b)
ns.Album.ToggleFromMinimap,ns.OpenBooster=toggle,booster
this,arg1=b,"LeftButton"; b:GetScript("OnClick")()
stepFrames(400)
assert(ns.Album.frame and ns.Album.frame:IsShown() and not ns.Album.buildJob)
this,arg1=b,"RightButton"; b:GetScript("OnClick")(b,"LeftButton")
assert(not ns.Album.frame:IsShown())
this,arg1=b,"RightButton"; b:GetScript("OnClick")(b,"LeftButton")
assert(ns.Album.frame:IsShown())
print("Minimap clicks: Vanilla, explicit arguments, stale globals, bag wrapper, mouse state and actual open/close/reopen passed")
'''
script=repo/"full-port-work/minimap-click-test.lua"
script.write_text("\n".join([setup,load,checks]),encoding="utf-8")
subprocess.run([repo/".port-runtime/lua50x64/luac50.exe","-p",addon/"UI/Minimap.lua"],check=True)
subprocess.run([repo/".port-runtime/lua50x64/lua50.exe",script],check=True)
