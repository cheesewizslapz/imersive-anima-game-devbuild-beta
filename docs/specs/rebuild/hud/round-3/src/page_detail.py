# r3-detail-sheet.html: close-up detail sheet at 2x on a plain dark background (review page, not a game state)
# Every component is the same markup as r3-components-check.html, drawn inside a zoom:2 box so the
# browser re-lays it out at double size (vectors and grain stay sharp, nothing is bitmap-scaled).
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build3 import FONTS, FONTCHECK, defs_block, OUT


def slot(sym, bg, key, cls, extra=""):
    k = f'<b class="key">{key}</b>' if key else ""
    return (f'<div class="slot {cls}" style="left:0;top:0">{k}<i class="icbg {bg}"></i>'
            f'<svg class="ic" viewBox="0 0 46 46"><use href="#{sym}"/></svg>{extra}</div>')


LOCK = '<svg class="lock" viewBox="0 0 18 20"><use href="#ic3-lock"/></svg>'
OOR = ('<svg class="range" viewBox="-2 -2 22 18"><use href="#ic3-oor" width="18" height="14"/></svg>'
       '<span class="plate why">Too far away</span>')

SLOTS = [
    (slot("ic3-measured", "ability", "1", "has"), "usable", "baseline: raised bezel, sunk well"),
    (slot("ic3-measured", "ability", "1", "has ready"), "ready", "straw/brass edge flash, not teal"),
    (slot("ic3-measured", "ability", "1", "has", '<i class="cd num" style="--p:62">5</i>'), "cooldown", "dark sweep + seconds left"),
    (slot("ic3-measured", "ability", "1", "has oor", OOR), "out of range", "dashed well + range glyph + plate"),
    (slot("ic3-ironguard", "ability", "3", "has locked", LOCK + '<span class="req">Lv 5</span>'), "locked", "Iron Guard: grey, padlock, level"),
]


def build():
    slots = "".join(
        f'<div class="sbox" style="left:{16 + i * 132}px"><div class="z2">{s}</div></div>'
        f'<div class="scap" style="left:{i * 132}px"><b>{n}</b><br>{note}</div>'
        for i, (s, n, note) in enumerate(SLOTS))
    html = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=1920">
<title>Teral Detail Sheet</title>
{FONTS}
<link rel="stylesheet" href="teral3.css">
<style>
 body.sheet{{background:#121613;background-image:radial-gradient(circle at 50% 0,#1a201c,#0e110f 75%)}}
 .z2{{position:absolute;left:0;top:0;zoom:2}}
 .zone{{position:absolute}}
 .lbl{{position:absolute;font:700 15px/18px var(--sans);color:#fff;letter-spacing:.02em;white-space:nowrap}}
 .lbl span{{font-weight:400;color:#C9C3B2;font-size:13px}}
 .sbox{{position:absolute;top:0;width:104px;height:104px}}
 .scap{{position:absolute;top:122px;width:136px;text-align:center;font:400 12px/15px var(--sans);color:#C9C3B2}}
 .scap b{{color:#fff;font-size:13px}}
 .divider{{position:absolute;width:1px;background:rgba(255,255,255,.10)}}
</style></head>
<body class="hud sheet">
{defs_block()}
<div class="review" id="bg-label">Background: plain dark (no painting) · <b>close-up detail sheet, every part at 2x</b> (1 css px = 2 screen px) · same markup as r3-components-check · mockup only, untested in Godot · <span id="fontstatus">font check did not run</span></div>

<div class="divider" style="left:715px;top:40px;height:1020px"></div>
<div class="divider" style="left:1368px;top:40px;height:1020px"></div>

<!-- ============ PLAYER FRAME with keepsake + empty road-patch slot ============ -->
<div class="lbl" style="left:24px;top:34px">Player frame <span>· carved bevel, inset groove, cord rim, riveted brackets, corner lashing, maker's mark</span></div>
<div class="zone" style="left:24px;top:50px;width:690px;height:330px">
 <div class="z2" style="width:340px;height:165px">
  <div class="w panel corded" id="player" style="left:10px;top:10px">
    <i class="br tl"></i><i class="br tr"></i><i class="cordwrap bl"></i>
    <svg class="ring" viewBox="0 0 86 86"><use href="#ring3-cord"/></svg>
    <div class="portrait"><svg width="60" height="60" viewBox="0 0 60 60"><use href="#bust"/></svg></div>
    <div class="lvl"><svg width="30" height="30" viewBox="0 0 30 30"><use href="#lvl3-seal"/></svg><b>1</b></div>
    <div class="nameplate recess"><span class="name">Aren</span><span class="sub">Warrior</span></div>
    <div class="groove hpbar" style="--v:1"><div class="fill hp"></div><div class="ticks"></div><div class="val num">100 / 100</div></div>
    <div class="groove resbar notched" style="--v:0"><div class="fill resolve"></div></div>
    <div class="reslabel num">Resolve 0 / 100</div>
    <div class="dodge"><div class="pips"><i class="pip"></i><i class="pip"></i></div><span class="lab">Dodge 2/2</span></div>
    <i class="mark3" style="left:196px;top:68px;opacity:.85"></i>
    <div class="strap3"><i class="seam v l"></i><i class="seam v r"></i><i class="rivet" style="left:11px;top:5px"></i>
      <div class="patch3" title="Road patch slot (empty)"></div><i class="ring-eye"></i>
      <svg class="charm3" viewBox="0 0 26 44"><use href="#kp3-token"/></svg></div>
  </div>
  <div class="standin dark" style="left:22px;top:90px;line-height:14px;padding:0 4px">stand-in</div>
 </div>
</div>
<div class="review" style="left:24px;top:318px;width:560px;line-height:16px">
 <span class="tag prov">PROVISIONAL</span><b>road-patch slot</b> on the strap is EMPTY at the start; patches from the peoples come later (canon gap, not designed).
 <b>Keepsake charm</b> hangs below: display only, no stat (ch24 "a keepsake may be displayed"); family-token version drawn, letter and small-tool versions not drawn.
</div>

<!-- ============ ACTION SLOT STATES ============ -->
<div class="lbl" style="left:24px;top:378px">Carved action slot, one per state <span>· Measured Blow sword icon; locked = Iron Guard</span></div>
<div class="zone" style="left:24px;top:462px;width:676px;height:160px">{slots}</div>

<!-- ============ TOOLTIP with grade letter ============ -->
<div class="lbl" style="left:24px;top:634px">Item tooltip with grade letter <span>· four riveted brackets, carved board</span></div>
<div class="zone" style="left:24px;top:650px;width:676px;height:420px">
 <div class="z2" style="width:330px;height:180px">
  <div class="w panel tip" style="left:8px;top:8px;width:292px">
    <i class="br tl"></i><i class="br tr"></i><i class="br bl"></i><i class="br bR"></i>
    <div style="display:flex;gap:10px;align-items:flex-start;margin-bottom:6px">
      <div class="cell" style="width:50px;height:50px"><i class="icbg ability" style="position:absolute;inset:0"></i><svg style="position:absolute;left:0;top:0" width="46" height="46" viewBox="0 0 46 46"><use href="#ic3-measured"/></svg></div>
      <div style="flex:1">
        <h5>Veyrite Longsword</h5>
        <div class="row" style="justify-content:flex-start;gap:6px;margin-top:2px"><span class="grade D">D</span><span>Grade D · upgrade tier 1</span></div>
      </div>
    </div>
    <div class="row"><span>Weapon · longsword</span><span>Lv 1</span></div>
    <div class="row"><span>Power</span><b style="color:var(--fibre)" class="num">9</b></div>
    <div class="row"><span>Affix slots</span><b style="color:var(--fibre)" class="num">0</b></div>
    <div class="row"><span>Warrior · Ninja · Warden</span><span>tradeable until equipped</span></div>
    <div style="margin-top:7px;padding-top:6px;border-top:1px dashed rgba(216,189,121,.35)">
      <div class="sub" style="margin-bottom:4px">Grade ladder · affix slots</div>
      <div style="display:flex;gap:4px;align-items:center">
        <span class="grade D" style="outline:2px solid var(--fibre);outline-offset:1px">D 0</span>
        <span class="grade C">C 1</span><span class="grade B">B 2</span><span class="grade A">A 3</span><span class="grade S">S 4</span><span class="grade L">Legendary 4</span>
      </div>
    </div>
  </div>
 </div>
</div>

<!-- ============ GATHER CARD (option A, step list) ============ -->
<div class="lbl" style="left:724px;top:34px">Gather card, option A step list <span>· stitched hem, cord lashings at all four corners</span></div>
<div class="zone" style="left:724px;top:64px;width:640px;height:700px">
 <div class="z2" style="width:320px;height:350px">
  <div class="w panel corded" id="gather" style="left:0;top:4px">
    <i class="br tl"></i><i class="br tr"></i><i class="cordwrap bl"></i><i class="cordwrap bR"></i>
    <div class="gather-top"><i class="seam"></i></div><div class="gather-hem"></div>
    <div class="abs" style="left:14px;top:6px">
      <div class="dispT" style="font-size:22px;line-height:1.05">Thaelun</div>
      <div class="sub" style="color:var(--fibre)">Timber tree · pale segmented trunk</div>
    </div>
    <div style="position:relative;padding:70px 12px 12px">
      <ul class="steps">
        <li class="done"><span class="sn">1</span>1 · done<div class="groove bar" style="position:relative;--v:1"><div class="fill work"></div></div></li>
        <li class="done"><span class="sn">2</span>2 · done<div class="groove bar" style="position:relative;--v:1"><div class="fill work"></div></div></li>
        <li class="now"><span class="sn">3</span>3 · chopping<div class="groove bar" style="position:relative;--v:.4"><div class="fill work"></div></div></li>
      </ul>
      <div class="field" style="display:flex;align-items:center;gap:10px;padding:6px 8px;margin-bottom:10px">
        <div class="cell"><svg style="position:absolute;left:0;top:0;width:40px;height:40px" viewBox="0 0 46 46"><use href="#ic3-timber"/></svg></div>
        <div style="flex:1"><div style="font:700 var(--t-l) var(--sans)">Thaelun timber <span class="num">×2 of 3</span></div>
          <div class="sub">into your bag</div></div>
      </div>
      <div style="display:flex;justify-content:space-between;font-size:var(--t-min);margin-bottom:3px">
        <span style="font-weight:700">Woodcutting Lv 1 · XP</span><span class="num" style="color:var(--fibre-2)"><b style="color:var(--xp-l)">+5</b> per swing · 10 / 104</span></div>
      <div class="groove" style="position:relative;height:10px;margin-bottom:11px;--v:.096"><div class="fill xp"></div><div class="ticks"></div></div>
      <div style="display:flex;gap:10px">
        <div class="btn focus" style="flex:1.25"><span class="kbd">E</span>Chopping…</div>
        <div class="btn sec" style="flex:1">Examine</div>
      </div>
      <div style="margin-top:9px;padding-top:7px;border-top:1px dashed rgba(216,189,121,.35);font-size:var(--t-min);line-height:17px;color:var(--fibre-2)">
        Press <b style="color:var(--fibre)">E</b> once to chop all 3 swings. Moving stops it.<br>Stopping keeps progress: press E again to finish.
      </div>
    </div>
  </div>
 </div>
</div>

<!-- review notes -->
<div class="review" style="left:724px;top:790px;width:630px;line-height:17px">
 <b>What to judge here</b> (Tyler): carving depth on the boards (bevel lit top-left, groove inside the edge), grain and knots (measured 6.4% value variation mid-panel, 8.0% whole board: low end of the 6-10% target),
 lighter worn edges, stitching on the gather hem and strap, cord rim and corner lashings, domed brass rivets, stamped maker's mark, and whether each icon reads at slot size.
 <ul style="margin-top:4px">
  <li><span class="tag prov">PROVISIONAL</span>15 Woodcutting XP per tree = 5 per swing · stopping keeps progress. Canon conflict (R01 node XP vs skill spec) still to be written into OPEN-QUESTIONS.md.</li>
  <li><span class="tag prov">PROVISIONAL</span>ready flash colour · maker's mark is decoration only, no lore.</li>
  <li><span class="tag gap">STAND-IN</span>portrait bust (grey) · tooltip uses the Measured Blow sword art: no Longsword item icon is drawn yet.</li>
  <li>Tooltip data from round 2 starter loadout (grade D, tier 1, power 9, 0 affix slots). Grades: B green ≠ friendly blue.</li>
 </ul>
</div>

<!-- ============ MINIMAP RIM ============ -->
<div class="lbl" style="left:1392px;top:34px">Minimap rim + region board <span>· carved rim, N stud, clock plate</span></div>
<div class="zone" style="left:1430px;top:70px;width:448px;height:520px">
 <div class="z2" style="width:224px;height:260px">
  <div class="w" id="minimap" style="left:6px;top:4px">
    <div class="panel corded region"><span class="dispT">First Hearth Country</span></div>
    <svg class="map" viewBox="0 0 200 206">
      <defs><clipPath id="mmClipD"><circle cx="100" cy="103" r="83"/></clipPath>
        <radialGradient id="mmFaceD" cx=".45" cy=".4" r=".7"><stop offset="0" stop-color="#3A4B33"/><stop offset="1" stop-color="#1A2418"/></radialGradient></defs>
      <g clip-path="url(#mmClipD)">
        <rect x="0" y="0" width="200" height="206" fill="url(#mmFaceD)"/>
        <path d="M150 30C140 70 160 110 140 190" stroke="#3E6E78" stroke-width="7" fill="none" opacity=".75"/>
        <path d="M100 190C96 150 104 120 98 96S108 60 112 40" stroke="#E6DDC2" stroke-width="3.2" fill="none"/>
        <g fill="none" stroke="#C9C1A8" stroke-width="1.6" opacity=".8"><circle cx="70" cy="80" r="3.4"/><circle cx="62" cy="120" r="3.4"/><circle cx="80" cy="150" r="3.4"/><circle cx="128" cy="110" r="3.4"/><circle cx="122" cy="140" r="3.4"/></g>
        <use href="#g-knotpin" x="103" y="40" width="20" height="20"/>
        <path d="M100 104L94 118L100 114L106 118Z" fill="#F6EDD3" stroke="#0B0F0C" stroke-width="1.4"/>
      </g>
      <use href="#rim3-map" x="0" y="3" width="200" height="200"/>
    </svg>
    <div class="stud" style="left:88px;top:30px">N</div>
    <div class="plate num" style="position:absolute;left:72px;top:226px">08:12</div>
  </div>
 </div>
</div>

<!-- ============ QUEST CARD ============ -->
<div class="lbl" style="left:1392px;top:612px">Quest card <span>· tracked, knot pin, maker's mark</span></div>
<div class="zone" style="left:1392px;top:642px;width:500px;height:400px">
 <div class="z2" style="width:250px;height:200px">
  <div class="w" id="tracker" style="left:0;top:4px;width:246px">
    <div class="card tracked">
      <svg class="kind" viewBox="0 0 20 20"><use href="#g-knotpin"/></svg>
      <h4>A Fire of Your Own</h4>
      <div class="sub" style="margin:-1px 0 5px">Main story</div>
      <div class="stage">Follow a usable path to a first camp and inspect its water and shelter</div>
      <div class="obj"><span class="box"></span><span>Inspect the water marker</span><span class="n num">0/1</span></div>
      <div class="obj"><span class="box"></span><span>Inspect the dry shelter marker</span><span class="n num">0/1</span></div>
      <i class="mark3"></i>
    </div>
  </div>
 </div>
</div>
{FONTCHECK}
</body></html>"""
    open(os.path.join(OUT, "r3-detail-sheet.html"), "w", encoding="utf-8").write(html)


if __name__ == "__main__":
    build()
    print("ok")
