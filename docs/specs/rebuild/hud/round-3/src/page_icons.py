# icons3.svg.html page builder (round 3)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build3 import FONTS, FONTCHECK, defs_block, OUT

ICONS = [
    ("ic3-measured", "Measured Blow", "ability", "Lv 1 · sword on one clean cut", "1"),
    ("ic3-shieldturn", "Shield Turn", "ability", "Lv 2 node · shield + turn arrow", "2"),
    ("ic3-ironguard", "Iron Guard", "ability", "Lv 5 · tower shield, blade behind", "3"),
    ("ic3-stew", "Uvren Stew", "supply", "OPEN_LOADOUT_CL01 · bowl, fin, steam", "4"),
    ("ic3-axe", "Veyrite Axe", "tool", "TOOL_01 · two grip wraps = two hands", None),
    ("ic3-timber", "Thaelun timber", "mat", "pale segmented logs, cord-tied", None),
]
MICRO = [
    ("mm3-character", "Character", "C"), ("mm3-professions", "Professions", "K"), ("mm3-spellbook", "Talents & Spellbook", "N"),
    ("mm3-achievements", "Achievements", "Y"), ("mm3-map", "Map & Quest Log", "L"), ("mm3-housing", "Housing", "H"),
    ("mm3-guild", "Guild & Communities", "J"), ("mm3-groupfinder", "Group Finder", "I"), ("mm3-collections", "Collections", "⇧P"),
    ("mm3-guide", "Adventure Guide", "⇧J"), ("mm3-shop", "Shop", ""), ("mm3-menu", "Game Menu", "Esc"),
]

def slot(sym, bg, key=None, cls="has", extra="", style=""):
    k = f'<b class="key">{key}</b>' if key else ""
    return (f'<div class="slot {cls}" style="{style}">{k}<i class="icbg {bg}"></i>'
            f'<svg class="ic" viewBox="0 0 46 46"><use href="#{sym}"/></svg>{extra}</div>')

def cell(sym, label, bg, note, key=None):
    return f"""
<div class="ib">
  <div class="ib-row">
    <div class="sh">{slot(sym, bg, key, style="left:0;top:0")}</div>
    <div class="sh big">{slot(sym, bg, style="left:0;top:0;transform:scale(2);transform-origin:0 0")}</div>
    <div class="silbox"><svg class="sil" width="52" height="52" viewBox="0 0 46 46"><use href="#{sym}"/></svg></div>
  </div>
  <div class="ib-lab"><b>{label}</b> <code>#{sym}</code><br><span>{note}</span></div>
</div>"""

def tok(i, s, lab, k, sil=False):
    key = "" if (sil or not k) else f'<span class="k">{k}</span>'
    well = "" if sil else '<i class="well"></i>'
    c = ' class="sil"' if sil else ""
    return (f'<div class="tok" style="--i:{i}" title="{lab}">{well}'
            f'<svg{c} viewBox="0 0 46 46" style="left:5px;top:3px"><use href="#{s}"/></svg>{key}</div>')

def build():
    cells = "".join(cell(*i) for i in ICONS)
    cells += "".join(cell(s, lab, "ability", "micro menu · key " + (k or "none")) for s, lab, k in MICRO)
    sil104 = "".join(f'<div class="silbox"><svg class="sil" width="104" height="104" viewBox="0 0 46 46"><use href="#{s}"/></svg></div>' for s, *_ in ICONS)
    rings = ""
    for sym, cls, name, note in [("ring3-cord", "friendly", "player / friendly", "straw cord wrap · 2 uneven knots"),
                                 ("ring3-band", "neutral", "neutral", "carved band · knots · cord binding"),
                                 ("ring3-hostile", "hostile", "hostile", "band + carved ward point")]:
        rings += f"""
<div class="rb">
  <div style="position:relative;width:86px;height:92px"><svg class="ring {cls}" style="left:0;top:6px" viewBox="0 0 86 86"><use href="#{sym}"/></svg>
    <div class="portrait" style="left:13px;top:19px;width:60px;height:60px;background:radial-gradient(circle at 50% 35%,#4a524d,#232825)"></div></div>
  <div class="silbox" style="padding:4px"><svg class="sil" width="86" height="92" viewBox="0 -6 86 92"><use href="#{sym}" width="86" height="86"/></svg></div>
  <div class="ib-lab" style="width:140px;white-space:normal"><b>{name}</b><br><code>#{sym}</code><br><span>{note}</span></div>
</div>"""
    keys = {8: "9", 9: "0", 10: "-", 11: "="}
    roll = (slot("ic3-measured", "ability", "1", "has ready", style="--i:0")
            + slot("ic3-measured", "ability", "1", "has", '<i class="cd" style="--p:62">5</i>', style="--i:1")
            + slot("ic3-measured", "ability", "1", "has oor",
                   '<svg class="range" viewBox="-2 -2 22 18"><use href="#ic3-oor" width="18" height="14"/></svg><span class="plate why">Too far away</span>', style="--i:2")
            + slot("ic3-shieldturn", "ability", "2", "has locked", '<svg class="lock" viewBox="0 0 18 20"><use href="#ic3-lock"/></svg><span class="req">Lv 2</span>', style="--i:3")
            + slot("ic3-ironguard", "ability", "3", "has locked", '<svg class="lock" viewBox="0 0 18 20"><use href="#ic3-lock"/></svg><span class="req">Lv 5</span>', style="--i:4")
            + slot("ic3-stew", "supply", "4", "has", '<span class="cnt num">2</span>', style="--i:5")
            + slot("ic3-axe", "tool", "T", "has", style="--i:6")
            + slot("ic3-timber", "mat", None, "has", '<span class="cnt num">2</span>', style="--i:7")
            + "".join(f'<div class="slot empty" style="--i:{i}"><b class="key">{keys[i]}</b></div>' for i in range(8, 12)))
    tokens = "".join(tok(i, s, lab, k) for i, (s, lab, k) in enumerate(MICRO))
    tokens_sil = "".join(tok(i, s, lab, k, sil=True) for i, (s, lab, k) in enumerate(MICRO))
    html = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=1920">
<title>Teral Icons Round 3</title>
{FONTS}
<link rel="stylesheet" href="teral3.css">
<style>
 body.sheet{{background:#121613;background-image:radial-gradient(circle at 50% 0,#1c231e,#0e110f 70%)}}
 .grid{{position:absolute;left:24px;top:62px;width:1872px;display:grid;grid-template-columns:repeat(6,1fr);gap:8px 10px}}
 .ib{{display:flex;flex-direction:column;gap:3px;padding:6px 8px;border:1px dashed rgba(255,255,255,.16);border-radius:4px}}
 .ib-row{{display:flex;align-items:flex-end;gap:12px}}
 .sh{{position:relative;width:52px;height:52px}} .sh.big{{width:104px;height:104px}}
 .silbox{{position:relative;background:#E9E4D6;border-radius:3px;padding:2px;display:flex;flex-direction:column;align-items:center}}
 .ib-lab{{font:400 13px/1.25 var(--sans);color:#E6E1D2;white-space:nowrap}} .ib-lab span{{color:#B9B3A2;font-size:12px}}
 code{{font:12px Consolas,monospace;color:#BFD7FF}}
 .rb{{display:flex;align-items:center;gap:12px;padding:6px 10px;border:1px dashed rgba(255,255,255,.16);border-radius:4px}}
 .lbl{{position:absolute;font:700 13px var(--sans);color:#fff;letter-spacing:.03em}}
</style></head>
<body class="hud sheet">
{defs_block()}
<div class="review" style="left:24px;top:8px;right:24px;line-height:16px">
 <b>Icon set · HUD round 3 (Teral)</b> · painted SVG symbols: light from top-left, rim light, dark outline, soft drop shadow. Each card: carved 52 px slot (true size, key plate) · the same slot at 2x (104 px) · black silhouette at 52 px.
 Symbols live in the TERAL3-DEFS block of this file (copy: icons3-defs.part). Mockup only, untested in Godot.<br>
 <span class="tag prov">PROVISIONAL</span>Uvren look (fin) is not described in canon · ready flash colour · leaf maker's mark is decoration only, no lore. · <span id="fontstatus">font check did not run</span>
</div>
<div class="grid">{cells}</div>
<div class="lbl" style="left:24px;top:610px">Silhouettes at 104 px (combat, supply, tool, material)</div>
<div class="abs" style="left:24px;top:632px;display:flex;gap:10px">{sil104}</div>
<div class="lbl" style="left:740px;top:610px">Portrait rings (no teeth, no bead rows) and their solid-black silhouettes</div>
<div class="abs" style="left:740px;top:632px;display:flex;gap:10px">{rings}</div>

<div class="lbl" style="left:24px;top:790px">Main bar slot states on the cloth roll (true size)</div>
<div class="roll" id="bar1" style="left:24px;top:850px"><i class="cap l"></i><i class="cap r"></i><i class="hem t"></i><i class="hem b"></i>{roll}</div>
<div class="review" style="left:24px;top:922px;width:740px;line-height:16px">
 1 <b>ready</b>: straw/brass edge flash (not teal) · 2 <b>cooldown</b> 5 s · 3 <b>out of range</b>: dashed well + range glyph + "Too far away" plate when pressed ·
 4-5 <b>locked</b>: grey icon, painted padlock, level plate · 6 Uvren Stew ×2 (canon OPEN_LOADOUT_CL01) · 7 Veyrite Axe (tool slot; T is a sheet label only) · 8 Thaelun timber ×2 · 9-12 empty.
 State sheet only, not the Lv 1 bar: the real Lv 1 bar shows Measured Blow only; Shield Turn and Iron Guard live in the spellbook (N).
</div>
<div class="lbl" style="left:800px;top:790px">Micro menu at true size, then the same strip as silhouettes</div>
<div class="w" id="micro" style="left:800px;top:820px">{tokens}</div>
<div class="w" id="micro" style="left:1340px;top:820px;background:#E9E4D6">{tokens_sil}</div>
{FONTCHECK}
</body></html>"""
    open(os.path.join(OUT, "icons3.svg.html"), "w", encoding="utf-8").write(html)
    open(os.path.join(OUT, "icons3-defs.part"), "w", encoding="utf-8").write(defs_block())

if __name__ == "__main__":
    import build3
    build3.build_css()
    build()
    print("ok")
