# r3-components-check.html: every carved frame from teral3.css at its Layout A spot (check page, not a game state)
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build3 import FONTS, FONTCHECK, defs_block, OUT
from page_icons import MICRO, tok

def build():
    bar1 = ('<div class="slot has" style="--i:0"><b class="key">1</b><i class="icbg ability"></i><svg class="ic" viewBox="0 0 46 46"><use href="#ic3-measured"/></svg></div>'
            '<div class="slot empty" style="--i:1"><b class="key">2</b></div><div class="slot empty" style="--i:2"><b class="key">3</b></div>'
            '<div class="slot has" style="--i:3"><b class="key">4</b><i class="icbg supply"></i><svg class="ic" viewBox="0 0 46 46"><use href="#ic3-stew"/></svg><span class="cnt num">2</span></div>'
            + "".join(f'<div class="slot empty" style="--i:{i}"><b class="key">{k}</b></div>' for i, k in zip(range(4, 12), "567890-=")))
    bar2 = "".join(f'<div class="slot empty" style="--i:{i}"></div>' for i in range(12))
    tokens = "".join(tok(i, s, lab, k) for i, (s, lab, k) in enumerate(MICRO))
    html = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=1920">
<title>Teral Frames Check</title>
{FONTS}
<link rel="stylesheet" href="teral3.css">
</head>
<body class="hud bg-painting">
{defs_block()}
<div class="review" id="bg-label">Background: forest-visual-target-v02.png (painting) · <b>component check page</b>: every round-3 frame at its Layout A spot, so states are mixed on purpose · <span id="fontstatus">font check did not run</span></div>

<!-- PLAYER FRAME: carved board, cord rim, brackets on top, cord lashing at the bottom, maker's mark -->
<div class="w panel corded" id="player">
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
  <!-- kit strap: empty road-patch slot + display-only keepsake -->
  <div class="strap3"><i class="seam v l"></i><i class="seam v r"></i><i class="rivet" style="left:11px;top:5px"></i>
    <div class="patch3" title="Road patch slot (empty)"></div><i class="ring-eye"></i>
    <svg class="charm3" viewBox="0 0 26 44"><use href="#kp3-token"/></svg></div>
</div>
<div class="standin dark" style="left:36px;top:102px;line-height:14px;padding:0 4px">stand-in</div>
<div class="review" style="left:364px;top:28px;width:250px;line-height:16px">
 <span class="tag prov">PROVISIONAL</span><b>road patch slot</b>, EMPTY at the start; patches from the peoples come later (canon gap, not designed).<br>
 <b>keepsake charm</b>: display only (ch24 "a keepsake may be displayed"), no stat; shown only if one was carried. Family-token variant drawn.
</div>

<!-- TARGET: Ruvashi, neutral. No level or HP numbers until Tyler sets them. -->
<div class="w panel corded" id="target">
  <i class="br tl"></i><i class="br tr"></i><i class="cordwrap bR"></i>
  <svg class="ring neutral" viewBox="0 0 86 86"><use href="#ring3-band"/></svg>
  <div class="portrait" style="background:radial-gradient(circle at 50% 35%,#5a605c,#2a2f2c)"></div>
  <div class="lvl"><svg width="30" height="30" viewBox="0 0 30 30"><use href="#lvl3-seal"/></svg><b>?</b></div>
  <div class="nameplate recess"><span class="name">Ruvashi</span><span class="reaction neutral">Neutral · territorial</span></div>
  <div class="groove hpbar" style="--v:1"><div class="fill neutral"></div><div class="ticks"></div><div class="val">level pending Tyler</div></div>
  <div class="meta">Warns: raised tail, short bark</div>
  <i class="mark3" style="left:206px;top:66px;opacity:.85"></i>
</div>
<div class="standin dark" style="left:1394px;top:102px;line-height:14px;padding:0 4px">stand-in</div>

<!-- MINIMAP: carved rim, region on a corded board -->
<div class="w" id="minimap">
  <div class="panel corded region"><span class="dispT">First Hearth Country</span></div>
  <svg class="map" viewBox="0 0 200 206">
    <defs><clipPath id="mmClip3"><circle cx="100" cy="103" r="84"/></clipPath>
      <radialGradient id="mmFace" cx=".45" cy=".4" r=".7"><stop offset="0" stop-color="#3A4B33"/><stop offset="1" stop-color="#1A2418"/></radialGradient></defs>
    <g clip-path="url(#mmClip3)">
      <rect x="0" y="0" width="200" height="206" fill="url(#mmFace)"/>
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

<!-- QUEST TRACKER + hint tied to the current objective -->
<div class="w" id="tracker">
  <div class="panel head nogroove" style="position:relative"><span class="dispT">Quests</span><span class="sub">L · log</span></div>
  <div class="card tracked">
    <svg class="kind" viewBox="0 0 20 20"><use href="#g-knotpin"/></svg>
    <h4>A Fire of Your Own</h4>
    <div class="sub" style="margin:-1px 0 5px">Main story</div>
    <div class="stage">Follow a usable path to a first camp and inspect its water and shelter</div>
    <div class="obj"><span class="box"></span><span>Inspect the water marker</span><span class="n num">0/1</span></div>
    <div class="obj"><span class="box"></span><span>Inspect the dry shelter marker</span><span class="n num">0/1</span></div>
    <i class="mark3"></i>
  </div>
  <div class="card hint">
    <svg class="lamp" viewBox="0 0 14 18"><use href="#g-lantern"/></svg>
    <span class="hl">Hint</span>
    Follow the path out of the gate; the knot pin on your map marks the camp.
    <div class="foot"><span class="kbd">H</span>hides hints · safety prompts stay</div>
  </div>
</div>

<!-- GATHER CARD (option A, step list) -->
<div class="w panel corded" id="gather" style="left:436px;top:300px">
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
<div class="review" style="left:436px;top:640px;width:318px;line-height:16px"><span class="tag prov">PROVISIONAL</span>15 Woodcutting XP per tree = 5 per swing · stopping keeps progress. Canon conflict (R01 node XP vs skill spec) is logged for Tyler.</div>

<!-- CHAT collapsed -->
<div class="w panel quiet collapsed nogroove" id="chat">
  <div class="chatin"><svg width="16" height="13" viewBox="0 0 20 16" style="color:var(--straw-d)"><use href="#g-curl"/></svg>Press Enter to chat<span class="unread">General</span></div>
</div>

<!-- ACTION BARS: Lv 1 shows only what is learned + canon supplies -->
<div class="roll faded" id="bar2"><i class="cap l"></i><i class="cap r"></i><i class="hem t"></i><i class="hem b"></i>{bar2}</div>
<div class="roll" id="bar1"><i class="cap l"></i><i class="cap r"></i><i class="hem t"></i><i class="hem b"></i>{bar1}</div>

<div class="w" id="micro">{tokens}</div>
<div class="w" id="xp"><div class="groove" style="--v:.548"><div class="fill xp"></div><div class="seg"></div></div><div class="lab num">Lv 1 · 120 / 219 XP</div></div>
{FONTCHECK}
</body></html>"""
    open(os.path.join(OUT, "r3-components-check.html"), "w", encoding="utf-8").write(html)

if __name__ == "__main__":
    import build3, page_icons
    build3.build_css(); page_icons.build(); build(); print("ok")
