"""Land v2 terrain: bedrock relief from a seeded tectonic setting, then the ice-age story on top.

`make_terrain(spec, lat_deg)` runs these steps. Each draws from its own named random stream
(`rng(spec, "terrain")` for the setting roll, `rng(spec, "terrain/<stage>")` for the rest), so adding a
rule later never shifts what an earlier stage made.

1. Setting. The tectonic setting is drawn from the real shares of continental crust (69% shield and
   platform, 15% fold belts, 9% extended crust, 6% volcanic arcs, 1% rifts; Christensen & Mooney 1995).
   With some chance a second, neighbouring province meets it across the map (a mountain front beside
   its foreland plain, a rift beside a shield, ...).
2. Bedrock relief. Each province gets a base height (fold belts by Airy isostasy from sourced crustal
   thickness), a self-affine fractal texture with the measured spectral slope of real topography
   (S(k) ~ k^-2 along a profile), fold-belt ridges along strike, rift grabens with uplifted shoulders, or
   tilted fault blocks. Lowlands get a measured regional tilt toward their outlet and a measured
   place-to-place spread of relief. A coast lies within reach only with the sourced chance, at a
   distance drawn over that reach (the map centre is land). Heights are raised by the sourced start-era
   sea-level fall. Rivers then cut the land with the stream-power law: flat valley floors sized by the
   sourced valley-width law, a terrace, lowland sides opened to the measured gentle slope. In a
   sedimentary platform, resistant beds (sourced sandstone+carbonate share) hold up benches, mesas and
   cuesta scarps. Unglaciated hollows outside rift basins fill with alluvium. Relief is matched to the
   province targets (platform targets measured on real DEMs).
3. Volcanic cones, only in a volcanic province, with sourced composite-volcano sizes and spacing.
4. Ice history 19.5 to 12 ka. Whether this latitude lay under an ice sheet at the LGM, and whether ice
   was still there at 12 ka, follows a rule over latitude computed from ice-sheet reconstructions (Ray &
   Adams 2001 LGM map, shrunk to the Dalton 2020 12 ka area). The margin retreats at sourced rates,
   ice has a Nye (parabolic) profile, the ground sinks under the load and rebounds with a sourced delay,
   and water ponds against the ice as proglacial lakes, whose outlets cut spillway trenches.
5. Deglaciated landforms: till drape, flattened lake floors, spillways, dead-ice hummocks with kettles,
   outwash plains with dunes, and deltas.
6. Ice still present at the start: an ice sheet (if the rule says so) and mountain glaciers above a
   snowline from a sourced temperature rule.

Heights are metres above the sea level of the start era. `height` is the ground (bedrock or sediment)
surface; where there is ice, the ice surface is `height + ice_thickness`. Every hand-set number is read
from land/ledger.py (block land/ledger_terrain.py).
"""
from __future__ import annotations

import math
from dataclasses import dataclass, field

import numpy as np
from numba import njit
from scipy import fft as sfft
from scipy import ndimage as ndi

from land.config import WorldSpec, coords, rng
from land.ledger import get

# Unit conversions (not tunable numbers).
M_PER_KM = 1000.0
M_PER_DEG_LAT = 111_195.0          # metres per degree of latitude on a 6,371 km sphere
YR_PER_KA = 1000.0
KM2_PER_M2 = 1e-6

# Numerical resolution of lookup tables and report lists (not physical quantities).
_TABLE_STEPS = 2001          # time samples of the retreat-progress curve
_LAT_TABLE_STEPS = 9001      # 0.01-degree latitude samples for margin search
_POLYLINE_MAX_POINTS = 200   # vertices kept per spillway polyline in the setting report
_LIST_MAX = 50               # glaciers listed individually in the setting report

# Class codes (the contract's integer maps).
TECTONIC_NAMES = ("shield", "platform", "orogen", "volcanic", "rift")
SHIELD, PLATFORM, OROGEN, VOLCANIC, RIFT = range(5)
GLACIAL_NAMES = ("none", "till_plain", "dead_ice_moraine", "glacial_lake_floor", "spillway",
                 "outwash_dunes", "ice")
G_NONE, G_TILL, G_DEADICE, G_LAKE, G_SPILLWAY, G_OUTWASH, G_ICE = range(7)


@dataclass
class Terrain:
    """The land surface and its story.

    height         float32 (N, N): ground surface in m above start-era sea level (sea where < 0 and
                   joined to the open sea, see setting["sea"]).
    tectonic       uint8 (N, N): 0 shield, 1 platform/plain, 2 fold mountains, 3 volcanic, 4 rift.
    glacial        uint8 (N, N): 0 none, 1 till plain, 2 dead-ice moraine, 3 glacial-lake floor,
                   4 meltwater spillway, 5 outwash/dunes/delta sand, 6 ice (sheet or glacier).
    ice_thickness  float32 (N, N): m of ice on top of `height` (0 where none).
    setting        dict: the rolled tectonic and glacial story (plain values, lists and a few arrays).
    """
    height: np.ndarray
    tectonic: np.ndarray
    glacial: np.ndarray
    ice_thickness: np.ndarray
    setting: dict = field(default_factory=dict)


# =====================================================================================================
# Small numeric helpers
# =====================================================================================================

def _gen(spec: WorldSpec, stage: str) -> np.random.Generator:
    """Random stream for one stage of terrain building."""
    return rng(spec, "terrain" if stage == "setting" else f"terrain/{stage}")


def _down(a: np.ndarray, f: int) -> np.ndarray:
    """Block-average an (n, n) array onto a grid f times coarser (edges padded)."""
    a = np.asarray(a, dtype=np.float64)
    if f == 1:
        return a.copy()
    p0, p1 = (-a.shape[0]) % f, (-a.shape[1]) % f
    if p0 or p1:
        a = np.pad(a, ((0, p0), (0, p1)), mode="edge")
    return a.reshape(a.shape[0] // f, f, a.shape[1] // f, f).mean(axis=(1, 3))


def _up(a: np.ndarray, f: int, n: int, order: int = 3) -> np.ndarray:
    """Resample a coarse grid back onto the (n, n) fine grid, cell areas aligned."""
    if f == 1:
        return np.asarray(a, dtype=np.float32)[:n, :n].copy()
    out = ndi.zoom(np.asarray(a, dtype=np.float64), f, order=order, grid_mode=True, mode="nearest")
    return out[:n, :n].astype(np.float32)


def _spectral(gen, n, cell, beta, lam_short=None, lam_long=None, angle=0.0, aniso=1.0, rollover=None):
    """Zero-mean, unit-s.d. random surface with radial power spectrum ~ k^-beta (FFT synthesis).

    rollover=(wavelength, beta_short) makes the spectrum steepen to k^-beta_short below that
    wavelength, as measured on real landscapes (smooth hillslopes below the valley scale).

    Built on a grid ~15% larger than the map and cropped, so the map edges do not wrap into each
    other. lam_short damps wavelengths shorter than it, lam_long removes wavelengths longer than it.
    aniso > 1 stretches features along the direction `angle` (radians from east toward south).
    """
    m = sfft.next_fast_len(int(n * (1.0 + get("terrain.fft_pad"))) + 4, real=True)
    ky = sfft.fftfreq(m, d=cell).astype(np.float32)[:, None]
    kx = sfft.rfftfreq(m, d=cell).astype(np.float32)[None, :]
    if aniso != 1.0:
        c, s = math.cos(angle), math.sin(angle)
        u = kx * c + ky * s
        v = -kx * s + ky * c
        k = np.sqrt((u * aniso) ** 2 + v ** 2)
    else:
        k = np.sqrt(kx ** 2 + ky ** 2)
    k[0, 0] = 1.0
    amp = k ** np.float32(-beta / 2.0)
    if rollover:
        kr = np.float32(1.0 / rollover[0])
        amp *= (1.0 + (k / kr) ** 2) ** np.float32(-(rollover[1] - beta) / 4.0)
    if lam_short:
        amp *= np.exp(-(k * np.float32(lam_short)) ** 2)
    if lam_long:
        amp *= 1.0 - np.exp(-(k * np.float32(lam_long)) ** 2)
    amp[0, 0] = 0.0
    re = gen.standard_normal(k.shape, dtype=np.float32)
    im = gen.standard_normal(k.shape, dtype=np.float32)
    spec = amp * re + 1j * (amp * im)
    f = sfft.irfft2(spec, s=(m, m), workers=-1)[:n, :n]
    f = f - f.mean()
    sd = f.std()
    return (f / sd if sd > 0 else f).astype(np.float32)


def _smoothstep(x):
    x = np.clip(x, 0.0, 1.0)
    return x * x * (3.0 - 2.0 * x)


def _local_relief(h: np.ndarray, cell: float) -> np.ndarray:
    """Montgomery & Brandon local relief: max minus min in a ~10 km window (equal-area square)."""
    size = max(3, int(round(get("terrain.relief_window_m") / cell)) | 1)
    return ndi.maximum_filter(h, size=size, mode="nearest") - ndi.minimum_filter(h, size=size, mode="nearest")


def _mountain_mask(h, cell, fe, n):
    """Ground in the Hammond 'mountain' local-relief class. The square max-min window is smoothed over half
    its width so the class boundary is not a staircase of window squares."""
    rz = _local_relief(_down(h, fe), cell * fe)
    w = get("terrain.relief_window_m") / (cell * fe)
    rz = ndi.gaussian_filter(rz, w / 2.0, mode="nearest")
    return _up(rz, fe, n, order=1) >= get("terrain.relief_hammond_mountain_m")


def _cap_slope(h, cell, s, mask):
    """Lower ground so that nowhere inside `mask` stands more than s x distance above a neighbour (min-plus
    cone erosion with an 8-neighbour chamfer). Valley floors stay; sides open out to slope s."""
    d = (np.hypot(*np.meshgrid([-1.0, 0.0, 1.0], [-1.0, 0.0, 1.0])) * cell * s).astype(np.float32)
    out = h.astype(np.float32).copy()
    for _ in range(int(get("terrain.cap_slope_max_iter"))):
        nxt = np.minimum(out, ndi.grey_erosion(out, structure=-d, mode="nearest"))
        nxt = np.where(mask, nxt, out)
        if np.array_equal(nxt, out):
            break
        out = nxt
    return out


def _slope(h: np.ndarray, cell: float) -> np.ndarray:
    gz, gx = np.gradient(h.astype(np.float32), cell)
    return np.sqrt(gx * gx + gz * gz)


def _u(gen, key):
    lo, hi = get(key)
    return float(gen.uniform(lo, hi))


# =====================================================================================================
# numba kernels: priority-flood fill, steepest-descent receivers, implicit stream-power erosion
# =====================================================================================================

@njit(cache=True)
def _heap_push(keys, vals, size, k, v):
    i = size
    keys[i] = k
    vals[i] = v
    while i > 0:
        p = (i - 1) >> 1
        if keys[p] <= keys[i]:
            break
        keys[p], keys[i] = keys[i], keys[p]
        vals[p], vals[i] = vals[i], vals[p]
        i = p
    return size + 1


@njit(cache=True)
def _heap_pop(keys, vals, size):
    v = vals[0]
    size -= 1
    keys[0] = keys[size]
    vals[0] = vals[size]
    i = 0
    while True:
        lft = 2 * i + 1
        if lft >= size:
            break
        c = lft
        if lft + 1 < size and keys[lft + 1] < keys[lft]:
            c = lft + 1
        if keys[i] <= keys[c]:
            break
        keys[c], keys[i] = keys[i], keys[c]
        vals[c], vals[i] = vals[i], vals[c]
        i = c
    return v, size


@njit(cache=True)
def _priority_flood(h, outlet, n0, n1, eps, rand=False):
    """Fill every depression so water can drain to an outlet cell (Barnes et al. 2014, +epsilon).

    h: flat float64 heights; +inf marks walls (ice) that water cannot enter. outlet: flat bool seeds
    (map edges, sea). Returns the filled surface (cells never reached keep their height). With
    rand=True the tiny slope laid across filled flats is random (eps x U(0,2)), so routes across a
    filled basin grow like an invasion-percolation tree instead of grid-straight lines.
    """
    N = n0 * n1
    f = h.copy()
    closed = np.zeros(N, np.bool_)
    keys = np.empty(N, np.float64)
    vals = np.empty(N, np.int64)
    size = 0
    for i in range(N):
        if outlet[i] and np.isfinite(h[i]):
            closed[i] = True
            size = _heap_push(keys, vals, size, f[i], i)
    while size > 0:
        c, size = _heap_pop(keys, vals, size)
        r = c // n1
        q = c - r * n1
        for dr in range(-1, 2):
            rr = r + dr
            if rr < 0 or rr >= n0:
                continue
            for dq in range(-1, 2):
                if dr == 0 and dq == 0:
                    continue
                qq = q + dq
                if qq < 0 or qq >= n1:
                    continue
                j = rr * n1 + qq
                if closed[j] or not np.isfinite(h[j]):
                    continue
                closed[j] = True
                fj = f[c] + (eps * 2.0 * np.random.random() if rand else eps)
                if h[j] > fj:
                    fj = h[j]
                f[j] = fj
                size = _heap_push(keys, vals, size, fj, j)
    return f


@njit(cache=True)
def _receivers(f, outlet, n0, n1, cell):
    """Steepest-descent (D8) receiver of every cell on a filled surface, and the distance to it."""
    N = n0 * n1
    rec = np.arange(N)
    dist = np.full(N, cell)
    diag = cell * math.sqrt(2.0)
    for c in range(N):
        if outlet[c] or not np.isfinite(f[c]):
            continue
        r = c // n1
        q = c - r * n1
        best = 0.0
        bj = c
        bd = cell
        for dr in range(-1, 2):
            rr = r + dr
            if rr < 0 or rr >= n0:
                continue
            for dq in range(-1, 2):
                if dr == 0 and dq == 0:
                    continue
                qq = q + dq
                if qq < 0 or qq >= n1:
                    continue
                j = rr * n1 + qq
                if not np.isfinite(f[j]):
                    continue
                d = diag if (dr != 0 and dq != 0) else cell
                s = (f[c] - f[j]) / d
                if s > best:
                    best = s
                    bj = j
                    bd = d
        rec[c] = bj
        dist[c] = bd
    return rec, dist


@njit(cache=True)
def _nb_seed(seed):
    np.random.seed(seed)


@njit(cache=True)
def _receivers_jitter(f, outlet, n0, n1, cell, jit):
    """Steepest descent with each candidate slope scaled by (1 + jit x uniform) so flow paths do not
    lock onto the 8 grid directions (removes D8 straight-line artefacts)."""
    N = n0 * n1
    rec = np.arange(N)
    dist = np.full(N, cell)
    diag = cell * math.sqrt(2.0)
    for c in range(N):
        if outlet[c]:
            continue
        r = c // n1
        q = c - r * n1
        best = 0.0
        bj = c
        bd = cell
        for dr in range(-1, 2):
            rr = r + dr
            if rr < 0 or rr >= n0:
                continue
            for dq in range(-1, 2):
                if dr == 0 and dq == 0:
                    continue
                qq = q + dq
                if qq < 0 or qq >= n1:
                    continue
                j = rr * n1 + qq
                d = diag if (dr != 0 and dq != 0) else cell
                sl = (f[c] - f[j]) / d
                if sl > 0.0:
                    sl *= 1.0 + jit * np.random.random()
                    if sl > best:
                        best = sl
                        bj = j
                        bd = d
        rec[c] = bj
        dist[c] = bd
    return rec, dist


@njit(cache=True)
def _diffuse(h, n0, n1, kappa, fixed):
    """One explicit hillslope-creep step (linear diffusion, weight kappa per step)."""
    out = h.copy()
    for r in range(1, n0 - 1):
        for q in range(1, n1 - 1):
            c = r * n1 + q
            if fixed[c]:
                continue
            lap = h[c - 1] + h[c + 1] + h[c - n1] + h[c + n1] - 4.0 * h[c]
            out[c] = h[c] + kappa * lap
    return out


@njit(cache=True)
def _spl_step(h, order, rec, dist, cell_area, kdt, theta):
    """One implicit stream-power step (Braun & Willett 2013) with n = 1: dh/dt = -K A^m S."""
    N = h.size
    area = np.full(N, cell_area)
    for idx in range(N - 1, -1, -1):
        i = order[idx]
        r = rec[i]
        if r != i:
            area[r] += area[i]
    for idx in range(N):
        i = order[idx]
        r = rec[i]
        if r != i and h[i] > h[r]:
            F = kdt * area[i] ** theta / dist[i]
            h[i] = (h[i] + F * h[r]) / (1.0 + F)


@njit(cache=True)
def _stamp_bowls(h, rows, cols, rad, depth):
    """Press bowl-shaped hollows (kettles) into h: depth x (1 - (r/R)^2) inside radius R (cells)."""
    n0, n1 = h.shape
    for k in range(rows.size):
        R = rad[k]
        Ri = int(R) + 1
        for dr in range(-Ri, Ri + 1):
            rr = rows[k] + dr
            if rr < 0 or rr >= n0:
                continue
            for dc in range(-Ri, Ri + 1):
                cc = cols[k] + dc
                if cc < 0 or cc >= n1:
                    continue
                d2 = (dr * dr + dc * dc) / (R * R)
                if d2 < 1.0:
                    h[rr, cc] -= depth[k] * (1.0 - d2)


def _fill(h, outlet, eps=None):
    n0, n1 = h.shape
    e = get("terrain.fill_epsilon_m") if eps is None else eps
    return _priority_flood(np.ascontiguousarray(h, dtype=np.float64).ravel(),
                           np.ascontiguousarray(outlet).ravel(), n0, n1, e).reshape(n0, n1)


def _edge_mask(shape):
    m = np.zeros(shape, bool)
    m[0, :] = m[-1, :] = m[:, 0] = m[:, -1] = True
    return m


# =====================================================================================================
# 1. Tectonic setting
# =====================================================================================================

def _setting_shares():
    """Global shares of the five classes (Christensen & Mooney 1995, shield/platform split ESTIMATE)."""
    sp = get("terrain.share_shield_and_platform")
    fs = get("terrain.shield_fraction_of_craton")
    s = np.array([sp * fs, sp * (1.0 - fs), get("terrain.share_orogen"), get("terrain.share_arc"),
                  get("terrain.share_extended") + get("terrain.share_rift")])
    return s / s.sum()


def _summary_line(st: dict) -> str:
    """One plain-English line describing the rolled tectonic and glacial story (for logs and summaries)."""
    parts = [st["primary"].replace("_", " ")]
    rest = [r for r in dict.fromkeys(st.get("regions") or [st["primary"], st.get("secondary")]) if r and r != st["primary"]]
    if rest:
        parts[0] += " beside " + " and ".join(r.replace("_", " ") for r in rest)
    if "orogen" in (st["primary"], st.get("secondary")):
        parts.append("active mountain belt" if st.get("orogen_active") else "old worn mountain belt")
    if st.get("rift"):
        parts.append(st["rift"]["style"].replace("_", " "))
    if st.get("volcanoes"):
        parts.append(f"{len(st['volcanoes'])} volcanoes")
    parts.append("coast" if st.get("coast") else "inland")
    if st.get("strata"):
        parts.append("layered beds dipping %.1f m/km" % st["strata"]["dip_m_per_km"])
    if st.get("ice_sheet_present"):
        parts.append("ice sheet on the map")
    elif "glacial_share" in st.get("stats", {}) and sum(v for k, v in st["stats"]["glacial_share"].items()
                                                       if k != GLACIAL_NAMES[0]) > 0:
        parts.append("recently glaciated")
    else:
        parts.append("unglaciated")
    parts.append(f"lat {st.get('lat_deg', float('nan')):.1f}")
    return ", ".join(parts)


def _roll_setting(gen) -> dict:
    """Draw the provinces on the map from real frequencies; rules decide which neighbours are allowed.

    How many provinces a 220 km window crosses comes from the mean province size (USGS world geologic
    provinces) through Miles' formula for a window laid on a random patchwork (terrain.provinces_mean). The
    first province is drawn by global share; each further one is a permitted neighbour of a province already
    on the map, drawn by share. Two regions of the same class can both appear (two separate basins)."""
    shares = _setting_shares()
    primary = int(gen.choice(5, p=shares))
    lam = get("terrain.provinces_mean") - 1.0
    k = 1 + min(int(get("terrain.provinces_max")) - 1, int(gen.poisson(lam)))
    seq = [TECTONIC_NAMES[primary]]
    rules = get("terrain.neighbour_rules")
    for _ in range(k - 1):
        base = seq[int(gen.integers(0, len(seq)))]
        nb = [TECTONIC_NAMES.index(x) for x in rules[base]]
        p = shares[nb] / shares[nb].sum()
        seq.append(TECTONIC_NAMES[int(nb[int(gen.choice(len(nb), p=p))])])
    distinct = list(dict.fromkeys(seq))
    out = {"primary": seq[0], "secondary": distinct[1] if len(distinct) > 1 else None, "regions": seq,
           "shares_used": dict(zip(TECTONIC_NAMES, shares.round(4).tolist()))}
    rift_share = get("terrain.share_rift") / (get("terrain.share_rift") + get("terrain.share_extended"))
    out["rift_style"] = "narrow_rift" if gen.random() < rift_share else "basin_and_range"
    out["orogen_active"] = bool(gen.random() < get("terrain.p_orogen_active"))
    return out


# =====================================================================================================
# 2. Bedrock relief
# =====================================================================================================

def _province_weights(spec, st, X, Z, gen, warp_c, fc):
    """Per-province blend weights (sum 1) and the boundary geometry.

    Each region gets a seed point inside the map; a cell belongs to its nearest seed (a Voronoi patchwork, the
    standard random-tessellation model), with the distances bent by a low-frequency warp so borders curve, and
    a soft blend across each border (terrain.front_width_m). Regions of the same class share one weight map.
    st["boundary"] records the border between the first region and its largest neighbour (its normal points
    from the first region toward that neighbour), which later steps use as the regional strike."""
    n = spec.N
    seq = st.get("regions") or ([st["primary"]] + ([st["secondary"]] if st.get("secondary") else []))
    if len(seq) == 1:
        st["boundary"] = None
        return {seq[0]: np.ones((n, n), np.float32)}
    h = spec.half_m
    pts = gen.uniform(-h, h, size=(len(seq), 2))
    warp = get("terrain.front_warp_m") * _up(warp_c[0], fc, n)
    warp2 = get("terrain.front_warp_m") * _up(warp_c[1], fc, n)
    lo, hi = get("terrain.front_width_factor")
    breadth = lo + (hi - lo) * (1.0 + np.tanh(_up(warp_c[2], fc, n))) / 2.0
    t = get("terrain.front_width_m") * breadth / 4.0
    logits = np.empty((len(seq), n, n), np.float32)
    for i, (px, pz) in enumerate(pts):
        logits[i] = -np.hypot(X + warp - px, Z + warp2 - pz) / t
    logits -= logits.max(axis=0, keepdims=True)
    np.exp(logits, out=logits)
    logits /= logits.sum(axis=0, keepdims=True)
    W = {}
    for i, name in enumerate(seq):
        W[name] = W.get(name, 0.0) + logits[i]
    W = {k: v.astype(np.float32) for k, v in W.items()}
    order = [k for k in dict.fromkeys(seq)]
    st["regions_share"] = {k: round(float(W[k].mean()), 3) for k in order}
    # the first region's largest neighbour of another class sets the regional strike
    others = [i for i, nm in enumerate(seq) if nm != seq[0]]
    if not others:
        st["boundary"] = None
        return W
    j = max(others, key=lambda i: float(logits[i].mean()))
    dx, dz = pts[j] - pts[0]
    theta = math.atan2(dz, dx)
    mid = 0.5 * (pts[0] + pts[j])
    st["boundary"] = {"normal_deg": math.degrees(theta), "offset_m": float(mid[0] * math.cos(theta) + mid[1] * math.sin(theta)),
                      "note": "border between the first region and its largest neighbour; normal points toward the neighbour",
                      "region_seeds_m": pts.round(0).tolist()}
    return W


def _fault_trace(gen, s_lo, s_hi, mean_throw):
    """One normal fault system along strike: ranges (each with a bell-shaped throw profile whose length follows
    the displacement-length ratio) placed end to end, each range broken into en echelon segments that step
    sideways. Returns breakpoints along strike for the throw and for the across-strike offset of the trace."""
    gam = get("terrain.fault_dmax_over_length")
    rlo, rhi = get("terrain.basin_range_relief_m")
    seg_lo, seg_hi = get("terrain.fault_segment_m")
    s0 = s_lo - float(gen.uniform(0.0, rhi / gam))
    ts, tv, os_, ov = [], [], [], []
    # ranges end to end along one fault system have grown into one linked fault: where two ranges meet the
    # throw dips to a displacement minimum but does not fall to zero, so the old tips leave a saddle, not a
    # straight cross-strike notch (linked-fault profiles, Cartwright, Trudgill & Mansfield 1995; Peacock &
    # Sanderson 1991). Each half-range runs smoothly (zero slope at peak and junction) from the junction
    # throw up to its peak.
    starts, Ts, Ls = [], [], []
    s = s0
    while s < s_hi:
        T = float(gen.uniform(rlo, rhi)) if mean_throw is None else mean_throw * float(gen.uniform(0.5, 1.5))
        L = T / gam
        starts.append(s)
        Ts.append(T)
        Ls.append(L)
        s += L
    r_lo, r_hi = get("terrain.linked_fault_min_throw_frac")
    J = [0.0] + [float(gen.uniform(r_lo, r_hi)) * min(Ts[i - 1], Ts[i]) for i in range(1, len(Ts))] + [0.0]
    half = max(2, int(get("terrain.throw_profile_samples")) // 2)
    for i, (s_i, T, L) in enumerate(zip(starts, Ts, Ls)):
        v = np.linspace(0.0, 1.0, half, endpoint=False)
        rise = J[i] + (T - J[i]) * np.sin(0.5 * math.pi * v) ** 2
        fall = J[i + 1] + (T - J[i + 1]) * np.cos(0.5 * math.pi * v) ** 2
        ts.extend((s_i + v * L / 2).tolist() + (s_i + L / 2 + v * L / 2).tolist())
        tv.extend(rise.tolist() + fall.tolist())
    ts.append(starts[-1] + Ls[-1])
    tv.append(J[-1])
    # segments run continuously along the whole trace; each steps sideways over a relay ramp half its length
    # each boundary between segments is either hard-linked (breached: no step) or an open relay whose overlap is
    # a share of the segment and whose separation is overlap / the measured relay aspect ratio
    e, off = s0, 0.0
    lap = []
    p_b = get("terrain.relay_breached_share")
    f_lo, f_hi = get("terrain.relay_overlap_frac")
    aspect = get("terrain.relay_aspect_ratio")
    while e < s_hi + seg_hi:
        ln = float(gen.uniform(seg_lo, seg_hi))
        os_.append(e)                                      # segment start
        ov.append(off)                                     # its across-strike position
        if gen.random() < p_b:
            lap.append(0.0)
        else:
            o_len = float(gen.uniform(f_lo, f_hi)) * ln
            lap.append(o_len)
            off += float(gen.choice((-1.0, 1.0))) * o_len / aspect
        e += ln
    os_.append(e)
    ov.append(off)
    lap.append(0.0)
    return (np.array(ts), np.array(tv)), (np.array(os_), np.array(ov), np.array(lap))


def _curved_fault_coordinates(spec, across, along, spacing, st):
    """Map ordered curved physical traces into straight structural coordinates.

    The complete fault blocks and basin floors follow the traces, not just the
    front scarp. Adjacent traces cannot cross. Each gap and each local curve has
    its own draw, while a broad bend and a fan retain regional coherence.
    """
    from scipy.interpolate import CubicSpline
    g = _gen(spec, "fault-curves")
    seg_lo, seg_hi = get("terrain.fault_segment_m")
    s0, s1 = float(along.min()), float(along.max())
    span = max(s1 - s0, spec.cell_m)
    ns = max(4, int(math.ceil(span / seg_lo * get("terrain.fault_curve_sampling"))) + 1)
    samples = np.linspace(s0, s1, ns)
    limit = math.tan(math.radians(get("terrain.fault_trace_max_bend_deg")))

    def smooth(length):
        knots = np.linspace(s0, s1, max(4, int(math.ceil(span / length)) + 1))
        v = CubicSpline(knots, g.normal(size=len(knots)), bc_type="natural")(samples)
        return v - np.interp((s0 + s1) / 2, samples, v)

    broad = smooth(get("terrain.basin_range_relief_m")[1] / get("terrain.fault_dmax_over_length"))
    derivative = np.gradient(broad, samples)
    broad *= limit / max(float(np.max(np.abs(derivative))), 1e-12)
    gap_lo, gap_hi = get("terrain.basin_range_spacing_m")
    extent = max(abs(float(across.min())), abs(float(across.max()))) + span * limit
    count = int(math.ceil(extent / gap_lo)) + 3  # padding ensures every cell is bracketed
    indices = np.arange(-count, count + 1)
    gaps = g.uniform(gap_lo, gap_hi, len(indices) - 1)
    bases = np.r_[0., np.cumsum(gaps)]
    bases -= bases[count]
    fan = float(g.uniform(-limit, limit)) * (samples - (s0 + s1) / 2) / span
    offsets = []
    for base in bases:
        local = smooth(float(g.uniform(seg_lo, seg_hi)))
        local *= (get("terrain.fault_local_bend_spacing_frac") * gap_lo
                  / max(float(np.max(np.abs(local))), 1e-12))
        offsets.append(broad + local + base * fan)
    offsets = np.array(offsets)
    max_slope = float(np.max(np.abs(np.gradient(offsets, samples, axis=1))))
    offsets *= min(1.0, limit / max(max_slope, 1e-12))
    traces = bases[:, None] + offsets
    if not np.all(np.diff(traces, axis=0) > 0):
        raise ValueError("fault curves crossed")
    warped = np.empty(across.shape, np.float32)
    covered = np.zeros(across.shape, bool)
    left = np.interp(along, samples, traces[0]).astype(np.float32)
    for j in range(len(indices) - 1):
        right = np.interp(along, samples, traces[j + 1]).astype(np.float32)
        mask = (across >= left) & (across < right)
        warped[mask] = spacing * (indices[j] + (across[mask] - left[mask]) / (right[mask] - left[mask]))
        covered |= mask
        left = right
    if not covered.all():
        raise ValueError("fault curve padding did not cover the map")
    lengths = np.sum(np.hypot(np.diff(traces, axis=1), np.diff(samples)), axis=1)
    chords = np.hypot(traces[:, -1] - traces[:, 0], span)
    st["fault_curves"] = dict(
        along_m=samples, across_m=traces, indices=indices,
        reference_spacing_m=float(spacing), spacing_m=gaps.tolist(),
        max_bend_deg=math.degrees(math.atan(float(np.max(np.abs(np.gradient(traces, samples, axis=1)))))),
        sinuosity=(lengths / chords).tolist(),
        note="Underlying fault traces before erosion; not mountain-front sinuosity. Check only, not fitted.")
    return warped


def _rift_structure(spec, st, X, Z, gen, warp_c, fc, c0, along_angle=None):
    """Base height of a rift province built from segmented normal faults.

    Narrow rift: a graben between two border faults with uplifted shoulders. Basin and range: a train of
    tilted half-graben blocks; each block's surface rises from a flat, sediment-filled basin floor up its dip
    slope to a range crest, then drops at the next fault's range-front escarpment. Faults are chains of ranges
    whose throw dies out at their tips (so basins join around range ends) and whose traces step en echelon.
    The escarpment profile is an error function whose steepest slope is the fault's facet slope, widened by
    scarp diffusion over the start-era age. Also stores a basin-floor weight in st["rift_basin_floor"]."""
    n = spec.N
    gf = gen
    alpha = float(gf.uniform(0, math.pi)) if along_angle is None else along_angle
    x0, z0 = gf.uniform(-spec.half_m, spec.half_m, size=2)
    d = -(X - x0) * math.sin(alpha) + (Z - z0) * math.cos(alpha)
    s = ((X - x0) * math.cos(alpha) + (Z - z0) * math.sin(alpha)).astype(np.float32)
    # Separate stream: extra geometry draws do not shift throws, relays or slopes.
    s_lo, s_hi = float(s.min()), float(s.max())
    kt = get("terrain.scarp_kappa_m2_ka") * spec.start_ka            # diffusion variance added to every front (m^2)
    root_pi = math.sqrt(math.pi)

    def sigma(T, slope_deg):
        # erf step of height T: steepest slope T / (2 sqrt(pi) sigma) equals the facet slope
        return np.sqrt((T / (2.0 * root_pi * math.tan(math.radians(slope_deg)))) ** 2 + kt)

    from scipy.special import erfc
    info = {"style": st["rift_style"], "axis_deg": math.degrees(alpha), "axis_point_m": [float(x0), float(z0)]}
    if st["rift_style"] == "narrow_rift":
        Wd = _u(gf, "terrain.rift_width_m")
        Ws = get("terrain.rift_shoulder_width_m")
        R = [_u(gf, "terrain.rift_shoulder_relief_m"), _u(gf, "terrain.rift_shoulder_relief_m")]
        slopes = [_u(gf, "terrain.range_front_slope_deg") for _ in range(2)]
        spacing = float(np.mean(get("terrain.basin_range_spacing_m")))
        d = _curved_fault_coordinates(spec, d, s, spacing, st)
        B = np.full(d.shape, c0, np.float32)
        floor = np.ones(d.shape, np.float32)
        for side, sgn in enumerate((-1.0, 1.0)):
            (_, _), (os_, ov, _) = _fault_trace(gf, s_lo, s_hi, R[side])
            off = np.interp(s, os_, ov).astype(np.float32)
            x = sgn * (d - off) - Wd / 2                                  # > 0 outside the graben on this side
            a = np.clip(x / Ws, 0.0, 1.0)
            up = 0.5 * erfc(-x / (2.0 * sigma(R[side], slopes[side])))
            B += (R[side] * up * np.cos(0.5 * math.pi * a) ** 2).astype(np.float32)
            floor *= 1.0 - up
        info.update(width_m=Wd, shoulder_relief_m=R, shoulder_width_m=Ws, front_slope_deg=slopes,
                    segment_length_m=list(get("terrain.fault_segment_m")))
    else:
        sp = _u(gf, "terrain.basin_range_spacing_m")
        d = _curved_fault_coordinates(spec, d, s, sp, st)
        p = d / sp
        k0 = np.rint(p).astype(np.int32)                 # nearest fault index; fault j lies at d = j * sp
        _NP = int(get("terrain.throw_profile_samples"))
        js = range(int(k0.min()) - 2, int(k0.max()) + 3)
        faults = {}
        for j in js:
            tr, of = _fault_trace(gf, s_lo, s_hi, None)
            faults[j] = (tr, of, _u(gf, "terrain.range_front_slope_deg"), _u(gf, "terrain.basin_floor_width_m"))
        # the sediment fill of block j levels off at one height along the whole basin: the share of the
        # block taken by the floor, times the typical throw of the fault that tilts it (range tips plunge under it)
        fill = {j: faults[j][3] / sp * float(np.mean(faults[j + 1][0][1][_NP // 2::_NP])) for j in js[:-1]}
        # each basin's axial floor falls toward a seeded low point along strike (where its playa lies) and
        # tilts across toward its master fault
        g_ax = {j: _u(gf, "terrain.basin_axial_gradient") for j in js}
        g_cr = {j: _u(gf, "terrain.basin_axial_gradient") for j in js}
        s_low = {j: float(gf.uniform(s_lo, s_hi)) for j in js}
        B = np.empty(d.shape, np.float32)
        floor = np.zeros(d.shape, np.float32)
        probes = []
        thr = lambda j, ss: np.interp(ss, *faults[j][0], left=0.0, right=0.0)
        for j in js[1:-1]:
            m = k0 == j
            if not m.any():
                continue
            ss, dd = s[m], d[m]
            # the en echelon step moves only the front (where the scarp lies); the blocks' dip slopes and floors
            # are measured from the unstepped trace, so crest and floor carry smoothly across each relay ramp
            P = {i: float(i * sp) for i in (j - 1, j, j + 1)}
            # relay ramps (Peacock & Sanderson 1994): each segment is its own fault with its own scarp; over the
            # last half of a segment its tip overlaps the next segment's tip, and the ground between them
            # interpolates the two footwall surfaces (a tilted ramp), never one front shifted sideways
            e_k, o_k, l_k = faults[j][1]
            k = np.clip(np.searchsorted(e_k, ss) - 1, 0, len(e_k) - 2)
            lap_k = l_k[k]                                 # overlap of the relay at this segment's far end
            w = np.where(lap_k > 0, _smoothstep(np.clip(1.0 - (e_k[k + 1] - ss) / np.maximum(lap_k, 1.0), 0.0, 1.0)), 0.0)
            x0_ = dd - P[j]
            oa, ob = o_k[k], o_k[np.minimum(k + 1, len(o_k) - 1)]
            Tj, Tn = thr(j, ss), thr(j + 1, ss)
            fj = np.clip(faults[j][3] / sp, 0.0, 0.95)
            fp = np.clip(faults[j - 1][3] / sp, 0.0, 0.95)

            def block_pair(off):
                """Surface of the fault-j structure if this segment's trace sits `off` m across strike: the
                footwall block, the hanging-wall block and the scarp between them all move with the segment."""
                dd_ = dd - off
                qh = np.clip((dd_ - P[j]) / (P[j + 1] - P[j]), 0.0, 1.0)
                ax_h = g_cr[j] * np.maximum(dd_ - P[j], 0.0) + g_ax[j] * np.abs(ss - s_low[j])
                hw = fill[j] + np.where(qh > fj, Tn * (qh - fj) / (1.0 - fj), ax_h)
                qf = np.clip((dd_ - P[j - 1]) / (P[j] - P[j - 1]), 0.0, 1.0)
                ax_f = g_cr[j - 1] * np.maximum(dd_ - P[j - 1], 0.0) + g_ax[j - 1] * np.abs(ss - s_low[j - 1])
                fw = fill[j - 1] + np.where(qf > fp, Tj * (qf - fp) / (1.0 - fp), ax_f)
                sg = 2.0 * sigma(np.maximum(np.abs(fw - hw), 1.0), faults[j][2])
                wf = 0.5 * erfc((dd_ - P[j]) / sg)
                return hw + (fw - hw) * wf, (1.0 - wf) * (qh <= fj) + wf * (qf <= fp)

            za, fa = block_pair(oa)
            zb, fb = block_pair(ob)
            z = (1.0 - w) * za + w * zb                  # the relay ramp: a tilted blend of the two footwalls
            B[m] = c0 + z
            floor[m] = np.maximum(fa, fb) * ((1.0 - w) * fa + w * fb > 0.5)
            # probe for checks: the structure 2 km into the range, on a line following this (stepping) trace
            pr = np.abs(x0_ - ((1.0 - w) * oa + w * ob) + get("terrain.relay_probe_m")) < spec.cell_m / 2
            if pr.sum() > 10:
                o = np.argsort(ss[pr])
                probes.append({"s_m": ss[pr][o], "z_m": (c0 + z)[pr][o], "throw_m": Tj[pr][o], "base_m": c0 + fill[j - 1],
                               "segment_m": float(np.mean(np.diff(e_k)))})
        info.update(spacing_m=sp, block_relief_m=list(get("terrain.basin_range_relief_m")),
                    front_slope_deg=[round(faults[j][2], 1) for j in js],
                    basin_floor_width_m=[round(faults[j][3]) for j in js],
                    segment_length_m=list(get("terrain.fault_segment_m")),
                    scarp_diffusion_width_m=round(math.sqrt(kt), 1))
        st["rift_relay_probes"] = probes
    st["rift"] = info
    st["rift_basin_floor"] = floor.astype(np.float32)
    return B.astype(np.float32)


def _fans(spec, h, floor, valley_c, area_c, fv, gen, st):
    """Alluvial fans: a cone from the mouth of each range canyon, sloping down at the sourced fan gradient onto
    the basin floor. Fan area follows Bull's fan-area / drainage-area rule. The ground is only built up (fans
    bury the range foot and the axial floor), never cut."""
    cell = spec.cell_m
    g = math.tan(math.radians(_u(gen, "terrain.fan_gradient_deg")))
    c_f, e_f = get("terrain.fan_area_rule")
    a_min = get("terrain.fan_min_catchment_km2") / KM2_PER_M2
    fl_c = _down(floor.astype(np.float32), fv) > 0.5
    edge = ndi.binary_dilation(fl_c) & ~fl_c                  # range cells touching the basin floor
    cand = edge & valley_c & (area_c >= a_min)
    loc = cand & (area_c >= ndi.maximum_filter(np.where(cand, area_c, 0.0), size=3))
    rr, cc = np.nonzero(loc)
    n = h.shape[0]
    out = h.copy()
    for i, j in zip(rr, cc):
        ad_km2 = float(area_c[i, j]) * KM2_PER_M2
        R = math.sqrt(2.0 * c_f * ad_km2 ** e_f / math.pi) * M_PER_KM      # half-cone of that area
        fi, fj_ = min(n - 1, int((i + 0.5) * fv)), min(n - 1, int((j + 0.5) * fv))
        rc = int(R / cell) + 1
        i0, i1, j0, j1 = max(0, fi - rc), min(n, fi + rc + 1), max(0, fj_ - rc), min(n, fj_ + rc + 1)
        yy, xx = np.ogrid[i0:i1, j0:j1]
        r = np.sqrt((yy - fi) ** 2 + (xx - fj_) ** 2) * cell
        apex = float(np.min(h[i0:i1, j0:j1][r <= R])) + g * R             # cone toe meets the lowest floor nearby
        cone = np.where(r <= R, apex - g * r, -np.inf)
        win = floor[i0:i1, j0:j1] | (r < 2 * fv * cell)
        out[i0:i1, j0:j1] = np.where(win, np.maximum(out[i0:i1, j0:j1], cone), out[i0:i1, j0:j1])
    st["fans"] = {"count": int(rr.size), "gradient_deg": math.degrees(math.atan(g))}
    return out.astype(np.float32)


def _sea_level_start(start_ka):
    """Global sea level at the start era relative to present (m, negative = lower), from the sourced stack."""
    ages, sl = get("terrain.sea_level_table")
    return float(np.interp(start_ka, ages, sl))


def _lognormal_relief(gen, key):
    mu, sd, lo, hi = get(key)
    return float(np.clip(math.exp(gen.normal(mu, sd)), lo, hi))


def _strata(gen, z_lo, z_hi):
    """A seeded layer stack covering stratigraphic levels z_lo..z_hi (m): unit boundaries and which units
    are resistant (sandstone/limestone) rather than weak (mudrock)."""
    t_lo, t_hi = get("geo_layer_thick_m")
    fr = _u(gen, "terrain.resistant_fraction")
    z = z_lo - float(gen.uniform(0.0, t_hi))
    bounds, hard = [z], []
    while z < z_hi:
        z += float(gen.uniform(t_lo, t_hi))
        bounds.append(z)
        hard.append(bool(gen.random() < fr))
    return np.array(bounds), np.array(hard), fr


def _bench_lift(z, bounds, hard):
    """How much resistant beds hold the ground up (m), for ground at stratigraphic level z.

    Inside a resistant bed the ground stays close to the bed top (it erodes resistant_erodibility_ratio
    times as fast), so tops of resistant beds form benches and their eroded edges form scarps."""
    r = get("terrain.resistant_erodibility_ratio")
    i = np.clip(np.searchsorted(bounds, z) - 1, 0, len(hard) - 1)
    top = bounds[i + 1]
    lift = np.where(hard[i] & (z >= bounds[i]) & (z < top), (top - z) * (1.0 - r), 0.0)
    return lift.astype(np.float32)


def _bedrock(spec, st, X, Z):
    """Bedrock surface (rebounded frame): province bases + fractal texture + rivers, scaled to sourced relief.

    Heights are built in the modern datum the sourced province heights use, then raised by the start-era
    sea-level fall so they read as metres above the start-era sea.
    """
    n, cell = spec.N, spec.cell_m
    gb = _gen(spec, "bedrock")
    gs = _gen(spec, "strata")
    fc = max(1, int(round(get("terrain.history_cell_m") / cell)))
    nc = -(-n // fc)
    warp_c = [_spectral(gb, nc, cell * fc, get("terrain.topo_beta_surface"), lam_long=None) for _ in range(4)]

    W = _province_weights(spec, st, X, Z, gb, warp_c, fc)
    present = list(W.keys())
    sl0 = _sea_level_start(spec.start_ka)
    st["sea_level_start_m"] = sl0

    # ---- base heights per province (modern datum + start-era sea-level fall)
    c0 = _u(gb, "terrain.craton_base_m") - sl0
    st["craton_base_m"] = c0
    strike = None
    if st.get("boundary"):
        strike = math.radians(st["boundary"]["normal_deg"]) + math.pi / 2
    fe = max(1, int(round(get("terrain.erosion_cell_m") / cell)))
    B = {}
    targets = {}
    for name in present:
        if name == "shield":
            B[name] = np.float32(c0)
            targets[name] = _u(gb, "terrain.relief_shield_m")
        elif name == "platform":
            B[name] = np.float32(c0)
            targets[name] = _lognormal_relief(gb, "terrain.relief_platform_lognormal")
        elif name == "orogen":
            mu, sd = get("terrain.crust_orogen_km")
            ck = float(np.clip(gb.normal(mu, sd), get("terrain.crust_craton_km"), get("terrain.crust_orogen_max_km")))
            lift = (ck - get("terrain.crust_craton_km")) * M_PER_KM * get("terrain.airy_factor")
            B[name] = np.float32(c0 + lift)
            targets[name] = _u(gb, "terrain.relief_active_orogen_m" if st["orogen_active"] else "terrain.relief_old_orogen_m")
            st["orogen"] = {"crust_km": ck, "airy_uplift_m": lift, "active": st["orogen_active"]}
        elif name == "volcanic":
            B[name] = np.float32(_u(gb, "terrain.arc_base_m") - sl0)
            targets[name] = _u(gb, "terrain.relief_volcanic_m")
        elif name == "rift":
            B[name] = _rift_structure(spec, st, X, Z, gb, warp_c, fc, c0, along_angle=strike)
            targets[name] = _u(gb, "terrain.relief_platform_m")
    rough = [k for k in present if targets[k] >= get("terrain.relief_hammond_mountain_m")]
    low = [k for k in present if k not in rough]

    # ---- seeded coast. The map centre is a land point; a coast lies within reach with the sourced chance,
    #      at a distance drawn uniformly over that reach (sea only beyond it).
    gc = _gen(spec, "coast")
    coast = None
    ds = None
    if gc.random() < get("terrain.p_coast"):
        ang = float(gc.uniform(0, 2 * math.pi))
        off = float(gc.uniform(0.0, get("terrain.coast_reach_m")))
        ds = X * math.cos(ang) + Z * math.sin(ang) - off + get("terrain.front_warp_m") * _up(warp_c[0], fc, n)
        coast = {"seaward_deg": math.degrees(ang), "offset_m": off}
    st["coast"] = coast

    # ---- regional tilt of the lowlands toward their outlet: the sea, else away from a mountain front,
    #      else a seeded direction (measured gradients of real plains)
    if coast:
        down = math.radians(coast["seaward_deg"])
    elif st.get("boundary") and rough:
        nrm = math.radians(st["boundary"]["normal_deg"])
        down = nrm if present[0] in rough else nrm + math.pi
    else:
        down = float(gb.uniform(0, 2 * math.pi))
    G = _u(gb, "terrain.plain_tilt_m_per_km") / M_PER_KM
    up = -(X * math.cos(down) + Z * math.sin(down))
    tilt = (G * (up - up.min())).astype(np.float32)
    w_low = np.zeros((n, n), np.float32)
    for k in low:
        w_low += W[k]
    plains = [k for k in low if k != "rift"]          # rifts keep their faulted ranges: no plains wall cap
    w_pl = np.zeros((n, n), np.float32)
    for k in plains:
        w_pl += W[k]
    st["regional_tilt"] = {"m_per_km": G * M_PER_KM, "downhill_deg": math.degrees(down) % 360}

    # ---- textures. Low-relief provinces: self-affine field with the measured short-wave rollover, its
    #      amplitude varying from place to place as measured on real plains. Mountainous provinces: a
    #      river-cut steady-state landscape driven by the province's uplift pattern, plus the same fine detail.
    beta = get("terrain.topo_beta_surface")
    roll = (get("terrain.rollover_wavelength_m"), get("terrain.topo_beta_short"))
    tex0 = _spectral(gb, n, cell, beta, rollover=roll)
    cv = get("terrain.relief_cv")
    s_ln = math.sqrt(math.log(1.0 + cv * cv))
    vfield = _spectral(gb, nc, cell * fc, beta, lam_short=get("terrain.relief_cv_scale_m") / (2 * math.pi))
    vamp = _up(np.exp(s_ln * vfield - 0.5 * s_ln * s_ln), fc, n, order=1)
    # On low ground the relief shorter than the 10-km relief window is made by the river valleys cut below
    # (erosion_maturity), so the random part keeps only the longer waves: interfluves stay smooth, as on
    # real plains, instead of carrying random bumps.
    tex_low = _spectral(gb, n, cell, beta, lam_short=get("terrain.relief_window_m"))
    texv = (tex_low * vamp).astype(np.float32)
    tex = {name: texv for name in present}
    if rough:
        ang = strike if strike is not None else float(gb.uniform(0, math.pi))
        ss = _steady_state(spec, gb, W, rough, ang, fc)
        cs = cell * fc
        # Mean local relief saturates in mountain belts (MB02): on real belts the 1-99% height range of an
        # 80 km window is only ~1.3-1.5x the 10-km local relief. So the river-cut field is measured from
        # its valley-floor envelope and divided by its local relief envelope (both over the relief
        # window, smoothed); the province relief target then sets the height everywhere alike.
        wcells = max(3, int(round(get("terrain.relief_window_m") / cs)) | 1)
        lo_env = ndi.gaussian_filter(ndi.minimum_filter(ss, size=wcells, mode="nearest"), wcells / 2.0, mode="nearest")
        hi_env = ndi.gaussian_filter(ndi.maximum_filter(ss, size=wcells, mode="nearest"), wcells / 2.0, mode="nearest")
        ss = (ss - lo_env) / np.maximum(hi_env - lo_env, 1e-6)
        ss_f = _up(ss, fc, n)
        fine = tex0 - _up(_down(tex0, fc), fc, n)          # the fractal's own detail below the coarse cell
        unit_rz = float(np.median(_local_relief(_down(tex0, fe), cell * fe)))
        ss_rz = float(np.median(_local_relief(_down(ss_f, fe), cell * fe)))
        t = ss_f / max(ss_rz, 1e-9) + fine / max(unit_rz, 1e-9)
        for k in rough:
            tex[k] = ((t - t.mean()) / t.std()).astype(np.float32)
        if "orogen" in present:
            st.setdefault("orogen", {})["strike_deg"] = math.degrees(ang)

    # initial scale: target relief / relief of the unit texture (measured on the coarse grid)
    # (on low ground the river valleys cut next carry erosion_maturity of the local relief, so the texture
    #  between them starts with the remainder; the final scaling below matches the total to the target)
    scale0 = {}
    for name in present:
        rz = _local_relief(_down(tex[name], fe), cell * fe)
        share = 1.0 if name in rough else 1.0 - get("terrain.erosion_maturity")
        scale0[name] = share * targets[name] / max(float(np.median(rz)), 1e-6)

    # domain-warp the combined texture: bends contours and any grid-aligned channel segments
    dev = np.zeros((n, n), np.float32)
    for name in present:
        dev += W[name] * scale0[name] * tex[name]
    wamp = get("terrain.warp_m") / cell
    jj, ii = np.meshgrid(np.arange(n, dtype=np.float32), np.arange(n, dtype=np.float32))
    ii += wamp * _up(warp_c[2], fc, n)
    jj += wamp * _up(warp_c[3], fc, n)
    dev = ndi.map_coordinates(dev, [ii, jj], order=1, mode="mirror").astype(np.float32)
    del ii, jj
    base = w_low * tilt
    for name in present:
        base += W[name] * B[name]

    # ---- the coast: land falls to the start-era sea over the coastal plain; the shelf continues beyond
    ramp = np.float32(1.0)
    land = np.ones((n, n), bool)
    if coast:
        cp = get("terrain.coastal_plain_m")
        r = _smoothstep(-ds / cp)
        ramp = np.where(ds < 0, r, 0.0).astype(np.float32)
        land = ds < 0
        base = np.where(land, base * r, -get("terrain.shelf_slope") * ds).astype(np.float32)
        dev = (dev * np.where(land, np.sqrt(r), np.exp(-np.maximum(ds, 0) / cp))).astype(np.float32)

    # ---- volcanic cones go in before the rivers, so the rivers cut radial ravines into them
    base = _volcanoes(spec, st, base, W, X, Z)

    # ---- rivers cut the land (stream-power law on the valley grid): flat floors with a terrace on big rivers
    fv = max(1, int(round(get("terrain.valley_cell_m") / cell)))
    h0 = base + dev
    hc = _down(h0, fv)
    outlet = _edge_mask(hc.shape) | (hc < 0)
    if "rift" in present:
        # each half-graben floor is the local base level its ranges drain to (closed basins, Basin-and-Range style)
        outlet |= _down(st["rift_basin_floor"] * W["rift"] * ramp, fv) > 0.5
    relief_f = np.zeros((n, n), np.float32)
    for name in present:
        relief_f += W[name] * np.float32(targets[name])
    relief_f *= vamp                                 # valleys are deeper where the land is more dissected
    if "rift" in present:
        # rift ranges are cut by valleys as deep as the faulted structure's own relief allows
        rzb = _local_relief(_down(B["rift"], fe), cell * fe)
        rzb = ndi.gaussian_filter(rzb, get("terrain.relief_window_m") / (cell * fe) / 2.0, mode="nearest")
        relief_f += W["rift"] * np.maximum(_up(rzb, fe, n, order=1) - np.float32(targets["rift"]), 0.0)
    relief_c = _down(relief_f, fv)
    cv_, k_lo, k_hi = get("terrain.valley_width_law")
    kv = math.exp(gb.uniform(math.log(k_lo), math.log(k_hi)))
    tfrac = _u(gb, "terrain.terrace_height_frac")
    st["valleys"] = {"width_law_K_v": kv, "width_law_c_v": cv_, "terrace_height_frac": tfrac}
    he, floor_c, area_c = _carve_valleys(hc, cell * fv, outlet, relief_c, int(gb.integers(0, 2 ** 31 - 1)), kv, cv_,
                                         tfrac)
    wfloor = _up(ndi.gaussian_filter(floor_c.astype(np.float32), get("terrain.mask_blend_cells")), fv, n, order=1)
    detail = h0 - _up(hc, fv, n, order=1)
    h1 = h0 + _up(he - hc, fv, n) - np.clip(wfloor, 0.0, 1.0) * detail      # valley floors lose the fine bumps
    dev1 = h1 - base
    landc = _down(land.astype(np.float32), fe) > 0.5
    rz = _local_relief(_down(dev1, fe), cell * fe)
    Wc = {k: _down(v if isinstance(v, np.ndarray) else np.full((n, n), v), fe) for k, v in W.items()}

    def _zone(name):
        z = (Wc[name] > 0.5) & landc
        if z.sum() < 16:
            z = (Wc[name] >= Wc[name].max() - 1e-6) & landc
        if z.sum() < 16:
            z = Wc[name] >= Wc[name].max() - 1e-6
        return z

    mult = np.zeros((n, n), np.float32)
    for name in present:
        s = targets[name] / max(float(np.median(rz[_zone(name)])), 1e-6)
        if name == "rift":
            s = 1.0           # texture already at target; range dissection is sized by the structure above
        mult += W[name] * np.float32(s)
    dev2 = dev1 * mult

    # ---- low ground: valley sides opened out to the lowland wall slope, then (in a sedimentary platform)
    #      resistant beds make benches, mesas and cuesta scarps. Big rivers keep their courses through the
    #      beds (superimposed gorges). The low-ground relief is re-matched to its target with all of it in.
    if plains:
        wl_mask = w_pl > 0.5
        s_wall = get("terrain.plain_valley_wall_slope")
        strata = None
        if "platform" in present:
            dip = math.tan(math.radians(float(gs.uniform(*get("geo_platform_dip_deg")))))
            S = (dip * (up - up.mean())).astype(np.float32)      # beds dip toward the outlet, like the land
            through = (area_c >= get("terrain.incision_ref_area_km2") / KM2_PER_M2) & floor_c
            keep = 1.0 - np.clip(_up(ndi.gaussian_filter(ndi.binary_dilation(through).astype(np.float32),
                                                         get("terrain.mask_blend_cells")), fv, n, order=1), 0.0, 1.0)
            wp = W["platform"] * ramp * keep
            zr = base + dev2 - S
            pad_z = 2.0 * targets["platform"]
            strata = _strata(gs, float(zr.min()) - pad_z, float(zr.max()) + pad_z)
        zl = (_down(w_pl, fe) > 0.5) & landc
        if not zl.any():
            zl = _down(w_pl, fe) >= float(_down(w_pl, fe).max()) - 1e-6
        want = sum(targets[x] * float(np.mean(_down(W[x] * np.ones((n, n), np.float32), fe)[zl])) for x in plains)
        k = 1.0
        for it in range(3):
            dp = dev2 * (1.0 + (k - 1.0) * w_pl)
            # the slope cap is costly, so the scale is found on the uncapped surface and the cap runs once
            hl = _cap_slope(base + dp, cell, s_wall, wl_mask) if it == 2 else base + dp
            dl = hl - base
            if strata is not None:
                lift = _bench_lift(hl - S, strata[0], strata[1])
                dl = dl + ndi.gaussian_filter(lift, get("terrain.mask_blend_cells")) * wp
            if it == 2:
                break
            got = float(np.median(_local_relief(_down(dl, fe), cell * fe)[zl]))
            if got <= 0:
                break
            k = float(np.clip(k * want / got, 0.1, 10.0))
        dev2 = (dp + w_pl * (dl - dp)).astype(np.float32)
        if strata is not None:
            st["strata"] = {"dip_m_per_km": dip * M_PER_KM, "dip_toward_deg": math.degrees(down) % 360,
                            "resistant_fraction": strata[2], "bed_bounds_m": strata[0].round(1).tolist(),
                            "resistant": strata[1].tolist(),
                            "note": "bed levels relative to the datum plane S = dip x (up-dip distance from the map mean)"}

    # base level: rivers leave a mountain province at the level of the lowland around it, so the
    # lowest valley of a rough province is lifted to at least the craton level (or the Airy mean holds)
    anchors = {}
    for name in rough:
        zone = W[name] > 0.5
        if not zone.any():
            continue
        need = float(c0 - np.min(dev2[zone]))
        add = max(0.0, need - float(np.mean(B[name])))
        if add > 0:
            base = base + W[name] * ramp * np.float32(add)
        anchors[name] = round(float(np.mean(B[name])) + add, 1)
    st["province_mean_base_m"] = anchors
    h = base + dev2
    if "rift" in W:
        # basin floors are sediment fill: the fill buries the bedrock texture, leaving the axial floor (tilted
        # toward the master fault and the basin's low point), then alluvial fans build out from the canyon mouths
        wf = ndi.gaussian_filter(st["rift_basin_floor"] * W["rift"] * ramp, get("terrain.mask_blend_cells"))
        h = (h + np.clip(wf, 0.0, 1.0) * (base - h)).astype(np.float32)
        fl = st["rift_basin_floor"] * W["rift"] > 0.5
        h = _fans(spec, h, fl, floor_c, area_c, fv, _gen(spec, "fans"), st)
        st["rift_basin_floor"] = fl

    # ---- unglaciated land drains through integrated rivers: alluvium fills closed hollows to their spill
    #      level (rift floors keep theirs; the ice age adds new ones later)
    keep_pits = np.zeros((n, n), bool)
    _nb_seed(int(gb.integers(0, 2 ** 31 - 1)))
    if "rift" in W:
        # a rift keeps the closed basins its faulted structure makes (subsidence outpaces the fill); hollows
        # that come only from the surface texture fill like anywhere else
        out0 = np.ascontiguousarray(_edge_mask((n, n)) | (base < 0)).ravel()
        fb = _priority_flood(np.ascontiguousarray(base, dtype=np.float64).ravel(), out0, n, n,
                             get("terrain.fill_epsilon_m"), True).reshape(n, n)
        keep_pits = (W["rift"] > 0.5) & (fb - base > get("terrain.lake_min_depth_m"))
    f = _priority_flood(np.ascontiguousarray(h, dtype=np.float64).ravel(),
                        np.ascontiguousarray(_edge_mask((n, n)) | (h < 0)).ravel(), n, n,
                        get("terrain.fill_epsilon_m"), True).reshape(n, n)
    filled = (f > h) & ~keep_pits
    st["alluvial_fill_share"] = float(filled.mean())
    h = np.where(filled, f, h)

    st["relief_target_m"] = {k: round(v, 1) for k, v in targets.items()}
    # the flat level of each province (its mean base), blended: lets the mountain-class test ignore the
    # height step between two provinces, which is a front, not mountain relief
    step = np.zeros((n, n), np.float32)
    for name in present:
        step += W[name] * np.float32(np.mean(B[name]))
    st["province_level_m"] = step
    tect = np.zeros((n, n), np.uint8)
    stack = np.stack([W[k] for k in present])
    tect[:] = np.array([TECTONIC_NAMES.index(k) for k in present], np.uint8)[np.argmax(stack, axis=0)]
    return h.astype(np.float32), tect, W, fe


def _steady_state(spec, gen, W, rough, strike, fc):
    """River-cut mountain texture: uplift and stream-power erosion run toward steady state.

    Fold belts get an uplift pattern of strike-parallel ridges; other rough provinces a broad
    self-affine one. Run on a padded coarse grid (so the map edges are not forced to base level) with
    lakes filled, jittered steepest-descent routing and light hillslope creep. Returns a unit field on
    the coarse (n_c x n_c) grid.
    """
    n = spec.N
    cs = spec.cell_m * fc
    nc = -(-n // fc)
    pad = int(round(nc * get("terrain.ss_pad")))
    m = nc + 2 * pad
    beta = get("terrain.topo_beta_surface")
    lo, hi = get("terrain.ridge_wavelength_m")
    broad = _spectral(gen, m, cs, beta, lam_short=hi / (2 * math.pi))
    pattern = np.zeros((m, m), np.float32)
    wsum = np.zeros((m, m), np.float32)
    for k in rough:
        w = np.pad(_down(W[k], fc).astype(np.float32), pad, mode="edge")
        if k == "orogen":
            band = _spectral(gen, m, cs, beta, lam_short=lo / (2 * math.pi), lam_long=hi / (2 * math.pi),
                             angle=strike, aniso=get("terrain.strike_anisotropy"))
            # Curve the uplift grain before erosion, so valleys and ridges share the same bend.
            curve = _spectral(_gen(spec, "fold-curves"), m, cs, beta, lam_short=hi)
            curve *= get("terrain.front_warp_m")
            dy, dx = np.gradient(curve, cs)
            lim = math.tan(math.radians(get("terrain.fault_trace_max_bend_deg")))
            curve *= min(1.0, lim / max(float(np.hypot(dx, dy).max()), 1e-12))
            rows, cols = np.indices((m, m), dtype=np.float32)
            rows += curve / cs * math.cos(strike)
            cols -= curve / cs * math.sin(strike)
            band = ndi.map_coordinates(band, [rows, cols], order=1, mode="reflect")
            r = (1.0 - np.abs(band)) ** 2
            r = (r - r.mean()) / r.std()
            pk = 0.5 * (r + broad)            # equal parts strike ridges and broad pattern
        else:
            pk = broad
        pattern += w * pk
        wsum += w
    U = np.exp(get("terrain.ss_uplift_contrast") * pattern / np.maximum(wsum, 1e-6)).astype(np.float64).ravel()
    h = (get("terrain.ss_initial_roughness") * _spectral(gen, m, cs, beta)).astype(np.float64).ravel()
    edge = _edge_mask((m, m)).ravel()
    h[edge] = 0.0
    theta = get("terrain.stream_power_theta")
    kdt = get("terrain.ss_k_factor") * cs / ((m * cs) ** 2 * get("terrain.ss_ref_area_frac")) ** theta
    kap = get("terrain.ss_diffusion")
    jit = get("terrain.ss_jitter")
    every = int(get("terrain.ss_fill_every"))
    eps = get("terrain.fill_epsilon_m")
    _nb_seed(int(gen.integers(0, 2 ** 31 - 1)))
    order = None
    for it in range(int(get("terrain.ss_steps"))):
        h[~edge] += U[~edge]
        if it % every == 0:
            f = _priority_flood(h, edge, m, m, eps, True)
            np.maximum(h, f, out=h)
            order = np.argsort(f, kind="quicksort")
        rec, dist = _receivers_jitter(h, edge, m, m, cs, jit)
        _spl_step(h, order, rec, dist, cs * cs, kdt, theta)
        if kap > 0:
            h = _diffuse(h, m, m, kap, edge)
    out = h.reshape(m, m)[pad:pad + nc, pad:pad + nc]
    return _gaussianize(out)


def _gaussianize(a):
    """Monotone re-mapping of values to a standard normal distribution.

    It keeps every flow path and divide (order is preserved) but removes the runaway peaks a bounded
    uplift-erosion model grows; real local relief saturates (Montgomery & Brandon 2002)."""
    from scipy.special import ndtri
    rank = np.empty(a.size, np.int64)
    rank[np.argsort(a.ravel(), kind="stable")] = np.arange(a.size)
    return ndtri((rank + 0.5) / rank.size).reshape(a.shape)


@njit(cache=True)
def _accumulate(order, rec, cell_area):
    """Drainage area (m2) of every cell, given a topological order (lowest first) and receivers."""
    N = order.size
    area = np.full(N, cell_area)
    for idx in range(N - 1, -1, -1):
        i = order[idx]
        r = rec[i]
        if r != i:
            area[r] += area[i]
    return area


def _carve_valleys(hc, cell, outlet, relief_c, seed, kv, cv, tfrac):
    """Cut river valleys along the drainage network.

    Depth grows with drainage area as A^theta (the stream-power scaling) up to the local relief, so big
    rivers sit in valleys and small ones in shallow draws. Each valley has a flat floor whose width
    follows the sourced valley-width law W = K_v A^c_v, and a terrace (an older floodplain) along a
    belt twice as wide. Walls are spread over about one grid cell each side.
    Returns the carved surface, a bool map of valley floors and terraces, and the drainage area (m2).
    """
    n0, n1 = hc.shape
    theta = get("terrain.stream_power_theta")
    _nb_seed(seed)
    f = _priority_flood(np.ascontiguousarray(hc, dtype=np.float64).ravel(), np.ascontiguousarray(outlet).ravel(),
                        n0, n1, get("terrain.fill_epsilon_m"), True).reshape(n0, n1)
    rec, _ = _receivers_jitter(np.ascontiguousarray(f).ravel(), np.ascontiguousarray(outlet).ravel(), n0, n1, cell,
                               get("terrain.ss_jitter"))
    order = np.argsort(f.ravel(), kind="quicksort")
    area = _accumulate(order, rec, cell * cell).reshape(n0, n1)
    a_ref = get("terrain.incision_ref_area_km2") / KM2_PER_M2
    depth = get("terrain.erosion_maturity") * relief_c * np.minimum((area / a_ref) ** theta, 1.0)
    depth *= np.clip(area / (get("terrain.channel_head_area_km2") / KM2_PER_M2), 0.0, 1.0)   # smooth hillslopes above channel heads
    level = f - depth
    floor = level.copy()
    terr = np.full(level.shape, np.inf)
    half = kv * (area * KM2_PER_M2) ** cv / 2.0 / cell           # floor half-width in cells
    cls = np.floor(np.log2(np.maximum(half, 0.5)) * 2.0) / 2.0     # half-octave width classes
    for c in np.unique(cls):
        r = 2.0 ** c
        if r < 1.0:
            continue
        sel = cls == c
        # round footprints: every cell within the half-width of a channel of this class takes the level of
        # its nearest such channel cell (flat floor), within twice that width the terrace level
        dist, (ir, ic) = ndi.distance_transform_edt(~sel, return_indices=True)
        lv = level[ir, ic]
        floor = np.where(dist <= r, np.minimum(floor, lv), floor)
        terr = np.where(dist <= 2.0 * r, np.minimum(terr, lv + tfrac * depth[ir, ic]), terr)
    flat = np.minimum(floor, terr)
    cut = np.maximum(hc - np.minimum(np.minimum(hc, flat), f - ndi.grey_dilation(depth, size=3)), 0.0)
    he = hc - ndi.gaussian_filter(cut, get("terrain.mask_blend_cells"), mode="nearest")
    is_floor = flat < hc - get("terrain.lake_min_depth_m")
    return he, is_floor, area


# =====================================================================================================
# 3. Volcanoes
# =====================================================================================================

def _volcanoes(spec, st, h, W, X, Z):
    """Composite cones along a volcanic arc, only inside a volcanic province."""
    if "volcanic" not in W:
        st["volcanoes"] = []
        return h
    gv = _gen(spec, "volcanoes")
    n, cell = spec.N, spec.cell_m
    w = W["volcanic"]
    if st.get("boundary"):
        alpha = math.radians(st["boundary"]["normal_deg"]) + math.pi / 2
    else:
        alpha = float(gv.uniform(0, math.pi))
    inside = np.flatnonzero(w.ravel() > 0.5)                 # the arc runs through the volcanic province
    if inside.size == 0:
        st["volcanoes"] = []
        return h
    k0 = int(inside[gv.integers(0, inside.size)])
    x0, z0 = float(X.ravel()[k0]), float(Z.ravel()[k0])
    L = 2.0 * math.hypot(spec.half_m, spec.half_m)
    s = -L / 2 + float(gv.uniform(0, get("terrain.arc_spacing_m")[1]))
    hmin, hmed, hmax = get("terrain.volcano_height_m")
    rmin, rmean, rmax = get("terrain.volcano_hw_ratio")
    wmin, wmax = get("terrain.volcano_basal_width_m")
    p = get("terrain.volcano_flank_exponent")
    ss = get("terrain.volcano_summit_ratio")
    cones = []
    while s < L / 2:
        cx, cz = x0 + s * math.cos(alpha), z0 + s * math.sin(alpha)
        s += _u(gv, "terrain.arc_spacing_m")
        H = float(np.clip(hmed * math.exp(gv.normal(0, get("terrain.volcano_height_sigma"))), hmin, hmax))
        ratio = float(np.clip(gv.normal(rmean, get("terrain.volcano_hw_sd")), rmin, rmax))
        Wb = float(np.clip(H / ratio, wmin, wmax))
        if abs(cx) > spec.half_m or abs(cz) > spec.half_m:
            continue
        ci, cj = int((cz + spec.half_m) / cell), int((cx + spec.half_m) / cell)
        if w[min(ci, n - 1), min(cj, n - 1)] < 0.5:
            continue
        R = Wb / 2
        rc = int(R / cell) + 2
        i0, i1 = max(0, ci - rc), min(n, ci + rc + 1)
        j0, j1 = max(0, cj - rc), min(n, cj + rc + 1)
        r = np.hypot(X[i0:i1, j0:j1] - cx, Z[i0:i1, j0:j1] - cz)
        rs = ss * R
        prof = np.where(r <= rs, 1.0, np.clip((R - r) / (R - rs), 0.0, 1.0) ** p)
        # radial ravines: a random angular series, deepest at mid-flank, none at the summit or toe
        th = np.arctan2(Z[i0:i1, j0:j1] - cz, X[i0:i1, j0:j1] - cx)
        K = max(3, int(2 * math.pi * R / _u(gv, "terrain.volcano_gully_spacing_m")))
        ks = np.arange(1, K + 1)
        ph = gv.uniform(0, 2 * math.pi, K)
        amp = 1.0 / np.sqrt(ks)
        ser = np.zeros(th.shape)
        for kk, a_, p_ in zip(ks, amp, ph):
            ser += a_ * np.cos(kk * th + p_)
        ser /= max(float(np.sqrt(0.5 * np.sum(amp ** 2))), 1e-9)
        x = np.clip((r - rs) / (R - rs), 0.0, 1.0)
        rav = -np.abs(ser) * 4.0 * x * (1.0 - x) * get("terrain.volcano_gully_depth_frac") * H
        h[i0:i1, j0:j1] += (H * prof + rav * (r < R)).astype(np.float32)
        cones.append({"x_m": cx, "z_m": cz, "height_m": H, "basal_width_m": Wb, "h_over_w": H / Wb})
    st["volcanoes"] = cones
    st["volcanic_style"] = "arc"
    return h


# =====================================================================================================
# 4. Ice: latitude rule, retreat timing, Nye profile, isostasy, proglacial lakes
# =====================================================================================================

def _ice_tables(hemi: int):
    """|latitude| grid and the poleward-monotone ice-sheet fractions (LGM, 12 ka) for one hemisphere."""
    lat = np.array(get("terrain.ice_band_lat"), float)
    fl = np.array(get("terrain.ice_frac_lgm"), float)
    f2 = np.array(get("terrain.ice_frac_12ka"), float)
    sel = lat * hemi > 0
    la = np.abs(lat[sel])
    o = np.argsort(la)
    la, a, b = la[o], fl[sel][o], f2[sel][o]
    if hemi < 0:                     # Antarctica: all ice poleward of its coast latitude
        ant = abs(get("terrain.antarctic_lat"))
        keep = la < ant
        la, a, b = np.r_[la[keep], ant, 90.0], np.r_[a[keep], 1.0, 1.0], np.r_[b[keep], 1.0, 1.0]
    else:
        la, a, b = np.r_[0.0, la, 90.0], np.r_[0.0, a, a[-1]], np.r_[0.0, b, b[-1]]
    a = np.maximum.accumulate(a)     # ice sheets are poleward-contiguous: never less ice nearer the pole
    b = np.minimum(np.maximum.accumulate(b), a)
    return la, a, b


def _progress_curve(start_ka):
    """Retreat progress P(t): 0 at the onset of deglaciation, 1 at the start era; sourced rate phases."""
    t_on = get("terrain.deglaciation_onset_ka")
    ba0, ba1 = get("terrain.ba_window_ka")
    t = np.linspace(t_on, start_ka, _TABLE_STEPS)
    rate = np.where(t > ba0, get("terrain.retreat_early_m_per_yr"),
                    np.where(t > ba1, get("terrain.retreat_ba_m_per_yr"), get("terrain.retreat_yd_m_per_yr")))
    dist = np.r_[0.0, np.cumsum(0.5 * (rate[1:] + rate[:-1]) * -np.diff(t) * YR_PER_KA)]
    return t, dist / dist[-1]


class _IceStory:
    """The seeded ice-sheet story for this map: one draw u decides how far toward the equator ice reached."""

    def __init__(self, spec, lat_deg):
        g = _gen(spec, "ice")
        self.hemi = 1 if lat_deg >= 0 else -1
        self.la, self.a, self.b = _ice_tables(self.hemi)
        self.u = float(g.random())
        self.tilt = math.radians(float(g.uniform(-1, 1)) * get("terrain.margin_tilt_deg"))
        self.lam = _u(g, "terrain.nye_lambda_m")
        self.start = spec.start_ka
        self.t_curve, self.p_curve = _progress_curve(spec.start_ka)
        self.g = g
        self.fine = np.linspace(0.0, 90.0, _LAT_TABLE_STEPS)
        self.a_f = np.interp(self.fine, self.la, self.a)
        self.b_f = np.interp(self.fine, self.la, self.b)

    def P(self, t_ka):
        return float(np.interp(-t_ka, -self.t_curve, self.p_curve))

    def margin_lat(self, t_ka):
        """|latitude| of the ice margin at time t (None if no ice sheet at this longitude-sector draw)."""
        f = self.a_f - (self.a_f - self.b_f) * self.P(t_ka)
        idx = np.nonzero(f > self.u)[0]
        return None if idx.size == 0 else float(self.fine[idx[0]])

    def direction(self):
        """Unit vector (x east, z south) pointing toward the ice (poleward, tilted)."""
        return math.sin(self.tilt), -self.hemi * math.cos(self.tilt)

    def to_metres(self, dlat):
        return dlat * M_PER_DEG_LAT / math.cos(self.tilt)

    def free_ka(self, lat_abs):
        """When each cell lost its ice sheet (ka): +inf never glaciated, -inf still ice at the start."""
        a = np.interp(lat_abs, self.la, self.a)
        b = np.interp(lat_abs, self.la, self.b)
        out = np.full(lat_abs.shape, np.inf, np.float64)
        gl = a > self.u
        still = gl & (b > self.u)
        mid = gl & ~still
        pstar = (a[mid] - self.u) / np.maximum(a[mid] - b[mid], 1e-12)
        out[mid] = np.interp(pstar, self.p_curve, self.t_curve)
        out[still] = -np.inf
        return out


def _phi(spec, ice, X, Z, h_reg, lobe):
    """Distance toward the ice (m), bent into lobes and steered by regional relief."""
    dx, dz = ice.direction()
    return (X * dx + Z * dz + get("terrain.lobe_amplitude_m") * lobe
            - get("terrain.lobe_topo_steer") * (h_reg - float(h_reg.mean())))


def _nye(lam, d):
    return np.sqrt(lam * np.maximum(d, 0.0))


def _margin_shape(d0, bed_reg, lam, cell):
    """Bend a regional ice-margin line to the bed (coarse grid).

    d0 is the distance inside the regional margin line (m, negative in front of it) and bed_reg the regional
    bed. The level the ice front rests on (the lowland floor read along the margin band) is carried to every
    cell from its nearest band cell. Where the regional bed lies delta m below that level the front moves
    delta^2 / lambda further out (the Nye profile regains the margin level over that distance); where it lies
    above, the front stops that much short. Returns the shaped distance (positive = under ice) and the
    margin level field.
    """
    w = get("terrain.margin_band_m")
    band = np.abs(d0) < w
    if not band.any():                                     # margin line off the map: use its nearest edge
        band = d0 < d0.min() + w
    win = max(3, int(get("terrain.margin_floor_window_m") / cell) | 1)
    floor = ndi.minimum_filter(bed_reg, size=win, mode="nearest")
    floor = ndi.gaussian_filter(floor, w / cell, mode="nearest")
    _, (ir, ic) = ndi.distance_transform_edt(~band, return_indices=True)
    level = floor[ir, ic]
    delta = level - bed_reg
    return d0 + np.sign(delta) * delta * delta / lam, level


def _shaped_margin(h, d0, lam, fc, n, cell):
    """Full-resolution shaped margin distance and regional bed for a margin line given by d0 (fine grid)."""
    cell_c = cell * fc
    reg_c = ndi.gaussian_filter(_down(h, fc), get("terrain.ice_surface_smooth_m") / cell_c, mode="nearest")
    d0_c = _down(d0, fc)
    d_eff_c, _ = _margin_shape(d0_c, reg_c, lam, cell_c)
    shift = _up(d_eff_c - d0_c, fc, n, order=1)
    return (d0 + shift).astype(np.float32), _up(reg_c, fc, n, order=1)


def _thomas_points(gen, zone, density_km2, cell):
    """Clustered points in `zone` (Thomas cluster process): cluster centres are a Poisson process over the zone
    with the sourced ponds-per-cluster, each centre gets a Poisson number of ponds spread by a Gaussian of
    the sourced s.d.; ponds that land outside the zone are dropped. Returns (rows, cols) arrays."""
    empty = np.zeros(0, np.int64), np.zeros(0, np.int64)
    idx = np.flatnonzero(zone)
    if idx.size == 0:
        return empty
    n1 = zone.shape[1]
    mu = get("terrain.kettle_cluster_mean")
    sd = get("terrain.kettle_cluster_sd_m") / cell
    n_par = int(gen.poisson(density_km2 * idx.size * cell * cell * KM2_PER_M2 / mu))
    if n_par == 0:
        return empty
    par = idx[gen.integers(0, idx.size, n_par)]
    counts = gen.poisson(mu, n_par)
    tot = int(counts.sum())
    if tot == 0:
        return empty
    pr = np.repeat(par // n1, counts) + gen.normal(0.0, sd, tot)
    pc = np.repeat(par % n1, counts) + gen.normal(0.0, sd, tot)
    r = np.clip(np.rint(pr), 0, zone.shape[0] - 1).astype(np.int64)
    c = np.clip(np.rint(pc), 0, n1 - 1).astype(np.int64)
    keep = zone[r, c]
    return r[keep], c[keep]


def _pareto_radius(gen, key, k):
    """k radii from the bounded power law P(R > r) ~ r^-2(b-1) between the limits in ledger entry `key`
    (b from terrain.pothole_area_powerlaw_b: basin counts fall as area^-b)."""
    rmin, rmax = get(key)
    a = 2.0 * (get("terrain.pothole_area_powerlaw_b") - 1.0)
    u = gen.random(k)
    return (rmin ** -a - u * (rmin ** -a - rmax ** -a)) ** (-1.0 / a)


def _ice_history(spec, ice, lat_eff_c, bed_c, cell_c):
    """Retreat, isostatic depression with delayed rebound (ELRA), and proglacial lakes on the coarse grid."""
    steps = int(get("terrain.history_steps"))
    t_on = get("terrain.deglaciation_onset_ka")
    times = np.linspace(t_on, spec.start_ka, steps + 1)
    ratio = get("terrain.rho_ice") / get("terrain.rho_mantle")
    tau = get("terrain.rebound_tau_yr")
    labs = np.abs(lat_eff_c)
    n0, n1 = bed_c.shape
    edge = _edge_mask(bed_c.shape)

    def thick(t):
        m = ice.margin_lat(t)
        if m is None:
            return np.zeros_like(bed_c), None
        return _nye(ice.lam, ice.to_metres(labs - m)) * (labs > m), m

    sig = get("terrain.flexural_length_m") / cell_c

    ff = max(1, int(sig // 4))          # the plate response is smooth: work at a quarter of its length scale

    def equilibrium(H):
        """Equilibrium depression under the load, spread by the stiffness of the plate (ELRA-style)."""
        e = ndi.gaussian_filter(_down(ratio * H, ff), sig / ff, mode="nearest")
        return _up(e, ff, H.shape[0], order=1).astype(np.float64)

    H0, _ = thick(times[0])
    D = equilibrium(H0)                 # in equilibrium after ~7 kyr at the LGM position
    depth_max = np.zeros(bed_c.shape)
    lake_union = np.zeros(bed_c.shape, bool)
    live = np.zeros(bed_c.shape, bool)
    lakes = {}                          # lake id -> record; a lake keeps its id while it overlaps itself
    prev_id = np.zeros(bed_c.shape, np.int64)
    next_id = 1
    min_d = get("terrain.lake_min_depth_m")
    min_a = get("terrain.lake_min_area_km2")
    cell_km2 = cell_c * cell_c * KM2_PER_M2
    for k in range(1, steps + 1):
        t = times[k]
        H, m = thick(t)
        D += (equilibrium(H) - D) * (1.0 - math.exp(-(times[k - 1] - t) * YR_PER_KA / tau))
        wall = H > 0
        cur_id = np.zeros(bed_c.shape, np.int64)
        if not wall.any() or wall.all():
            prev_id = cur_id
            continue
        surf = bed_c - D
        hw = np.where(wall, np.inf, surf)
        outlet = (edge | (surf < 0)) & ~wall
        f = _fill(hw, outlet)
        depth = np.where(wall, 0.0, f - surf)
        lab, nl = ndi.label(depth > min_d, structure=np.ones((3, 3)))
        if nl:
            areas = np.bincount(lab.ravel(), minlength=nl + 1) * cell_km2
            big = np.nonzero(areas >= min_a)[0]
            big = big[big > 0]
        else:
            big = np.zeros(0, np.int64)
        if big.size == 0:
            prev_id = cur_id
            continue
        keep = np.isin(lab, big)
        lake_union |= keep
        np.maximum(depth_max, np.where(keep, depth, 0.0), out=depth_max)
        if k == steps:
            live = keep.copy()
        rec, _ = _receivers(f.ravel(), outlet.ravel(), n0, n1, cell_c)
        labr = lab.ravel()
        keepr = keep.ravel()
        for L in big:
            cells = np.flatnonzero(labr == L)
            old = prev_id.ravel()[cells]
            old = old[old > 0]
            if old.size:
                lid = int(np.bincount(old).argmax())
            else:
                lid = next_id
                next_id += 1
            cur_id.ravel()[cells] = lid
            # outlet route: follow steepest descent out of the lake to the map edge or the next lake
            i = int(cells[0])
            guard = 0
            while labr[i] == L and rec[i] != i and guard < n0 * n1:
                i = int(rec[i])
                guard += 1
            path, enters = [], None
            if labr[i] != L:
                path = [i]
                while rec[i] != i and guard < n0 * n1:
                    i = int(rec[i])
                    guard += 1
                    if labr[i] > 0 and labr[i] != L and keepr[i]:
                        enters = i
                        break
                    path.append(i)
            r = lakes.setdefault(lid, {"area_km2": 0.0, "first_ka": float(t), "live": False, "path": []})
            if areas[L] >= r["area_km2"]:       # the overflow route used at the lake's greatest extent
                r.update(area_km2=float(areas[L]), path=path, enters=enters,
                         level_depressed_m=float(f.ravel()[cells[0]]))
            r.update(t_ka=float(t), live=(k == steps))
        prev_id = cur_id
    return D, lake_union, depth_max, live, list(lakes.values())


# =====================================================================================================
# 5. Deglaciated landforms (full resolution)
# =====================================================================================================

def _carve_spillways(spec, h, lakes, fc, gen, glac_mask_out):
    """Cut a trench (sourced width and depth) along the outlet path of every large proglacial lake."""
    n, cell = spec.N, spec.cell_m
    thr = get("terrain.spillway_lake_km2")
    slope_w = get("terrain.spillway_wall_slope")
    up = ndi.gaussian_filter(h, get("terrain.valley_smooth_m") / cell, mode="nearest")
    out = []
    deltas = []
    for L in sorted(lakes, key=lambda r: -r["area_km2"]):
        if L["area_km2"] < thr or len(L["path"]) < 2:
            continue
        Wd = _u(gen, "terrain.spillway_width_m")
        Dp = _u(gen, "terrain.spillway_depth_m")
        nc = -(-n // fc)
        pr = np.array([p // nc for p in L["path"]], float)
        pc = np.array([p % nc for p in L["path"]], float)
        # coarse cell centres -> fine index space, densified to half a fine cell
        fr, fcl = (pr + 0.5) * fc - 0.5, (pc + 0.5) * fc - 0.5
        if fr.size > 3:                       # remove the D8 stair-steps of the coarse route
            fr = ndi.gaussian_filter1d(fr, get("terrain.mask_blend_cells"), mode="nearest")
            fcl = ndi.gaussian_filter1d(fcl, get("terrain.mask_blend_cells"), mode="nearest")
        seg = np.hypot(np.diff(fr), np.diff(fcl))
        s = np.r_[0.0, np.cumsum(seg)]
        ss = np.arange(0.0, s[-1] + 0.5, 0.5)
        rr = np.clip(np.round(np.interp(ss, s, fr)).astype(int), 0, n - 1)
        cc = np.clip(np.round(np.interp(ss, s, fcl)).astype(int), 0, n - 1)
        key = rr * n + cc
        _, first = np.unique(key, return_index=True)
        o = np.sort(first)
        rr, cc = rr[o], cc[o]
        floor = np.minimum.accumulate(up[rr, cc] - Dp)          # floor only falls downstream
        reach = Wd / 2 + Dp / slope_w
        pad = int(reach / cell) + 2
        i0, i1 = max(0, rr.min() - pad), min(n, rr.max() + pad + 1)
        j0, j1 = max(0, cc.min() - pad), min(n, cc.max() + pad + 1)
        sub = np.ones((i1 - i0, j1 - j0), bool)
        sub[rr - i0, cc - j0] = False
        dist, (ir, ic) = ndi.distance_transform_edt(sub, sampling=cell, return_indices=True)
        fl = np.full(sub.shape, np.nan, np.float32)
        fl[rr - i0, cc - j0] = floor
        fnear = fl[ir, ic]
        carved = fnear + np.maximum(dist - Wd / 2, 0.0) * slope_w
        win = h[i0:i1, j0:j1]
        np.minimum(win, carved.astype(np.float32), out=win)
        glac_mask_out[i0:i1, j0:j1] |= dist <= Wd / 2
        xs = (cc + 0.5) * cell - spec.half_m
        zs = (rr + 0.5) * cell - spec.half_m
        step = max(1, len(xs) // _POLYLINE_MAX_POINTS)
        out.append({"width_m": Wd, "depth_m": Dp, "lake_area_km2": L["area_km2"], "drained_ka": L["t_ka"],
                    "live_at_start": L["live"], "length_m": float(s[-1] * cell),
                    "polyline_m": np.c_[xs[::step], zs[::step]].round(1).tolist()})
        if L["enters"] is not None:
            deltas.append((L["enters"] // nc, L["enters"] % nc))
    return out, deltas


def _band_texture(gen, n, cell, key_len, angle=0.0, aniso=1.0, ridged=False):
    lo, hi = get(key_len)
    t = _spectral(gen, n, cell, get("terrain.topo_beta_surface"), lam_short=lo / (2 * math.pi),
                  lam_long=hi / (2 * math.pi), angle=angle, aniso=aniso)
    if ridged:
        t = (1.0 - np.abs(t)) ** 2
        t = ((t - t.mean()) / t.std()).astype(np.float32)
    return t


# =====================================================================================================
# 6. Snowline and mountain glaciers
# =====================================================================================================

def _ela(lat_abs, start_ka_offset_c, lgm=False):
    """Equilibrium-line altitude (m): where summer free-air temperature equals Ohmura's ELA temperature.

    Summer sea-level temperature from the North et al. (1981) zonal fit; lapse rate from the standard
    atmosphere; 12 ka offset from the ledger; LGM snowline lowered by the sourced depression.
    """
    x = np.sin(np.radians(lat_abs))
    p2 = 0.5 * (3 * x * x - 1)
    amp = math.hypot(get("terrain.north_a11_c"), get("terrain.north_b11_c"))
    t_jja = get("terrain.north_t0_c") + get("terrain.summer_mean_factor") * amp * x + get("terrain.north_t2_c") * p2
    a, b, c = get("terrain.ohmura_coeffs")
    P = get("terrain.ela_precip_mm")
    t_ela = (-b + math.sqrt(b * b - 4 * c * (a - P))) / (2 * c)
    lapse = get("terrain.lapse_rate_c_per_m")
    modern = (t_jja - t_ela) / lapse
    if lgm:
        return modern - get("terrain.ela_lgm_depression_m")
    return modern + start_ka_offset_c / lapse


def _glacier_mask(h, ela_rows, slope, smooth_valley, exclude, cell, mountain):
    """Glacier cover from a snowline: accumulation above the ELA, tongues down valleys until the area
    below the ELA makes up 1 - AAR of each glacier system.

    Only mountain ground (local relief above the Hammond mountain class) starts glaciers: lowland
    above the snowline outside an ice-sheet sector stays bare, because the ice-sheet reconstruction
    says that sector held no ice (too dry), and the rule must not contradict it."""
    ela = ela_rows[:, None] if np.ndim(ela_rows) == 1 else ela_rows
    acc = (h >= ela) & (h > 0) & (slope < get("terrain.ice_max_slope")) & ~exclude & mountain
    if acc.sum() < 2:
        return np.zeros(h.shape, bool)
    target = acc.sum() / get("terrain.aar")
    valley = (h < smooth_valley) & (h > 0) & (slope < get("terrain.ice_max_slope")) & ~exclude
    below = ela - h
    lo, hi = 0.0, float(np.max(np.where(valley & (below > 0), below, 0.0)))
    keep = acc
    for _ in range(int(get("terrain.bisection_steps"))):
        mid = 0.5 * (lo + hi)
        cand = acc | (valley & (below > 0) & (below <= mid))
        lab, _ = ndi.label(cand, structure=np.ones((3, 3)))
        ids = np.unique(lab[acc])
        k = np.isin(lab, ids[ids > 0])
        if k.sum() < target:
            lo, keep = mid, k
        else:
            hi = mid
    return keep


def _glacier_thickness(mask, cell, lam):
    """Volume-area scaling (Bahr et al. 1997) per glacier, spread as sqrt(distance from its edge), capped by the
    perfectly plastic profile sqrt(lambda x distance) so ice-cap-sized bodies do not get valley-glacier thickness
    scaling (terrain.glacier_thickness_cap)."""
    lab, nl = ndi.label(mask, structure=np.ones((3, 3)))
    if nl == 0:
        return np.zeros(mask.shape, np.float32), []
    edt = np.sqrt(ndi.distance_transform_edt(mask, sampling=cell))
    idx = np.arange(1, nl + 1)
    area_km2 = ndi.sum(np.ones_like(edt), lab, idx) * cell * cell * KM2_PER_M2
    mean_edt = ndi.mean(edt, lab, idx)
    hbar_m = get("terrain.bahr_c_km") * area_km2 ** (get("terrain.bahr_gamma") - 1.0) * M_PER_KM
    scale = np.minimum(hbar_m / np.maximum(mean_edt, 1e-9), math.sqrt(lam))
    hbar_m = scale * mean_edt
    scale = np.r_[0.0, scale]
    return (edt * scale[lab]).astype(np.float32), [
        {"area_km2": float(a), "mean_thickness_m": float(t)} for a, t in zip(area_km2, hbar_m) if a > 1.0]


def _fill_ice_holes(mask, h, thick):
    """Ice fills to a surface: a bare patch enclosed by a glacier stays bare only if its ground stands above
    the ice surface around it (a nunatak). Enclosed patches below that surface are ice-covered.
    Returns the new mask and thickness."""
    # Each successful pass covers at least one previously bare cell. Stop at
    # convergence, not eight passes: curved terrain exposed holes left by that cap.
    for _ in range(mask.size):
        holes = ndi.binary_fill_holes(mask) & ~mask
        if not holes.any():
            break
        lab, nl = ndi.label(holes)
        ring = ndi.binary_dilation(holes, structure=np.ones((3, 3))) & mask
        ring_lab = ndi.grey_dilation(lab, size=(3, 3)) * ring
        surf = ndi.mean(h + thick, ring_lab, np.arange(1, nl + 1))   # mean ice-surface height around each hole
        s_full = np.r_[0.0, np.nan_to_num(surf, nan=-1e9)][lab]
        cover = holes & (h < s_full)
        if not cover.any():
            break
        mask = mask | cover
        thick = np.where(cover, s_full - h, thick).astype(np.float32)
    return mask, thick


def _cirques(spec, h, lgm_mask, ela, vsm, gen):
    """Cut cirques where Ice Age valley heads crossed the LGM snowline (cirque floors lie near the ELA).

    Sites: valley cells (below the 2 km mean) inside the LGM glacier cover, within half a cirque amplitude
    of the ELA, thinned to one per cirque length. Each cirque is an amphitheatre: a floor at the site's height
    whose wall rises to the sourced amplitude at the sourced length; the ground is cut down to it, never
    raised. Ridges between neighbouring cirques and troughs are what is left standing (aretes, horns)."""
    cell = spec.cell_m
    Lc = _u(gen, "terrain.cirque_length_m")
    A = _u(gen, "terrain.cirque_amplitude_m")
    band = get("terrain.cirque_floor_at_ela") * A / 2
    site = lgm_mask & (h < vsm) & (np.abs(h - ela[:, None]) < band)
    if not site.any():
        return h, {"count": 0, "length_m": Lc, "amplitude_m": A}
    k = max(3, int(round(Lc / cell)) | 1)
    # one site per cirque length: the lowest valley cell in each window (the floor)
    score = np.where(site, h, np.inf)
    rr, cc = np.nonzero(site & (score <= ndi.minimum_filter(score, size=k, mode="nearest")))
    r = Lc / 2 / cell
    rc = int(math.ceil(2 * r))
    n = h.shape[0]
    out = h.copy()
    for i, j in zip(rr, cc):
        i0, i1, j0, j1 = max(0, i - rc), min(n, i + rc + 1), max(0, j - rc), min(n, j + rc + 1)
        yy, xx = np.ogrid[i0:i1, j0:j1]
        dist = np.sqrt((yy - i) ** 2 + (xx - j) ** 2) / r
        bowl = h[i, j] + A * dist ** 2                       # floor at the site, amplitude A at the rim
        out[i0:i1, j0:j1] = np.minimum(out[i0:i1, j0:j1], bowl)
    return out, {"count": int(rr.size), "length_m": Lc, "amplitude_m": A}


def _troughs(h, mask, cell, lgm_thick):
    """Carve U-shaped troughs where Ice Age glaciers flowed: valley floors widen and are overdeepened, walls
    steepen. The U part of the cross-profile reaches as high as the ice that filled the trough."""
    if not mask.any():
        return h
    half, wall0 = get("terrain.trough_scale_m")
    size = max(3, int(2 * half / cell) | 1)
    floor = ndi.gaussian_filter(ndi.minimum_filter(h, size=size, mode="nearest"), half / cell / 2, mode="nearest")
    w = ndi.gaussian_filter(mask.astype(np.float32), half / cell, mode="nearest")
    H = ndi.gaussian_filter(lgm_thick, half / cell, mode="nearest")
    wall = np.maximum(H, wall0)
    e = np.maximum(h - floor, 0.0)
    u = np.exp(-e / wall)                                   # 1 on the valley floor, 0 high on the walls
    deep = get("terrain.overdeepening_frac") * H * u        # rock basins under the thickest ice
    return (h - w * (e * u + deep)).astype(np.float32)


# =====================================================================================================
# Main entry
# =====================================================================================================

def _checks(spec, h, tect, glac, ice_th, st, fe):
    """Report-only comparisons with sourced ranges (CHECKS, never targets)."""
    cell = spec.cell_m
    rz = _local_relief(_down(h, fe), cell * fe)
    rz_f = _up(rz, fe, spec.N, order=0)
    out = {"local_relief_median_m": {}, "range_over_relief": {}}
    for k, name in enumerate(TECTONIC_NAMES):
        zone = tect == k
        if zone.sum() > 100:
            r = float(np.median(rz_f[zone]))
            p1, p99 = np.percentile(h[zone], [1, 99])
            out["local_relief_median_m"][name] = round(r, 1)
            out["range_over_relief"][name] = round(float((p99 - p1) / max(r, 1e-6)), 2)
    out["reference_range_over_relief_mountains"] = "1.25-1.51 (1-99% range / 10-km relief, three ~80 km DEM windows)"
    sw = [x["width_m"] for x in st.get("spillways", [])]
    sd = [x["depth_m"] for x in st.get("spillways", [])]
    (w0, w1), (d0, d1) = get("terrain.spillway_width_m"), get("terrain.spillway_depth_m")
    out["spillways_within_sourced_size"] = bool(all(w0 <= w <= w1 for w in sw) and all(d0 <= d <= d1 for d in sd))
    out["volcano_h_over_w"] = [round(v["h_over_w"], 3) for v in st.get("volcanoes", [])]
    out["volcano_h_over_w_sourced_range"] = list(get("terrain.volcano_hw_ratio")[::2])
    out["max_ice_thickness_m"] = float(ice_th.max())
    out["highest_peak_m"] = float(h.max())
    return out


def make_terrain(spec: WorldSpec, lat_deg: float) -> Terrain:
    """Build the terrain of one seeded world at the given map-centre latitude (degrees, north positive)."""
    n, cell = spec.N, spec.cell_m
    X, Z = coords(spec)
    st = _roll_setting(_gen(spec, "setting"))
    st["lat_deg"] = float(lat_deg)
    st["start_ka"] = float(spec.start_ka)

    # ---- bedrock
    h, tect, W, fe = _bedrock(spec, st, X, Z)

    lat_rows = (lat_deg - (Z[:, 0] / M_PER_DEG_LAT)).astype(np.float64)       # z is south
    lat_abs_rows = np.abs(lat_rows)
    slope = _slope(h, cell)
    vsm = ndi.gaussian_filter(h, get("terrain.valley_smooth_m") / cell, mode="nearest")

    # ---- Ice Age mountain glaciers carved troughs (LGM snowline)
    ice = _IceStory(spec, lat_deg)
    ela_lgm = _ela(lat_abs_rows, 0.0, lgm=True)
    mountain = _mountain_mask(h - st["province_level_m"], cell, fe, n)
    lgm_glac = _glacier_mask(h, ela_lgm, slope, vsm, np.zeros((n, n), bool), cell, mountain)
    if lgm_glac.any():
        lgm_th, _ = _glacier_thickness(lgm_glac, cell, ice.lam)
        lgm_glac, lgm_th = _fill_ice_holes(lgm_glac, h, lgm_th)
        h, st["cirques"] = _cirques(spec, h, lgm_glac, ela_lgm, vsm, _gen(spec, "cirques"))
        h = _troughs(h, lgm_glac, cell, lgm_th)
    st["lgm_glacier_share"] = float(lgm_glac.mean())

    # ---- ice-sheet story
    fc = max(1, int(round(get("terrain.history_cell_m") / cell)))
    cell_c = cell * fc
    nc = -(-n // fc)
    Xc, Zc = _down(X, fc), _down(Z, fc)
    bed_c = _down(h, fc)
    reg_c = ndi.gaussian_filter(bed_c, get("terrain.lobe_wavelength_m") / 4.0 / cell_c, mode="nearest")
    lobe_c = _spectral(ice.g, nc, cell_c, get("terrain.topo_beta_surface"),
                       lam_short=get("terrain.lobe_wavelength_m") / (2 * math.pi))
    phi_c = _phi(spec, ice, Xc, Zc, reg_c, lobe_c)
    dlat = ice.hemi * phi_c * math.cos(ice.tilt) / M_PER_DEG_LAT
    lat_eff_c = lat_deg + dlat
    phi = _up(phi_c, fc, n, order=1)
    lat_eff = lat_deg + ice.hemi * phi * math.cos(ice.tilt) / M_PER_DEG_LAT
    free = ice.free_ka(np.abs(lat_eff))                                    # ka, +inf never, -inf still ice
    ever = np.isfinite(free) | (free == -np.inf)
    deglac = np.isfinite(free)
    st_ice = {"hemisphere": "N" if ice.hemi > 0 else "S", "sector_draw_u": ice.u,
              "ice_frac_lgm_at_centre": float(np.interp(abs(lat_deg), ice.la, ice.a)),
              "ice_frac_12ka_at_centre": float(np.interp(abs(lat_deg), ice.la, ice.b)),
              "margin_tilt_deg": math.degrees(ice.tilt), "nye_lambda_m": ice.lam,
              "lgm_margin_lat": ice.margin_lat(get("terrain.deglaciation_onset_ka")),
              "start_margin_lat": ice.margin_lat(spec.start_ka),
              "glaciated_share": float(ever.mean()), "ice_at_start_share": float((free == -np.inf).mean())}
    if deglac.any():
        st_ice["deglaciated_ka_range"] = [float(free[deglac].min()), float(free[deglac].max())]
    st["ice"] = st_ice

    glac = np.zeros((n, n), np.uint8)
    spill_mask = np.zeros((n, n), bool)
    lake_full = np.zeros((n, n), bool)
    live_full = np.zeros((n, n), bool)
    hummock = np.zeros((n, n), bool)
    sand = np.zeros((n, n), bool)
    D_full = np.zeros((n, n), np.float32)
    gl = _gen(spec, "landforms")
    st["glacial_lakes"], st["spillways"] = [], []

    if ever.any():
        # -- till drape: drift fills bedrock hollows on gentle glaciated ground
        rz = _up(_local_relief(_down(h, fe), cell * fe), fe, n, order=1)
        gentle_w = np.clip(1.0 - rz / get("terrain.relief_hammond_mountain_m"), 0.0, 1.0)
        T_plain = _u(gl, "terrain.drift_m")
        T_shield = _u(gl, "terrain.drift_shield_m")
        Tmax = np.where(tect == SHIELD, T_shield, T_plain).astype(np.float32)
        hs = ndi.gaussian_filter(h, get("terrain.drape_scale_m") / cell, mode="nearest")
        h = (h + ever * gentle_w * np.clip(hs - h, 0.0, Tmax)).astype(np.float32)
        st["drift_m"] = {"plain_max": T_plain, "shield_max": T_shield}

        # -- history: depression, rebound, proglacial lakes
        bed_c = _down(h, fc)
        D_c, lake_c, depth_c, live_c, lakes = _ice_history(spec, ice, lat_eff_c, bed_c, cell_c)
        D_full = np.maximum(_up(D_c, fc, n, order=1), 0.0)
        # shoreline at full detail: coarse water depth corrected by the fine relief inside each coarse cell
        near = _up(ndi.binary_dilation(lake_c).astype(np.float32), fc, n, order=0) > 0.5
        depth_f = _up(depth_c, fc, n, order=1) - (h - _up(bed_c, fc, n, order=1))
        lake_full = near & (depth_f > get("terrain.lake_min_depth_m")) & deglac
        live_full = (_up(live_c.astype(np.float32), fc, n, order=1) > 0.5) & lake_full

        # -- lake floors: lake clay settles in the hollows under the water and smooths them; it does not
        #    plane down the higher ground, and the regional tilt left by uneven rebound stays
        if lake_full.any():
            keepr = get("terrain.lake_floor_relief_kept")
            reg_floor = ndi.gaussian_filter(h, get("terrain.valley_smooth_m") / cell, mode="nearest")
            fill = np.clip(reg_floor - h, 0.0, None) * (1.0 - keepr)
            wl = ndi.gaussian_filter(lake_full.astype(np.float32), get("terrain.mask_blend_cells"))
            h = (h + wl * fill).astype(np.float32)

        # -- spillways and deltas
        spills, deltas = _carve_spillways(spec, h, lakes, fc, gl, spill_mask)
        st["spillways"] = spills
        st["glacial_lakes"] = [{"area_km2": round(L["area_km2"], 1), "drained_ka": None if L["live"] else round(L["t_ka"], 2),
                                "still_dammed_at_start": L["live"]} for L in lakes]
        dmin, dmax = get("terrain.delta_radius_m")
        for (r, c) in deltas:
            rad = float(gl.uniform(dmin, dmax))
            ci, cj = int((r + 0.5) * fc), int((c + 0.5) * fc)
            rc = int(rad / cell) + 1
            i0, i1, j0, j1 = max(0, ci - rc), min(n, ci + rc + 1), max(0, cj - rc), min(n, cj + rc + 1)
            yy, xx = np.ogrid[i0:i1, j0:j1]
            sand[i0:i1, j0:j1] |= ((yy - ci) ** 2 + (xx - cj) ** 2) * cell * cell <= rad * rad

        # -- dead-ice moraine: stillstand belts and ice that climbed adverse slopes
        dx, dz = ice.direction()
        reg = ndi.gaussian_filter(h, get("terrain.regional_smooth_m") / cell, mode="nearest")
        gz, gx = np.gradient(reg, cell)
        adverse = -(gx * dx + gz * dz) > get("terrain.adverse_slope")     # rises in the ice-flow direction
        lowrel = gentle_w > 0.5                       # moraine, outwash and kettles are lowland landforms
        hummock |= deglac & adverse & lowrel
        stills = []
        ridge_zone = np.zeros((n, n), bool)
        ridge_dist = np.zeros((n, n), np.float32)        # shaped margin distance where a ridge belt lies
        ba1 = get("terrain.ba_window_ka")[1]
        for t_s in (ba1, spec.start_ka):
            m = ice.margin_lat(t_s)
            if m is None:
                continue
            # margin line shaped by the bed: lobes reach further down lowlands, stop short on uplands
            dist, _ = _shaped_margin(h, ice.to_metres(np.abs(lat_eff) - m), ice.lam, fc, n, cell)
            belt = _u(gl, "terrain.deadice_belt_m")
            reach = _u(gl, "terrain.outwash_reach_m")
            rbelt = _u(gl, "terrain.moraine_ridge_belt_m")
            if t_s == spec.start_ka:
                hummock |= deglac & lowrel & (dist < 0) & (dist >= -belt)
                front = deglac & (dist < -belt) & (dist >= -belt - reach)
            else:
                hummock |= deglac & lowrel & (dist >= 0) & (dist <= belt)
                front = deglac & (dist < 0) & (dist >= -reach)
            sand |= front & lowrel & (h < vsm) & (slope < get("terrain.gentle_slope"))
            rz_ = deglac & lowrel & (np.abs(dist) <= rbelt / 2)
            ridge_dist = np.where(rz_, dist, ridge_dist)
            ridge_zone |= rz_
            stills.append({"t_ka": t_s, "margin_lat": m, "belt_m": belt, "outwash_reach_m": reach,
                           "ridge_belt_m": rbelt})
        st["stillstands"] = stills

        # -- hummock texture
        if hummock.any():
            rel = _u(gl, "terrain.hummock_relief_m")
            ht = _band_texture(gl, n, cell, "terrain.hummock_wavelength_m")
            wh = ndi.gaussian_filter(hummock.astype(np.float32), get("terrain.mask_blend_cells"))
            h = (h + wh * ht * rel / get("terrain.relief_per_sd")).astype(np.float32)
            st["hummock_relief_m"] = rel

        # -- end-moraine ridges: arcuate ridges parallel to each stillstand margin (iso-lines of the shaped
        #    margin distance), sourced height and wavelength, phase warped so they are not ruler-straight
        if ridge_zone.any():
            lam_r = _u(gl, "terrain.moraine_ridge_wavelength_m")
            h_r = _u(gl, "terrain.moraine_ridge_height_m")
            jit = _spectral(gl, n, cell, get("terrain.topo_beta_surface"), lam_short=lam_r / (2 * math.pi))
            phase = ridge_dist / lam_r + get("terrain.moraine_ridge_jitter") * jit
            ridges = 0.5 * (1.0 + np.cos(2.0 * math.pi * phase))
            wr = ndi.gaussian_filter(ridge_zone.astype(np.float32), get("terrain.mask_blend_cells"))
            h = (h + wr * ridges * h_r).astype(np.float32)
            hummock |= ridge_zone
            st["moraine_ridges"] = {"height_m": h_r, "wavelength_m": lam_r}

        # -- kettles: clustered pothole complexes (Thomas process) in dead-ice moraine, larger pitted kettles on
        #    outwash, almost none on till plains, none on drained lake floors
        dens = get("terrain.kettle_density_km2")
        gentle_now = slope < get("terrain.gentle_slope")
        kett_zone = [(G_DEADICE, hummock & ~lake_full, dens, "terrain.kettle_radius_m"),
                     (G_OUTWASH, sand & ~hummock & ~lake_full, dens * get("terrain.kettle_density_other_frac"),
                      "terrain.kettle_radius_outwash_m"),
                     (G_TILL, deglac & lowrel & gentle_now & ~hummock & ~sand & ~lake_full,
                      dens * get("terrain.kettle_density_till_frac"), "terrain.kettle_radius_m")]
        dmin, dmax = get("terrain.kettle_depth_m")
        krows, kcols, kzone = [], [], []
        for code, zone, d, rkey in kett_zone:
            rr, cc = _thomas_points(gl, zone, d, cell)
            if rr.size == 0:
                continue
            rad = _pareto_radius(gl, rkey, rr.size) / cell
            dep = np.exp(gl.uniform(math.log(dmin), math.log(dmax), rr.size))
            _stamp_bowls(h, rr, cc, rad, dep)
            krows.append(rr)
            kcols.append(cc)
            kzone.append(np.full(rr.size, code, np.uint8))
        st["kettles"] = int(sum(r.size for r in krows))
        st["kettle_points"] = {"rows": np.concatenate(krows) if krows else np.zeros(0, np.int64),
                               "cols": np.concatenate(kcols) if kcols else np.zeros(0, np.int64),
                               "zone": np.concatenate(kzone) if kzone else np.zeros(0, np.uint8)}

        # -- dunes on part of the sand, crests across the ice-sheet wind
        if sand.any():
            wx, wz = -dx, -dz                                       # outflow from the ice ...
            rot = -1 if ice.hemi > 0 else 1                         # ... turned right (NH) / left (SH)
            wx, wz = -rot * wz, rot * wx
            wind_to = math.atan2(wz, wx)
            dune_cov = _band_texture(gl, n, cell, "terrain.outwash_reach_m")   # patch scale of dune fields
            thr = np.quantile(dune_cov[sand], 1.0 - get("terrain.dune_cover"))
            dunes = sand & (dune_cov > thr)
            if dunes.any():
                rel = _u(gl, "terrain.dune_relief_m")
                dt = _band_texture(gl, n, cell, "terrain.dune_wavelength_m", angle=wind_to + math.pi / 2,
                                   aniso=get("terrain.strike_anisotropy"), ridged=True)
                wd = ndi.gaussian_filter(dunes.astype(np.float32), get("terrain.mask_blend_cells"))
                h = (h + wd * dt * rel / get("terrain.relief_per_sd")).astype(np.float32)
            st["dunes"] = {"wind_from_deg_east_ccw_south": math.degrees(wind_to + math.pi) % 360,
                           "share_of_sand": float(dunes.sum() / max(sand.sum(), 1))}

        # residual isostatic depression at the start era
        h = (h - D_full).astype(np.float32)
        st["rebound_remaining_m"] = D_full

    # ---- ice still present: ice sheet
    ice_th = np.zeros((n, n), np.float32)
    m_now = ice.margin_lat(spec.start_ka)
    sheet = np.zeros((n, n), bool)
    if m_now is not None:
        # ice surface S = regional bed + Nye profile of the distance inside the bed-shaped margin; ice only
        # where S stands above the ground, so hills near the margin are nunataks and ice lingers in hollows
        d_in, reg_bed = _shaped_margin(h, ice.to_metres(np.abs(lat_eff) - m_now), ice.lam, fc, n, cell)
        inside = d_in > 0
        if inside.any():
            surf = reg_bed + _nye(ice.lam, d_in)
            ice_th = np.where(inside, np.maximum(surf - h, 0.0), 0.0).astype(np.float32)
            sheet = ice_th > 0
            st["ice"]["nunatak_share"] = float((inside & ~sheet).sum() / inside.sum())
            st["ice_surface_m"] = np.where(inside, surf, np.nan).astype(np.float32)

    # ---- mountain glaciers at the start era. This first pass uses the zonal snowline with an assumed
    #      precipitation; build_world() redraws them from each place's own climate (redraw_glaciers).
    slope = _slope(h, cell)
    vsm = ndi.gaussian_filter(h, get("terrain.valley_smooth_m") / cell, mode="nearest")
    ela_now = _ela(lat_abs_rows, get("terrain.summer_dt_12ka_c"))
    mountain = _mountain_mask(h - st["province_level_m"], cell, fe, n)
    st["_sheet_ice_m"] = ice_th.copy()
    st["_glacier_inputs"] = {"slope": slope, "valley_smooth": vsm, "mountain": mountain, "lam": ice.lam,
                             "glacial_no_ice": None}
    gmask = _glacier_mask(h, ela_now, slope, vsm, sheet, cell, mountain)
    gth, glaciers = _glacier_thickness(gmask, cell, ice.lam)
    ice_th = np.maximum(ice_th, gth)
    _, ice_th = _fill_ice_holes(ice_th > 0, h, ice_th)
    st["snowline"] = {"ela_start_m": float(ela_now[n // 2]), "ela_lgm_m": float(ela_lgm[n // 2]),
                      "glaciers": glaciers[:_LIST_MAX], "glacier_count": len(glaciers),
                      "rule": "summer free-air T (North 1981 fit + 12 ka offset, 6.5 C/km) = Ohmura ELA temperature"}

    # ---- classes
    gentle = slope < get("terrain.gentle_slope")
    glac[deglac & gentle] = G_TILL
    glac[deglac & hummock] = G_DEADICE
    glac[deglac & sand] = G_OUTWASH
    glac[lake_full & gentle] = G_LAKE
    glac[spill_mask] = G_SPILLWAY
    st["_glacier_inputs"]["glacial_no_ice"] = glac.copy()      # the ground class under any glacier
    glac[ice_th > 0] = G_ICE

    # ---- sea: only where the coast rule put open sea (an edge of the map beyond the coastline); ground
    #      below 0 joined to it is drowned. Low ground elsewhere stays land (a closed basin for hydro).
    sea = np.zeros((n, n), bool)
    if st.get("coast"):
        ang = math.radians(st["coast"]["seaward_deg"])
        ds = X * math.cos(ang) + Z * math.sin(ang) - st["coast"]["offset_m"]
        lab, nl = ndi.label(h < 0)
        seed_ids = np.unique(lab[(ds > 0) & (lab > 0)])
        edge = _edge_mask((n, n))
        seed_ids = np.intersect1d(seed_ids, np.unique(lab[edge & (lab > 0)]))
        sea = np.isin(lab, seed_ids)
    glac[sea & (ice_th <= 0)] = G_NONE

    deg_ka = np.where(np.isfinite(free), free, np.where(free == -np.inf, -1.0, 0.0)).astype(np.float32)
    st["deglaciation_ka"] = deg_ka
    st["live_lake_floor"] = live_full
    st["sea"] = sea
    st["sea_mask"] = sea                      # the name world.py passes to climate
    st["ice_sheet_present"] = bool(sheet.any())
    st["ice_wind_rule"] = get("terrain.ice_wind_rule")
    st["class_names"] = {"tectonic": TECTONIC_NAMES, "glacial": GLACIAL_NAMES}
    st["checks"] = _checks(spec, h, tect, glac, ice_th, st, fe)
    st["stats"] = {"height_min_m": float(h.min()), "height_max_m": float(h.max()),
                   "height_mean_m": float(h.mean()), "sea_share": float(sea.mean()),
                   "glacial_share": {GLACIAL_NAMES[i]: float((glac == i).mean()) for i in range(7)}}
    st["summary"] = _summary_line(st)
    st["kind"] = st["primary"]
    return Terrain(height=h.astype(np.float32), tectonic=tect, glacial=glac,
                   ice_thickness=ice_th.astype(np.float32), setting=st)



def redraw_glaciers(spec: WorldSpec, terrain: Terrain, temp_month_c: np.ndarray, precip_mm: np.ndarray) -> Terrain:
    """Mountain glaciers from each place's own climate, replacing the first-pass zonal snowline.

    The equilibrium line (ELA) sits where the summer temperature equals Ohmura's ELA temperature for the
    precipitation that actually falls there: P = a + bT + cT^2 (Ohmura, Kasser & Funk 1992), solved for T.
    A dry range needs a colder summer to keep ice, so its snowline is higher; a wet range keeps ice lower.
    Summer = the mean of the three warmest months of the cell (either hemisphere). The ELA height at a cell is
    its surface height plus (summer T - T_ELA) / lapse rate, smoothed to a regional surface because the
    snowline is a regional level, not a cell-by-cell one. Glaciers then grow from the accumulation area down
    valleys by the same AAR rule as the first pass. The ice sheet (if any) is untouched.

    temp_month_c and precip_mm must come from a climate built WITHOUT the first-pass mountain glaciers (only
    the ice sheet), so ice cannot make its own cold. Returns a new Terrain; the old one is not changed."""
    st = dict(terrain.setting)
    gi = st.get("_glacier_inputs")
    if gi is None:
        return terrain
    n, cell = spec.N, spec.cell_m
    h = terrain.height
    sheet_th = st["_sheet_ice_m"]
    sheet = sheet_th > 0
    tm = np.sort(np.asarray(temp_month_c, np.float32), axis=0)
    t_summer = tm[-3:].mean(axis=0)
    a, b, c = get("terrain.ohmura_coeffs")
    P = np.maximum(np.asarray(precip_mm, np.float64), 0.0)
    t_ela = (-b + np.sqrt(b * b - 4.0 * c * (a - P))) / (2.0 * c)
    lapse = get("terrain.lapse_rate_c_per_m")
    surf = h + sheet_th
    ela = surf + (t_summer - t_ela) / lapse
    ela = ndi.gaussian_filter(ela.astype(np.float32), get("terrain.ela_regional_smooth_m") / cell, mode="nearest")
    gmask = _glacier_mask(h, ela, gi["slope"], gi["valley_smooth"], sheet, cell, gi["mountain"])
    gth, glaciers = _glacier_thickness(gmask, cell, gi["lam"])
    ice_th = np.maximum(sheet_th, gth).astype(np.float32)
    _, ice_th = _fill_ice_holes(ice_th > 0, h, ice_th)
    glac = gi["glacial_no_ice"].copy()
    glac[ice_th > 0] = G_ICE
    if "sea" in st:
        glac[st["sea"] & (ice_th <= 0)] = G_NONE
    land = ~st.get("sea", np.zeros((n, n), bool))
    old = st.get("snowline", {})
    st["snowline"] = {"ela_lgm_m": old.get("ela_lgm_m"),
                      "ela_start_m_median": float(np.median(ela[land])) if land.any() else None,
                      "ela_start_m_range": [float(np.percentile(ela[land], 5)), float(np.percentile(ela[land], 95))]
                      if land.any() else None,
                      "first_pass_glacier_count": old.get("glacier_count"),
                      "glaciers": glaciers[:_LIST_MAX], "glacier_count": len(glaciers),
                      "rule": "local summer T (3 warmest months) = Ohmura ELA temperature for local precipitation"}
    st["stats"] = dict(st.get("stats", {}), glacial_share={GLACIAL_NAMES[i]: float((glac == i).mean()) for i in range(7)})
    return Terrain(height=h, tectonic=terrain.tectonic, glacial=glac, ice_thickness=ice_th, setting=st)
