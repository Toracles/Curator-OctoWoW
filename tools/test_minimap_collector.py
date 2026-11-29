"""Minimap collector anchor preservation, native Lua 5.0."""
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
local M=CuratorOctoFull.MinimapButton; local b=M.button
local bag=CreateFrame("Frame",nil,UIParent)
b:SetParent(bag)
b:ClearAllPoints()
b:SetPoint("TOPRIGHT",bag,"TOPRIGHT",-3,-6)
b.originalSetPoint=b.SetPoint
b.SetPoint=function() end
local anchor=b.anchor
M:Replace()
assert(b.anchor==anchor,"Collector anchor erased by delayed minimap replacement")
M:Update()
assert(b.anchor==anchor,"Collector anchor erased by inventory/reward update")
stepFrames(200)
assert(b.anchor==anchor,"Collector anchor erased after 2/8-second timers")
-- The older MBB keeps the Minimap parent but locks SetPoint too.
b:SetParent(Minimap); b.osetpoint=b.originalSetPoint; b.originalSetPoint=nil
M:Replace(); M:Update()
assert(b.anchor==anchor,"MBB anchor erased")
-- Returning the button to the rim restores normal positioning.
b.SetPoint=b.osetpoint; b.osetpoint=nil
M:Replace()
assert(b.anchor and b.anchor[1]=="CENTER" and b.anchor[2]==Minimap)
print("Collector positioning: reparenting, locked SetPoint, 2/8-second timers, MBB and standalone restoration passed")
'''
script=repo/"full-port-work/minimap-collector-test.lua"
script.write_text("\n".join([setup,load,checks]),encoding="utf-8")
subprocess.run([repo/".port-runtime/lua50x64/lua50.exe",script],check=True)
