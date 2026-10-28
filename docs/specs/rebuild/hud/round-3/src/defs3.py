# Teral round 3: SVG defs (gradients, filters, symbols). Imported by build3.py.
import math

INK = "#0B0F0C"

def f(v):
    return f"{v:.2f}".rstrip("0").rstrip(".")

GRADIENTS = f"""
  <!-- ===== round-3 paint: light from top-left everywhere ===== -->
  <linearGradient id="t3-steelL" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#FFFFFF"/><stop offset=".5" stop-color="#DDE3E0"/><stop offset="1" stop-color="#A9B3B0"/></linearGradient>
  <linearGradient id="t3-steelD" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#8E9997"/><stop offset=".6" stop-color="#5E6967"/><stop offset="1" stop-color="#3A4341"/></linearGradient>
  <linearGradient id="t3-steel" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#F4F6F2"/><stop offset=".35" stop-color="#C3CAC6"/><stop offset=".72" stop-color="#7C8784"/><stop offset="1" stop-color="#3E4745"/></linearGradient>
  <radialGradient id="t3-steelR" cx=".34" cy=".3" r=".8"><stop offset="0" stop-color="#FFFFFF"/><stop offset=".35" stop-color="#C9D0CD"/><stop offset="1" stop-color="#4A5452"/></radialGradient>
  <linearGradient id="t3-iron" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#C8CFCC"/><stop offset=".38" stop-color="#8A9492"/><stop offset=".75" stop-color="#525B59"/><stop offset="1" stop-color="#2B3130"/></linearGradient>
  <linearGradient id="t3-brass" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FBEBB4"/><stop offset=".32" stop-color="#D9B568"/><stop offset=".72" stop-color="#94702F"/><stop offset="1" stop-color="#523A16"/></linearGradient>
  <linearGradient id="t3-brassH" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#FBEBB4"/><stop offset=".4" stop-color="#D2AC5C"/><stop offset="1" stop-color="#6B4E1E"/></linearGradient>
  <radialGradient id="t3-brassR" cx=".34" cy=".3" r=".8"><stop offset="0" stop-color="#FFF6D2"/><stop offset=".35" stop-color="#D9B568"/><stop offset="1" stop-color="#5A4018"/></radialGradient>
  <linearGradient id="t3-vey" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#F0E6C4"/><stop offset=".35" stop-color="#B6A276"/><stop offset=".75" stop-color="#76633F"/><stop offset="1" stop-color="#3E321E"/></linearGradient>
  <linearGradient id="t3-wood" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#DDAE72"/><stop offset=".4" stop-color="#A3713E"/><stop offset=".8" stop-color="#613F21"/><stop offset="1" stop-color="#3A2412"/></linearGradient>
  <linearGradient id="t3-woodH" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#D9A86C"/><stop offset=".45" stop-color="#94633A"/><stop offset="1" stop-color="#4A2E17"/></linearGradient>
  <linearGradient id="t3-woodV" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#C4925A"/><stop offset=".55" stop-color="#7E5530"/><stop offset="1" stop-color="#3E2714"/></linearGradient>
  <radialGradient id="t3-woodR" cx=".34" cy=".3" r=".85"><stop offset="0" stop-color="#E2B57C"/><stop offset=".5" stop-color="#94633A"/><stop offset="1" stop-color="#3E2714"/></radialGradient>
  <linearGradient id="t3-leatherH" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#9A6640"/><stop offset=".5" stop-color="#6A4024"/><stop offset="1" stop-color="#341E0E"/></linearGradient>
  <linearGradient id="t3-leather" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#B0583E"/><stop offset=".45" stop-color="#7A3424"/><stop offset="1" stop-color="#3A160F"/></linearGradient>
  <linearGradient id="t3-cloth" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#B49276"/><stop offset=".5" stop-color="#7A5A46"/><stop offset="1" stop-color="#3E2A20"/></linearGradient>
  <linearGradient id="t3-sack" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#E2CB98"/><stop offset=".5" stop-color="#B0925C"/><stop offset="1" stop-color="#5E4826"/></linearGradient>
  <linearGradient id="t3-parch" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FBF1D6"/><stop offset=".55" stop-color="#E0CB98"/><stop offset="1" stop-color="#9C8458"/></linearGradient>
  <linearGradient id="t3-straw" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FBE6A8"/><stop offset=".45" stop-color="#D8BD79"/><stop offset="1" stop-color="#7A6230"/></linearGradient>
  <linearGradient id="t3-strawH" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#7E6634"/><stop offset=".35" stop-color="#F6E2A4"/><stop offset=".7" stop-color="#C9AC66"/><stop offset="1" stop-color="#6E5628"/></linearGradient>
  <linearGradient id="t3-pale" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#FFFAE8"/><stop offset=".4" stop-color="#E9DCB6"/><stop offset=".8" stop-color="#B9A579"/><stop offset="1" stop-color="#7F6C47"/></linearGradient>
  <radialGradient id="t3-paleEnd" cx=".38" cy=".34" r=".75"><stop offset="0" stop-color="#FFF0C6"/><stop offset=".6" stop-color="#E4C78C"/><stop offset="1" stop-color="#A8855A"/></radialGradient>
  <radialGradient id="t3-stew" cx=".42" cy=".4" r=".7"><stop offset="0" stop-color="#F7B66A"/><stop offset=".6" stop-color="#C46A2E"/><stop offset="1" stop-color="#6E3214"/></radialGradient>
  <linearGradient id="t3-fin" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#E6ECEA"/><stop offset=".5" stop-color="#9AA8A8"/><stop offset="1" stop-color="#4E5C5E"/></linearGradient>
  <linearGradient id="t3-slash" x1="0" y1="1" x2="1" y2="0"><stop offset="0" stop-color="#EFE6CF" stop-opacity=".05"/><stop offset=".55" stop-color="#F6EFD9" stop-opacity=".6"/><stop offset="1" stop-color="#FFFFFF" stop-opacity=".95"/></linearGradient>
  <radialGradient id="t3-glass" cx=".36" cy=".32" r=".8"><stop offset="0" stop-color="#FFFFFF" stop-opacity=".95"/><stop offset=".35" stop-color="#CFE0DA" stop-opacity=".75"/><stop offset="1" stop-color="#4E6560" stop-opacity=".85"/></radialGradient>
  <radialGradient id="t3-skin" cx=".38" cy=".32" r=".8"><stop offset="0" stop-color="#FAEBC8"/><stop offset=".55" stop-color="#D2B488"/><stop offset="1" stop-color="#7E6340"/></radialGradient>
  <linearGradient id="t3-thatch" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#F6DE96"/><stop offset=".5" stop-color="#C9A355"/><stop offset="1" stop-color="#6E5424"/></linearGradient>
  <linearGradient id="t3-ribbon" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#7FA3D6"/><stop offset=".5" stop-color="#3E6198"/><stop offset="1" stop-color="#1F3254"/></linearGradient>
  <linearGradient id="t3-banner" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#C77B52"/><stop offset=".5" stop-color="#8E4528"/><stop offset="1" stop-color="#4A1F10"/></linearGradient>
  <linearGradient id="t3-litTL" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#FFF0C8" stop-opacity=".38"/><stop offset=".45" stop-color="#FFF0C8" stop-opacity="0"/><stop offset=".6" stop-color="#000" stop-opacity="0"/><stop offset="1" stop-color="#000" stop-opacity=".42"/></linearGradient>
  <filter id="t3-drop" x="-20%" y="-20%" width="150%" height="150%"><feDropShadow dx="1.1" dy="1.6" stdDeviation=".7" flood-color="#000" flood-opacity=".6"/></filter>
"""

# ---------------- icon symbols (46 x 46) ----------------
O = f'stroke="{INK}" paint-order="stroke" stroke-linejoin="round"'

IC_MEASURED = f"""
  <!-- Measured Blow: longsword on a clean single cut (Warrior Lv 1) -->
  <symbol id="ic3-measured" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M4.5 28.5C4.5 15.5 13 5.5 27 3.5C17.5 8.5 11.5 16 10 28.5Z" fill="url(#t3-slash)" {O} stroke-width="1.6"/>
    <g transform="translate(23 23.5) rotate(45)">
      <path d="M0 -21.5L3.6 -14V7.6H-3.6V-14Z" fill="{INK}" stroke="{INK}" stroke-width="2.6" stroke-linejoin="round"/>
      <path d="M0 -21.5L-3.6 -14V7.6H0Z" fill="url(#t3-steelL)"/>
      <path d="M0 -21.5L3.6 -14V7.6H0Z" fill="url(#t3-steelD)"/>
      <path d="M0 -16.5V6.5" stroke="#4E5856" stroke-width="1"/>
      <path d="M-3.5 -13.3V6.6M-3 -14.7L-0.4 -20.2" stroke="#FFFFFF" stroke-width="1" opacity=".9"/>
      <rect x="-9.2" y="7.2" width="18.4" height="3.8" rx="1.7" fill="url(#t3-brassH)" {O} stroke-width="1.7"/>
      <path d="M-8.2 8.2H6.5" stroke="#FFF6D2" stroke-width=".8" opacity=".85"/>
      <rect x="-2.2" y="11" width="4.4" height="8.2" fill="url(#t3-leatherH)" {O} stroke-width="1.5"/>
      <path d="M-2.1 13L2.1 11.9M-2.1 15.1L2.1 14M-2.1 17.2L2.1 16.1" stroke="#24130A" stroke-width=".9"/>
      <circle cx="0" cy="21.4" r="3.1" fill="url(#t3-brassR)" {O} stroke-width="1.6"/>
    </g></g>
  </symbol>"""

IC_SHIELDTURN = f"""
  <!-- Shield Turn: round wooden shield turned to meet a frontal blow (Lv 2 node); arrow kept clear of the shield for the silhouette -->
  <symbol id="ic3-shieldturn" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <ellipse cx="19.4" cy="28.6" rx="12" ry="13.4" fill="#3A2412" {O} stroke-width="2.2"/>
    <ellipse cx="17" cy="28.6" rx="12" ry="13.4" fill="url(#t3-wood)" {O} stroke-width="2.2"/>
    <path d="M11.4 16.6V40.6M17 15.2V42M22.6 16.6V40.6" stroke="#3A2412" stroke-width="1.1" opacity=".75"/>
    <ellipse cx="17" cy="28.6" rx="10.6" ry="12" fill="none" stroke="{INK}" stroke-width="3.8"/>
    <ellipse cx="17" cy="28.6" rx="10.6" ry="12" fill="none" stroke="url(#t3-brass)" stroke-width="2.3"/>
    <circle cx="17" cy="16.6" r="1" fill="#3A2A12"/><circle cx="17" cy="40.6" r="1" fill="#3A2A12"/><circle cx="6.4" cy="28.6" r="1" fill="#3A2A12"/><circle cx="27.6" cy="28.6" r="1" fill="#3A2A12"/>
    <circle cx="17" cy="28.6" r="4" fill="url(#t3-steelR)" {O} stroke-width="1.5"/>
    <path d="M7.4 25A10.6 12 0 0 1 14 16.8" fill="none" stroke="#FFF2C8" stroke-width="1.1" opacity=".85"/>
    <path d="M17.5 5.2A21 21 0 0 1 40.6 20.4" fill="none" stroke="{INK}" stroke-width="6.4" stroke-linecap="round"/>
    <path d="M17.5 5.2A21 21 0 0 1 40.6 20.4" fill="none" stroke="url(#t3-steel)" stroke-width="3.6" stroke-linecap="round"/>
    <path d="M18.4 4.4A21 21 0 0 1 33 9.4" fill="none" stroke="#FFFFFF" stroke-width="1" opacity=".9"/>
    <path d="M36 19.4L45.4 18.6L42.4 28Z" fill="url(#t3-steel)" {O} stroke-width="2"/>
  </symbol>"""

IC_IRONGUARD = f"""
  <!-- Iron Guard: iron tower shield planted with the blade behind it (Lv 5); wide crossguard shows above the shield -->
  <symbol id="ic3-ironguard" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M21.2 37H24.8L23 44.4Z" fill="url(#t3-steel)" {O} stroke-width="1.8"/>
    <rect x="21.3" y="3.4" width="3.4" height="6" fill="url(#t3-leatherH)" {O} stroke-width="1.5"/>
    <circle cx="23" cy="2.6" r="2.3" fill="url(#t3-brassR)" {O} stroke-width="1.4"/>
    <path d="M6.5 9.4H39.5L37.5 13.2H8.5Z" fill="url(#t3-brassH)" {O} stroke-width="1.8"/>
    <path d="M8 10.4H37" stroke="#FFF6D2" stroke-width=".8" opacity=".85"/>
    <path d="M11 16Q23 12.6 35 16V37Q23 41.6 11 37Z" fill="url(#t3-iron)" {O} stroke-width="2.2"/>
    <path d="M13.4 17.8Q23 15.2 32.6 17.8V35.4Q23 39 13.4 35.4Z" fill="none" stroke="#2B3130" stroke-width="1" opacity=".8"/>
    <path d="M23 14.6V39.6" stroke="#2B3130" stroke-width="2.2"/><path d="M22.2 14.8V39.2" stroke="#E6ECE9" stroke-width=".8" opacity=".7"/>
    <path d="M11.3 24.4Q23 22.2 34.7 24.4V27.8Q23 25.6 11.3 27.8Z" fill="url(#t3-brassH)" {O} stroke-width="1.4"/>
    <circle cx="14.4" cy="19" r="1.4" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".7"/><circle cx="31.6" cy="19" r="1.4" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".7"/>
    <circle cx="14.4" cy="34.2" r="1.4" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".7"/><circle cx="31.6" cy="34.2" r="1.4" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".7"/>
    <path d="M12.1 35.6V16.8Q17 15.2 22 14.8" fill="none" stroke="#FFFFFF" stroke-width="1" opacity=".75"/>
  </symbol>"""

IC_STEW = f"""
  <!-- Uvren Stew: wooden bowl of fish stew (canon REC_MEAL_01; Uvren = first aquatic catch) -->
  <symbol id="ic3-stew" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M17 14.5C13.6 11.4 19.6 9 16.4 4.4M26.2 14C23 11 28.8 8.4 25.8 4" fill="none" stroke="#1A120B" stroke-width="3.4" stroke-linecap="round" opacity=".55"/>
    <path d="M17 14.5C13.6 11.4 19.6 9 16.4 4.4M26.2 14C23 11 28.8 8.4 25.8 4" fill="none" stroke="#FFF6E0" stroke-width="1.9" stroke-linecap="round" opacity=".92"/>
    <path d="M30.6 22C31.6 19 32.8 17 34 15.4C32 13.2 31.4 11 32 9.2C34.2 10.8 35.6 12.4 36 14C37.2 12.4 39.4 11.6 41.6 12.2C40 14 37.8 15.4 35.6 16.2C34.8 18.2 33.9 20.2 33.6 22Z" fill="url(#t3-fin)" {O} stroke-width="1.8"/>
    <path d="M33 14.8L35.6 16.2M33.4 12.4L35.8 15" stroke="#4E5C5E" stroke-width=".7"/>
    <rect x="16.5" y="37.6" width="13" height="4.2" rx="1.3" fill="url(#t3-woodH)" {O} stroke-width="1.6"/>
    <path d="M5.5 22.4H40.5C40.5 32.6 33 39.6 23 39.6S5.5 32.6 5.5 22.4Z" fill="url(#t3-wood)" {O} stroke-width="2.1"/>
    <path d="M8.6 28C13.6 31.2 32.4 31.2 37.4 28M10.6 33.4C15 35.6 31 35.6 35.4 33.4" fill="none" stroke="#3A2412" stroke-width=".9" opacity=".6"/>
    <ellipse cx="23" cy="22.4" rx="17.5" ry="4.8" fill="#4A2C16" {O} stroke-width="1.9"/>
    <ellipse cx="23" cy="22.8" rx="15.2" ry="3.6" fill="url(#t3-stew)"/>
    <circle cx="16.4" cy="22.3" r="1.9" fill="#F6E2B4" stroke="#6E3214" stroke-width=".6"/>
    <circle cx="27.6" cy="21.8" r="1.5" fill="#8DB054" stroke="#3E4F1E" stroke-width=".6"/>
    <circle cx="22" cy="23.8" r="1.4" fill="#F0B050" stroke="#6E3214" stroke-width=".6"/>
    <path d="M7.2 24.6C8.2 30.6 11.8 35.4 17 37.8" fill="none" stroke="#FFE2B0" stroke-width="1.1" opacity=".75"/>
    <path d="M8 21.2C12 18.6 20 18 25 18.2" fill="none" stroke="#F2C890" stroke-width=".9" opacity=".7"/>
  </symbol>"""

IC_AXE = f"""
  <!-- Veyrite Axe: two-handed woodcutting axe (TOOL_01_AXE), two grip wraps say two hands -->
  <symbol id="ic3-axe" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))"><g transform="translate(25 25.5) rotate(38) scale(.8)">
    <rect x="-2.1" y="-19.5" width="4.2" height="44.5" rx="1.4" fill="url(#t3-woodH)" {O} stroke-width="2.4"/>
    <path d="M-1.4 -12V23" stroke="#FFE0B0" stroke-width=".9" opacity=".7"/>
    <rect x="-2.6" y="1.5" width="5.2" height="7.5" rx="1" fill="url(#t3-leatherH)" {O} stroke-width="1.8"/>
    <rect x="-2.6" y="14" width="5.2" height="8.5" rx="1" fill="url(#t3-leatherH)" {O} stroke-width="1.8"/>
    <path d="M-2.4 3.6L2.4 2.2M-2.4 6L2.4 4.6M-2.4 8.4L2.4 7M-2.4 16.2L2.4 14.8M-2.4 18.6L2.4 17.2M-2.4 21L2.4 19.6" stroke="#24130A" stroke-width="1"/>
    <rect x="-2.6" y="24" width="5.2" height="3" rx="1.2" fill="url(#t3-brassH)" {O} stroke-width="1.6"/>
    <path d="M3 -19L9 -17.2L3 -14Z" fill="url(#t3-vey)" {O} stroke-width="1.8"/>
    <path d="M-3 -19.4C-8 -21.2 -12.6 -23.6 -16.4 -26.2C-19 -18.6 -19 -10.4 -15.6 -3.6C-12 -6.8 -8 -10 -3 -12.2Z" fill="url(#t3-vey)" {O} stroke-width="2.2"/>
    <path d="M-16.4 -26.2C-19 -18.6 -19 -10.4 -15.6 -3.6L-13.2 -6C-15.6 -11.4 -15.8 -18.2 -14 -23.6Z" fill="#F7F4E8"/>
    <path d="M-16.4 -26.2C-19 -18.6 -19 -10.4 -15.6 -3.6" fill="none" stroke="#FFFFFF" stroke-width="1" opacity=".9"/>
    <path d="M-3.4 -18.6C-7.6 -20.2 -11.4 -22.2 -14.6 -24.2" fill="none" stroke="#FFF4D0" stroke-width="1" opacity=".8"/>
    <rect x="-3.4" y="-21" width="6.8" height="10" rx="1.4" fill="url(#t3-vey)" {O} stroke-width="1.9"/>
    <circle cx="0" cy="-16" r="1.2" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".6"/>
  </g></g></symbol>"""

def log_body(cx, cy, r, d=(12, -8)):
    dx, dy = d
    L = math.hypot(dx, dy)
    nx, ny = -dy / L * r, dx / L * r  # perpendicular * r
    a = (cx + nx, cy + ny); b = (cx + dx + nx, cy + dy + ny)
    c = (cx + dx - nx, cy + dy - ny); e = (cx - nx, cy - ny)
    return (f"M{f(a[0])} {f(a[1])}L{f(b[0])} {f(b[1])}A{r} {r} 0 0 0 {f(c[0])} {f(c[1])}"
            f"L{f(e[0])} {f(e[1])}Z"), (nx, ny)

def timber():
    # three pale segmented logs with small gaps (silhouette reads as 3 rods), staggered flat-cut ends, cord round the middle
    logs = [(-11, -14, 14), (0, -19, 17.5), (11, -12.5, 19.5)]
    r = 4.4
    parts = ""
    for (y, x0, x1) in logs:
        parts += (f'<path d="M{x0} {f(y-r)}H{x1}V{f(y+r)}H{x0}Z" fill="url(#t3-pale)" {O} stroke-width="1.7"/>'
                  f'<path d="M{x0+1} {f(y-r+1)}H{x1-1}" stroke="#FFFFFF" stroke-width="1" opacity=".8"/>')
        segs = ""
        x = x0 + 8
        while x < x1 - 3:
            segs += f"M{f(x)} {f(y-r)}Q{f(x+1.6)} {y} {f(x)} {f(y+r)}"
            x += 8.5
        parts += f'<path d="{segs}" fill="none" stroke="#7F6C47" stroke-width="1.2"/>'
        parts += (f'<ellipse cx="{x0}" cy="{y}" rx="2.8" ry="{r}" fill="url(#t3-paleEnd)" {O} stroke-width="1.6"/>'
                  f'<ellipse cx="{f(x0+.2)}" cy="{y}" rx="1.4" ry="2.4" fill="none" stroke="#B48C58" stroke-width=".8"/>'
                  f'<ellipse cx="{x1}" cy="{y}" rx="1.4" ry="{r}" fill="#A8855A" {O} stroke-width="1.3"/>')
    cord = (f'<path d="M3.2 -16.4V16.4" stroke="{INK}" stroke-width="4.6"/>'
            f'<path d="M3.2 -16.4V16.4" stroke="url(#t3-strawH)" stroke-width="3"/>'
            f'<path d="M2 -15.8V15.8" stroke="#FFF4CC" stroke-width=".7" opacity=".9"/>')
    return f"""
  <!-- Thaelun timber: pale segmented logs (ch33 'pale segmented trunk'), cord-tied -->
  <symbol id="ic3-timber" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))"><g transform="translate(23 23.5) rotate(-28) scale(.9)">
    {parts}{cord}
  </g></g></symbol>"""

LOCK = f"""
  <!-- painted padlock for locked slots -->
  <symbol id="ic3-lock" viewBox="0 0 18 20"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M5 9V6.2C5 3.6 6.8 2 9 2S13 3.6 13 6.2V9" fill="none" stroke="{INK}" stroke-width="3.8"/>
    <path d="M5 9V6.2C5 3.6 6.8 2 9 2S13 3.6 13 6.2V9" fill="none" stroke="url(#t3-steel)" stroke-width="2"/>
    <rect x="2.2" y="8.4" width="13.6" height="10" rx="1.8" fill="url(#t3-brass)" {O} stroke-width="1.6"/>
    <path d="M3.4 10.2H14" stroke="#FFF6D2" stroke-width=".8" opacity=".8"/>
    <circle cx="9" cy="12.6" r="1.6" fill="{INK}"/><path d="M9 13V16" stroke="{INK}" stroke-width="1.5"/>
  </g></symbol>"""

OOR = f"""
  <!-- out-of-range glyph: two arrows pushed apart by a bar (shape cue, not colour) -->
  <symbol id="ic3-oor" viewBox="0 0 18 14">
    <path d="M1.5 7H16.5M1.5 7L5 3.6M1.5 7L5 10.4M16.5 7L13 3.6M16.5 7L13 10.4" fill="none" stroke="{INK}" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/>
    <path d="M1.5 7H16.5M1.5 7L5 3.6M1.5 7L5 10.4M16.5 7L13 3.6M16.5 7L13 10.4" fill="none" stroke="#F6EDD3" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
    <path d="M9 1V13" stroke="{INK}" stroke-width="3.4" stroke-linecap="round"/><path d="M9 1V13" stroke="#F6EDD3" stroke-width="1.6" stroke-linecap="round"/>
  </symbol>"""

# ---------------- micro-menu painted glyphs (46 x 46) ----------------
MM = f"""
  <!-- ===== micro-menu set ===== -->
  <symbol id="mm3-character" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M7 42C7 31 14 26.5 23 26.5S39 31 39 42Z" fill="url(#t3-cloth)" {O} stroke-width="2.2"/>
    <path d="M18 27L23 34L28 27" fill="none" stroke="#3E2A20" stroke-width="1.6"/>
    <path d="M9 40C9.6 33.6 13.4 29.6 19 28.4" fill="none" stroke="#F0D8B8" stroke-width="1.1" opacity=".75"/>
    <rect x="19.6" y="20" width="6.8" height="8" rx="2" fill="url(#t3-skin)" {O} stroke-width="1.6"/>
    <ellipse cx="23" cy="15" rx="8.2" ry="9.4" fill="url(#t3-skin)" {O} stroke-width="2.2"/>
    <path d="M15 13.4C15.4 8.4 18.8 5.6 23 5.6S30.8 8.4 31 13C28 10.6 25 10.2 23 11.6 20.6 10 17.6 11 15 13.4Z" fill="#5A3A22" {O} stroke-width="1.4"/>
    <path d="M16.2 16A7 8 0 0 0 18.4 21.6" fill="none" stroke="#FFF6E0" stroke-width="1" opacity=".8"/>
  </g></symbol>

  <symbol id="mm3-professions" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M33 39C29 33 22 26 12 15" fill="none" stroke="{INK}" stroke-width="3.6" stroke-linecap="round"/>
    <path d="M33 39C29 33 22 26 12 15" fill="none" stroke="#7FA052" stroke-width="1.8" stroke-linecap="round"/>
    <path d="M14.6 18.2C9 18.6 5.6 15 5.4 10.2C10.6 9.6 14.6 12.6 14.6 18.2Z" fill="#9BC266" {O} stroke-width="1.6"/>
    <path d="M20.4 24.4C17.6 19.4 19.2 14.4 23.4 12.2C26 16.6 24.8 21.6 20.4 24.4Z" fill="#86AE58" {O} stroke-width="1.6"/>
    <path d="M24.4 28.6C20 25 14.6 25.6 11.6 29.2C15.4 32.6 20.8 32.4 24.4 28.6Z" fill="#729C4A" {O} stroke-width="1.6"/>
    <path d="M7 11L13.4 17.2M19.8 15L21 22.6M13.4 29.4L22.6 28.8" stroke="#3E5A26" stroke-width=".8"/>
    <rect x="-2.2" y="-6" width="4.4" height="30" rx="1.3" transform="translate(16 36) rotate(-135)" fill="url(#t3-woodH)" {O} stroke-width="2.2"/>
    <g transform="translate(31.5 13.5) rotate(45)">
      <rect x="-9.5" y="-4" width="19" height="8" rx="1.5" fill="url(#t3-iron)" {O} stroke-width="2.2"/>
      <path d="M-8.4 -2.6H8.2" stroke="#FFFFFF" stroke-width="1" opacity=".85"/>
      <rect x="-2.8" y="-4.6" width="5.6" height="9.2" fill="url(#t3-brassH)" {O} stroke-width="1.4"/>
    </g>
  </g></symbol>

  <symbol id="mm3-spellbook" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M2.5 13V38.5C10 37 17 37.5 23 40.5C29 37.5 36 37 43.5 38.5V13L23 16Z" fill="url(#t3-leather)" {O} stroke-width="2.2"/>
    <path d="M23 15C18 11.6 11 10.8 5 12.4V36C11 34.6 18 35.2 23 38.2Z" fill="url(#t3-parch)" {O} stroke-width="1.8"/>
    <path d="M23 15C28 11.6 35 10.8 41 12.4V36C35 34.6 28 35.2 23 38.2Z" fill="#D9C597" {O} stroke-width="1.8"/>
    <path d="M23 15V38.2" stroke="#6E5430" stroke-width="1.2"/>
    <path d="M8.4 18.4C12 17.4 16 17.6 19.6 19M8.4 22.6C12 21.6 16 21.8 19.6 23.2M8.4 26.8C12 25.8 16 26 19.6 27.4" fill="none" stroke="#7A5A34" stroke-width="1.1" stroke-linecap="round"/>
    <path d="M26.4 19C30 17.6 34 17.4 37.6 18.4M26.4 23.2C30 21.8 34 21.6 37.6 22.6" fill="none" stroke="#7A5A34" stroke-width="1.1" stroke-linecap="round"/>
    <circle cx="32" cy="29.4" r="3.4" fill="none" stroke="#7A3424" stroke-width="1.4"/>
    <path d="M23.8 38.4L27.4 37.6L27 44L25.4 42.4L23.6 44.4Z" fill="url(#t3-ribbon)" {O} stroke-width="1.3"/>
    <path d="M6.2 13.4C11 12 17 12.6 21.6 15.4" fill="none" stroke="#FFFFFF" stroke-width="1" opacity=".85"/>
  </g></symbol>

  <symbol id="mm3-achievements" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M6 3H13.6L22 20L16.6 23Z" fill="url(#t3-ribbon)" {O} stroke-width="1.8"/>
    <path d="M40 3H32.4L24 20L29.4 23Z" fill="url(#t3-banner)" {O} stroke-width="1.8"/>
    <path d="M7.6 4.4L15.6 20.6" stroke="#CFE0FA" stroke-width=".9" opacity=".8"/>
    <circle cx="23" cy="30" r="12.4" fill="url(#t3-brass)" {O} stroke-width="2.2"/>
    <circle cx="23" cy="30" r="9.4" fill="none" stroke="#6B4E1E" stroke-width="1.2"/>
    <path d="M23 22.6L25.2 27.4L30.4 27.9L26.5 31.3L27.6 36.4L23 33.8L18.4 36.4L19.5 31.3L15.6 27.9L20.8 27.4Z" fill="#FBEBB4" stroke="#6B4E1E" stroke-width="1.1" stroke-linejoin="round"/>
    <path d="M12.6 27A10.8 10.8 0 0 1 20 19.4" fill="none" stroke="#FFFFFF" stroke-width="1.1" opacity=".8"/>
  </g></symbol>

  <symbol id="mm3-map" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M4 10L15.5 5.5L30.5 10L42 5.5V36L30.5 40.5L15.5 36L4 40.5Z" fill="url(#t3-parch)" {O} stroke-width="2.2"/>
    <path d="M15.5 5.5V36M30.5 10V40.5" stroke="#9C8458" stroke-width="1.2"/>
    <path d="M4 10L15.5 5.5V36L4 40.5Z" fill="#000" opacity=".12"/><path d="M30.5 10L42 5.5V36L30.5 40.5Z" fill="#000" opacity=".08"/>
    <path d="M9 33C13 29 15 25.6 20 25S27 20 31 18.4" fill="none" stroke="#6E3A1E" stroke-width="1.8" stroke-dasharray="2.6 2.2" stroke-linecap="round"/>
    <path d="M33.4 7.6C30.2 7.6 28.4 10 28.4 12.4C28.4 15.6 33.4 20.4 33.4 20.4S38.4 15.6 38.4 12.4C38.4 10 36.6 7.6 33.4 7.6Z" fill="url(#t3-banner)" {O} stroke-width="1.7"/>
    <circle cx="33.4" cy="12.4" r="1.8" fill="#FBEBB4"/>
    <path d="M5.4 11L14.4 7.4" stroke="#FFFFFF" stroke-width="1" opacity=".8"/>
  </g></symbol>

  <symbol id="mm3-housing" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <rect x="29" y="7" width="5" height="10" fill="url(#t3-steel)" {O} stroke-width="1.8"/>
    <path d="M10 22H36V40H10Z" fill="url(#t3-woodV)" {O} stroke-width="2.2"/>
    <path d="M10 28H36M10 34H36" stroke="#3E2714" stroke-width="1"/>
    <path d="M19 40V30.5C19 28.6 20.6 27.4 23 27.4S27 28.6 27 30.5V40Z" fill="#2A1A0E" {O} stroke-width="1.6"/>
    <path d="M3.5 24.5L23 7L42.5 24.5L38.4 25.6L23 12L7.6 25.6Z" fill="url(#t3-thatch)" {O} stroke-width="2.2"/>
    <path d="M8 22.4L23 9.2M12 22L23 12.4M34 22L23 12.4" stroke="#8C6A2C" stroke-width=".9" opacity=".75"/>
    <path d="M5.4 23.6L23 8.2" stroke="#FFF2C0" stroke-width="1" opacity=".85"/>
    <rect x="29.2" y="29" width="4.2" height="4.2" fill="#F2C46E" stroke="#2A1A0E" stroke-width="1"/>
  </g></symbol>

  <symbol id="mm3-guild" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <rect x="9.4" y="6" width="3.2" height="37" rx="1.2" fill="url(#t3-woodH)" {O} stroke-width="2"/>
    <circle cx="11" cy="5" r="2.6" fill="url(#t3-brassR)" {O} stroke-width="1.4"/>
    <rect x="9" y="8.4" width="30" height="3.2" rx="1.2" fill="url(#t3-woodV)" {O} stroke-width="1.8"/>
    <path d="M14.5 11.6H37V34L31.6 30.2L25.8 34L20.2 30.2L14.5 34Z" fill="url(#t3-banner)" {O} stroke-width="2.2"/>
    <path d="M16.6 13.6V29.6" stroke="#E8A882" stroke-width="1" opacity=".7"/>
    <circle cx="25.8" cy="18" r="2.4" fill="#FBEBB4" stroke="#4A1F10" stroke-width=".8"/>
    <circle cx="21.4" cy="24.6" r="2.4" fill="#FBEBB4" stroke="#4A1F10" stroke-width=".8"/>
    <circle cx="30.2" cy="24.6" r="2.4" fill="#FBEBB4" stroke="#4A1F10" stroke-width=".8"/>
    <path d="M16 12.6V31.6M35.6 12.6V31.6" stroke="#D8BD79" stroke-width="1" stroke-dasharray="1.6 1.6" opacity=".9"/>
  </g></symbol>

  <symbol id="mm3-groupfinder" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M27 27L39 39" stroke="{INK}" stroke-width="8" stroke-linecap="round"/>
    <path d="M27 27L39 39" stroke="url(#t3-woodH)" stroke-width="5" stroke-linecap="round"/>
    <path d="M26.6 25.2L30 28.6" stroke="#5A4018" stroke-width="5.6" stroke-linecap="round"/>
    <circle cx="19" cy="19" r="12.2" fill="url(#t3-brass)" {O} stroke-width="2.2"/>
    <circle cx="19" cy="19" r="8.8" fill="url(#t3-glass)" stroke="{INK}" stroke-width="1.4"/>
    <path d="M13.4 17.4A6 6 0 0 1 17.6 13.2" fill="none" stroke="#FFFFFF" stroke-width="1.8" stroke-linecap="round"/>
    <path d="M8.2 15A11.6 11.6 0 0 1 15 7.8" fill="none" stroke="#FFF6D2" stroke-width="1" opacity=".85"/>
  </g></symbol>

  <symbol id="mm3-collections" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M3.4 24.6C1 24.6 1 31.4 3.4 31.4M42.6 24.6C45 24.6 45 31.4 42.6 31.4" fill="none" stroke="{INK}" stroke-width="4"/>
    <path d="M3.4 24.6C1 24.6 1 31.4 3.4 31.4M42.6 24.6C45 24.6 45 31.4 42.6 31.4" fill="none" stroke="url(#t3-brass)" stroke-width="2.2"/>
    <rect x="6" y="37" width="6" height="5" fill="url(#t3-brass)" {O} stroke-width="1.6"/><rect x="34" y="37" width="6" height="5" fill="url(#t3-brass)" {O} stroke-width="1.6"/>
    <path d="M6 21H40V39H6Z" fill="url(#t3-woodV)" {O} stroke-width="2.2"/>
    <path d="M6 21C6 15 12 11.4 23 11.4S40 15 40 21Z" fill="url(#t3-wood)" {O} stroke-width="2.2"/>
    <path d="M12 12.6V39M34 12.6V39" stroke="{INK}" stroke-width="4.4"/><path d="M12 12.6V39M34 12.6V39" stroke="url(#t3-brassH)" stroke-width="2.8"/>
    <path d="M6 22H40" stroke="{INK}" stroke-width="2"/>
    <rect x="19.4" y="19" width="7.2" height="8.4" rx="1.2" fill="url(#t3-brass)" {O} stroke-width="1.6"/>
    <circle cx="23" cy="22.6" r="1.2" fill="{INK}"/><path d="M23 23V25.4" stroke="{INK}" stroke-width="1.2"/>
    <path d="M7.6 19.4C8.4 15.4 12.6 12.8 19 12.4" fill="none" stroke="#FFE6B8" stroke-width="1" opacity=".8"/>
    <path d="M8 30H40M8 35H40" stroke="#3E2714" stroke-width=".9" opacity=".7"/>
  </g></symbol>

  <symbol id="mm3-guide" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <rect x="20.8" y="6" width="4.4" height="36" rx="1.3" fill="url(#t3-woodH)" {O} stroke-width="2.2"/>
    <path d="M13 41.5H33" stroke="{INK}" stroke-width="3.6" stroke-linecap="round"/><path d="M13 41.5H33" stroke="#5E4A2A" stroke-width="1.8" stroke-linecap="round"/>
    <path d="M8 9H33.5L39 14L33.5 19H8Z" fill="url(#t3-parch)" {O} stroke-width="2.2"/>
    <path d="M38 22H12.5L7 27L12.5 32H38Z" fill="url(#t3-wood)" {O} stroke-width="2.2"/>
    <path d="M12 13.2H29M12 15.6H25" stroke="#6E5430" stroke-width="1.1"/>
    <path d="M14 26H33" stroke="#3A2412" stroke-width="1"/>
    <path d="M9.4 10.4H32.6" stroke="#FFFFFF" stroke-width="1" opacity=".85"/>
    <circle cx="23" cy="14" r="1.1" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".5"/><circle cx="23" cy="27" r="1.1" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".5"/>
  </g></symbol>

  <symbol id="mm3-shop" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M15.6 13C9.4 18 6.6 25 7.4 31.4C8.4 38.4 14.4 41.4 22 41.4S35.6 38.4 36.6 31.4C37.4 25 34.6 18 28.4 13Z" fill="url(#t3-sack)" {O} stroke-width="2.2"/>
    <path d="M14.6 13.4C13 8.6 15.4 4.4 18.4 6.2C19.4 3.6 24.6 3.6 25.6 6.2C28.6 4.4 31 8.6 29.4 13.4Z" fill="url(#t3-sack)" {O} stroke-width="2"/>
    <path d="M14 13.6H30" stroke="{INK}" stroke-width="4"/><path d="M14 13.6H30" stroke="url(#t3-strawH)" stroke-width="2.4"/>
    <path d="M10 26C10.6 21 13.2 17.4 16.6 15.4" fill="none" stroke="#FFF2CC" stroke-width="1.1" opacity=".8"/>
    <ellipse cx="33.5" cy="36.5" rx="7.2" ry="4.4" fill="url(#t3-brass)" {O} stroke-width="1.8"/>
    <ellipse cx="31" cy="31.8" rx="7.2" ry="4.4" fill="url(#t3-brass)" {O} stroke-width="1.8"/>
    <ellipse cx="31" cy="31.4" rx="4.4" ry="2.2" fill="none" stroke="#6B4E1E" stroke-width="1"/>
  </g></symbol>

  <symbol id="mm3-menu" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <rect x="6" y="8" width="34" height="7" rx="2" fill="url(#t3-woodV)" {O} stroke-width="2.2"/>
    <rect x="6" y="19.5" width="34" height="7" rx="2" fill="url(#t3-woodV)" {O} stroke-width="2.2"/>
    <rect x="6" y="31" width="34" height="7" rx="2" fill="url(#t3-woodV)" {O} stroke-width="2.2"/>
    <path d="M8 9.6H37M8 21.1H37M8 32.6H37" stroke="#FFE2B0" stroke-width="1" opacity=".7"/>
    <circle cx="10.4" cy="11.5" r="1.7" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".7"/><circle cx="35.6" cy="11.5" r="1.7" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".7"/>
    <circle cx="10.4" cy="23" r="1.7" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".7"/><circle cx="35.6" cy="23" r="1.7" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".7"/>
    <circle cx="10.4" cy="34.5" r="1.7" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".7"/><circle cx="35.6" cy="34.5" r="1.7" fill="url(#t3-brassR)" stroke="{INK}" stroke-width=".7"/>
  </g></symbol>
"""

# ---------------- rings ----------------
def polar(cx, cy, r, deg):
    a = math.radians(deg)
    return cx + r * math.sin(a), cy - r * math.cos(a)

def cord_wrap_path(cx, cy, ri, ro, half=3.9, slant=3.2):
    p1 = polar(cx, cy, ri, -half + slant); p2 = polar(cx, cy, ro, -half - slant)
    p3 = polar(cx, cy, ro, half - slant); p4 = polar(cx, cy, ri, half + slant)
    return (f"M{f(p1[0])} {f(p1[1])}L{f(p2[0])} {f(p2[1])}Q{f(polar(cx,cy,ro+.9,-slant)[0])} {f(polar(cx,cy,ro+.9,-slant)[1])} {f(p3[0])} {f(p3[1])}"
            f"L{f(p4[0])} {f(p4[1])}Q{f(polar(cx,cy,ri-.6,slant)[0])} {f(polar(cx,cy,ri-.6,slant)[1])} {f(p1[0])} {f(p1[1])}Z")

def knot_lump(cx, cy, r, deg, size, rot_extra=0):
    x, y = polar(cx, cy, r, deg)
    return x, y

def ring_cord():
    cx = cy = 43
    wrap = cord_wrap_path(cx, cy, 32.4, 41.6)
    uses = "".join(f'<use href="#t3-wrap" transform="rotate({a} 43 43)"/>' for a in range(0, 360, 9))
    # irregular knots: a big gathered knot lower-left with two tails, a small one upper-right
    kx, ky = polar(cx, cy, 40.5, 226)
    sx, sy = polar(cx, cy, 40.2, 52)
    knot = f"""
    <g transform="translate({f(kx)} {f(ky)}) rotate(46)">
      <path d="M-2 4C-3 10 -1 14 -3.5 19M2 4C3.6 9.5 6.4 12 6 17.5" fill="none" stroke="{INK}" stroke-width="4.6" stroke-linecap="round"/>
      <path d="M-2 4C-3 10 -1 14 -3.5 19M2 4C3.6 9.5 6.4 12 6 17.5" fill="none" stroke="url(#t3-straw)" stroke-width="2.6" stroke-linecap="round"/>
      <ellipse cx="-3.2" cy="-.4" rx="5.4" ry="4.6" fill="url(#t3-straw)" {O} stroke-width="1.8"/>
      <ellipse cx="3.6" cy=".6" rx="4.6" ry="4.2" fill="url(#t3-straw)" {O} stroke-width="1.8"/>
      <ellipse cx=".2" cy="-3.6" rx="4.2" ry="3.4" fill="url(#t3-straw)" {O} stroke-width="1.8"/>
      <path d="M-6 -1.6C-4.6 -3.6 -2.6 -4 -1 -3.2M1.6 -.8C3 -2 5 -2 6.4 -.6M-1.2 -5C.2 -6.4 2 -6.4 3 -5" fill="none" stroke="#FFF2C4" stroke-width=".9" opacity=".9"/>
      <path d="M-3 1.4L.6 -1M1 2.6L4.6 .8" stroke="#6E5628" stroke-width=".9"/>
    </g>
    <g transform="translate({f(sx)} {f(sy)}) rotate(52)">
      <ellipse cx="0" cy="0" rx="4.4" ry="3.6" fill="url(#t3-straw)" {O} stroke-width="1.7"/>
      <path d="M-3 -1C-1.6 -2.6 .8 -2.8 2.4 -1.6" fill="none" stroke="#FFF2C4" stroke-width=".9"/>
      <path d="M-2 1.2L2 -.4" stroke="#6E5628" stroke-width=".9"/>
    </g>"""
    return f"""
  <!-- player / friendly portrait ring: carved wood core wrapped in straw cord, two uneven knots (no teeth, no beads) -->
  <path id="t3-wrap" d="{wrap}" fill="url(#t3-strawH)" stroke="{INK}" stroke-width=".9" stroke-linejoin="round"/>
  <symbol id="ring3-cord" viewBox="0 0 86 86" overflow="visible">
    <circle cx="43" cy="43" r="37" fill="none" stroke="{INK}" stroke-width="12.4"/>
    <circle cx="43" cy="43" r="37" fill="none" stroke="#3A2412" stroke-width="9.4"/>
    {uses}
    <circle cx="43" cy="43" r="37" fill="none" stroke="url(#t3-litTL)" stroke-width="9.6"/>
    <circle cx="43" cy="43" r="31.6" fill="none" stroke="#2A1A0E" stroke-width="2.4"/>
    <circle cx="43" cy="43" r="30.6" fill="none" stroke="{INK}" stroke-width="1"/>
    {knot}
  </symbol>"""

def band_core(cx, cy, r, w, grain_seed=0):
    # carved wood band with grain and an inset groove
    g = ""
    dashes = ["22 3 9 2 31 4", "13 2 27 5 8 3", "35 4 11 2 19 3", "9 3 24 2 16 5"]
    for i, rr in enumerate((r - w * .36, r - w * .14, r + w * .14, r + w * .36)):
        g += f'<circle cx="{cx}" cy="{cy}" r="{f(rr)}" fill="none" stroke="#2A1608" stroke-width=".7" stroke-dasharray="{dashes[(i+grain_seed)%4]}" opacity=".55"/>'
    return f"""
    <circle cx="{cx}" cy="{cy}" r="{r}" fill="none" stroke="{INK}" stroke-width="{f(w+3)}"/>
    <circle cx="{cx}" cy="{cy}" r="{r}" fill="none" stroke="url(#t3-wood)" stroke-width="{w}"/>
    {g}
    <circle cx="{cx}" cy="{cy}" r="{r}" fill="none" stroke="url(#t3-litTL)" stroke-width="{w}"/>
    <circle cx="{cx}" cy="{cy}" r="{f(r - .3)}" fill="none" stroke="#1A0F06" stroke-width="1.5"/>
    <circle cx="{cx}" cy="{cy}" r="{f(r + 1.1)}" fill="none" stroke="#F2D29A" stroke-width=".8" opacity=".5"/>
    <circle cx="{cx}" cy="{cy}" r="{f(r - w/2 + .6)}" fill="none" stroke="#F2D29A" stroke-width=".7" opacity=".35"/>"""

def wood_knot(x, y, rx, ry, rot):
    return (f'<g transform="translate({f(x)} {f(y)}) rotate({rot})">'
            f'<ellipse rx="{rx}" ry="{ry}" fill="#5A3818" stroke="#24130A" stroke-width=".9"/>'
            f'<ellipse rx="{f(rx*.6)}" ry="{f(ry*.55)}" fill="#3A2210" stroke="#7A5230" stroke-width=".6"/>'
            f'<ellipse cx="{f(-rx*.15)}" cy="{f(-ry*.1)}" rx="{f(rx*.22)}" ry="{f(ry*.22)}" fill="#1A0D05"/>'
            f'<path d="M{f(-rx-2)} {f(ry*.2)}Q0 {f(ry+2)} {f(rx+2)} {f(ry*.2)}M{f(-rx-2)} {f(-ry*.2)}Q0 {f(-ry-2)} {f(rx+2)} {f(-ry*.2)}" fill="none" stroke="#2A1608" stroke-width=".6" opacity=".7"/></g>')

def binding(cx, cy, r, deg, n=4, ri=None, ro=None, step=4.6):
    ri = ri or r - 7; ro = ro or r + 7
    out = ""
    start = deg - step * (n - 1) / 2
    for i in range(n):
        out += f'<path d="{cord_wrap_path(cx, cy, ri, ro, half=1.9, slant=1.4)}" transform="rotate({f(start + i*step)} {cx} {cy})" fill="url(#t3-strawH)" stroke="{INK}" stroke-width="1" stroke-linejoin="round"/>'
    return out

def ring_band():
    cx = cy = 43
    k1 = polar(cx, cy, 37, 302); k2 = polar(cx, cy, 37.4, 128)
    b1 = polar(cx, cy, 41.6, 302)
    return f"""
  <!-- neutral portrait ring: carved band, two irregular knots, a cord binding; inner lacquer line = currentColor (reaction) -->
  <symbol id="ring3-band" viewBox="0 0 86 86" overflow="visible">
    <ellipse cx="{f(b1[0])}" cy="{f(b1[1])}" rx="5" ry="4" transform="rotate(-58 {f(b1[0])} {f(b1[1])})" fill="url(#t3-wood)" {O} stroke-width="2"/>
    {band_core(cx, cy, 37, 9.6)}
    {wood_knot(k1[0], k1[1], 4.6, 2.8, -58)}
    {wood_knot(k2[0], k2[1], 3.2, 2.1, 128)}
    {binding(cx, cy, 37, 196, n=4, ri=30.6, ro=43.4)}
    <circle cx="43" cy="43" r="31.4" fill="none" stroke="currentColor" stroke-width="1.8"/>
    <circle cx="43" cy="43" r="30.4" fill="none" stroke="{INK}" stroke-width="1"/>
  </symbol>"""

def ring_hostile():
    cx = cy = 43
    k1 = polar(cx, cy, 37, 236)
    return f"""
  <!-- hostile portrait ring: same carved band + one carved ward point at the top (shape cue) + reaction lacquer line -->
  <symbol id="ring3-hostile" viewBox="0 0 86 86" overflow="visible">
    <path d="M35.4 7.4L43 -4.6L50.6 7.4Z" fill="url(#t3-wood)" {O} stroke-width="2.4"/>
    <path d="M37.6 6.6L43 -1.6" stroke="#FFE6B8" stroke-width="1" opacity=".8"/>
    <path d="M43 -1.4V6" stroke="#1A0F06" stroke-width="1.2"/>
    {band_core(cx, cy, 37, 9.6, grain_seed=2)}
    {wood_knot(k1[0], k1[1], 3.8, 2.4, 236)}
    {binding(cx, cy, 37, 118, n=3, ri=30.6, ro=43.4)}
    <circle cx="43" cy="43" r="31.4" fill="none" stroke="currentColor" stroke-width="2.2"/>
    <circle cx="43" cy="43" r="30.2" fill="none" stroke="{INK}" stroke-width="1"/>
  </symbol>"""

LVL = f"""
  <!-- level seal: smooth carved disc, inset groove, cord tie (no beads) -->
  <symbol id="lvl3-seal" viewBox="0 0 30 30" overflow="visible">
    <circle cx="15" cy="15" r="13.6" fill="url(#t3-woodR)" {O} stroke-width="2"/>
    <circle cx="15" cy="15" r="10.4" fill="none" stroke="#1A0F06" stroke-width="1.2"/>
    <circle cx="15" cy="15" r="11.3" fill="none" stroke="#F6DCA6" stroke-width=".7" opacity=".55"/>
    <path d="M4.6 10.4A11.4 11.4 0 0 1 10.4 4.6" fill="none" stroke="#FFF0C8" stroke-width="1" opacity=".8"/>
    <circle cx="15" cy="15" r="9.6" fill="#E8D6A8" opacity=".92"/>
  </symbol>"""

def rim_map():
    cx = cy = 100
    kA = polar(cx, cy, 92, 38); kB = polar(cx, cy, 92, 162); kC = polar(cx, cy, 92, 286)
    bA = polar(cx, cy, 99.5, 38); bC = polar(cx, cy, 99, 286)
    return f"""
  <!-- minimap rim: carved band with double inset groove, three uneven knots, two cord bindings, worn top-left -->
  <symbol id="rim3-map" viewBox="0 0 200 200" overflow="visible">
    <ellipse cx="{f(bA[0])}" cy="{f(bA[1])}" rx="8" ry="5.6" transform="rotate(38 {f(bA[0])} {f(bA[1])})" fill="url(#t3-wood)" {O} stroke-width="2.2"/>
    <ellipse cx="{f(bC[0])}" cy="{f(bC[1])}" rx="5.2" ry="3.8" transform="rotate(-74 {f(bC[0])} {f(bC[1])})" fill="url(#t3-wood)" {O} stroke-width="2.2"/>
    {band_core(cx, cy, 92, 14)}
    <circle cx="100" cy="100" r="88.4" fill="none" stroke="#1A0F06" stroke-width="1.2"/><circle cx="100" cy="100" r="89.2" fill="none" stroke="#F2D29A" stroke-width=".6" opacity=".4"/>
    <circle cx="100" cy="100" r="95.6" fill="none" stroke="#1A0F06" stroke-width="1.2"/><circle cx="100" cy="100" r="96.4" fill="none" stroke="#F2D29A" stroke-width=".6" opacity=".4"/>
    <path d="M23 52A90 90 0 0 1 52 23" fill="none" stroke="#FFE6B8" stroke-width="3" opacity=".22" stroke-linecap="round"/>
    {wood_knot(kA[0], kA[1], 6.2, 4, 38+90)}
    {wood_knot(kB[0], kB[1], 4, 2.6, 162+90)}
    {wood_knot(kC[0], kC[1], 5, 3.2, 286+90)}
    {binding(cx, cy, 92, 136, n=5, ri=82.6, ro=101.6, step=2.1)}
    {binding(cx, cy, 92, 232, n=3, ri=82.6, ro=101.6, step=2.1)}
    <circle cx="100" cy="100" r="84.6" fill="none" stroke="#2A1A0E" stroke-width="2.4"/>
    <circle cx="100" cy="100" r="83.4" fill="none" stroke="{INK}" stroke-width="1.2"/>
  </symbol>"""

KEEPSAKE = f"""
  <!-- keepsake charm (display only; ch24 'a keepsake may be displayed'; this one = the family-token variant) -->
  <symbol id="kp3-token" viewBox="0 0 26 44" overflow="visible">
    <path d="M10 0C9 5 11 8 12.4 12M16 0C17 5 15 8 13.6 12" fill="none" stroke="{INK}" stroke-width="3.6" stroke-linecap="round"/>
    <path d="M10 0C9 5 11 8 12.4 12M16 0C17 5 15 8 13.6 12" fill="none" stroke="url(#t3-straw)" stroke-width="1.9" stroke-linecap="round"/>
    <ellipse cx="13" cy="13.4" rx="3.4" ry="2.8" fill="url(#t3-straw)" {O} stroke-width="1.5"/>
    <circle cx="13" cy="28" r="11" fill="url(#t3-woodR)" {O} stroke-width="2.2"/>
    <circle cx="13" cy="19.6" r="1.7" fill="#1A0F06"/>
    <circle cx="13" cy="28.6" r="6.6" fill="none" stroke="#2A1608" stroke-width="1.2"/>
    <circle cx="13" cy="29.3" r="6.6" fill="none" stroke="#F6DCA6" stroke-width=".6" opacity=".45"/>
    <circle cx="13" cy="28.6" r="2.2" fill="#2A1608"/><circle cx="13.5" cy="29.2" r="2.2" fill="none" stroke="#F6DCA6" stroke-width=".5" opacity=".4"/>
    <path d="M4 25A9.6 9.6 0 0 1 9.4 18.6" fill="none" stroke="#FFF0C8" stroke-width="1" opacity=".85"/>
  </symbol>"""

CARRY = """
  <!-- carried over unchanged from round 2 (stand-in bust, tracker glyphs) -->
  <radialGradient id="gBust" cx=".5" cy=".35" r=".8"><stop offset="0" stop-color="#3c443f"/><stop offset="1" stop-color="#1b211e"/></radialGradient>
  <linearGradient id="gGrey" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#6E7370"/><stop offset=".45" stop-color="#A9ADAA"/><stop offset="1" stop-color="#5F6461"/></linearGradient>
  <symbol id="bust" viewBox="0 0 60 60">
    <rect width="60" height="60" fill="url(#gBust)"/>
    <path d="M5 61C7 47 17 42 30 42S53 47 55 61Z" fill="url(#gGrey)" stroke="#0B0F0C" stroke-width="1.3"/>
    <path d="M25 34H35V44C33 45.5 27 45.5 25 44Z" fill="#8A8E8B" stroke="#0B0F0C" stroke-width="1.2"/>
    <ellipse cx="30" cy="25" rx="10.5" ry="12.8" fill="#A7ABA8" stroke="#0B0F0C" stroke-width="1.3"/>
    <path d="M30 13V37" stroke="#7E827F" stroke-width=".8" stroke-dasharray="2 2"/>
    <path d="M21 25.5H39" stroke="#7E827F" stroke-width=".8" stroke-dasharray="2 2"/>
    <ellipse cx="30" cy="43" rx="5" ry="1.6" fill="none" stroke="#5F6461" stroke-width="1"/>
  </symbol>
  <symbol id="g-lantern" viewBox="0 0 14 18"><path d="M7 1V3M4 3H10L11 6V14L9 16H5L3 14V6Z" fill="#1D2A23" stroke="#D8BD79" stroke-width="1.5" stroke-linejoin="round"/><ellipse cx="7" cy="10" rx="2" ry="3" fill="#E3A548"/></symbol>
  <symbol id="g-knotpin" viewBox="0 0 20 20"><path d="M8 13L5 19.5M12 13L15 19.5" stroke="#0B0F0C" stroke-width="3.6" stroke-linecap="round"/><path d="M8 13L5 19.5M12 13L15 19.5" stroke="#D8BD79" stroke-width="1.8" stroke-linecap="round"/><circle cx="10" cy="8.5" r="7" fill="#0B0F0C"/><circle cx="10" cy="8.5" r="5.8" fill="#D8BD79"/><circle cx="10" cy="8.5" r="2.6" fill="none" stroke="#5a3d1e" stroke-width="1.6"/></symbol>
  <symbol id="g-curl" viewBox="0 0 20 16"><path d="M3 7C3 3 7 1.5 10.5 1.5S18 3.5 18 7.5 14 13 10 13H7L3 15.5 4.5 11.5C3.5 10.3 3 8.8 3 7Z" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linejoin="round"/></symbol>
"""

def all_defs():
    return ("<defs>" + GRADIENTS + CARRY.replace("{{","{").replace("}}","}") + IC_MEASURED + IC_SHIELDTURN + IC_IRONGUARD + IC_STEW + IC_AXE + timber()
            + LOCK + OOR + MM + ring_cord() + ring_band() + ring_hostile() + LVL + rim_map() + KEEPSAKE + "\n</defs>")
