"""Relief pass for the outer 8 km map (world-build, Oct 13 2026; Tyler: "nothing should be flat for a big area
unless it's a meadow; ridges, hills, streams").
Reads raw tiles exported by tools/terrain8k/scenes/export_raw.tscn (h_<name>.raw float32 1024x1024, world y),
adds natural relief to all 64 tiles (none within 450 m of the clearing), writes h_<name>.raw to <out>
plus delta_2m.npy (the change in metres, 2 m grid) for re-seating baked plants.
Relief = rolling hills + ridged ridgelines + small undulation, scaled per biome (floodplains and meadows stay
gentle, plateaus and hill country get the most), faded to zero: inside/near the old 4 km square, at the 8 km edge,
near water, around cave mouths, summits, the pass, villages and boss arenas.
Deterministic (seed). Usage: python3 relief_pass.py <raw_dir> <out_dir> [preview.png]"""
import sys, os, json, math, numpy as np
from PIL import Image

RAW, OUT = sys.argv[1], sys.argv[2]
PREV = sys.argv[3] if len(sys.argv) > 3 else None
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
M = os.path.join(ROOT, 'data', 'world8k', 'maps')
N = 4096; RES = 2.0; O = -4096.0        # relief field: 2 m per cell, world x/z from -4096
rng = np.random.default_rng(20261013)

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

def smooth(a, passes=3, k=9):
    # box blur by downsample/upsample (cheap, no scipy)
    im = Image.fromarray(a.astype(np.float32), 'F')
    sm = im.resize((a.shape[1] // k, a.shape[0] // k), Image.BILINEAR).resize((a.shape[1], a.shape[0]), Image.BICUBIC)
    return np.asarray(sm, np.float32)

xs = (np.arange(N, dtype=np.float32) + 0.5) * RES + O
X, Z = np.meshgrid(xs, xs)          # X[j, i] = world x, Z[j, i] = world z (row = z, north first)

# --- shapes
hills = fbm(700.0, 4)                                   # rolling hills
r = fbm(1100.0, 3)
ridges = (1.0 - np.abs(r) * 2.2).clip(0, 1) ** 2        # ridgelines where the field crosses zero
small = fbm(140.0, 3)                                   # small undulation so nothing is dead flat
valleys = -np.clip(fbm(1600.0, 2), 0, None)             # broad shallow valleys
relief = 42.0 * hills + 62.0 * ridges + 6.0 * small + 30.0 * valleys
relief -= np.float32(relief.mean())

# --- WEST SNOW RANGE (Tyler, Oct 13 6:08 pm: "the snow area by the dragon"): a new mountain massif west of the
#     dragon's lair. Broad dome + ridged peaks, highest about 260 m above today's ground; the lair stays a basin.
cx, cz = -3420.0, -1180.0
dmt = np.sqrt(((X - cx) / 1.0) ** 2 + ((Z - cz) / 1.25) ** 2)
dome = np.clip(1.0 - dmt / 1050.0, 0, 1); dome = dome * dome * (3 - 2 * dome)
pk = fbm(380.0, 4)
peaks = (1.0 - np.abs(pk) * 2.0).clip(0, 1) ** 1.6
massif = dome * (150.0 + 130.0 * peaks + 40.0 * hills)
np.save(os.path.join(OUT, 'snow_dome.npy'), dome[::4, ::4])

# --- biome amplitude (smoothed so there are no steps)
bio = np.array(Image.open(os.path.join(M, 'biome_8k_2048.png')).resize((N, N), Image.NEAREST))
amp_by = {0: 0, 1: 0, 2: 0, 3: 0.05, 4: 0.12, 5: 0.3, 6: 0.85, 7: 1.0, 8: 0.35, 9: 0.45, 10: 0.0, 11: 0.4,
          12: 0.35, 13: 0.6, 14: 1.0, 15: 0.3, 16: 0.4, 17: 0.25, 18: 0.0}
amp = np.zeros((N, N), np.float32)
for k, v in amp_by.items():
    amp[bio == k] = v
amp = smooth(smooth(amp, k=64), k=32)

# --- water: no change within ~60 m of water, full by ~260 m
wm = np.array(Image.open(os.path.join(M, 'water_mask_8k_8192.png')).resize((N, N), Image.NEAREST)) > 0
wsoft = smooth(wm.astype(np.float32), k=48)
wfade = np.clip(1.0 - wsoft * 6.0, 0, 1)

# --- garage and clearing: no change within 450 m of the clearing (garage, sparring, stations, hand-made dressing),
#     full relief by 1000 m. The middle 4 km is reshaped too now (Tyler, Oct 13: "go through the whole map");
#     its hand-placed plants are re-seated by tools/terrain8k/resnap_flora.py with the same delta.
dc = np.sqrt(X * X + (Z - 26.0) ** 2)
seam = np.clip((dc - 450.0) / 550.0, 0, 1); seam = seam * seam * (3 - 2 * seam)
# --- 8 km edge: fade over the last 380 m (the far backdrop ring meets the edge)
de = np.minimum(np.minimum(X + 4096, 4096 - X), np.minimum(Z + 4096, 4096 - Z))
edge = np.clip((de - 40.0) / 380.0, 0, 1)

# --- protected spots: (x, z, flat radius, fade radius)
prot = []
caves = json.load(open(os.path.join(ROOT, 'data', 'caves', 'mouths.json')))
for c in (caves.get('mouths', caves) if isinstance(caves, dict) else caves):
    p = c.get('pos') or c.get('position') or [c.get('x'), c.get('y'), c.get('z')]
    if p and p[0] is not None:
        prot.append((float(p[0]), float(p[2] if len(p) > 2 else p[1]), 60.0, 170.0))
feat = json.load(open(os.path.join(ROOT, 'data', 'world8k', 'features_8k.json')))
for v in feat.get('range', []):
    prot.append((float(v['x']), float(v['z']), 120.0, 300.0))
for v in feat.get('range_cirques', []):
    prot.append((float(v['x']), float(v['z']), 150.0, 300.0))
for v in json.load(open(os.path.join(ROOT, 'data', 'world8k', 'villages.json')))['villages']:
    if v.get('centre'):
        prot.append((float(v['centre'][0]), float(v['centre'][1]), float(v.get('radius_m', 15)) + 18.0, 130.0))
wat = json.load(open(os.path.join(ROOT, 'data', 'water.json')))
prot.append((705.0, -900.0, 160.0, 320.0))            # waterfall, plunge pool and falls top (meshes at fixed heights)
for key in ('stream',):
    vs = wat.get(key, {}).get('vertices', [])
    for v in vs[::40]:
        prot.append((float(v[0]), float(v[2]), 30.0, 140.0))   # the north stream's water ribbon sits at fixed heights
zones = json.load(open(os.path.join(ROOT, 'data', 'life', 'zones_8k.json')))['zones']
for q in zones:
    if 'boss' in str(q.get('id')):
        prot.append((float(q['centre'][0]), float(q['centre'][2]), 110.0, 260.0))
pmask = np.ones((N, N), np.float32)
def stamp(px, pz, r0, r1, smoothstep=True):
    i0 = max(0, int((px - r1 - O) / RES)); i1 = min(N, int((px + r1 - O) / RES) + 1)
    j0 = max(0, int((pz - r1 - O) / RES)); j1 = min(N, int((pz + r1 - O) / RES) + 1)
    if i0 >= i1 or j0 >= j1:
        return
    d = np.sqrt((X[j0:j1, i0:i1] - px) ** 2 + (Z[j0:j1, i0:i1] - pz) ** 2)
    f = np.clip((d - r0) / (r1 - r0), 0, 1)
    if smoothstep:
        f = f * f * (3 - 2 * f)
    pmask[j0:j1, i0:i1] = np.minimum(pmask[j0:j1, i0:i1], f)
for (px, pz, r0, r1) in prot:
    stamp(px, pz, r0, r1)
# carved walking routes up the spurs: keep a 45 m corridor
for sp in feat.get('range_spurs', []):
    pts = sp.get('points', [])
    for k in range(0, len(pts)):
        stamp(float(pts[k][0]), float(pts[k][1]), 45.0, 165.0, False)

delta = ((relief * amp + massif) * wfade * seam * edge * pmask).astype(np.float32)
print('relief stats: min %.1f max %.1f mean|.| %.2f  protected spots %d' % (delta.min(), delta.max(), np.abs(delta).mean(), len(prot)))

# --- apply to the 48 outer tiles
def name_for(rx, rz):
    f = lambda v: ('-%02d' % -v) if v < 0 else ('_%02d' % v)
    return 'terrain3d' + f(rx) + f(rz)
os.makedirs(OUT, exist_ok=True)
written = 0
for rx in range(-4, 4):
    for rz in range(-4, 4):
        nm = name_for(rx, rz)
        src = os.path.join(RAW, 'h_%s.raw' % nm)
        h = np.fromfile(src, np.float32).reshape(1024, 1024)
        i0 = int((rx * 1024 - O) / RES); j0 = int((rz * 1024 - O) / RES)
        tile = delta[j0:j0 + 512, i0:i0 + 512]
        up = np.asarray(Image.fromarray(tile, 'F').resize((1024, 1024), Image.BILINEAR), np.float32)
        (h + up).astype(np.float32).tofile(os.path.join(OUT, 'h_%s.raw' % nm))
        written += 1
print('written', written)
np.save(os.path.join(OUT, 'delta_2m.npy'), delta)
if PREV:
    sh = delta[::4, ::4]
    v = np.clip((sh + 40) / 80 * 255, 0, 255).astype(np.uint8)
    Image.fromarray(v).save(PREV)
