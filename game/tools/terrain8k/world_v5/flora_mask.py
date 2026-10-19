"""Flora mask for the NEW terrain (keeps the existing species/biome setup; only fixes WHERE plants may grow).
wild_mask_1024.bin: 8 m cells, RGBA = tree / undergrowth / rock density, biome id.
Rules: nothing in water (lakes, swamp water, rivers, creeks, spring pools); no trees above 35 deg, no undergrowth
above 45 deg, rocks allowed to 60 deg; snow ground = snow biome (no plants), bare high rock = summit_rock biome;
the old river corridor gets land biomes + densities carried in from its surroundings; thin forest edge near water."""
import numpy as np
from scipy import ndimage as ndi
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
U = '/mnt/user-data/uploads/GameEngine/immersive-anima-v4.3/data/world8k/maps/'
old = np.frombuffer(open(U + 'wild_mask_1024.bin', 'rb').read(), np.uint8).reshape(1024, 1024, 4).astype(np.float32)
H4 = np.load('final_4m.npy').astype(np.float64); H = H4.reshape(1024, 2, 1024, 2).mean(axis=(1, 3))
ch = np.load('chan4m.npy').reshape(1024, 2, 1024, 2).any(axis=(1, 3)); lake = np.load('lake4m.npy').reshape(1024, 2, 1024, 2).mean(axis=(1, 3)) > 0.25
wm = np.array(Image.open(U + 'water_mask_8k_8192.png')).reshape(1024, 8, 1024, 8)
swamp = (wm == 5).mean(axis=(1, 3)) > 0.5
oldriver = ((wm == 1) | (wm == 2) | (wm == 3) | (wm == 4)).any(axis=(1, 3))
bio = old[..., 3].astype(np.int32)
C = 8.0; O = -4096.0; xs = O + (np.arange(1024) + 0.5) * C; X = xs[None, :]; Z = xs[:, None]
gy, gx = np.gradient(H, C); slope = np.degrees(np.arctan(np.hypot(gx, gy)))
asl = H + 60
def sstep(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
# 1. old river corridor: carry land biome + densities in from around it (nearest land cell)
waterbio = np.isin(bio, [0, 1, 2, 3, 4, 13])          # old river, oxbow, stream pool, sandbar, reed mud, spray moss
fixme = (oldriver | waterbio) & ~swamp
fixme = ndi.binary_dilation(fixme, iterations=14) & ~swamp
src = ~fixme & ~np.isin(bio, [0, 1, 2, 3, 4, 13, 16, 18])
_, (iy, ix) = ndi.distance_transform_edt(~src, return_indices=True)
newbio = bio.copy(); dens = old[..., :3].copy()
newbio[fixme] = bio[iy, ix][fixme]
for k in range(3):
    src2 = src & ~ndi.binary_dilation(fixme, iterations=4)        # skip the thin riverbank strip, so no ghost of the old river
    sm = ndi.gaussian_filter(np.where(src2, old[..., k], 0.0), 22) / np.maximum(ndi.gaussian_filter(src2.astype(float), 22), 1e-3)
    nz = ndi.gaussian_filter(np.random.default_rng(k).standard_normal((1024, 1024)), 3); nz /= nz.std()
    wfix = ndi.gaussian_filter(fixme.astype(float), 4)
    dens[..., k] = dens[..., k] * (1 - wfix) + np.clip(sm * (1 + 0.35 * nz), 0, 255) * wfix
# 1b. one consistent density pattern for the whole map (the old scatter map had a 4 km square drawn with its own
#     look, which showed as straight edges): groves and clearings from layered noise, shaped by water and slope aspect
from warpfield import waves
def fbm(seed, wl, oct_=4):
    r = np.random.default_rng(seed); acc = 0; amp = 1; tot = 0
    for o in range(oct_):
        g = r.standard_normal((1024, 1024)); acc = acc + amp * ndi.gaussian_filter(g, max(1.0, wl / (2 ** o) / C / 2.5)); tot += amp; amp *= 0.55
    acc = acc / tot; return acc / acc.std()
grove = fbm(31, 260)                                           # big groves and meadows
patch = fbm(32, 60, 3)                                         # clumps inside them
wetd = ndi.distance_transform_edt(~(ch | lake | swamp)) * C
moist = np.exp(-wetd / 120.0)                                  # near water = lusher
north = np.clip(-gy / (np.hypot(gx, gy) + 1e-6), -1, 1) * sstep(slope / 12.0)   # facing north (z = -north) -> -gy means slope rising south... shady side
treep = sstep((grove * 0.8 + patch * 0.45 + 0.35 * moist + 0.15 * north + 1.15) / 2.0)
underp = sstep((fbm(33, 140) * 0.6 + patch * 0.3 + 0.6 * moist + 1.0) / 1.7)
rockp = sstep((slope - 14) / 22.0) * (0.5 + 0.5 * sstep(fbm(34, 90, 3) + 0.6)) + 0.35 * sstep(fbm(35, 40, 2) * 0.5 + 0.2)
regional = {17: (0.25, 0.7, 1.0), 14: (1.0, 0.9, 0.6), 12: (0.15, 1.0, 0.5), 5: (1.0, 1.0, 0.4), 6: (1.0, 0.9, 0.6), 7: (0.9, 0.8, 0.8), 8: (0.2, 0.5, 1.4), 9: (0.35, 0.6, 1.5), 15: (0.05, 0.3, 1.6)}
tw = np.ones((1024, 1024)); uw = np.ones((1024, 1024)); rw = np.ones((1024, 1024))
for bid, (t_, u_, r_) in regional.items():
    m = newbio == bid; tw[m] = t_; uw[m] = u_; rw[m] = r_
tw = ndi.gaussian_filter(tw, 3); uw = ndi.gaussian_filter(uw, 3); rw = ndi.gaussian_filter(rw, 3)
oldscale = np.array([old[..., k][old[..., k] > 0].mean() for k in range(3)])
# regional tuning (Tyler, Oct 14): anima is strongest near the world tree and pools in the swamp -> lusher there; plains stay open
dtree = np.hypot(X + 1859, Z + 1220)
anima = 0.55 + 0.75 * np.exp(-dtree / 1800.0)                      # 1.3x at the tree, fading to ~0.6x of the boost far away
dsw = ndi.distance_transform_edt(~swamp) * C
swl = 1.0 + 0.55 * np.exp(-dsw / 700.0)                            # up to 1.55x around the swamp
plains = sstep(1 - np.hypot(X - 200, Z - 400) / 2200.0)            # open Central Plains around the garage
regional_mult_t = anima * swl * (1 - 0.35 * plains)
regional_mult_u = (0.8 + 0.4 * np.exp(-dtree / 2200.0)) * swl * (1 - 0.15 * plains)
tw *= regional_mult_t; uw *= regional_mult_u     # keep the overall amount the game was tuned for
dens[..., 0] = np.clip(treep * tw * oldscale[0] * 1.35, 0, 255)
dens[..., 1] = np.clip(underp * uw * oldscale[1] * 1.3, 0, 255)
dens[..., 2] = np.clip(rockp * rw * oldscale[2] * 1.6, 0, 255)
print('density pattern rebuilt for the whole map (tuned means %s)' % np.round(oldscale, 1))
# 2. mountains: snow and bare summit rock by the same snow line the ground colour uses
massif = np.clip(1 - np.hypot(X + 3150, (Z + 1350) / 1.15) / 1400.0, 0, 1); massif = massif ** 2 * (3 - 2 * massif)
snowline = 650 + 225 * (Z + 4096) / 4096 - 330 * massif
snow = (asl > snowline) & (slope < 45)
rockhigh = (asl > snowline - 90) & ~snow
newbio[snow] = 16; newbio[rockhigh & (slope > 28)] = 15
# treeline thinning approaching the snow line (krummholz band)
tl = sstep((snowline - 120 - asl) / 120.0)
dens[..., 0] *= tl; dens[..., 1] *= 0.4 + 0.6 * tl
# 3. slope limits
dens[..., 0] *= 1 - sstep((slope - 30) / 5.0)        # trees: none above 35 deg
dens[..., 1] *= 1 - sstep((slope - 40) / 5.0)        # undergrowth: none above 45 deg
dens[..., 2] *= 1 - sstep((slope - 55) / 5.0)        # rocks: none above 60 deg
# 4. water: nothing in it; trees kept back ~6 m, thinner forest edge for 30 m
wet = ch | lake | swamp
dist = ndi.distance_transform_edt(~wet) * C
dens[wet] = 0
dens[..., 0] *= sstep((dist - 6) / 24.0) * 0.5 + 0.5 * sstep((dist - 6) / 4.0)
dens[..., 0][dist < 6] = 0
dens[..., 1][dist < 3] = 0
out = np.zeros((1024, 1024, 4), np.uint8); out[..., :3] = np.clip(dens, 0, 255).astype(np.uint8); out[..., 3] = newbio.astype(np.uint8)
out[np.isin(newbio, [0, 1, 2, 16, 18]), :3] = 0
open('/mnt/user-data/outputs/world_v5/wild_mask_1024.bin', 'wb').write(out.tobytes())
ob = old[..., :3]
print('trees on >35 deg: before %d cells, after %d' % (int(((ob[..., 0] > 0) & (slope > 35)).sum()), int(((out[..., 0] > 0) & (slope > 35)).sum())))
print('plants in water: before %d cells, after %d' % (int(((ob.sum(-1) > 0) & wet).sum()), int(((out[..., :3].sum(-1) > 0) & wet).sum())))
print('old river corridor re-greened: %d cells; snow %d cells; summit rock %d cells' % (int(fixme.sum()), int(snow.sum()), int((newbio == 15).sum())))
