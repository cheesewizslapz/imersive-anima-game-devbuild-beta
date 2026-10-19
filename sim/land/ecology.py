"""Ecology for Land v2: what grows where, how much, and what it can feed.

Plain-English summary
---------------------
1. The ground moves water and sun. Before any classification, two sourced corrections make the climate
   follow the land:
   * Water redistribution. The topographic wetness index TWI = ln(a / tan b) (Beven & Kirkby 1979) from the
     D8 upslope area and the local slope says how much wetter a valley floor is than the ridge above it.
     TOPMODEL's rule (deficit = mean - m x (TWI - mean TWI)) turns that into millimetres of extra or missing
     plant-available water per year, capped by the cell's rainfall (gain) and its runoff (loss).
   * Sun on a slope. Clear-sky radiation on a tilted plane (Allen et al. 2006 incidence angle, integrated
     over the day for each month) divided by the same on flat ground scales the evaporative demand, so an
     equator-facing slope is drier and a pole-facing one wetter than flat land under the same climate.
2. Climate class. Every land cell gets a Holdridge life zone (Holdridge 1947/1967) from three numbers:
   biotemperature (the mean of the monthly temperatures with months below 0 C or above 30 C counted as 0),
   effective precipitation, and the potential-evapotranspiration ratio (PET / precipitation, PET = 58.93 x
   biotemperature, slope-corrected). The 12-24 C row is split at the frost (critical temperature) line into
   warm temperate and subtropical, as on Holdridge's chart. The zone is grouped into a small set of biomes
   (boreal forest, steppe, tundra ...); `BIOME_LABELS` gives display names.
3. Local overrides. Ice sheet -> ice; sea -> ocean; deep lake -> lake; lake water shallower than cattail's
   rooting limit -> marsh (wetland); land beside fresh water -> riparian (moisture of at least the humid
   province); bare rock -> bare rock; fast-draining outwash gravel -> one humidity province drier.
4. Treeline, as a gradient. Trees need a growing season (days with mean >= 0.9 C) of >= 94 days averaging
   >= 6.4 C (Paulsen & Korner 2014). The 0.8 K site-to-site spread of that isotherm (Korner & Paulsen 2004)
   makes it a probability instead of a cut: forest-belt cells pass from closed forest through an open
   woodland band (forest_tundra) to tundra as the probability falls, and tree cover scales with it.
5. NPP (yearly plant growth): the biome's Whittaker & Likens mean, scaled within the biome by the Miami model
   (Lieth 1973) ratio between the cell's climate and the centre of its Holdridge hexagon.
6. Food. Edible plant food per hectare, game animals per km2 by group, fish per hectare of water and deadwood
   fuel per hectare come from the ledger's stand-in tables (land/ledger_ecology.py), by biome.

Nothing here adds noise: the 128 m cell is the resolution, and every pattern comes from the height field.

No global scale factor exists anywhere: every number is read from the ledger by name.
"""
from __future__ import annotations

from dataclasses import dataclass, field

import numpy as np
from numba import njit, prange

from land.config import WorldSpec, rng
from land.ledger import L, get

# ----------------------------------------------------------------------------- biome classes
BIOMES = (
    "ocean", "lake", "ice", "wetland", "riparian", "bare_rock",
    "polar_desert", "tundra", "cold_desert", "steppe", "boreal_forest",
    "temperate_forest", "temperate_rainforest", "warm_desert", "woodland_shrub",
    "savanna", "tropical_seasonal_forest", "tropical_rainforest",
    "forest_tundra",   # added last so earlier codes keep their numbers
)
B = {name: i for i, name in enumerate(BIOMES)}

# Display names for maps and legends, same order as BIOMES. Open water carries "water" and the ice sheet
# "Ice" so a legend that draws its own Sea / Lake / Ice entries can skip them and never list them twice.
BIOME_LABELS = (
    "Open water (sea)", "Open water (lake)", "Ice sheet", "Wetland (marsh)", "Riparian woodland", "Bare rock",
    "Polar desert", "Tundra", "Cold desert", "Steppe (cold grassland)", "Boreal forest",
    "Temperate forest", "Temperate rainforest", "Hot desert", "Woodland and shrubland",
    "Savanna", "Tropical seasonal forest", "Tropical rainforest",
    "Treeline open woodland",   # forest-tundra; the label avoids "tundra" so it gets its own map colour
)
assert len(BIOME_LABELS) == len(BIOMES)

# Holdridge latitudinal regions, coldest first. "subtropical" shares the 12-24 C row with warm temperate and is
# split from it at the frost (critical temperature) line; in mountains the same rows are the altitudinal belts
# (alpine, subalpine, montane, lower montane, premontane), which carry the same vegetation.
BELTS = ("polar", "subpolar", "boreal", "cool_temperate", "warm_temperate", "subtropical", "tropical")
PROVINCES = ("superarid", "perarid", "arid", "semiarid", "subhumid", "humid", "perhumid", "superhumid")

# Holdridge hexagon (belt, humidity province) -> (biome, Whittaker & Likens class). Names follow the chart.
_ZONE_TABLE = {
    "polar": {p: ("polar_desert", "cold_desert_rock") for p in range(8)},
    "subpolar": {p: ("tundra", "tundra") for p in range(8)},  # dry / moist / wet / rain tundra
    # boreal: desert, dry scrub, moist / wet / rain forest. Polar: the chart's top row is one zone, polar desert,
    # whatever the rainfall (the name is set by cold, not dryness; IIASA list after Holdridge 1967).
    "boreal": {3: ("cold_desert", "desert_shrub"), 4: ("steppe", "temperate_grassland"),  # desert, dry scrub
               5: ("boreal_forest", "boreal_forest"), 6: ("boreal_forest", "boreal_forest"),
               7: ("boreal_forest", "boreal_forest")},
    "cool_temperate": {2: ("cold_desert", "desert_shrub"), 3: ("cold_desert", "desert_shrub"),
                       4: ("steppe", "temperate_grassland"),
                       5: ("temperate_forest", "temperate_seasonal_forest"),
                       6: ("temperate_rainforest", "temperate_rainforest"),
                       7: ("temperate_rainforest", "temperate_rainforest")},
    "warm_temperate": {1: ("warm_desert", "desert_shrub"), 2: ("warm_desert", "desert_shrub"),
                       3: ("woodland_shrub", "woodland_shrubland"), 4: ("woodland_shrub", "woodland_shrubland"),
                       5: ("temperate_forest", "temperate_seasonal_forest"),
                       6: ("temperate_rainforest", "temperate_rainforest"),
                       7: ("temperate_rainforest", "temperate_rainforest")},
    # frost-free side of the 12-24 C row: desert, desert scrub, thorn woodland, dry, moist, wet, rain forest
    "subtropical": {1: ("warm_desert", "desert_shrub"), 2: ("warm_desert", "desert_shrub"),
                    3: ("woodland_shrub", "woodland_shrubland"),
                    4: ("tropical_seasonal_forest", "tropical_seasonal_forest"),
                    5: ("tropical_seasonal_forest", "tropical_seasonal_forest"),
                    6: ("tropical_rainforest", "tropical_rainforest"),
                    7: ("tropical_rainforest", "tropical_rainforest")},
    # tropical: desert, desert scrub, thorn woodland, very dry forest, dry forest, moist, wet, rain forest.
    # Tropical moist forest (humid province, 1,600-3,200 mm at 27 C) is drawn as rainforest, subtropical
    # moist forest (1,200-2,400 mm at 20 C) as seasonal forest: ledger eco.holdridge.moist_forest_biomes.
    "tropical": {0: ("warm_desert", "desert_shrub"), 1: ("warm_desert", "desert_shrub"),
                 2: ("woodland_shrub", "woodland_shrubland"), 3: ("savanna", "savanna"),
                 4: ("tropical_seasonal_forest", "tropical_seasonal_forest"),
                 5: ("tropical_rainforest", "tropical_rainforest"), 6: ("tropical_rainforest", "tropical_rainforest"),
                 7: ("tropical_rainforest", "tropical_rainforest")},
}
FOREST_BIOMES = ("boreal_forest", "temperate_forest", "temperate_rainforest",
                 "tropical_seasonal_forest", "tropical_rainforest", "woodland_shrub", "savanna")
DAYS_PER_YEAR = 365.0  # calendar unit, not a tuning number
GAME_GROUPS = ("big_grazer", "browser", "small_game", "waterfowl", "beaver_colonies")

# Surface classes, in the contract's order. Only a fallback: the real codes come from the geology object
# (`surface_names` tuple, or a `surface_classes` dict), because geology.py numbers its classes differently.
DEFAULT_SURFACE = {"till": 0, "lake_clay": 1, "alluvium": 2, "outwash_gravel": 3,
                   "loess_dune_sand": 4, "bare_rock": 5, "volcanic_ash": 6}


def _surface_codes(geology):
    """Surface class name -> integer code, read from the geology object itself.

    Geology publishes its class order as `surface_names` (a tuple indexed by code). An earlier version
    of this module assumed the contract's order instead, which mislabelled lake clay as outwash gravel
    and dune sand as bare rock. A `surface_classes` dict wins if present; the contract order is the
    last resort.
    """
    classes = getattr(geology, "surface_classes", None)
    if classes:
        return dict(classes)
    names = getattr(geology, "surface_names", None)
    if names:
        return {str(nm): i for i, nm in enumerate(names)}
    return dict(DEFAULT_SURFACE)


@dataclass
class Ecology:
    """Ecology layers, all shape (N, N) unless noted. Units are in the field names."""
    biome: np.ndarray                 # uint8 index into BIOMES
    holdridge_zone: np.ndarray        # uint8: belt * 8 + humidity province (255 = not classified: water/ice)
    biotemp_c: np.ndarray             # Holdridge biotemperature, C
    pet_ratio: np.ndarray             # PET / precipitation after soil adjustment
    growing_season_days: np.ndarray   # days with daily mean >= 0.9 C
    growing_season_mean_c: np.ndarray # mean temperature over those days
    treeline_ok: np.ndarray           # bool: Paulsen & Korner tree criterion met
    npp_g_m2_yr: np.ndarray           # net primary productivity, g dry matter / m2 / yr
    tree_cover: np.ndarray            # canopy fraction 0..1
    fuel_t_ha: np.ndarray             # standing fallen deadwood, t/ha
    fuel_input_t_ha_yr: np.ndarray    # new deadfall per year at steady state, t/ha/yr
    forage_kcal_ha_yr: np.ndarray     # edible wild plant food, kcal / ha / yr (mean year)
    game_capacity: dict               # group -> (N, N) animals per km2 (beaver_colonies: colonies per km2)
    fish_kg_ha: np.ndarray            # fish standing stock per ha of water surface (0 on dry land)
    fish_yield_kg_ha_yr: np.ndarray   # sustainable fish yield per ha of water surface
    forage_variability: dict = field(default_factory=dict)  # biome name -> year-swing parameters
    biome_names: tuple = BIOMES       # stable code names (ledger keys use these)
    biome_labels: tuple = BIOME_LABELS  # display names for maps and legends, same order
    game_species: dict = field(default_factory=dict)        # biome -> list of (group, species, per_km2, tag)
    twi: np.ndarray | None = None          # topographic wetness index ln(a / tan b)
    solar_ratio: np.ndarray | None = None  # clear-sky radiation on the cell's slope / flat ground (1 = flat)
    precip_eff_mm: np.ndarray | None = None  # rainfall plus the TWI water redistribution, mm/yr
    tree_prob: np.ndarray | None = None    # share of the cell warm enough for trees (treeline gradient), 0..1

    def forage_year_multiplier(self, spec: WorldSpec, n_years: int, *, start_year: int = 0) -> dict:
        """Draw a mean-1 lognormal crop multiplier per year for each biome (stream "ecology_years").

        Returns {biome name: array(n_years)}. Uses the local CV sourced for the biome's main food.
        """
        from land.config import ANNUAL_DRAW_BLOCK_YEARS, annual_draw_blocks
        n, segments = annual_draw_blocks(n_years, start_year)
        out = {name: np.ones(n, dtype=np.float32) for name in BIOMES}
        cursor = 0
        for block, offset, take in segments:
            purpose = "ecology_years" if block == 0 else f"ecology_years:annual-block:{block}"
            g = rng(spec, purpose)
            for name in BIOMES:
                cv = float(self.forage_variability.get(name, {}).get("cv_local", 0.0))
                if cv <= 0.0:
                    continue
                s2 = np.log1p(cv * cv)
                values = np.exp(g.normal(-0.5*s2, np.sqrt(s2), ANNUAL_DRAW_BLOCK_YEARS))
                out[name][cursor:cursor+take] = values[offset:offset+take]
            cursor += take
        return out


# ----------------------------------------------------------------------------- numba kernels
@njit(cache=True, parallel=True, fastmath=True)
def _season_kernel(tm, thr, days_in_year):
    """Growing season from 12 monthly means, daily curve piecewise-linear between mid-month points.

    Returns (season length in days with mean >= thr, mean temperature over those days). Exact for the interpolated curve: each of the 12 segments is solved
    analytically, so no 365-day loop is needed.
    """
    n_cells = tm.shape[1]
    seg_len = days_in_year / 12.0
    length = np.zeros(n_cells, np.float32)
    meant = np.zeros(n_cells, np.float32)
    for i in prange(n_cells):
        s = 0.0
        integ = 0.0
        for m in range(12):
            a = tm[m, i]
            b = tm[(m + 1) % 12, i]
            if a >= thr and b >= thr:
                s += seg_len
                integ += seg_len * 0.5 * (a + b)
            elif a >= thr or b >= thr:
                hi = a if a > b else b
                part = seg_len * (hi - thr) / abs(b - a)
                s += part
                integ += part * 0.5 * (hi + thr)
        length[i] = s
        meant[i] = integ / s if s > 0.0 else -99.0
    return length, meant


@njit(cache=True, parallel=True, fastmath=True)
def _biotemp_kernel(tm, lo, hi):
    """Holdridge biotemperature: mean of the 12 monthly means, months outside [lo, hi] counted as 0."""
    n_cells = tm.shape[1]
    out = np.zeros(n_cells, np.float32)
    for i in prange(n_cells):
        acc = 0.0
        for m in range(12):
            t = tm[m, i]
            if t > lo and t <= hi:
                acc += t
        out[i] = acc / 12.0
    return out


@njit(cache=True)
def _d8_area_cells(h, cell_m):
    """Upslope area in cells for every cell, D8 steepest descent on the raw height (no pit filling).

    Cells are visited from the highest down, each passing its count to its steepest lower neighbour (drop
    per unit distance, diagonals sqrt(2) longer). A pit keeps what it collects, which is right for a
    wetness index: the pit is wet.
    """
    n = h.shape[0]
    order = np.argsort(-h.ravel())
    area = np.ones(n * n, np.float32)
    dr = np.array([-1, -1, -1, 0, 0, 1, 1, 1])
    dc = np.array([-1, 0, 1, -1, 1, -1, 0, 1])
    dist = np.array([1.4142135, 1.0, 1.4142135, 1.0, 1.0, 1.4142135, 1.0, 1.4142135])
    for k in range(n * n):
        i = order[k]
        r = i // n
        c = i - r * n
        best = 0.0
        tgt = -1
        for d in range(8):
            rr = r + dr[d]
            cc = c + dc[d]
            if rr < 0 or rr >= n or cc < 0 or cc >= n:
                continue
            g = (h[r, c] - h[rr, cc]) / dist[d]
            if g > best:
                best = g
                tgt = rr * n + cc
        if tgt >= 0:
            area[tgt] += area[i]
    return area.reshape(n, n)


@njit(cache=True)
def _solar_ratio_table(lat_rad, slopes_rad, aspects_rad, month_w, n_steps, f_diffuse):
    """Clear-sky radiation on a tilted plane divided by the same on flat ground, by slope and aspect.

    For each month's mid-month day the beam incidence angle (Allen et al. 2006 / Duffie & Beckman eq. 1.6.2)
    is integrated over the day in `n_steps` hour-angle steps; months are weighted by `month_w` (the
    evaporative demand they carry). The diffuse share falls by the sky view (1 + cos s) / 2.
    Aspect is clockwise from north; the formula wants it from south, west positive, hence the 180 deg turn.
    """
    n_s = slopes_rad.shape[0]
    n_a = aspects_rad.shape[0]
    out = np.ones((n_s, n_a), np.float32)
    beam_flat = np.zeros(12)
    decl = np.zeros(12)
    dr = np.zeros(12)
    for m in range(12):
        j = 15.0 + 30.4 * m
        decl[m] = 0.409 * np.sin(2.0 * np.pi * j / 365.0 - 1.39)
        dr[m] = 1.0 + 0.033 * np.cos(2.0 * np.pi * j / 365.0)
    sl, cl = np.sin(lat_rad), np.cos(lat_rad)
    dw = 2.0 * np.pi / n_steps
    # sun terms per month and hour-angle step, computed once (the inner loop below is then trig-free)
    cw = np.zeros(n_steps)
    sw = np.zeros(n_steps)
    for k in range(n_steps):
        w = -np.pi + (k + 0.5) * dw
        cw[k] = np.cos(w)
        sw[k] = np.sin(w)
    up = np.zeros((12, n_steps), np.bool_)
    for m in range(12):
        sd, cd = np.sin(decl[m]), np.cos(decl[m])
        acc = 0.0
        for k in range(n_steps):
            cz = sd * sl + cd * cl * cw[k]
            if cz > 0.0:
                acc += cz
                up[m, k] = True
        beam_flat[m] = acc * dr[m]
    denom = 0.0
    for m in range(12):
        denom += month_w[m] * beam_flat[m]
    for a in range(n_s):
        s = slopes_rad[a]
        ss, cs = np.sin(s), np.cos(s)
        sky = 0.5 * (1.0 + cs)
        for b in range(n_a):
            g = aspects_rad[b] - np.pi
            sg, cg = np.sin(g), np.cos(g)
            num = 0.0
            for m in range(12):
                if month_w[m] <= 0.0:
                    continue
                sd, cd = np.sin(decl[m]), np.cos(decl[m])
                # cos(theta) = c0 + c1 cos w + c2 sin w for this plane and declination
                c0 = sd * sl * cs - sd * cl * ss * cg
                c1 = cd * cl * cs + cd * sl * ss * cg
                c2 = cd * ss * sg
                acc = 0.0
                for k in range(n_steps):
                    if not up[m, k]:
                        continue
                    ct = c0 + c1 * cw[k] + c2 * sw[k]
                    if ct > 0.0:
                        acc += ct
                num += month_w[m] * acc * dr[m]
            beam_ratio = num / denom if denom > 0.0 else 1.0
            out[a, b] = (1.0 - f_diffuse) * beam_ratio + f_diffuse * sky
    return out


# ----------------------------------------------------------------------------- helpers
def _slope_aspect(height, cell_m):
    """Slope (tan) and aspect (radians clockwise from north, the downhill direction) by central differences."""
    gz, gx = np.gradient(np.asarray(height, np.float32), cell_m)   # gz: along rows (south), gx: east
    tan_b = np.hypot(gx, gz).astype(np.float32)
    aspect = np.arctan2(-gx, gz).astype(np.float32)                 # east component -gx, north component gz
    aspect = np.where(aspect < 0.0, aspect + 2.0 * np.pi, aspect).astype(np.float32)
    return tan_b, aspect


def topographic_wetness(height, cell_m, area_km2=None):
    """TWI = ln(a / tan b): specific catchment area over slope (Beven & Kirkby 1979), per cell.

    `area_km2` is the upslope area including the cell (hydro's drainage_area_km2); when missing it is
    computed here by D8 on the raw height. Returns (twi, tan_slope, aspect).
    """
    tan_b, aspect = _slope_aspect(height, cell_m)
    if area_km2 is None:
        area_m2 = _d8_area_cells(np.ascontiguousarray(height, np.float32), float(cell_m)) * (cell_m * cell_m)
    else:
        area_m2 = np.asarray(area_km2, np.float32) * 1.0e6
    a = np.maximum(area_m2, cell_m * cell_m) / cell_m                 # m2 per m of contour, at least one cell
    twi = np.log(a / np.maximum(tan_b, get("eco.twi.min_tan_slope"))).astype(np.float32)
    return twi, tan_b, aspect


def solar_ratio(tan_b, aspect, lat_deg, month_w):
    """Per-cell clear-sky radiation ratio to flat ground, from the slope/aspect table for this latitude."""
    s_step, a_step = get("eco.solar.lut_bins")
    slopes = np.radians(np.arange(0.0, 70.0 + 1e-6, s_step))
    aspects = np.radians(np.arange(0.0, 360.0, a_step))
    tab = _solar_ratio_table(float(np.radians(lat_deg)), slopes, aspects, np.asarray(month_w, np.float64),
                             int(get("eco.solar.hour_steps")), float(get("eco.solar.diffuse_fraction")))
    si = np.clip(np.rint(np.degrees(np.arctan(tan_b)) / s_step), 0, len(slopes) - 1).astype(np.int32)
    ai = (np.rint(np.degrees(aspect) / a_step).astype(np.int32)) % len(aspects)
    return tab[si, ai]


def _norm_cdf(x):
    """Standard normal cumulative probability, via the error function."""
    from scipy.special import erf
    return (0.5 * (1.0 + erf(np.asarray(x, np.float64) / np.sqrt(2.0)))).astype(np.float32)


def _monthly_temps(climate, n):
    """Monthly mean temperature as a (12, n*n) float32 array; accepts an array or a function of month."""
    t = climate.temp_month_c
    if callable(t):
        t = np.stack([np.asarray(t(m), np.float32) for m in range(12)])
    t = np.asarray(t, np.float32)
    assert t.shape == (12, n, n), f"temp_month_c must be (12, {n}, {n}), got {t.shape}"
    return np.ascontiguousarray(t.reshape(12, n * n))


def _miami(t, p):
    """Miami model NPP (g/m2/yr dry matter): min of the temperature and precipitation curves (Lieth 1973)."""
    mx, a, b, k = get("eco.npp.miami.max"), get("eco.npp.miami.t_a"), get("eco.npp.miami.t_b"), get("eco.npp.miami.p_k")
    nt = mx / (1.0 + np.exp(a - b * t))
    if p is None:
        return nt
    return np.minimum(nt, mx * (1.0 - np.exp(-k * p)))


def _belt_edges():
    """Region edges in biotemperature (C), polar..tropical, with the frost line splitting the 12-24 C row."""
    e = list(get("eco.holdridge.belt_edges_c"))
    e.insert(len(e) - 1, get("eco.holdridge.critical_line_c"))     # between 12 and 24
    return np.array(e, np.float32)


def _belt_centres():
    """Geometric centre biotemperature of each Holdridge region, from the ledger edges."""
    edges = (0.0,) + tuple(float(x) for x in _belt_edges()) + (get("eco.holdridge.belt_top_c"),)
    c = [get("eco.holdridge.polar_centre_c")]
    for lo, hi in zip(edges[1:-1], edges[2:]):
        c.append(float(np.sqrt(lo * hi)))
    return np.array(c, np.float64)


def _province_centres():
    """Geometric centre PET ratio of each humidity province (index 0 superarid .. 7 superhumid)."""
    e = np.array(get("eco.holdridge.per_edges"), np.float64)  # ascending 0.125 .. 16
    desc = e[::-1]                                             # 16, 8, ..., 0.125
    # province k spans [desc[k], desc[k-1]] (k=0 above 16 -> [16, 32]; k=7 below 0.25 -> [0.125, 0.25])
    upper = np.concatenate([[desc[0] * 2.0], desc[:-1]])
    lower = desc
    return np.sqrt(upper * lower)


def _game_tables():
    """Per-biome game densities from ledger entries named eco.game.<biome>.<group>.<species>."""
    species = {b: [] for b in BIOMES}
    borrow = {}
    for name, e in L.items():
        if not name.startswith("eco.game."):
            continue
        parts = name.split(".")
        biome = parts[2]
        if parts[3] == "borrow":
            borrow[biome] = e.value
            continue
        if parts[3] == "gap":
            continue
        group, sp = parts[3], parts[4]
        if group == "beaver_colonies":
            continue  # handled per river cell
        if parts[4] == "gap":
            continue
        species[biome].append((group, sp, float(e.value), e.tag))
    for b, src in borrow.items():
        species[b] = list(species[src])
    table = {g: np.zeros(len(BIOMES), np.float32) for g in GAME_GROUPS}
    for b, rows in species.items():
        for group, _sp, v, _tag in rows:
            table[group][B[b]] += v
    return table, species


def _forage_variability():
    """Year-to-year swing parameters by biome, from the ledger."""
    berry = {"cv_local": get("eco.forage_var.berry_cv_local"),
             "cv_regional": get("eco.forage_var.berry_cv_regional"),
             "max_min_ratio": get("eco.forage_var.berry_max_min"),
             "good_crop_every_yr": get("eco.forage_var.saskatoon_good_crop_yr"),
             "shape": get("eco.forage_var.shape"), "food": "berries"}
    root = {"cv_local": get("eco.forage_var.root_cv"), "cv_regional": get("eco.forage_var.root_cv"),
            "dormant_frac": get("eco.forage_var.root_dormant_frac"), "shape": get("eco.forage_var.shape"),
            "food": "prairie turnip roots"}
    cattail = {"cv_local": get("eco.forage_var.cattail_cv"), "cv_regional": get("eco.forage_var.cattail_cv"),
               "shape": get("eco.forage_var.shape"), "food": "cattail rhizome"}
    out = {}
    for name in BIOMES:
        if name == "steppe":
            out[name] = root
        elif name == "wetland":
            out[name] = cattail
        elif get(f"eco.forage.{name}") > 0.0:
            out[name] = berry
        else:
            out[name] = {"cv_local": 0.0, "cv_regional": 0.0, "food": "none"}
    return out


# ----------------------------------------------------------------------------- main entry
def make_ecology(spec: WorldSpec, climate, hydro, geology, terrain) -> Ecology:
    """Build every ecology layer for the map from climate, water, soil and terrain.

    Inputs (fields read):
      climate.temp_month_c (12, N, N) array or f(month) -> (N, N); climate.precip_mm (N, N);
        climate.lat_deg (optional; without it slopes get flat-ground sun)
      hydro (may be None): lake_depth, water_frac, dist_fresh_m; optional drainage_area_km2 (else D8 is
        computed here from the height) and runoff_mm (caps the water a ridge can lose)
      geology (may be None): surface (int classes), optional surface_classes {name: code}
      terrain: height, ice_thickness
    """
    n = spec.N
    cells = n * n

    # ---- climate numbers per cell
    tm = _monthly_temps(climate, n)
    bt = _biotemp_kernel(tm, get("eco.holdridge.bt_min_c"), get("eco.holdridge.bt_max_c"))
    gs_len, gs_mean = _season_kernel(tm, np.float32(get("eco.treeline.day_threshold_c")), DAYS_PER_YEAR)
    height = np.asarray(terrain.height, np.float32).reshape(cells)
    land = height >= get("eco.ocean.sea_level_m")
    # month weights for the slope-radiation ratio: the land-mean Holdridge contribution of each month
    tm_land = tm[:, land] if land.any() else tm
    month_w = np.clip(tm_land, get("eco.holdridge.bt_min_c"), get("eco.holdridge.bt_max_c")).mean(axis=1)
    del tm, tm_land
    precip = np.maximum(np.asarray(climate.precip_mm, np.float32).reshape(cells), 1e-3)
    pet = get("eco.holdridge.pet_mm_per_c") * bt

    # ---- the ground redistributes water (TWI) and sun (slope and aspect) before any classification
    area = getattr(hydro, "drainage_area_km2", None) if hydro is not None else None
    if area is not None and np.shape(area) != (n, n):
        area = None
    twi, tan_b, aspect = topographic_wetness(np.asarray(terrain.height, np.float32), spec.cell_m, area)
    twi = twi.reshape(cells)
    twi_ref = float(twi[land].mean()) if land.any() else float(twi.mean())
    delta_p = (1000.0 * get("eco.twi.m_depth_m")) * (twi - twi_ref)          # m of water -> mm per year
    runoff = getattr(hydro, "runoff_mm", None) if hydro is not None else None
    loss_cap = (np.maximum(np.asarray(runoff, np.float32).reshape(cells), 0.0)
                if runoff is not None and np.shape(runoff) == (n, n) else precip)
    delta_p = np.clip(delta_p, -loss_cap, get("eco.twi.gain_cap") * precip)
    precip_eff = np.maximum(precip + delta_p, 1e-3).astype(np.float32)
    lat_deg = getattr(climate, "lat_deg", None)
    if lat_deg is not None and np.isfinite(month_w).all() and month_w.sum() > 0.0:
        sun = solar_ratio(tan_b, aspect, float(lat_deg), month_w).reshape(cells).astype(np.float32)
    else:
        sun = np.ones(cells, np.float32)      # no latitude known (synthetic tests): flat-ground demand
    pet = pet * sun
    per = np.maximum(pet / precip_eff, 1e-6).astype(np.float32)

    # ---- soil (edaphic) adjustment
    surf_codes = DEFAULT_SURFACE
    surface = None
    if geology is not None and getattr(geology, "surface", None) is not None:
        surface = np.asarray(geology.surface).reshape(cells)
        surf_codes = _surface_codes(geology)
        gravel = surf_codes.get("outwash_gravel")
        if gravel is not None:
            per = np.where(surface == gravel, per * get("eco.edaphic.droughty_per_factor"), per).astype(np.float32)

    # ---- water and ice masks
    ice =np.asarray(getattr(terrain, "ice_thickness", np.zeros((n, n))), np.float32).reshape(cells) > 0.0
    if hydro is not None:
        lake_depth = np.asarray(hydro.lake_depth, np.float32).reshape(cells)
        water_frac = np.asarray(hydro.water_frac, np.float32).reshape(cells)
        dist_fresh = np.asarray(hydro.dist_fresh_m, np.float32).reshape(cells)
    else:
        lake_depth = np.zeros(cells, np.float32)
        water_frac = np.zeros(cells, np.float32)
        dist_fresh = np.full(cells, np.inf, np.float32)
    # Sea: hydro's own `ocean` mask when it has one (hydro gives sea cells a standing-water depth too, so
    # "lake_depth > 0" alone would call the whole sea a lake); otherwise cells below sea level.
    ocean = getattr(hydro, "ocean", None) if hydro is not None else None
    if ocean is not None and np.shape(ocean) == (n, n):
        is_ocean = np.asarray(ocean, bool).reshape(cells)
    else:
        is_ocean = height < get("eco.ocean.sea_level_m")
    is_lake = (lake_depth > 0.0) & ~is_ocean
    is_marsh = is_lake & (lake_depth <= get("eco.wetland.max_emergent_depth_m"))
    is_deep_lake = is_lake & ~is_marsh
    is_river = (water_frac > 0.0) & ~is_lake & ~is_ocean
    is_riparian = (is_river | (dist_fresh <= get("eco.riparian.band_m"))) & ~is_lake & ~is_ocean
    is_rock = np.zeros(cells, bool)
    if surface is not None and surf_codes.get("bare_rock") is not None:
        is_rock = surface == surf_codes["bare_rock"]

    # riparian and marsh cells get at least humid moisture (water from upstream)
    per_upland = per
    per = np.where(is_riparian | is_marsh, np.minimum(per, get("eco.tree_cover.riparian_max_per")), per)

    # ---- Holdridge belt and humidity province
    belt = np.searchsorted(_belt_edges(), bt, side="right").astype(np.int8)
    per_edges = np.array(get("eco.holdridge.per_edges"), np.float32)          # 8 ascending edges
    n_prov = len(PROVINCES)
    prov = np.clip(n_prov - np.searchsorted(per_edges, per, side="right"), 0, n_prov - 1).astype(np.int8)
    min_prov = np.array(get("eco.holdridge.min_province_by_belt"), np.int8)
    prov = np.maximum(prov, min_prov[belt])
    zone = (belt.astype(np.int16) * 8 + prov).astype(np.int16)

    # zone lookup tables
    n_zone = len(BELTS) * 8
    zone_biome = np.zeros(n_zone, np.uint8)
    zone_wl = np.zeros(n_zone, np.float64)
    zone_ok = np.zeros(n_zone, bool)
    for bi, bname in enumerate(BELTS):
        for p, (biome_name, wl) in _ZONE_TABLE[bname].items():
            z = bi * 8 + p
            zone_biome[z] = B[biome_name]
            zone_wl[z] = get("eco.npp.cold_desert_rock") if wl == "cold_desert_rock" else get(f"eco.npp.wl.{wl}")
            zone_ok[z] = True
    assert zone_ok[zone].all(), "a Holdridge zone fell outside the chart table"
    upland_biome = zone_biome[zone]

    # ---- treeline as a gradient (Paulsen & Korner criteria with the Korner & Paulsen site spread)
    t_min, t_sd = get("eco.treeline.min_season_mean_c"), get("eco.treeline.isotherm_sd_c")
    d_min = get("eco.treeline.min_season_days")
    d_sd = d_min * t_sd / t_min
    tree_prob = (_norm_cdf((gs_mean - t_min) / t_sd) * _norm_cdf((gs_len - d_min) / d_sd)).astype(np.float32)
    tree_prob = np.where(gs_len > 0.0, tree_prob, 0.0).astype(np.float32)
    tl_ok = tree_prob >= 0.5
    # Holdridge's subpolar belt is tundra on the chart; where the season test allows trees the tree share
    # fades in linearly across the belt (0 at its cold edge, 1 at the boreal edge) so the 3 C edge is no cut.
    edges = _belt_edges()
    subpolar = belt == BELTS.index("subpolar")
    belt_frac = np.where(belt > BELTS.index("subpolar"), 1.0,
                         np.where(subpolar, np.clip((bt - edges[0]) / (edges[1] - edges[0]), 0.0, 1.0), 0.0))
    tree_share = (tree_prob * belt_frac).astype(np.float32)
    p_lo, p_hi = get("eco.treeline.band_probabilities")
    forest_ids = np.array([B[f] for f in FOREST_BIOMES])
    in_zone = np.isin(upland_biome, forest_ids) | subpolar
    wl_tundra = get("eco.npp.wl.tundra")
    zone_wl_cell = zone_wl[zone]
    wl_forest = np.where(subpolar, get("eco.npp.wl.boreal_forest"), zone_wl_cell)
    # tundra below the band, open woodland inside it, closed forest above it
    to_tundra = in_zone & (tree_share < p_lo)
    to_open = in_zone & (tree_share >= p_lo) & (tree_share < p_hi)
    to_forest = subpolar & (tree_share >= p_hi)
    upland_biome = np.where(to_tundra, B["tundra"], upland_biome)
    upland_biome = np.where(to_open, B["forest_tundra"], upland_biome)
    upland_biome = np.where(to_forest, B["boreal_forest"], upland_biome).astype(np.uint8)
    zone_wl_cell = np.where(to_tundra, wl_tundra, zone_wl_cell)
    zone_wl_cell = np.where(to_open, wl_tundra + tree_share * (wl_forest - wl_tundra), zone_wl_cell)
    zone_wl_cell = np.where(to_forest, wl_forest, zone_wl_cell)

    # ---- final biome with overrides (later lines win)
    biome = upland_biome.copy()
    biome[is_riparian] = np.where(np.isin(upland_biome[is_riparian], [B["polar_desert"], B["tundra"]]),
                                  upland_biome[is_riparian], B["riparian"])
    biome[is_rock] = B["bare_rock"]
    biome[is_marsh] = B["wetland"]
    biome[is_deep_lake] = B["lake"]
    biome[is_ocean] = B["ocean"]
    biome[ice] = B["ice"]

    # ---- NPP: W&L biome mean x Miami(cell) / Miami(hexagon centre)
    bc = _belt_centres()
    pc = _province_centres()
    belt_c = bc[belt]
    p_c = get("eco.holdridge.pet_mm_per_c") * belt_c / pc[prov]
    btd = bt.astype(np.float64)
    ratio_full = _miami(btd, precip_eff.astype(np.float64)) / _miami(belt_c, p_c)
    ratio_t = _miami(btd, None) / _miami(belt_c, None)
    npp = zone_wl_cell * ratio_full
    wet = biome == B["wetland"]
    rip = biome == B["riparian"]
    npp = np.where(wet, get("eco.npp.wl.swamp_marsh") * ratio_t, npp)
    npp = np.where(rip, zone_wl_cell * ratio_t, npp)
    npp = np.where(biome == B["lake"], get("eco.npp.wl.lake_stream") * ratio_t, npp)
    npp = np.where(biome == B["bare_rock"], get("eco.npp.cold_desert_rock"), npp)
    npp = np.where(biome == B["ice"], get("eco.npp.ice"), npp)
    npp = np.where(biome == B["ocean"], get("eco.npp.ocean"), npp)
    npp = np.maximum(npp, 0.0).astype(np.float32)

    # ---- tree cover: PET-ratio curve x the treeline tree share, zero where no trees grow
    anchors = np.array(get("eco.tree_cover.log2per_anchors"), np.float64)
    cover = np.interp(np.log2(per), anchors[:, 0], anchors[:, 1]).astype(np.float32)
    cover = (cover * tree_share).astype(np.float32)
    # tundra keeps its scattered trees (tree_share below the band), polar desert has none (share 0)
    no_trees = np.isin(biome, [B["ocean"], B["lake"], B["ice"], B["wetland"], B["bare_rock"], B["polar_desert"]])
    cover = np.where(no_trees, 0.0, cover).astype(np.float32)

    # ---- deadwood fuel
    fuel = (get("eco.fuel.closed_forest_cwd_t_ha") * cover).astype(np.float32)
    decay = float(np.mean(get("eco.fuel.log_decay_per_yr")))
    fuel_in = (fuel * decay).astype(np.float32)

    # ---- edible plant food
    forage_lut = np.array([get(f"eco.forage.{b}") for b in BIOMES], np.float64)
    forage = forage_lut[biome].astype(np.float32)

    # ---- game: riparian cells keep their upland biome's animals and add beaver
    game_lut, game_species = _game_tables()
    game_biome = np.where(rip, upland_biome, biome)
    cell_km = spec.cell_m / 1000.0
    game = {}
    for g in GAME_GROUPS:
        game[g] = game_lut[g][game_biome].reshape(n, n)
    beaver = get("eco.game.riparian.beaver_colonies.per_km_stream") * cell_km / (cell_km * cell_km)
    game["beaver_colonies"] = np.where(is_river, beaver, 0.0).astype(np.float32).reshape(n, n)

    # ---- fish per ha of water surface
    water = is_lake | is_river
    fish = np.where(water, get("eco.fish.lake_standing_kg_ha"), 0.0).astype(np.float32)
    fish_y = np.where(water, get("eco.fish.lake_yield_kg_ha_yr"), 0.0).astype(np.float32)

    hz = np.where(is_lake | is_ocean | ice, 255, zone).astype(np.uint8)
    del per_upland
    r = lambda a: np.ascontiguousarray(a.reshape(n, n))  # noqa: E731
    return Ecology(
        biome=r(biome.astype(np.uint8)), holdridge_zone=r(hz), biotemp_c=r(bt), pet_ratio=r(per),
        growing_season_days=r(gs_len), growing_season_mean_c=r(np.maximum(gs_mean, -99.0)),
        treeline_ok=r(tl_ok), npp_g_m2_yr=r(npp), tree_cover=r(cover), fuel_t_ha=r(fuel),
        fuel_input_t_ha_yr=r(fuel_in), forage_kcal_ha_yr=r(forage), game_capacity=game,
        fish_kg_ha=r(fish), fish_yield_kg_ha_yr=r(fish_y), forage_variability=_forage_variability(),
        game_species=game_species, twi=r(twi), solar_ratio=r(sun), precip_eff_mm=r(precip_eff),
        tree_prob=r(tree_share),
    )
