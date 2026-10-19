"""Final 4 m heights for the PC: remove single-cell spikes/pits, and a detail weight saying where the old 1 m
ground bumps may be laid back on (only where the land kept its shape: not on moved cliffs, the new range,
refilled river, ponds or steep slopes). Out: final_4m.npy (float32 world y), detail_w_4m.npy (uint8 0..255)."""
import numpy as np
from scipy import ndimage as ndi
U = '/mnt/user-data/uploads/GameEngine/_terrain_work/v2/'
H = np.load('Hc4m.npy').astype(np.float64); r = np.load(U + 'relief_4m.npy').astype(np.float64)
fp = np.ones((3, 3), bool); fp[1, 1] = False
for it in range(6):
    mx = ndi.maximum_filter(H, footprint=fp); mn = ndi.minimum_filter(H, footprint=fp); med = ndi.median_filter(H, footprint=fp)
    rel_ = mx - mn
    bad = ((H - mx > 1.5) & (H - mx > 0.6 * rel_)) | ((mn - H > 1.5) & (mn - H > 0.6 * rel_))   # needles, not real peaks or hollows
    if not bad.any(): break
    H = np.where(bad, med, H)
    print('despike round %d: %d cells fixed' % (it + 1, int(bad.sum())))
d = H - r
hp = np.abs(d - ndi.gaussian_filter(d, 3))
gy, gx = np.gradient(H, 4.0); sl = np.degrees(np.arctan(np.hypot(gx, gy)))
def sstep(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
w = (1 - sstep((hp - 0.25) / 0.6)) * (1 - sstep((sl - 30) / 10))
w *= 1 - np.load('range_M_4m.npy')
w = ndi.minimum_filter(w, 3); w = ndi.gaussian_filter(w, 1.0)
print('detail kept (w>0.5) on %.1f%% of the map' % (100 * (w > 0.5).mean()))
o = '/mnt/user-data/outputs/world_v5/'
import os; os.makedirs(o, exist_ok=True)
np.save(o + 'final_4m.npy', H.astype(np.float32)); np.save(o + 'detail_w_4m.npy', (np.clip(w, 0, 1) * 255).astype(np.uint8))
np.save('final_4m.npy', H.astype(np.float32))
