"""Native Lua 5.0 validation of the isolated full upstream upgrade."""
from pathlib import Path
import argparse,ast,re,subprocess
repo=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser();parser.add_argument("--root",type=Path,default=repo/"curator-test");args=parser.parse_args()
root=args.root.resolve()
setup=re.findall(r'lua.execute\(r"""(.*?)"""\)',(repo/"tools/verify_full_port.py").read_text(encoding="utf-8"),re.S)[0].replace("math.mod = math.fmod", "")
files=[x.replace("\\","/") for x in (root/"Curator.toc").read_text(encoding="utf-8").splitlines() if x.endswith(".lua")]
load="\n".join("assert(loadfile(%r))()" % (root/x).as_posix() for x in files)
parsed=ast.parse((repo/"tools/test_upstream_candidate.py").read_text(encoding="utf-8"))
checks=[n.args[0].value for n in ast.walk(parsed) if isinstance(n,ast.Call) and isinstance(n.func,ast.Attribute) and n.func.attr=="execute" and n.args and isinstance(n.args[0],ast.Constant) and isinstance(n.args[0].value,str)]
commands=["", "inventory", "profile", "talents", "quests", "achievements", "cases", "contract", "options", "stats", "veil", "social", "packages", "souvenirs"]
events='assert(traceEvent("ADDON_LOADED","Curator")==""); assert(traceEvent("PLAYER_LOGIN")=="")'
calls="\n".join("SlashCmdList.CURATOR(%r); stepFrames(1)" % cmd for cmd in commands)
script=repo/"full-port-work/native-upgrade-test.lua"
script.write_text("\n".join([setup,load,events,calls,*["do\n"+c+"\nend" for c in checks],'print("Native Lua 5.0 candidate checks passed")']),encoding="utf-8")
compiler=repo/".port-runtime/lua50x64/luac50.exe"
for n in files:subprocess.run([compiler,"-p",root/n],check=True,capture_output=True)
print(len(files),"Lua 5.0 files compiled",flush=True)
subprocess.run([repo/".port-runtime/lua50x64/lua50.exe",script],check=True)
