import re, os
d = os.path.dirname(os.path.abspath(__file__))
p = os.path.join(d, 'defs3.py'); s = open(p, encoding='utf-8').read()

def rep_block(s, start_marker, end_marker, new):
    a = s.index(start_marker); b = s.index(end_marker, a)
    return s[:a] + new + s[b:]

# 1) drop shadow switchable (silhouette test turns it off with --icdrop:none)
s = s.replace('filter="url(#t3-drop)"', 'style="filter:var(--icdrop,url(#t3-drop))"')

# 2) timber: separated rods so the silhouette shows three logs
TIMBER = '''def timber():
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

'''
s = rep_block(s, 'def timber():', 'LOCK = f"""', TIMBER)

# 3) achievements: ribbons spread in a V, no top band (silhouette = medal, not a kettlebell)
ACH = '''  <symbol id="mm3-achievements" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
    <path d="M6 3H13.6L22 20L16.6 23Z" fill="url(#t3-ribbon)" {O} stroke-width="1.8"/>
    <path d="M40 3H32.4L24 20L29.4 23Z" fill="url(#t3-banner)" {O} stroke-width="1.8"/>
    <path d="M7.6 4.4L15.6 20.6" stroke="#CFE0FA" stroke-width=".9" opacity=".8"/>
    <circle cx="23" cy="30" r="12.4" fill="url(#t3-brass)" {O} stroke-width="2.2"/>
    <circle cx="23" cy="30" r="9.4" fill="none" stroke="#6B4E1E" stroke-width="1.2"/>
    <path d="M23 22.6L25.2 27.4L30.4 27.9L26.5 31.3L27.6 36.4L23 33.8L18.4 36.4L19.5 31.3L15.6 27.9L20.8 27.4Z" fill="#FBEBB4" stroke="#6B4E1E" stroke-width="1.1" stroke-linejoin="round"/>
    <path d="M12.6 27A10.8 10.8 0 0 1 20 19.4" fill="none" stroke="#FFFFFF" stroke-width="1.1" opacity=".8"/>
  </g></symbol>

'''
s = rep_block(s, '  <symbol id="mm3-achievements"', '  <symbol id="mm3-map"', ACH)

# 4) spellbook: open book (silhouette = open pages, not a slab)
BOOK = '''  <symbol id="mm3-spellbook" viewBox="0 0 46 46"><g style="filter:var(--icdrop,url(#t3-drop))">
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

'''
s = rep_block(s, '  <symbol id="mm3-spellbook"', '  <symbol id="mm3-achievements"', BOOK)

# 5) chest: lower lid, taller box
s = s.replace('<path d="M6 22C6 13 12 8 23 8S40 13 40 22Z" fill="url(#t3-wood)"', '<path d="M6 21C6 15 12 11.4 23 11.4S40 15 40 21Z" fill="url(#t3-wood)"')
s = s.replace('<path d="M12 9.8V39M34 9.8V39" stroke="{INK}" stroke-width="4.4"/><path d="M12 9.8V39M34 9.8V39"', '<path d="M12 12.6V39M34 12.6V39" stroke="{INK}" stroke-width="4.4"/><path d="M12 12.6V39M34 12.6V39"')
s = s.replace('<path d="M6 22H40V39H6Z" fill="url(#t3-woodV)" {O} stroke-width="2.2"/>\n    <path d="M6 21C6', '<path d="M6 21H40V39H6Z" fill="url(#t3-woodV)" {O} stroke-width="2.2"/>\n    <path d="M6 21C6')
s = s.replace('<path d="M7.6 20C8.2 14.4 12.6 10.4 19 9.8"', '<path d="M7.6 19.4C8.4 15.4 12.6 12.8 19 12.4"')
open(p, 'w', encoding='utf-8').write(s)

# fonts-ok note to bottom right
b = os.path.join(d, 'build3.py'); t = open(b, encoding='utf-8').read()
t = t.replace("d.style.cssText='right:24px;top:1px;left:auto;line-height:16px;padding:0 8px'", "d.style.cssText='right:24px;bottom:4px;left:auto;top:auto;line-height:16px;padding:0 8px'")
open(b, 'w', encoding='utf-8').write(t)
print('ok')
