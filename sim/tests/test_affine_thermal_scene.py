"""Staged analytic geometry checks, not human/environment calibration."""
from dataclasses import FrozenInstanceError, fields, replace
from fractions import Fraction
import math
import pickle
import sys

import pytest

from affine_thermal_scene import (AffineKelvinField, AffineThermalScene,
                                  ThermalBoundarySnapshot, ThermalSceneUnavailable)


def law(base="300", x="2", z="-3", source="synthetic-air"):
    return AffineKelvinField(base, x, z, source, "Synthetic explicit reservoir; not measured weather")


def scene(**overrides):
    values = dict(x_min_m="-2", x_max_m="3", z_min_m="-1", z_max_m="4",
                  origin_x_m="1", origin_z_m="2", air_field=law(),
                  radiant_field=law("280", "-1", "4", "synthetic-radiant"),
                  source_ref="synthetic-spatial-scene", applicability="Static external reservoir field only")
    values.update(overrides)
    return AffineThermalScene(**values)


def test_exact_affine_origin_and_separate_air_radiant_values():
    model = scene()
    center = model.boundary_at("1", "2")
    assert type(center) is ThermalBoundarySnapshot
    assert (center.air_kelvin_exact, center.radiant_kelvin_exact) == (300, 280)
    result = model.boundary_at("2.5", "-0.5")
    assert result.air_kelvin_exact == Fraction("310.5")
    assert result.radiant_kelvin_exact == Fraction("268.5")
    assert result.air_temperature_kelvin == 310.5 and result.radiant_temperature_kelvin == 268.5
    assert result.air_source_ref == "synthetic-air" and result.radiant_source_ref == "synthetic-radiant"
    assert result.air_applicability == model.air_field.applicability
    assert result.source_ref == model.source_ref and result.applicability == model.applicability


def test_corner_extrema_bound_all_affine_interior_values_analytically():
    model = scene()
    assert model.air_corner_extrema_kelvin == (288, 313)
    assert model.radiant_corner_extrema_kelvin == (266, 291)
    for x in (Fraction(-2), Fraction(-1, 3), Fraction(3)):
        for z in (Fraction(-1), Fraction(7, 9), Fraction(4)):
            sample = model.boundary_at(x, z)
            assert model.air_corner_extrema_kelvin[0] <= sample.air_kelvin_exact <= model.air_corner_extrema_kelvin[1]
            assert model.radiant_corner_extrema_kelvin[0] <= sample.radiant_kelvin_exact <= model.radiant_corner_extrema_kelvin[1]


@pytest.mark.parametrize("kind", ["air_field", "radiant_field"])
@pytest.mark.parametrize("bad", ["0", "-1", "1e-400"])
def test_reference_absolute_temperatures_are_positive_and_representable(kind, bad):
    with pytest.raises(ValueError):
        scene(**{kind: law(bad, "0", "0")})


@pytest.mark.parametrize("kind", ["air_field", "radiant_field"])
def test_positive_reference_is_insufficient_when_a_corner_is_zero_or_negative(kind):
    with pytest.raises(ValueError, match="positive"):
        scene(**{kind: law("1", "1", "0")})


@pytest.mark.parametrize("kind", ["air_field", "radiant_field"])
def test_corners_that_overflow_float_interface_are_rejected(kind):
    with pytest.raises(ValueError, match="finite float"):
        scene(x_min_m="1", **{kind: law(str(sys.float_info.max), str(sys.float_info.max), "0")})


@pytest.mark.parametrize("x,z", [("-2", "-1"), ("-2", "4"), ("3", "-1"), ("3", "4")])
def test_exact_rectangle_edges_are_included(x, z):
    result = scene().boundary_at(x, z)
    assert (result.x_m, result.z_m) == (Fraction(x), Fraction(z))


@pytest.mark.parametrize("x,z", [(Fraction(-2)-Fraction(1, 10**100), 0),
                                    (Fraction(3)+Fraction(1, 10**100), 0),
                                    (0, Fraction(-1)-Fraction(1, 10**100)),
                                    (0, Fraction(4)+Fraction(1, 10**100))])
def test_just_outside_exact_domain_is_not_rounded_or_clipped_inside(x, z):
    model = scene()
    before = pickle.dumps(model)
    with pytest.raises(ThermalSceneUnavailable, match="outside"):
        model.boundary_at(x, z)
    assert pickle.dumps(model) == before


@pytest.mark.parametrize("bad", [True, None, float("nan"), float("inf"), float("-inf"),
                                  "NaN", "Infinity", "1/0", object(), lambda: 300])
def test_nonfinite_nonscalar_or_callback_definitions_are_rejected(bad):
    with pytest.raises(ValueError):
        law("300", bad, "0")
    with pytest.raises(ValueError):
        scene(origin_x_m=bad)
    with pytest.raises(ValueError):
        scene().boundary_at(bad, 0)


@pytest.mark.parametrize("changes", [dict(x_min_m=3), dict(x_min_m=4), dict(z_max_m=-1), dict(z_max_m=-2)])
def test_degenerate_or_reversed_rectangles_are_rejected(changes):
    with pytest.raises(ValueError, match="rectangle"):
        scene(**changes)


@pytest.mark.parametrize("bad", ["", " ", None, 3])
def test_physical_source_and_applicability_are_explicit(bad):
    with pytest.raises(ValueError):
        AffineKelvinField("300", "0", "0", bad, "scope")
    with pytest.raises(ValueError):
        scene(source_ref=bad)
    with pytest.raises(ValueError):
        scene(applicability=bad)


def test_field_classes_and_scene_snapshot_are_frozen_and_contain_no_mutable_lists():
    model = scene()
    sample = model.boundary_at(0, 0)
    for value, attribute in ((model, "x_min_m"), (model.air_field, "at_origin_kelvin"),
                             (sample, "air_temperature_kelvin")):
        with pytest.raises(FrozenInstanceError):
            setattr(value, attribute, 0)
    assert all(type(getattr(model, f.name)) not in (dict, list, set) for f in fields(model))
    assert all(type(getattr(sample, f.name)) not in (dict, list, set) for f in fields(sample))


def test_constructed_snapshot_refuses_mutable_or_inconsistent_physical_fields():
    sample = scene().boundary_at(0, 0)
    with pytest.raises(ValueError):
        replace(sample, x_m=[])
    with pytest.raises(ValueError, match="match its exact"):
        replace(sample, air_temperature_kelvin=sample.air_temperature_kelvin+1.)
    with pytest.raises(ValueError):
        replace(sample, air_source_ref={"mutable": "not a reference"})


def test_observer_lookups_and_checkpoint_have_no_reception_or_history_side_effects():
    model = scene()
    before = pickle.dumps(model)
    expected = model.boundary_at(Fraction(5, 4), Fraction(11, 4))
    restored = pickle.loads(before)
    for _ in range(10):
        assert model.boundary_at(Fraction(5, 4), Fraction(11, 4)) == expected
        assert restored.boundary_at(Fraction(5, 4), Fraction(11, 4)) == expected
    assert pickle.dumps(model) == before
    assert pickle.dumps(restored) == before
    assert not any(hasattr(model, name) for name in ("history", "now_seconds", "person", "choose", "observe", "advance_to"))
    assert not any(hasattr(expected, name) for name in ("comfort", "reward", "feeling", "action", "mind_view"))


def test_float_and_decimal_inputs_keep_their_distinct_represented_geometry():
    model = scene(air_field=law("300", "1", "0"), origin_x_m="0", origin_z_m="0")
    decimal = model.boundary_at("0.1", 0)
    binary = model.boundary_at(.1, 0)
    assert decimal.x_m == Fraction(1, 10)
    assert binary.x_m == Fraction(.1) and binary.x_m != decimal.x_m
    assert decimal.air_kelvin_exact != binary.air_kelvin_exact


def test_exact_expression_avoids_intermediate_float_overflow_or_cancellation():
    model = scene(x_min_m="0", x_max_m="1e-309", z_min_m="0", z_max_m="1",
                  origin_x_m="0", origin_z_m="0", air_field=law("300", "1e309", "0"),
                  radiant_field=law("280", "0", "0"))
    assert model.boundary_at("1e-309", "1/2").air_kelvin_exact == 301
    assert model.boundary_at("1e-309", "1/2").air_temperature_kelvin == 301.


def test_tiny_positive_representable_kelvin_is_not_given_a_minimum_temperature():
    tiny = Fraction(float.fromhex("0x0.0000000000001p-1022"))
    model = scene(air_field=law(tiny, 0, 0), radiant_field=law(tiny, 0, 0))
    assert model.boundary_at(0, 0).air_temperature_kelvin == float(tiny) > 0


def test_origin_is_an_explicit_affine_reference_not_an_implicit_world_zero():
    shifted = scene(origin_x_m="101", origin_z_m="202", x_min_m="98", x_max_m="103",
                    z_min_m="199", z_max_m="204")
    original = scene().boundary_at("2.5", "-0.5")
    result = shifted.boundary_at("102.5", "199.5")
    assert result.air_kelvin_exact == original.air_kelvin_exact
    assert result.radiant_kelvin_exact == original.radiant_kelvin_exact


def test_complete_field_types_are_required_instead_of_arbitrary_callable_baths():
    with pytest.raises(ValueError, match="typed physical"):
        scene(air_field=lambda x, z: 300.)
    with pytest.raises(TypeError):
        AffineKelvinField()
    with pytest.raises(TypeError):
        AffineThermalScene()
