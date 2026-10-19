"""Seed-driven geology for Land v2: bedrock, loose surface cover, soil depth and a sparse deposit list.

How it works, in plain English
------------------------------
1. A short geological story is written from the seed (each step has its own random stream):
   - Basement: old crystalline rock (gneiss) with granite plutons.
   - Layer cake: 4-8 sea-laid layers. For each layer the seed sets the water depth at the old shore,
     which way the shore lay, and whether the sea was warm, muddy, arid or cut off. The rock at each
     place then follows from process rules (sand near shore, mud offshore, lime in clear warm water,
     chalk in deeper clear water, salt in a dried-up cut-off basin, coal in a sea-level swamp).
   - Fold belts fold and bury that same layer cake; rock buried hot enough turns metamorphic.
   - Rifts hold their own fill of rift sediments and basalt flows.
   - Volcanic fields are basalt, andesite or rhyolite depending on their tectonic neighbours.
2. Which rock reaches the surface depends on how deep each cell has been cut into the story:
   valleys cut down into it, high fold-belt ground has been stripped (isostatic exhumation), and
   strata tilt and fold. One comparison per cell against the layer depths gives the outcrop map.
3. Loose cover comes from the glacial history in `terrain.glacial` (till, lake clay, outwash, dunes,
   kettle peat), rivers (alluvium, if hydro is given), steep slopes (colluvium, then bare rock) and
   young volcanoes (ash).
4. Soil depth comes from the soil production function (rock turns to soil more slowly as soil
   thickens), limited by time on young glacial ground and by slope everywhere.
5. Deposits are placed only where their geological rule holds, as a seeded Poisson scatter over the
   eligible ground. Nothing is forced to exist: a world with no chalk has no flint.

Every number comes from land/ledger.py (block: ledger_geology.py).
"""
from __future__ import annotations

from dataclasses import dataclass, field
import math

import numpy as np
from scipy import ndimage
from scipy.special import ndtri

from land.config import WorldSpec, rng, coords
from land.ledger import get

# ----------------------------------------------------------------------------------------------- classes
ROCKS = ("granite", "gneiss", "sandstone", "shale", "limestone", "chalk", "evaporite", "coal",
         "slate", "schist", "quartzite", "marble", "basalt", "andesite", "rhyolite", "rift_sediment")
R = {name: i for i, name in enumerate(ROCKS)}

SURFACES = ("bare_rock", "residuum", "till", "lake_clay", "outwash_gravel", "dune_sand",
            "kettle_peat", "alluvium", "colluvium", "volcanic_ash", "glacier_ice", "sea_floor")
S = {name: i for i, name in enumerate(SURFACES)}

# terrain.tectonic and terrain.glacial codes (CONTRACT.md)
T_SHIELD, T_PLATFORM, T_FOLD, T_VOLCANIC, T_RIFT = 0, 1, 2, 3, 4
G_NONE, G_TILL, G_HUMMOCKY, G_LAKE, G_SPILLWAY, G_OUTWASH, G_ICE = 0, 1, 2, 3, 4, 5, 6

# metamorphic equivalents: (low grade, high grade) for each sedimentary protolith
_META = {
    R["sandstone"]: (R["quartzite"], R["quartzite"]),
    R["shale"]: (R["slate"], R["schist"]),
    R["limestone"]: (R["marble"], R["marble"]),
    R["chalk"]: (R["marble"], R["marble"]),
    R["coal"]: (R["slate"], R["schist"]),
    R["rift_sediment"]: (R["quartzite"], R["gneiss"]),
    R["granite"]: (R["granite"], R["gneiss"]),
}


@dataclass
class Geology:
    """Geology layers on the world grid (row 0 = north edge, column 0 = west edge)."""
    bedrock: np.ndarray            # uint8 index into ROCKS: rock directly under the loose cover
    surface: np.ndarray            # uint8 index into SURFACES: what you stand on
    soil_depth_m: np.ndarray       # float32 m of soil (organic peat counts as soil)
    drift_m: np.ndarray            # float32 m of loose cover over bedrock (till, clay, sand, alluvium, soil)
    deposits: list                 # list of dicts, see make_geology
    story: dict                    # the seeded geological history (layers, volcanic fields, plutons)
    rock_names: tuple = ROCKS
    surface_names: tuple = SURFACES
    evaporite_kind: np.ndarray | None = None   # uint8 per cell: 0 none, 1 sulfate, 2 chloride (exposed salt rock)

    def rock_share(self) -> dict:
        """Share of the map per bedrock class, for checks against real-world proportions."""
        counts = np.bincount(self.bedrock.ravel(), minlength=len(ROCKS)) / self.bedrock.size
        return {ROCKS[i]: float(c) for i, c in enumerate(counts) if c > 0}


# ----------------------------------------------------------------------------------------------- helpers
def _smooth_noise(gen: np.random.Generator, n: int, scale_m: float, cell_m: float) -> np.ndarray:
    """Seeded smooth random field with mean 0 and standard deviation 1, features about scale_m wide."""
    sigma = max(scale_m / cell_m, 0.5)
    # Very wide filters on a big grid are cheaper on a coarser grid, then zoomed back up.
    step = max(1, int(sigma // 8))
    m = -(-n // step)
    white = gen.standard_normal((m, m)).astype(np.float32)
    f = ndimage.gaussian_filter(white, sigma / step, mode="wrap")
    if step > 1:
        f = ndimage.zoom(f, step, order=1)[:n, :n]
    f -= f.mean()
    sd = f.std()
    return (f / sd if sd > 0 else f).astype(np.float32)


def _uniform_from_noise(f: np.ndarray, lo: float, hi: float) -> np.ndarray:
    """Map a standard-normal smooth field to a uniform lo..hi draw per area (normal CDF)."""
    from scipy.special import ndtr
    return (lo + (hi - lo) * ndtr(f)).astype(np.float32)


def _slope_deg(h: np.ndarray, cell_m: float) -> np.ndarray:
    gz, gx = np.gradient(h.astype(np.float32), cell_m)
    return np.degrees(np.arctan(np.hypot(gx, gz))).astype(np.float32)


def _disc(r_cells: int) -> np.ndarray:
    y, x = np.ogrid[-r_cells:r_cells + 1, -r_cells:r_cells + 1]
    return (x * x + y * y) <= r_cells * r_cells


def _edge(mask: np.ndarray) -> np.ndarray:
    """Cells of mask that touch a cell outside it (a contact or margin)."""
    return mask & ~ndimage.binary_erosion(mask, border_value=1)


# ----------------------------------------------------------------------------------------------- story
def _layer_cake(gen: np.random.Generator, beds=None):
    """Seeded sedimentary history, oldest layer first: thickness, water depth, shore direction, flags.

    beds: optional (thicknesses oldest first, resistant flags) taken from the terrain's own strata, so the
    rock map and the benches and scarps the terrain carved come from one and the same layer stack."""
    n = int(gen.integers(get("geo_layers_min"), get("geo_layers_max") + 1))
    if beds is not None:
        n = len(beds[0])
    t_lo, t_hi = get("geo_layer_thick_m")
    d_lo, d_hi = get("geo_sea_depth_start_m")
    e_lo, e_hi = get("geo_evap_left_frac")
    p = get("geo_flag_prob")
    depth = float(gen.uniform(d_lo, d_hi))
    layers = []
    for i in range(n):
        if i:
            depth += float(gen.normal(0.0, get("geo_sea_depth_step_m")))
        th = float(gen.uniform(t_lo, t_hi))
        layers.append(dict(
            thickness_m=float(beds[0][i]) if beds is not None else th,
            resistant=None if beds is None else bool(beds[1][i]),
            water_depth_m=depth,
            shore_angle=float(gen.uniform(0, 2 * math.pi)),
            warm=bool(gen.random() < p), muddy=bool(gen.random() < p),
            arid=bool(gen.random() < p), restricted=bool(gen.random() < p),
            wet=bool(gen.random() < p),
            evap_left=float(gen.uniform(e_lo, e_hi)),
            age_index=i,
        ))
    return layers


def _facies(layer: dict, wd: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Rock laid down in one layer, from water depth (m, negative = land) and the layer's flags.

    Returns (rock class array, evaporite kind array 0/1 sulfate/2 chloride)."""
    fw = get("geo_fair_weather_wave_base_m")
    ch_lo, ch_hi = get("geo_chalk_depth_min_m"), get("geo_chalk_depth_max_m")
    clear = not layer["muddy"]
    rock = np.full(wd.shape, R["shale"], np.uint8)            # default: quiet-water mud
    evk = np.zeros(wd.shape, np.uint8)
    land = wd < 0
    rock[land] = R["coal"] if layer["wet"] else R["sandstone"]   # sea-level swamp or river/dune sand
    shallow = (wd >= 0) & (wd < fw)
    rock[shallow] = R["sandstone"]                               # above wave base: sand
    if layer["warm"] and clear:
        rock[(wd >= 0) & (wd < ch_lo)] = R["limestone"]          # clear warm shallow water: lime
        rock[(wd >= ch_lo) & (wd <= ch_hi)] = R["chalk"]         # clear deeper shelf water: chalk
    if layer["restricted"] and layer["arid"] and layer["evap_left"] <= get("geo_gypsum_frac"):
        evap = (wd >= 0) & (wd < fw)                             # shallow cut-off basin that dried down
        rock[evap] = R["evaporite"]
        evk[evap] = 2 if layer["evap_left"] <= get("geo_halite_frac") else 1
    res = layer.get("resistant")
    if res is True:          # the terrain eroded this bed as resistant: mud facies become sand (terrain _strata: resistant = sandstone/limestone)
        rock[rock == R["shale"]] = R["sandstone"]
    elif res is False:       # weak bed: resistant facies become mudrock (keep coal and evaporite)
        rock[np.isin(rock, (R["sandstone"], R["limestone"], R["chalk"]))] = R["shale"]
    return rock, evk


def _water_depth(layer: dict, X: np.ndarray, Z: np.ndarray) -> np.ndarray:
    """Water depth for one layer: deepens away from the old shore at the sourced shelf gradient."""
    a = layer["shore_angle"]
    dist = X * math.cos(a) + Z * math.sin(a)                    # metres offshore along the seaward direction
    return (layer["water_depth_m"] + dist * math.tan(math.radians(get("geo_shelf_gradient_deg")))).astype(np.float32)


def _rift_fill(gen: np.random.Generator):
    lo, hi = get("geo_rift_layers")
    t_lo, t_hi = get("geo_rift_layer_thick_m")
    n = int(gen.integers(lo, hi + 1))
    first_basalt = bool(gen.random() < get("geo_flag_prob"))    # which unit is on top; they alternate below
    return [dict(rock="basalt" if (i % 2 == 0) == first_basalt else "rift_sediment",
                 thickness_m=float(gen.uniform(t_lo, t_hi))) for i in range(n)]


# ----------------------------------------------------------------------------------------------- main
def make_geology(spec: WorldSpec, terrain, hydro=None) -> Geology:
    """Build bedrock, surface cover, soil depth and deposits from the terrain (and rivers, if given).

    terrain: object with height (m), tectonic (int classes), glacial (int classes), ice_thickness (m),
             setting (dict; optional keys: 'volcanic_age_ma', 'exposure_yr').
    hydro:   optional object with any of river_lines, discharge_m3s, lake_depth, lake_terminal (bool grid
             of terminal / closed-basin lake cells), water_frac.

    Deposits are dicts with: kind, x, z (m from map centre, x east, z south), depth_m (cover to dig
    through), size, size_units, quality (0..1), host, rule (the geology rule that put it there), plus
    kind-specific keys (salt_kind, form, lick, renew_yr ...).
    """
    n, cell = spec.N, spec.cell_m
    h = np.asarray(terrain.height, dtype=np.float32)
    tect = np.asarray(terrain.tectonic).astype(np.int16)
    glac = np.asarray(terrain.glacial).astype(np.int16)
    ice = np.asarray(terrain.ice_thickness, dtype=np.float32)
    setting = dict(getattr(terrain, "setting", {}) or {})
    assert h.shape == (n, n), f"height shape {h.shape} does not match spec N={n}"

    X, Z = coords(spec)
    slope = _slope_deg(h, cell)
    zref = ndimage.gaussian_filter(h, get("geo_ref_surface_m") / cell, mode="nearest")
    incision = np.maximum(zref - h, 0.0).astype(np.float32)   # how far valleys cut below the regional surface

    story: dict = {}

    # ---------------- basement: gneiss with granite plutons
    g_base = rng(spec, "geology.basement")
    pl = _smooth_noise(g_base, n, get("geo_pluton_scale_m"), cell)
    granite = pl > ndtri(1.0 - get("geo_pluton_share"))
    plut_lab, n_plut = ndimage.label(granite)
    tin_plutons = np.flatnonzero(g_base.random(n_plut) < get("geo_tin_pluton_prob")) + 1
    story["plutons"] = dict(count=int(n_plut), tin_bearing=tin_plutons.tolist())
    basement = np.where(granite, R["granite"], R["gneiss"]).astype(np.uint8)

    # ---------------- layer cake (platform and fold belt share it)
    g_lay = rng(spec, "geology.layers")
    ts = setting.get("strata")
    beds = None
    if ts:
        b = np.asarray(ts["bed_bounds_m"], np.float64)
        beds = (np.diff(b), np.asarray(ts["resistant"], bool))
    layers = _layer_cake(g_lay, beds)
    top_down = layers[::-1]                                     # youngest first = top of the stack
    tops = np.cumsum([0.0] + [L["thickness_m"] for L in top_down])   # depth of each layer's top, then base
    stack_m = float(tops[-1])
    a = g_lay.uniform(0, 2 * math.pi)
    dip = math.tan(math.radians(g_lay.uniform(*get("geo_platform_dip_deg"))))
    tilt = (X * math.cos(a) + Z * math.sin(a)) * dip
    tilt -= tilt.min()                                          # tilt only ever buries, never lifts the top
    plat_depth = None
    if ts:
        # the terrain's datum: stratigraphic level = height - S, S = dip x (up-dip distance from map mean)
        dn = math.radians(ts["dip_toward_deg"])
        up = -(X * math.cos(dn) + Z * math.sin(dn))
        datum = ts["dip_m_per_km"] / 1000.0 * (up - up.mean())
        plat_depth = np.maximum(float(b[-1]) - (h - datum), 0.0).astype(np.float32)
        story["strata_from_terrain"] = True
    story["layers_oldest_first"] = layers
    story["stack_thickness_m"] = stack_m

    # fold belt geometry and exhumation
    g_fold = rng(spec, "geology.folds")
    lam = g_fold.uniform(*get("geo_fold_wavelength_m"))
    fa = g_fold.uniform(0, math.pi)
    fold = get("geo_fold_amp_frac") * lam * np.sin(2 * math.pi * (X * math.cos(fa) + Z * math.sin(fa)) / lam
                                                  + g_fold.uniform(0, 2 * math.pi))
    rc, rm = get("geo_rho_crust"), get("geo_rho_mantle")
    exhum = np.maximum(zref, 0.0) * rc / (rm - rc)              # high belts stripped about a root's worth
    story["fold"] = dict(wavelength_m=float(lam), exhumation_per_m_height=rc / (rm - rc))

    depth = np.zeros((n, n), np.float32)                        # depth below the stack top of the exposed rock
    plat = tect == T_PLATFORM
    foldm = tect == T_FOLD
    depth[plat] = (plat_depth if plat_depth is not None else incision + tilt)[plat]
    depth[foldm] = np.maximum(incision + exhum + fold, 0.0)[foldm]
    vol0 = tect == T_VOLCANIC
    depth[vol0] = incision[vol0]          # rock under a volcanic pile, if a valley cuts through it

    bed = basement.copy()
    evk = np.zeros((n, n), np.uint8)
    # thrust sheets repeat the layer cake in a fold belt (the wedge is thickened by stacking)
    reps = int(g_fold.integers(get("geo_thrust_repeats")[0], get("geo_thrust_repeats")[1] + 1))
    story["fold"]["thrust_repeats"] = reps
    limit = np.where(foldm, stack_m * reps, stack_m)
    layered = (plat | foldm | (tect == T_VOLCANIC)) & (depth < limit)
    idx = np.clip(np.searchsorted(tops, np.mod(depth, stack_m), side="right") - 1, 0, len(top_down) - 1)
    for i, L in enumerate(top_down):
        m = layered & (idx == i)
        if m.any():
            rk, ek = _facies(L, _water_depth(L, X[m], Z[m]))
            bed[m], evk[m] = rk, ek

    # metamorphism in fold belts, from the burial temperature of the rock now exposed
    t_c = get("geo_surface_temp_c") + get("geo_geotherm_c_per_km") * (incision + exhum) / 1000.0
    low = foldm & (t_c >= get("geo_meta_low_c"))
    high = foldm & (t_c >= get("geo_meta_high_c"))
    for src, (lo_r, hi_r) in _META.items():
        bed[low & ~high & (bed == src)] = lo_r
        bed[high & (bed == src)] = hi_r
    evk[bed != R["evaporite"]] = 0
    story["fold"]["max_exposed_temp_c"] = float(t_c[foldm].max()) if foldm.any() else None

    # ---------------- rifts: own fill of basalt and rift sediment
    g_rift = rng(spec, "geology.rift")
    fill = _rift_fill(g_rift)
    rift = tect == T_RIFT
    if rift.any():
        rtops = np.cumsum([0.0] + [u["thickness_m"] for u in fill])
        ridx = np.searchsorted(rtops, incision, side="right") - 1
        for i, u in enumerate(fill):
            bed[rift & (ridx == i)] = R[u["rock"]]
        # below the fill: basement (already in bed)
    story["rift_fill_top_down"] = fill

    # ---------------- volcanic fields
    g_volc = rng(spec, "geology.volcanic")
    vol = tect == T_VOLCANIC
    vlab, n_v = ndimage.label(vol)
    vol_age = np.zeros((n, n), np.float32)
    rhyolite = np.zeros((n, n), bool)
    rift_basalt_fields = np.zeros((n, n), bool)
    fields = []
    if n_v:
        nbr = int(get("geo_volc_neighbour_cells"))
        ring = ndimage.binary_dilation(vol, iterations=nbr) & ~vol
        rh_noise = _smooth_noise(g_volc, n, get("geo_rhyolite_patch_m"), cell)
        a_lo, a_hi = get("geo_volc_age_ma")
        p_lo, p_hi = get("geo_volc_pile_m")
        objs = ndimage.find_objects(vlab)
        for k in range(1, n_v + 1):
            sl = objs[k - 1]
            sl = tuple(slice(max(s.start - nbr, 0), s.stop + nbr) for s in sl)
            reg = vlab[sl] == k
            near = ndimage.binary_dilation(reg, iterations=nbr) & ring[sl]
            nb = tect[sl][near]
            if (nb == T_FOLD).any():
                ctx = "arc"            # volcanoes beside a fold belt: convergent margin
            elif (nb == T_RIFT).any():
                ctx = "rift"
            else:
                ctx = "hotspot"
            age = float(setting.get("volcanic_age_ma",
                                    math.exp(g_volc.uniform(math.log(a_lo), math.log(a_hi)))))
            pile = float(g_volc.uniform(p_lo, p_hi))
            altered = bool(g_volc.random() < get("geo_copper_alteration_prob"))
            share = get("geo_rhyolite_share")[ctx]
            thr = ndtri(1.0 - share)
            main = R["andesite"] if ctx == "arc" else R["basalt"]
            in_pile = reg & (incision[sl] < pile)
            sub_bed = bed[sl]
            sub_bed[in_pile] = main
            rh = in_pile & (rh_noise[sl] > thr)
            sub_bed[rh] = R["rhyolite"]
            rhyolite[sl] |= rh
            vol_age[sl][reg] = age
            if ctx == "rift" and altered:
                rift_basalt_fields[sl] |= in_pile & (sub_bed == R["basalt"])
            fields.append(dict(id=k, context=ctx, age_ma=age, pile_m=pile, cells=int(reg.sum()),
                               copper_alteration=altered))
    story["volcanic_fields"] = fields
    # rift-fill basalts are rift basalts too; they get one alteration roll for the whole rift
    rift_alt = bool(g_rift.random() < get("geo_copper_alteration_prob"))
    story["rift_copper_alteration"] = rift_alt
    if rift_alt:
        rift_basalt_fields |= rift & (bed == R["basalt"])

    # ---------------- glacial cover and drift thickness
    g_drift = rng(spec, "geology.drift")
    exposure_yr = float(setting.get("exposure_yr",
                                    max(get("geo_lgm_end_ka") - spec.start_ka, 0.0) / 2.0 * 1000.0))
    dn = _smooth_noise(g_drift, n, get("geo_drift_area_scale_m"), cell)
    blanket = np.where(tect == T_SHIELD, _uniform_from_noise(dn, *get("geo_shield_drift_m")),
                       _uniform_from_noise(dn, *get("geo_drift_thick_m")))
    glaciated = (glac > G_NONE) & (glac < G_ICE)
    drift = np.zeros((n, n), np.float32)
    thin_by_cut = np.isin(glac, (G_TILL, G_HUMMOCKY, G_SPILLWAY, G_OUTWASH))
    drift[glaciated] = np.where(thin_by_cut, np.maximum(blanket - incision, 0.0), blanket)[glaciated]

    surf = np.full((n, n), S["residuum"], np.uint8)
    surf[glac == G_TILL] = S["till"]
    surf[glac == G_HUMMOCKY] = S["till"]
    surf[glac == G_LAKE] = S["lake_clay"]
    surf[glac == G_SPILLWAY] = S["outwash_gravel"]
    dunes = (h - ndimage.gaussian_filter(h, get("geo_dune_relief_sigma_m") / cell, mode="nearest")) > 0
    surf[(glac == G_OUTWASH) & dunes] = S["dune_sand"]
    surf[(glac == G_OUTWASH) & ~dunes] = S["outwash_gravel"]

    # kettle hollows in hummocky dead-ice ground
    if hydro is not None and getattr(hydro, "lake_depth", None) is not None:
        hollow = np.asarray(hydro.lake_depth) > 0
    else:
        w = int(get("geo_kettle_window_cells"))
        hollow = (ndimage.grey_closing(h, size=(w, w)) - h) >= get("geo_kettle_min_m")
    peat = (glac == G_HUMMOCKY) & hollow
    surf[peat] = S["kettle_peat"]

    young_volc = vol & (vol_age < get("geo_quaternary_ma")) & (glac == G_NONE)
    surf[young_volc] = S["volcanic_ash"]

    # glaciated ground cut down to rock (spillway walls, deep cuts) is fresh bare rock at the start era
    surf[glaciated & (drift <= 0.0)] = S["bare_rock"]

    # ---------------- rivers: alluvium belts
    river_cells, lines = _river_belts(spec, hydro)
    flatish = slope < get("geo_colluvium_slope_deg")
    allu = river_cells & flatish & (glac != G_ICE) & (h >= 0)
    surf[allu] = S["alluvium"]
    drift[allu] = np.maximum(drift[allu], get("geo_alluvium_thick_m"))

    # ---------------- slopes: colluvium, then bare rock; aprons below cliffs
    c_s, b_s = get("geo_colluvium_slope_deg"), get("geo_bare_rock_slope_deg")
    not_ice = glac != G_ICE
    surf[not_ice & (slope >= c_s) & (slope < b_s)] = S["colluvium"]
    cliff = not_ice & (slope >= b_s)
    surf[cliff] = S["bare_rock"]
    apron = ndimage.binary_dilation(cliff) & ~cliff & not_ice & (slope < b_s) & (h >= 0)
    surf[apron & (surf != S["alluvium"])] = S["colluvium"]

    surf[glac == G_ICE] = S["glacier_ice"]
    surf[(h < 0) & (glac != G_ICE)] = S["sea_floor"]

    # ---------------- soil depth (soil production function)
    P0, k = get("geo_soil_P0_m_yr"), get("geo_soil_k_per_m")
    h_steady = max(math.log(P0 / get("geo_erosion_m_yr")) / k, 0.0)       # residual soil on old ground
    h_time = math.log1p(k * P0 * exposure_yr) / k                         # soil grown since the ice left
    slope_factor = np.clip(1.0 - slope / b_s, 0.0, 1.0)
    base_soil = np.where(glaciated | allu, min(h_time, h_steady), h_steady).astype(np.float32)
    soil = base_soil * slope_factor
    soil[peat] = get("geo_peat_rate_m_yr") * exposure_yr
    soil[np.isin(surf, (S["bare_rock"], S["glacier_ice"], S["sea_floor"]))] = 0.0
    soil = soil.astype(np.float32)
    unglac_land = (glac == G_NONE) & (h >= 0)
    drift[unglac_land] = np.maximum(drift[unglac_land], soil[unglac_land])
    drift[surf == S["bare_rock"]] = 0.0
    story["soil"] = dict(steady_m=h_steady, since_ice_m=h_time, exposure_yr=exposure_yr)

    geo = Geology(bedrock=bed, surface=surf, soil_depth_m=soil, drift_m=drift.astype(np.float32),
                  deposits=[], story=story, evaporite_kind=evk)

    # ---------------- deposits
    ctx = dict(spec=spec, X=X, Z=Z, h=h, slope=slope, incision=incision, tect=tect, glac=glac,
               plut_lab=plut_lab, tin_plutons=tin_plutons, rhyolite=rhyolite, vol_age=vol_age,
               rift_basalt=rift_basalt_fields, peat=peat, allu=allu, lines=lines, hydro=hydro,
               layers_top_down=top_down, tops=tops, depth=depth, platform=plat)
    geo.deposits = _deposits(geo, ctx)
    return geo


# ----------------------------------------------------------------------------------------------- rivers
def _parse_line(line):
    """Read one river polyline in whatever simple form hydro gives: dict, object or (n, >=2) array.

    Returns (xz (n,2) float array in metres, discharge per vertex, width_m per vertex) or None."""
    def pick(obj, names):
        for nm in names:
            v = obj.get(nm) if isinstance(obj, dict) else getattr(obj, nm, None)
            if v is not None:
                return v
        return None
    if isinstance(line, (np.ndarray, list, tuple)):
        arr = np.asarray(line, dtype=np.float64)
        if arr.ndim != 2 or arr.shape[1] < 2:
            return None
        q = arr[:, 2] if arr.shape[1] > 2 else np.zeros(len(arr))
        w = arr[:, 3] if arr.shape[1] > 3 else np.zeros(len(arr))
        return arr[:, :2], q, w
    pts = pick(line, ("xz", "points", "coords", "xy", "vertices"))
    if pts is None:
        return None
    pts = np.asarray(pts, dtype=np.float64)
    nv = len(pts)
    q = pick(line, ("discharge_m3s", "discharge", "q", "Q"))
    w = pick(line, ("width_m", "width", "w"))
    q = np.broadcast_to(np.asarray(q if q is not None else 0.0, dtype=np.float64), (nv,)).copy()
    w = np.broadcast_to(np.asarray(w if w is not None else 0.0, dtype=np.float64), (nv,)).copy()
    return pts[:, :2], q, w


def _river_belts(spec: WorldSpec, hydro):
    """Cells inside each river's meander belt (belt = ratio x bankfull width), plus parsed lines."""
    n, cell = spec.N, spec.cell_m
    mask = np.zeros((n, n), bool)
    lines = []
    if hydro is None:
        return mask, lines
    raw = getattr(hydro, "river_lines", None) or []
    ratio = get("geo_belt_to_width")
    groups: dict[int, list] = {}
    for line in raw:
        p = _parse_line(line)
        if p is None or len(p[0]) < 1:
            continue
        xz, q, w = p
        lines.append((xz, q, w))
        # densify to half-cell spacing so belts are continuous
        if len(xz) > 1:
            seg = np.diff(xz, axis=0)
            L = np.hypot(seg[:, 0], seg[:, 1])
            k = np.maximum(np.ceil(L / (cell / 2)).astype(int), 1)
            t = np.concatenate([np.arange(kk) / kk for kk in k])
            si = np.repeat(np.arange(len(seg)), k)
            pts = xz[si] + seg[si] * t[:, None]
            wv = w[si] + (w[si + 1] - w[si]) * t
            pts = np.vstack([pts, xz[-1:]])
            wv = np.append(wv, w[-1])
        else:
            pts, wv = xz, w
        col = np.floor((pts[:, 0] + spec.half_m) / cell).astype(int)
        row = np.floor((pts[:, 1] + spec.half_m) / cell).astype(int)
        ok = (col >= 0) & (col < n) & (row >= 0) & (row < n)
        rad = np.round(0.5 * ratio * wv / cell).astype(int)
        for r in np.unique(rad[ok]):
            sel = ok & (rad == r)
            groups.setdefault(int(r), []).append((row[sel], col[sel]))
    if not raw and getattr(hydro, "discharge_m3s", None) is not None:
        mask |= np.asarray(hydro.discharge_m3s) >= get("geo_fallback_river_q_m3s")
    for r, parts in groups.items():
        pm = np.zeros((n, n), bool)
        for rr, cc in parts:
            pm[rr, cc] = True
        mask |= ndimage.binary_dilation(pm, structure=_disc(r)) if r > 0 else pm
    return mask, lines


# ----------------------------------------------------------------------------------------------- deposits
def _deposits(geo: Geology, c: dict) -> list:
    """Sparse deposit list. Each kind: an eligibility rule (geology), then a seeded Poisson scatter."""
    spec = c["spec"]
    cell = spec.cell_m
    km2 = (cell / 1000.0) ** 2
    dens = get("geo_site_density")
    qual = get("geo_quality")
    dig = get("geo_dig_limit_m")
    bed, surf, drift = geo.bedrock, geo.surface, geo.drift_m
    land = (c["h"] >= 0) & (surf != S["glacier_ice"])
    reach = land & (drift <= dig)                                # bedrock within hand-digging depth
    out: list = []

    def scatter(kind: str, mask: np.ndarray, density: float):
        """Seeded Poisson scatter of sites over the eligible cells; returns flat cell indices."""
        g = rng(spec, f"geology.dep.{kind}")
        cells = np.flatnonzero(mask)
        if cells.size == 0:
            return cells, g
        k = int(g.poisson(density * cells.size * km2))
        k = min(k, cells.size)
        return np.sort(g.choice(cells, size=k, replace=False)), g

    def emit(kind, idxs, g, host_fn, depth_fn, size, size_units, quality_fn, rule, **extra_fn):
        X, Z = c["X"].ravel(), c["Z"].ravel()
        for i in idxs:
            jx, jz = g.uniform(-0.5, 0.5, 2) * cell
            d = dict(kind=kind, x=float(X[i] + jx), z=float(Z[i] + jz),
                     depth_m=float(depth_fn(i)), size=float(size(i) if callable(size) else size),
                     size_units=size_units, quality=float(quality_fn(i)), host=host_fn(i), rule=rule)
            for key, fn in extra_fn.items():
                d[key] = fn(i)
            out.append(d)

    flat = lambda a: a.ravel()  # noqa: E731
    bedf, surff, driftf = flat(bed), flat(surf), flat(drift)
    rock_name = lambda i: ROCKS[bedf[i]]  # noqa: E731
    surf_name = lambda i: SURFACES[surff[i]]  # noqa: E731
    cover = lambda i: driftf[i]  # noqa: E731
    cell_area = cell * cell

    # chert / flint: bands and nodules in limestone and chalk
    m = reach & np.isin(bed, (R["limestone"], R["chalk"]))
    idx, g = scatter("chert", m, dens["chert"])
    emit("chert", idx, g, rock_name, cover, cell_area, "m2 outcrop",
         lambda i: qual["flint"] if bedf[i] == R["chalk"] else qual["chert"],
         "Chert/flint forms as bands and nodules inside limestone and chalk (Wikipedia Chalk; Clayton, "
         "Humberside Geologist 10)",
         variety=lambda i: "flint" if bedf[i] == R["chalk"] else "chert")

    # quartzite cobbles: resistant cobbles in outwash, till and river gravel bars
    m = land & np.isin(surf, (S["outwash_gravel"], S["till"])) | (c["allu"] & (c["glac"] > G_NONE))
    idx, g = scatter("quartzite_cobbles", m, dens["quartzite_cobbles"])
    emit("quartzite_cobbles", idx, g, surf_name, lambda i: 0.0, cell_area, "m2 gravel surface",
         lambda i: qual["quartzite_cobbles"],
         "Hard quartzite (and chert) survives ice and river transport as rounded cobbles in till, outwash and "
         "gravel bars (Cypress Hills Formation cobble gravels as stand-in; design 30, R9)")

    # obsidian: margins of young rhyolite flows only
    rhy_margin = _edge(c["rhyolite"]) & reach & (c["vol_age"] < get("geo_obsidian_max_age_ma"))
    idx, g = scatter("obsidian", rhy_margin, dens["obsidian"])
    vaf = c["vol_age"].ravel()
    emit("obsidian", idx, g, lambda i: "rhyolite", cover, cell_area, "m2 flow margin",
         lambda i: max(0.0, 1.0 - vaf[i] / get("geo_obsidian_max_age_ma")),
         "Obsidian forms at the margins of rhyolitic flows and devitrifies with age; older than Miocene is rare "
         "(Wikipedia Obsidian)", age_ma=lambda i: float(vaf[i]))

    # clay: drained glacial-lake floors and floodplains
    for kind_q, msk, rule in (
            ("lake_clay", land & (surf == S["lake_clay"]),
             "Silt and clay settle in calm water on glacial lake floors (glacial lake clays; design 30, R9)"),
            ("alluvial_clay", land & c["allu"],
             "Overbank flood mud settles on floodplains (design 30)")):
        idx, g = scatter(f"clay.{kind_q}", msk, dens["clay"])
        emit("clay", idx, g, surf_name, lambda i: 0.0, cell_area, "m2 clay surface", lambda i, q=kind_q: qual[q],
             rule, variety=lambda i, v=kind_q: v)

    # pyrite: shale, coal, chalk nodules; veins along pluton margins and in fold-belt slate/schist
    hosts = np.isin(bed, (R["shale"], R["coal"], R["chalk"]))
    veins = (_edge(c["plut_lab"] > 0) | (np.isin(bed, (R["slate"], R["schist"])) & (c["tect"] == T_FOLD)))
    m = reach & (hosts | veins)
    idx, g = scatter("pyrite", m, dens["pyrite"])
    emit("pyrite", idx, g, rock_name, cover, cell_area, "m2 host outcrop", lambda i: qual["pyrite"],
         "Pyrite occurs in shale, coal, chalk nodules and hydrothermal veins (Wikipedia Pyrite; design 30)",
         form=lambda i: "vein" if bedf[i] in (R["granite"], R["gneiss"], R["slate"], R["schist"]) else "nodule")

    # ochre: oxidised cap (gossan) over pyrite-bearing rock at the surface
    gossan = land & (hosts | veins) & (drift <= get("geo_outcrop_cover_m"))
    idx, g = scatter("ochre", gossan, dens["ochre"])
    emit("ochre", idx, g, rock_name, cover, cell_area, "m2 stained outcrop", lambda i: qual["ochre_gossan"],
         "Weathering oxidises iron sulfides at outcrop to limonite/goethite (gossan), the yellow-brown ochre "
         "earths (Wikipedia Gossan, Ochre)", variety=lambda i: "gossan")

    # bog iron: iron-bearing groundwater oxidising in wetlands
    wet = c["peat"].copy()
    hy = c["hydro"]
    if hy is not None and getattr(hy, "water_frac", None) is not None:
        wf = np.asarray(hy.water_frac)
        wet |= (wf > 0) & (wf < 1) & land
    idx, g = scatter("bog_iron", wet & land, dens["bog_iron"])
    emit("bog_iron", idx, g, surf_name, lambda i: 0.0, cell_area, "m2 wetland", lambda i: qual["bog_iron"],
         "Iron-bearing groundwater discharging into bogs oxidises and precipitates iron (Wikipedia Bog iron; "
         "USGS OFR 03-346)", renew_yr=lambda i: get("geo_bog_iron_renew_yr"))
    # rotting bog iron is also an ochre source
    n_bog = len(idx)
    for d in out[-n_bog:] if n_bog else []:
        out.append(dict(d, kind="ochre", quality=qual["ochre_bog"], variety="bog_iron_ochre",
                        rule="Bog iron (limonite) is itself a yellow ochre earth (Wikipedia Ochre)"))

    # salt 1: brine springs and licks where an evaporite layer lies within the dissolution depth
    out.extend(_salt(geo, c, scatter, land))

    # native copper: amygdaloidal tops of hydrothermally altered rift basalts
    m = reach & c["rift_basalt"]
    idx, g = scatter("native_copper", m, dens["native_copper"])
    a_lo, a_hi = get("geo_amygdaloid_top_frac")
    emit("native_copper", idx, g, lambda i: "basalt", cover, cell_area, "m2 amygdaloid outcrop",
         lambda i: qual["native_copper"],
         "Native copper fills amygdaloidal flow tops of altered rift basalts (Keweenawan Portage Lake Volcanics, "
         "USGS PP 754-C)", amygdaloid_top_frac=lambda i: float(g.uniform(a_lo, a_hi)))

    # tin: greisen at the roof margins of tin-bearing granite plutons
    tin_pl = np.isin(c["plut_lab"], c["tin_plutons"])
    roof = _edge(tin_pl) & (bed == R["granite"]) & reach
    idx, g = scatter("tin", roof, dens["tin"])
    emit("tin", idx, g, lambda i: "granite (greisen)", cover, cell_area, "m2 greisen zone", lambda i: qual["tin"],
         "Cassiterite forms in greisen and quartz veins at the upper margins of late granites (Wikipedia Greisen, "
         "Cassiterite)")

    # building stone: outcrops of usable rock, and fieldstone boulders on till
    props = get("geo_rock_props")
    good = np.zeros(len(ROCKS), bool)
    for nm, (hard, splits, lime) in props.items():
        good[R[nm]] = hard >= get("geo_building_min_hardness") or splits or lime
    m = land & (drift <= get("geo_outcrop_cover_m")) & good[bed]
    idx, g = scatter("building_stone", m, dens["building_stone"])
    emit("building_stone", idx, g, rock_name, cover, cell_area, "m2 outcrop", lambda i: props[ROCKS[bedf[i]]][0] / 10,
         "Usable stone where bedrock outcrops; splitting and lime-burning follow rock type (rock property table)",
         splits=lambda i: props[ROCKS[bedf[i]]][1], burns_to_lime=lambda i: props[ROCKS[bedf[i]]][2])
    m = land & (surf == S["till"])
    idx, g = scatter("fieldstone", m, dens["fieldstone"])
    emit("building_stone", idx, g, lambda i: "glacial boulders", lambda i: 0.0, cell_area, "m2 boulder field",
         lambda i: qual["fieldstone"], "Till carries boulders (erratics) usable as fieldstone (design 30)",
         splits=lambda i: False, burns_to_lime=lambda i: False)

    # freshwater mussel beds: permanent, gentle, stable-bed river reaches
    out.extend(_mussels(geo, c))
    return out


def _salt(geo, c, scatter, land) -> list:
    spec = c["spec"]
    cell = spec.cell_m
    dens = get("geo_site_density")
    out = []
    X, Z = c["X"].ravel(), c["Z"].ravel()
    # depth below ground to the top of each evaporite layer (only in layered ground)
    top_down, tops = c["layers_top_down"], c["tops"]
    lay_depth = c["depth"]
    best = np.full(lay_depth.shape, np.inf, np.float32)
    kind = np.zeros(lay_depth.shape, np.uint8)
    for i, L in enumerate(top_down):
        m = c["platform"]
        if not (L["restricted"] and L["arid"] and L["evap_left"] <= get("geo_gypsum_frac")):
            continue
        rk, ek = _facies(L, _water_depth(L, c["X"], c["Z"]))
        sub = np.where(rk == R["evaporite"], ek, 0).astype(np.uint8)
        dtop = tops[i] - lay_depth                              # m below this cell's ground
        ok = m & (sub > 0) & (dtop >= 0) & (dtop < best)
        best[ok], kind[ok] = dtop[ok], sub[ok]
    names = {1: "sulfate", 2: "chloride"}
    # springs rise in valley floors where the salt bed is inside the dissolution zone
    spring_ok = land & (best <= get("geo_dissolution_depth_m")) & (c["incision"] > 0) & \
        (c["slope"] < get("geo_colluvium_slope_deg"))
    idx, g = scatter("salt_spring", spring_ok, dens["salt_spring"])
    bf, kf = best.ravel(), kind.ravel()
    for i in idx:
        jx, jz = g.uniform(-0.5, 0.5, 2) * cell
        out.append(dict(kind="salt", x=float(X[i] + jx), z=float(Z[i] + jz), depth_m=get("geo_brine_pit_depth_m"),
                        size=cell * cell, size_units="m2 spring ground", quality=get("geo_quality")["salt_" + names[int(kf[i])]],
                        host="evaporite at %.0f m" % bf[i], form="brine_spring", lick=True,
                        salt_kind=names[int(kf[i])],
                        rule="Groundwater dissolves buried evaporite above about 500 m and rises as brine "
                             "springs in valleys; animals lick them (Prairie Evaporite, Petch 2006)"))
    # exposed salt rock (evaporite at the bedrock surface within digging reach) is a lick too
    evk = geo.evaporite_kind
    m = land & (geo.bedrock == R["evaporite"]) & (geo.drift_m <= get("geo_dig_limit_m"))
    idx, g = scatter("salt_outcrop", m, dens["salt_outcrop"])
    ef, df = evk.ravel(), geo.drift_m.ravel()
    for i in idx:
        jx, jz = g.uniform(-0.5, 0.5, 2) * cell
        out.append(dict(kind="salt", x=float(X[i] + jx), z=float(Z[i] + jz), depth_m=float(df[i]),
                        size=cell * cell, size_units="m2 salt rock", quality=get("geo_quality")["salt_" + names.get(int(ef[i]), "sulfate")],
                        host="evaporite", form="salt_rock", lick=bool(df[i] <= 0.0),
                        salt_kind=names.get(int(ef[i]), "sulfate"),
                        rule="Evaporite beds (gypsum then halite as water evaporates, Wikipedia Evaporite)"))
    # playa crusts on terminal (closed-basin) lakes, when hydro marks them
    hy = c["hydro"]
    term = _terminal_mask(hy)
    if term is not None:
        term = np.asarray(term, bool)
        lab, nl = ndimage.label(term)
        if nl:
            r = int(round(get("geo_playa_catchment_m") / cell))
            sulfate_src = np.isin(geo.bedrock, (R["shale"], R["coal"], R["chalk"])) | (evk == 1)
            volcanic_src = np.isin(geo.bedrock, (R["basalt"], R["andesite"], R["rhyolite"]))
            cms = ndimage.center_of_mass(term, lab, range(1, nl + 1))
            sizes = ndimage.sum(term, lab, range(1, nl + 1))
            n = spec.N
            for (ry, cx), sz in zip(cms, sizes):
                y0, y1 = max(int(ry) - r, 0), min(int(ry) + r + 1, n)
                x0, x1 = max(int(cx) - r, 0), min(int(cx) + r + 1, n)
                if sulfate_src[y0:y1, x0:x1].any():
                    sk = "sulfate"
                elif volcanic_src[y0:y1, x0:x1].mean() > 0.5:
                    sk = "carbonate"
                else:
                    sk = "chloride"
                out.append(dict(kind="salt", x=float((cx + 0.5) * cell - spec.half_m),
                                z=float((ry + 0.5) * cell - spec.half_m), depth_m=0.0,
                                size=float(sz * cell * cell), size_units="m2 lake bed (seasonal crust)",
                                quality=get("geo_quality")["salt_" + sk], host="terminal lake", form="playa_crust",
                                lick=True, salt_kind=sk, crust_m=get("geo_salt_crust_m"),
                                rule="Terminal lakes concentrate inflow salts; sulfate where the catchment holds "
                                     "pyrite or gypsum, soda (carbonate) from volcanic catchments, else chloride "
                                     "(Hardie & Eugster 1970 brine evolution; Petch 2006 crusts)"))
    return out


def _terminal_mask(hy):
    """Bool grid of terminal (closed-basin, no outflow) lake and playa cells, or None.

    Reads hydro's per-lake records: Lake.terminal with lake_id (standing water) or basin_id (a dry playa
    has no water cells, so its basin floor stands in). Falls back to an explicit lake_terminal grid."""
    if hy is None:
        return None
    lakes = getattr(hy, "lakes", None)
    lid = getattr(hy, "lake_id", None)
    if lakes is not None and lid is not None:
        flag = np.array([bool(L.terminal) for L in lakes] + [False], bool)   # index -1 -> False
        lid = np.asarray(lid)
        term = flag[np.where(lid >= 0, lid, len(lakes))]
        bid, sk = getattr(hy, "basin_id", None), getattr(hy, "sink_kind", None)
        if bid is not None and sk is not None:
            # a dry playa has no water cells; its closed-basin sink (the bottom where the last water stood)
            # marks the salt flat
            playa = np.array([bool(L.terminal and L.playa) for L in lakes] + [False], bool)
            bid = np.asarray(bid)
            term = term | (playa[np.where(bid >= 0, bid, len(lakes))] & (np.asarray(sk) == 3))
        return term
    t = getattr(hy, "lake_terminal", None)
    return None if t is None else np.asarray(t, bool)


def _mussels(geo, c) -> list:
    spec = c["spec"]
    cell, n = spec.cell_m, spec.N
    out = []
    lines = c["lines"]
    if not lines:
        return out
    g = rng(spec, "geology.dep.mussels")
    per_km = get("geo_site_density")["mussel_bed_per_km"]
    qmin, smax = get("geo_mussel_min_q_m3s"), get("geo_mussel_max_slope")
    stable = np.isin(geo.surface, (S["alluvium"], S["outwash_gravel"], S["till"], S["lake_clay"]))
    h = c["h"]
    for xz, q, w in lines:
        if len(xz) < 2:
            continue
        col = np.clip(((xz[:, 0] + spec.half_m) / cell).astype(int), 0, n - 1)
        row = np.clip(((xz[:, 1] + spec.half_m) / cell).astype(int), 0, n - 1)
        seg = np.hypot(*np.diff(xz, axis=0).T)
        dz = np.abs(np.diff(h[row, col]))
        s = np.where(seg > 0, dz / np.maximum(seg, 1e-6), 0.0)
        ok = (q[1:] >= qmin) & (s <= smax) & stable[row[1:], col[1:]]
        good_len_km = float(seg[ok].sum()) / 1000.0
        k = int(g.poisson(per_km * good_len_km))
        if k == 0:
            continue
        cand = np.flatnonzero(ok) + 1
        pick = g.choice(cand, size=min(k, cand.size), replace=False, p=seg[ok] / seg[ok].sum())
        for j in np.sort(pick):
            out.append(dict(kind="mussel_bed", x=float(xz[j, 0]), z=float(xz[j, 1]), depth_m=0.0,
                            size=float(seg[j - 1] * max(w[j], 1.0)), size_units="m2 river bed",
                            quality=get("geo_quality")["mussel"], host=SURFACES[geo.surface[row[j], col[j]]],
                            discharge_m3s=float(q[j]),
                            rule="Freshwater mussel beds form in permanent rivers where the bed is stable and "
                                 "shear stress low (Morales et al. 2006, JNABS 25:664)"))
    return out
