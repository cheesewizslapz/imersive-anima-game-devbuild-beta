"""Resumable: adds delta_2m.npy (2 m grid) onto the raw tiles -> OUT/new. Records finished tiles in OUT/new/_done_<delta mtime>.txt"""
import sys, os, numpy as np, time
from PIL import Image
RAW, OUT = sys.argv[1], sys.argv[2]; O = -4096.0; RES = 2.0
dp = os.path.join(OUT, 'delta_2m.npy'); tag = str(int(os.path.getmtime(dp)))
donef = os.path.join(OUT, 'new', '_done_%s.txt' % tag)
done = set(open(donef).read().split()) if os.path.exists(donef) else set()
delta = np.load(dp, mmap_mode='r')
def name_for(rx, rz):
    def p(v): return ('-%02d' % (-v)) if v < 0 else ('_%02d' % v)
    return 'terrain3d' + p(rx) + p(rz)
t0 = time.time(); n = 0
for rx in range(-4, 4):
    for rz in range(-4, 4):
        nm = name_for(rx, rz)
        if nm in done: continue
        if time.time() - t0 > 140: break
        h = np.fromfile(os.path.join(RAW, 'h_%s.raw' % nm), np.float32).reshape(1024, 1024)
        i0 = int((rx * 1024 - O) / RES); j0 = int((rz * 1024 - O) / RES)
        up = np.asarray(Image.fromarray(np.ascontiguousarray(delta[j0:j0 + 512, i0:i0 + 512]), 'F').resize((1024, 1024), Image.BILINEAR), np.float32)
        tmp = os.path.join(OUT, 'new', 'h_%s.raw.part' % nm)
        (h + up).astype(np.float32).tofile(tmp); os.replace(tmp, os.path.join(OUT, 'new', 'h_%s.raw' % nm))
        open(donef, 'a').write(nm + '\n'); done.add(nm); n += 1
print('wrote', n, 'this run; total done', len(done), 'of 64')
