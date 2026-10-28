import re
p='defs3.py'; s=open(p,encoding='utf-8').read()
def rep_block(s, start_marker, end_marker, new):
    a=s.index(start_marker); b=s.index(end_marker,a)
    return s[:a]+new+s[b:]
SHIELD='''IC_SHIELDTURN = f"""
  <!-- Shield Turn: round wooden shield turned to meet a frontal blow (Lv 2 node); arrow kept clear of the shield for the silhouette -->
  <symbol id="ic3-shieldturn" viewBox="0 0 46 46"><g filter="url(#t3-drop)">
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

'''
IRON='''IC_IRONGUARD = f"""
  <!-- Iron Guard: iron tower shield planted with the blade behind it (Lv 5); wide crossguard shows above the shield -->
  <symbol id="ic3-ironguard" viewBox="0 0 46 46"><g filter="url(#t3-drop)">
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

'''
TIMBER='''def timber():
    # three pale segmented logs, parallel, staggered flat-cut ends (silhouette: stepped bundle), cord round the middle
    logs = [(-9.4, -15, 13.5), (0, -19, 17.5), (9.4, -13.5, 19)]
    r = 4.5
    parts = ""
    for (y, x0, x1) in logs:
        parts += (f'<path d="M{x0} {f(y-r)}H{x1}V{f(y+r)}H{x0}Z" fill="url(#t3-pale)" {O} stroke-width="2"/>'
                  f'<path d="M{x0+1} {f(y-r+1.1)}H{x1-1}" stroke="#FFFFFF" stroke-width="1" opacity=".75"/>')
        segs = ""
        x = x0 + 8
        while x < x1 - 3:
            segs += f"M{f(x)} {f(y-r)}Q{f(x+1.6)} {y} {f(x)} {f(y+r)}"
            x += 8.5
        parts += f'<path d="{segs}" fill="none" stroke="#7F6C47" stroke-width="1.2"/>'
        parts += (f'<ellipse cx="{x0}" cy="{y}" rx="2.8" ry="{r}" fill="url(#t3-paleEnd)" {O} stroke-width="1.8"/>'
                  f'<ellipse cx="{f(x0+.2)}" cy="{y}" rx="1.4" ry="2.4" fill="none" stroke="#B48C58" stroke-width=".8"/>'
                  f'<ellipse cx="{x1}" cy="{y}" rx="1.4" ry="{r}" fill="#A8855A" {O} stroke-width="1.4"/>')
    cord = (f'<path d="M3.2 -15V15" stroke="{INK}" stroke-width="4.6"/>'
            f'<path d="M3.2 -15V15" stroke="url(#t3-strawH)" stroke-width="3"/>'
            f'<path d="M2 -14.4V14.4" stroke="#FFF4CC" stroke-width=".7" opacity=".9"/>')
    return f"""
  <!-- Thaelun timber: pale segmented logs (ch33 'pale segmented trunk'), cord-tied -->
  <symbol id="ic3-timber" viewBox="0 0 46 46"><g filter="url(#t3-drop)"><g transform="translate(23 23.5) rotate(-28) scale(.92)">
    {parts}{cord}
  </g></g></symbol>"""

'''
s=rep_block(s,'IC_SHIELDTURN = f"""','IC_IRONGUARD = f"""',SHIELD)
s=rep_block(s,'IC_IRONGUARD = f"""','IC_STEW = f"""',IRON)
s=rep_block(s,'def timber():','LOCK = f"""',TIMBER)
CHEST='''  <symbol id="mm3-collections" viewBox="0 0 46 46"><g filter="url(#t3-drop)">
    <path d="M3.4 24.6C1 24.6 1 31.4 3.4 31.4M42.6 24.6C45 24.6 45 31.4 42.6 31.4" fill="none" stroke="{INK}" stroke-width="4"/>
    <path d="M3.4 24.6C1 24.6 1 31.4 3.4 31.4M42.6 24.6C45 24.6 45 31.4 42.6 31.4" fill="none" stroke="url(#t3-brass)" stroke-width="2.2"/>
    <rect x="6" y="37" width="6" height="5" fill="url(#t3-brass)" {O} stroke-width="1.6"/><rect x="34" y="37" width="6" height="5" fill="url(#t3-brass)" {O} stroke-width="1.6"/>
    <path d="M6 22H40V39H6Z" fill="url(#t3-woodV)" {O} stroke-width="2.2"/>
    <path d="M6 22C6 13 12 8 23 8S40 13 40 22Z" fill="url(#t3-wood)" {O} stroke-width="2.2"/>
    <path d="M12 9.8V39M34 9.8V39" stroke="{INK}" stroke-width="4.4"/><path d="M12 9.8V39M34 9.8V39" stroke="url(#t3-brassH)" stroke-width="2.8"/>
    <path d="M6 22H40" stroke="{INK}" stroke-width="2"/>
    <rect x="19.4" y="19" width="7.2" height="8.4" rx="1.2" fill="url(#t3-brass)" {O} stroke-width="1.6"/>
    <circle cx="23" cy="22.6" r="1.2" fill="{INK}"/><path d="M23 23V25.4" stroke="{INK}" stroke-width="1.2"/>
    <path d="M7.6 20C8.2 14.4 12.6 10.4 19 9.8" fill="none" stroke="#FFE6B8" stroke-width="1" opacity=".8"/>
    <path d="M8 30H40M8 35H40" stroke="#3E2714" stroke-width=".9" opacity=".7"/>
  </g></symbol>

'''
s=rep_block(s,'  <symbol id="mm3-collections"','  <symbol id="mm3-guide"',CHEST)
open(p,'w',encoding='utf-8').write(s)
print('patched')
