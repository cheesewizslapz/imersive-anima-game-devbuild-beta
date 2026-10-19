"""No straight lines (Tyler, Oct 13 9 pm): 1) blend away old seams on the 1 km map-square borders,
2) wobble the whole map sideways (smooth, up to ~40 m) so leftover straight edges bend; protected spots stay put.
In: relief_range_4m.npy  Out: relief_nat_4m.npy"""
import json, numpy as np
from scipy import ndimage as ndi
from warpfield import waves
C = 4.0; n = 2048; O = -4096.0
U = '/mnt/user-data/uploads/GameEngine/'
H = np.load('relief_range_4m.npy').astype(np.float64)
xs = O + (np.arange(n) + 0.5) * C; X = xs[None, :]; Z = xs[:, None]
def sstep(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
# 1. seams: excess step across each 1024 m border, removed half from each side over 200 m
fixed = []
for b in range(-3, 4):
    i = int((b * 1024 - O) / C)                       # first cell east of / south of the border
    for axis in (1, 0):
        a = H if axis == 1 else H.T
        step = a[:, i] - a[:, i - 1]; expect = 0.5 * ((a[:, i - 1] - a[:, i - 2]) + (a[:, i + 1] - a[:, i]))
        ex = ndi.gaussian_filter1d(step - expect, 3)
        if np.abs(ex).mean() < 0.8: continue
        d = (np.arange(n) - (i - 0.5)) * C            # signed distance from the border (m)
        w = 1 - sstep(np.abs(d) / 200.0)
        corr = -0.5 * ex[:, None] * np.sign(d)[None, :] * w[None, :]
        if axis == 1: H = H + corr
        else: H = H + corr.T
        fixed.append(('x' if axis == 1 else 'z', b * 1024, round(float(np.abs(ex).mean()), 2)))
print('seams blended (axis, border, mean excess step m):', fixed)
# 1b. tree hill: soften the creased spur edges on its flanks (flat top untouched)
dpin = np.hypot(X + 1859.0, Z + 1220.0)
wt = sstep((dpin - 430.0) / 150.0) * (1 - sstep((dpin - 3000.0) / 400.0))
H = H * (1 - 0.85 * wt) + ndi.gaussian_filter(H, 7.0) * 0.85 * wt
# 1c. the long bank east of the tree hill (old flat plain edge, z about -1250..-850): break it into humps and bays
band = sstep((Z + 1350.0) / 150.0) * (1 - sstep((Z + 800.0) / 150.0)) * sstep((X + 600.0) / 300.0) * (1 - sstep((X - 1900.0) / 300.0))
bx = 150.0 * np.tanh(waves(X, Z, 1414, 300, 900, 8) * 0.8) * band; bz = 150.0 * np.tanh(waves(X, Z, 1515, 300, 900, 8) * 0.8) * band
H = ndi.map_coordinates(H, [np.broadcast_to((Z + bz - O) / C - 0.5, (n, n)), np.broadcast_to((X + bx - O) / C - 0.5, (n, n))], order=3, mode='nearest')
H = H + band * 9.0 * np.tanh(waves(X, Z, 1616, 180, 500, 8) * 0.7)
print('tree flanks softened; long bank broken up')
# 2. wobble
D = U + 'immersive-anima-v4.3/data/'
prot = [(0.0, 0.0, 600.0, 1000.0), (-1859.0, -1220.0, 470.0, 800.0)]
for v in json.load(open(D + 'world8k/villages.json'))['villages']:
    if v.get('centre'): prot.append((float(v['centre'][0]), float(v['centre'][1]), 150.0, 400.0))
for q in json.load(open(D + 'life/zones_8k.json'))['zones']:
    pass                                                       # boss territories: not held still
cv = json.load(open(D + 'caves/mouths.json'))
for c in (cv.get('mouths', cv) if isinstance(cv, dict) else cv):
    p = c.get('pos') or c.get('position') or [c.get('x'), c.get('y'), c.get('z')]
    if p and p[0] is not None: prot.append((float(p[0]), float(p[2] if len(p) > 2 else p[1]), 80.0, 300.0))
keep = np.ones((n, n))
for (px, pz, r0, r1) in prot: keep = np.minimum(keep, sstep((np.hypot(X - px, Z - pz) - r0) / (r1 - r0)))
edge = np.minimum(np.minimum(X + 4096, 4096 - X), np.minimum(Z + 4096, 4096 - Z))
keep *= sstep(edge / 300.0)
AMP = 40.0
wx_ = waves(X, Z, 404, 600, 1800, 8); wz_ = waves(X, Z, 505, 600, 1800, 8)
dx = AMP * np.tanh(wx_ / wx_.std() * 0.8) * keep; dz = AMP * np.tanh(wz_ / wz_.std() * 0.8) * keep
src_i = (X + dx - O) / C - 0.5; src_j = (Z + dz - O) / C - 0.5
Hw = ndi.map_coordinates(H, [np.broadcast_to(src_j, (n, n)), np.broadcast_to(src_i, (n, n))], order=3, mode='nearest')
print('wobble: max shift %.0f m, protected spots %d, height change mean |%.2f| m' % (np.hypot(dx, dz).max(), len(prot), np.abs(Hw - H).mean()))
np.save('relief_nat_4m.npy', Hw.astype(np.float32))
np.save('wobble_4m.npz.npy', np.stack([dx, dz]).astype(np.float32))

# 3. leftover straight creases: bend them harder and soften them, only along those lines
from skimage.transform import probabilistic_hough_line
from skimage.draw import line as skline
def find_lines(H):
    lap = np.abs(ndi.laplace(ndi.gaussian_filter(H, 0.7))); loc = ndi.uniform_filter(lap, 25) + 1e-3
    cr = (lap > 4 * loc) & (lap > 0.6); cr[:6] = cr[-6:] = False; cr[:, :6] = cr[:, -6:] = False
    return probabilistic_hough_line(cr, threshold=10, line_length=int(120 / C), line_gap=3, rng=1)
for rnd in range(3):
    segs = find_lines(Hw)
    strip = np.zeros((n, n), bool)
    for (x0, y0), (x1, y1) in segs:
        rr, cc = skline(y0, x0, y1, x1); strip[rr, cc] = True
    strip = ndi.binary_dilation(strip, iterations=8)
    w = np.clip(ndi.gaussian_filter(strip.astype(float), 10) * 2.5, 0, 1) * keep
    a2x = 70.0 * np.tanh(waves(X, Z, 606 + rnd, 280, 700, 8) * 0.8) * w; a2z = 70.0 * np.tanh(waves(X, Z, 707 + rnd, 280, 700, 8) * 0.8) * w
    si = (X + a2x - O) / C - 0.5; sj = (Z + a2z - O) / C - 0.5
    Hb = ndi.map_coordinates(Hw, [np.broadcast_to(sj, (n, n)), np.broadcast_to(si, (n, n))], order=3, mode='nearest')
    Hs = ndi.gaussian_filter(Hb, 2.0)
    Hw = Hb * (1 - 0.7 * w) + Hs * (0.7 * w)
    print('round %d: straight creases found %d, bent + softened' % (rnd + 1, len(segs)))
np.save('relief_nat_4m.npy', Hw.astype(np.float32))
