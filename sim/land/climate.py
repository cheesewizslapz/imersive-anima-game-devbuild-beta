"""Climate for Land v2: latitude from the seed, then a sourced climate built cell by cell.

How it works, in plain words
  1. `pick_latitude` draws the map's latitude from where Earth's land actually is (land area per
     1-degree band), leaving out land that was ice cap at the start era.
  2. `make_climate` looks up the measured climate of land at that latitude and that distance from
     the sea (WorldClim 1970-2000, summarised in the ledger), shifts it to 12,000 years ago with the
     LGMR reconstruction, cools it with height by the standard lapse rate, lets mountains wring rain
     out of the prevailing wind (Smith & Barstad linear theory), cools air beside any ice sheet, and
     derives snow, growing degree days and a Koppen class as a check.
  3. Year-to-year noise parameters are exposed (`Climate.year_noise`) for the weather model. They are
     drawn only in "monthly" mode; in "daily" mode they are checks, so noise is never added twice.

Every number comes from land/ledger_climate.py through `get(name)`. The only randomness: the latitude
(rng "latitude"), the distance to an off-map sea when the map has none (rng "continentality"), and
the year noise draws (rng "climate").
"""
from __future__ import annotations

from dataclasses import dataclass, field
from functools import lru_cache
import math

import numpy as np
from scipy import fft as sfft
from scipy.ndimage import distance_transform_edt
from scipy.special import ndtr

from land.config import ANNUAL_DRAW_BLOCK_YEARS, WorldSpec, annual_draw_blocks, rng
from land.ledger import get

M_PER_KM = 1000.0
S_PER_H = 3600.0
KELVIN = 273.15
KM_PER_DEG_LAT = 111.195       # unit conversion: mean Earth radius 6371 km x pi / 180

KOPPEN_CODES = (
    "Af", "Am", "Aw",
    "BWh", "BWk", "BSh", "BSk",
    "Csa", "Csb", "Csc", "Cwa", "Cwb", "Cwc", "Cfa", "Cfb", "Cfc",
    "Dsa", "Dsb", "Dsc", "Dsd", "Dwa", "Dwb", "Dwc", "Dwd", "Dfa", "Dfb", "Dfc", "Dfd",
    "ET", "EF",
)
KOPPEN_SEA = -1
_KIDX = {c: i for i, c in enumerate(KOPPEN_CODES)}


# ------------------------------------------------------------------------------------------------
# Latitude
# ------------------------------------------------------------------------------------------------
def _latitude_weights() -> np.ndarray:
    """Ice-free land area per 1-degree signed band, with the start-era ice-cap clamp applied."""
    w = np.asarray(get("clim_land_area_by_lat_km2"), dtype=np.float64)
    south = get("clim_icecap_rule")["south_limit_deg"]
    lower_edges = np.arange(-90.0, 90.0, 1.0)
    w[lower_edges < south] = 0.0
    return w


def pick_latitude(spec: WorldSpec) -> float:
    """Latitude of the map centre in degrees (negative = south), drawn from Earth's ice-free land area.

    Each 1-degree band is chosen with probability proportional to its land area (WorldClim land mask,
    ledger clim_land_area_by_lat_km2); land that was ice cap at the start era (Koppen EF at 12 ka, and
    everything south of 60 S) is excluded. Within the band the latitude is uniform.
    """
    assert get("clim_lat_within_band") == "uniform"
    w = _latitude_weights()
    g = rng(spec, "latitude")
    band = int(g.choice(w.size, p=w / w.sum()))
    return float(-90.0 + band + g.random())


# ------------------------------------------------------------------------------------------------
# Day length
# ------------------------------------------------------------------------------------------------
def daylength_hours(day_of_year, lat_deg):
    """Hours from sunrise to sunset (CBM model, Forsythe et al. 1995), vectorised.

    Handles polar day (24 h) and polar night (0 h). `day_of_year` 1..365.
    """
    c = get("clim_cbm_daylength")
    J = np.asarray(day_of_year, dtype=np.float64)
    L = np.radians(np.asarray(lat_deg, dtype=np.float64))
    theta = c["c0"] + 2.0 * np.arctan(c["c1"] * np.tan(c["c2"] * (J - c["day0"])))
    phi = np.arcsin(c["obliq_sin"] * np.cos(theta))
    p = np.radians(c["p_deg"])
    arg = (np.sin(p) + np.sin(L) * np.sin(phi)) / (np.cos(L) * np.cos(phi))
    return 24.0 - (24.0 / np.pi) * np.arccos(np.clip(arg, -1.0, 1.0))


# ------------------------------------------------------------------------------------------------
# Table lookups (latitude band x distance from the sea)
# ------------------------------------------------------------------------------------------------
def _fill_table(raw, depth=0):
    """Turn a band x distance table with None holes into a dense float array.

    Holes take the nearest non-empty distance bin in the same band; a wholly empty band takes the
    nearest non-empty band (ledger clim_min_bin_area_km2 decided what counts as empty).
    """
    nb, nd = len(raw), len(raw[0])
    sample = next(v for row in raw for v in row if v is not None)
    tail = (len(sample),) if isinstance(sample, list) else ()
    out = np.full((nb, nd) + tail, np.nan)
    have = np.zeros((nb, nd), bool)
    for b in range(nb):
        for d in range(nd):
            if raw[b][d] is not None:
                out[b, d] = raw[b][d]
                have[b, d] = True
    for b in range(nb):
        idx = np.flatnonzero(have[b])
        if idx.size == 0:
            continue
        for d in range(nd):
            if not have[b, d]:
                out[b, d] = out[b, idx[np.argmin(np.abs(idx - d))]]
    full = have.any(1)
    fb = np.flatnonzero(full)
    for b in range(nb):
        if not full[b]:
            out[b] = out[fb[np.argmin(np.abs(fb - b))]]
    return out


@lru_cache(maxsize=None)
def _tables():
    """Dense climatology tables (computed once per process)."""
    t = {
        "tsl": _fill_table(get("clim_tsl_table_c")),
        "amp": _fill_table(get("clim_amp_table_c")),
        "lag": _fill_table(get("clim_lag_table_days")),
        "pann": _fill_table(get("clim_pann_table_mm")),
        "wind": _fill_table(get("clim_wind_speed_table_ms")),
        "share": _fill_table(get("clim_pshare_table")),
    }
    t["share"] = t["share"] / t["share"].sum(-1, keepdims=True)
    dt = np.array([np.nan if v is None else v for v in get("clim_dt12_by_lat_c")], dtype=np.float64)
    ok = np.flatnonzero(np.isfinite(dt))
    for i in np.flatnonzero(~np.isfinite(dt)):
        dt[i] = dt[ok[np.argmin(np.abs(ok - i))]]
    t["dt12"] = dt
    return t


def _band_weights(abs_lat):
    """Linear interpolation weights between 5-degree band centres for each |latitude|."""
    bw = get("clim_band_deg")
    nb = int(round(90.0 / bw))
    x = np.clip(np.asarray(abs_lat, dtype=np.float64) / bw - 0.5, 0.0, nb - 1.0)
    b0 = np.floor(x).astype(int)
    b1 = np.minimum(b0 + 1, nb - 1)
    return b0, b1, x - b0


def _row_tables(key, lat_rows):
    """Table `key` interpolated in latitude for each map row: shape (N, n_dist[, 12])."""
    tab = _tables()[key]
    b0, b1, f = _band_weights(np.abs(lat_rows))
    f = f.reshape((-1,) + (1,) * (tab.ndim - 1))
    return (1.0 - f) * tab[b0] + f * tab[b1]


def _dist_weights(dist_km):
    """Index and weight for linear interpolation in log(distance) between bin representatives."""
    rep = np.log(np.asarray(get("clim_dist_rep_km"), dtype=np.float64))
    x = np.log(np.clip(dist_km, np.exp(rep[0]), np.exp(rep[-1])))
    i0 = np.clip(np.searchsorted(rep, x, side="right") - 1, 0, rep.size - 2)
    f = (x - rep[i0]) / (rep[i0 + 1] - rep[i0])
    return i0, np.clip(f, 0.0, 1.0)


def _lookup(key, lat_rows, dist_km):
    """Per-cell value of a band x distance table: (N, N) or (12, N, N) for monthly shares."""
    rt = _row_tables(key, lat_rows).astype(np.float32)   # (N, nd[, 12])
    i0, f = _dist_weights(dist_km)                       # (N, N)
    f = f.astype(np.float32)
    rows = np.arange(dist_km.shape[0])[:, None]
    if rt.ndim == 3:
        out = np.empty((rt.shape[2],) + dist_km.shape, np.float32)
        for mo in range(rt.shape[2]):
            t = rt[:, :, mo]
            out[mo] = (1.0 - f) * t[rows, i0] + f * t[rows, i0 + 1]
        return out
    return (1.0 - f) * rt[rows, i0] + f * rt[rows, i0 + 1]


def _dt12_at(lat):
    """12 ka minus today's annual mean temperature (C) at a latitude (1-degree LGMR land medians)."""
    dt = _tables()["dt12"]
    centres = np.arange(-89.5, 90.0, 1.0)
    return np.interp(lat, centres, dt)


# ------------------------------------------------------------------------------------------------
# Continentality
# ------------------------------------------------------------------------------------------------
def _interior_distance_km(spec: WorldSpec, lat_deg: float) -> float:
    """Distance to the sea for a map with no sea on it, drawn from real land at this latitude.

    The coast must lie beyond the map's half-width, so the draw is from the land-area distribution of
    distance-to-coast in this latitude band, conditioned on being farther than that.
    """
    q = np.asarray(_dist_quantiles(lat_deg), dtype=np.float64)
    probs = np.linspace(0.0, 1.0, q.size)
    half_km = spec.half_m / M_PER_KM
    p0 = float(np.interp(half_km, q, probs)) if half_km < q[-1] else 1.0
    u = p0 + (1.0 - p0) * rng(spec, "continentality").random()
    return float(max(np.interp(u, probs, q), half_km))


def _dist_quantiles(lat_deg):
    raw = get("clim_dist_quantiles_km")
    bw = get("clim_band_deg")
    b = min(int(abs(lat_deg) // bw), len(raw) - 1)
    ok = [i for i, r in enumerate(raw) if r is not None]
    b = min(ok, key=lambda i: abs(i - b))
    return raw[b]


# ------------------------------------------------------------------------------------------------
# Physics helpers
# ------------------------------------------------------------------------------------------------
def _es_pa(t_c):
    c = get("clim_es_bolton")
    return 100.0 * c["a_hpa"] * np.exp(c["b"] * t_c / (t_c + c["c"]))


def _moist_lapse_k_per_m(t_c):
    k = get("clim_phys_consts")
    T = t_c + KELVIN
    es = _es_pa(t_c)
    rs = k["eps"] * es / (k["p_ref_pa"] - es)
    return k["g"] * (1.0 + k["Lv"] * rs / (k["Rd"] * T)) / (k["cp"] + k["Lv"] ** 2 * rs * k["eps"] / (k["Rd"] * T * T))


def _expected_excess(mean_c, sd_c, base_c):
    """E[max(T - base, 0)] for daily T ~ Normal(mean, sd): degree-days per day."""
    z = (mean_c - base_c) / sd_c
    return sd_c * np.exp(-0.5 * z * z) / math.sqrt(2.0 * math.pi) + (mean_c - base_c) * ndtr(z)


def _wind_for_lat(lat_deg):
    """Prevailing surface wind band, the direction it blows from, and a unit 'toward' vector (east, north)."""
    lo, hi = get("clim_wind_band_edges_deg")
    a = abs(lat_deg)
    band = "trades" if a < lo else ("westerlies" if a < hi else "polar_easterlies")
    hemi = "N" if lat_deg >= 0 else "S"
    frm = get("clim_wind_from_deg")[band][hemi]
    to = math.radians(frm + 180.0)
    return band, frm, (math.sin(to), math.cos(to))


# ------------------------------------------------------------------------------------------------
# Orographic precipitation (Smith & Barstad 2004 linear theory)
# ------------------------------------------------------------------------------------------------
def _orographic_multipliers(spec, height, t_ref_month_c, speed_ms, toward_en):
    """Monthly multipliers (12, N, N) on background precipitation from lift and rain shadow.

    Linear theory gives the extra precipitation rate P_LT while saturated air crosses the terrain.
    It applies while it precipitates, so the annual multiplier is max(r + P_LT, 0) / r with r the
    typical background rate during precipitation (ledger clim_event_rate_mm_h).
    """
    n = height.shape[0]
    cell = spec.cell_m
    tau = get("clim_lt_tau_s")
    tc, tf = tau["conversion"], tau["fallout"]
    nm = get("clim_lt_nm_per_s")
    k = get("clim_phys_consts")
    gamma = get("clim_lapse_c_per_km") / M_PER_KM
    r_event = get("clim_event_rate_mm_h")
    u = speed_ms * toward_en[0]             # east component
    vz = -speed_ms * toward_en[1]           # +z points south on the grid
    if speed_ms <= 0.0:
        return np.ones((12, n, n), np.float32)

    pad = int(math.ceil(get("clim_lt_pad_efolds") * speed_ms * (tc + tf) / cell))
    h = np.maximum(height, 0.0).astype(np.float32)
    h = h - np.float32(h.mean())          # only slopes matter; removing the mean keeps the FFT tidy
    hp = np.pad(h, pad, mode="reflect") if pad > 0 else h
    ny = sfft.next_fast_len(hp.shape[0], real=True)
    nx = sfft.next_fast_len(hp.shape[1], real=True)
    H = sfft.rfft2(hp, s=(ny, nx), workers=-1).astype(np.complex64)
    kx = (2.0 * np.pi * sfft.rfftfreq(nx, d=cell)).astype(np.float32)[None, :]
    lz = (2.0 * np.pi * sfft.fftfreq(ny, d=cell)).astype(np.float32)[:, None]
    sig = u * kx + vz * lz
    k2 = kx * kx + lz * lz
    with np.errstate(divide="ignore", invalid="ignore"):
        m2 = (nm * nm - sig * sig) / (sig * sig) * k2
    m2 = np.where(sig == 0.0, 0.0, m2)
    m = np.where(m2 >= 0.0, np.sign(sig) * np.sqrt(np.abs(m2)), 1j * np.sqrt(np.abs(m2))).astype(np.complex64)
    base = (1j * sig * H / ((1.0 + 1j * sig * tc) * (1.0 + 1j * sig * tf))).astype(np.complex64)
    base[sig == 0.0] = 0.0
    del H, m2, k2

    out = np.empty((12, n, n), np.float32)
    for mo in range(12):
        t = float(t_ref_month_c[mo])
        T = t + KELVIN
        rho_v = _es_pa(t) / (k["Rv"] * T)
        cw = rho_v * _moist_lapse_k_per_m(t) / gamma                 # kg m^-3
        hw = k["Rv"] * T * T / (k["Lv"] * gamma)                       # m
        P = sfft.irfft2(cw * base / (1.0 - 1j * m * hw), s=(ny, nx), workers=-1)
        p_lt = P[pad:pad + n, pad:pad + n] * S_PER_H                   # kg m^-2 s^-1 = mm/s -> mm/h
        out[mo] = np.maximum(r_event + p_lt, 0.0) / r_event
    return out


# ------------------------------------------------------------------------------------------------
# Koppen classification (check field)
# ------------------------------------------------------------------------------------------------
def _ice_influence(ice: np.ndarray, cell_m: float, efold_m: float) -> np.ndarray:
    """How strongly nearby ice holds each cell's air toward 0 C (0..1), scaled by how MUCH ice is near.

    The weight is the ice share of the surroundings, weighted by exp(-r / L), times the half-plane
    factor (ledger clim_ice_influence_halfplane): beside the straight margin of a big ice sheet half
    the footprint is ice, so the weight is 1 at the margin and fades over about L, as before. A few
    small ice caps cover a tiny share of the footprint and so barely cool the land around them.
    Cells beyond the map edge mirror the edge (ledger clim_ice_offmap_rule).
    Computed on a coarse grid (cell about L / 32) by FFT, then interpolated back: fast at full size.
    """
    n = ice.shape[0]
    f = max(1, int(round(efold_m / (get("clim_ice_influence_cells_per_efold") * cell_m))))
    nc = -(-n // f)
    pad_full = nc * f - n
    frac = np.pad(ice.astype(np.float32), ((0, pad_full), (0, pad_full)), mode="edge")
    frac = frac.reshape(nc, f, nc, f).mean(axis=(1, 3))
    lc = efold_m / (f * cell_m)                                    # e-fold in coarse cells
    reach = int(math.ceil(get("clim_ice_influence_reach_efolds") * lc))
    padded = np.pad(frac, reach, mode="symmetric")
    k = np.arange(-reach, reach + 1, dtype=np.float32)
    kern = np.exp(-np.hypot(k[:, None], k[None, :]) / lc)
    kern /= kern.sum()
    shape = [padded.shape[0] + kern.shape[0] - 1] * 2
    conv = sfft.irfft2(sfft.rfft2(padded, shape) * sfft.rfft2(kern, shape), shape)
    share = conv[2 * reach: 2 * reach + nc, 2 * reach: 2 * reach + nc]
    share = np.clip(share, 0.0, 1.0)
    # back to the fine grid: bilinear on coarse-cell centres
    pos = (np.arange(n, dtype=np.float64) + 0.5) / f - 0.5
    i0 = np.clip(np.floor(pos).astype(int), 0, nc - 1)
    i1 = np.clip(i0 + 1, 0, nc - 1)
    t = np.clip(pos - i0, 0.0, 1.0)
    rows = share[i0] * (1.0 - t)[:, None] + share[i1] * t[:, None]
    fine = rows[:, i0] * (1.0 - t)[None, :] + rows[:, i1] * t[None, :]
    return np.minimum(fine * get("clim_ice_influence_halfplane"), 1.0).astype(np.float32)


def koppen(temp_month_c, precip_month_mm, sea=None):
    """Koppen-Geiger class index per cell (Peel et al. 2007 rules); KOPPEN_SEA on sea cells."""
    r = get("clim_koppen_rules")
    T = temp_month_c
    P = precip_month_mm
    mat = T.mean(0)
    map_ = P.sum(0)
    thot = T.max(0)
    tcold = T.min(0)
    tmon10 = (T > r["tmon_thr"]).sum(0)
    # half-years as views (AMJJAS = months 3..8; ONDJFM = 9..11 and 0..2) to avoid copying (12,N,N) data
    a_sl, o1, o2 = slice(3, 9), slice(0, 3), slice(9, 12)
    summer_is_amjjas = T[a_sl].sum(0) >= T[o1].sum(0) + T[o2].sum(0)
    pa_sum = P[a_sl].sum(0)
    ps = np.where(summer_is_amjjas, pa_sum, map_ - pa_sum)
    pw = map_ - ps
    pa_min, pa_max = P[a_sl].min(0), P[a_sl].max(0)
    po_min = np.minimum(P[o1].min(0), P[o2].min(0))
    po_max = np.maximum(P[o1].max(0), P[o2].max(0))
    psdry = np.where(summer_is_amjjas, pa_min, po_min)
    pswet = np.where(summer_is_amjjas, pa_max, po_max)
    pwdry = np.where(summer_is_amjjas, po_min, pa_min)
    pwwet = np.where(summer_is_amjjas, po_max, pa_max)
    del pa_sum, pa_min, pa_max, po_min, po_max
    pdry = P.min(0)

    pth = 2.0 * mat + r["Pth_even"]
    pth = np.where(pw >= r["Pth_frac"] * map_, 2.0 * mat + r["Pth_winter"], pth)
    pth = np.where(ps >= r["Pth_frac"] * map_, 2.0 * mat + r["Pth_summer"], pth)

    out = np.full(mat.shape, -2, np.int8)
    # E
    is_e = thot < r["E_thot"]
    out[is_e & (thot > r["EF_thot"])] = _KIDX["ET"]
    out[is_e & (thot <= r["EF_thot"])] = _KIDX["EF"]
    # B
    is_b = ~is_e & (map_ < r["B_mult"] * pth)
    hot = mat >= r["h_mat"]
    bw = map_ < r["BW_mult"] * pth
    for code, msk in (("BWh", bw & hot), ("BWk", bw & ~hot), ("BSh", ~bw & hot), ("BSk", ~bw & ~hot)):
        out[is_b & msk] = _KIDX[code]
    rest = ~is_e & ~is_b
    # A
    is_a = rest & (tcold >= r["A_tcold"])
    af = pdry >= r["Af_pdry"]
    am = ~af & (pdry >= r["Am_a"] - map_ / r["Am_b"])
    out[is_a & af] = _KIDX["Af"]
    out[is_a & am] = _KIDX["Am"]
    out[is_a & ~af & ~am] = _KIDX["Aw"]
    # C and D
    is_c = rest & ~is_a & (tcold > r["CD_tcold"])
    is_d = rest & ~is_a & (tcold <= r["CD_tcold"])
    s = (psdry < r["s_psdry"]) & (psdry < pwwet / r["s_ratio"])
    w = ~s & (pwdry < pswet / r["w_ratio"])
    second = np.where(s, 0, np.where(w, 1, 2)).astype(np.int8)
    a = thot >= r["a_thot"]
    b = ~a & (tmon10 >= r["b_tmon10"])
    d = ~a & ~b & (tcold < r["d_tcold"])
    for grp, msk_grp in (("C", is_c), ("D", is_d)):
        for si, sec in enumerate("swf"):
            base = msk_grp & (second == si)
            third = {"a": a, "b": b}
            if grp == "D":
                third["d"] = d
                third["c"] = ~a & ~b & ~d
            else:
                third["c"] = ~a & ~b
            for t3, m3 in third.items():
                out[base & m3] = _KIDX[grp + sec + t3]
    if sea is not None:
        out[sea] = KOPPEN_SEA
    return out


# ------------------------------------------------------------------------------------------------
# Year-to-year noise
# ------------------------------------------------------------------------------------------------
@dataclass
class YearNoise:
    """Year-to-year spread for the weather model (stand-in values from R4/R5, calendar month order).

    mode "monthly": `draw_years` returns independent yearly draws (temperature anomaly per month and
    a precipitation multiplier). mode "daily": the daily generator already contains the year-to-year
    part, so `draw_years` refuses; `month_sd_c` and `daily_*` become checks the generator must pass.
    """
    spec: WorldSpec
    month_sd_c: np.ndarray            # (12,) sd of each monthly mean, calendar order for this hemisphere
    annual_sd_c: float
    precip_cv: float
    carryover_r: float
    daily_sd_c: np.ndarray            # (12,) daily anomaly sd (check in daily mode)
    daily_lag1_r: np.ndarray          # (12,) daily lag-1 r (check in daily mode)
    mode: str = "monthly"
    notes: str = ""

    def draw_years(self, n_years: int, *, start_year: int = 0):
        """Independent anomalies at absolute years, irrespective of query length/order.

        Fixed random-address blocks extend rather than repeat. The existing
        monthly distribution and the former 2,000-year prefix are preserved.
        This does not implement weather persistence or long-term climate change.
        """
        if self.mode != "monthly":
            raise ValueError("daily mode: the daily weather process carries the year-to-year spread; "
                             "drawing monthly noise as well would double-count it (design 33, 3.6 step 4)")
        n, segments = annual_draw_blocks(n_years, start_year)
        t, p = np.empty((n, 12), np.float32), np.empty(n, np.float32)
        out = 0
        for block, offset, take in segments:
            purpose = "climate" if block == 0 else f"climate:annual-block:{block}"
            g = rng(self.spec, purpose)
            bt = g.normal(0.0, 1.0, (ANNUAL_DRAW_BLOCK_YEARS, 12)) * self.month_sd_c[None, :]
            bp = np.maximum(g.normal(1.0, self.precip_cv, ANNUAL_DRAW_BLOCK_YEARS), 0.0)
            t[out:out+take], p[out:out+take] = bt[offset:offset+take], bp[offset:offset+take]
            out += take
        return {"temp_anom_c": t, "precip_mult": p}

    def implied_annual_sd_c(self) -> float:
        """Annual-mean spread from independent monthly draws (known to undershoot the measured value)."""
        return float(np.sqrt(np.sum(self.month_sd_c ** 2)) / 12.0)


# ------------------------------------------------------------------------------------------------
# Climate
# ------------------------------------------------------------------------------------------------
@dataclass
class Climate:
    """The map's climate. Arrays are (N, N) float32 unless noted; months are calendar order (0 = Jan)."""
    lat_deg: float
    hemisphere: str
    lat_rows_deg: np.ndarray            # (N,) latitude of each row, row 0 = north edge
    temp_mean_c: np.ndarray             # annual mean air temperature at the ground
    temp_amp_c: np.ndarray              # seasonal amplitude (half the swing)
    temp_peak_doy: np.ndarray           # day of year of the warmest point of the seasonal sinusoid
    temp_month_c: np.ndarray            # (12, N, N)
    precip_mm: np.ndarray               # annual
    precip_month_mm: np.ndarray         # (12, N, N)
    orographic_mult: np.ndarray         # annual precipitation / background annual precipitation
    snow_months: np.ndarray             # int8, months with mean temperature below 0 C
    snowpack_peak_mm: np.ndarray        # peak snow water equivalent of a steady year (ESTIMATE)
    snow_perennial: np.ndarray          # bool, snow survives the summer (feeds glaciers)
    growing_degree_days: np.ndarray     # C-days above the base (5 C)
    continentality_km: np.ndarray       # distance to the sea used for the table lookups
    wind_prevailing: dict
    year_noise: YearNoise
    koppen: np.ndarray                  # int8 CHECK field, index into KOPPEN_CODES, -1 sea
    koppen_codes: tuple = KOPPEN_CODES
    era_ka: float = 12.0
    checks: dict = field(default_factory=dict)

    def daylength_h(self, day_of_year, lat_deg=None):
        """Day length in hours for day(s) of year 1..365, at the map centre or a given latitude."""
        return daylength_hours(day_of_year, self.lat_deg if lat_deg is None else lat_deg)

    def koppen_share(self):
        """Fraction of land cells in each Koppen class (dict code -> fraction)."""
        k = self.koppen[self.koppen >= 0]
        if k.size == 0:
            return {}
        cnt = np.bincount(k.astype(np.int64), minlength=len(KOPPEN_CODES))
        return {c: float(cnt[i]) / k.size for i, c in enumerate(KOPPEN_CODES) if cnt[i]}


def make_climate(spec: WorldSpec, height: np.ndarray, lat_deg: float, terrain_setting: dict | None = None,
                 *, ice_thickness: np.ndarray | None = None, sea_mask: np.ndarray | None = None,
                 noise_mode: str = "monthly") -> Climate:
    """Build the climate for a height field at a latitude.

    height: (N, N) metres above sea level (on an ice sheet, the ice surface). Sea = height < 0 unless
    `sea_mask` is given. ice_thickness: optional (N, N) metres; > 0 marks ice. terrain_setting is the
    terrain's story dict; it may carry "ice_thickness" or "sea_mask" arrays as an alternative to the
    keyword arguments. Era comes from spec.start_ka (12 = start era, 0 = today, for checks).
    """
    terrain_setting = terrain_setting or {}
    n = spec.N
    assert height.shape == (n, n), (height.shape, n)
    if ice_thickness is None:
        ice_thickness = terrain_setting.get("ice_thickness")
    if sea_mask is None:
        sea_mask = terrain_setting.get("sea_mask")
    sea = (height < 0.0) if sea_mask is None else np.asarray(sea_mask, bool)
    ice = np.zeros((n, n), bool) if ice_thickness is None else (np.asarray(ice_thickness) > 0.0)
    era = float(spec.start_ka)
    if era not in (0.0, 12.0):
        raise ValueError("climate offsets are tabulated for 12 ka (start era) and 0 ka (modern check) only")
    north = lat_deg >= 0.0
    km = spec.cell_m / M_PER_KM

    # --- latitude of every row (row 0 = north edge; z grows south) ---
    z = (np.arange(n, dtype=np.float64) + 0.5) * spec.cell_m - spec.half_m
    lat_rows = lat_deg - z / M_PER_KM / KM_PER_DEG_LAT

    # --- continentality: distance to the sea ---
    if sea.any():
        dist_km = (distance_transform_edt(~sea) * km).astype(np.float32)
        interior_km = None
    else:
        interior_km = _interior_distance_km(spec, lat_deg)
        dist_km = np.full((n, n), interior_km, np.float32)
    dist_lookup = np.maximum(dist_km, km / 2.0)

    # --- temperature: sea-level climatology + 12 ka anomaly - lapse rate ---
    lapse = get("clim_lapse_c_per_km") / M_PER_KM
    ground = np.maximum(height, 0.0).astype(np.float32)
    t_sl = _lookup("tsl", lat_rows, dist_lookup)
    dt12 = (_dt12_at(lat_rows) if era == 12.0 else np.zeros(n)).astype(np.float32)[:, None]
    temp_mean = t_sl + dt12 - lapse * ground
    amp = _lookup("amp", lat_rows, dist_lookup)
    lag = _lookup("lag", lat_rows, dist_lookup)
    sol = get("clim_solstice_doy")["north" if north else "south"]
    peak = np.mod(sol + lag, 365.0).astype(np.float32)
    mid = np.asarray(get("clim_month_mid_doy"), np.float32)
    temp_month = np.empty((12, n, n), np.float32)
    for mo in range(12):
        temp_month[mo] = temp_mean + amp * np.cos((2.0 * np.pi / 365.0) * (mid[mo] - peak))

    # --- ice sheet: melting surface holds air near 0 C; nearby summer warmth pulled toward it ---
    cap = get("clim_ice_melt_cap_c")
    if ice.any():
        w = _ice_influence(ice, spec.cell_m, get("clim_ice_cool_efold_km") * M_PER_KM)
        w[ice] = 1.0
        for mo in range(12):
            temp_month[mo] -= w * np.maximum(temp_month[mo] - cap, 0.0)
        temp_mean = temp_month.mean(0)
        del w

    # --- precipitation: belt climatology x 12 ka change x orographic lift / shadow ---
    p_ann_base = _lookup("pann", lat_rows, dist_lookup)
    share_local = _lookup("share", lat_rows, dist_lookup)              # (12, N, N) local-season order
    shift = 0 if north else get("clim_hemisphere_month_shift")
    share = np.roll(share_local, shift, axis=0) if shift else share_local   # calendar order
    p12 = get("clim_p12_mult") if era == 12.0 else 1.0
    p_month_base = share
    p_month_base *= (p_ann_base * np.float32(p12))[None]
    del share_local

    band, frm, toward = _wind_for_lat(lat_deg)
    speed = float(_lookup("wind", np.array([lat_deg]), np.array([[float(np.median(dist_lookup))]]))[0, 0])
    land = ~sea
    h_ref = float(np.median(ground[land])) if land.any() else 0.0
    t_ref = [float(temp_month[mo][land].mean() if land.any() else temp_month[mo].mean()) for mo in range(12)]
    # move the land-mean temperature to the median land height (the moist layer's reference level)
    t_ref_h = np.asarray(t_ref) + lapse * (float(np.mean(ground[land])) if land.any() else 0.0) - lapse * h_ref
    oro = _orographic_multipliers(spec, height, t_ref_h, speed, toward)
    p_base_ann = p_month_base.sum(0)
    precip_month = p_month_base
    precip_month *= oro
    del oro, p_month_base
    precip = precip_month.sum(0)
    oro_annual = (precip / np.maximum(p_base_ann, 1e-6)).astype(np.float32)

    # --- snow, growing degree days (daily spread around the monthly mean, sourced stand-in) ---
    days = np.asarray(get("clim_month_days"), np.float32)
    sd_n = np.asarray(get("clim_daily_sd_c"), np.float32)
    sd = np.roll(sd_n, shift)
    snow_thr = get("clim_snow_month_rule_c")
    cold = temp_month < snow_thr
    snow_months = cold.sum(0).astype(np.int8)
    ddf = get("clim_ddf_snow_mm_per_c_day")
    gbase = get("clim_gdd_base_c")
    gdd = np.zeros((n, n), np.float32)
    for mo in range(12):
        gdd += days[mo] * _expected_excess(temp_month[mo], sd[mo], gbase).astype(np.float32)
    # monthly snow bucket, started at zero after the warmest month and run two years
    start = int(np.argmax(temp_month.reshape(12, -1).mean(1))) + 1
    swe = np.zeros((n, n), np.float32)
    peak_swe = np.zeros((n, n), np.float32)
    end_year1 = None
    for step in range(24):
        mo = (start + step) % 12
        swe += np.where(cold[mo], precip_month[mo], 0.0)
        melt = ddf * days[mo] * _expected_excess(temp_month[mo], sd[mo], 0.0)
        swe = np.maximum(swe - melt, 0.0).astype(np.float32)
        if step == 11:
            end_year1 = swe.copy()
        if step >= 12:
            peak_swe = np.maximum(peak_swe, swe)
    perennial = swe > end_year1 + 0.0
    perennial &= swe > 0.0
    del cold

    # --- noise parameters, Koppen check ---
    mode = noise_mode
    noise = YearNoise(
        spec=spec,
        month_sd_c=np.roll(np.asarray(get("clim_month_sd_c"), np.float64), shift),
        annual_sd_c=get("clim_annual_sd_c"),
        precip_cv=get("clim_precip_cv"),
        carryover_r=get("clim_year_carryover_r"),
        daily_sd_c=np.roll(np.asarray(get("clim_daily_sd_c"), np.float64), shift),
        daily_lag1_r=np.roll(np.asarray(get("clim_daily_lag1_r"), np.float64), shift),
        mode=mode,
        notes="stand-in values from one cold continental grassland station (R4/R5); not rescaled by latitude",
    )
    kop = koppen(temp_month, precip_month, sea=sea)

    clim = Climate(
        lat_deg=float(lat_deg), hemisphere="N" if north else "S", lat_rows_deg=lat_rows.astype(np.float32),
        temp_mean_c=temp_mean.astype(np.float32), temp_amp_c=amp, temp_peak_doy=peak,
        temp_month_c=temp_month, precip_mm=precip.astype(np.float32), precip_month_mm=precip_month,
        orographic_mult=oro_annual, snow_months=snow_months, snowpack_peak_mm=peak_swe,
        snow_perennial=perennial, growing_degree_days=gdd, continentality_km=dist_km,
        wind_prevailing={"band": band, "from_deg": frm, "toward_unit_en": toward, "speed_ms": speed,
                         "seasonal": "fixed through the year (ASSUMPTION)"},
        year_noise=noise, koppen=kop, era_ka=era,
    )
    clim.checks = {
        "interior_distance_km": interior_km,
        "dt12_c_at_centre": float(_dt12_at(lat_deg)) if era == 12.0 else 0.0,
        "precip_12ka_mult": p12,
        "koppen_share": clim.koppen_share(),
        "temp_mean_range_c": (float(temp_mean.min()), float(temp_mean.max())),
        "precip_range_mm": (float(precip.min()), float(precip.max())),
        "daylength_range_h": (float(daylength_hours(np.arange(1, 366), lat_deg).min()),
                              float(daylength_hours(np.arange(1, 366), lat_deg).max())),
        "monthly_noise_implied_annual_sd_c": noise.implied_annual_sd_c(),
        "measured_annual_sd_c": noise.annual_sd_c,
    }
    return clim
