# Cuts the game's emblem (white background -> transparent, soft un-fringed edge; the same method as cut_kit.py) (start, Oct 12, 2026).
#   python3 -I cut_emblem.py <anima_emblem_b.png> <out.png> [max size]
import sys
import numpy as np
from PIL import Image
from scipy import ndimage
src, out = sys.argv[1], sys.argv[2]
size = int(sys.argv[3]) if len(sys.argv) > 3 else 768
rgb = np.asarray(Image.open(src).convert("RGB")).astype(np.float32)
mn = rgb.min(axis=2)
mx = rgb.max(axis=2)
whiteish = (mn > 236) & (mx - mn < 14)
lab, n = ndimage.label(whiteish)
border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
bg = np.isin(lab, list(border))
near = ndimage.binary_dilation(bg, iterations=2) & ~bg
alpha = np.where(bg, 0.0, 1.0)
a_edge = np.clip((255.0 - mn) / 60.0, 0.0, 1.0)
alpha = np.where(near, a_edge, alpha)
safe = np.maximum(alpha, 1e-3)[..., None]
col = np.where(near[..., None], np.clip((rgb - (1.0 - alpha[..., None]) * 255.0) / safe, 0, 255), rgb)
rgba = np.dstack([col, alpha * 255.0]).astype(np.uint8)
im = Image.fromarray(rgba)
bb = im.getbbox()
im = im.crop(bb)
s = size / max(im.size)
im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
im.save(out)
print("EMBLEM", im.size, "bbox", bb)
