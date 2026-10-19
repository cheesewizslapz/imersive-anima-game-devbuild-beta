"""Put the simulated east range into the 4 m map: old range removed (harmonic fill), simulated relief added on top,
scaled so the named summits reach their design heights, demon arena floor kept with a cirque bowl open to the south-west.
Writes relief_range_4m.npy (world y) and range_M_4m.npy."""
import json, numpy as np
from scipy import ndimage as ndi
C = 4.0; n = 2048; O = -4096.0
U = '/mnt/user-data/uploads/GameEngine/'
H = np.load(U + '_terrain_work/v2/relief_4m.npy').astype(np.float64)
xs = O + (np.arange(n) + 0.5) * C; X = xs[None, :]; Z = xs[:, None]
def sstep(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
box = json.load(open('lem_box.json')); L = np.load('lem_8m.npy')
F = json.load(open(U + '_checkpoints_v41/terrain_before_relief/world8k/features_8k.json'))
summ = {r['name']: (r['x'], r['z'], r['crest_y']) for r in F['range']}
# lem relief sampled onto the 4 m map grid (0 outside the crop)
fi = (X - box['X0']) / 8.0 - 0.5; fj = (Z - box['Z0']) / 8.0 - 0.5
inb = (fi >= 0) & (fi <= L.shape[1] - 1) & (fj >= 0) & (fj <= L.shape[0] - 1)
R = ndi.map_coordinates(L, [np.broadcast_to(fj, (n, n)), np.broadcast_to(fi, (n, n))], order=1, mode='constant', cval=0.0)
R = np.where(inb, R, 0.0)
# footprint: where the simulation raised land, softened; fades out before the crop's west/south edges
M = sstep(ndi.gaussian_filter((R > 0.04 * L.max()).astype(float), 60) * 1.5)
M *= sstep((X - box['X0'] - 150) / 300) * sstep((box['Z1'] - Z - 150) / 300)
# floor: old range removed
hole = M > 0.02
def laplace_fill(H, hole):
    out = H.copy()
    for f in (16, 8, 4, 2, 1):
        m = n // f
        Hc = H.reshape(m, f, m, f).mean(axis=(1, 3)); hc = hole.reshape(m, f, m, f).mean(axis=(1, 3)) > 0.5
        g = np.where(hc, out.reshape(m, f, m, f).mean(axis=(1, 3)), Hc)
        for _ in range(400 if f > 2 else 150):
            p = np.pad(g, 1, mode='edge')
            g = np.where(hc, 0.25 * (p[:-2, 1:-1] + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]), Hc)
        out = np.where(hole, np.kron(g, np.ones((f, f))), H)
    return out
floor = laplace_fill(H, hole)
def at(a, x, z): return float(a[int((z - O) / C), int((x - O) / C)])
def peak(a, x, z, r=120):
    j, i = int((z - O) / C), int((x - O) / C); k = int(r / C); return float(a[max(0, j - k):j + k, max(0, i - k):i + k].max())
scales = [(summ[s][2] - at(floor, summ[s][0], summ[s][1])) / max(peak(R, summ[s][0], summ[s][1]), 1e-6) for s in ('high_peak', 'summit_2', 'summit_4', 'south_summit')]
s = float(np.median(scales))
new = floor + R * s
print('scale %.1f m per unit (per-summit %s); floor mean %.0f m asl' % (s, [round(v, 1) for v in scales], floor[hole].mean() + 60))
# range-front rock step (like a fault scarp): where the big valleys leave the mountains they drop over it -> waterfalls
spine = ['north_summit', 'summit_4', 'high_peak', 'summit_2', 'pass', 'south_summit']
pts = np.array([[4500, -4500]] + [[summ[k][0], summ[k][1]] for k in spine] + [[2450, -1050]], float)
dsp = np.full((n, n), 1e9)
for a_, b_ in zip(pts[:-1], pts[1:]):
    ab = b_ - a_; L2 = float(ab @ ab)
    t = np.clip(((X - a_[0]) * ab[0] + (Z - a_[1]) * ab[1]) / L2, 0, 1)
    dsp = np.minimum(dsp, np.hypot(X - (a_[0] + t * ab[0]), Z - (a_[1] + t * ab[1])))
rs = np.random.default_rng(21)
g = rs.standard_normal((40, 40)); wob = ndi.zoom(g, n / 40, order=3)[:n, :n]
g2 = rs.standard_normal((24, 24)); ampn = ndi.zoom(g2, n / 24, order=3)[:n, :n]
DSC = 1150.0 + 120.0 * wob                                       # wavy line ~1.15 km out from the spine
amp = np.clip(60.0 + 70.0 * ampn, 0, 150)                         # 0 in places = natural gaps in the step
west = sstep((3750.0 - X) / 350.0)
step = amp * sstep((DSC - dsp) / 35.0) * west
new = new + step * sstep((R - 0.02 * L.max()) / (0.05 * L.max()))
# demon arena: floor kept, cirque bowl, valley opening to the south-west
AX, AZ = 2700.0, -3092.0
da = np.hypot(X - AX, Z - AZ); cosw = ((X - AX) * -0.7071 + (Z - AZ) * 0.7071) / np.maximum(da, 1)
ay = float(np.median(H[da < 120]))
bowl = ay + (new - ay) * sstep((da - 170.0) / 330.0)
new = np.where(da < 500, bowl, new)
# no carved outlet: the water pass finds the cirque's natural outlet itself
inner = 1 - sstep((da - 150.0) / 60.0)
new = new * (1 - inner) + ay * inner
out = H * (1 - M) + new * M
for nm in ('high_peak', 'summit_2', 'summit_4', 'south_summit', 'north_summit', 'west_horn'):
    print(nm, 'design y', summ[nm][2], 'now peak y %.0f' % peak(out, summ[nm][0], summ[nm][1], 200))
print('arena floor y %.1f (was %.1f); max %.0f m asl' % (float(np.median(out[da < 120])), ay, out.max() + 60))
gy, gx = np.gradient(out, C); sl = np.degrees(np.arctan(np.hypot(gx, gy)))
print('range slopes: median %.0f deg, p95 %.0f deg, >60 deg %.3f km2' % (np.median(sl[M > 0.5]), np.percentile(sl[M > 0.5], 95), ((sl > 60) & (M > 0.5)).sum() * 16 / 1e6))
np.save('relief_range_4m.npy', out.astype(np.float32)); np.save('range_M_4m.npy', M.astype(np.float32))
