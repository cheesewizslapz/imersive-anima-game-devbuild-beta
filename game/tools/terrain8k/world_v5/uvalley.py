"""Glacial U-valleys for the east range and west massif: the biggest mountain valleys get a broad flat-ish floor and
steep walls (trough), side valleys stay V-shaped and end higher up as hanging valleys (their creeks fall into the trough).
Only lowers ground. In: final_4m.npy. Out: final_u_4m.npy."""
import numpy as np
from scipy import ndimage as ndi
from warpfield import waves
C = 4.0; n = 2048; O = -4096.0
H = np.load('final_4m.npy').astype(np.float64)
ch = np.load('chancells4m.npy'); A = np.load('acc4m.npy') * 16
xs = O + (np.arange(n) + 0.5) * C; X = xs[None, :]; Z = xs[:, None]
def sstep(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
mount = np.maximum(sstep((np.load('range_M_4m.npy') - 0.3) / 0.5), sstep(1 - np.hypot(X + 3150, (Z + 1350) / 1.15) / 1300.0))
trunk = ch & (A > 3.0e5) & (H + 60 > 330) & (mount > 0.5)          # glacier trunks: big mountain valleys, high up
trunk = ndi.binary_opening(trunk, iterations=0) if False else trunk
lab, k = ndi.label(ndi.binary_dilation(trunk, iterations=2)); sz = ndi.sum(np.ones_like(H), lab, range(1, k + 1))
keep = np.isin(lab, 1 + np.nonzero(sz * 16 > 1.2e4)[0]) & trunk     # trunks at least ~ 1 km long-ish
dist = ndi.distance_transform_edt(~keep) * C
# smooth floor field: normalised blur of the trunk bed heights (no seams between valleys), walls only lower ground
bedv = np.where(keep, ndi.grey_erosion(H, size=3), 0.0)
num = ndi.gaussian_filter(bedv, 12); den = ndi.gaussian_filter(keep.astype(float), 12)
bed = num / np.maximum(den, 1e-6)
Aw = ndi.maximum_filter(np.where(keep, A, 0), size=61)
Wv = np.clip(70 + 60 * np.sqrt(Aw / 3.0e5), 70, 200) * (1 + 0.12 * waves(X, Z, 3001, 400, 1200, 6))
floorw = 0.35 * Wv
t = np.clip((dist - floorw) / (Wv - floorw), 0, 1)
rel = np.maximum(H - bed, 0)
hp = H - ndi.gaussian_filter(H, 5)                                  # the rock detail of the old slopes
u = bed + 0.8 + rel * t ** 1.6 + hp * (0.35 + 0.65 * t) + 1.2 * np.tanh(waves(X, Z, 3002, 50, 140, 6)) * (1 - t)
w = (1 - sstep((dist - 0.8 * Wv) / (0.45 * Wv))) * mount * sstep(den / 0.01)
Hn = np.minimum(H, H * (1 - w) + u * w)
Hn = H + (Hn - H) * sstep(w * 1.3)
d = H - Hn
print('trunks kept: %d cells; ground lowered on %.1f km2, mean %.1f m, max %.0f m' % (keep.sum(), (d > 1).sum() * 16 / 1e6, d[d > 1].mean(), d.max()))
np.save('final_u_4m.npy', Hn.astype(np.float32))
# before/after picture of the east range
from PIL import Image
def hs(a):
    gy, gx = np.gradient(a, C); sl = np.arctan(np.hypot(gx, gy)); asp = np.arctan2(-gx, gy)
    return (40 + 200 * np.clip(np.sin(np.radians(40)) * np.cos(sl) + np.cos(np.radians(40)) * np.sin(sl) * np.cos(np.radians(315) - asp), 0, 1)).astype(np.uint8)
x0 = int((1300 + 4096) / C); z1 = int((-700 + 4096) / C)
a = hs(H)[:z1, x0:]; b = hs(Hn)[:z1, x0:]
Image.fromarray(np.concatenate([a, np.full((a.shape[0], 8), 255, np.uint8), b], 1)).save('uvalley_before_after.png')
# cross-section through the biggest trunk
j, i = np.unravel_index(np.argmax(np.where(keep, A, 0)), A.shape)
print('profile at x %.0f z %.0f' % (O + i * C, O + j * C)); print('before', np.round(H[j, i - 60:i + 61:10]).astype(int)); print('after ', np.round(Hn[j, i - 60:i + 61:10]).astype(int))
