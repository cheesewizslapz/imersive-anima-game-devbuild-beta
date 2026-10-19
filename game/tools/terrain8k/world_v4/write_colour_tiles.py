"""col_<tile>.raw (RGBA8, 1 m) = old colour blended toward the new-land colour (4 m override + weight, bilinear). Resumable."""
import sys, os, numpy as np, time
RAW, OUT, V = sys.argv[1], sys.argv[2], sys.argv[3]
T = np.load(V + '/col_override_4m.npy').astype(np.float32); Wt = np.load(V + '/col_weight_4m.npy').astype(np.float32) / 255.0
G = 2048
def name_for(rx, rz):
    p = lambda v: ('-%02d' % (-v)) if v < 0 else ('_%02d' % v)
    return 'terrain3d' + p(rx) + p(rz)
def up(a, rx, rz):
    w = (rx * 1024 + 4096) + np.arange(1024) + 0.5; f = w / 4.0 - 0.5; i0 = np.clip(np.floor(f).astype(int), 0, G - 2); t = np.clip(f - i0, 0, 1)
    wz = (rz * 1024 + 4096) + np.arange(1024) + 0.5; g = wz / 4.0 - 0.5; j0 = np.clip(np.floor(g).astype(int), 0, G - 2); u = np.clip(g - j0, 0, 1)
    if a.ndim == 3: t = t[:, None]; uu = u[:, None, None]
    else: uu = u[:, None]
    A = a[np.ix_(j0, i0)]; B = a[np.ix_(j0, i0 + 1)]; Cc = a[np.ix_(j0 + 1, i0)]; D = a[np.ix_(j0 + 1, i0 + 1)]
    return (A * (1 - t) + B * t) * (1 - uu) + (Cc * (1 - t) + D * t) * uu
t0 = time.time(); n = 0
for rx in range(-4, 4):
    for rz in range(-4, 4):
        nm = name_for(rx, rz); dst = os.path.join(OUT, 'col_%s.raw' % nm)
        if os.path.exists(dst) and os.path.getsize(dst) == 4194304: n += 1; continue
        if time.time() - t0 > 140: break
        c = np.fromfile(os.path.join(RAW, 'col_%s.raw' % nm), np.uint8).reshape(1024, 1024, 4).astype(np.float32)
        w = up(Wt, rx, rz)[..., None]; tt = up(T, rx, rz)
        c[..., :3] = c[..., :3] * (1 - w) + tt * w
        tmp = dst + '.part'; np.clip(c, 0, 255).astype(np.uint8).tofile(tmp); os.replace(tmp, dst); n += 1
print('colour tiles done', n, 'of 64')
