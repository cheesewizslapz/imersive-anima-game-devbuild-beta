"""Water pass prototype (8 m grid). Input: base + relief delta. Output: carved heights, river cells, lakes, waterfalls.
Steps: wipe old river trough -> deepen swamp -> Priority-Flood from swamp only -> flow accumulation -> carve channels
(bed always runs downhill toward the swamp) -> lakes = hollows left unfilled -> waterfalls = steep drops along channels."""
import heapq, json, sys, time
import numpy as np
from PIL import Image
from scipy import ndimage as ndi
Image.MAX_IMAGE_PIXELS = None
T0 = time.time()
def log(*a): print('[%5.1fs]' % (time.time() - T0), *a, flush=True)
U = '/mnt/user-data/uploads/GameEngine/'
C = float(sys.argv[1]) if len(sys.argv) > 1 else 8.0; n = int(8192 / C); O = -4096.0; SUF = '%dm' % C
if C == 8: H = (np.load(U + '_terrain_work/v2/c_base.npy') + np.load(U + '_terrain_work/v2/c_delta.npy')).astype(np.float64)
else: H = np.load('relief_nat_4m.npy').astype(np.float64)          # v2 relief + rebuilt east range + seams blended + wobble
H0 = H.copy()
wm = np.array(Image.open(U + 'immersive-anima-v4.3/data/world8k/maps/water_mask_8k_8192.png'))
K = 8192 // n
def pool(cls): return wm.reshape(n, K, n, K).__eq__(cls).mean(axis=(1, 3))
river = pool(1) > 0.2; stream = pool(2) > 0.05; swamp = pool(5) > 0.5
del wm
xs = O + (np.arange(n) + 0.5) * C; X = xs[None, :]; Z = xs[:, None]

# 1. wipe the old river + north stream: refill the trough from its banks (normalised blur in-painting)
hole = ndi.binary_dilation(river, iterations=int(350 / C)) | ndi.binary_dilation(stream, iterations=int(30 / C))   # whole old trough (~350 m) / ~30 m past the stream
from warpfield import waves as _wv
_wb = 180.0 * np.tanh(_wv(X, Z, 909, 500, 1500, 6) * 0.6)
hole &= ~swamp & (H < -5.0) & (X > -3000 + _wb) & (X < 2600 + _wb)   # wavy cut-offs: no straight edges      # only the low trough floor; leave the east gorge + west outlet open
def laplace_fill(H, hole):
    # harmonic in-painting, coarse to fine: the fill never rises above or sinks below its banks
    out = H.copy()
    for f in (16, 8, 4, 2, 1):
        m = n // f
        Hc_ = H.reshape(m, f, m, f).mean(axis=(1, 3)); hc = hole.reshape(m, f, m, f).mean(axis=(1, 3)) > 0.5
        guess = out.reshape(m, f, m, f).mean(axis=(1, 3))
        g = np.where(hc, guess, Hc_)
        for _ in range(300 if f > 1 else 150):
            p = np.pad(g, 1, mode='edge')
            avg = 0.25 * (p[:-2, 1:-1] + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:])
            g = np.where(hc, avg, Hc_)
        up = np.kron(g, np.ones((f, f)))
        out = np.where(hole, up, H)
    return out
fill = laplace_fill(H, hole)
rng = np.random.default_rng(7)
nz = ndi.gaussian_filter(rng.standard_normal((n, n)), 80.0 / C) ; nz *= 3.0 / nz.std()
H = np.where(hole, np.maximum(H, fill + nz), H)        # only fills in, never cuts hills
log('old river + stream refilled: %.1f km2' % (hole.sum() * C * C / 1e6))

# 2. swamp: a broad shallow basin around the swamp lake so the lowlands grade down into it
SWL = float(np.median(H0[swamp]))
ds = ndi.distance_transform_edt(~swamp) * C
bowl = np.clip(1 - ds / 900.0, 0, 1) ** 2 * 10.0
H = np.where(swamp, np.minimum(H, SWL - 3.0), H - bowl)
ds_g = float(ds[int((0 - O) / C), int((0 - O) / C)])
tilt = 3.5e-3 * (ds - ds_g)                                   # whole map leans toward the swamp at 3.5 m/km, pivoting on the garage (stays y=0)
H = H + tilt
SWL_NEW = SWL + float(tilt[swamp].mean())
log('tilt: swamp water level moves to y %.1f (asl %.1f); far north-east corner rises %.1f m' % (SWL_NEW, SWL_NEW + 60, float(tilt.max())))
log('swamp level y %.1f (asl %.1f), swamp %.2f km2' % (SWL, SWL + 60, swamp.sum() * C * C / 1e6))

# lowland meander: a faint 1-2 m ripple so creeks on gentle plains wander instead of running ruler-straight
from warpfield import waves as _w
mea = _w(X, Z, 808, 90, 260, 10)
_gk = np.clip((np.hypot(X, Z) - 600.0) / 400.0, 0, 1)                 # garage keeps y=0
H = H + 1.4 * np.tanh(mea / mea.std()) * np.clip((260.0 - (H + 60.0)) / 120.0, 0, 1) * _gk
Hpre = H.copy()                                                  # ground after refill/tilt/ripple, before any carving
# 3. Priority-Flood from the swamp only (map edges are walls)
P = n + 2
big = np.full((P, P), 1e9); big[1:-1, 1:-1] = H
flat = big.ravel(); vis = np.ones(P * P, bool); vis.reshape(P, P)[1:-1, 1:-1] = False
edge_out = np.zeros((n, n), bool)
if C == 4:                                                    # the range's far side drains off the map (north + east border inside the range)
    RM = np.load('range_M_4m.npy') > 0.5
    edge_out[0, :] = RM[0, :]; edge_out[:, -1] = RM[:, -1]
sw = np.zeros((P, P), bool); sw[1:-1, 1:-1] = swamp | edge_out; swf = sw.ravel()
parent = np.full(P * P, -1, np.int64); lev = flat.copy()
offs = [-P - 1, -P, -P + 1, -1, 1, P - 1, P, P + 1]
heap = []
rk = np.random.default_rng(3).random(P * P)               # random tie-break: no ruler-straight lines across flats
for s in np.nonzero(swf)[0]:
    vis[s] = True; parent[s] = s; heap.append((flat[s], rk[s], int(s)))
heapq.heapify(heap); order = []
pop = heapq.heappop; push = heapq.heappush
while heap:
    lv, _, i = pop(heap); order.append(i)
    for o in offs:
        j = i + o
        if vis[j]: continue
        vis[j] = True; parent[j] = i
        hj = flat[j]; f = hj if hj > lv else lv
        lev[j] = f; push(heap, (f, rk[j], j))
order = np.array(order, np.int64)
log('flood done, %d cells' % len(order))
acc = np.ones(P * P)
par = parent
for i in order[::-1]:
    p = par[i]
    if p != i: acc[p] += acc[i]
lev2 = lev.reshape(P, P)[1:-1, 1:-1]; depth = lev2 - H
np.save('acc' + SUF + '.npy', acc.reshape(P, P)[1:-1, 1:-1]); np.save('order' + SUF + '.npy', order); np.save('parent' + SUF + '.npy', parent)

# 4. lakes: keep hollows that are deep and big enough; shallow ones get breached by the channel carve
lk = depth > 2.5
lab, nl = ndi.label(lk)
sizes = ndi.sum(np.ones_like(depth), lab, range(1, nl + 1)); maxd = ndi.maximum(depth, lab, range(1, nl + 1))
area = sizes * C * C
cand = [k for k in range(nl) if maxd[k] > 3.0 and 2000 < area[k] < 1.5e6]
cand.sort(key=lambda k: -area[k])
keep = np.zeros(nl + 1, bool)
for k in cand[:14]: keep[k + 1] = True                      # lakes: the 14 biggest real hollows
small = cand[14:]; rs = np.random.default_rng(11); rs.shuffle(small)
for k in small[:40]: keep[k + 1] = True                     # ponds: 40 more, spread at random
# protected spots: garage (stays y=0), villages, boss zones, caves, the tree's flat top
D = U + 'immersive-anima-v4.3/data/'
prot = [('garage', 0.0, 0.0, 300.0, 600.0, 'zero'), ('tree_top', -1859.0, -1220.0, 380.0, 470.0, 'zero')]
for v in json.load(open(D + 'world8k/villages.json'))['villages']:
    if v.get('centre'): prot.append(('village', float(v['centre'][0]), float(v['centre'][1]), float(v.get('radius_m', 15)) + 30.0, 220.0, 'lift'))   # villages ride with the land (median, ignoring creek cuts)
for q in json.load(open(D + 'life/zones_8k.json'))['zones']:
    pass                                                       # boss spots are roaming territories now (Tyler, Oct 13): not protected
cv = json.load(open(D + 'caves/mouths.json'))
for c in (cv.get('mouths', cv) if isinstance(cv, dict) else cv):
    p = c.get('pos') or c.get('position') or [c.get('x'), c.get('y'), c.get('z')]
    if p and p[0] is not None: prot.append(('cave', float(p[0]), float(p[2] if len(p) > 2 else p[1]), 60.0, 170.0, 'lift'))
pr = np.zeros((n, n), bool)
for (_, px, pz, r0, r1, _m) in prot: pr |= (X - px) ** 2 + (Z - pz) ** 2 < r1 ** 2
bad = np.unique(lab[pr & (lab > 0)]); keep[bad] = False
lake = keep[lab] & ~swamp
log('protected spots %d; lakes dropped for touching one: %d' % (len(prot), int(len(bad))))
log('lakes kept %d of %d hollows, %.2f km2' % (keep.sum(), nl, lake.sum() * C * C / 1e6))
np.save('lake' + SUF + '.npy', lake); np.save('lakelev' + SUF + '.npy', np.where(lake, lev2, np.nan))

# 5. channel bed: from the swamp upstream, bed never lower than the bed it drains into (+ tiny fall)
A = acc.reshape(P, P)[1:-1, 1:-1]
A0 = 900.0 * 64.0 / (C * C)                                                   # 900 cells = 0.058 km2 catchment starts a creek
chan = (A >= A0) & ~swamp
if C == 4:
    # creeks must come from somewhere (Tyler, 10:51 pm): drop short dribbles, then give every creek head a visible source
    parI = np.full(n * n, -1, np.int64)
    pin_ = parent.reshape(P, P)[1:-1, 1:-1].ravel()
    py_, px_ = np.divmod(pin_, P); py_ -= 1; px_ -= 1
    okp = (py_ >= 0) & (py_ < n) & (px_ >= 0) & (px_ < n)
    parI[okp] = (py_ * n + px_)[okp]
    selfp = parI == np.arange(n * n); parI[selfp] = -1
    for _round in range(2):
        cf = chan.ravel(); upc = np.zeros(n * n, np.int32)
        cc = np.nonzero(cf)[0]; dp = parI[cc]; ok = (dp >= 0); ok[ok] &= cf[dp[ok]]
        np.add.at(upc, dp[ok], 1)
        heads_ = cc[upc[cc] == 0]; drop = []
        for h in heads_:
            path = [h]; cur = h
            while True:
                p = parI[cur]
                if p < 0 or not cf[p] or upc[p] > 1: break
                path.append(p); cur = p
            if len(path) * C < 150.0: drop.extend(path)
        cf = cf.copy(); cf[np.array(drop, np.int64)] = False; chan = cf.reshape(n, n)
        log('creek pruning round %d: %d short dribbles removed' % (_round + 1, len(drop)))
cdepth = np.clip(1.5 + 2.2 * np.log2(np.maximum(A / A0, 1.0)), 0, 14.0)    # creek 1.5 m .. river 14 m
bed = np.full(P * P, np.nan); Hp = big.copy().ravel(); Hp[1:-1] = Hp[1:-1]
chanP = np.zeros((P, P), bool); chanP[1:-1, 1:-1] = chan; chf = chanP.ravel()
cdP = np.zeros((P, P)); cdP[1:-1, 1:-1] = cdepth; cdf = cdP.ravel()
lakeP = np.zeros((P, P), bool); lakeP[1:-1, 1:-1] = lake; lkf = lakeP.ravel()
levf = lev
# breach: start at each creek head and walk downstream; a bed may never rise on the way to the swamp
for i in np.nonzero(chf | lkf)[0]:
    bed[i] = levf[i] if lkf[i] else flat[i] - cdf[i]
for i in swf.nonzero()[0]: bed[i] = flat[i]
for i in order[::-1]:
    if np.isnan(bed[i]): continue
    p = par[i]
    if p == i or lkf[p] or swf[p] or np.isnan(bed[p]): continue
    lim = bed[i] - 0.02
    if bed[p] > lim: bed[p] = lim
bedg = bed.reshape(P, P)[1:-1, 1:-1]
inch = chan & ~np.isnan(bedg)
log('channel cells %d (%.0f km of 8 m cells)' % (inch.sum(), inch.sum() * C / 1000))

bed_cells = bedg.copy(); chan_cells = inch.copy()
# 5b. curved channels: trace every creek/river as a path, smooth it, add meander bends sized to the stream,
#     and carve along that curve instead of the grid cells (grid paths run ruler-straight on gentle slopes)
if C == 4:
    from warpfield import waves as _wv2
    rngm = np.random.default_rng(77)
    inner = np.nonzero(inch.ravel())[0]
    S = np.zeros(n * n, bool); S[inner] = True
    def par_inner(k):
        y, x = divmod(k, n); pi = (y + 1) * P + (x + 1); pp = par[pi]
        if pp == pi or pp < 0: return -1
        yy, xx = divmod(pp, P); yy -= 1; xx -= 1
        if yy < 0 or yy >= n or xx < 0 or xx >= n: return -1
        return yy * n + xx
    down = np.full(n * n, -1, np.int64); upc = np.zeros(n * n, np.int32)
    for k in inner:
        p = par_inner(k); down[k] = p
        if p >= 0 and S[p]: upc[p] += 1
    starts = [k for k in inner if upc[k] != 1]
    bedI = bedg.ravel(); AI = A.ravel()
    inch2 = np.zeros(n * n, bool); bed2 = np.full(n * n, np.nan); A2 = np.zeros(n * n)
    nch = 0
    for st in starts:
        path = [st]; cur = st
        while True:
            nx_ = down[cur]
            if nx_ < 0: break
            path.append(nx_)
            if not S[nx_] or upc[nx_] != 1: break
            cur = nx_
        if len(path) < 3:
            for k in path:
                if S[k]: inch2[k] = True; bed2[k] = bedI[k] if np.isnan(bed2[k]) else min(bed2[k], bedI[k]); A2[k] = max(A2[k], AI[k])
            continue
        nch += 1
        yy, xx = np.divmod(np.array(path), n)
        px = O + (xx + 0.5) * C; pz = O + (yy + 0.5) * C
        pb = np.array([bedI[k] if not np.isnan(bedI[k]) else bedI[path[0]] for k in path]); pa = np.array([AI[k] for k in path])
        pb = np.minimum.accumulate(np.where(np.isnan(pb), np.nanmax(pb), pb))     # never rises downstream
        for _ in range(4):                                                          # Chaikin smoothing, ends fixed
            qx = np.empty(2 * len(px) - 2); qz = np.empty_like(qx); qb = np.empty_like(qx); qa = np.empty_like(qx)
            qx[0::2] = 0.75 * px[:-1] + 0.25 * px[1:]; qx[1::2] = 0.25 * px[:-1] + 0.75 * px[1:]
            qz[0::2] = 0.75 * pz[:-1] + 0.25 * pz[1:]; qz[1::2] = 0.25 * pz[:-1] + 0.75 * pz[1:]
            qb[0::2] = 0.75 * pb[:-1] + 0.25 * pb[1:]; qb[1::2] = 0.25 * pb[:-1] + 0.75 * pb[1:]
            qa[0::2] = pa[:-1]; qa[1::2] = pa[1:]
            px = np.r_[px[0], qx, px[-1]]; pz = np.r_[pz[0], qz, pz[-1]]; pb = np.r_[pb[0], qb, pb[-1]]; pa = np.r_[pa[0], qa, pa[-1]]
        seg = np.hypot(np.diff(px), np.diff(pz)); s_ = np.r_[0, np.cumsum(seg)]; L = s_[-1]
        if L < 8: continue
        tx = np.gradient(px); tz = np.gradient(pz); tn = np.hypot(tx, tz) + 1e-9; nx2 = -tz / tn; nz2 = tx / tn
        w = 2 * np.clip(2 + 3.5 * np.sqrt(pa / A0), 2, 60)
        lam = 11 * w + 40.0
        asl_p = H[np.clip(((pz - O) / C).astype(int), 0, n - 1), np.clip(((px - O) / C).astype(int), 0, n - 1)] + 60
        amp = np.minimum(0.55 * w + 5.0, 30.0) * np.clip((750 - asl_p) / 400, 0.5, 1.0)
        taper = np.clip(s_ / 30.0, 0, 1) * np.clip((L - s_) / 30.0, 0, 1)
        ph1, ph2 = rngm.uniform(0, 6.283, 2)
        phase = np.cumsum(np.r_[0, seg] / lam) * 6.283
        off = amp * taper * (np.sin(phase + ph1) + 0.35 * np.sin(2.7 * phase + ph2))
        mx = px + nx2 * off; mz = pz + nz2 * off
        # rasterize densely (every ~1.5 m)
        segm = np.hypot(np.diff(mx), np.diff(mz)); k_ = np.maximum((segm / 1.5).astype(int), 1)
        for a_ in range(len(mx) - 1):
            tt = np.linspace(0, 1, k_[a_], endpoint=False)
            xx_ = mx[a_] + (mx[a_ + 1] - mx[a_]) * tt; zz_ = mz[a_] + (mz[a_ + 1] - mz[a_]) * tt
            bb = pb[a_] + (pb[a_ + 1] - pb[a_]) * tt
            ci = np.clip(((xx_ - O) / C).astype(int), 0, n - 1); cj = np.clip(((zz_ - O) / C).astype(int), 0, n - 1)
            kk = cj * n + ci
            inch2[kk] = True; bed2[kk] = np.fmin(bed2[kk], bb); A2[kk] = np.maximum(A2[kk], pa[a_])
    inch2 = inch2.reshape(n, n) & ~swamp
    bed2 = bed2.reshape(n, n); A2 = A2.reshape(n, n)
    log('curved channels: %d paths smoothed + meandered; %d -> %d channel cells' % (nch, inch.sum(), inch2.sum()))
    inch = inch2; bedg = np.where(inch2, bed2, np.nan); A_carve = np.where(inch2, A2, A)
else:
    A_carve = A
# 6. carve: valley walls spread out from the bed; steeper in the mountains, wider in the lowlands
dist, (iy, ix) = ndi.distance_transform_edt(~inch, return_indices=True)
dist = dist * C
nb = bedg[iy, ix]; nA = A_carve[iy, ix]
asl = H + 60
bank = np.where(asl > 260, 0.55, np.where(asl > 120, 0.30, 0.14))          # tan of the valley-side angle
halfw = np.clip(2 + 3.5 * np.sqrt(nA / A0), 2, 60)                          # flat-ish bed half width (m)
valley = nb + np.maximum(dist - halfw, 0) * bank + np.minimum(dist, halfw) * 0.02
nd = np.maximum(H[iy, ix] - nb, 0)                                  # how deep the bed sits below its own ground
cap = nd * np.clip(1 - np.maximum(dist - halfw, 0) / (nd / bank + 8.0), 0, 1)
reach = dist < 600
cut = np.where(reach & ~np.isnan(nb), np.clip(H - valley, 0, cap), 0.0)
cut = np.maximum(ndi.gaussian_filter(cut, 1.3), cut * inch)          # smooth the valley walls: no comb streaks
Hc = H - cut
Hin = H0.copy()                                                # 'zero' = the ground this pass was given, before refill/tilt/ripple
d = Hc - Hin                                                   # what this pass changes (refill, swamp bowl, tilt, carve)
for (kind, px, pz, r0, r1, mode) in prot:
    i0 = max(0, int((px - r1 - O) / C)); i1 = min(n, int((px + r1 - O) / C) + 1)
    j0 = max(0, int((pz - r1 - O) / C)); j1 = min(n, int((pz + r1 - O) / C) + 1)
    if i0 >= i1 or j0 >= j1: continue
    dd = np.sqrt((X[:, i0:i1] - px) ** 2 + (Z[j0:j1, :] - pz) ** 2)
    w = 1.0 - np.clip((dd - r0) / (r1 - r0), 0, 1); w = w * w * (3 - 2 * w)
    ci = min(n - 1, max(0, int((px - O) / C))); cj = min(n - 1, max(0, int((pz - O) / C)))
    dsk = (dd < r0) & ~inch[j0:j1, i0:i1]
    sc = 0.0 if mode == 'zero' else float(np.median((Hpre - H0)[j0:j1, i0:i1][dd < r0]))   # rides the tilt/refill, never the creek carving
    d[j0:j1, i0:i1] = d[j0:j1, i0:i1] * (1 - w) + sc * w
    inch[j0:j1, i0:i1] &= ~(dd < r0)
Hc = Hin + d
log('carve: mean cut %.2f m, max %.1f m' % ((H - Hc).mean(), (H - Hc).max()))

# 7. waterfalls: big drops along a channel over short distance
falls = []
bedf = bed
for i in order:
    p = par[i]
    if p == i or swf[p] or not chf[i] or np.isnan(bedf[i]) or np.isnan(bedf[p]): continue
    drop = bedf[i] - bedf[p]
    if drop > 6.0 * C / 8.0:
        y, x = divmod(i, P); falls.append((float(drop), float(O + (x - 0.5) * C), float(O + (y - 0.5) * C), float(acc[i])))
falls.sort(reverse=True)
log('steep steps on channels (>6 m per 8 m cell): %d' % len(falls))
if C == 4:                                                      # last check: soften any straight crease left (not on the water itself)
    from skimage.transform import probabilistic_hough_line
    from skimage.draw import line as skline
    from warpfield import waves as _wv3
    for rnd in range(4):
        lap = np.abs(ndi.laplace(ndi.gaussian_filter(Hc, 0.7))); loc = ndi.uniform_filter(lap, 25) + 1e-3
        cr = (lap > 4 * loc) & (lap > 0.6); cr[:6] = cr[-6:] = False; cr[:, :6] = cr[:, -6:] = False
        cr &= ~ndi.binary_dilation(inch | lake, iterations=4)
        segs = probabilistic_hough_line(cr, threshold=8, line_length=int(60 / C), line_gap=2, rng=1)
        strip = np.zeros((n, n), bool)
        for (x0, y0), (x1, y1) in segs:
            rr, cc = skline(y0, x0, y1, x1); strip[rr, cc] = True
        wet = ndi.binary_dilation(inch | lake, iterations=3)
        ws = np.clip(ndi.gaussian_filter(ndi.binary_dilation(strip, iterations=6).astype(float), 6) * 2.5, 0, 1) * (~wet) * ~pr
        bx_ = 25.0 * np.tanh(_wv3(X, Z, 1700 + rnd, 120, 300, 8) * 0.8) * ws; bz_ = 25.0 * np.tanh(_wv3(X, Z, 1800 + rnd, 120, 300, 8) * 0.8) * ws
        Hc = ndi.map_coordinates(Hc, [np.broadcast_to((Z + bz_ - O) / C - 0.5, (n, n)), np.broadcast_to((X + bx_ - O) / C - 0.5, (n, n))], order=3, mode='nearest')
        Hc = Hc * (1 - ws) + ndi.gaussian_filter(Hc, 4.0) * ws
        log('straight creases softened: %d' % len(segs))
_dg = np.hypot(X, Z); _wg = 1 - np.clip((_dg - 300.0) / 300.0, 0, 1); _wg = _wg * _wg * (3 - 2 * _wg)
_Hg = np.load(U + '_terrain_work/v2/relief_4m.npy').astype(np.float64) if C == 4 else H0
Hc = Hc * (1 - _wg) + _Hg * _wg                                   # garage ground stays exactly as it was (y=0 floor)
if C == 4:
    # 8. sources at every creek head: snowfield melt, mountain tarn, rock spring, spring pond, hot spring / geyser (fire region)
    from warpfield import waves as _wvs
    cf = chan_cells.ravel(); upc = np.zeros(n * n, np.int32); cc = np.nonzero(cf)[0]; dp = parI[cc]; ok = dp >= 0; ok[ok] &= cf[dp[ok]]
    np.add.at(upc, dp[ok], 1); heads_ = cc[upc[cc] == 0]
    gy_, gx_ = np.gradient(Hc, C); slope_ = np.degrees(np.arctan(np.hypot(gx_, gy_)))
    massif_ = np.clip(1 - np.hypot(X + 3150, (Z + 1350) / 1.15) / 1400.0, 0, 1) ** 2 * (3 - 2 * np.clip(1 - np.hypot(X + 3150, (Z + 1350) / 1.15) / 1400.0, 0, 1))
    snowline_ = 650 + 225 * (Z + 4096) / 4096 - 330 * massif_
    sources = []; pond = np.zeros((n, n), bool); pond_lev = np.full((n, n), np.nan)
    rs_ = np.random.default_rng(31)
    for h in heads_:
        hy, hx = divmod(int(h), n); x = O + (hx + 0.5) * C; z = O + (hy + 0.5) * C
        if pr[hy, hx]: continue
        g = float(Hc[hy, hx]); asl_ = g + 60; sl_ = float(slope_[max(0, hy - 2):hy + 3, max(0, hx - 2):hx + 3].mean())
        fire = np.hypot(x - 2700, z + 3092) < 1500
        if asl_ > snowline_[hy, hx] - 40: kind, r = 'snowmelt', 0.0
        elif asl_ > 480 and sl_ < 18: kind, r = 'tarn', float(rs_.uniform(14, 26))
        elif fire and sl_ < 26: kind, r = ('geyser' if rs_.random() < 0.4 else 'hot_spring'), float(rs_.uniform(5, 9))
        elif sl_ < 8 and asl_ < 300 and rs_.random() < 0.12: kind, r = 'geyser', float(rs_.uniform(5, 8))     # a few lone geysers out on the plains
        elif sl_ > 24: kind, r = 'rock_spring', float(rs_.uniform(3.5, 6))
        else: kind, r = 'spring_pond', float(rs_.uniform(7, 14))
        lvl = g - 0.3
        if r > 0:
            k = int(r / C) + 3
            j0, j1 = max(0, hy - k), min(n, hy + k + 1); i0, i1 = max(0, hx - k), min(n, hx + k + 1)
            dd = np.hypot(X[:, i0:i1] - x, Z[j0:j1, :] - z) * (1 + 0.25 * np.tanh(_wvs(X[:, i0:i1], Z[j0:j1, :], 4100 + len(sources), 8, 25, 4)))
            inside = dd < r
            depth = np.clip(1 - dd / r, 0, 1) ** 0.6 * (2.5 if kind == 'tarn' else 1.6)
            Hc[j0:j1, i0:i1] = np.where(inside, np.minimum(Hc[j0:j1, i0:i1], lvl - 0.15 - depth), Hc[j0:j1, i0:i1])
            pond[j0:j1, i0:i1] |= inside; pond_lev[j0:j1, i0:i1] = np.where(inside, lvl, pond_lev[j0:j1, i0:i1])
        sources.append({'type': kind, 'x': round(x, 1), 'z': round(z, 1), 'y': round(lvl, 2), 'radius_m': round(r, 1)})
    lake = lake | pond
    lev_out = np.where(pond, pond_lev, np.load('lakelev' + SUF + '.npy'))
    np.save('lake' + SUF + '.npy', lake); np.save('lakelev' + SUF + '.npy', lev_out)
    json.dump({'note': 'water source at every creek head (Tyler Oct 13): place a matching model/effect at each', 'sources': sources}, open('sources' + SUF + '.json', 'w'), indent=0)
    from collections import Counter
    log('creek sources placed: %d %s' % (len(sources), dict(Counter(s_['type'] for s_ in sources))))
np.save('accchan' + SUF + '.npy', np.where(inch, A_carve, 0.0).astype(np.float32)); np.save('bedcells' + SUF + '.npy', bed_cells); np.save('chancells' + SUF + '.npy', chan_cells); np.save('Hc' + SUF + '.npy', Hc); np.save('chan' + SUF + '.npy', inch); np.save('bed' + SUF + '.npy', bedg)
json.dump(falls[:400], open('falls' + SUF + '.json', 'w'))
log('done')
