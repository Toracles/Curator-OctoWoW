"""Reproduce the isolated 1.15.7 upgrade using a pinned OctoWoW base and official ZIPs."""
from pathlib import Path
from zipfile import ZipFile
import hashlib,io,json,re,subprocess,tarfile
ROOT=Path(__file__).resolve().parents[1]
WORK=ROOT/"full-port-work/upgrade-1.15.7"
PORT_BASE="0254d968d2ba77227009ff3727e0c5efbcd8bd41"
ARCHIVES={"base":(ROOT.parent/"Curator-1.14.3.zip","e01431a31035665b29fff12d3ec082fa50dda3fb75eb5bd73666a462b73c46de"),"official":(ROOT/"release/upstream/Curator-1.15.7.zip","e29e49bd34f41b184df78743f56a09ca7e17f4822b07d006364da8e64189d58e")}
PATTERN=re.compile(r"^<<<<<<<[^\n]*\n(.*?)^\|\|\|\|\|\|\|[^\n]*\n(.*?)^=======\n(.*?)^>>>>>>>[^\n]*\n",re.M|re.S)
EXCLUDED={"Data/Zephras.lua","Data/Thanes.lua","Data/Lordaeron.lua","Data/Excavation.lua","Data/Dalaran.lua"}
def resolve(name,m):
    ours,base,new=m[1],m[2],m[3]
    if name in {"Core.lua","UI/Players.lua","UI/Site.lua"}:return ours
    if name in {"Data/FeedKey.lua","UI/Options.lua","UI/Gossip.lua"}:return ours+new
    if name=="Gifts.lua":return new.replace('if head == self.PREFIX2 then','if head == self.PREFIX2 and string.len(Unbase64(s) or "") ~= 256 then').replace('if head ~= self.PREFIX then','if head ~= self.PREFIX and head ~= "CG2" then')
    if name=="UI/CaseFilm.lua":return new.replace('done, force)','done, force, speed)').replace('\tif not (spec','\tif type(force) == "number" then speed, force = force, nil end\n\tif not (spec',1)
    if name=="UI/Inventory.lua":
        if 'return { lines =' in new:return new.replace('total =','copies = all, total =',1)
        if '\tif pending then' in new:return '\tif A.frame and A.frame:IsShown() and A.mode == "inventory" and not IU:Over() then\n\t\tA:RequestRefresh()\n'
    return new

def build():
    WORK.mkdir(parents=True,exist_ok=True)
    for key,(archive,digest) in ARCHIVES.items():
        with archive.open("rb") as f:assert hashlib.file_digest(f,"sha256").hexdigest()==digest,archive
        dest=WORK/key;dest.mkdir(exist_ok=True)
        with ZipFile(archive) as z:
            for n in z.namelist():
                if n.startswith("Curator/") and n.lower().endswith((".lua",".toc",".txt",".xml")):
                    p=dest/n[8:];p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(z.read(n).replace(b"\r\n",b"\n"))
        p=dest/"Curator.toc";s=p.read_text(encoding="utf-8-sig")
        s=re.sub(r"^## Interface:.*$","## Interface: 11200",s,flags=re.M)
        s=re.sub(r"^## SavedVariables:.*$","## SavedVariables: CuratorOctoFullDB, CuratorOctoFullExport\n## SavedVariablesPerCharacter: CuratorOctoCatchUpDB",s,flags=re.M)
        p.write_text(s,encoding="utf-8")
        subprocess.run(["node",ROOT/"tools/convert_full_port.cjs",dest],check=True)
    archive=subprocess.check_output(["git","archive",PORT_BASE,"curator-test/"],cwd=ROOT)
    ours=WORK/"ours";ours.mkdir(exist_ok=True)
    with tarfile.open(fileobj=io.BytesIO(archive)) as t:
        for member in t.getmembers():
            if member.isfile():
                p=ours/member.name[len("curator-test/"):];p.parent.mkdir(parents=True,exist_ok=True);p.write_bytes(t.extractfile(member).read().replace(b"\r\n",b"\n"))
    base,official,dest=WORK/"base",WORK/"official",WORK/"candidate";dest.mkdir(exist_ok=True)
    names={p.relative_to(d).as_posix() for d in (ours,official) for p in d.rglob("*") if p.is_file()}
    conflicts=[]
    for name in sorted(names):
        if name=="Curator.toc" or name in EXCLUDED:continue
        b,o,t=base/name,ours/name,official/name
        p=dest/name;p.parent.mkdir(parents=True,exist_ok=True)
        if not o.exists():
            if b.exists():continue
            data=t.read_bytes()
        elif not t.exists():data=o.read_bytes()
        elif not b.exists() or o.read_bytes()==b.read_bytes():data=t.read_bytes()
        elif t.read_bytes()==b.read_bytes():data=o.read_bytes()
        else:
            r=subprocess.run(["git","merge-file","-p","--diff3",o,b,t],capture_output=True)
            if r.returncode:conflicts.append(name)
            data=PATTERN.sub(lambda m:resolve(name,m),r.stdout.decode("utf-8")).encode("utf-8")
        if o.exists() and data.rstrip(b"\n") == o.read_bytes().rstrip(b"\n"):data=o.read_bytes()
        p.write_bytes(data)
    lines=[]
    for line in (official/"Curator.toc").read_text(encoding="utf-8").splitlines():
        rel=line.strip().replace("\\","/")
        if rel.endswith(".lua") and not (dest/rel).exists():continue
        if line.startswith("## Title:"):line="## Title: Curator OctoWoW"
        if line.startswith("## Author:"):line="## Author: Clément Hudson; OctoWoW port: CloudNine_Ex"
        if line.startswith("## OptionalDeps:"):line="## OptionalDeps: Hoard, SoftSpoken, CuratorSoftSpokenVoices"
        if line=="Guard.lua":lines.append("Data\\OctoAlbums.lua")
        lines.append(line)
        if line=="Rewards.lua":lines.append("OctoZones.lua")
    (dest/"Curator.toc").write_text("\n".join(lines)+"\n",encoding="utf-8")
    # Compatibility fixes discovered by actual runtime scenarios.
    p=dest/"UI/Album.lua";s=p.read_text(encoding="utf-8")
    s=s.replace('if tab and tab.Icon then\n\t\t\t\ttab.Icon:SetTexture(d.icon)','if tab and tab.icon then\n\t\t\t\ttab.icon:SetTexture(d.icon)\n\t\t\telseif tab and type(tab.Icon) ~= "function" and tab.Icon then\n\t\t\t\ttab.Icon:SetTexture(d.icon)',1);p.write_text(s,encoding="utf-8")
    p=dest/"UI/Inventory.lua";s=p.read_text(encoding="utf-8").replace('taken = value.taken }','taken = value.taken, total = value.total, graded = value.graded }').replace('"MASTER_CHANGED", "CHEST_CHANGED"','"MASTER_CHANGED", "CHEST_CHANGED", "PALLETS_CHANGED", "SOUVENIRS_CHANGED", "VEIL_BAG_CHANGED", "VEIL_CHANGED", "GIFT_BUFF_CHANGED", "POTIONS_CHANGED"');p.write_text(s,encoding="utf-8")
    p=dest/"UI/Gossip.lua";s=p.read_text(encoding="utf-8").replace('self.foreign = true\n\tlocal placed','self.foreign = self:Other() ~= nil\n\tlocal placed');p.write_text(s,encoding="utf-8")
    p=dest/"UI/Inns.lua";s=p.read_text(encoding="utf-8").replace('if not (g and g.IsShown and g:IsShown()) or G.foreign or (G.Other and G:Other()) then','if not ((g and g.IsShown and g:IsShown()) or (G.panel and G.panel:IsShown())) or G.foreign or (G.Other and G:Other()) or (ns.TavernUI and ns.TavernUI:IsBetOpen()) then');p.write_text(s,encoding="utf-8")
    p=dest/"UI/Inns.lua";s=p.read_text(encoding="utf-8").replace('local other = G and G.Other and G:Other()\n\tif g and','local other = G and G.Other and G:Other()\n\tif fb and fb.IsShown and fb:IsShown() then g = fb end\n\tif g and');p.write_text(s,encoding="utf-8")
    p=dest/"UI/Crate.lua";s=p.read_text(encoding="utf-8").replace('self.RANKS)\n\tins.card:SetLive(true)','self.RANKS, true)\n\tins.card:SetLive(true)');p.write_text(s,encoding="utf-8")
    p=dest/"UI/Crate.lua";s=p.read_text(encoding="utf-8").replace('card:Set({ tier =','card:Set({ opening3D = true, tier =').replace('local function gone()\n\t\tins:Hide()', 'local function gone()\n\t\tins:Hide()\n\t\tif ins.restorePreview and f:IsShown() and self.state == "case" then f.panel:Show() end\n\t\tins.restorePreview = nil');p.write_text(s,encoding="utf-8")
    p=dest/"UI/Crate.lua";p.write_text(p.read_text(encoding="utf-8")+"\n"+(ROOT/"full-port/LegacyBatch157.lua").read_text(encoding="utf-8"),encoding="utf-8")
    for name in ["Cases.lua","Talents.lua","UI/Rubies.lua"]:
        p=dest/name;p.write_text(p.read_text(encoding="utf-8").replace('], \n','],\n'),encoding="utf-8")
    p=dest/"Displays.lua";p.write_text(p.read_text(encoding="utf-8")+"\n"+(ROOT/"full-port/HallowDisplaySeason.lua").read_text(encoding="utf-8"),encoding="utf-8")
    p=dest/"Cases.lua";p.write_text(p.read_text(encoding="utf-8")+"\n"+(ROOT/"full-port/WinterCaseSeason.lua").read_text(encoding="utf-8"),encoding="utf-8")
    p=dest/"UI/Minimap.lua";s=p.read_text(encoding="utf-8").replace('local function Place(b, angle)\n','local function Place(b, angle)\n    -- A button collector owns both the parent and the anchor. Some collectors\n    -- replace SetPoint with a no-op but leave ClearAllPoints active.\n    if b:GetParent() ~= Minimap\n        or (type(b.originalSetPoint) == "function" and b.SetPoint ~= b.originalSetPoint)\n        or (type(b.osetpoint) == "function" and b.SetPoint ~= b.osetpoint) then return end\n',1);p.write_text(s,encoding="utf-8")
    p=dest/"UI/Minimap.lua";p.write_text(p.read_text(encoding="utf-8")+"\n"+(ROOT/"full-port/MinimapClick.lua").read_text(encoding="utf-8"),encoding="utf-8")
    from visual_transform import apply_visual_fixes
    apply_visual_fixes(dest)
    (WORK/"resolved-conflicts.json").write_text(json.dumps(conflicts,indent=2),encoding="utf-8")
    print("Prepared",dest,"with",len(conflicts),"resolved file conflicts")
if __name__=="__main__":build()
