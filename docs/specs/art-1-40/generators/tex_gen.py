"""Art track 1-40: shared tileable textures (system Python, numpy + PIL).
Neutral, light-valued colour maps so a glTF baseColorFactor can tint them per material band
(PLAYBOOK 16: master material + tint). All maps 256 px, tileable (FFT noise is periodic).
Usage: python -I tex_gen.py <out_dir>
"""
import sys, os
import numpy as np
from PIL import Image

N = 256
OUT = sys.argv[1]
os.makedirs(OUT, exist_ok=True)


def fnoise(seed, beta=2.0, n=N):
    """Periodic 1/f^beta noise in 0..1."""
    rng = np.random.default_rng(seed)
    w = rng.normal(size=(n, n)) + 1j * rng.normal(size=(n, n))
    fx = np.fft.fftfreq(n)[:, None]; fy = np.fft.fftfreq(n)[None, :]
    f = np.sqrt(fx * fx + fy * fy); f[0, 0] = 1
    img = np.real(np.fft.ifft2(w / f ** (beta / 2)))
    img -= img.min(); img /= img.max()
    return img


def cells(seed, count=40, n=N):
    """Periodic Worley distance (F2-F1 edge) in 0..1."""
    rng = np.random.default_rng(seed)
    pts = rng.random((count, 2)) * n
    yy, xx = np.mgrid[0:n, 0:n]
    d = np.full((n, n, 2), 1e9)
    for p in pts:
        for ox in (-n, 0, n):
            for oy in (-n, 0, n):
                dd = np.hypot(xx - p[0] - ox, yy - p[1] - oy)
                m1 = dd < d[..., 0]
                d[..., 1] = np.where(m1, d[..., 0], np.minimum(d[..., 1], dd))
                d[..., 0] = np.where(m1, dd, d[..., 0])
    e = d[..., 1] - d[..., 0]
    return np.clip(e / e.max(), 0, 1), d[..., 0] / d[..., 0].max()


def normal_from_height(h, strength=4.0):
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * strength
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * strength
    nz = np.ones_like(h)
    l = np.sqrt(gx * gx + gy * gy + nz * nz)
    nrm = np.stack([-gx / l, gy / l, nz / l], -1)  # OpenGL-style (+Y up), as glTF expects
    return ((nrm * 0.5 + 0.5) * 255).astype(np.uint8)


def save_rgb(name, rgb):
    Image.fromarray(np.clip(rgb * 255, 0, 255).astype(np.uint8), "RGB").save(os.path.join(OUT, name + ".png"))


def save_n(name, h, s=4.0):
    Image.fromarray(normal_from_height(h, s), "RGB").save(os.path.join(OUT, name + ".png"))


def tint(v, lo, hi):
    lo = np.array(lo); hi = np.array(hi)
    return lo + (hi - lo) * v[..., None]


# --- stone: layered rock, soft cracks (painterly value grouping, not photo noise)
edge, _ = cells(11, 28)
big = fnoise(12, 2.6); fine = fnoise(13, 1.4)
crack = np.clip(1 - edge * 9, 0, 1)
h = big * 0.6 + fine * 0.15 - crack * 0.35
v = np.clip(0.55 + (big - 0.5) * 0.7 + (fine - 0.5) * 0.15 - crack * 0.35, 0, 1)
v = np.round(v * 6) / 6 * 0.6 + v * 0.4  # gentle posterise for the anime read
save_rgb("T_Stone_D", tint(v, (0.42, 0.41, 0.40), (0.93, 0.92, 0.89)))
save_n("T_Stone_N", h, 5)

# --- ore matrix: darker rock with crystalline flecks (vein colour comes from a second material)
big = fnoise(21, 2.4); fl = fnoise(22, 0.6)
v = np.clip(0.45 + (big - 0.5) * 0.8, 0, 1)
v = np.where(fl > 0.9, np.minimum(v + 0.25, 0.9), v)
save_rgb("T_Ore_D", tint(v, (0.30, 0.29, 0.30), (0.88, 0.86, 0.84)))
save_n("T_Ore_N", big * 0.8 - crack * 0.2, 5)

# --- metal: hammered stock (dents) + faint brushed direction
_, dist = cells(31, 60)
dent = dist ** 0.7
br = fnoise(32, 1.0)
br = (br + np.roll(br, 3, 1) + np.roll(br, 6, 1) + np.roll(br, 9, 1)) / 4
v = np.clip(0.78 + (dent - 0.5) * 0.25 + (br - 0.5) * 0.15, 0, 1)
save_rgb("T_Metal_D", tint(v, (0.55, 0.55, 0.56), (1.0, 1.0, 1.0)))
save_n("T_Metal_N", dent * 0.6 + br * 0.1, 3)
# roughness-ish mask packed as ORM (R=AO 1, G=rough, B=metal 1)
rough = np.clip(0.35 + (br - 0.5) * 0.3 + (1 - dent) * 0.15, 0, 1)
orm = np.stack([np.ones_like(rough), rough, np.ones_like(rough)], -1)
save_rgb("T_Metal_ORM", orm)

# --- crystal: soft internal clouds + bright facet glints
cl = fnoise(41, 2.2); e, _ = cells(42, 14)
v = np.clip(0.65 + (cl - 0.5) * 0.5 + np.clip(1 - e * 14, 0, 1) * 0.35, 0, 1)
save_rgb("T_Crystal_D", tint(v, (0.55, 0.6, 0.65), (1.0, 1.0, 1.0)))

# --- cloth: plain weave
yy, xx = np.mgrid[0:N, 0:N]
period = 8
wx = 0.5 + 0.5 * np.sin(xx / period * 2 * np.pi); wy = 0.5 + 0.5 * np.sin(yy / period * 2 * np.pi)
chk = ((xx // period + yy // period) % 2).astype(float)
weave = np.where(chk > 0, wx, wy)
slub = fnoise(51, 1.8)
v = np.clip(0.72 + (weave - 0.5) * 0.22 + (slub - 0.5) * 0.25, 0, 1)
save_rgb("T_Cloth_D", tint(v, (0.6, 0.58, 0.55), (1.0, 0.99, 0.96)))
save_n("T_Cloth_N", weave * 0.5, 2)

# --- leather: pebbled grain + creases
_, dl = cells(61, 220)
cr = fnoise(62, 2.8)
v = np.clip(0.7 + (dl - 0.5) * 0.2 + (cr - 0.5) * 0.35, 0, 1)
save_rgb("T_Leather_D", tint(v, (0.55, 0.5, 0.46), (1.0, 0.97, 0.93)))
save_n("T_Leather_N", dl * 0.4 + cr * 0.4, 3)

# --- ceramic / fired clay: speckles + soft mottling
mot = fnoise(71, 2.5); sp = fnoise(72, 0.2)
v = np.clip(0.78 + (mot - 0.5) * 0.3, 0, 1)
v = np.where(sp > 0.86, v * 0.55, v)
save_rgb("T_Ceramic_D", tint(v, (0.6, 0.56, 0.52), (1.0, 0.98, 0.95)))
save_n("T_Ceramic_N", mot * 0.5 + (sp > 0.86) * 0.1, 2)

# --- fur / hide strands (directional)
st = fnoise(81, 1.2)
st = sum(np.roll(st, k, 0) for k in range(0, 24, 3)) / 8
v = np.clip(0.7 + (st - 0.5) * 0.9, 0, 1)
save_rgb("T_Fur_D", tint(v, (0.5, 0.46, 0.42), (1.0, 0.97, 0.92)))
save_n("T_Fur_N", st, 6)

# --- food / organic soft (stew, produce flesh): mottled warm-neutral
fo = fnoise(91, 2.0); fo2 = fnoise(92, 0.9)
v = np.clip(0.72 + (fo - 0.5) * 0.4 + (fo2 - 0.5) * 0.15, 0, 1)
save_rgb("T_Organic_D", tint(v, (0.62, 0.6, 0.56), (1.0, 1.0, 0.97)))

# --- Anima vein emission: branching teal lines on black (canon: branching veins, not straight neon)
rng = np.random.default_rng(101)
em = np.zeros((N, N))
def branch(x, y, ang, length, width, depth):
    for i in range(int(length)):
        ang += rng.normal(0, 0.12)
        x = (x + np.cos(ang)) % N; y = (y + np.sin(ang)) % N
        r = max(0.6, width * (1 - i / length))
        xi, yi = int(x), int(y)
        for dx in range(-2, 3):
            for dy in range(-2, 3):
                d = np.hypot(dx, dy)
                if d <= r + 0.5:
                    em[(yi + dy) % N, (xi + dx) % N] = max(em[(yi + dy) % N, (xi + dx) % N], 1 - d / (r + 1.5))
        if depth > 0 and rng.random() < 0.012:
            branch(x, y, ang + rng.choice([-1, 1]) * rng.uniform(0.5, 1.0), length * 0.5, width * 0.7, depth - 1)
for k in range(3):
    branch(rng.random() * N, rng.random() * N, rng.random() * 6.28, 150, 1.6, 2)
glow = np.stack([em * 0.15, em * 0.95, em * 0.85], -1)
save_rgb("T_AnimaVein_E", glow)

# --- light bark (Thaelun-style pale fibrous bark; tint per timber) : vertical fibre streaks
bk = fnoise(111, 1.6)
bk = sum(np.roll(bk, k, 0) for k in range(0, 40, 4)) / 10
pl = fnoise(112, 2.6)
v = np.clip(0.72 + (bk - 0.5) * 0.9 + (pl - 0.5) * 0.25, 0, 1)
save_rgb("T_BarkLight_D", tint(v, (0.5, 0.47, 0.43), (1.0, 0.98, 0.94)))
save_n("T_BarkLight_N", bk * 0.8 + pl * 0.2, 6)

# --- planed wood grain (boards, furniture): long grain lines with soft waver
yy, xx = np.mgrid[0:N, 0:N]
wav = fnoise(121, 2.8)
g = 0.5 + 0.5 * np.sin((xx + wav * 40) / N * 2 * np.pi * 9)
g2 = fnoise(122, 1.2)
v = np.clip(0.74 + (g - 0.5) * 0.28 + (g2 - 0.5) * 0.12, 0, 1)
save_rgb("T_WoodGrain_D", tint(v, (0.55, 0.5, 0.45), (1.0, 0.97, 0.92)))
save_n("T_WoodGrain_N", g * 0.4, 2)

# --- end grain rings (log caps) - centred, not tiled
r = np.hypot(xx - N / 2, yy - N / 2) / (N / 2)
rw = fnoise(131, 2.5)
rings = 0.5 + 0.5 * np.sin((r + rw * 0.08) * 2 * np.pi * 7)
v = np.clip(0.78 + (rings - 0.5) * 0.3 - np.clip(r - 0.9, 0, 1) * 3, 0, 1)
save_rgb("T_EndGrain_D", tint(v, (0.55, 0.48, 0.4), (1.0, 0.96, 0.88)))
print("TEX_DONE")
