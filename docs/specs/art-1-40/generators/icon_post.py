"""Post-process raw 512 px icon renders into 256 px inventory icons:
dark ink outline (anime read, small-size legibility), soft contact shadow, transparent margin.
Usage: python -I icon_post.py <raw_dir> <out_dir> [prefix]
"""
import sys, os, glob
import numpy as np
from PIL import Image, ImageFilter

raw, out = sys.argv[1], sys.argv[2]
prefix = sys.argv[3] if len(sys.argv) > 3 else "T_ICON_"
os.makedirs(out, exist_ok=True)
n = 0
for f in sorted(glob.glob(os.path.join(raw, "*.png"))):
    im = Image.open(f).convert("RGBA")
    a = im.split()[3]
    # outline: dilate alpha ~7 px at 512 (= ~3.5 px at 256)
    dil = a.filter(ImageFilter.MaxFilter(15))
    dil = dil.filter(ImageFilter.GaussianBlur(1.2))
    rgb = np.asarray(im).astype(np.float32) / 255.0
    col = rgb[..., :3]; al = rgb[..., 3:4]
    # outline colour: very dark, slightly tinted by the item's mean colour
    m = (col * al).sum((0, 1)) / max(al.sum(), 1)
    ink = np.clip(m * 0.18 + np.array([0.03, 0.035, 0.045]), 0, 1)
    da = np.asarray(dil).astype(np.float32)[..., None] / 255.0
    base = np.concatenate([np.broadcast_to(ink, col.shape), da], -1)
    # shadow under the outline
    sh = Image.fromarray((da[..., 0] * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(10))
    sha = np.asarray(sh).astype(np.float32)[..., None] / 255.0 * 0.45
    sha = np.roll(np.roll(sha, 10, 0), 6, 1)
    canvas = np.zeros_like(rgb)
    canvas[..., 3:4] = sha
    def over(dst, src):
        sa = src[..., 3:4]; dA = dst[..., 3:4]
        oa = sa + dA * (1 - sa)
        oc = (src[..., :3] * sa + dst[..., :3] * dA * (1 - sa)) / np.maximum(oa, 1e-6)
        return np.concatenate([oc, oa], -1)
    canvas = over(canvas, base)
    canvas = over(canvas, rgb)
    img = Image.fromarray((np.clip(canvas, 0, 1) * 255).astype(np.uint8), "RGBA")
    img = img.resize((256, 256), Image.LANCZOS)
    img.save(os.path.join(out, prefix + os.path.basename(f)))
    n += 1
print("ICON_POST_DONE", n)
