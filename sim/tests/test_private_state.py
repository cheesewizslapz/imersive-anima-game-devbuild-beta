"""No collective storage: synthetic alias counterexamples, not human validation."""
import copy
from dataclasses import dataclass
from pathlib import Path
import pickle
import sys

import numpy as np
import pytest

ROOT = next(parent for parent in Path(__file__).resolve().parents if (parent/'sim.py').is_file())
sys.path[:0] = [str(ROOT), str(ROOT/'tests')]
from embodied_actions import EmbodiedSession
from cued_memory import Trace
from individual_control import IndividualControl
from test_cued_memory import FixtureChooser, memory
from test_ground_motion import Nature
from test_load_sensation import receiver
from test_personal_context import profile as context_profile


def scene():
    session = EmbodiedSession(Nature())
    for person in (1, 2):
        session.register(person, (2, 3), carrying_capacity_kg=100., body_source_ref='synthetic')
    return session


@pytest.mark.parametrize('field', ['_traces', '_used_requests', 'history', '_received'])
def test_attachment_rejects_distinct_memories_with_shared_private_container(field):
    session = scene()
    first, second = memory(1), memory(2)
    setattr(second, field, getattr(first, field))
    session.attach_memory_process(1, first)
    before = pickle.dumps(session)
    with pytest.raises(ValueError, match='share.*private'):
        session.attach_memory_process(2, second)
    assert pickle.dumps(session) == before and 2 not in session.memory_processes


def test_attachment_rejects_shared_nested_trace_despite_distinct_dictionaries():
    session = scene()
    first, second = memory(1), memory(2)
    trace = Trace('trace', ('cue',), '{}', ('first-only',), [0.])
    first._traces['trace'] = second._traces['trace'] = trace
    session.attach_memory_process(1, first)
    with pytest.raises(ValueError, match='share.*private'):
        session.attach_memory_process(2, second)


@pytest.mark.parametrize('kind', ['generator', 'bit-generator', 'cached-noise'])
def test_attachment_rejects_nested_random_stream_alias(kind):
    session = scene()
    first, second = memory(1), memory(2)
    if kind == 'generator':
        second.rng.g = first.rng.g
    elif kind == 'bit-generator':
        second.rng.g = np.random.Generator(first.rng.g.bit_generator)
    else:
        second.rng._n = first.rng._n
    session.attach_memory_process(1, first)
    with pytest.raises(ValueError, match='share.*private'):
        session.attach_memory_process(2, second)


def test_attachment_rejects_shared_private_state_between_receiver_and_memory():
    session = scene()
    first, second = memory(1), receiver(2)
    second.history = first.history
    session.attach_memory_process(1, first)
    with pytest.raises(ValueError, match='share.*private'):
        session.attach_load_sense(2, second)


def test_late_alias_fails_before_clock_or_cognitive_mutation():
    session = scene()
    first, second = memory(1), memory(2)
    session.attach_memory_process(1, first)
    session.attach_memory_process(2, second)
    second._traces = first._traces
    before = pickle.dumps(session)
    with pytest.raises(ValueError, match='share.*private'):
        session.advance_to(.5)
    assert pickle.dumps(session) == before


def test_late_alias_cannot_be_read_as_a_private_view_or_receive_observation():
    session = scene()
    control = IndividualControl(session)
    control.connect(1, FixtureChooser([]))
    control.connect(2, FixtureChooser([]))
    session.people[2].actions.experiences = session.people[1].actions.experiences
    before = pickle.dumps(session)
    with pytest.raises(ValueError, match='share.*private'):
        control.view(2)
    with pytest.raises(ValueError, match='share.*private'):
        session.receive_observation(2, reference='new', source_ref='synthetic', source_at=0., content={})
    assert pickle.dumps(session) == before


def test_distinct_wrappers_cannot_hide_shared_current_context_array():
    from personal_context import ContextualConnection
    session = scene()
    first = ContextualConnection(1, profile=context_profile(), initial_context=(1., 0.), chooser=FixtureChooser([]))
    second = ContextualConnection(2, profile=context_profile(), initial_context=(1., 0.), chooser=FixtureChooser([]))
    second.context._current = first.context._current.view()
    control = IndividualControl(session)
    control.connect(1, first)
    before = pickle.dumps(session)
    with pytest.raises(ValueError, match='share.*private'):
        control.connect(2, second)
    assert pickle.dumps(session) == before and 2 not in control.controllers


def test_distinct_wrappers_cannot_share_receiving_history():
    session = scene()
    first, second = FixtureChooser([]), FixtureChooser([])
    second.views = first.views
    control = IndividualControl(session)
    control.connect(1, first)
    with pytest.raises(ValueError, match='share.*private'):
        control.connect(2, second)


def test_frozen_profiles_and_equal_independent_memories_are_allowed_after_checkpoint():
    session = scene()
    first, second = memory(1), memory(2)
    second.profile = first.profile
    trace = Trace('trace', ('cue',), '{}', ('own-evidence',), [0.])
    first._traces['trace'], second._traces['trace'] = trace, copy.deepcopy(trace)
    session.attach_memory_process(1, first)
    session.attach_memory_process(2, second)
    restored = pickle.loads(pickle.dumps(session))
    restored.advance_to(.5)
    assert restored.memory_processes[1].profile is restored.memory_processes[2].profile
    restored.memory_processes[2]._traces = restored.memory_processes[1]._traces
    before = pickle.dumps(restored)
    with pytest.raises(ValueError, match='share.*private'):
        restored.advance_to(1.)
    assert pickle.dumps(restored) == before


def test_pure_guard_allows_same_person_connections_cycles_and_frozen_content():
    from private_state import assert_private_roots
    @dataclass(frozen=True)
    class Profile:
        source: str
    profile = Profile('synthetic')
    state = dict(profile=profile, values=[])
    state['self'] = state
    before = copy.deepcopy(state)
    assert_private_roots([(1, 'first-root', state), (1, 'second-root', state), (2, 'profile', profile)])
    assert state['self'] is state and state['values'] == before['values'] == []
    assert state['profile'] is profile and profile == before['profile']


def test_guard_does_not_consume_random_draws_or_mutate_distinct_state():
    from private_state import assert_private_roots
    first, second = memory(1), memory(2)
    before = pickle.dumps((first, second))
    for _ in range(3):
        assert_private_roots([(1, 'one', first), (2, 'two', second)])
    assert pickle.dumps((first, second)) == before


def test_guard_follows_mutable_children_inside_frozen_content():
    from private_state import assert_private_roots
    @dataclass(frozen=True)
    class Carrier:
        values: list
    carrier = Carrier([])
    with pytest.raises(ValueError, match='share.*private'):
        assert_private_roots([(1, 'one', carrier), (2, 'two', carrier)])


def test_guard_follows_shared_objects_inside_distinct_object_arrays_and_slots():
    from private_state import assert_private_roots
    class Slots:
        __slots__ = ('value',)
    first, second = Slots(), Slots()
    first.value, second.value = np.empty(1, dtype=object), np.empty(1, dtype=object)
    first.value[0] = second.value[0] = []
    with pytest.raises(ValueError, match='share.*private'):
        assert_private_roots([(1, 'one', first), (2, 'two', second)])
