"""Alpha leaf atlas for woodland set dressing (512 px, 2x2 cells, neutral-light colour for tinting).
Cells: [0] layered fan leaf (Thaelun), [1] broad heart leaf with pale veins, [2] fern frond, [3] hanging vine strand.
The alpha defines the silhouette (LESSONS: one shared pointed mesh made every leaf a spear).
python -I tex_leaf.py <out_dir>"""
import sys, os, math
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

out = sys.argv[1]; os.makedirs(out, exist_ok=True)
N = 512; C = N // 2
col = Image.new("RGB", (N, N), (200, 220, 180)); alpha = Image.new("L", (N, N), 0)
emis = Image.new("RGB", (N, N), (0, 0, 0))
dc = ImageDraw.Draw(col); da = ImageDraw.Draw(alpha); de = ImageDraw.Draw(emis)
rng = np.random.default_rng(7)

def leaf_poly(cx, cy, length, width, ang, tipsharp=1.0, n=24):
    pts_l, pts_r = [], []
    for i in range(n + 1):
        t = i / n
        w = math.sin(math.pi * t) ** tipsharp * width / 2 * (1 - 0.3 * t)
        x = t * length
        pts_l.append((x, w)); pts_r.append((x, -w))
    pts = pts_l + pts_r[::-1]
    ca, sa = math.cos(ang), math.sin(ang)
    return [(cx + x * ca - y * sa, cy + x * sa + y * ca) for x, y in pts]

def shade(poly, base, vein=True, cx=0, cy=0, length=0, ang=0):
    da.polygon(poly, fill=255)
    dc.polygon(poly, fill=base)
    if vein:
        ex, ey = cx + math.cos(ang) * length * 0.95, cy + math.sin(ang) * length * 0.95
        dc.line([(cx, cy), (ex, ey)], fill=(245, 250, 235), width=3)
        for k in range(1, 7):
            t = k / 7; px, py = cx + math.cos(ang) * length * t, cy + math.sin(ang) * length * t
            for s in (1, -1):
                a2 = ang + s * 0.9
                dc.line([(px, py), (px + math.cos(a2) * length * 0.18, py + math.sin(a2) * length * 0.18)], fill=(230, 240, 220), width=1)

# [0] layered fan leaf: 7 rounded blades fanning from a point (top-left cell)
ox, oy = C * 0.5, C * 0.95
for k in range(7):
    ang = math.radians(-160 + k * 23)
    L = C * (0.62 + 0.18 * math.sin(k / 6 * math.pi))
    tone = 190 + int(rng.integers(-20, 20))
    shade(leaf_poly(ox, oy, L, L * 0.38, ang, 0.8), (tone - 20, tone, tone - 40), True, ox, oy, L, ang)
# [1] broad heart leaf (top-right)
ox, oy = C + C * 0.5, C * 0.92
shade(leaf_poly(ox, oy, C * 0.85, C * 0.7, math.radians(-90), 0.6, 30), (205, 225, 190), True, ox, oy, C * 0.85, math.radians(-90))
# glowing vein tips on the heart leaf (Anima)
for k in range(5):
    t = 0.3 + 0.12 * k
    de.ellipse([ox - 3, oy - C * 0.85 * t - 3, ox + 3, oy - C * 0.85 * t + 3], fill=(30, 230, 210))
# [2] fern frond (bottom-left): rachis + many leaflets
ox, oy = C * 0.5, N - 8
for k in range(18):
    t = k / 18; px, py = ox, oy - t * C * 0.95
    L = C * 0.32 * (1 - t) ** 0.6 + 6
    for s in (1, -1):
        ang = math.radians(-90 + s * 70)
        shade(leaf_poly(px, py, L, L * 0.4, ang, 1.0, 10), (180, 215, 170), False)
dc.line([(ox, oy), (ox, oy - C * 0.97)], fill=(150, 170, 120), width=4); da.line([(ox, oy), (ox, oy - C * 0.97)], fill=255, width=4)
# [3] hanging vine strand (bottom-right): wavy stem with small leaves
ox = C + C * 0.5
pts = [(ox + 10 * math.sin(i * 0.35), C + 6 + i * 4) for i in range(62)]
da.line(pts, fill=255, width=5); dc.line(pts, fill=(140, 170, 110), width=5)
for i in range(4, 62, 4):
    x, y = pts[i]; s = 1 if (i // 4) % 2 else -1
    shade(leaf_poly(x, y, 30, 14, math.radians(90 - s * 50), 0.8, 10), (190, 220, 175), False)

alpha = alpha.filter(ImageFilter.GaussianBlur(0.7))
# soften colour into a little noise so tint keeps texture
arr = np.asarray(col).astype(np.float32)
arr *= (0.9 + 0.1 * rng.random((N, N, 1)))
rgba = np.dstack([np.clip(arr, 0, 255).astype(np.uint8), np.asarray(alpha)])
Image.fromarray(rgba, "RGBA").save(os.path.join(out, "T_LeafAtlas_D.png"))
emis.filter(ImageFilter.GaussianBlur(1.5)).save(os.path.join(out, "T_LeafAtlas_E.png"))
print("LEAF_DONE")
