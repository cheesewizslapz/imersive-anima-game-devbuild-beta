"""Bend the land around straight stream runs and the old escarpment line, then the water pass reruns on it."""
import json, numpy as np
from scipy import ndimage as ndi
from skimage.transform import probabilistic_hough_line
from skimage.draw import line as skline
from warpfield import waves
C = 4.0; n = 2048; O = -4096.0
H = np.load('relief_nat_4m.npy').astype(float)
xs = O + (np.arange(n) + 0.5) * C; X = xs[None, :]; Z = xs[:, None]
ch = np.load('chan4m.npy'); A = np.load('acc4m.npy') * 16
m = ch & (A > 57600); m[:6] = m[-6:] = False; m[:, :6] = m[:, -6:] = False
segs = probabilistic_hough_line(m, threshold=10, line_length=int(180 / C), line_gap=1, rng=1)
strip = np.zeros((n, n), bool)
for (x0, y0), (x1, y1) in segs:
    rr, cc = skline(y0, x0, y1, x1); strip[rr, cc] = True
F = json.load(open('/mnt/user-data/uploads/GameEngine/_checkpoints_v41/terrain_before_relief/world8k/features_8k.json'))
F['middle_edge'] = [[-2047, -1342], [0, -1300], [2047, -1238]]
for key in ('escarpment_east', 'escarpment_west', 'middle_edge'):
    pts = F.get(key) or []
    pts = [p if isinstance(p, (list, tuple)) else [p.get('x'), p.get('z')] for p in pts]
    for a, b in zip(pts[:-1], pts[1:]):
        try:
            rr, cc = skline(int((a[-1] - O) / C), int((a[0] - O) / C), int((b[-1] - O) / C), int((b[0] - O) / C))
            ok = (rr >= 0) & (rr < n) & (cc >= 0) & (cc < n); strip[rr[ok], cc[ok]] = True
        except Exception as e: pass
keep = np.load('wobble_keep_4m.npy') if False else None
D = '/mnt/user-data/uploads/GameEngine/immersive-anima-v4.3/data/'
def sstep(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
kp = sstep((np.hypot(X, Z) - 600) / 400) * sstep((np.hypot(X + 1859, Z + 1220) - 470) / 330)
for v in json.load(open(D + 'world8k/villages.json'))['villages']:
    if v.get('centre'): kp = np.minimum(kp, sstep((np.hypot(X - v['centre'][0], Z - v['centre'][1]) - 150) / 250))
w = np.clip(ndi.gaussian_filter(ndi.binary_dilation(strip, iterations=10).astype(float), 12) * 2.5, 0, 1) * kp
ax = 90.0 * np.tanh(waves(X, Z, 1111, 250, 600, 8) * 0.8) * w; az = 90.0 * np.tanh(waves(X, Z, 1212, 250, 600, 8) * 0.8) * w
si = (X + ax - O) / C - 0.5; sj = (Z + az - O) / C - 0.5
Hb = ndi.map_coordinates(H, [np.broadcast_to(sj, (n, n)), np.broadcast_to(si, (n, n))], order=3, mode='nearest')
Hb = Hb * (1 - 0.5 * w) + ndi.gaussian_filter(Hb, 3) * 0.5 * w
print('straight stream runs bent: %d; escarpment lines included; area touched %.1f km2' % (len(segs), (w > 0.2).sum() * 16 / 1e6))
np.save('relief_nat_4m.npy', Hb.astype(np.float32))
