"""Landscape-evolution model for the east range: uplift + implicit stream-power erosion (Braun & Willett 2013)
+ hillslope diffusion, run coarse-to-fine (32 m -> 16 m -> 8 m) so big valleys form first and small ones nest inside.
Output: lem_<C>m.npy = relief shape on the crop (model units, rescaled later), lem_box.json."""
import sys, time, json
import numpy as np
from warpfield import waves, spine_warp
from scipy import ndimage as ndi
T0 = time.time()
def log(*a): print('[%5.1fs]' % (time.time() - T0), *a, flush=True)
U = '/mnt/user-data/uploads/GameEngine/'
F = json.load(open(U + '_checkpoints_v41/terrain_before_relief/world8k/features_8k.json'))
summ = {r['name']: (r['x'], r['z'], r['crest_y']) for r in F['range']}
X0, X1, Z0, Z1 = 1280.0, 4096.0, -4096.0, -200.0
AX, AZ = 2700.0, -3092.0
def sstep(t): t = np.clip(t, 0, 1); return t * t * (3 - 2 * t)
spine = ['north_summit', 'summit_4', 'high_peak', 'summit_2', 'pass', 'south_summit']

def grids(C):
    nx = int(round((X1 - X0) / C)); nz = int(round((Z1 - Z0) / C))
    xs = X0 + (np.arange(nx) + 0.5) * C; zs = Z0 + (np.arange(nz) + 0.5) * C
    return nx, nz, xs[None, :], zs[:, None]

def uplift(X, Z):
    pts = np.array([[4500, -4500]] + [[summ[s][0], summ[s][1]] for s in spine] + [[2450, -1050]], float)
    wts = np.array([0.8] + [summ[s][2] / 1110.0 for s in spine] + [0.25])
    X0_, Z0_ = X, Z
    X, Z = spine_warp(X, Z)                                          # crest wanders: no straight ridgelines
    u = np.zeros(np.broadcast(X, Z).shape)
    for a, b, wa, wb in zip(pts[:-1], pts[1:], wts[:-1], wts[1:]):
        ab = b - a; L2 = float(ab @ ab)
        t = np.clip(((X - a[0]) * ab[0] + (Z - a[1]) * ab[1]) / L2, 0, 1)
        d = np.hypot(X - (a[0] + t * ab[0]), Z - (a[1] + t * ab[1]))
        u = np.maximum(u, (wa + t * (wb - wa)) * sstep(1 - d / 1750.0))
    for s in spine + ['west_horn']:
        sx, sz, sh = summ[s]
        u = np.maximum(u, (sh / 1110.0) * sstep(1 - np.hypot(X0_ - sx, Z0_ - sz) / 700.0))
    return u * (0.82 + 0.18 * np.clip(waves(X0_, Z0_, 303, 500, 1400), -1.5, 1.5) / 1.5)   # uneven flanks

JIT = 1.0
def run(h, C, steps, K=2.0e-4, m=0.45, dt=2000.0, Umax=6.0e-4, Dc=0.12):
    nz, nx = h.shape; nxx, nzz, X, Z = grids(C)
    upl = uplift(X, Z)
    fixed = (upl < 0.03)
    fixed[-1, :] = True; fixed[:, 0] = True                      # south and west edges of the crop are outlets
    fixed[0, :] |= upl[0, :] < 0.03; fixed[:, -1] |= upl[:, -1] < 0.03   # north/east map edges: mountains run off the map
    N = nz * nx; hf = h.ravel().copy(); fx = fixed.ravel(); uf = upl.ravel()
    offs = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]
    dist = np.array([np.hypot(a, b) * C for a, b in offs])
    idx = np.arange(N).reshape(nz, nx); ar = np.arange(N)
    for step in range(steps):
        hg = hf.reshape(nz, nx) + JIT * hf.max() * 0.005 * np.random.default_rng(step).random((nz, nx))   # wobble: no grid-straight valleys
        P = np.pad(hg, 1, mode='edge'); Pi = np.pad(idx, 1, mode='edge')
        best = np.zeros((nz, nx)); rec = idx.copy(); rd = np.full((nz, nx), C)
        for k, (dy, dx) in enumerate(offs):
            nb = P[1 + dy:1 + dy + nz, 1 + dx:1 + dx + nx]
            s = (hg - nb) / dist[k]; better = s > best
            best = np.where(better, s, best); rec = np.where(better, Pi[1 + dy:1 + dy + nz, 1 + dx:1 + dx + nx], rec); rd = np.where(better, dist[k], rd)
        recf = np.where(fx, ar, rec.ravel()); rdf = rd.ravel()
        order = np.argsort(-hf, kind='stable')
        A = np.full(N, C * C)
        for i in order:
            r = recf[i]
            if r != i: A[r] += A[i]
        hf = hf + np.where(fx, 0.0, uf * Umax * dt)
        Fk = K * dt * A ** m / rdf
        for i in order[::-1]:
            r = recf[i]
            if r != i: hf[i] = (hf[i] + Fk[i] * hf[r]) / (1.0 + Fk[i])
        hg = hf.reshape(nz, nx)
        hg = hg + np.where(fixed, 0.0, Dc * ndi.laplace(hg, mode='nearest'))     # diffusion, Dc = D*dt/C^2 (stable < 0.25)
        hf = hg.ravel().copy()
    log('C=%d m: %d steps, max %.2f mean %.2f' % (C, steps, hf.max(), hf[~fx].mean()))
    return hf.reshape(nz, nx), A.reshape(nz, nx)

rng = np.random.default_rng(9)
nx, nz, X, Z = grids(96.0)
h = 0.5 * rng.random((nz, nx))
h, A = run(h, 96.0, 600, Dc=0.2)
for C, steps, Dc in ((48.0, 200, 0.2), (24.0, 80, 0.15), (12.0, 30, 0.1)):
    nx, nz, X, Z = grids(C)
    h = ndi.zoom(h, (nz / h.shape[0], nx / h.shape[1]), order=3) + 0.03 * rng.random((nz, nx))
    h, A = run(h, C, steps, Dc=Dc)
nx, nz, X, Z = grids(8.0)
h = ndi.zoom(h, (nz / h.shape[0], nx / h.shape[1]), order=3)
h = ndi.gaussian_filter(h, 0.8)
np.save('lem_8m.npy', h); np.save('lem_A_8m.npy', A)
json.dump({'X0': X0, 'X1': X1, 'Z0': Z0, 'Z1': Z1, 'C': 8.0}, open('lem_box.json', 'w'))
log('done')
