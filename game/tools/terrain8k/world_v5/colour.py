"""Ground colour for the new land: keeps the old biome tints where the ground didn't move, and paints new land by
simple rules: rock on steep ground, snow above a snow line that drops toward the north (Tyler) and over the west massif,
alpine tones up high, damp greens along creeks, biome tint carried in from the surroundings everywhere else."""
import numpy as np
from scipy import ndimage as ndi
from warpfield import waves
U = '/mnt/user-data/uploads/GameEngine/_terrain_work/'
old = np.load(U + 'v7/col_old_4m.npy').astype(np.float32)
Hn = np.load('final_4m.npy'); Ho = np.load(U + 'v2/base_4m.npy').astype(np.float64)
ch = np.load('chan4m.npy'); lake = np.load('lake4m.npy')
n = 2048; C = 4.0; O = -4096.0
xs = O + (np.arange(n) + 0.5) * C; X = xs[None, :]; Z = xs[:, None]
def sstep(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
gy, gx = np.gradient(Hn, C); slope = np.degrees(np.arctan(np.hypot(gx, gy))); asl = Hn + 60
d_ = Hn - Ho
change = np.abs(d_ - ndi.gaussian_filter(d_, 40))                      # shape change only (not the gentle whole-map tilt)
from PIL import Image as _I; _I.MAX_IMAGE_PIXELS = None
_wm = np.array(_I.open('/mnt/user-data/uploads/GameEngine/immersive-anima-v4.3/data/world8k/maps/water_mask_8k_8192.png')).reshape(n, 4, n, 4)
oldwater = ndi.binary_dilation(((_wm == 1) | (_wm == 2) | (_wm == 3) | (_wm == 4)).any(axis=(1, 3)), iterations=90) & ~(_wm == 5).any(axis=(1, 3))
oldwater &= ndi.gaussian_filter(old[..., 2] - old[..., 1] * 0.5, 2) > -1e9               # the whole old river corridor (~360 m)
known = ((change < 2.0) & ~oldwater).astype(np.float32)
tint = old.copy(); have = known.copy()
for sg in (30, 80, 200):                                            # fill from the surroundings, coarser where the gap is wide
    num = np.stack([ndi.gaussian_filter(old[..., k] * known, sg) for k in range(3)], -1); den = ndi.gaussian_filter(known, sg)
    ok = (den > 0.05) & (have < 0.5)
    tint[ok] = num[ok] / den[ok][:, None]; have = np.where(ok, 1.0, have)
tint = np.where(known[..., None] > 0, old, tint)
print('colour gaps left unfilled:', int((have < 0.5).sum()))
massif = sstep(1 - np.hypot(X + 3150, (Z + 1350) / 1.15) / 1400.0)
snowline = 650 + 225 * (Z + 4096) / 4096 - 330 * massif + 40 * waves(X, Z, 1900, 300, 900, 6)
rockc = np.array([122, 112, 104.]); rockd = np.array([92, 88, 90.]); snow = np.array([238, 241, 247.]); alp = np.array([128, 140, 92.]); damp = np.array([78, 118, 70.])
T = tint.copy()
alpw = sstep((asl - 430) / 200)[..., None]; T = T * (1 - alpw) + alp * alpw
dampw = (ndi.gaussian_filter((ch | lake).astype(np.float32), 3) * 1.5).clip(0, 0.7)[..., None] * (1 - alpw)
T = T * (1 - dampw) + damp * dampw
rk = sstep((slope - 34) / 10)[..., None]; rcol = rockc * (1 - sstep((slope - 50) / 15))[..., None] + rockd * sstep((slope - 50) / 15)[..., None]
T = T * (1 - rk) + rcol * rk
sn = (sstep((asl - snowline) / 60) * (1 - sstep((slope - 40) / 12)))[..., None]
T = T * (1 - sn) + snow * sn
w = np.maximum.reduce([np.clip(change / 6.0, 0, 1), ndi.gaussian_filter(oldwater.astype(np.float32), 8), sn[..., 0] * 0.95, rk[..., 0] * 0.6, alpw[..., 0] * 0.5, dampw[..., 0]])
print('snow %.1f km2, rock %.1f km2, repainted (w>0.5) %.1f km2' % ((sn[..., 0] > 0.5).sum() * 16 / 1e6, (rk[..., 0] > 0.5).sum() * 16 / 1e6, (w > 0.5).sum() * 16 / 1e6))
np.save('/mnt/user-data/outputs/world_v4/col_override_4m.npy', np.clip(T, 0, 255).astype(np.uint8))
np.save('/mnt/user-data/outputs/world_v4/col_weight_4m.npy', (w * 255).astype(np.uint8))
from PIL import Image
prev = old * (1 - w[..., None]) + T * w[..., None]
Image.fromarray(np.clip(prev, 0, 255).astype(np.uint8)).resize((1400, 1400), Image.LANCZOS).save('colour_preview.png')
