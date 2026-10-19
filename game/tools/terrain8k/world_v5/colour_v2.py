"""Ground colour v2: region-aware painting of the Terrain3D colour map (the toon shader multiplies its own shading by it).
Based on research/2026-10-14-regional-flora-and-ground-palette.md. Every rule is soft (no hard edges) and noise-broken.
Out: col_override_4m.npy (RGB) + col_weight_4m.npy (0..255, how much replaces the old painted colour)."""
import json, numpy as np
from scipy import ndimage as ndi
from PIL import Image
from warpfield import waves
Image.MAX_IMAGE_PIXELS = None
n = 2048; C = 4.0; O = -4096.0
U = '/mnt/user-data/uploads/GameEngine/'
old = np.load(U + '_terrain_work/v7/col_old_4m.npy').astype(np.float32)
H = np.load('final_4m.npy').astype(np.float64); Ho = np.load(U + '_terrain_work/v2/base_4m.npy').astype(np.float64)
ch = np.load('chan4m.npy'); lake = np.load('lake4m.npy'); A = np.load('accchan4m.npy') * 16
wm = np.array(Image.open(U + 'immersive-anima-v4.3/data/world8k/maps/water_mask_8k_8192.png')).reshape(n, 4, n, 4)
swamp = (wm == 5).mean(axis=(1, 3)) > 0.5
bio = np.array(Image.open(U + 'immersive-anima-v4.3/data/world8k/maps/biome_8k_2048.png'))
src = json.load(open('sources4m.json'))['sources']
xs = O + (np.arange(n) + 0.5) * C; X = xs[None, :]; Z = xs[:, None]
def sstep(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
def fbm(seed, wl, o=4):
    r = np.random.default_rng(seed); acc = 0; a = 1; tot = 0
    for k in range(o):
        acc = acc + a * ndi.gaussian_filter(r.standard_normal((n, n)), max(1.0, wl / 2 ** k / C / 2.5)); tot += a; a *= 0.55
    acc = acc / tot; return acc / acc.std()
def hexc(s): s = s.lstrip('#'); return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], np.float32)
gy, gx = np.gradient(H, C); slope = np.degrees(np.arctan(np.hypot(gx, gy))); asl = H + 60
north = sstep(gy / (np.hypot(gx, gy) + 1e-6) * 0.5 + 0.5)        # 1 = slope faces north (z grows south, so a slope rising to the south faces north)
cav = ndi.gaussian_filter(H, 6) - H                              # >0 in hollows, <0 on crests
N1, N2, N3 = fbm(501, 300), fbm(502, 80, 3), fbm(503, 25, 2)
# --- base: old painted colour where the land kept its shape, carried in from neighbours where it changed
d_ = H - Ho; change = np.abs(d_ - ndi.gaussian_filter(d_, 40))
oldwater = ndi.binary_dilation(((wm >= 1) & (wm <= 4)).any(axis=(1, 3)), iterations=90) & ~swamp
known = ((change < 2.0) & ~oldwater).astype(np.float32)
T = old.copy(); have = known.copy()
for sg in (30, 80, 200):
    num = np.stack([ndi.gaussian_filter(old[..., k] * known, sg) for k in range(3)], -1); den = ndi.gaussian_filter(known, sg)
    ok = (den > 0.05) & (have < 0.5); T[ok] = num[ok] / den[ok][:, None]; have = np.where(ok, 1.0, have)
W = np.clip(change / 6.0, 0, 1); W = np.maximum(W, ndi.gaussian_filter(oldwater.astype(np.float32), 8))
def paint(mask, col, strength=1.0):
    global T, W
    m = np.clip(mask, 0, 1)[..., None] * strength
    T = T * (1 - m) + col * m; W = np.maximum(W, m[..., 0])
def ramp(c1, c2, t): t = np.clip(t, 0, 1)[..., None]; return hexc(c1) * (1 - t) + hexc(c2) * t
# --- region masks (soft)
massif = sstep(1 - np.hypot(X + 3150, (Z + 1350) / 1.15) / 1500.0)
rangeM = sstep((np.load('range_M_4m.npy') - 0.2) / 0.6)
fire = sstep(1 - np.hypot(X - 2650, Z + 3150) / 1500.0) * sstep(1 - (np.hypot(X - 2650, Z + 3150) + 300 * N1) / 1600.0)
tepui = ndi.gaussian_filter((bio == 17).astype(np.float32), 3)
swampR = ndi.gaussian_filter(ndi.binary_dilation(swamp, iterations=60).astype(np.float32), 25)
tower = sstep((X - 2200) / 400.0) * sstep((Z - 2200) / 400.0)
nwl = sstep((-2900 - X) / 500.0) * sstep((-2400 - Z) / 500.0)
snowline = 650 + 225 * (Z + 4096) / 4096 - 330 * (massif ** 1.0) + 40 * waves(X, Z, 1900, 300, 900, 6)
# 1. mountain rock: west massif dark grey with pale lichen; east range banded grey limestone; scree paler and coarser
rock_w = ramp('#5b5d63', '#8d9088', sstep(N3 * 0.5 + 0.5)) * (0.9 + 0.1 * N2[..., None])
band = 0.5 + 0.5 * np.sin(asl / 9.0 + 2.0 * N2)
rock_e = ramp('#7c7a76', '#a7a39b', band * 0.7 + 0.3 * sstep(N3 * 0.5 + 0.5))
rocky = sstep((slope - 32) / 12)
paint(rocky * massif, rock_w); paint(rocky * rangeM * (1 - massif), rock_e)
scree = sstep((slope - 24) / 8) * (1 - sstep((slope - 40) / 6)) * sstep((cav + 0.5) / 2.0) * np.maximum(massif, rangeM)
paint(scree * 0.85, ramp('#9a958c', '#b9b3a8', sstep(N3 + 0.5)))
# alpine heath and krummholz band below the snow line; peat in massif hollows
alp = sstep((asl - (snowline - 230)) / 120) * (1 - rocky) * np.maximum(massif, rangeM)
paint(alp * 0.8, ramp('#6f7a4a', '#8b7b5a', sstep(N2 * 0.5 + 0.5 + 0.3 * north)))
paint(sstep(cav / 2.5) * massif * (1 - rocky) * 0.7, hexc('#4a3c2c'))
# 2. snow: lower on north faces, holds in hollows, off steep faces; dirty edges
snow_t = (asl - snowline + 35 * north + 25 * sstep(cav / 2.0) - 20 * N2) / 50.0
snow = sstep(snow_t) * (1 - sstep((slope - 42) / 8))
paint(sstep((snow_t + 1.2) / 1.2) * (1 - snow) * (1 - sstep((slope - 42) / 8)) * 0.5, hexc('#c9c6c2'))
paint(snow, ramp('#e9edf5', '#f8f9fc', sstep(N3 * 0.5 + 0.5)))
# 3. fire region: ash ground, then pale sinter aprons and mat colour bands around every hot spring / geyser
ashc = ramp('#5e5852', '#7d6f63', sstep(N2 * 0.5 + 0.5))
paint(fire * 0.7 * (1 - snow) * (1 - rocky * 0.5), ashc)
for s in src:
    if s['type'] not in ('geyser', 'hot_spring'): continue
    dd = np.hypot(X - s['x'], Z - s['z']) * (1 + 0.25 * np.tanh(N3))
    paint(sstep((70 - dd) / 30.0) * 0.95, hexc('#e8e0cc'))                              # sinter apron (opal silica, near white)
    for r0, col in ((40, '#f0c94a'), (28, '#e88a2c'), (16, '#b5552b'), (8, '#3f8fb0')):  # yellow, orange, red-brown, blue vent
        paint(sstep((r0 - dd) / 6.0) * 0.9, hexc(col))
# run-off channels in the fire region: orange then olive mats along the creek
fch = ndi.gaussian_filter((ch & (fire > 0.3)).astype(np.float32), 2)
paint(np.clip(fch * 2.0, 0, 1) * 0.8, ramp('#d27a2a', '#7c7a36', sstep(N3 * 0.5 + 0.5)))
# 4. tepui tops: black living rock with plant islands in hollows, teal-dark where water runs
blk = tepui * (1 - sstep(cav / 1.5 + N3 * 0.4))
paint(blk * 0.9, ramp('#1f2120', '#3a3833', sstep(N2 * 0.5 + 0.5)))
paint(tepui * sstep(cav / 1.5 + N3 * 0.4) * 0.7, ramp('#5d7a3a', '#8a8a4a', sstep(N2 + 0.5)))
paint(tepui * np.clip(ndi.gaussian_filter(ch.astype(np.float32), 2) * 2, 0, 1) * 0.8, hexc('#1e4a48'))
# 5. swamp: dark olive mud, sawgrass gold-green margins, cypress-dome dark centres
sw_d = ndi.distance_transform_edt(~swamp) * C
paint(swampR * sstep((120 - sw_d) / 120) * 0.8, ramp('#3e4a2c', '#57552f', sstep(N2 * 0.5 + 0.5)))
paint(swampR * sstep((sw_d - 40) / 60) * (1 - sstep((sw_d - 400) / 200)) * sstep(N1 * 0.6 + 0.2) * 0.6, hexc('#9a9a4e'))
# 6. tower hills: pale limestone glades, red-cedar dark crack lines
paint(tower * sstep((slope - 18) / 10) * 0.75, ramp('#bdb6a3', '#d6cfbb', sstep(N3 * 0.5 + 0.5)))
paint(tower * (1 - sstep((slope - 18) / 10)) * sstep(N2 - 0.3) * 0.5, hexc('#a39a6a'))
# 7. north-west lakes: rusty sphagnum bog rims, leatherleaf olive
ld = ndi.distance_transform_edt(~lake) * C
paint(nwl * sstep((60 - ld) / 40) * 0.75, ramp('#6b5a3a', '#8a6a3c', sstep(N3 * 0.5 + 0.5)))
# 8. water edges everywhere: gravel/sand bars on bigger rivers (inside of bends = hollows), mud on lake rims, wet moss on creeks
chd = ndi.distance_transform_edt(~ch) * C
big = ndi.binary_dilation(ch & (A > 1.0e6), iterations=1)
bd = ndi.distance_transform_edt(~big) * C
bars = sstep((12 - bd) / 6) * sstep((cav - 0.6) / 0.8) * sstep(N2 + 0.3) * (1 - swampR)   # only in hollows on the inside of bends, broken up
paint(bars * 0.7, ramp('#c9b892', '#a89c80', sstep(N3 * 0.5 + 0.5)))
paint(sstep((10 - ld) / 8) * (1 - nwl) * (1 - swampR) * (1 - snow) * 0.6, hexc('#6e6449'))
paint(sstep((5 - chd) / 4) * (1 - snow) * (1 - fire) * 0.35, hexc('#4f7a46'))
# 9. waterfall spray moss: bright green within ~150 m downstream of big falls (Wells Gray spray-zone effect)
for f in json.load(open('falls_v2_4m.json')):
    if f[0] < 40: continue
    dd = np.hypot(X - f[1], Z - f[2])
    paint(sstep((150 - dd) / 90) * (1 - snow) * 0.6, hexc('#5fb06a'))
W = ndi.gaussian_filter(W, 0.8)
o = '/mnt/user-data/outputs/world_v5/'
np.save(o + 'col_override_4m.npy', np.clip(T, 0, 255).astype(np.uint8)); np.save(o + 'col_weight_4m.npy', (np.clip(W, 0, 1) * 255).astype(np.uint8))
prev = old * (1 - W[..., None]) + T * W[..., None]
# shaded preview like the game (light from north-west)
sl = np.arctan(np.hypot(gx, gy) * 1.2); asp = np.arctan2(-gx, gy)
hs = np.clip(np.sin(np.radians(42)) * np.cos(sl) + np.cos(np.radians(42)) * np.sin(sl) * np.cos(np.radians(315) - asp), 0, 1)
col = prev * (0.55 + 0.6 * hs[..., None])
Wc = np.array([52, 120, 205.]); col[lake | swamp] = col[lake | swamp] * 0.2 + Wc * 0.8
col[ch & (A > 57600)] = Wc
img = Image.fromarray(np.clip(col, 0, 255).astype(np.uint8)); img.resize((1400, 1400), Image.LANCZOS).save('colour_v2_preview.png')
img.save('colour_v2_full.png')
print('repainted (w>0.5) %.1f km2; snow %.1f km2' % ((W > 0.5).sum() * 16 / 1e6, (snow > 0.5).sum() * 16 / 1e6))
