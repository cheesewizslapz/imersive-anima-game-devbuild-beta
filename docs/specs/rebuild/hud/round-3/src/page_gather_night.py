# r3-gather-pilot-night.html: GATHERING IN PROGRESS (swing 3 of 3) over pilot-night.png, on teral3.css
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from build3 import FONTS, FONTCHECK, defs_block, OUT
from page_icons import MICRO, tok

def slot(i, key, sym=None, bg="ability", extra="", cls="has", title=""):
    if sym is None:
        return f'<div class="slot empty" style="--i:{i}"><b class="key">{key}</b></div>'
    t = f' title="{title}"' if title else ""
    k = f'<b class="key">{key}</b>' if key else ""
    return (f'<div class="slot {cls}" style="--i:{i}"{t}>{k}<i class="icbg {bg}"></i>'
            f'<svg class="ic" viewBox="0 0 46 46"><use href="#{sym}"/></svg>{extra}</div>')

STAGE = """
<svg id="stage" viewBox="0 0 1920 1080" aria-hidden="true">
  <defs>
    <linearGradient id="nTrunk" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#5a5348"/><stop offset=".3" stop-color="#8f8b7c"/><stop offset=".62" stop-color="#6d6a5e"/><stop offset="1" stop-color="#2f2d27"/></linearGradient>
    <linearGradient id="nWarm" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#d98a45" stop-opacity=".42"/><stop offset=".35" stop-color="#d98a45" stop-opacity="0"/></linearGradient>
    <linearGradient id="nFan" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#34483a"/><stop offset="1" stop-color="#1b281f"/></linearGradient>
    <linearGradient id="nGrey" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#4a4f52"/><stop offset=".45" stop-color="#7d8388"/><stop offset="1" stop-color="#3c4144"/></linearGradient>
  </defs>
  <!-- THAELUN stand-in: right of the cabin, in front of it (base lower than the cabin sill), night-shaded,
       warm rim on the cabin side. Crown kept dark and low-contrast; it runs off the top of the frame. -->
  <g id="thaelun">
    <ellipse cx="1336" cy="814" rx="66" ry="13" fill="#000" opacity=".5"/>
    <path d="M1312 812C1316 798 1317 786 1318 772L1354 772C1355 786 1356 798 1360 812Z" fill="url(#nTrunk)" stroke="#0B0F0C" stroke-width="2"/>
    <path d="M1318 774L1324 40H1348L1354 774Z" fill="url(#nTrunk)" stroke="#0B0F0C" stroke-width="2"/>
    <path d="M1318 774L1324 40H1348L1354 774Z" fill="url(#nWarm)"/>
    <g stroke="#26241f" stroke-width="3" fill="none">
      <path d="M1319 722Q1336 730 1353 722"/><path d="M1319 652Q1336 660 1353 652"/><path d="M1320 582Q1336 590 1352 582"/><path d="M1320 512Q1336 520 1352 512"/>
      <path d="M1321 442Q1336 449 1351 442"/><path d="M1321 372Q1336 379 1351 372"/><path d="M1322 302Q1336 309 1350 302"/><path d="M1322 232Q1336 238 1350 232"/><path d="M1323 162Q1336 168 1349 162"/><path d="M1323 98Q1336 104 1349 98"/>
    </g>
    <g stroke="#B9B6A6" stroke-width="1" fill="none" opacity=".38">
      <path d="M1323 726Q1336 732 1349 726"/><path d="M1323 656Q1336 662 1349 656"/><path d="M1324 586Q1336 592 1348 586"/><path d="M1324 516Q1336 522 1348 516"/><path d="M1325 446Q1336 452 1347 446"/>
    </g>
    <!-- chop notch on the side facing the player (two swings in), pale fresh wood -->
    <path d="M1318 664L1337 677 1318 690Z" fill="#CFC4A2" stroke="#0B0F0C" stroke-width="1.4" stroke-linejoin="round"/>
    <path d="M1320 670L1331 677 1320 684" fill="none" stroke="#8a7a58" stroke-width="1"/>
    <g fill="#B8AE8E" stroke="#0B0F0C" stroke-width=".8"><path d="M1296 650l-7-4 2 7z"/><path d="M1290 666l-9 1 6 5z"/><path d="M1300 636l-4-7-3 7z"/></g>
    <!-- dark fan crown, mostly off frame -->
    <g stroke="#0B0F0C" stroke-width="1.4" opacity=".9">
      <path d="M1336 44L1262 18A80 80 0 0 1 1290 -30Z" fill="url(#nFan)"/>
      <path d="M1336 44L1410 14A80 80 0 0 0 1384 -32Z" fill="url(#nFan)"/>
      <path d="M1336 50L1276 62A64 64 0 0 1 1280 22Z" fill="#1c2a21"/>
      <path d="M1336 50L1396 60A64 64 0 0 0 1392 20Z" fill="#1c2a21"/>
    </g>
  </g>
  <!-- gather ring, ACTIVE: cord around the base; bright arc = this tree's progress (2.4 of 3 swings = 80%) -->
  <g id="gring">
    <ellipse cx="1336" cy="812" rx="70" ry="15" fill="none" stroke="#0B0F0C" stroke-width="6" opacity=".85"/>
    <ellipse cx="1336" cy="812" rx="70" ry="15" fill="none" stroke="#7d6a48" stroke-width="2.4"/>
    <ellipse cx="1336" cy="812" rx="70" ry="15" fill="none" stroke="#F1DC9A" stroke-width="3.2" pathLength="100" stroke-dasharray="80 100"/>
    <g fill="#F1DC9A" stroke="#0B0F0C" stroke-width="1.2"><circle cx="1406" cy="812" r="3.4"/><circle cx="1301" cy="825" r="3.4"/><circle cx="1301" cy="799" r="3.4"/></g>
  </g>
  <!-- 1.8 m grey mannequin, back view, TWO-HANDED axe swing landing in the notch -->
  <g id="mannequin" transform="translate(1146 572)">
    <ellipse cx="50" cy="230" rx="44" ry="10" fill="#000" opacity=".5"/>
    <g stroke="#0B0F0C" stroke-width="2" stroke-linejoin="round">
      <path d="M33 128L28 226H43L48 132Z" fill="url(#nGrey)"/>
      <path d="M67 128L74 226H59L52 132Z" fill="url(#nGrey)"/>
      <path d="M25 36C30 31 70 31 75 36L72 74C70 92 66 104 66 116H34C34 104 30 92 28 74Z" fill="url(#nGrey)"/>
      <path d="M33 112H67L69 134H31Z" fill="#5d6265"/>
      <path d="M43 22H57V35H43Z" fill="#5d6265"/>
      <ellipse cx="52" cy="14" rx="11.5" ry="14" fill="#747a7e"/>
    </g>
    <!-- arms: both shoulders reach right to one haft -->
    <g fill="none" stroke-linecap="round" stroke-linejoin="round">
      <path d="M27 42L56 80 112 74" stroke="#0B0F0C" stroke-width="15"/>
      <path d="M27 42L56 80 112 74" stroke="#6b7175" stroke-width="10.5"/>
      <path d="M73 42L104 62 136 86" stroke="#0B0F0C" stroke-width="15"/>
      <path d="M73 42L104 62 136 86" stroke="#80868a" stroke-width="10.5"/>
    </g>
    <!-- stand-in axe (grey, not the Veyrite Axe model): haft through both hands, head in the notch -->
    <path d="M96 66L170 108" stroke="#0B0F0C" stroke-width="8" stroke-linecap="round"/>
    <path d="M96 66L170 108" stroke="#6e6a60" stroke-width="4.6" stroke-linecap="round"/>
    <path d="M160 92L176 96 178 116 162 112Z" fill="#8d9195" stroke="#0B0F0C" stroke-width="1.6" stroke-linejoin="round"/>
    <g fill="#5d6265" stroke="#0B0F0C" stroke-width="1.6"><circle cx="112" cy="75" r="6"/><circle cx="136" cy="87" r="6"/></g>
    <g fill="#4a4f52" stroke="#0B0F0C" stroke-width="1.2"><circle cx="39" cy="178" r="3.8"/><circle cx="63" cy="178" r="3.8"/></g>
    <path d="M50 36V112" stroke="#4a4f52" stroke-width="1" stroke-dasharray="3 3"/>
  </g>
</svg>
<div class="standin" style="left:1360px;top:250px">stand-in · Thaelun trunk</div>
<div class="standin" style="left:1070px;top:828px">stand-in · 1.8 m player, two-handed axe</div>
"""

def build():
    bar1 = (slot(0, "1", "ic3-measured", title="Measured Blow") + slot(1, "2") + slot(2, "3")
            + slot(3, "4", "ic3-stew", "supply", '<span class="cnt num">2</span>', title="Uvren Stew")
            + "".join(slot(i, k) for i, k in zip(range(4, 12), "567890-=")))
    bar2 = "".join(f'<div class="slot empty" style="--i:{i}"></div>' for i in range(12))
    tokens = "".join(tok(i, s, lab, k) for i, (s, lab, k) in enumerate(MICRO))
    # state key: the two slot cues at true size (not live in this state: no enemy is selected)
    key_ready = slot(0, "1", "ic3-measured")
    key_ready = key_ready.replace('class="slot has"', 'class="slot has ready"')
    key_oor = slot(1, "1", "ic3-measured", extra='<svg class="range" viewBox="-2 -2 22 18"><use href="#ic3-oor" width="18" height="14"/></svg><span class="plate why">Too far away</span>')
    key_oor = key_oor.replace('class="slot has"', 'class="slot has oor"')

    html = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=1920">
<title>Night Gathering HUD</title>
{FONTS}
<link rel="stylesheet" href="teral3.css">
</head>
<!--
  Round 3: GATHERING IN PROGRESS, night, over a real pilot screenshot (pilot-night.png). Readability test only.
  Gathering option A (Tyler 2026-10-27). One gather card everywhere: the step list.
  Canon numbers: Thaelun node R01 yield 3, 15 Woodcutting XP per tree; SK08 Lv 1 xp_to_next 104.
  +5 XP per swing and "stopping keeps progress" are PROVISIONAL. Lv 1 bar from OPEN_LOADOUT_CL01.
  Target frame hidden: no enemy selected, and picking a resource never changes the selected enemy.
  Mockup only, untested in Godot.
-->
<body class="hud bg-night">
{defs_block()}
{STAGE}

<!-- per-swing feedback over the world, on plates: the 2nd swing landing (bag now x2) -->
<div class="yield-pop plate" style="left:1376px;top:560px;font-size:var(--t-l);padding:3px 10px">
  <svg width="22" height="22" viewBox="0 0 46 46"><use href="#ic3-timber"/></svg>+1 Thaelun timber</div>
<div class="yield-pop plate" style="left:1398px;top:600px;padding:2px 9px"><span style="color:var(--xp-l)">+5 Woodcutting XP</span></div>

<!-- ======================= REVIEW NOTES (not HUD) ======================= -->
<div class="review" id="bg-label">Background: <b>real pilot screenshot (night)</b> · <b>readability test only</b> (MQ01 at 21:40 is not a real quest time) · state: <b>gathering in progress, swing 3 of 3</b> · <span id="fontstatus">font check did not run</span></div>
<div class="review" style="left:24px;top:180px;width:330px;padding:6px 9px 7px">
  <div style="font-weight:700;margin-bottom:3px">Review notes · not part of the HUD</div>
  <ul>
    <li><span class="tag">STAND-IN</span>grey mannequin and axe (back view, two hands), Thaelun trunk (the pilot's real Thaelun replaces it in engine), portrait bust</li>
    <li><span class="tag prov">PROVISIONAL</span>15 Woodcutting XP per tree = +5 per swing. Canon conflict (skill_activity_specs "15 XP per yield" vs node R01) is a question for Tyler</li>
    <li><span class="tag prov">PROVISIONAL</span>stopping keeps progress; press E again to finish</li>
    <li><span class="tag prov">PROVISIONAL</span>road patch slot on the player frame is EMPTY at the start (canon gap); the keepsake charm is display only (ch24), shown only if one was carried (ch32)</li>
    <li><span class="tag clash">KEY PENDING</span>hints key drawn as <b>?</b>: H opens Housing today</li>
    <li>Hint slip follows the quest step; the chop how-to sits on the gather card, which only shows while a Thaelun is targeted</li>
    <li>Target frame hidden: no enemy selected; picking a resource never changes the selected enemy</li>
    <li>Lv 1 bar: Measured Blow and Uvren Stew ×2 only (OPEN_LOADOUT_CL01); Shield Turn and Iron Guard live in the spellbook</li>
    <li>Clock 21:40 and bag 5/16 are placeholders</li>
  </ul>
</div>

<!-- STATE KEY: the two slot cues at true size; not live here because no enemy is selected -->
<div class="review" style="left:24px;top:604px;width:330px;height:164px;padding:6px 9px">
  <div style="font-weight:700">Slot cues · reference, not live in this state</div>
  <div style="position:absolute;left:176px;top:44px;width:150px;line-height:16px">
    <b>Left:</b> ready = straw/brass edge flash (not teal; teal is Anima only).<br>
    <b>Right:</b> out of range = dashed well, range glyph, and "Too far away" when pressed.</div>
</div>
<div class="roll" style="left:34px;top:676px;width:148px;z-index:62">
  <i class="cap l"></i><i class="cap r"></i><i class="hem t"></i><i class="hem b"></i>{key_ready}{key_oor}</div>

<!-- ======================= PLAYER FRAME (carved board, cord rim, strap with empty patch slot + keepsake) ======================= -->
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
  <div class="strap3"><i class="seam v l"></i><i class="seam v r"></i><i class="rivet" style="left:11px;top:5px"></i>
    <div class="patch3" title="Road patch slot (empty)"></div><i class="ring-eye"></i>
    <svg class="charm3" viewBox="0 0 26 44"><use href="#kp3-token"/></svg></div>
</div>
<div class="standin dark" style="left:36px;top:102px;line-height:14px;padding:0 4px">stand-in</div>

<!-- target frame: hidden (no enemy selected) -->
<div class="review" style="left:1000px;top:30px;width:300px;line-height:16px">Target frame: <b>none</b>. Chopping a Thaelun does not select it as an enemy.</div>

<!-- ======================= GATHER CARD: the step list, swing 3 of 3 ======================= -->
<div class="w panel corded" id="gather" style="left:436px;top:300px">
  <i class="br tl"></i><i class="br tr"></i><i class="cordwrap bl"></i><i class="cordwrap bR"></i>
  <div class="gather-top"><i class="seam"></i></div><div class="gather-hem"></div>
  <div class="abs" style="left:14px;top:6px">
    <div class="dispT" style="font-size:22px;line-height:1.05">Thaelun</div>
    <div class="sub" style="color:var(--fibre)">Timber tree · pale segmented trunk</div>
  </div>
  <div style="position:relative;padding:70px 12px 12px">
    <div style="display:flex;justify-content:space-between;align-items:baseline;margin-bottom:5px">
      <span style="font:700 var(--t-l) var(--sans);color:var(--fibre)">Chopping · swing 3 of 3</span></div>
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
      <div style="display:flex;align-items:center;gap:6px;margin-top:5px">
        <svg width="20" height="20" viewBox="0 0 46 46"><use href="#ic3-axe"/></svg><span>Veyrite Axe (two-handed, tool slot) · your share regrows in 5 min</span></div>
    </div>
  </div>
</div>

<!-- ======================= MINIMAP: carved rim; homestead ahead, chosen Thaelun at right, camp pin north ======================= -->
<div class="w" id="minimap">
  <div class="panel corded region"><span class="dispT">First Hearth Country</span></div>
  <svg class="map" viewBox="0 0 200 206">
    <defs><clipPath id="mmClipN"><circle cx="100" cy="103" r="83"/></clipPath>
      <radialGradient id="mmFaceN" cx=".45" cy=".4" r=".7"><stop offset="0" stop-color="#26301f"/><stop offset="1" stop-color="#11170f"/></radialGradient></defs>
    <g clip-path="url(#mmClipN)">
      <rect x="0" y="0" width="200" height="206" fill="url(#mmFaceN)"/>
      <path d="M40 206C30 170 40 120 60 96 76 76 98 62 122 60 148 60 166 84 166 112 166 150 152 182 140 206" fill="none" stroke="#EFE6CF" stroke-width="1" stroke-dasharray="2 3" opacity=".45"/>
      <path d="M164 40C152 62 160 84 148 102 138 118 150 140 140 176" fill="none" stroke="#3E6E78" stroke-width="5" opacity=".6"/>
      <path d="M98 206C96 180 102 160 100 138 98 118 104 96 100 80 98 62 110 50 132 32" fill="none" stroke="#E6DDC2" stroke-width="2.6"/>
      <g fill="none" stroke="#C9C1A8" stroke-width="1.4" opacity=".75"><circle cx="72" cy="120" r="3.2"/><circle cx="66" cy="142" r="3.2"/><circle cx="130" cy="140" r="3.2"/><circle cx="76" cy="84" r="3.2"/><circle cx="140" cy="80" r="3.2"/></g>
      <path d="M84 76L94 68 104 76V86H84Z" fill="#5e4129" stroke="#0B0F0C" stroke-width="1.2"/>
      <circle cx="109" cy="80" r="5" fill="#E3A548" opacity=".3"/><rect x="106.5" y="76" width="5" height="8" rx="1.3" fill="#E3A548" stroke="#0B0F0C" stroke-width="1"/>
      <circle cx="118" cy="98" r="4.4" fill="#E8DDBB" stroke="#0B0F0C" stroke-width="1.2"/>
      <circle cx="118" cy="98" r="7.6" fill="none" stroke="#F1DC9A" stroke-width="1.5"/>
      <circle cx="134" cy="38" r="15" fill="#D8BD79" fill-opacity=".10" stroke="#D8BD79" stroke-width="1.4" stroke-dasharray="3 3"/>
      <use href="#g-knotpin" x="125" y="29" width="18" height="18"/>
      <path d="M100 96L107.5 114 100 109.5 92.5 114Z" fill="#F6EDD3" stroke="#0B0F0C" stroke-width="1.6" stroke-linejoin="round" transform="rotate(14 100 105)"/>
    </g>
    <use href="#rim3-map" x="0" y="3" width="200" height="200"/>
  </svg>
  <div class="stud" style="left:88px;top:30px">N</div>
  <div class="plate num" style="position:absolute;left:72px;top:226px">21:40</div>
</div>

<!-- ======================= QUEST TRACKER + hint tied to the current objective ======================= -->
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
    Follow the path north out of the gate; the knot pin on your map marks the camp.
    <div class="foot"><span class="kbd">?</span>hides hints · safety prompts stay</div>
  </div>
</div>

<!-- CHAT collapsed -->
<div class="w panel quiet collapsed nogroove" id="chat">
  <div class="chatin"><svg width="16" height="13" viewBox="0 0 20 16" style="color:var(--straw-d)"><use href="#g-curl"/></svg>Press Enter to chat<span class="unread">General</span></div>
</div>

<!-- ACTION BARS: Lv 1 shows only what is learned + canon supplies -->
<div class="roll faded" id="bar2"><i class="cap l"></i><i class="cap r"></i><i class="hem t"></i><i class="hem b"></i>{bar2}</div>
<div class="roll" id="bar1"><i class="cap l"></i><i class="cap r"></i><i class="hem t"></i><i class="hem b"></i>{bar1}</div>

<!-- BAGS -->
<div class="w panel quiet nogroove" id="bags">
  <svg class="pouch" style="left:12px" viewBox="0 0 32 40">
    <path d="M8 9C4 14 3 21 4 27 5 32 10 34 16 34S27 32 28 27C29 21 28 14 24 9Z" fill="url(#t3-leather)" stroke="#0B0F0C" stroke-width="1.8"/>
    <path d="M9 9H23" stroke="#D8BD79" stroke-width="2.6"/><path d="M12 9C10 5 13 3 16 6 19 3 22 5 20 9" stroke="#D8BD79" stroke-width="1.6" fill="none"/>
    <path d="M8 15C7 20 7 25 9 29" stroke="#F1E3BD" stroke-width="1.3" fill="none" opacity=".6"/>
  </svg>
  <span class="pouch-n num" style="left:6px">5/16</span>
  <div class="pouch-add" style="left:54px">+</div><div class="pouch-add" style="left:86px">+</div>
  <div class="pouch-add" style="left:118px">+</div><div class="pouch-add" style="left:150px">+</div>
</div>

<div class="w" id="micro">{tokens}</div>
<div class="w" id="xp"><div class="groove" style="--v:.548"><div class="fill xp"></div><div class="seg"></div></div><div class="lab num">Lv 1 · 120 / 219 XP</div></div>
{FONTCHECK}
</body></html>"""
    open(os.path.join(OUT, "r3-gather-pilot-night.html"), "w", encoding="utf-8").write(html)

if __name__ == "__main__":
    build(); print("ok")
