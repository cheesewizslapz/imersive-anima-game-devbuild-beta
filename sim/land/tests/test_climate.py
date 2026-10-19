"""Tests for land/climate.py: determinism, valid ranges, physics direction checks, speed at N=256."""
import time

import numpy as np
import pytest

from land.config import WorldSpec, coords
from land.climate import (KOPPEN_CODES, daylength_hours, koppen, make_climate, pick_latitude)
from land.ledger import L

SMALL = dict(size_m=32768, cell_m=128)


def _hill(spec, peak=1500.0, base=300.0, x0=0.0, sigma=6000.0):
    X, Z = coords(spec)
    return (base + peak * np.exp(-((X - x0) ** 2 + Z ** 2) / (2 * sigma ** 2))).astype(np.float32)


@pytest.fixture(scope="module")
def clim():
    s = WorldSpec(seed=11, **SMALL)
    return s, make_climate(s, _hill(s), 48.0, {})


def test_latitude_deterministic_and_valid():
    lats = [pick_latitude(WorldSpec(seed=i)) for i in range(300)]
    assert lats == [pick_latitude(WorldSpec(seed=i)) for i in range(300)]
    lats = np.array(lats)
    assert lats.min() >= -60.0 and lats.max() < 90.0          # ice-cap clamp: nothing in Antarctica
    assert (lats < 0).any() and (lats > 0).any()               # both hemispheres possible


def test_same_seed_same_climate(clim):
    s, c = clim
    c2 = make_climate(s, _hill(s), 48.0, {})
    for f in ("temp_month_c", "precip_month_mm", "growing_degree_days", "snowpack_peak_mm", "koppen"):
        assert np.array_equal(getattr(c, f), getattr(c2, f)), f
    assert c.checks["interior_distance_km"] == c2.checks["interior_distance_km"]


def test_finite_and_physical_ranges(clim):
    _, c = clim
    for f in ("temp_mean_c", "temp_month_c", "precip_mm", "precip_month_mm", "growing_degree_days",
              "snowpack_peak_mm", "orographic_mult", "temp_amp_c"):
        a = getattr(c, f)
        assert np.isfinite(a).all(), f
        assert a.dtype == np.float32, f
    assert -70 < c.temp_month_c.min() and c.temp_month_c.max() < 45
    assert (c.precip_month_mm >= 0).all() and (c.growing_degree_days >= 0).all()
    assert np.allclose(c.precip_mm, c.precip_month_mm.sum(0), rtol=1e-4)
    assert c.snow_months.min() >= 0 and c.snow_months.max() <= 12
    assert set(np.unique(c.koppen)) <= set(range(-1, len(KOPPEN_CODES)))


def test_speed_small():
    s = WorldSpec(seed=5, **SMALL)
    t = time.time()
    make_climate(s, _hill(s), -35.0, {})
    assert time.time() - t < 10.0


def test_daylength():
    assert abs(daylength_hours(80, 0.0) - 12.1) < 0.15            # equator ~12 h (+ refraction)
    d = daylength_hours(np.array([172, 355]), 52.17)
    assert 16.5 < d[0] < 17.0 and 7.5 < d[1] < 8.0
    assert daylength_hours(172, 75.0) == pytest.approx(24.0)       # polar day
    assert daylength_hours(355, 75.0) == pytest.approx(0.0)        # polar night
    assert daylength_hours(172, -40.0) < daylength_hours(355, -40.0)


def test_lapse_rate_flat_maps():
    s = WorldSpec(seed=3, **SMALL)
    n = s.N
    lo = make_climate(s, np.full((n, n), 0.0, np.float32), 45.0, {})
    hi = make_climate(s, np.full((n, n), 1000.0, np.float32), 45.0, {})
    assert np.allclose(lo.temp_mean_c - hi.temp_mean_c, 6.5, atol=1e-3)


def test_era_offset_is_colder_at_midlatitude():
    n = WorldSpec(**SMALL).N
    h = np.full((n, n), 400.0, np.float32)
    now = make_climate(WorldSpec(seed=4, start_ka=0.0, **SMALL), h, 50.0, {})
    old = make_climate(WorldSpec(seed=4, start_ka=12.0, **SMALL), h, 50.0, {})
    assert (old.temp_mean_c < now.temp_mean_c - 2.0).all()
    assert (old.precip_mm < now.precip_mm).all()


def test_hemisphere_seasons():
    s = WorldSpec(seed=8, **SMALL)
    h = np.full((s.N, s.N), 200.0, np.float32)
    north = make_climate(s, h, 45.0, {})
    south = make_climate(s, h, -45.0, {})
    assert int(np.argmax(north.temp_month_c[:, 0, 0])) in (6, 7)   # Jul/Aug
    assert int(np.argmax(south.temp_month_c[:, 0, 0])) in (0, 1)   # Jan/Feb
    assert south.year_noise.month_sd_c[6] == pytest.approx(4.79)   # local winter spread in July


def test_orographic_windward_wetter_than_leeward():
    # westerlies at 48 N blow from WSW toward ENE: west side of the hill is windward
    s = WorldSpec(seed=2, **SMALL)
    c = make_climate(s, _hill(s, sigma=3000.0), 48.0, {})
    assert c.wind_prevailing["band"] == "westerlies"
    mid, off = s.N // 2, int(4000 / s.cell_m)
    west, east = c.orographic_mult[mid, mid - off], c.orographic_mult[mid, mid + off]
    assert west > 1.0 > east


def test_ice_sheet_cooling():
    s = WorldSpec(seed=9, **SMALL)
    n = s.N
    h = np.full((n, n), 300.0, np.float32)
    ice = np.zeros((n, n), np.float32)
    ice[: n // 8] = 400.0
    c = make_climate(s, h, 50.0, {}, ice_thickness=ice)
    jul = c.temp_month_c[6]
    assert (jul[: n // 8] <= 0.0 + 1e-6).all()                      # melting ice holds air near 0 C
    assert jul[n // 8 + 2].mean() < jul[-1].mean()                  # cooler beside the ice


def test_sea_sets_continentality():
    # coarser cells so the map spans more than the first 0-50 km distance bin
    s = WorldSpec(seed=6, size_m=131072, cell_m=512)
    n = s.N
    h = np.full((n, n), 100.0, np.float32)
    h[:, : n // 4] = -50.0                                          # sea on the west
    c = make_climate(s, h, 45.0, {})
    assert c.checks["interior_distance_km"] is None
    assert c.temp_amp_c[n // 2, n // 4 + 1] < c.temp_amp_c[n // 2, -1]   # coast milder than inland
    assert (c.koppen[:, : n // 4] == -1).all()


def test_year_noise_modes():
    s = WorldSpec(seed=1, **SMALL)
    h = np.full((s.N, s.N), 200.0, np.float32)
    c = make_climate(s, h, 52.0, {})
    d = c.year_noise.draw_years(200)
    assert d["temp_anom_c"].shape == (200, 12) and (d["precip_mult"] >= 0).all()
    assert np.array_equal(d["temp_anom_c"], c.year_noise.draw_years(200)["temp_anom_c"])
    daily = make_climate(s, h, 52.0, {}, noise_mode="daily")
    with pytest.raises(ValueError):
        daily.year_noise.draw_years(5)                              # never double-count noise


def test_koppen_known_cases():
    one = lambda v: np.full((12, 1, 1), v, np.float32)
    assert KOPPEN_CODES[koppen(one(27.0), one(200.0))[0, 0]] == "Af"
    assert KOPPEN_CODES[koppen(one(25.0), one(1.0))[0, 0]] == "BWh"
    assert KOPPEN_CODES[koppen(one(-20.0), one(10.0))[0, 0]] == "EF"
    t = np.array([-15, -12, -5, 5, 11, 16, 18.5, 17.5, 11, 4, -6, -13], np.float32)[:, None, None]
    p = np.array([25, 20, 25, 35, 50, 75, 70, 55, 45, 30, 25, 25], np.float32)[:, None, None]
    assert KOPPEN_CODES[koppen(t, p)[0, 0]] == "Dfb"


def test_ledger_entries_tagged():
    ks = [k for k in L if k.startswith("clim_")]
    assert len(ks) > 40
    for k in ks:
        assert L[k].tag in ("SOURCED", "ESTIMATE", "ASSUMPTION") and L[k].source


def test_small_ice_cap_cools_little():
    """A few-cell ice cap must not hold the whole map's summer near 0 C (cooling scales with ice share)."""
    s = WorldSpec(seed=1, size_m=32768, cell_m=128)
    n = s.N
    h = np.full((n, n), 100.0, np.float32)
    ice = np.zeros((n, n), np.float32)
    ice[n // 2 - 2: n // 2 + 2, n // 2 - 2: n // 2 + 2] = 200.0          # 0.5 km x 0.5 km cap
    warm = make_climate(s, h, 60.0, {}, ice_thickness=np.zeros_like(ice))
    cold = make_climate(s, h + ice, 60.0, {}, ice_thickness=ice)
    jw, jc = np.asarray(warm.temp_month_c).max(0), np.asarray(cold.temp_month_c).max(0)
    far = np.zeros((n, n), bool)
    far[: n // 4] = True
    assert (jw[far] - jc[far]).max() < 0.2
