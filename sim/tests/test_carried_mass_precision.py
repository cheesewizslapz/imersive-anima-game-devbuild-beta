"""Unsupported numeric domains must not become physical availability facts."""
from fractions import Fraction
import pickle

import pytest

from action_execution import ElapsedClockUnavailable
from embodied_actions import CollectionRate, EmbodiedSession, Material
from test_ground_motion import Nature
from test_oral_intake import scene as intake_scene, start as ingest


def test_exact_space_after_a_tiny_swallow_cannot_silently_become_full_cargo():
    session = intake_scene()
    entry = session.people[1]
    entry.carrying_capacity_kg = 4.
    ingest(session, duration=1., rate=1.e-300)
    session.advance_to(5.)
    assert Fraction(entry.inventory['fixture']) < 4 and entry.load_kg == 4.
    session.start_collection(1, 'patch', duration_seconds=1., rate=CollectionRate(1., 'synthetic'), choice_ref='collect-again')
    before = pickle.dumps(session)
    with pytest.raises(ElapsedClockUnavailable):
        session.advance_to(6.)
    assert pickle.dumps(session) == before


def test_exact_overload_hidden_by_float_display_is_not_accepted_as_a_full_load():
    session = intake_scene()
    entry = session.people[1]
    entry.carrying_capacity_kg = 4.
    entry.inventory['fixture'] = Fraction(4)+Fraction(1, 10**300)
    assert entry.load_kg == 4.
    session.start_collection(1, 'patch', duration_seconds=1., rate=CollectionRate(1., 'synthetic'), choice_ref='collect-again')
    before = pickle.dumps(session)
    with pytest.raises(RuntimeError):
        session.advance_to(5.)
    assert pickle.dumps(session) == before


def mass_scene(*, capacity=.3, unit_mass=.1, now=5.):
    session = EmbodiedSession(Nature())
    session.nature.world.forage[2, 3] = 100.
    session.register(1, (2, 3), carrying_capacity_kg=capacity, body_source_ref='synthetic')
    session.bind_source('patch', 'forage', (2, 3), Material('fractional-unit', 'units', unit_mass, 'synthetic'))
    session.advance_to(now)
    session.start_collection(1, 'patch', duration_seconds=100., rate=CollectionRate(1., 'synthetic'), choice_ref='collect')
    return session


def test_rounded_capacity_event_cannot_commit_more_actual_mass_than_the_supplied_profile():
    session = mass_scene()
    session.register(2, (2, 3), carrying_capacity_kg=10., body_source_ref='synthetic')
    session.start_wait(2, duration_seconds=100., choice_ref='other-wait')
    before = pickle.dumps(session)
    with pytest.raises(RuntimeError):
        session.advance_to(100.)
    assert pickle.dumps(session) == before  # before either actor's clock/source commits


def test_an_unrounded_representable_capacity_event_still_collects_real_material():
    session = mass_scene(capacity=.5, unit_mass=.25)
    assert session.advance_to(100.) == 7.
    assert session.people[1].inventory['fractional-unit'] == 2.
    assert session.people[1].load_kg == .5
    assert session.sources['patch'].quantity == 98.


def test_exact_cargo_has_no_consumer_policy_or_private_fact_attached_to_it():
    session = intake_scene()
    ingest(session, duration=1., rate=.3)
    session.advance_to(5.)
    actor = session.people[1]
    expected = Fraction(4)-Fraction(.3)
    assert actor.load_exact_kg == expected
    assert session.intake_bodies[1].mass_exact_kg + actor.load_exact_kg == 4
    assert not [r for r in actor.actions.experiences.records if r.kind == 'observation']
