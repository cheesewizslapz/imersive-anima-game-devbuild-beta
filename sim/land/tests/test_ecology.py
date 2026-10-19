"""Tests for land/ecology.py, built on synthetic climate, water, soil and terrain (no other helper's module)."""
import time
from types import SimpleNamespace

import numpy as np
import pytest

from land.config import WorldSpec, coords
from land.ecology import B, BIOMES, GAME_GROUPS, make_ecology, _miami, _belt_centres, _province_centres
from land.ledger import L, get

# A northern-continental monthly cycle (mean of the 12 values about 1.6 C) used as a base shape.
CYCLE = np.array([-15.5, -12.5, -5.5, 4.0, 11.0, 16.0, 18.5, 17.5, 11.0, 4.0, -5.5, -12.5], np.float32)


def synthetic(spec, offset_c=0.0, precip=450.0, with_water=True):
    """Climate warming southward and with distance from a central hill; a lake, a river and soils."""
    n = spec.N
    X, Z = coords(spec)
    r = np.hypot(X, Z) / spec.half_m
    height = (1800.0 * np.clip(1.0 - r, 0.0, 1.0)).astype(np.float32)          # cone hill to 1.8 km
    lapse = 6.5e-3 * height                                                    # 6.5 C/km
    south = (Z / spec.half_m) * 6.0                                            # 12 K north-south spread
    tm = (CYCLE[:, None, None] + offset_c + south[None] - lapse[None]).astype(np.float32)
    p = (precip * (1.0 + 0.6 * X / spec.half_m)).astype(np.float32)           # wetter to the east
    climate = SimpleNamespace(temp_month_c=tm, precip_mm=p)

    lake_depth = np.zeros((n, n), np.float32)
    water_frac = np.zeros((n, n), np.float32)
    if with_water:
        cx, cz, rad = -0.5 * spec.half_m, 0.5 * spec.half_m, 0.15 * spec.half_m
        d = np.hypot(X - cx, Z - cz)
        lake = d < rad
        lake_depth[lake] = 4.0 * (1.0 - d[lake] / rad)                         # 0 at shore, 4 m centre
        water_frac[lake] = 1.0
        river = (np.abs(Z + 0.3 * spec.half_m) < spec.cell_m / 2.0) & (X > 0)
        water_frac[river] = 0.2
    wet = water_frac > 0
    # distance to fresh water (cheap: Chebyshev rings up to 3 cells)
    dist = np.full((n, n), np.inf, np.float32)
    dist[wet] = 0.0
    for k in range(1, 4):
        grown = np.zeros_like(wet)
        for dy in (-k, 0, k):
            for dx in (-k, 0, k):
                grown |= np.roll(np.roll(wet, dy, 0), dx, 1)
        dist = np.where(grown & ~np.isfinite(dist), k * spec.cell_m, dist)
    hydro = SimpleNamespace(lake_depth=lake_depth, water_frac=water_frac, dist_fresh_m=dist)

    g = np.random.default_rng(7)
    geology = SimpleNamespace(surface=g.integers(0, 7, (n, n)).astype(np.int8))
    ice = np.zeros((n, n), np.float32)
    ice[:n // 10, :n // 10] = 500.0                                            # an ice cap in the NW corner
    terrain = SimpleNamespace(height=height, ice_thickness=ice)
    return climate, hydro, geology, terrain


def uniform(spec, months, precip):
    """Same climate everywhere, no water, till soil, flat lowland."""
    n = spec.N
    tm = np.broadcast_to(np.asarray(months, np.float32)[:, None, None], (12, n, n)).copy()
    climate = SimpleNamespace(temp_month_c=tm, precip_mm=np.full((n, n), precip, np.float32))
    terrain = SimpleNamespace(height=np.full((n, n), 300.0, np.float32), ice_thickness=np.zeros((n, n), np.float32))
    geology = SimpleNamespace(surface=np.zeros((n, n), np.int8))
    return climate, None, geology, terrain


SMALL = WorldSpec(seed=3, size_m=32768, cell_m=128)
TINY = WorldSpec(seed=3, size_m=1024, cell_m=128)


@pytest.fixture(scope="module")
def eco_small():
    return make_ecology(SMALL, *synthetic(SMALL))


def _arrays(eco):
    yield "biome", eco.biome
    for k in ("biotemp_c", "pet_ratio", "growing_season_days", "growing_season_mean_c", "npp_g_m2_yr",
              "tree_cover", "fuel_t_ha", "fuel_input_t_ha_yr", "forage_kcal_ha_yr", "fish_kg_ha",
              "fish_yield_kg_ha_yr"):
        yield k, getattr(eco, k)
    for g, a in eco.game_capacity.items():
        yield "game." + g, a


def test_shapes_and_finite(eco_small):
    n = SMALL.N
    for name, a in _arrays(eco_small):
        assert a.shape == (n, n), name
        assert np.isfinite(a).all(), name


def test_determinism():
    a = make_ecology(SMALL, *synthetic(SMALL))
    b = make_ecology(SMALL, *synthetic(SMALL))
    for (name, x), (_, y) in zip(_arrays(a), _arrays(b)):
        assert np.array_equal(x, y), name


def test_ranges(eco_small):
    e = eco_small
    assert e.biome.max() < len(BIOMES)
    assert (e.tree_cover >= 0).all() and (e.tree_cover <= 1).all()
    assert (e.npp_g_m2_yr >= 0).all() and e.npp_g_m2_yr.max() < get("eco.npp.miami.max") * 2
    assert (e.forage_kcal_ha_yr >= 0).all()
    assert (e.fuel_t_ha >= 0).all() and e.fuel_t_ha.max() <= get("eco.fuel.closed_forest_cwd_t_ha")
    assert (e.growing_season_days >= 0).all() and (e.growing_season_days <= 365.01).all()
    assert (e.biotemp_c >= 0).all() and (e.biotemp_c <= 30).all()
    for g in GAME_GROUPS:
        assert (e.game_capacity[g] >= 0).all()


def test_overrides(eco_small):
    climate, hydro, geology, terrain = synthetic(SMALL)
    e = eco_small
    assert (e.biome[terrain.ice_thickness > 0] == B["ice"]).all()
    lake = hydro.lake_depth > 0
    shallow = lake & (hydro.lake_depth <= get("eco.wetland.max_emergent_depth_m")) & (terrain.ice_thickness == 0)
    deep = lake & ~shallow & (terrain.ice_thickness == 0)
    assert (e.biome[shallow] == B["wetland"]).all()
    assert (e.biome[deep] == B["lake"]).all()
    assert (e.fish_kg_ha[(hydro.water_frac == 0)] == 0).all()
    assert (e.fish_kg_ha[deep] > 0).all()
    river = (hydro.water_frac > 0) & ~lake
    assert e.game_capacity["beaver_colonies"][river].min() > 0
    rock = geology.surface == 5
    assert (e.biome[rock & ~lake & (terrain.ice_thickness == 0)] != B["steppe"]).all()


def test_varied_landscape(eco_small):
    """The synthetic map spans cold hilltop to warm lowland, so several zones must appear (a check, not a target)."""
    present = set(BIOMES[i] for i in np.unique(eco_small.biome))
    assert {"ice", "lake", "wetland", "tundra"} <= present
    assert present & {"boreal_forest", "temperate_forest", "steppe"}


@pytest.mark.parametrize("months,precip,expect", [
    ([27.0] * 12, 3000.0, "tropical_rainforest"),
    ([27.0] * 12, 100.0, "warm_desert"),
    ([-20.0] * 12, 200.0, "polar_desert"),
    (list(CYCLE + 3.0), 900.0, "temperate_forest"),
    (list(CYCLE + 3.0), 350.0, "steppe"),
    (list(CYCLE + 3.0), 250.0, "cold_desert"),
    (list(CYCLE - 3.0), 500.0, "boreal_forest"),
])
def test_holdridge_cases(months, precip, expect):
    e = make_ecology(TINY, *uniform(TINY, months, precip))
    assert (e.biome == B[expect]).all(), BIOMES[int(e.biome[0, 0])]


def test_treeline_turns_forest_to_tundra():
    """Cool summers (season mean below 6.4 C) but a forest-belt biotemperature: open woodland, then tundra."""
    months = np.array([-8, -6, -2, 3, 5.5, 6.5, 7.5, 7, 5.5, 3, -2, -6], np.float32)  # BT about 3.2, mean < 6.4
    e = make_ecology(TINY, *uniform(TINY, list(months), 600.0))
    assert not e.treeline_ok.any()
    assert (e.biome == B["tundra"]).all()                   # 1.3 SD below the isotherm: tundra ...
    assert (e.tree_cover > 0).all() and (e.tree_cover < 0.1).all()   # ... with a few scattered trees
    # 2 K colder summers (winter unchanged; biotemperature 2.0, subpolar): no trees to speak of
    summer = np.where(months > 0, months - 2.0, months)
    e2 = make_ecology(TINY, *uniform(TINY, list(summer), 600.0))
    assert (e2.biome == B["tundra"]).all()
    assert (e2.tree_cover < 1e-3).all()


def test_treeline_is_a_gradient():
    """Warming the summer step by step moves a cell tundra -> open woodland -> boreal forest, with tree
    cover rising monotonically and never jumping by more than a small step."""
    base = np.array([-8, -6, -2, 3, 5.5, 6.5, 7.5, 7, 5.5, 3, -2, -6], np.float32)
    covers, biomes = [], []
    for d in np.arange(-2.0, 3.01, 0.25):
        e = make_ecology(TINY, *uniform(TINY, list(np.where(base > 0, base + d, base)), 600.0))
        covers.append(float(e.tree_cover[0, 0]))
        biomes.append(BIOMES[int(e.biome[0, 0])])
    assert biomes[0] == "tundra" and biomes[-1] == "boreal_forest" and "forest_tundra" in biomes
    assert all(b <= a + 1e-6 for a, b in zip(covers[1:], covers[:-1])) or all(
        a <= b + 1e-6 for a, b in zip(covers[:-1], covers[1:]))
    assert max(b - a for a, b in zip(covers[:-1], covers[1:])) < 0.15
    # the forest_tundra band is contiguous, between tundra and forest
    first_open, last_open = biomes.index("forest_tundra"), len(biomes) - 1 - biomes[::-1].index("forest_tundra")
    assert set(biomes[first_open:last_open + 1]) == {"forest_tundra"}


# ------------------------------------------------------------------------ water and sun follow the ground
def sloped(spec, months, precip, lat_deg, height):
    """One climate everywhere, a given height field, no water, till soil."""
    n = spec.N
    tm = np.broadcast_to(np.asarray(months, np.float32)[:, None, None], (12, n, n)).copy()
    climate = SimpleNamespace(temp_month_c=tm, precip_mm=np.full((n, n), precip, np.float32), lat_deg=lat_deg)
    terrain = SimpleNamespace(height=np.asarray(height, np.float32), ice_thickness=np.zeros((n, n), np.float32))
    geology = SimpleNamespace(surface=np.zeros((n, n), np.int8))
    return climate, None, geology, terrain


SEMIARID = [-3, -1, 4, 10, 16, 21, 23, 22, 18, 11, 5, 0]   # cool temperate, BT 10.8


def test_higher_twi_never_drier():
    """At equal climate, a cell with a higher wetness index never gets a drier moisture ratio or class."""
    spec = WorldSpec(seed=1, size_m=64 * 128, cell_m=128)
    X, Z = coords(spec)
    height = 200.0 + 0.05 * X + 40.0 * np.sin(Z / 900.0)      # a tilted plain with east-west swales
    e = make_ecology(spec, *sloped(spec, SEMIARID, 330.0, 48.0, height))
    twi, per = e.twi.ravel(), e.pet_ratio.ravel()
    order = np.argsort(twi)
    # PET ratio against TWI must be non-increasing once the small solar differences are removed:
    # compare cells of equal solar ratio
    for s in np.unique(np.round(e.solar_ratio.ravel(), 3)):
        m = np.round(e.solar_ratio.ravel(), 3) == s
        if m.sum() < 5:
            continue
        o = np.argsort(twi[m])
        assert (np.diff(per[m][o]) <= 1e-5).all()
    # and the humidity province (zone % 8, higher = wetter) is non-decreasing with TWI overall
    prov = (e.holdridge_zone.ravel() % 8).astype(int)
    assert np.corrcoef(twi, prov)[0, 1] > 0.0
    assert twi.max() - twi.min() > 2.0                        # the swales really differ
    assert len(np.unique(e.biome)) >= 2                        # the landscape is no longer one blob


def test_pole_facing_slope_never_drier_than_equator_facing():
    """Same climate, same slope: a north-facing slope (northern hemisphere) is at least as wet as a
    south-facing one, in PET ratio, humidity province and tree cover."""
    spec = WorldSpec(seed=1, size_m=64 * 128, cell_m=128)
    X, Z = coords(spec)
    ridge = 400.0 - 0.25 * np.abs(Z)                         # east-west ridge: north side faces north
    e = make_ecology(spec, *sloped(spec, SEMIARID, 330.0, 48.0, ridge))
    n = spec.N
    north, south = e.pet_ratio[:n // 2 - 2], e.pet_ratio[n // 2 + 2:]
    assert north.mean() < south.mean()
    assert (e.solar_ratio[:n // 2 - 2] < 1.0).all() and (e.solar_ratio[n // 2 + 2:] > 1.0).all()
    assert e.tree_cover[:n // 2 - 2].mean() >= e.tree_cover[n // 2 + 2:].mean()
    assert (e.holdridge_zone[:n // 2 - 2] % 8).mean() >= (e.holdridge_zone[n // 2 + 2:] % 8).mean()
    # flat ground is untouched by the sun correction
    flat = make_ecology(spec, *sloped(spec, SEMIARID, 330.0, 48.0, np.full((n, n), 300.0)))
    assert np.allclose(flat.solar_ratio, 1.0, atol=1e-6)
    # southern hemisphere: the sides swap
    s = make_ecology(spec, *sloped(spec, SEMIARID, 330.0, -48.0, ridge))
    assert s.pet_ratio[:n // 2 - 2].mean() > s.pet_ratio[n // 2 + 2:].mean()


def test_ground_determinism():
    spec = WorldSpec(seed=1, size_m=64 * 128, cell_m=128)
    X, Z = coords(spec)
    height = 200.0 + 0.05 * X + 40.0 * np.sin(Z / 900.0)
    a = make_ecology(spec, *sloped(spec, SEMIARID, 330.0, 48.0, height))
    b = make_ecology(spec, *sloped(spec, SEMIARID, 330.0, 48.0, height))
    for k in ("twi", "solar_ratio", "precip_eff_mm", "tree_prob", "biome", "pet_ratio"):
        assert np.array_equal(getattr(a, k), getattr(b, k)), k
    assert np.isfinite(a.twi).all() and np.isfinite(a.solar_ratio).all()


def test_twi_own_d8_matches_given_area():
    """When hydro supplies drainage_area_km2 the index must agree with the in-module D8 on the same height."""
    from land.ecology import topographic_wetness, _d8_area_cells
    spec = WorldSpec(seed=1, size_m=48 * 128, cell_m=128)
    X, Z = coords(spec)
    height = (300.0 + 0.1 * X + 30.0 * np.sin(Z / 700.0)).astype(np.float32)
    area_km2 = _d8_area_cells(height, 128.0) * (128.0 * 128.0) / 1e6
    t1, _, _ = topographic_wetness(height, 128.0, None)
    t2, _, _ = topographic_wetness(height, 128.0, area_km2)
    assert np.allclose(t1, t2, atol=1e-4)
    assert area_km2.max() > area_km2.min()


def test_npp_at_zone_centre_equals_table():
    """At the geometric centre of a Holdridge hexagon the Miami ratio is 1, so NPP = the W&L mean."""
    bt_c = _belt_centres()[3]                         # cool temperate centre, about 8.49 C
    per_c = _province_centres()[5]                    # humid centre, about 0.707
    p = get("eco.holdridge.pet_mm_per_c") * bt_c / per_c
    e = make_ecology(TINY, *uniform(TINY, [bt_c] * 12, p))
    assert e.biome[0, 0] == B["temperate_forest"]
    assert np.allclose(e.npp_g_m2_yr, get("eco.npp.wl.temperate_seasonal_forest"), rtol=1e-4)


def test_miami_reference_values():
    """Lieth 1973 Miami model: NPP_T(0 C) = 3000 / (1 + e^1.315) = 636; NPP_P(1000 mm) = 1460."""
    assert abs(float(_miami(np.array(0.0), None)) - 3000 / (1 + np.exp(1.315))) < 1e-6
    assert abs(float(_miami(np.array(40.0), np.array(1000.0))) - 3000 * (1 - np.exp(-0.664))) < 1e-6


def test_year_multiplier():
    e = make_ecology(TINY, *uniform(TINY, list(CYCLE), 500.0))
    a = e.forage_year_multiplier(SMALL, 20000)
    b = e.forage_year_multiplier(SMALL, 20000)
    assert np.array_equal(a["boreal_forest"], b["boreal_forest"])
    m = a["boreal_forest"]
    assert abs(m.mean() - 1.0) < 0.1 and (m > 0).all()
    assert abs(m.std() / m.mean() - get("eco.forage_var.berry_cv_local")) < 0.25
    assert (a["ice"] == 1).all()


def test_ledger_entries_tagged():
    eco = [k for k in L if k.startswith("eco.")]
    assert len(eco) > 50
    for k in eco:
        e = L[k]
        assert e.tag in ("SOURCED", "ESTIMATE", "ASSUMPTION")
        assert len(e.source) > 20, k
    for b in BIOMES:
        assert f"eco.forage.{b}" in L


def test_speed_small():
    args = synthetic(SMALL)
    make_ecology(SMALL, *args)                        # warm numba cache
    t = time.perf_counter()
    make_ecology(SMALL, *args)
    assert time.perf_counter() - t < 3.0


# Test climates checked against Holdridge's published life-zone chart (Holdridge 1967, Life Zone Ecology; zone
# list as restated by IIASA / Leemans 1990). Uniform monthly means, so biotemperature = mean temperature when
# every month is inside 0..30 C. Each row: months, precipitation, expected Holdridge hexagon -> our biome.
HOLDRIDGE_CHART = [
    # tropical (BT >= 24): 4000 mm, PER 0.40 -> tropical wet forest
    ([27.0] * 12, 4000.0, "tropical", "perhumid", "tropical_rainforest"),
    # tropical dry forest: 26 C, 1000 mm, PER 1.53
    ([26.0] * 12, 1000.0, "tropical", "subhumid", "tropical_seasonal_forest"),
    # tropical very dry forest (savanna country): 26 C, 600 mm, PER 2.55
    ([26.0] * 12, 600.0, "tropical", "semiarid", "savanna"),
    # tropical desert scrub: 26 C, 120 mm, PER 12.8
    ([26.0] * 12, 120.0, "tropical", "perarid", "warm_desert"),
    # subtropical moist forest (frost-free side of 12-24 C): 21 C, 2000 mm, PER 0.62
    ([21.0] * 12, 2000.0, "subtropical", "humid", "tropical_seasonal_forest"),
    # subtropical dry forest: 20 C, 900 mm, PER 1.31 (seed 1's lowland case)
    ([20.0] * 12, 900.0, "subtropical", "subhumid", "tropical_seasonal_forest"),
    # Mediterranean: mild wet winter, hot dry summer, BT 15.5, 550 mm, PER 1.66 -> warm temperate dry forest
    ([8, 9, 11, 13, 17, 21, 24, 24, 21, 17, 12, 9], 550.0, "warm_temperate", "subhumid", "woodland_shrub"),
    # warm temperate moist forest: 14 C, 1200 mm, PER 0.69
    ([14.0] * 12, 1200.0, "warm_temperate", "humid", "temperate_forest"),
    # temperate deciduous: BT 10.8, 1000 mm, PER 0.64 -> cool temperate moist forest
    ([-3, -1, 4, 10, 16, 21, 23, 22, 18, 11, 5, 0], 1000.0, "cool_temperate", "humid", "temperate_forest"),
    # cold grassland: same temperatures, 400 mm, PER 1.59 -> cool temperate steppe
    ([-3, -1, 4, 10, 16, 21, 23, 22, 18, 11, 5, 0], 400.0, "cool_temperate", "subhumid", "steppe"),
    # boreal: BT 4.8, 500 mm, PER 0.57 -> boreal moist forest
    ([-20, -17, -10, -1, 7, 13, 16, 14, 8, 0, -9, -17], 500.0, "boreal", "humid", "boreal_forest"),
    # tundra: BT 1.6, 300 mm, PER 0.31 -> subpolar wet tundra
    ([-25, -24, -20, -12, -3, 4, 8, 6, 1, -8, -17, -22], 300.0, "subpolar", "perhumid", "tundra"),
    # seed 3 (59 N, 12 ka): BT 2.1, 868 mm -> subpolar rain tundra (cool summers fail the treeline too)
    ([-13.4, -12.8, -9.7, -4.7, 0.9, 5.4, 7.8, 7.3, 4.0, -1.0, -6.6, -11.1], 868.0, "subpolar", "superhumid", "tundra"),
    # polar: BT below 1.5 -> the chart's single polar desert zone
    ([-30, -29, -26, -20, -10, -2, 2, 1, -5, -15, -24, -28], 100.0, "polar", None, "polar_desert"),
]


@pytest.mark.parametrize("months,precip,belt,province,expect", HOLDRIDGE_CHART)
def test_holdridge_chart(months, precip, belt, province, expect):
    from land.ecology import BELTS, PROVINCES
    e = make_ecology(TINY, *uniform(TINY, months, precip))
    z = int(e.holdridge_zone[0, 0])
    assert BELTS[z // 8] == belt, (BELTS[z // 8], float(e.biotemp_c[0, 0]))
    if province is not None:
        assert PROVINCES[z % 8] == province, (PROVINCES[z % 8], float(e.pet_ratio[0, 0]))
    assert (e.biome == B[expect]).all(), BIOMES[int(e.biome[0, 0])]


def test_frost_line_splits_warm_row():
    """Same rainfall ratio, either side of the critical temperature line: warm temperate vs subtropical."""
    line = get("eco.holdridge.critical_line_c")
    assert abs(line - 12.0 * np.sqrt(2.0)) < 0.01
    lo = make_ecology(TINY, *uniform(TINY, [line - 0.5] * 12, 1500.0))
    hi = make_ecology(TINY, *uniform(TINY, [line + 0.5] * 12, 1500.0))
    assert lo.biome[0, 0] == B["temperate_forest"]
    assert hi.biome[0, 0] == B["tropical_seasonal_forest"]


def test_display_labels():
    from land.ecology import BIOME_LABELS
    e = make_ecology(TINY, *uniform(TINY, [10.0] * 12, 800.0))
    assert len(e.biome_labels) == len(e.biome_names) == len(BIOMES)
    assert len(set(e.biome_labels)) == len(BIOMES)
    # open water and the ice sheet are named so a legend with its own Sea / Lake / Ice rows can skip them
    for b in ("ocean", "lake"):
        assert "water" in BIOME_LABELS[B[b]].lower()
    assert "ice" in BIOME_LABELS[B["ice"]].lower()
    for i, lab in enumerate(BIOME_LABELS):
        if BIOMES[i] not in ("ocean", "lake", "ice"):
            assert "water" not in lab.lower() and "ice" not in lab.lower(), lab
