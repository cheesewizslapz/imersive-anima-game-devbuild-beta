"""Numerical limits must halt the engine, not change a person's action or yield."""
import pickle
import sys

import pytest

from action_execution import Action, ActionExecution, ElapsedClockUnavailable
from embodied_actions import CollectionRate, EmbodiedSession, Material
from individual_control import IndividualControl, Resume, Wait
from test_cued_memory import FixtureChooser
from test_ground_motion import Nature


LATE = 15000*365*86400.


def action(actor=1, duration=1.e-9):
    return Action(actor, "fixture", duration, f"choice-{actor}", "synthetic-duration")


def scene(people=1, stock=1.e-9):
    nature = Nature()
    nature.day = int(LATE/86400)
    session = EmbodiedSession(nature)
    for person in range(1, people+1):
        session.register(person, (2, 3), carrying_capacity_kg=100., body_source_ref="synthetic-body")
    source = session.bind_source("patch", "forage", (2, 3), Material("fixture", "unit", 1., "synthetic-mass"))
    nature.world.forage[2, 3] = stock
    return session, source


def test_unrepresentable_selected_duration_stops_before_an_action_or_free_work_is_recorded():
    clock = ActionExecution(1, LATE)
    before = pickle.dumps(clock)
    with pytest.raises(RuntimeError, match="clock"):
        clock.start(action())
    assert pickle.dumps(clock) == before


def test_resuming_at_a_late_clock_cannot_turn_small_remaining_work_into_zero_time():
    clock = ActionExecution(1)
    clock.start(action())
    clock.pause()
    clock.advance_to(LATE)  # explicit numerical fixture; no assigned sleep/rest
    before = pickle.dumps(clock)
    with pytest.raises(RuntimeError, match="clock"):
        clock.resume()
    assert pickle.dumps(clock) == before


def test_positive_material_does_not_become_inaccessible_because_the_clock_is_coarse():
    session, source = scene()
    session.start_collection(1, "patch", duration_seconds=1., rate=CollectionRate(1., "synthetic-rate"), choice_ref="work")
    before = pickle.dumps(session)
    with pytest.raises(RuntimeError, match="clock"):
        session.advance_to(LATE+1.)
    assert pickle.dumps(session) == before and source.quantity > 0.


def test_all_intents_are_checked_before_a_tiny_duration_can_partially_start_other_people():
    session, _ = scene(people=2, stock=100.)
    control = IndividualControl(session)
    control.connect(1, FixtureChooser([Wait(1., "wait-1")]))
    control.connect(2, FixtureChooser([Wait(1.e-9, "wait-2")]))
    with pytest.raises(RuntimeError, match="clock"):
        control.choose_all()
    assert control.decisions == []
    assert all(person.actions.clock.action is None and not person.actions.selections for person in session.people.values())


def test_valid_tiny_work_at_an_early_clock_gets_its_real_duration_without_a_minimum():
    clock = ActionExecution(1)
    clock.start(action())
    result = clock.advance_to(1.)
    assert result.completed and result.end_seconds == 1.e-9
    assert result.performed_seconds == 1.e-9 and clock.now_seconds == 1.e-9


def test_representable_work_still_finishes_normally_at_a_late_clock():
    session, source = scene(stock=100.)
    session.start_collection(1, "patch", duration_seconds=1., rate=CollectionRate(1., "synthetic-rate"), choice_ref="work")
    assert session.advance_to(LATE+10.) == LATE+1.
    assert session.people[1].inventory == {"fixture": 1.}
    assert source.quantity == 99. and session.people[1].actions.clock.action is None


def test_tiny_positive_collection_at_an_early_clock_is_not_rounded_away_or_increased():
    nature = Nature()
    session = EmbodiedSession(nature)
    session.register(1, (2, 3), carrying_capacity_kg=100., body_source_ref="synthetic-body")
    source = session.bind_source("patch", "forage", (2, 3), Material("fixture", "unit", 1., "synthetic-mass"))
    nature.world.forage[2, 3] = 1.e-9
    session.start_collection(1, "patch", duration_seconds=1., rate=CollectionRate(1., "synthetic-rate"), choice_ref="work")
    assert session.advance_to(1.) == 1.e-9
    assert source.quantity == 0. and session.people[1].inventory["fixture"] == 1.e-9


def test_group_depletion_below_clock_resolution_does_not_stall_or_mutate_other_people():
    session, source = scene(people=2, stock=5.e-5)
    for person in (1, 2):
        session.start_collection(person, "patch", duration_seconds=1., rate=CollectionRate(1., "synthetic-rate"), choice_ref=f"work-{person}")
    assert session._rates() == {1: 1., 2: 1.}  # individual events resolve; shared depletion does not
    before = pickle.dumps(session)
    with pytest.raises(ElapsedClockUnavailable, match="clock"):
        session.advance_to(LATE+1.)
    assert pickle.dumps(session) == before and source.quantity == 5.e-5


def test_empty_patch_remains_a_real_zero_yield_rather_than_a_clock_failure():
    session, source = scene(stock=0.)
    session.start_collection(1, "patch", duration_seconds=1., rate=CollectionRate(1., "synthetic-rate"), choice_ref="work")
    assert session.advance_to(LATE+1.) == LATE+1.
    assert source.quantity == 0. and session.people[1].inventory == {}


@pytest.mark.parametrize("intent", [Resume("resume-2"), Wait(1.e-9, "wait-2")])
def test_paused_resume_or_wait_is_checked_before_any_other_person_starts(intent):
    nature = Nature()
    session = EmbodiedSession(nature)
    for person in (1, 2):
        session.register(person, (2, 3), carrying_capacity_kg=100., body_source_ref="synthetic-body")
    session.start_wait(2, duration_seconds=1.e-9, choice_ref="original-wait")
    session.pause(2)
    # Explicitly place this numerical fixture late without simulating millennia.
    session.now_seconds = LATE
    session.nature.day = int(LATE/86400)
    for person in session.people.values():
        person.actions.clock.advance_to(LATE)
    control = IndividualControl(session)
    control.connect(1, FixtureChooser([Wait(1., "wait-1")]))
    control.connect(2, FixtureChooser([intent]))
    with pytest.raises(ElapsedClockUnavailable, match="clock"):
        control.choose_all()
    assert control.decisions == [] and session.people[1].actions.clock.action is None
    assert session.people[2].actions.clock.paused
    assert not control._paused_wait_until


def test_unsupported_active_saved_clock_is_rejected_before_advancing_any_physical_state():
    session, _ = scene(stock=100.)
    # Represent an old serialized action, bypassing the repaired start preflight.
    session.people[1].actions.clock.action = action()
    before = pickle.dumps(session)
    with pytest.raises(ElapsedClockUnavailable, match="clock"):
        session.advance_to(LATE+1.)
    assert pickle.dumps(session) == before


def test_overflowing_completion_is_not_started_or_reported_as_infinite_work():
    clock = ActionExecution(1, sys.float_info.max)
    with pytest.raises(ElapsedClockUnavailable, match="clock"):
        clock.start(action(duration=sys.float_info.max))
    assert clock.action is None and clock.history == []
