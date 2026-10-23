"""Synthetic conditional motor profiles; these do not validate human gait."""
import math
import pickle
from fractions import Fraction
from types import SimpleNamespace

import numpy as np
import pytest

from embodied_actions import CollectionRate, EmbodiedSession, Material
from ground_motion import MotorProfile, MotionModelUnavailable
from individual_control import (CollectHere, CollectionBinding, IndividualControl,
                                Turn, Wait, WalkForward)
from simulation_mode import NATURE
from sleep_physiology import SleepHomeostat, adult_laboratory_reference
from terrain_sight import EyeGeometry, OutsideTerrainModel, SightPoint


class Ground:
    N, CELL, HALF = 5, 10., 25.

    def __init__(self):
        self.forage = np.zeros((5, 5))
        self.forage[2, 3] = 100.
        self.land = SimpleNamespace(surface_height=np.zeros((5, 5)), ice_thickness=np.zeros((5, 5)),
                                    hydro=SimpleNamespace(water_frac=np.zeros((5, 5))))

    def pos_of(self, r, c):
        return (c+.5)*self.CELL-self.HALF, (r+.5)*self.CELL-self.HALF

    def cell_of(self, x, z):
        return int((z+self.HALF)//self.CELL), int((x+self.HALF)//self.CELL)


class Nature:
    mode = NATURE
    N = 5

    def __init__(self):
        self.world, self.day, self.people, self.bands, self.travellers = Ground(), 0, {}, [], []

    def step(self):
        self.day += 1


class Chooser:
    def __init__(self, intents):
        self.intents, self.views = list(intents), []

    def choose(self, view):
        self.views.append(view)
        return self.intents.pop(0) if self.intents else None


def profile():
    return MotorProfile(2., math.pi/2, 1., 10., "synthetic-motor-profile", "Software fixture, not human data")


def scene():
    session = EmbodiedSession(Nature())
    session.register(1, (2, 1), carrying_capacity_kg=10., body_source_ref="synthetic-body")
    session.bind_source("distant-patch", "forage", (2, 3), Material("test-material", "unit", 1., "synthetic-material"))
    session.attach_motor(1, profile=profile(), heading_radians=0.)
    return session


def test_travel_requires_performed_time_and_actual_arrival_before_collection():
    session = scene()
    with pytest.raises(ValueError, match="presence"):
        session.start_collection(1, "distant-patch", duration_seconds=1,
                                 rate=CollectionRate(1., "fixture"), choice_ref="not-there")
    session.start_motion(1, distance_m=20., choice_ref="walk")
    assert session.people[1].cell == (2, 1)
    assert session.advance_to(5.) == 5.
    assert session.motor_states[1].x_m == 0. and session.people[1].cell == (2, 2)
    assert session.advance_to(100.) == 10.
    assert session.people[1].cell == (2, 3) and session.motions == {}
    session.start_collection(1, "distant-patch", duration_seconds=2,
                             rate=CollectionRate(1., "fixture"), choice_ref="collect")
    assert session.advance_to(100.) == 12.
    assert session.people[1].inventory["test-material"] == 2.
    assert session.sources["distant-patch"].quantity == 98.


def test_interruption_abandon_and_new_walk_start_from_actual_partial_position():
    session = scene()
    session.start_motion(1, distance_m=20., choice_ref="walk")
    session.advance_to(3.)
    session.pause(1)
    session.advance_to(80.)
    assert session.motor_states[1].x_m == -4.
    session.resume(1)
    session.advance_to(82.)
    assert session.motor_states[1].x_m == 0.
    session.abandon(1)
    session.start_motion(1, distance_m=4., choice_ref="new-walk")
    assert session.advance_to(200.) == 84.
    assert session.motor_states[1].x_m == 4.


def test_turn_has_its_own_elapsed_time_and_does_not_teleport_or_assign_a_direction():
    session = scene()
    session.start_motion(1, angle_radians=-math.pi, choice_ref="turn-left")
    session.advance_to(1.)
    state = session.motor_states[1]
    assert state.heading_radians == 3*math.pi/2
    assert (state.x_m, state.z_m) == (-10., 0.)
    session.advance_to(20.)
    assert state.heading_radians == math.pi and session.now_seconds == 2.
    session.start_motion(1, distance_m=5., choice_ref="walk-back")
    session.advance_to(100.)
    assert state.x_m == -15. and state.z_m == pytest.approx(0., abs=1e-14)


def test_actual_sleep_interrupts_travel_and_waking_does_not_restart_it():
    session = scene()
    session.attach_sleep_process(1, SleepHomeostat(kinetics=adult_laboratory_reference(),
        initial_s=.2, sleeping=False, now_seconds=0.))
    session.start_motion(1, distance_m=20., choice_ref="walk")
    session.advance_to(2.)
    session.set_actual_sleep(1, True, source_ref="fixture-actual-onset")
    session.advance_to(100.)
    assert session.motor_states[1].x_m == -6.
    session.set_actual_sleep(1, False, source_ref="fixture-actual-wake")
    session.advance_to(102.)
    assert session.motor_states[1].x_m == -6.
    session.resume(1)
    assert session.advance_to(1000.) == 110.
    assert session.motor_states[1].x_m == 10.


@pytest.mark.parametrize("kind", ["water", "ice", "grade", "outside"])
def test_missing_crossing_models_stop_engine_without_teaching_a_remote_obstacle_or_replanning(kind):
    session = scene()
    if kind == "water":
        session.nature.world.land.hydro.water_frac[2, 2] = .01
    elif kind == "ice":
        session.nature.world.land.ice_thickness[2, 2] = .01
    elif kind == "grade":
        session.nature.world.land.surface_height[:, 2] = 11.
    distance = 50. if kind == "outside" else 20.
    with pytest.raises((MotionModelUnavailable, OutsideTerrainModel)):
        session.start_motion(1, distance_m=distance, choice_ref="attempt")
    assert session.now_seconds == 0. and session.people[1].actions.selections == ()
    assert session.people[1].actions.experiences.records == ()
    assert session.motions == {} and session.motor_states[1].x_m == -10.


def test_load_outside_profile_domain_is_a_missing_physical_model_not_a_new_work_allowance():
    session = scene()
    entry = session.people[1]
    # Explicit initial fixture stock: not granted by registration or movement.
    entry.materials["fixture"] = Material("fixture", "unit", 1., "synthetic")
    entry.inventory["fixture"] = 11.
    with pytest.raises(MotionModelUnavailable, match="load"):
        session.start_motion(1, distance_m=2., choice_ref="attempt")
    assert entry.inventory == {"fixture": 11.} and session.now_seconds == 0.


@pytest.mark.parametrize('phase', ['attach', 'walk', 'turn', 'advance'])
@pytest.mark.parametrize('cargo', ['rounded-product', 'tiny-exact-remainder'])
def test_motor_domain_uses_represented_cargo_before_any_physical_progress(phase, cargo):
    """Rounded display mass cannot validate an exceeded conditional model."""
    session = EmbodiedSession(Nature())
    session.register(1, (2, 1), carrying_capacity_kg=100., body_source_ref='synthetic-body')
    maximum = 1. if cargo == 'rounded-product' else 10.
    motor = MotorProfile(2., math.pi/2, 1., maximum, 'synthetic-motor',
                         'Numerical fixture, not measured human capability')
    if phase != 'attach':
        session.attach_motor(1, profile=motor, heading_radians=0.)
    if phase == 'advance':
        session.start_motion(1, distance_m=10., choice_ref='selected-before-load-change')
    entry = session.people[1]
    # Explicit faulty-domain fixture setup, not a resource-producing action.
    if cargo == 'rounded-product':
        entry.materials['fixture'] = Material('fixture', 'unit', .1, 'synthetic')
        entry.inventory['fixture'] = 10
    else:
        entry.materials['fixture'] = Material('fixture', 'kg', 1., 'synthetic')
        entry.inventory['fixture'] = Fraction(10)+Fraction(1, 10**400)
    assert entry.load_kg == maximum and entry.load_exact_kg > Fraction(maximum)
    before = pickle.dumps(session)
    with pytest.raises(MotionModelUnavailable, match='load'):
        if phase == 'attach':
            session.attach_motor(1, profile=motor, heading_radians=0.)
        elif phase == 'advance':
            session.advance_to(1.)
        elif phase == 'turn':
            session.start_motion(1, angle_radians=math.pi/2, choice_ref='turn')
        else:
            session.start_motion(1, distance_m=2., choice_ref='walk')
    assert pickle.dumps(session) == before
    assert session.now_seconds == 0. and session.nature.day == 0


def test_exact_motor_profile_boundary_remains_available_through_checkpoint_and_interruption():
    session = scene()
    entry = session.people[1]
    entry.materials['fixture'] = Material('fixture', 'kg', 1., 'synthetic')
    entry.inventory['fixture'] = Fraction(10)
    session.start_motion(1, distance_m=20., choice_ref='walk-at-exact-boundary')
    session.advance_to(2.)
    session.pause(1)
    restored = pickle.loads(pickle.dumps(session))
    for branch in (session, restored):
        branch.advance_to(20.)
        branch.resume(1)
        branch.advance_to(22.)
        branch.advance_to(26.)
    assert session.people[1].inventory == restored.people[1].inventory == {'fixture': Fraction(10)}
    assert vars(session.motor_states[1]) == vars(restored.motor_states[1])
    assert session.people[1].cell == restored.people[1].cell == (2, 3)
    assert session.outcomes == restored.outcomes
    assert session.now_seconds == restored.now_seconds == 26.


def test_checkpoint_partition_and_repeated_sight_queries_preserve_travel_history_and_carrying():
    original = scene()
    original.start_motion(1, distance_m=20., choice_ref="walk")
    original.advance_to(3.)
    restored = pickle.loads(pickle.dumps(original))
    for end in (4., 5., 8., 10.):
        state = restored.motor_states[1]
        target = SightPoint(10., 0., 2.)
        restored.terrain_sight_line(1, target, eye_profile=EyeGeometry(2., "fixture"), earth_radius_m=None)
        restored.advance_to(end)
    original.advance_to(10.)
    assert vars(restored.motor_states[1]) == vars(original.motor_states[1])
    assert restored.people[1].inventory == original.people[1].inventory == {}
    assert restored.people[1].cell == original.people[1].cell == (2, 3)
    assert not any(e.kind == "observation" for e in restored.people[1].actions.experiences.records)


def test_controller_chooses_local_walk_and_turn_without_hidden_map_coordinates_or_replanning():
    session = scene()
    chooser = Chooser([WalkForward(20., "walk"), CollectHere(2., "collect"), Turn(math.pi, "turn")])
    control = IndividualControl(session)
    control.connect(1, chooser, collection_binding=CollectionBinding("distant-patch", CollectionRate(1., "fixture")))
    control.choose_all()
    assert control.advance_to(100.) == 10.
    control.choose_all()
    assert control.advance_to(100.) == 12.
    control.choose_all()
    assert control.advance_to(100.) == 14.
    assert session.people[1].inventory == {"test-material": 2.}
    for view in chooser.views:
        assert not hasattr(view, "position") and not hasattr(view, "heading") and not hasattr(view, "world")
        assert all(message.kind == "own-action-finished" for message in view.messages)
        # mind-loop v1 (Claude, Oct 20): a finished walk or turn may also carry the body's own sense of
        # how far its legs went ('distance_m') or how long it turned ('turned_seconds'); still no
        # coordinates, heading or world in the feedback.
        assert all(set(message.content) <= {"action", "choice_ref", "distance_m", "turned_seconds"}
                   and {"action", "choice_ref"} <= set(message.content) for message in view.messages)


def test_profile_failure_does_not_start_any_other_persons_intent():
    session = scene()
    session.register(2, (2, 2), carrying_capacity_kg=10., body_source_ref="fixture")
    session.nature.world.land.hydro.water_frac[2, 2] = .1
    control = IndividualControl(session)
    control.connect(1, Chooser([WalkForward(20., "walk")]))
    control.connect(2, Chooser([Wait(10., "wait")]))
    with pytest.raises(MotionModelUnavailable):
        control.choose_all()
    assert all(p.actions.clock.action is None for p in session.people.values())
    assert control.decisions == [] and control.delivered == {1: set(), 2: set()}


def test_generated_land_travel_changes_actual_position_without_scanning_food_or_giving_knowledge():
    from sim import Sim
    from test_sim import _quiet_map
    session = EmbodiedSession(Sim(seed=9, world=_quiet_map(9), mode=NATURE))
    world = session.nature.world
    dry = (world.land.hydro.water_frac == 0) & (world.land.ice_thickness == 0)
    choices = np.argwhere(dry[1:-1, 1:-2] & dry[1:-1, 2:-1])
    r, c = (int(v) for v in choices[len(choices)//2] + 1)
    session.register(1, (r, c), carrying_capacity_kg=10., body_source_ref="synthetic-body")
    session.attach_motor(1, profile=MotorProfile(1., 1., 1000., 10., "synthetic", "Diagnostic only"), heading_radians=0.)
    source = world.forage.copy()
    session.start_motion(1, distance_m=world.CELL, choice_ref="walk")
    session.advance_to(session.now_seconds + 1000.)
    assert session.people[1].cell == (r, c+1)
    np.testing.assert_array_equal(source, world.forage)
    assert not any(e.kind == "observation" for e in session.people[1].actions.experiences.records)


def test_external_teleport_or_pose_edit_is_rejected_before_more_physical_work():
    session = scene()
    session.start_motion(1, distance_m=20., choice_ref="walk")
    session.advance_to(2.)
    session.motor_states[1].x_m += 1.
    with pytest.raises(RuntimeError, match="pose"):
        session.advance_to(3.)
    assert session.now_seconds == 2.


def test_separate_people_move_independently_and_their_carried_load_moves_without_duplication():
    session = scene()
    session.register(2, (2, 1), carrying_capacity_kg=10., body_source_ref="fixture")
    session.attach_motor(2, profile=profile(), heading_radians=math.pi/2)
    first = session.people[1]
    first.materials["parcel"] = Material("parcel", "unit", 1., "synthetic")
    first.inventory["parcel"] = 3.
    session.start_motion(1, distance_m=10., choice_ref="east")
    session.start_motion(2, distance_m=10., choice_ref="south")
    assert session.advance_to(100.) == 5.
    assert session.motor_states[1].x_m == 0. and session.motor_states[1].z_m == 0.
    assert session.motor_states[2].x_m == pytest.approx(-10.) and session.motor_states[2].z_m == 10.
    assert first.inventory == {"parcel": 3.} and session.people[2].inventory == {}


def test_sight_origin_tracks_partial_position_even_before_crossing_a_source_cell(monkeypatch):
    from terrain_sight import TerrainSight
    session = scene()
    session.start_motion(1, distance_m=20., choice_ref="walk")
    session.advance_to(1.)
    received = []
    trace = TerrainSight.trace
    def capture(self, observer, target):
        received.append(observer)
        return trace(self, observer, target)
    monkeypatch.setattr(TerrainSight, "trace", capture)
    session.terrain_sight_line(1, SightPoint(10., 0., 2.),
                             eye_profile=EyeGeometry(2., "fixture"), earth_radius_m=None)
    assert session.people[1].cell == (2, 1)
    assert received[0].x_m == -8.  # not the unchanged cell centre at -10
    assert not any(e.kind == "observation" for e in session.people[1].actions.experiences.records)
