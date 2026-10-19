"""Tests for land/terrain.py at the small test size (N = 256) plus an opt-in full-size timing run.

Run: python3 -m pytest land/tests -q            (small tests, a few seconds each)
     LAND_FULL=1 python3 -m pytest land/tests -q -k full   (full 1719 x 1719 map, < 60 s budget)
"""
import os
import re
import time

import numpy as np
import pytest

from land.config import WorldSpec
from land import ledger
from land.terrain import (make_terrain, Terrain, TECTONIC_NAMES, GLACIAL_NAMES, G_ICE, G_SPILLWAY, G_DEADICE,
                          _ice_tables, _ela, _IceStory)

SMALL = dict(size_m=32768.0, cell_m=128.0)


def small(seed):
    return WorldSpec(seed=seed, **SMALL)


def _rift_only_seeds(k=2, style="basin_and_range"):
    """The first seeds whose whole map is one rift province of the given style (regions are rolled per world,
    so tests that need a full rift map look one up instead of hard-coding a seed)."""
    from land.terrain import _roll_setting, _gen
    out = []
    for s in range(1, 2000):
        st = _roll_setting(_gen(small(s), "setting"))
        if set(st["regions"]) == {"rift"} and st["rift_style"] == style:
            out.append(s)
            if len(out) == k:
                return out
    raise AssertionError("no rift-only seed found")


def _seeds_with_ice(k=3, lat=52.0):
    """The first small seeds whose terrain has some ice at the given latitude."""
    out = []
    for s in range(1, 200):
        if (make_terrain(small(s), lat).ice_thickness > 0).any():
            out.append(s)
            if len(out) == k:
                return out
    raise AssertionError("no seed with ice found")


@pytest.fixture(scope="module")
def t52():
    return make_terrain(small(1), 52.0)


def test_shapes_types_and_finite(t52):
    n = small(1).N
    assert isinstance(t52, Terrain)
    for a in (t52.height, t52.ice_thickness):
        assert a.shape == (n, n) and a.dtype == np.float32 and np.isfinite(a).all()
    assert t52.tectonic.shape == (n, n) and t52.tectonic.dtype == np.uint8
    assert t52.glacial.shape == (n, n) and t52.glacial.dtype == np.uint8
    assert t52.tectonic.max() < len(TECTONIC_NAMES)
    assert t52.glacial.max() < len(GLACIAL_NAMES)


def test_same_seed_same_world():
    a = make_terrain(small(5), 47.0)
    b = make_terrain(small(5), 47.0)
    for f in ("height", "tectonic", "glacial", "ice_thickness"):
        assert np.array_equal(getattr(a, f), getattr(b, f)), f
    assert a.setting["primary"] == b.setting["primary"]


def test_different_seed_different_world():
    a = make_terrain(small(5), 47.0)
    b = make_terrain(small(6), 47.0)
    assert not np.array_equal(a.height, b.height)


@pytest.mark.parametrize("seed,lat", [(1, 52.0), (7, 64.0), (14, 40.0), (17, 46.0), (6, -30.0), (3, 0.0)])
def test_physical_ranges(seed, lat):
    t = make_terrain(small(seed), lat)
    h, ice = t.height, t.ice_thickness
    assert h.min() > -3000 and h.max() < 9000            # Earth's land and shelf range
    assert ice.min() >= 0 and ice.max() < 4500           # thicker than any ice sheet at 12 ka is wrong
    assert ((ice > 0) == (t.glacial == G_ICE)).all()     # ice class and ice thickness agree


def test_no_ice_sheet_in_the_tropics():
    for seed in range(1, 6):
        t = make_terrain(small(seed), 10.0)
        assert not t.setting["ice_sheet_present"]
        assert t.setting["ice"]["glaciated_share"] == 0.0


def test_antarctic_latitudes_are_ice_covered():
    t = make_terrain(small(2), -78.0)
    assert t.setting["ice_sheet_present"]
    assert (t.ice_thickness > 0).mean() > 0.9


def test_latitude_rule_is_poleward_monotone():
    for hemi in (1, -1):
        la, a, b = _ice_tables(hemi)
        assert (np.diff(a) >= 0).all() and (np.diff(b) >= 0).all()
        assert (b <= a + 1e-12).all()                    # never more ice at 12 ka than at the LGM


def test_snowline_falls_poleward_and_lgm_lower():
    lat = np.array([0.0, 30.0, 50.0, 70.0])
    e = _ela(lat, ledger.get("terrain.summer_dt_12ka_c"))
    assert (np.diff(e) < 0).all()
    assert (_ela(lat, 0.0, lgm=True) < _ela(lat, 0.0)).all()


def test_spillways_in_sourced_ranges():
    found = 0
    for seed in (1, 7, 28):
        t = make_terrain(small(seed), 56.0)
        for sp in t.setting["spillways"]:
            w0, w1 = ledger.get("terrain.spillway_width_m")
            d0, d1 = ledger.get("terrain.spillway_depth_m")
            assert w0 <= sp["width_m"] <= w1 and d0 <= sp["depth_m"] <= d1
            found += 1
        if found == 0:
            assert not (t.glacial == G_SPILLWAY).any()


def test_volcanoes_only_in_volcanic_province():
    for seed in range(1, 40):
        t = make_terrain(small(seed), 35.0)
        if "volcanic" not in (t.setting["primary"], t.setting["secondary"]):
            assert t.setting["volcanoes"] == []


def test_every_number_comes_from_the_ledger():
    src = open(os.path.join(os.path.dirname(__file__), "..", "terrain.py")).read()
    used = set(re.findall(r'"(terrain\.[a-z0-9_]+)"', src))
    used |= {f"terrain.relief_{k}_m" for k in ("shield", "platform")}
    missing = [k for k in used if k not in ledger.L]
    assert not missing, missing
    for k, e in ledger.L.items():
        if k.startswith("terrain."):
            assert e.tag in ("SOURCED", "ESTIMATE", "ASSUMPTION") and e.source


def _sheet_world(seed=33, lat_off=0.05):
    """A small world whose ice-sheet margin at the start era crosses the map (seed 33's sector draw has ice)."""
    sp = small(seed)
    m = _IceStory(sp, 48.0).margin_lat(sp.start_ka)
    assert m is not None
    return sp, make_terrain(sp, m + lat_off)


def test_remnant_ice_follows_the_bed():
    """Ice surface = margin profile; no ice where the ground stands above it (nunataks, ice-free uplands),
    thickness = surface minus ground where it does not."""
    sp, t = _sheet_world()
    st = t.setting
    assert st["ice_sheet_present"]
    S = st["ice_surface_m"]
    inside = np.isfinite(S)
    assert inside.any()
    high = inside & (t.height >= S)
    low = inside & (t.height < S)
    # the SHEET's own ice (a mountain glacier may still sit on a nunatak peak, which is real)
    sheet = st["_sheet_ice_m"]
    assert high.any() and (sheet[high] == 0).all()
    assert np.allclose(sheet[low], S[low] - t.height[low], atol=1e-3)
    assert (t.ice_thickness >= sheet - 1e-3).all()
    # the ice-sheet share is not the whole region inside the margin where ground pokes through
    assert st["ice"]["nunatak_share"] == pytest.approx(high.sum() / inside.sum())
    # mountain glaciers are capped by the perfectly plastic profile: no multi-km ice on a small map
    assert t.ice_thickness.max() < 1500


def test_ice_is_a_profile_rising_inland():
    """Thin ice at the margin, thick ice far inside: the sheet is a profile, not a blanket of one depth."""
    sp, t = _sheet_world()
    S = t.setting["ice_surface_m"]
    inside = np.isfinite(S)
    thk = t.ice_thickness
    # the thinnest ice lies next to the margin, the thickest furthest in: a profile, not a blanket
    d = np.where(inside, S - t.height, np.nan)
    rows_in = np.flatnonzero(np.nanmax(d, axis=1) > 0)
    near, far = rows_in.max(), rows_in.min()          # margin to the south (north = ice)
    assert np.nanmean(thk[near]) < np.nanmean(thk[far])


def test_kettles_are_clustered():
    """Clark-Evans nearest-neighbour ratio under 1 inside dead-ice moraine: pothole complexes, not uniform noise."""
    from scipy.spatial import cKDTree
    for seed in range(33, 120):              # first ice-sheet world with a dead-ice moraine belt on the map
        try:
            sp, t = _sheet_world(seed)
        except AssertionError:
            continue
        kp = t.setting.get("kettle_points")
        if kp is not None and (kp["zone"] == G_DEADICE).sum() >= 20:
            break
    else:
        raise AssertionError("no ice-sheet world with a dead-ice moraine belt")
    sel = kp["zone"] == G_DEADICE
    pts = np.c_[kp["rows"][sel], kp["cols"][sel]].astype(float) * sp.cell_m
    dist, _ = cKDTree(pts).query(pts, k=2)
    area = (t.glacial == G_DEADICE).sum() * sp.cell_m ** 2
    expected = 0.5 / np.sqrt(len(pts) / area)
    assert dist[:, 1].mean() / expected < 1.0


def test_small_size_is_fast():
    t0 = time.time()
    make_terrain(small(28), 46.0)                         # a mountain seed (slowest path)
    assert time.time() - t0 < 20.0


@pytest.mark.skipif(not os.environ.get("LAND_FULL"), reason="full-size run is opt-in (LAND_FULL=1)")
def test_full_size_under_budget():
    t0 = time.time()
    t = make_terrain(WorldSpec(seed=28), 46.0)
    assert time.time() - t0 < 60.0
    assert t.height.shape == (1719, 1719)


@pytest.mark.parametrize("seed", _rift_only_seeds())
def test_rift_has_range_front_scarps(seed):
    """A basin-and-range seed has normal-fault range fronts: the largest band of steep ground (steeper than the
    gentlest sourced facet slope) is long, narrow and runs along the fault strike, and the basin floors between
    ranges are flat sediment fill. Run on a 64 km map (N = 256, 256 m cells) so a whole range fits."""
    import math
    from scipy import ndimage as ndi
    cell = 256.0
    t = make_terrain(WorldSpec(seed=seed, size_m=65536.0, cell_m=cell), 30.0)
    st = t.setting
    assert st["rift"]["style"] == "basin_and_range"
    gz, gx = np.gradient(t.height.astype(np.float64), cell)
    slope = np.hypot(gx, gz)
    zone = t.tectonic == TECTONIC_NAMES.index("rift")
    steep = zone & (slope > np.tan(np.radians(np.mean(ledger.get("terrain.range_front_slope_deg")))))
    lab, nl = ndi.label(steep, structure=np.ones((3, 3)))
    assert nl > 0, "no high-slope band in the rift"
    big = int(np.argmax(ndi.sum(steep, lab, range(1, nl + 1)))) + 1
    r, c = np.nonzero(lab == big)
    assert r.size > 300
    w, v = np.linalg.eigh(np.cov(np.vstack([c, r])))
    a = math.radians(st["rift"]["axis_deg"])
    assert math.sqrt(w[1] / w[0]) > 4.0, "steep ground is not a linear range front"
    assert abs(v[0, 1] * math.cos(a) + v[1, 1] * math.sin(a)) > 0.8, "range front not along strike (the long-wave bend allows ~35 deg)"
    floor = st["rift_basin_floor"] & zone
    assert floor.mean() > 0.2
    assert np.median(slope[floor]) < np.tan(np.radians(0.5)), "basin floors should be flat fill"


@pytest.mark.parametrize("seed", _seeds_with_ice())
def test_glacier_has_no_holes_below_ice_surface(seed):
    """Ice fills to a surface: any bare patch enclosed by ice must stand above the ice around it (a nunatak)."""
    from scipy import ndimage as ndi
    t = make_terrain(small(seed), 52.0)
    ice = t.ice_thickness > 0
    assert ice.any()
    holes = ndi.binary_fill_holes(ice) & ~ice
    lab, nl = ndi.label(holes)
    if nl == 0:
        return
    ring = ndi.binary_dilation(holes, structure=np.ones((3, 3))) & ice
    ring_lab = ndi.grey_dilation(lab, size=(3, 3)) * ring
    idx = np.arange(1, nl + 1)
    surf = ndi.mean(t.height + t.ice_thickness, ring_lab, idx)
    low = ndi.minimum(t.height, lab, idx)
    assert np.all(low >= surf - 1e-3), "bare hole below the surrounding ice surface"


def test_lgm_glaciers_cut_cirques():
    """Where Ice Age glaciers reached valley heads above the LGM snowline, cirques are cut."""
    t = make_terrain(small(32), 52.0)
    c = t.setting.get("cirques")
    assert c and c["count"] > 0
    lo, hi = ledger.get("terrain.cirque_length_m")
    assert lo <= c["length_m"] <= hi


def _relay_dips(probe):
    """Notch depth along a probe, as a share of the local throw. Behind a straight front the range height above
    its basin fill is a fixed share of the throw, so (z - fill) / throw is constant along strike; a notch at a
    relay ramp shows as that share dropping below its median. Range tips (throw under a fifth of the fault's
    largest) are left out: there the range really does plunge under the fill."""
    T = probe["throw_m"]
    ok = T > 0.2 * T.max()
    R = (probe["z_m"][ok] - probe["base_m"]) / T[ok]
    return np.maximum(0.0, np.median(R) - R) / max(float(np.median(R)), 1e-9)


@pytest.mark.parametrize("seed", [6, 9])
def test_relay_ramps_leave_no_notches(seed):
    """Sampled 2 km into the range on a line following the trace, the structure never dips at a segment
    boundary by more than the assumed relay-ramp relief (a share of the local throw)."""
    t = make_terrain(WorldSpec(seed=seed, size_m=65536.0, cell_m=256.0), 30.0)
    probes = t.setting["rift_relay_probes"]
    assert probes
    frac = ledger.get("terrain.relay_max_dip_frac")
    for p in probes:
        assert np.all(_relay_dips(p) <= frac), float(_relay_dips(p).max())
