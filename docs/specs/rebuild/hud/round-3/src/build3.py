# Builds teral3.css, icons3-defs.part, icons3.svg.html and zz3-components.html
import sys, os, re, urllib.parse
sys.path.insert(0, os.path.dirname(__file__))
from defs3 import all_defs

SRC = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(os.path.dirname(SRC), "hud")

def uri(svg):
    svg = re.sub(r"\s+", " ", svg.strip())
    return "data:image/svg+xml," + urllib.parse.quote(svg, safe=" =:/,;'()-.")

GRAIN = """<svg xmlns='http://www.w3.org/2000/svg' width='260' height='130'>
<filter id='d' x='0' y='0' width='100%' height='100%'><feTurbulence type='fractalNoise' baseFrequency='0.004 0.12' numOctaves='3' seed='4' stitchTiles='stitch'/>
<feColorMatrix type='matrix' values='0 0 0 0 0.03  0 0 0 0 0.015  0 0 0 0 0  3.2 0 0 0 -1.62'/></filter>
<filter id='l' x='0' y='0' width='100%' height='100%'><feTurbulence type='fractalNoise' baseFrequency='0.01 0.3' numOctaves='2' seed='9' stitchTiles='stitch'/>
<feColorMatrix type='matrix' values='0 0 0 0 1  0 0 0 0 0.92  0 0 0 0 0.76  3 0 0 0 -1.6'/></filter>
<rect width='260' height='130' filter='url(#d)' opacity='.44'/>
<rect width='260' height='130' filter='url(#l)' opacity='.14'/></svg>"""

def knot_svg(w, h):
    cx, cy = w / 2, h / 2
    rings = ""
    for i, (rx, ry, op) in enumerate([(w*.46, h*.44, .14), (w*.36, h*.34, .2), (w*.26, h*.26, .28), (w*.17, h*.19, .38)]):
        rings += f"<ellipse cx='{cx}' cy='{cy}' rx='{rx:.1f}' ry='{ry:.1f}' fill='none' stroke='%23000' stroke-opacity='{op}' stroke-width='1.2'/>"
    return (f"<svg xmlns='http://www.w3.org/2000/svg' width='{w}' height='{h}'>{rings}"
            f"<ellipse cx='{cx}' cy='{cy}' rx='{w*.1:.1f}' ry='{h*.13:.1f}' fill='%23000' fill-opacity='.42'/>"
            f"<ellipse cx='{cx+.8}' cy='{cy+1}' rx='{w*.1:.1f}' ry='{h*.13:.1f}' fill='none' stroke='%23FFE6B8' stroke-opacity='.10'/></svg>")

def cord_svg():
    s = "<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24'><rect width='24' height='24' fill='%23806838'/>"
    for i in range(-4, 6):
        x = i * 8
        s += (f"<path d='M{x} 24L{x+5} 24L{x+29} 0L{x+24} 0Z' fill='%23E4CB88'/>"
              f"<path d='M{x+1.2} 24L{x+25.2} 0' stroke='%23FFF2C6' stroke-width='1.1'/>"
              f"<path d='M{x+5.4} 24L{x+29.4} 0' stroke='%23382A10' stroke-width='1.3'/>")
    s += "<rect x='.5' y='.5' width='23' height='23' fill='none' stroke='%230B0F0C' stroke-width='1'/>"
    s += "<rect x='7.5' y='7.5' width='9' height='9' fill='none' stroke='%230B0F0C' stroke-width='1'/></svg>"
    return s

BRACKET = """<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 26 26'>
<defs><linearGradient id='b' x1='0' y1='0' x2='1' y2='1'><stop offset='0' stop-color='%23E9D6A2'/><stop offset='.5' stop-color='%23A88A52'/><stop offset='1' stop-color='%23604A26'/></linearGradient>
<radialGradient id='r' cx='.34' cy='.3' r='.8'><stop offset='0' stop-color='%23FFF6D2'/><stop offset='.4' stop-color='%23D9B568'/><stop offset='1' stop-color='%234A3414'/></radialGradient></defs>
<path d='M1.5 1.5H24.5V9H9V24.5H1.5Z' fill='url(%23b)' stroke='%230B0F0C' stroke-width='1.4' stroke-linejoin='round'/>
<path d='M3 3H23M3 3V23' stroke='%23FFF2C8' stroke-width='1' opacity='.7'/>
<path d='M9.6 8.4H24M8.4 9.6V24' stroke='%23000' stroke-width='.8' opacity='.35'/>
<circle cx='17' cy='5.3' r='2.5' fill='url(%23r)' stroke='%230B0F0C' stroke-width='.9'/>
<circle cx='5.3' cy='17' r='2.5' fill='url(%23r)' stroke='%230B0F0C' stroke-width='.9'/>
<circle cx='5.3' cy='5.3' r='2.1' fill='url(%23r)' stroke='%230B0F0C' stroke-width='.9'/></svg>"""

def cordwrap_svg():
    s = ("<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 28 28'><defs><linearGradient id='c' x1='0' y1='0' x2='1' y2='1'>"
         "<stop offset='0' stop-color='%23FBE6A8'/><stop offset='.5' stop-color='%23D8BD79'/><stop offset='1' stop-color='%237A6230'/></linearGradient></defs>")
    for k in (10, 14.4, 18.8):
        a = (2.2, 7 + k + 2.2); b = (7 + k + 2.2, 2.2)
        s += (f"<path d='M{a[0]} {a[1]}L{b[0]} {b[1]}' stroke='%230B0F0C' stroke-width='4.6' stroke-linecap='round'/>"
              f"<path d='M{a[0]} {a[1]}L{b[0]} {b[1]}' stroke='url(%23c)' stroke-width='2.8' stroke-linecap='round'/>"
              f"<path d='M{a[0]+.4} {a[1]-1.4}L{b[0]-1.4} {b[1]+.4}' stroke='%23FFF4CC' stroke-width='.8' opacity='.9'/>")
    return s + "</svg>"

SEAM = """<svg xmlns='http://www.w3.org/2000/svg' width='12' height='6'>
<path d='M3 5L9.4 2' stroke='%23000' stroke-opacity='.55' stroke-width='2.2' stroke-linecap='round'/>
<path d='M2.2 4.2L8.6 1.4' stroke='%23E6CD8C' stroke-width='1.8' stroke-linecap='round'/>
<path d='M2.6 3.6L7.6 1.4' stroke='%23FFF4CC' stroke-width='.7' stroke-linecap='round'/>
<circle cx='1.5' cy='4.6' r='.8' fill='%23000' fill-opacity='.7'/><circle cx='9.4' cy='1.1' r='.8' fill='%23000' fill-opacity='.7'/></svg>"""
SEAMV = """<svg xmlns='http://www.w3.org/2000/svg' width='6' height='12'>
<path d='M1 3L4 9.4' stroke='%23000' stroke-opacity='.55' stroke-width='2.2' stroke-linecap='round'/>
<path d='M1.8 2.2L4.6 8.6' stroke='%23E6CD8C' stroke-width='1.8' stroke-linecap='round'/>
<path d='M2.4 2.6L4.6 7.6' stroke='%23FFF4CC' stroke-width='.7' stroke-linecap='round'/>
<circle cx='1.4' cy='1.5' r='.8' fill='%23000' fill-opacity='.7'/><circle cx='4.9' cy='9.4' r='.8' fill='%23000' fill-opacity='.7'/></svg>"""
MARK = """<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 20 20'>
<rect x='1.5' y='1.5' width='17' height='17' rx='3' fill='%23000' fill-opacity='.30' stroke='%23000' stroke-opacity='.55' stroke-width='1'/>
<path d='M18.6 4.6V15.4Q18.6 18.6 15.4 18.6H4.6' fill='none' stroke='%23FFE6B8' stroke-opacity='.28' stroke-width='1'/>
<path d='M5.2 14.8C5.2 9 8.6 5.2 14.8 5.2C14.8 11 11 14.8 5.2 14.8Z' fill='none' stroke='%23000' stroke-opacity='.75' stroke-width='1.5'/>
<path d='M5.8 14.2L12.6 7.4' stroke='%23000' stroke-opacity='.75' stroke-width='1.1'/>
<path d='M6 15.6C6.4 10.6 9.6 6.6 15.6 6' fill='none' stroke='%23FFE6B8' stroke-opacity='.2' stroke-width='.7'/></svg>"""

def build_css():
    src = open(os.path.join(SRC, "teral3.src.css"), encoding="utf-8").read()
    subs = {"GRAIN": GRAIN, "KNOT": knot_svg(44, 22), "KNOT2": knot_svg(30, 16), "CORD": cord_svg(),
            "BRACKET": BRACKET, "CORDWRAP": cordwrap_svg(), "SEAM": SEAM, "SEAMV": SEAMV, "MARK": MARK}
    for k, v in subs.items():
        # data URIs are pre-escaped for '#'; quote only what CSS strings need
        enc = "data:image/svg+xml," + re.sub(r"\s+", " ", v.strip()).replace('"', "'").replace("#", "%23").replace("<", "%3C").replace(">", "%3E")
        src = src.replace("{{" + k + "}}", enc)
    assert "{{" not in src
    open(os.path.join(OUT, "teral3.css"), "w", encoding="utf-8").write(src)

FONTS = """<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Marcellus&family=Marcellus+SC&family=Atkinson+Hyperlegible:ital,wght@0,400;0,700;1,400&display=swap" rel="stylesheet">"""

FONTCHECK = """<script>
/* FONT FALLBACK check: asks the browser to load each face; any face that
   comes back empty or fails is named in a red banner on the page. */
(async function(){
  var need=['16px "Marcellus"','16px "Marcellus SC"','16px "Atkinson Hyperlegible"','bold 16px "Atkinson Hyperlegible"','italic 16px "Atkinson Hyperlegible"'];
  var miss=[];
  for(var i=0;i<need.length;i++){
    try{var f=await document.fonts.load(need[i],'Aren 0123');if(!f||!f.length)miss.push(need[i]);}
    catch(e){miss.push(need[i]);}
  }
  var st=document.getElementById('fontstatus');
  if(miss.length){var d=document.createElement('div');d.className='fontfail';d.textContent='FONT FALLBACK: '+miss.join(', ')+' did not load';document.body.appendChild(d);
    if(st)st.textContent='FONT FALLBACK';}
  else if(st){st.textContent='fonts loaded (Marcellus, Marcellus SC, Atkinson Hyperlegible)';}
})();
</script>"""

def defs_block():
    return ('<!-- TERAL3-DEFS START (copy this whole <svg> into every round-3 page) -->\n'
            '<svg class="defs" aria-hidden="true" width="0" height="0">\n' + all_defs() + '\n</svg>\n<!-- TERAL3-DEFS END -->')

ICONS = [
    ("ic3-measured", "Measured Blow", "ability", "sword on a single cut"),
    ("ic3-shieldturn", "Shield Turn", "ability", "round shield + turn arrow"),
    ("ic3-ironguard", "Iron Guard", "ability", "tower shield, blade behind"),
    ("ic3-stew", "Uvren Stew", "supply", "bowl, fish tail, steam"),
    ("ic3-axe", "Veyrite Axe", "tool", "two grip wraps = two hands"),
    ("ic3-timber", "Thaelun timber", "mat", "pale segmented logs"),
]
MICRO = [
    ("mm3-character", "Character", "C"), ("mm3-professions", "Professions", "K"), ("mm3-spellbook", "Talents & Spellbook", "N"),
    ("mm3-achievements", "Achievements", "Y"), ("mm3-map", "Map & Quest Log", "L"), ("mm3-housing", "Housing", "H"),
    ("mm3-guild", "Guild & Communities", "J"), ("mm3-groupfinder", "Group Finder", "I"), ("mm3-collections", "Collections", "⇧P"),
    ("mm3-guide", "Adventure Guide", "⇧J"), ("mm3-shop", "Shop", "—"), ("mm3-menu", "Game Menu", "Esc"),
]

def icon_cell(sym, label, bg, note, key=None):
    big_scale = 2
    key_html = f'<b class="key">{key}</b>' if key else ""
    return f"""
<div class="ib">
  <div class="ib-row">
    <div class="slothold"><div class="slot has" style="left:0;top:0">{key_html}<i class="icbg {bg}"></i><svg class="ic" viewBox="0 0 46 46"><use href="#{sym}"/></svg></div></div>
    <div class="slothold big"><div class="slot has" style="left:0;top:0;transform:scale({big_scale});transform-origin:0 0"><i class="icbg {bg}"></i><svg class="ic" viewBox="0 0 46 46"><use href="#{sym}"/></svg></div></div>
    <div class="silbox"><svg class="sil" width="52" height="52" viewBox="0 0 46 46"><use href="#{sym}"/></svg><span>52 px</span></div>
    <div class="silbox"><svg class="sil" width="104" height="104" viewBox="0 0 46 46"><use href="#{sym}"/></svg></div>
  </div>
  <div class="ib-lab"><b>{label}</b> <code>#{sym}</code><br><span>{note}</span></div>
</div>"""

def build_icons_page():
    cells = "".join(icon_cell(*i) for i in ICONS)
    micro_cells = ""
    for sym, label, key in MICRO:
        micro_cells += icon_cell(sym, label, "ability", f"key {key}")
    tokens = "".join(f'<div class="tok" style="--i:{i}" title="{lab}"><i class="well"></i><svg viewBox="0 0 46 46" style="left:5px;top:3px"><use href="#{s}"/></svg><span class="k">{k if k!="—" else "&nbsp;"}</span></div>'
                     for i, (s, lab, k) in enumerate(MICRO))
    tokens_sil = "".join(f'<div class="tok" style="--i:{i}"><svg class="sil" viewBox="0 0 46 46" style="left:5px;top:3px"><use href="#{s}"/></svg></div>'
                         for i, (s, lab, k) in enumerate(MICRO))
    rings = ""
    for sym, cls, lab in [("ring3-cord", "friendly", "player / friendly: straw cord wrap, 2 uneven knots"),
                          ("ring3-band", "neutral", "neutral: carved band, knots, cord binding"),
                          ("ring3-hostile", "hostile", "hostile: band + carved ward point on top")]:
        rings += f"""
<div class="rb">
  <div style="position:relative;width:86px;height:86px"><svg class="ring {cls}" style="left:0;top:0" viewBox="0 0 86 86"><use href="#{sym}"/></svg>
    <div class="portrait" style="left:13px;top:13px;width:60px;height:60px;background:#3a403c"></div></div>
  <div style="position:relative;width:86px;height:86px"><svg class="ring sil" style="left:0;top:0" viewBox="0 0 86 86"><use href="#{sym}"/></svg></div>
  <div class="ib-lab" style="width:150px"><b>{lab.split(':')[0]}</b> <code>#{sym}</code><br><span>{lab.split(':')[1]}</span></div>
</div>"""
    html = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=1920">
<title>Teral Icons Round 3</title>
{FONTS}
<link rel="stylesheet" href="teral3.css">
<style>
 body.sheet{{background:#121613;background-image:radial-gradient(circle at 50% 0,#1c231e,#0e110f 70%)}}
 .hd{{position:absolute;left:24px;top:14px;right:24px}}
 .grid{{position:absolute;left:24px;top:88px;width:1872px;display:grid;grid-template-columns:repeat(4,1fr);gap:10px 18px}}
 .ib{{display:flex;flex-direction:column;gap:4px;padding:8px 10px;border:1px dashed rgba(255,255,255,.18);border-radius:4px}}
 .ib-row{{display:flex;align-items:flex-end;gap:14px}}
 .slothold{{position:relative;width:52px;height:52px}} .slothold.big{{width:104px;height:104px}}
 .silbox{{position:relative;background:#E9E4D6;border-radius:3px;padding:3px;display:flex;flex-direction:column;align-items:center}}
 .silbox span{{font:700 12px var(--sans);color:#111}}
 .ib-lab{{font:400 13px/1.3 var(--sans);color:#E6E1D2}} .ib-lab span{{color:#B9B3A2;font-size:12px}}
 code{{font:12px Consolas,monospace;color:#BFD7FF}}
 .sec{{font:700 15px var(--sans);color:#fff;letter-spacing:.04em;grid-column:1/-1;margin-top:4px}}
 .rb{{display:flex;align-items:center;gap:14px;padding:8px 10px;border:1px dashed rgba(255,255,255,.18);border-radius:4px}}
</style></head>
<body class="hud sheet">
{defs_block()}
<div class="review hd" style="position:absolute">
 <b>Icon set · HUD round 3 (Teral)</b> · painted SVG symbols, light from top-left, rim light, dark outline, drop shadow. Each row: in a carved 52 px slot (true size) · the same slot at 2x (104 px) · black silhouette at 52 px · black silhouette at 104 px.
 Symbols are in the TERAL3-DEFS block of this file (also saved as icons3-defs.part). Mockup only, untested in Godot.
 <span class="tag prov">PROVISIONAL</span> fish tail on the stew (Uvren look not in canon) · leaf maker's mark is decoration only.
</div>
<div class="grid">
 <div class="sec">Combat, supply, tool and material icons</div>
 {cells}
 <div class="sec">Micro-menu set (painted glyphs; on the bar they sit in 36 px carved token wells, see the strip below)</div>
 {micro_cells}
</div>
<div class="w" id="micro" style="left:24px;top:auto;bottom:24px">{tokens}</div>
<div class="w" id="micro" style="left:560px;top:auto;bottom:24px;background:#E9E4D6">{tokens_sil}</div>
<div class="abs" style="left:1100px;bottom:16px;display:flex;gap:12px">{rings}</div>
<div class="review" style="left:24px;bottom:84px">micro menu at true size (Layout A strip) · same strip as silhouettes</div>
{FONTCHECK}
</body></html>"""
    open(os.path.join(OUT, "icons3.svg.html"), "w", encoding="utf-8").write(html)
    open(os.path.join(OUT, "icons3-defs.part"), "w", encoding="utf-8").write(defs_block())

if __name__ == "__main__":
    build_css()
    build_icons_page()
    print("ok")
