"""Test copy only: v3/new/h_*.raw = v2/new/h_*.raw + hydro delta (4 m grid, sampled bilinearly in world coordinates, seam-free)."""
import sys, os, numpy as np, time
SRC, OUT, DP = sys.argv[1], sys.argv[2], sys.argv[3]
d = np.load(DP).astype(np.float32); G = d.shape[0]; C = 8192.0 / G
def name_for(rx, rz):
    p = lambda v: ('-%02d' % (-v)) if v < 0 else ('_%02d' % v)
    return 'terrain3d' + p(rx) + p(rz)
t0 = time.time(); n = 0
for rx in range(-4, 4):
    for rz in range(-4, 4):
        nm = name_for(rx, rz); dst = os.path.join(OUT, 'h_%s.raw' % nm)
        if os.path.exists(dst) and os.path.getsize(dst) == 4194304 and os.path.getmtime(dst) > os.path.getmtime(DP): n += 1; continue
        if time.time() - t0 > 140: break
        h = np.fromfile(os.path.join(SRC, 'h_%s.raw' % nm), np.float32).reshape(1024, 1024)
        w = (rx * 1024 + 4096) + np.arange(1024) + 0.5          # metres from the map's west edge, cell centres (1 m)
        f = w / C - 0.5; i0 = np.clip(np.floor(f).astype(int), 0, G - 2); t = np.clip(f - i0, 0, 1)
        wz = (rz * 1024 + 4096) + np.arange(1024) + 0.5
        g = wz / C - 0.5; j0 = np.clip(np.floor(g).astype(int), 0, G - 2); u = np.clip(g - j0, 0, 1)
        a = d[np.ix_(j0, i0)]; b = d[np.ix_(j0, i0 + 1)]; c = d[np.ix_(j0 + 1, i0)]; e = d[np.ix_(j0 + 1, i0 + 1)]
        up = (a * (1 - t) + b * t) * (1 - u)[:, None] + (c * (1 - t) + e * t) * u[:, None]
        tmp = dst + '.part'; (h + up).astype(np.float32).tofile(tmp); os.replace(tmp, dst); n += 1
print('tiles done', n, 'of 64')
