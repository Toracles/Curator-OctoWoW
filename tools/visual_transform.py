"""Apply the reproducible Vanilla scene/button presentation fixes."""
from pathlib import Path
ROOT=Path(__file__).resolve().parents[1]
def apply_visual_fixes(addon):
    addon=Path(addon)
    for name,chunk,marker in [("UI/Skin.lua","VanillaButtons.lua","function S.Solid("),("UI/Crate.lua","CrateControls.lua","function CR:ArrangeControls()")]:
        p=addon/name;s=p.read_text(encoding="utf-8")
        if marker not in s:s+="\n"+(ROOT/"full-port"/chunk).read_text(encoding="utf-8")
        if name=="UI/Crate.lua":
            s=s.replace('local rest = 214 + ((self.real or self.souv) and 24 or 0)','local rest = 226 + ((self.real or self.souv) and 62 or 0)')
            s=s.replace('CuratorOctoFull.ColorTexture(f.bg, 0.01, 0.01, 0.015, self.roomDim)','S.Solid(f.bg, 0.01, 0.01, 0.015, math.max(0.62, self.roomDim))')
            s=s.replace('CuratorOctoFull.ColorTexture(panel.bg, BAND[1], BAND[2], BAND[3], 0.84)','S.Solid(panel.bg, BAND[1], BAND[2], BAND[3], 0.94)')
        p.write_text(s,encoding="utf-8")
    p=addon/"UI/DiscoveryPage.lua";s=p.read_text(encoding="utf-8")
    if '\tif p.sheen.SetGradient and CreateColor then' in s:
        a=s.index('\tif p.sheen.SetGradient and CreateColor then');b=s.index('\n\tp.rim =',a)
        s=s[:a]+'\tp.sheen:Hide() -- Modern gradient shims render opaque rectangles on Vanilla.\n'+s[b:]
    s=s.replace('CuratorOctoFull.ColorTexture(p.bg, 0.02, 0.05, 0.1, a or 0.8)','S.Solid(p.bg, 0.02, 0.05, 0.1, a or 0.86)')
    s=s.replace('CuratorOctoFull.ColorTexture(p.bg, 0.02, 0.03, 0.07, 0.78)','S.Solid(p.bg, 0.02, 0.03, 0.07, 0.86)')
    s=s.replace('CuratorOctoFull.ColorTexture(page.headBg, 0.01, 0.03, 0.07, 0.6)','S.Solid(page.headBg, 0.01, 0.03, 0.07, 0.88)')
    s=s.replace('v.soon.text:SetText(L["Then come its quests of the day and of the week, a case of the Winter Veil each, its achievements, a case of the Winter Veil each, its keys, its shop and its gifts. Its cases already drop: keep them, they open on December 1."])','v.soon.text:SetText(ns.locale == "frFR" and "Les quêtes, hauts faits, clés, boutique et cadeaux du Voile d’hiver arrivent avec l’événement. Les caisses s’obtiennent à partir du 1er décembre ; les stocks déjà possédés sont conservés." or "Winter Veil quests, achievements, keys, shop and gifts arrive with the event. Cases can be earned from December 1; existing stock is kept.")')
    p.write_text(s,encoding="utf-8")
if __name__=="__main__":
    import sys
    apply_visual_fixes(sys.argv[1] if len(sys.argv)>1 else ROOT/"curator-test")
