"""Geometry checks: curved, spaced, ordered, bounded, reproducible fault traces."""
import numpy as np

from land.config import WorldSpec, coords
from land.terrain import _curved_fault_coordinates
from land import ledger


def geometry(seed):
    spec = WorldSpec(seed=seed, size_m=131072., cell_m=512.)
    x, z = coords(spec)
    info = {}
    field = _curved_fault_coordinates(spec, x, z, 30000., info)
    return field, info["fault_curves"]


def test_fault_coordinates_do_not_fold_or_leave_holes():
    field, curves = geometry(9)
    assert np.isfinite(field).all() and field.dtype == np.float32
    assert (np.diff(field, axis=1) > 0).all()
    assert (np.diff(curves["across_m"], axis=0) > 0).all()
    assert curves["max_bend_deg"] <= ledger.get("terrain.fault_trace_max_bend_deg") + 1e-6


def test_faults_curve_fan_and_have_variable_spacing():
    _, curves = geometry(9)
    x, s = curves["across_m"], curves["along_m"]
    slopes = np.diff(x, axis=1) / np.diff(s)
    assert np.std(slopes, axis=1).min() > 0
    gaps = np.diff(x, axis=0)
    assert np.std(gaps, axis=0).min() > 0
    assert np.std(gaps, axis=1).min() > 0
    assert min(curves["sinuosity"]) > 1


def test_curve_seed_is_reproducible():
    a, ac = geometry(9)
    b, bc = geometry(9)
    c, _ = geometry(5)
    assert np.array_equal(a, b) and np.array_equal(ac["across_m"], bc["across_m"])
    assert not np.array_equal(a, c)
