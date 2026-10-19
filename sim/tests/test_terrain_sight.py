"""Necessary geometric occlusion; never equivalent to human detection/attention."""
from dataclasses import FrozenInstanceError

import numpy as np
import pytest

from terrain_sight import EyeGeometry, OutsideTerrainModel, SightPoint, TerrainSight


def geometry(heights, cell=1., radius=None):
    return TerrainSight(np.asarray(heights, dtype=float), cell_m=cell,
                        origin_x_m=0, origin_z_m=0, earth_radius_m=radius)


def test_open_level_ground_is_clear_but_a_ridge_blocks_the_same_ray():
    flat = geometry([[0, 0, 0], [0, 0, 0]])
    ridge = geometry([[0, 3, 0], [0, 3, 0]])
    start, stop = SightPoint(0, .5, 1), SightPoint(2, .5, 1)
    assert flat.trace(start, stop).geometrically_clear
    blocked = ridge.trace(start, stop)
    assert not blocked.geometrically_clear and blocked.obstruction_fraction == .5


def test_quadratic_peak_can_occlude_even_when_both_ends_and_the_midpoint_look_clear():
    surface = geometry([[0, .2], [.2, -.6]])
    assert surface.height_at(.5, .5) < .03
    result = surface.trace(SightPoint(0, 0, .03), SightPoint(1, 1, .03))
    assert not result.geometrically_clear
    assert result.obstruction_fraction == pytest.approx(.2)


def test_cell_boundary_crossings_cannot_jump_over_a_narrow_represented_ridge():
    heights = np.zeros((2, 101))
    heights[:, 37] = 2
    surface = geometry(heights)
    assert not surface.trace(SightPoint(0, .5, 1), SightPoint(100, .5, 1)).geometrically_clear


def test_curvature_is_an_explicit_profile_and_has_no_fixed_sight_distance():
    planar = geometry([[0, 0], [0, 0]], cell=20000)
    curved = geometry([[0, 0], [0, 0]], cell=20000, radius=6371000)
    low, far = SightPoint(0, 0, 2), SightPoint(20000, 0, 2)
    assert planar.trace(low, far).geometrically_clear
    assert not curved.trace(low, far).geometrically_clear
    assert curved.trace(SightPoint(0, 0, 2000), far).geometrically_clear
    assert "approximation" in curved.trace(low, far).model


def test_same_path_is_reciprocal_when_both_eyes_are_above_the_surface():
    surface = geometry([[0, 3, 0], [0, 3, 0]])
    first, second = SightPoint(0, .25, 2), SightPoint(2, .75, 4)
    assert surface.trace(first, second).geometrically_clear == surface.trace(second, first).geometrically_clear


def test_surface_endpoint_and_vertical_ray_are_not_mistaken_for_an_intervening_wall():
    surface = geometry([[0, 0], [0, 0]])
    assert surface.trace(SightPoint(0, 0, 1), SightPoint(1, 1, 0)).geometrically_clear
    assert surface.trace(SightPoint(0, 0, 1), SightPoint(0, 0, .2)).geometrically_clear
    assert not surface.trace(SightPoint(0, 0, 1), SightPoint(1, 1, -1)).geometrically_clear


def test_unrepresented_terrain_is_unknown_instead_of_a_free_view_or_a_physical_wall():
    surface = geometry([[0, 0], [0, 0]])
    with pytest.raises(OutsideTerrainModel):
        surface.trace(SightPoint(0, 0, 1), SightPoint(2, 0, 1))
    with pytest.raises(ValueError, match="eye"):
        surface.trace(SightPoint(0, 0, 0), SightPoint(1, 1, 1))


def test_geometry_queries_do_not_change_terrain_or_supply_mutable_results():
    heights = np.array([[0., 1.], [2., 3.]])
    surface = geometry(heights)
    before = heights.copy()
    first, second = SightPoint(0, 0, 2), SightPoint(1, 1, 5)
    result = surface.trace(first, second)
    assert result == surface.trace(first, second)
    np.testing.assert_array_equal(heights, before)
    with pytest.raises(FrozenInstanceError):
        result.geometrically_clear = False


def test_generated_land_and_body_position_are_used_without_delivering_an_observation():
    from embodied_actions import EmbodiedSession
    from sim import Sim
    from simulation_mode import NATURE
    from test_sim import _quiet_map
    nature = Sim(seed=9, world=_quiet_map(9), mode=NATURE)
    session = EmbodiedSession(nature)
    person = session.register(1, (128, 128), carrying_capacity_kg=10, body_source_ref="synthetic-fixture")
    x, z = nature.world.pos_of(128, 129)
    height = float(nature.world.land.surface_height[128, 129]) + 2
    profile = EyeGeometry(2., "synthetic-eye-height")
    target = SightPoint(x, z, height)
    before = session.terrain_sight_line(1, target, eye_profile=profile, earth_radius_m=None)
    nature.world.forage[128, 129] = 0
    after = session.terrain_sight_line(1, target, eye_profile=profile, earth_radius_m=None)
    assert before == after and before.geometrically_clear
    assert person.actions.experiences.records == ()
