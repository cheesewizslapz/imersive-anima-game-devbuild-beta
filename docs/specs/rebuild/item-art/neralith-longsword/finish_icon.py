"""Hand-finish pass for the Neralith Longsword icon (run: python -I finish_icon.py <folder>).

Input: neralith_longsword_render_1024.png and anchors.json from build_icon.py.
The finish is applied AFTER downscaling, separately at each output size, so the outline, rim and glints
stay at least 1 px wide at 64/48 (council fix, 2026-10-28). Glossy, punchy, painterly (Tyler 2026-10-28).
Steps per size: premultiplied downscale -> painted light-to-dark blade sweep and vein strokes (house recipe) -> alpha-masked crispen -> painted cool rim on the upper-left
silhouette -> dark outline -> glints at the tip and guard anchors -> clear near-zero alpha.
No grade colour is baked in: the UI adds the grade glow (grade is per item instance, ch01).
"""
import json
import math
import sys
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageEnhance, ImageFilter

D = Path(sys.argv[1] if len(sys.argv) > 1 else ".")
src = Image.open(D / "neralith_longsword_render_1024.png").convert("RGBA")
anchors = json.loads((D / "anchors.json").read_text())["anchors"]

# a little extra punch on the master before sizing (glossy, painterly)
rgb = ImageEnhance.Contrast(src.convert("RGB")).enhance(1.12)
rgb = ImageEnhance.Color(rgb).enhance(1.08)
src = Image.merge("RGBA", (*rgb.split(), src.getchannel("A")))


import numpy as np

# Blade line in image space (0..1): guard boss -> tip, from the 3D anchors. Half-width ~4.2% of the frame
# (0.026 m x 1.4 icon widening over the ortho frame).
G = np.array(anchors["guard"])
T = np.array(anchors["tip"])
HW = 0.042

# House recipe vein strokes (Tyler 2026-10-28: bold enough for 64 px). Points are (u along the blade 0..1,
# v across in half-widths, -1..1). Kept inside +/-0.45 so they stay off the polished bevels.
VEINS = [
    [(0.12, 0.10), (0.22, -0.18), (0.31, 0.05), (0.42, -0.22), (0.52, -0.05), (0.63, -0.28)],
    [(0.42, -0.22), (0.47, 0.20), (0.55, 0.38)],                      # fork
    [(0.66, 0.22), (0.74, 0.02), (0.83, 0.18), (0.90, -0.02)],
]


def catmull(pts, steps):
    """Smooth a polyline through its points (Catmull-Rom), so veins curve instead of zigzagging."""
    ext = [pts[0]] + pts + [pts[-1]]
    out = []
    for i in range(1, len(ext) - 2):
        p0, p1, p2, p3 = ext[i - 1], ext[i], ext[i + 1], ext[i + 2]
        for s in range(steps):
            t = s / steps
            t2, t3 = t * t, t * t * t
            out.append(tuple(0.5 * (2 * p1[j] + (-p0[j] + p2[j]) * t + (2 * p0[j] - 5 * p1[j] + 4 * p2[j] - p3[j]) * t2
                                    + (-p0[j] + 3 * p1[j] - 3 * p2[j] + p3[j]) * t3) for j in (0, 1)))
    out.append(pts[-1])
    return out


def blade_point(u, v, size):
    d = T - G
    n = np.array([-d[1], d[0]]) / np.linalg.norm(d)
    p = G + d * u + n * v * HW
    return (p[0] * size, p[1] * size)


def sweep_and_veins(im, size):
    """Painted light-to-dark sweep down the blade + crisp dark veins (the house finish recipe)."""
    arr = np.asarray(im).astype(np.float32)
    h = size
    yy, xx = np.mgrid[0:h, 0:h] / h
    d = T - G
    L = np.linalg.norm(d)
    u = ((xx - G[0]) * d[0] + (yy - G[1]) * d[1]) / (L * L)
    v = np.abs((xx - G[0]) * -d[1] + (yy - G[1]) * d[0]) / L
    on_blade = (u > 0.04) & (u < 1.02) & (v < HW * 1.15)
    # Tyler 2026-10-28: the sweep must be obvious even at bar size (bright tip, dark guard end)
    lo, hi = (0.50, 1.32) if size <= 96 else (0.60, 1.25)
    f = np.where(on_blade, lo + (hi - lo) * np.clip(u, 0, 1), 1.0)
    arr[..., :3] = np.clip(arr[..., :3] * f[..., None], 0, 255)
    out = Image.fromarray(arr.astype(np.uint8), "RGBA")

    # Veins: dark slate-blue set into the metal, with a faint lit edge on the upper-left (Tyler 2026-10-28).
    # At 48 px only the main stroke is drawn (no fork, no third vein) so it doesn't break into dashes.
    veins = VEINS[:1] if size <= 48 else VEINS
    dark = Image.new("RGBA", out.size, (0, 0, 0, 0))
    lit = Image.new("RGBA", out.size, (0, 0, 0, 0))
    dd, ld = ImageDraw.Draw(dark), ImageDraw.Draw(lit)
    wmax = max(1.0, 0.0085 * size) if size >= 128 else 1.4      # bold enough to survive at 64/48
    va = 200 if size >= 128 else 235
    for vein in veins:
        pts = catmull([blade_point(u_, v_, size) for u_, v_ in vein], 10)
        n = len(pts)
        for i in range(n - 1):                                          # tapered: thick in the middle, thin at the ends
            t = i / (n - 2)
            w = max(1, round(wmax * (0.35 + 0.65 * math.sin(math.pi * t))))
            dd.line((pts[i], pts[i + 1]), fill=(24, 32, 46, va), width=w)
            if size >= 128:
                o = max(1, w * 0.7)
                ld.line(((pts[i][0] - o, pts[i][1] - o), (pts[i + 1][0] - o, pts[i + 1][1] - o)),
                        fill=(185, 205, 230, 80), width=max(1, w // 2))
    if size >= 256:
        dark = dark.filter(ImageFilter.GaussianBlur(0.35 * size / 512))
        lit = lit.filter(ImageFilter.GaussianBlur(0.35 * size / 512))
    blade_mask = Image.fromarray((on_blade * 255).astype(np.uint8), "L")
    keep = ImageChops.multiply(blade_mask, out.getchannel("A"))
    for layer in (lit, dark):
        layer.putalpha(ImageChops.multiply(layer.getchannel("A"), keep))
        out = Image.alpha_composite(out, layer)
    return out


def finish(size):
    im = src.convert("RGBa").resize((size, size), Image.LANCZOS).convert("RGBA")   # premultiplied: no halos
    im = sweep_and_veins(im, size)
    a = im.getchannel("A")
    k = size / 1024
    px = max(1, round(3 * k))             # rim / outline width in px at this size

    # crispen the paint, only where the sword is
    sharp = im.convert("RGB").filter(ImageFilter.UnsharpMask(radius=max(0.6, 2 * k), percent=80, threshold=1))
    im = Image.merge("RGBA", (*Image.composite(sharp, im.convert("RGB"), a).split(), a))

    # painted cool rim along the whole upper-left silhouette (leaf tips included)
    rim = ImageChops.subtract(a, ImageChops.offset(a, px, px))
    if size >= 256:
        rim = rim.filter(ImageFilter.GaussianBlur(0.6 * px))
    rim_layer = Image.new("RGBA", im.size, (165, 205, 255, 0))
    rim_layer.putalpha(ImageChops.multiply(rim.point(lambda v: int(v * 0.75)), a))
    im = Image.alpha_composite(im, rim_layer)

    # dark outline behind (readability on any panel)
    grow = a.filter(ImageFilter.MaxFilter(2 * px + 1))
    if size >= 256:
        grow = grow.filter(ImageFilter.GaussianBlur(0.5 * px))
    outline = Image.new("RGBA", im.size, (12, 9, 6, 0))
    outline.putalpha(grow.point(lambda v: int(v * 0.9)))
    im = Image.alpha_composite(outline, im)

    # glints at the anchors from the 3D scene (tip big, guard smaller)
    gl = Image.new("RGBA", im.size, (0, 0, 0, 0))
    g = ImageDraw.Draw(gl)
    for key, rr in (("tip", 0.034), ("guard", 0.026)):
        if key == "guard" and size < 128:
            continue                      # below 128 px only the tip star, so the eye goes to the tip
        cx, cy = anchors[key][0] * size, anchors[key][1] * size
        r = max(2.0, rr * size)
        w = 1 if size < 256 else max(1, round(2 * k * 2))
        for i in range(int(r), 0, -1):
            t = i / r
            col = (255, 246, 226, int(240 * (1 - t) ** 1.4))
            g.line((cx - i, cy, cx + i, cy), fill=col, width=w)
            g.line((cx, cy - i, cx, cy + i), fill=col, width=w)
        d = max(1.0, 3 * k * 2)
        g.ellipse((cx - d, cy - d, cx + d, cy + d), fill=(255, 252, 240, 245))
    im = Image.alpha_composite(im, gl)

    # clear near-zero alpha (no grey fringe in the atlas)
    a2 = im.getchannel("A").point(lambda v: 0 if v < 4 else v)
    im.putalpha(a2)
    clear = Image.new("RGBA", im.size, (0, 0, 0, 0))
    im = Image.composite(im, clear, a2.point(lambda v: 255 if v else 0))   # RGB = 0 where alpha = 0 (keep Godot Fix Alpha Border on)
    return im


finish(1024).save(D / "neralith_longsword_icon_1024.png")
for s in (512, 256, 128, 96, 64, 48):
    finish(s).save(D / f"neralith_longsword_icon_{s}.png")
print("finished", sorted(p.name for p in D.glob("neralith_longsword_icon_*.png")))
