"""Relief pass v2 (world-build, Oct 13 2026). Test copy only: reads raw tiles, writes to <out>, imports nothing.
Fixes the mesa steps of v1: (1) noise is high-passed so it is zero-centred over ~1.6 km, (2) the biome amplitude mask is
blurred over ~1-2 km, (3) big landforms are ADDED as smooth stamps, not multiplied by the biome mask.
Stamps: world-tree hill (Tyler's pin), west snow massif with a cirque bowl around the dragon arena.
Usage: python3 relief_pass_v2.py <raw_dir> <out_dir>"""
import sys, os, json, math, time, numpy as np
from PIL import Image

RAW, OUT = sys.argv[1], sys.argv[2]
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
M = os.path.join(ROOT, 'data', 'world8k', 'maps')
N = 4096; RES = 2.0; O = -4096.0
rng = np.random.default_rng(20261014)
T0 = time.time()
def log(*a): print('[%5.1fs]' % (time.time() - T0), *a, flush=True)
os.makedirs(os.path.join(OUT, 'new'), exist_ok=True)

xs = ((np.arange(N, dtype=np.float32) + 0.5) * RES + O)
XR = xs[None, :]; ZC = xs[:, None]                       # broadcast: X varies along columns, Z along rows (north first)

def box(a, r):
    k = 2 * r + 1
    for ax in (1, 0):
        pad = [(0, 0), (0, 0)]; pad[ax] = (r, r)
        p = np.pad(a, pad, mode='edge')
        c = np.cumsum(p, axis=ax, dtype=np.float64)
        z = np.zeros_like(np.take(c, [0], axis=ax))
        c = np.concatenate([z, c], axis=ax)
        hi = np.take(c, range(k, c.shape[ax]), axis=ax); lo = np.take(c, range(0, c.shape[ax] - k), axis=ax)
        a = ((hi - lo) / k).astype(np.float32)
    return a
def blur(a, r, passes=3):
    for _ in range(passes): a = box(a, r)
    return a
def noise(wavelength, n=N):
    g = max(2, int(n * RES / wavelength) + 2)
    a = rng.standard_normal((g, g)).astype(np.float32)
    im = Image.fromarray(a, 'F').resize((n + int(n / (g - 1)), n + int(n / (g - 1))), Image.BICUBIC)
    off = rng.integers(0, int(n / (g - 1)) + 1, 2)
    return np.asarray(im, np.float32)[off[1]:off[1] + n, off[0]:off[0] + n]
def fbm(w, octaves=4, gain=0.5):
    s = np.zeros((N, N), np.float32); amp = 1.0; tot = 0.0
    for o in range(octaves):
        s += amp * noise(w / (2 ** o)); tot += amp; amp *= gain
    return s / tot
def sstep(t):
    t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)

def name_for(rx, rz):
    f = lambda v: ('-%02d' % -v) if v < 0 else ('_%02d' % v)
    return 'terrain3d' + f(rx) + f(rz)

# --- base heights (world y) on the 2 m grid, from the raw tiles
base = np.zeros((N, N), np.float32)
for rx in range(-4, 4):
    for rz in range(-4, 4):
        h = np.fromfile(os.path.join(RAW, 'h_%s.raw' % name_for(rx, rz)), np.float32).reshape(1024, 1024)
        i0 = int((rx * 1024 - O) / RES); j0 = int((rz * 1024 - O) / RES)
        base[j0:j0 + 512, i0:i0 + 512] = h.reshape(512, 2, 512, 2).mean(axis=(1, 3))
log('base loaded, range %.1f .. %.1f' % (base.min(), base.max()))

# --- natural relief, zero-centred
hills = fbm(700.0, 4); r = fbm(1100.0, 3)
ridges = (1.0 - np.abs(r) * 2.2).clip(0, 1) ** 2
small = fbm(140.0, 3); valleys = -np.clip(fbm(1600.0, 2), 0, None)
relief = 42.0 * hills + 62.0 * ridges + 6.0 * small + 30.0 * valleys
relief -= blur(relief, 400)                              # high-pass: no local lift when amplitude changes
del r, small, valleys
log('noise done; relief std %.1f' % relief.std())

bio = np.array(Image.open(os.path.join(M, 'biome_8k_2048.png')).resize((N, N), Image.NEAREST))
amp_by = {0: 0, 1: 0, 2: 0, 3: 0.05, 4: 0.12, 5: 0.3, 6: 0.85, 7: 1.0, 8: 0.35, 9: 0.45, 10: 0.0, 11: 0.4,
          12: 0.35, 13: 0.6, 14: 1.0, 15: 0.3, 16: 0.4, 17: 0.25, 18: 0.0}
amp = np.zeros((N, N), np.float32)
for k, v in amp_by.items(): amp[bio == k] = v
del bio
amp = blur(amp, 250)                                     # about 1-2 km transitions
wm = np.array(Image.open(os.path.join(M, 'water_mask_8k_8192.png')).resize((N, N), Image.NEAREST)) > 0
wfade = np.clip(1.0 - blur(wm.astype(np.float32), 24) * 6.0, 0, 1)
del wm
dc = np.sqrt(XR * XR + (ZC - 26.0) ** 2)
seam = sstep((dc - 450.0) / 550.0)
de = np.minimum(np.minimum(XR + 4096, 4096 - XR), np.minimum(ZC + 4096, 4096 - ZC))
edge = np.clip((de - 40.0) / 380.0, 0, 1)
del dc, de

# --- STAMP 1: world-tree hill (Tyler's pin, Oct 13 2026). Flat top at an absolute level, soft ramp, shorter toward the garage.
PIN = (-1859.0, -1220.0); RISE = 290.0; R0 = 380.0
dpin = np.sqrt((XR - PIN[0]) ** 2 + (ZC - PIN[1]) ** 2)
T = float(base[dpin < R0].mean()) + RISE
gx, gz = -PIN[0], -PIN[1]; gn = math.hypot(gx, gz); ux, uz = gx / gn, gz / gn
cos_away = -((XR - PIN[0]) * ux + (ZC - PIN[1]) * uz) / np.maximum(dpin, 1.0)
dvx, dvz = -3380.0 - PIN[0], -760.0 - PIN[1]; dvn = math.hypot(dvx, dvz)
cos_dr = ((XR - PIN[0]) * dvx + (ZC - PIN[1]) * dvz) / np.maximum(dpin, 1.0) / dvn
Rdir = (2700.0 + 600.0 * cos_away) * (1.0 - 0.62 * sstep((cos_dr - 0.25) / 0.6))                        # 2100 m toward the garage, 3300 m away from it
ang = np.arctan2(ZC - PIN[1], XR - PIN[0])
spk = np.cos(7.0 * ang + 3.0 * fbm(900.0, 2)); del ang
Rdir = Rdir * (1.0 + 0.16 * spk); del spk                 # radial spurs and draws on the flanks
wT = 1.0 - sstep((dpin - R0) / (Rdir - R0))
tree_rise = np.maximum(T - base, 0.0) * wT
micro = 2.0 * fbm(70.0, 2) * wT ** 4 + 28.0 * (ridges - float(ridges.mean())) * 4.0 * wT * (1.0 - wT)                    # a little life on the top
log('tree hill: top level y %.1f (asl %.1f), ground at pin y %.1f' % (T, T + 60, float(base[int((PIN[1]-O)/RES), int((PIN[0]-O)/RES)])))

# --- STAMP 2: west snow massif with a cirque bowl around the dragon arena (open to the south)
AX, AZ = -3380.0, -760.0
cx, cz = -3150.0, -1350.0
dmt = np.sqrt((XR - cx) ** 2 + ((ZC - cz) / 1.15) ** 2)
dome = sstep(1.0 - dmt / 1300.0)
pk = fbm(380.0, 4); peaks = (1.0 - np.abs(pk) * 2.0).clip(0, 1) ** 1.6; del pk
massif = dome * (200.0 + 160.0 * peaks + 40.0 * hills)
da = np.sqrt((XR - AX) ** 2 + (ZC - AZ) ** 2)
cos_s = (ZC - AZ) / np.maximum(da, 1.0)
openn = np.clip(0.5 - 0.5 * cos_s, 0, 1)                # 1 on the north side, 0 on the south side
wall = sstep((da - 180.0) / 470.0)
massif *= wall * (0.35 + 0.65 * openn)
del dome, peaks, da, cos_s, openn, wall, hills, ridges
log('massif done; max rise %.0f m' % massif.max())

# --- protected spots (same list as v1)
prot = []
caves = json.load(open(os.path.join(ROOT, 'data', 'caves', 'mouths.json')))
for c in (caves.get('mouths', caves) if isinstance(caves, dict) else caves):
    p = c.get('pos') or c.get('position') or [c.get('x'), c.get('y'), c.get('z')]
    if p and p[0] is not None: prot.append(('cave', float(p[0]), float(p[2] if len(p) > 2 else p[1]), 60.0, 170.0))
feat = json.load(open(os.path.join(ROOT, 'data', 'world8k', 'features_8k.json')))
for v in feat.get('range', []): prot.append(('summit', float(v['x']), float(v['z']), 120.0, 300.0))
for v in feat.get('range_cirques', []): prot.append(('cirque', float(v['x']), float(v['z']), 150.0, 300.0))
for v in json.load(open(os.path.join(ROOT, 'data', 'world8k', 'villages.json')))['villages']:
    if v.get('centre'): prot.append(('village', float(v['centre'][0]), float(v['centre'][1]), float(v.get('radius_m', 15)) + 18.0, 130.0))
wat = json.load(open(os.path.join(ROOT, 'data', 'water.json')))
# old waterfall + north stream are no longer protected: Tyler (Oct 13) wiped the old water; the drainage pass replaces it
for q in json.load(open(os.path.join(ROOT, 'data', 'life', 'zones_8k.json')))['zones']:
    if 'boss' in str(q.get('id')): prot.append(('boss:' + str(q.get('id')), float(q['centre'][0]), float(q['centre'][2]), 110.0, 260.0))
pmask = np.ones((N, N), np.float32)
def stamp(px, pz, r0, r1, smooth=True):
    i0 = max(0, int((px - r1 - O) / RES)); i1 = min(N, int((px + r1 - O) / RES) + 1)
    j0 = max(0, int((pz - r1 - O) / RES)); j1 = min(N, int((pz + r1 - O) / RES) + 1)
    if i0 >= i1 or j0 >= j1: return
    d = np.sqrt((XR[:, i0:i1] - px) ** 2 + (ZC[j0:j1, :] - pz) ** 2)
    f = np.clip((d - r0) / (r1 - r0), 0, 1)
    if smooth: f = f * f * (3 - 2 * f)
    pmask[j0:j1, i0:i1] = np.minimum(pmask[j0:j1, i0:i1], f)
# protected spots are handled by rigid lift below (no flat holes); only range spurs mask the noise
for sp in feat.get('range_spurs', []):
    for p in sp.get('points', []): stamp(float(p[0]), float(p[1]), 45.0, 165.0, False)
# report protected spots that sit under a big stamp (they would punch a hole in it)
hits = []
for (kind, px, pz, r0, r1) in prot:
    i = min(N - 1, max(0, int((px - O) / RES))); j = min(N - 1, max(0, int((pz - O) / RES)))
    big = float(tree_rise[j, i]) + float(massif[j, i])
    if big > 3.0: hits.append((kind, round(px), round(pz), round(big, 1)))
log('protected spots under a stamp (>3 m):', len(hits)); [print('   ', h) for h in hits[:20]]
json.dump(hits, open(os.path.join(OUT, 'stamp_vs_protected.json'), 'w'))

# protected spots ride up with the big stamps (rigid lift) instead of being buried or left in a pit
S = ((relief * amp * wfade * (1.0 - wT) * edge * pmask + massif + tree_rise + micro) * seam).astype(np.float32)
S0 = S.copy()
for (kind, px, pz, r0, r1) in prot:
    i = min(N - 1, max(0, int((px - O) / RES))); j = min(N - 1, max(0, int((pz - O) / RES)))
    sc = float(S0[j, i])
    if abs(sc) < 0.5: continue
    i0 = max(0, int((px - r1 - O) / RES)); i1 = min(N, int((px + r1 - O) / RES) + 1)
    j0 = max(0, int((pz - r1 - O) / RES)); j1 = min(N, int((pz + r1 - O) / RES) + 1)
    d = np.sqrt((XR[:, i0:i1] - px) ** 2 + (ZC[j0:j1, :] - pz) ** 2)
    w = 1.0 - sstep((d - r0) / (r1 - r0))
    S[j0:j1, i0:i1] = S[j0:j1, i0:i1] * (1 - w) + sc * w
delta = S
log('delta: min %.1f max %.1f mean|.| %.2f' % (delta.min(), delta.max(), np.abs(delta).mean()))
np.save(os.path.join(OUT, 'delta_2m.npy'), delta)
if os.environ.get('DIAG'):
    for nm_, a_ in (('c_delta', delta), ('c_base', base)):
        np.save(os.path.join(OUT, nm_ + '.npy'), a_[::4, ::4].astype(np.float32))
    log('diag saved'); sys.exit(0)

# --- write the 64 tiles (test copy)
written = 0
for rx in range(-4, 4):
    for rz in range(-4, 4):
        nm = name_for(rx, rz)
        outp = os.path.join(OUT, 'new', 'h_%s.raw' % nm)
        if os.path.exists(outp) and os.path.getsize(outp) == 4194304 and os.environ.get('RESUME'): written += 1; continue
        h = np.fromfile(os.path.join(RAW, 'h_%s.raw' % nm), np.float32).reshape(1024, 1024)
        i0 = int((rx * 1024 - O) / RES); j0 = int((rz * 1024 - O) / RES)
        up = np.asarray(Image.fromarray(delta[j0:j0 + 512, i0:i0 + 512], 'F').resize((1024, 1024), Image.BILINEAR), np.float32)
        (h + up).astype(np.float32).tofile(os.path.join(OUT, 'new', 'h_%s.raw' % nm)); written += 1
log('tiles written', written)

# --- checks and pictures
new = base + delta
def slope(a):
    gy, gx = np.gradient(a, RES); return np.degrees(np.arctan(np.hypot(gx, gy)))
sn, so = slope(new), slope(base)
near = dpin < 3400
log('hill zone: max slope now %.1f deg (was %.1f); 99th pct %.1f' % (sn[near].max(), so[near].max(), np.percentile(sn[near], 99)))
top = dpin < R0
log('plateau top (r<%d m): level mean y %.1f, std %.2f m, min %.1f max %.1f' % (R0, new[top].mean(), new[top].std(), new[top].min(), new[top].max()))
steep_new = ((sn > 35) & (so <= 35)).sum() * 4 / 1e6
log('new steep ground (>35 deg that was not before): %.3f km2' % steep_new)
def hshade(a, step):
    s = a[::step, ::step]; dzy, dzx = np.gradient(s, RES * step)
    sl = np.arctan(np.hypot(dzx, dzy) * 1.6); asp = np.arctan2(-dzx, dzy)
    hs = np.clip(math.sin(math.radians(42)) * np.cos(sl) + math.cos(math.radians(42)) * np.sin(sl) * np.cos(math.radians(315) - asp), 0, 1)
    return (50 + 190 * hs).astype(np.uint8)
from PIL import ImageDraw
a, b = hshade(base, 4), hshade(new, 4)                   # 1024 px each
both = np.concatenate([a, np.full((1024, 8), 255, np.uint8), b], axis=1)
img = Image.fromarray(both).convert('RGB'); d = ImageDraw.Draw(img)
for off in (0, 1032):
    for (nm, x, z, col) in (('tree', PIN[0], PIN[1], (255, 60, 40)), ('dragon', AX, AZ, (80, 200, 255)), ('garage', 0, 0, (255, 255, 0))):
        px = off + (x + 4096) / 8; pz = (z + 4096) / 8
        d.ellipse([px - 6, pz - 6, px + 6, pz + 6], outline=col, width=3)
        if off: d.text((px + 9, pz - 6), nm, fill=col)
img.save(os.path.join(OUT, 'hillshade_v2_before_after.png'))
# close-up of the hill, 2 m cells, 6 km window
i0 = min(max(0, int((PIN[0] - 3000 - O) / RES)), N - 3000); j0 = min(max(0, int((PIN[1] - 3000 - O) / RES)), N - 3000)
ca = hshade(base[j0:j0 + 3000, i0:i0 + 3000], 3); cb = hshade(new[j0:j0 + 3000, i0:i0 + 3000], 3)
Image.fromarray(np.concatenate([ca, np.full((1000, 8), 255, np.uint8), cb], axis=1)).save(os.path.join(OUT, 'hill_closeup_before_after.png'))
# massif close-up
i0 = int((-3550 - 2500 - O) / RES); j0 = int((-1000 - 2500 - O) / RES); i0 = min(max(0, i0), N - 2500); j0 = min(max(0, j0), N - 2500)
ma = hshade(base[j0:j0 + 2500, i0:i0 + 2500], 3); mb = hshade(new[j0:j0 + 2500, i0:i0 + 2500], 3)
Image.fromarray(np.concatenate([ma, np.full((ma.shape[0], 8), 255, np.uint8), mb], axis=1)).save(os.path.join(OUT, 'massif_closeup_before_after.png'))
v = np.clip((delta[::4, ::4] + 100) / 400 * 255, 0, 255).astype(np.uint8)
Image.fromarray(v).save(os.path.join(OUT, 'delta_preview.png'))
log('pictures saved. DONE')
