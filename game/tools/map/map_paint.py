# Shared painting for the M maps (map helper, Oct 11, 2026).
# Turns a region's terrain data (height, painted colour, water) into an anime-painted map picture:
# toon hillshade in soft bands, thin ink contour lines, cliff ink, water with depth tint and a foam rim,
# painted tree crowns with a shadow and a light edge, rocks, and glow spots. Used by make_maps.py.
import math
import numpy as np
import cv2
from PIL import Image


def load_height(path_r16, scale, offset):
    """Godot world y for every pixel (4096 x 4096, row 0 = north)."""
    h = np.fromfile(path_r16, dtype="<u2").astype(np.float32).reshape(4096, 4096)
    return h * scale + offset


def load_rgb(path):
    im = Image.open(path)
    a = np.asarray(im)
    rgb = a[..., :3].astype(np.float32) / 255.0
    alpha = a[..., 3].astype(np.float32) / 255.0 if a.shape[-1] == 4 else None
    return rgb, alpha


def load_u8(path):
    return np.asarray(Image.open(path))


def load_u16(path):
    return np.asarray(Image.open(path)).astype(np.float32)


def down(a, n):
    """Area-average a 4096 array to n x n."""
    if a.shape[0] == n:
        return a
    return cv2.resize(a, (n, n), interpolation=cv2.INTER_AREA)


def hillshade(h, mpp, ex=1.6, light=(-0.6, 0.62, -0.5)):
    """Toon hillshade: smooth light in 4 soft bands, blended 70/30 with the smooth light."""
    gz, gx = np.gradient(h, mpp)
    nx, ny, nz = -gx * ex, np.ones_like(h), -gz * ex
    l = np.array(light, dtype=np.float32)
    l /= np.linalg.norm(l)
    inv = 1.0 / np.sqrt(nx * nx + ny * ny + nz * nz)
    dot = np.clip((nx * l[0] + ny * l[1] + nz * l[2]) * inv, 0.0, 1.0)
    flat = float(l[1])                                       # what flat ground gets
    rel = dot / max(flat, 1e-3)
    band = np.where(rel > 1.06, 1.1, np.where(rel > 0.9, 1.0, np.where(rel > 0.68, 0.84, np.where(rel > 0.4, 0.7, 0.58))))
    band = cv2.GaussianBlur(band.astype(np.float32), (0, 0), 0.9)
    return (band * 0.7 + np.clip(rel, 0.45, 1.15) * 0.3).astype(np.float32), gx, gz


def relief_ao(h, mpp, radius_m=40.0, strength=0.006):
    """Ridges a touch lighter, hollows a touch darker (local relief against a blurred copy)."""
    s = max(1.0, radius_m / mpp)
    b = cv2.GaussianBlur(h, (0, 0), s)
    return np.clip(1.0 + (h - b) * strength, 0.82, 1.12).astype(np.float32)


def contour_mask(h, step, mpp, slope, max_lines_per_px=0.7):
    """1 where a contour line of the given step crosses between this pixel and its right/down neighbour.
    Faded on slopes so steep that lines would merge into a smear."""
    c = np.floor(h / step)
    e = np.zeros(h.shape, np.float32)
    e[:, :-1] = np.maximum(e[:, :-1], (c[:, :-1] != c[:, 1:]).astype(np.float32))
    e[:-1, :] = np.maximum(e[:-1, :], (c[:-1, :] != c[1:, :]).astype(np.float32))
    lines_per_px = slope * mpp / step
    fade = np.clip(1.0 - (lines_per_px - max_lines_per_px * 0.6) / (max_lines_per_px * 0.6), 0.0, 1.0)
    return e * fade


def blend(img, colour, alpha):
    """img (H, W, 3) toward colour by alpha (H, W) or a number."""
    a = alpha[..., None] if isinstance(alpha, np.ndarray) else alpha
    return img * (1.0 - a) + np.asarray(colour, np.float32) * a


def water_paint(img, wmask, depth, shallow, deep, depth_full=8.0, ink=(0.12, 0.22, 0.36), foam=(0.86, 0.98, 1.0)):
    """Water by depth, a light foam rim just inside the shore, ink just outside, soft ripple bands."""
    w = wmask.astype(np.uint8)
    t = np.clip(depth / depth_full, 0.0, 1.0)[..., None]
    col = np.asarray(shallow, np.float32) * (1 - t) + np.asarray(deep, np.float32) * t
    # toon ripple bands that follow the depth
    rip = (np.sin(depth * 1.3) > 0.82).astype(np.float32) * 0.05
    col = col + rip[..., None]
    img = np.where(w[..., None] > 0, col, img)
    k3 = np.ones((3, 3), np.uint8)
    inner = w - cv2.erode(w, k3, iterations=2)
    outer = cv2.dilate(w, k3, iterations=1) - w
    img = blend(img, foam, inner.astype(np.float32) * 0.55)
    img = blend(img, ink, outer.astype(np.float32) * 0.8)
    return img


def to_u8(img):
    return (np.clip(img, 0.0, 1.0) * 255.0 + 0.5).astype(np.uint8)


def shade(c, f):
    return tuple(int(max(0, min(255, v * f))) for v in c)


class Painter:
    """Draws on a uint8 RGB picture with cv2 (anti-aliased). World (Godot x, z) -> picture pixels."""

    def __init__(self, img_u8, origin_xz, mpp, ss=1):
        self.a = np.ascontiguousarray(img_u8)
        self.ox, self.oz = origin_xz
        self.mpp = mpp

    def px(self, x, z):
        return ((x - self.ox) / self.mpp, (z - self.oz) / self.mpp)

    def _p(self, x, z):
        u, v = self.px(x, z)
        return (int(round(u * 16)), int(round(v * 16)))

    def r(self, metres):
        return max(1, int(round(metres / self.mpp * 16)))

    def circle(self, x, z, r_m, col, thick=-1):
        cv2.circle(self.a, self._p(x, z), self.r(r_m), col, thick if thick < 0 else max(1, thick), cv2.LINE_AA, 4)

    def poly(self, pts_xz, col, closed=True, thick=-1):
        p = np.array([self._p(x, z) for x, z in pts_xz], np.int32).reshape(-1, 1, 2)
        if thick < 0:
            cv2.fillPoly(self.a, [p], col, cv2.LINE_AA, 4)
        else:
            cv2.polylines(self.a, [p], closed, col, max(1, int(round(thick))), cv2.LINE_AA, 4)

    def line(self, pts_xz, col, width_px):
        p = np.array([self._p(x, z) for x, z in pts_xz], np.int32).reshape(-1, 1, 2)
        cv2.polylines(self.a, [p], False, col, max(1, int(round(width_px))), cv2.LINE_AA, 4)

    def crown(self, x, z, r_m, col, light=None, shadow_k=0.55):
        """A painted tree crown: soft drop shadow to the south-east, the crown, a lit crescent to the north-west."""
        r_m = max(r_m, self.mpp * 0.8)
        off = r_m * 0.35
        self.circle(x + off, z + off, r_m * 1.02, shade(col, shadow_k))
        if r_m / self.mpp >= 4.0:
            # big crowns up close: a ring of leaf lobes round a centre, outlined, lit from the north-west
            k = int(x * 7.3 + z * 3.1)
            lobes = [(x + math.cos(a) * r_m * 0.52, z + math.sin(a) * r_m * 0.52) for a in [(i / 6.0) * math.tau + k * 0.37 for i in range(6)]]
            for lx, lz in lobes:
                cv2.circle(self.a, self._p(lx, lz), self.r(r_m * 0.5), shade(col, 0.5), 2, cv2.LINE_AA, 4)
            for lx, lz in lobes:
                self.circle(lx, lz, r_m * 0.47, col)
            self.circle(x, z, r_m * 0.55, col)
            for lx, lz in lobes:
                if (lx - x) + (lz - z) < 0:
                    self.circle(lx - r_m * 0.08, lz - r_m * 0.08, r_m * 0.26, shade(col, 1.3))
            self.circle(x - r_m * 0.12, z - r_m * 0.12, r_m * 0.25, shade(col, 1.18))
            return
        self.circle(x, z, r_m, col)
        lc = light or shade(col, 1.3)
        self.circle(x - r_m * 0.28, z - r_m * 0.28, r_m * 0.48, lc)

    def rock(self, x, z, r_m, col=(150, 150, 165)):
        r_m = max(r_m, self.mpp * 0.7)
        pts = []
        for k in range(6):
            a = k / 6 * math.tau + (x * 0.37 + z * 0.11)
            rr = r_m * (0.75 + 0.25 * math.sin(k * 2.1 + x))
            pts.append((x + math.cos(a) * rr, z + math.sin(a) * rr))
        self.poly([(px_ + r_m * 0.3, pz + r_m * 0.3) for px_, pz in pts], shade(col, 0.5))
        self.poly(pts, col)
        self.poly(pts[3:5] + [(x, z)], shade(col, 1.25))


def glow_layer(n, pts, origin_xz, mpp, col, radius_m, strength=1.0):
    """Additive glow spots (crystals, mushrooms, glowing plants): returns a float (n, n, 3) to add."""
    g = np.zeros((n, n), np.float32)
    ox, oz = origin_xz
    for x, z, s in pts:
        u = int((x - ox) / mpp)
        v = int((z - oz) / mpp)
        if 0 <= u < n and 0 <= v < n:
            g[v, u] += s
    sig = max(0.8, radius_m / mpp)
    g = cv2.GaussianBlur(g, (0, 0), sig) * (sig * sig * 2.5)
    g = np.clip(g * strength, 0.0, 1.0)
    return g[..., None] * np.asarray(col, np.float32)[None, None, :]


def screen(img, add):
    """Screen blend: glows brighten without blowing out."""
    return 1.0 - (1.0 - img) * (1.0 - np.clip(add, 0.0, 1.0))


def scatter_points(density_u8, cell_m, rng, per_cell_max, jitter=1.0):
    """Points from a density map (0..255 per cell of cell_m metres), region coordinates (x, z) from -2048."""
    d = density_u8.astype(np.float32) / 255.0
    n = d.shape[0]
    pts = []
    want = d * per_cell_max
    cnt = np.floor(want + rng.random(d.shape)).astype(np.int32)
    ys, xs = np.nonzero(cnt)
    for y, x in zip(ys, xs):
        for _ in range(cnt[y, x]):
            pts.append(((x + rng.random() * jitter) * cell_m - 2048.0, (y + rng.random() * jitter) * cell_m - 2048.0, d[y, x]))
    return pts
