"""Rebuild the 64 height tiles at 1 m from the final 4 m heights (Oct 13 2026, fixes the cliff spikes and the
banding of the first import):
  height_1m = smooth_up(final_4m) + detail_w * (v2_1m - smooth_up(v2_4m))
smooth_up = Catmull-Rom (curved, no flat facets), clamped to the 4 surrounding 4 m samples so cliffs never overshoot.
The old 1 m bumps (v2 detail) only come back where the land kept its shape (detail_w from finalize.py).
Resumable: writes .part then renames, skips finished tiles listed in _done.txt.
Usage: python3 build_tiles_v8.py <v2_tiles_dir> <work_dir_with_npys> <out_dir>"""
import sys, os, time, numpy as np
V2, W, OUT = sys.argv[1], sys.argv[2], sys.argv[3]
F4 = np.load(os.path.join(W, 'final_4m.npy')).astype(np.float32)
R4 = np.load(os.path.join(W, 'relief_4m.npy')).astype(np.float32)          # v2 heights, 4 m box means
DW = np.load(os.path.join(W, 'detail_w_4m.npy')).astype(np.float32) / 255.0
G = F4.shape[0]
os.makedirs(OUT, exist_ok=True)
donef = os.path.join(OUT, '_done.txt'); done = set(open(donef).read().split()) if os.path.exists(donef) else set()
def name_for(rx, rz):
    p = lambda v: ('-%02d' % (-v)) if v < 0 else ('_%02d' % v)
    return 'terrain3d' + p(rx) + p(rz)
def taps(base):
    f = (base + np.arange(1024) + 0.5) / 4.0 - 0.5
    i = np.floor(f).astype(int); t = (f - i).astype(np.float32)
    w = np.stack([(-t ** 3 + 2 * t ** 2 - t) / 2, (3 * t ** 3 - 5 * t ** 2 + 2) / 2, (-3 * t ** 3 + 4 * t ** 2 + t) / 2, (t ** 3 - t ** 2) / 2])
    idx = np.stack([np.clip(i - 1 + k, 0, G - 1) for k in range(4)])
    return idx, w, np.clip(i, 0, G - 1), np.clip(i + 1, 0, G - 1), t
def up(A, rx, rz, cubic=True):
    ix, wx, i0, i1, tx = taps(rx * 1024 + 4096); iz, wz, j0, j1, tz = taps(rz * 1024 + 4096)
    if not cubic:
        a = A[np.ix_(j0, i0)]; b = A[np.ix_(j0, i1)]; c = A[np.ix_(j1, i0)]; d = A[np.ix_(j1, i1)]
        return (a * (1 - tx) + b * tx) * (1 - tz)[:, None] + (c * (1 - tx) + d * tx) * tz[:, None]
    rows = np.unique(iz)
    sub = A[rows]                                                    # only the 4 m rows this tile needs
    tmp = sum(wx[k][None, :] * sub[:, ix[k]] for k in range(4))       # along x
    pos = np.searchsorted(rows, iz)
    out = sum(wz[k][:, None] * tmp[pos[k]] for k in range(4))        # along z
    a = A[np.ix_(j0, i0)]; b = A[np.ix_(j0, i1)]; c = A[np.ix_(j1, i0)]; d = A[np.ix_(j1, i1)]
    lo = np.minimum(np.minimum(a, b), np.minimum(c, d)); hi = np.maximum(np.maximum(a, b), np.maximum(c, d))
    return np.clip(out, lo, hi)                                      # no overshoot lips at cliffs
t0 = time.time(); n = 0
for rx in range(-4, 4):
    for rz in range(-4, 4):
        nm = name_for(rx, rz)
        if nm in done: n += 1; continue
        if time.time() - t0 > 140: break
        h1 = np.fromfile(os.path.join(V2, 'h_%s.raw' % nm), np.float32).reshape(1024, 1024)
        detail = h1 - up(R4, rx, rz)
        new = up(F4, rx, rz) + up(DW, rx, rz, cubic=False) * detail
        dst = os.path.join(OUT, 'h_%s.raw' % nm); tmp = dst + '.part'
        new.astype(np.float32).tofile(tmp); os.replace(tmp, dst)
        open(donef, 'a').write(nm + '\n'); done.add(nm); n += 1
print('tiles done', n, 'of 64')
