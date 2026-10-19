"""Annual environment history must not depend on requested duration or cache size."""
import pickle
from types import SimpleNamespace

import numpy as np
import pytest

from land.climate import YearNoise
from land.config import ANNUAL_DRAW_BLOCK_YEARS, WorldSpec, annual_draw_blocks, rng
from land.ecology import BIOMES, Ecology
from land_adapter import AnnualEnvironmentUnavailable, LandMap


SPEC = WorldSpec(seed=19, size_m=4096.)


def noise(mode="monthly"):
    return YearNoise(SPEC, np.arange(1., 13.), 1., .4, 0., np.ones(12), np.zeros(12), mode=mode)


class CropFixture(SimpleNamespace):
    forage_year_multiplier = Ecology.forage_year_multiplier


def ecology():
    # Only the fields the existing crop generator needs; explicit synthetic CVs.
    return CropFixture(forage_variability={name: {"cv_local": .2} for name in BIOMES}, biome_names=BIOMES)


def crop(n, start=0):
    return Ecology.forage_year_multiplier(ecology(), SPEC, n, start_year=start)


def adapter():
    # Isolate the annual adapter from expensive terrain construction.
    e = ecology()
    m = LandMap.__new__(LandMap)
    m.spec, m.biome = SPEC, np.array([[0, 1]], np.int32)
    m.land = SimpleNamespace(climate=SimpleNamespace(year_noise=noise()), ecology=e)
    m._years = 2000
    m._year_tables()
    m.new_year(0)
    return m


def test_weather_prefix_does_not_depend_on_how_many_future_years_are_requested():
    short, long = noise().draw_years(2), noise().draw_years(5)
    for field in short:
        assert np.array_equal(short[field], long[field][:2]), field


def test_crop_prefix_does_not_depend_on_requested_future_duration():
    e = ecology()
    short = Ecology.forage_year_multiplier(e, SPEC, 2)
    long = Ecology.forage_year_multiplier(e, SPEC, 5)
    for biome in BIOMES:
        assert np.array_equal(short[biome], long[biome][:2]), biome


def test_adapter_does_not_loop_year_zero_after_annual_table_end():
    m = adapter()
    early = m.temp_anom.copy(), m.precip_mult.copy(), m.forage_mult.copy()
    m.new_year(2000)
    assert m.year == 2000
    assert not np.array_equal(m.temp_anom, early[0])
    assert not np.array_equal(m.precip_mult, early[1])
    assert not np.array_equal(m.forage_mult, early[2])


def test_former_canonical_2000_year_prefix_is_preserved_exactly():
    n = ANNUAL_DRAW_BLOCK_YEARS
    g = rng(SPEC, "climate")
    old_t = (g.normal(0., 1., (n, 12))*noise().month_sd_c[None, :]).astype(np.float32)
    old_p = np.maximum(g.normal(1., noise().precip_cv, n), 0.).astype(np.float32)
    actual = noise().draw_years(n)
    assert np.array_equal(actual["temp_anom_c"], old_t)
    assert np.array_equal(actual["precip_mult"], old_p)
    g, actual = rng(SPEC, "ecology_years"), crop(n)
    s2 = np.log1p(.2**2)
    for name in BIOMES:
        old = np.exp(g.normal(-.5*s2, np.sqrt(s2), n)).astype(np.float32)
        assert np.array_equal(actual[name], old)


def test_cross_block_queries_and_query_order_do_not_change_annual_history():
    full = noise().draw_years(2006)
    part = noise().draw_years(11, start_year=1995)
    far = noise().draw_years(1, start_year=15000)
    for key in full:
        assert np.array_equal(full[key][1995:], part[key])
        assert np.array_equal(far[key], noise().draw_years(3, start_year=14999)[key][1:2])
    full, part = crop(2006), crop(11, 1995)
    for key in full:
        assert np.array_equal(full[key][1995:], part[key])
        assert np.array_equal(crop(1, 15000)[key], crop(3, 14999)[key][1:2])


def test_adapter_revisiting_years_and_checkpoint_preserves_conditions_with_bounded_storage():
    m = adapter()
    expected = {}
    for year in (1999, 2000, 2001, 15000):
        m.new_year(year)
        expected[year] = ([m.year_temp_anom(month) for month in range(12)], m.rain(), m._fyear.copy())
        assert m.temp_anom.shape == (2000, 12) and m.forage_mult.shape[0] == 2000
    restored = pickle.loads(pickle.dumps(m))
    for branch in (m, restored):
        for year in (2000, 15000, 1999, 2001):
            branch.new_year(year)
            t, p, f = expected[year]
            assert [branch.year_temp_anom(month) for month in range(12)] == t
            assert branch.rain() == p and np.array_equal(branch._fyear, f)
            assert branch.year == year


@pytest.mark.parametrize("bad", [-1, 1.5, float('nan'), True])
def test_invalid_annual_ranges_and_years_do_not_mutate_current_conditions(bad):
    m = adapter()
    before = pickle.dumps(m)
    with pytest.raises(ValueError):
        m.new_year(bad)
    assert pickle.dumps(m) == before
    with pytest.raises(ValueError):
        noise().draw_years(bad)
    with pytest.raises(ValueError):
        crop(1, bad)


def test_empty_queries_and_numpy_integer_years():
    assert noise().draw_years(0)["temp_anom_c"].shape == (0, 12)
    assert all(values.shape == (0,) for values in crop(0).values())
    assert annual_draw_blocks(4, 1998) == (4, ((0, 1998, 2), (1, 0, 2)))
    m = adapter()
    m.new_year(np.int64(2000))
    assert m.year == 2000


def test_unconnected_daily_weather_is_not_silently_substituted_by_calm_years():
    m = adapter()
    m.land.climate.year_noise.mode = "daily"
    before = pickle.dumps(m)
    with pytest.raises(AnnualEnvironmentUnavailable, match="daily-weather"):
        m.new_year(2000)
    assert pickle.dumps(m) == before


def test_invalid_environment_arrays_do_not_replace_the_installed_year(monkeypatch):
    m = adapter()
    before = m.year, m._year_block_start, m.temp_anom.copy(), m.forage_mult.copy(), m._fyear.copy()
    def bad_draws(*args, **kwargs):
        return {"temp_anom_c": np.full((2000, 12), np.nan), "precip_mult": np.ones(2000)}
    monkeypatch.setattr(m.land.climate.year_noise, "draw_years", bad_draws)
    with pytest.raises(AnnualEnvironmentUnavailable, match="invalid"):
        m.new_year(2000)
    assert (m.year, m._year_block_start) == before[:2]
    for actual, previous in zip((m.temp_anom, m.forage_mult, m._fyear), before[2:]):
        assert np.array_equal(actual, previous)


def test_provider_failure_is_not_hidden_by_zero_anomalies(monkeypatch):
    m = adapter()
    def failed(*args, **kwargs):
        raise RuntimeError("fixture-source-failure")
    monkeypatch.setattr(m.land.climate.year_noise, "draw_years", failed)
    with pytest.raises(RuntimeError, match="fixture-source-failure"):
        m.new_year(2000)
    assert m.year == m._year_block_start == 0


@pytest.mark.parametrize("operation", [lambda m: m.new_year(0), lambda m: m.year_temp_anom(0),
                                      lambda m: m.rain(), lambda m: m.regrow(1)])
def test_old_saved_environments_refuse_silent_history_migration(operation):
    m = adapter()
    del m.annual_environment_scheme
    with pytest.raises(AnnualEnvironmentUnavailable, match="saved"):
        operation(m)


def test_planned_duration_does_not_change_generated_land_start_or_future():
    from test_sim import _quiet_map
    a = _quiet_map(9)
    b = LandMap(world=a.land, years=15000, log=lambda message: None)
    assert np.array_equal(a.forage, b.forage)
    for year in (0, 1999, 2000, 15000):
        a.new_year(year)
        b.new_year(year)
        assert a.year == b.year == year
        assert np.array_equal(a._fyear, b._fyear)
        assert np.array_equal(a.temp_anom, b.temp_anom)
        assert np.array_equal(a.precip_mult, b.precip_mult)


def test_changed_to_unconnected_daily_mode_cannot_keep_using_cached_monthly_draws():
    m = adapter()
    m.land.climate.year_noise.mode = "daily"
    for operation in (lambda: m.new_year(1), lambda: m.rain(), lambda: m.year_temp_anom(0), lambda: m.regrow(1)):
        with pytest.raises(AnnualEnvironmentUnavailable, match="daily-weather"):
            operation()
    assert m.year == 0


def test_actual_generated_land_regrowth_crosses_cache_boundary_and_resumes_consistently():
    from test_sim import _quiet_map
    # A software boundary fixture, not an actual two-thousand-year spin-up.
    m = _quiet_map(9)
    last_day = 2000*365-1
    m.new_year(1999)
    m.regrow(last_day)
    restored = pickle.loads(pickle.dumps(m))
    for branch in (m, restored):
        branch.regrow(last_day+1)
        branch.regrow(last_day+2)
        assert branch.year == 2000
        assert branch._year_block_start == 2000
    for field in ("forage", "game", "fish", "wood", "temp_anom", "precip_mult", "forage_mult"):
        assert np.array_equal(getattr(m, field), getattr(restored, field))
        assert np.isfinite(getattr(m, field)).all()
