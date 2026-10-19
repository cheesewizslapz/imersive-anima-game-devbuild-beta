"""Straight-line finder: creases (sharp bends in the ground) that run straight for 250 m or more."""
import numpy as np, json, sys
from scipy import ndimage as ndi
from skimage.transform import probabilistic_hough_line
H = np.load(sys.argv[1] if len(sys.argv) > 1 else 'Hc4m.npy').astype(float); C = 4.0; O = -4096.0
lap = np.abs(ndi.laplace(ndi.gaussian_filter(H, 0.7)))
loc = ndi.uniform_filter(lap, 25) + 1e-3
crease = (lap > 4 * loc) & (lap > 0.6)
crease[:6] = crease[-6:] = False; crease[:, :6] = crease[:, -6:] = False     # ignore the map border itself
segs = probabilistic_hough_line(crease, threshold=10, line_length=int(float(sys.argv[2]) / C) if len(sys.argv) > 2 else int(250 / C), line_gap=3, rng=1)
out = []
for (x0, y0), (x1, y1) in segs:
    L = np.hypot(x1 - x0, y1 - y0) * C
    out.append({'x0': O + x0 * C, 'z0': O + y0 * C, 'x1': O + x1 * C, 'z1': O + y1 * C, 'len_m': round(L)})
out.sort(key=lambda s: -s['len_m'])
json.dump(out, open('straight_lines.json', 'w'))
print('straight creases >= %s m:' % (sys.argv[2] if len(sys.argv) > 2 else '250'), len(out), ' total %.1f km' % (sum(s['len_m'] for s in out) / 1000))
for s in out[:15]: print('  %4d m  (%.0f,%.0f) -> (%.0f,%.0f)' % (s['len_m'], s['x0'], s['z0'], s['x1'], s['z1']))
