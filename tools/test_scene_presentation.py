"""Vanilla case/event presentation, native Lua 5.0."""
from pathlib import Path
from datetime import datetime,timezone
import calendar,re,subprocess
repo=Path(__file__).resolve().parents[1]
addon=repo/"curator-test"
setup=re.findall(r'lua.execute\(r"""(.*?)"""\)',(repo/"tools/verify_full_port.py").read_text(encoding="utf-8"),re.S)[0].replace("math.mod = math.fmod", "")
files=[s.replace("\\","/") for s in (addon/"Curator.toc").read_text(encoding="utf-8").splitlines() if s.endswith(".lua")]
load="\n".join("assert(loadfile(%r))()"%(addon/s).as_posix() for s in files)
checks=r'''
assert(traceEvent("ADDON_LOADED","Curator")==""); assert(traceEvent("PLAYER_LOGIN")=="")
local ns=CuratorOctoFull; local cr=ns.CrateUI
cr:Show("arms1"); stepFrames(80)
local f=cr.frame
assert(f.more.anchor[2]==f.buttons and f.batchButtons[5].anchor[2]==f.buttons)
assert(f.more.anchor[5]==-6 and f.batchButtons[5].anchor[5]==-38)
assert(f.key.anchor[4]>f.more.anchor[4] and f.quit.anchor[4]>f.key.anchor[4])
assert(f.buttons.plate and f.buttons.queueLabel:IsShown())
assert(f.batchButtons[10].anchor[2]==f.batchButtons[5])
cr:Stop()
ns.Album:Open("veil")
local home=ns.Album.frame.veil.home
assert(home and not home.soon.sheen:IsShown() and not home.side.sheen:IsShown())
-- Emulate native font metrics to exercise shrink-to-fit for dynamic labels.
local create=CreateFrame
CreateFrame=function(...)
 local b=create(unpack(arg)); local label=b:GetFontString()
 b.GetFontString=function() return label end
 b.SetWidth=function(self,w) self.testWidth=w end
 b.GetWidth=function(self) return self.testWidth or 1024 end
 label.GetFont=function() return "Fonts/FRIZQT__.TTF",12,"" end
 label.SetFont=function(self,font,size) self.testSize=size end
 label.GetStringWidth=function(self) return string.len(b:GetText() or "")*(self.testSize or 12)*0.5 end
 return b
end
local b=ns.Skin.Button(UIParent,"A long seasonal button label",96,22)
local label=b:GetFontString()
assert(label.anchor[1]=="RIGHT" and label.anchor[4]==-8)
assert(label.testSize>=8 and label.testSize<12)
b:SetText("Back"); assert(label.testSize==12)
CreateFrame=create
print("Presentation: separate case controls, retained key/close actions, hidden winter gradient and bounded dynamic button labels passed")
'''
script=repo/"full-port-work/scene-presentation-test.lua"
script.write_text("\n".join([setup,load,checks]),encoding="utf-8")
subprocess.run([repo/".port-runtime/lua50x64/lua50.exe",script],check=True)
