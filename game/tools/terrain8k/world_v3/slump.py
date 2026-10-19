"""Lowland cliffs slump into natural slopes (thermal erosion to ~33 deg), so old straight cliff lines become soft wavy banks.
Only where the ground is low (below ~210 m asl); mountain and tepui cliffs stay. Protected spots untouched."""
import json, numpy as np
from scipy import ndimage as ndi
from warpfield import waves
C = 4.0; n = 2048; O = -4096.0
H = np.load('relief_nat_4m.npy').astype(np.float64)
xs = O + (np.arange(n) + 0.5) * C; X = xs[None, :]; Z = xs[:, None]
def sstep(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
low = sstep((210.0 - (H + 60.0)) / 60.0)
D = '/mnt/user-data/uploads/GameEngine/immersive-anima-v4.3/data/'
kp = sstep((np.hypot(X, Z) - 400) / 300) * sstep((np.hypot(X + 1859, Z + 1220) - 470) / 200)
for v in json.load(open(D + 'world8k/villages.json'))['villages']:
    if v.get('centre'): kp = np.minimum(kp, sstep((np.hypot(X - v['centre'][0], Z - v['centre'][1]) - 60) / 120))
talus = np.tan(np.radians(31 + 6 * np.tanh(waves(X, Z, 1313, 150, 500, 6) * 0.7)))   # 25-37 deg, varies place to place
rate = 0.25 * low * kp
H0 = H.copy()
for it in range(200):
    move = np.zeros_like(H)
    for dy, dx, dd in ((0, 1, C), (1, 0, C), (1, 1, C * 1.414), (1, -1, C * 1.414)):   # each pair of neighbours once
        a = H[max(0, -dy):n - max(0, dy), max(0, -dx):n - max(0, dx)]
        b = H[max(0, dy):n - max(0, -dy) if dy < 0 else n, max(0, dx):n - max(0, -dx) if dx < 0 else n] if False else None
        ys = slice(0, n - dy) if dy >= 0 else slice(-dy, n); xs_ = slice(0, n - dx) if dx >= 0 else slice(-dx, n)
        yt = slice(dy, n) if dy >= 0 else slice(0, n + dy); xt = slice(dx, n) if dx >= 0 else slice(0, n + dx)
        hi = H[ys, xs_]; hj = H[yt, xt]
        r = np.minimum(rate[ys, xs_], rate[yt, xt]); tl = 0.5 * (talus[ys, xs_] + talus[yt, xt])
        diff = hi - hj; ex = np.abs(diff) - tl * dd
        f = np.where(ex > 0, ex, 0.0) * np.sign(diff) * r * 0.5      # moves from the high side to the low side
        move[ys, xs_] -= f; move[yt, xt] += f
    H = H + move
gy, gx = np.gradient(H, C); s1 = np.degrees(np.arctan(np.hypot(gx, gy))); gy, gx = np.gradient(H0, C); s0 = np.degrees(np.arctan(np.hypot(gx, gy)))
m = low > 0.5
print('lowland ground steeper than 45 deg: %.3f km2 -> %.3f km2; mean change %.2f m, max %.1f m' % (((s0 > 45) & m).sum() * 16 / 1e6, ((s1 > 45) & m).sum() * 16 / 1e6, np.abs(H - H0).mean(), np.abs(H - H0).max()))
np.save('relief_nat_4m.npy', H.astype(np.float32))
