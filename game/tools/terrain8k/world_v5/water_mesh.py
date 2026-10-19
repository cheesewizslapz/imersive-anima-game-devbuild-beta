"""Water surfaces for the new map, as plain triangle grids per 1 km region and kind (lake, river, creek).
Lakes and the swamp: flat at their level, spread 2 cells past the shore (the land hides the overlap).
Rivers and creeks: surface = ground at the channel + a depth that grows with the stream. Output: water8k.bin."""
import numpy as np, struct, json
from scipy import ndimage as ndi
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
n = 2048; C = 4.0; O = -4096.0
Hc = np.load('final_4m.npy'); ch = np.load('chan4m.npy'); lake = np.load('lake4m.npy'); lev = np.load('lakelev4m.npy')
A = np.load('accchan4m.npy') * 16
wm = np.array(Image.open('/mnt/user-data/uploads/GameEngine/immersive-anima-v4.3/data/world8k/maps/water_mask_8k_8192.png')).reshape(n, 4, n, 4)
swamp = (wm == 5).mean(axis=(1, 3)) > 0.5
A0 = 57600.0
# lakes: level per lake, spread 2 cells
lab, k = ndi.label(lake)
lvl = ndi.mean(np.nan_to_num(lev), lab, range(1, k + 1))
S_l = np.full((n, n), np.nan)
for i in range(k):
    m = ndi.binary_dilation(lab == i + 1, iterations=2); S_l[m & np.isnan(S_l)] = lvl[i]
sw_lvl = float(np.median(Hc[swamp])) + 2.5
msw = ndi.binary_dilation(swamp, iterations=3)
S_l[msw] = ndi.gaussian_filter(np.where(msw, Hc + 2.5, sw_lvl), 20)[msw] * 0 + sw_lvl
# streams
cd = np.clip(1.5 + 2.2 * np.log2(np.maximum(A / A0, 1.0)), 0, 14.0)
dw = np.clip(0.25 * cd, 0.35, 2.5)
S_r = np.where(ch, Hc + dw, np.nan)
big = ch & (A >= 1.28e6)
# spread river surface 1 cell so the ribbon reaches its banks
def spread(S, m_):
    filled = np.where(np.isnan(S), -1e9, S)
    mx = ndi.grey_dilation(filled, size=(3, 3))
    out = np.where(np.isnan(S) & ndi.binary_dilation(m_, iterations=1), mx, S)
    return np.where(out < -1e8, np.nan, out)
S_big = spread(np.where(big, S_r, np.nan), big)
S_crk = spread(np.where(ch & ~big, S_r, np.nan), ch & ~big)
S_crk[~np.isnan(S_big)] = np.nan
S_big[~np.isnan(S_l)] = np.nan; S_crk[~np.isnan(S_l)] = np.nan
def mesh(S, x0c, z0c, step):
    sub = S[z0c:z0c + 256, x0c:x0c + 256]
    if step == 2: sub = sub.reshape(128, 2, 128, 2)[:, 0, :, 0] if False else np.nanmax(sub.reshape(128, 2, 128, 2), axis=(1, 3))
    m = ~np.isnan(sub)
    if not m.any(): return None
    N = sub.shape[0]; cs = C * step
    pad = np.pad(np.where(m, sub, 0.0), 1); pm = np.pad(m.astype(float), 1)
    # corner heights = mean of touching water cells
    cs_sum = pad[:-1, :-1] + pad[1:, :-1] + pad[:-1, 1:] + pad[1:, 1:]; cs_cnt = pm[:-1, :-1] + pm[1:, :-1] + pm[:-1, 1:] + pm[1:, 1:]
    corner = cs_sum / np.maximum(cs_cnt, 1)
    used = np.zeros((N + 1, N + 1), bool); jj, ii = np.nonzero(m)
    for dj in (0, 1):
        for di in (0, 1): used[jj + dj, ii + di] = True
    vid = -np.ones((N + 1, N + 1), np.int64); vj, vi = np.nonzero(used); vid[vj, vi] = np.arange(len(vj))
    X0 = O + x0c * C; Z0 = O + z0c * C
    verts = np.stack([X0 + vi * cs, corner[vj, vi], Z0 + vj * cs], 1).astype(np.float32)
    a = vid[jj, ii]; b = vid[jj, ii + 1]; c = vid[jj + 1, ii]; d = vid[jj + 1, ii + 1]
    idx = np.stack([a, b, c, b, d, c], 1).ravel().astype(np.int32)
    return verts, idx
out = open('water8k.bin', 'wb'); meta = []; tot = {}
for rz in range(8):
    for rx in range(8):
        for kind, S, step in (('lake', S_l, 2), ('river', S_big, 1), ('creek', S_crk, 1)):
            r = mesh(S, rx * 256, rz * 256, step)
            if r is None: continue
            v, ix = r
            out.write(struct.pack('<8s4i', kind.encode().ljust(8, b' '), rx - 4, rz - 4, len(v), len(ix)))
            out.write(v.tobytes()); out.write(ix.tobytes())
            tot[kind] = tot.get(kind, 0) + len(ix) // 3; meta.append((kind, rx - 4, rz - 4, len(v), len(ix) // 3))
out.close()
print('triangles by kind:', tot, ' chunks:', len(meta), ' swamp level y %.1f' % sw_lvl)
json.dump({'swamp_level_y': sw_lvl, 'chunks': meta}, open('water8k_meta.json', 'w'))
