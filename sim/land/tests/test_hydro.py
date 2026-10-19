"""Tests for land/hydro.py on synthetic input (fbm height, uniform climate), so they run without other modules.

Run: python3 -m pytest land/tests/test_hydro.py -q
Full-size timing: python3 -m land.tests.test_hydro
"""
import time

import numpy as np
import pytest
from scipy import ndimage

from land import ledger
from land.config import WorldSpec, rng
from land import hydro as H


def synthetic_height(spec, relief_m=600.0, sea=False):
    """Fractal (fbm) test terrain: sum of smoothed noise octaves plus a gentle tilt so water has somewhere to
    go. Test fixture only; not part of the world generator (numbers here are test inputs, not world rules)."""
    n = spec.N
    g = rng(spec, "test_hydro_height")
    out = np.zeros((n, n), np.float64)
    amp, sigma, tot = 1.0, n / 6.0, 0.0
    for _ in range(7):
        a = ndimage.gaussian_filter(g.standard_normal((n, n)), sigma, mode="reflect")
        out += amp * a / (a.std() + 1e-12)
        tot += amp
        amp *= 0.55
        sigma = max(1.0, sigma / 2.0)
    out /= tot
    y = np.linspace(-1, 1, n)[:, None]
    out = (out - out.min()) / (np.ptp(out) + 1e-12)
    h = relief_m * out + 0.25 * relief_m * (1 - y) / 2
    if sea:
        h -= np.percentile(h, 12)
    else:
        h += 50.0
    return h.astype(np.float32)


def run(spec, P=450.0, T=3.0, sea=False, **kw):
    h = synthetic_height(spec, sea=sea)
    n = spec.N
    return h, H.make_hydro(spec, h, np.full((n, n), P, np.float32), np.full((n, n), T, np.float32), **kw)


SMALL = WorldSpec(seed=7, size_m=32768, cell_m=128)


@pytest.fixture(scope="module")
def small():
    return run(SMALL)


def test_shapes_finite_and_ranges(small):
    h, w = small
    n = SMALL.N
    for name in ("filled", "water_level", "lake_depth", "discharge_m3s", "drainage_area_km2", "water_frac",
                 "dist_water_m", "dist_fresh_m", "runoff_mm", "pet_mm", "aet_mm"):
        a = getattr(w, name)
        assert a.shape == (n, n), name
        assert np.isfinite(a).all(), name
    assert (w.filled >= h - 1e-3).all()
    assert (w.lake_depth >= 0).all()
    assert (w.discharge_m3s >= 0).all()
    assert (w.water_frac >= 0).all() and (w.water_frac <= 1).all()
    assert (w.dist_fresh_m >= w.dist_water_m - 1e-3).all()
    assert (w.aet_mm <= 450.0 + 1e-3).all()


def test_flow_network_is_a_tree(small):
    """Every cell drains (no loops) and total area adds up."""
    _, w = small
    n = SMALL.N
    rec = w.flow_dir.ravel().astype(np.int64)
    acc, area, order = H._topo_accumulate(rec, np.zeros(n * n), np.ones(n * n), np.zeros(n * n, bool))
    assert order.shape[0] == n * n                       # Kahn reached every cell: no cycles
    outlets = rec < 0
    assert np.isclose(area[outlets].sum(), n * n)
    assert (w.sink_kind.ravel()[outlets] > 0).all()


def test_mass_balance(small):
    """Water leaving the map + sea = land runoff + net lake balance, i.e. closed lakes really balance."""
    _, w = small
    cell_area = SMALL.cell_m ** 2
    to_flow = cell_area / 1000.0 / H.SECONDS_PER_YEAR
    produced = (w.runoff_mm.astype(np.float64) * to_flow).sum()
    out = 0.0
    rec = w.flow_dir.ravel()
    q = w.discharge_m3s.ravel()
    for i in np.nonzero((rec < 0) & (w.sink_kind.ravel() == H.SINK_EDGE))[0]:
        out += q[i]
    # closed lakes hold (approximately) zero net; discretisation leaves less than one cell's loss each
    resid = produced - out
    per_cell_loss = (w.pet_mm.max()) * to_flow
    n_closed = sum(lk.terminal for lk in w.lakes)
    assert abs(resid) <= per_cell_loss * max(n_closed, 1) + 1e-6 * max(produced, 1)


def test_lakes_consistent(small):
    _, w = small
    for lk in w.lakes:
        assert lk.area_m2 >= 0 and lk.volume_m3 >= 0
        if lk.terminal:
            assert lk.outlet_xz is None and lk.outflow_m3s == 0.0 and lk.salty
        else:
            assert lk.outlet_xz is not None and lk.outflow_m3s >= 0 and not lk.salty
        if lk.n_cells:
            cells = w.lake_id == lk.id
            assert np.allclose(w.water_level[cells], lk.level_m)
            assert lk.level_m <= w.filled[w.basin_id == lk.id].max() + 1e-3     # no lake above its rim


def test_rivers(small):
    _, w = small
    assert len(w.river_lines) > 0
    half = SMALL.half_m
    for rl in w.river_lines:
        assert rl.xz.shape[0] >= 2 and rl.xz.shape[1] == 2
        assert np.isfinite(rl.xz).all()
        assert (np.abs(rl.xz) <= half + 1e-3).all()
        assert (rl.width_m >= 0).all() and (rl.depth_m >= 0).all()
        assert rl.ends_in in ("river", "lake", "sea", "edge", "closed_lake")
    # hydraulic geometry follows the ledger exactly
    w_, d_, v_ = H.hydraulic_geometry(np.array([1.0, 100.0]))
    assert np.allclose(w_, [7.2, 72.0]) and np.allclose(d_, [0.27, 0.27 * 100 ** 0.3])
    assert np.allclose(w_ * d_ * v_, [1.0, 100.0])
    # rivers only where the HydroRIVERS rule holds
    rc = w.river_cell
    ok = (w.drainage_area_km2[rc] >= ledger.get("hydro_river_min_area_km2")) | \
         (w.discharge_m3s[rc] >= ledger.get("hydro_river_min_q_m3s"))
    assert ok.all()


def test_confluences_join(small):
    """A reach ending in a river ends exactly on a vertex of the reach it joins."""
    _, w = small
    starts = {tuple(np.round(rl.xz[0], 3)) for rl in w.river_lines}
    for rl in w.river_lines:
        if rl.ends_in == "river":
            assert tuple(np.round(rl.xz[-1], 3)) in starts


def _max_gap(xz):
    return float(np.sqrt((np.diff(xz.astype(np.float64), axis=0) ** 2).sum(axis=1)).max()) if len(xz) > 1 else 0.0


def test_river_runs_through_small_lake():
    """A tilted plane with a hollow in the river's path: the river line must cross the lake as one unbroken
    line (consecutive vertices never more than a cell diagonal apart on the crossing) and end on the reach that
    leaves the lake, and the hollow must be recorded as a lake with one crossing."""
    spec = WorldSpec(seed=11, size_m=16384, cell_m=128)
    n, cell = spec.N, spec.cell_m
    rows = np.arange(n)[:, None].astype(np.float32)
    cols = np.arange(n)[None, :].astype(np.float32)
    # a valley running south (row 0 is north): ground falls southward and rises away from the centre column
    h = 400.0 - 2.0 * rows + 3.0 * np.abs(cols - n / 2) + 50.0
    # a 5 x 5 cell hollow, 20 m deep, in the valley bottom
    r0, c0 = n // 2, n // 2
    hollow = np.zeros((n, n), np.float32)
    hollow[r0 - 2:r0 + 3, c0 - 2:c0 + 3] = 20.0
    h = (h - hollow).astype(np.float32)
    w = H.make_hydro(spec, h, np.full((n, n), 1500.0, np.float32), np.full((n, n), 10.0, np.float32))
    lakes = [lk for lk in w.lakes if lk.n_cells > 0]
    assert len(lakes) == 1 and not lakes[0].terminal
    assert lakes[0].n_crossings == 1
    crossing = [rl for rl in w.river_lines if rl.n_lakes_crossed > 0]
    assert len(crossing) == 1
    rl = crossing[0]
    assert rl.ends_in == "river" and rl.in_lake.any() and not rl.in_lake[-1]
    gaps = np.sqrt((np.diff(rl.xz.astype(np.float64), axis=0) ** 2).sum(axis=1))
    diag = cell * np.sqrt(2.0)
    on_lake = rl.in_lake[:-1] | rl.in_lake[1:]
    assert (gaps[on_lake] <= diag + 1e-3).all()
    # the crossing ends exactly where the leaving reach starts, so the drawn line is continuous
    starts = {tuple(np.round(r.xz[0], 3)) for r in w.river_lines}
    assert tuple(np.round(rl.xz[-1], 3)) in starts
    # the crossing vertices lie on lake cells and carry the lake's outflow
    half = spec.half_m
    for (x, z), q in zip(rl.xz[rl.in_lake], rl.discharge_m3s[rl.in_lake]):
        ci, ri = int((x + half) // cell), int((z + half) // cell)
        assert w.lake_depth[ri, ci] > 0
    assert np.allclose(rl.discharge_m3s[rl.in_lake], lakes[0].outflow_m3s, rtol=0.3)
    # no mapped river ends on the shore of a lake that has an outlet
    assert not any(r.ends_in == "lake" for r in w.river_lines)


def test_vertex_gaps_bounded(small):
    """Every reach is drawable: no two consecutive vertices farther apart than a cell diagonal plus the
    largest thalweg shift (half a cell each side), and lake crossings never more than a diagonal."""
    _, w = small
    cell = SMALL.cell_m
    for rl in w.river_lines:
        assert _max_gap(rl.xz) <= cell * np.sqrt(2.0) + cell + 1e-3
        assert rl.in_lake.shape == (rl.xz.shape[0],)


def test_sea_is_not_a_lake():
    spec = WorldSpec(seed=3, size_m=32768, cell_m=128)
    _, w = run(spec, sea=True)
    assert w.ocean.any()
    assert (w.lake_depth[w.ocean] == 0).all() and (w.lake_id[w.ocean] < 0).all()


def test_determinism():
    _, a = run(SMALL)
    _, b = run(SMALL)
    for name in ("filled", "discharge_m3s", "water_frac", "dist_fresh_m", "flow_dir"):
        assert np.array_equal(getattr(a, name), getattr(b, name)), name
    assert len(a.river_lines) == len(b.river_lines)
    assert all(np.array_equal(x.xz, y.xz) for x, y in zip(a.river_lines, b.river_lines))
    assert all(np.array_equal(x.in_lake, y.in_lake) for x, y in zip(a.river_lines, b.river_lines))
    assert [lk.n_crossings for lk in a.lakes] == [lk.n_crossings for lk in b.lakes]


def test_dry_climate_makes_closed_salty_lakes():
    """Hot and dry: evaporation beats inflow, so basins close, shrink and turn salty (no forcing; just physics)."""
    _, w = run(SMALL, P=250.0, T=22.0)
    closed = [lk for lk in w.lakes if lk.terminal]
    assert closed, "expected closed basins in a hot dry climate"
    full_area = {lk.id: (w.basin_id == lk.id).sum() for lk in closed}
    assert any(lk.n_cells < full_area[lk.id] for lk in closed)
    # salty lakes are not fresh water
    salty = np.isin(w.lake_id, [lk.id for lk in closed if lk.n_cells])
    if salty.any():
        assert (w.dist_fresh_m[salty] > 0).all()


def test_sea_and_monthly_path():
    spec = WorldSpec(seed=3, size_m=32768, cell_m=128)
    months = np.stack([np.full((spec.N, spec.N), t, np.float32)
                       for t in (-15, -12, -5, 3, 10, 15, 18, 17, 11, 4, -5, -12)])
    h, w = run(spec, sea=True, temp_month_c=months, lat_deg=55.0)
    assert w.ocean.any()
    assert w.et_method.startswith("Thornthwaite")
    assert (w.water_frac[w.ocean] == 1).all()
    assert any(rl.ends_in == "sea" for rl in w.river_lines)
    assert 300 < float(w.pet_mm.mean()) < 650           # cold-temperate Thornthwaite range


def test_turc_and_budyko_known_values():
    E, L = H.turc_annual(np.array([400.0]), np.array([2.0]))
    assert np.isclose(L[0], 300 + 50 + 0.4)
    assert np.isclose(E[0], 400 / np.sqrt(0.9 + (400 / 350.4) ** 2))
    E, _ = H.turc_annual(np.array([50.0]), np.array([20.0]))
    assert E[0] == 50.0                                  # capped at P
    E = H.budyko_aet(np.array([500.0]), np.array([500.0]))
    phi = 1.0
    assert np.isclose(E[0], 500 * np.sqrt(phi * np.tanh(1 / phi) * (1 - np.exp(-phi))))
    dl = H.daylength_month_h(0.0)
    assert np.allclose(dl, 12.0, atol=0.01)


def test_small_runs_fast(small):
    t = time.perf_counter()
    run(SMALL)
    assert time.perf_counter() - t < 5.0


if __name__ == "__main__":
    for spec in (SMALL, WorldSpec(seed=7)):
        h = synthetic_height(spec)
        n = spec.N
        P = np.full((n, n), 450.0, np.float32)
        T = np.full((n, n), 3.0, np.float32)
        H.make_hydro(SMALL, synthetic_height(SMALL), np.full((256, 256), 450.0, np.float32),
                     np.full((256, 256), 3.0, np.float32))            # warm the numba cache
        t = time.perf_counter()
        w = H.make_hydro(spec, h, P, T)
        dt = time.perf_counter() - t
        qmax = float(w.discharge_m3s.max())
        print(f"N={n}: {dt:.2f} s  steps={ {k: round(v, 2) for k, v in w.timings_s.items()} }")
        print(f"  lakes={len(w.lakes)} closed={sum(l.terminal for l in w.lakes)} reaches={len(w.river_lines)} "
              f"river cells={int(w.river_cell.sum())} max Q={qmax:.1f} m3/s "
              f"max width={max(float(r.width_m.max()) for r in w.river_lines):.0f} m "
              f"water share={float(w.water_frac.mean()):.4f} mean dist fresh={float(w.dist_fresh_m.mean()):.0f} m")
