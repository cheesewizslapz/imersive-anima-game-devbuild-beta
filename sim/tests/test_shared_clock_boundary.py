"""One shared elapsed timeline at private and physical public boundaries.

Each command is supplied explicitly by a software fixture. These regressions
check causal clock integrity; no schedule or biological rule is introduced.
"""
from copy import copy
import pickle

import pytest

from individual_control import IndividualControl, Wait
from test_cued_memory import FixtureChooser, memory
from test_load_sensation import receiver
from test_native_water_session import scene, connected_native
from test_perceptual_comparison import process as comparison, finish
from test_sleep_physiology import body as sleep_body
from test_working_memory import store


KINDS = ('actor', 'sleep', 'memory', 'working', 'load', 'gastric', 'comparison')


def attach(session, kind):
    if kind == 'actor':
        return session.people[1].actions
    if kind == 'gastric':
        return session.gastric_boluses[1]
    process, method = {
        'sleep': (sleep_body, session.attach_sleep_process),
        'memory': (memory, session.attach_memory_process),
        'working': (store, session.attach_working_store),
        'load': (receiver, session.attach_load_sense),
        'comparison': (comparison, session.attach_comparison_process),
    }[kind]
    result = process()
    method(1, result)
    return result


def advance_component(process, kind, target):
    if kind == 'memory':
        # Represent a corrupted/restored clock directly. Normal attached memory
        # advancement now requires the owning engine operation, which rejects
        # the former diagnostic call before it can create this bad checkpoint.
        process.now_seconds = target
    elif kind == 'load':
        process.advance_to(target, load_before_kg=0., load_after_kg=0.)
    else:
        process.advance_to(target)


def install(session, kind, process):
    if kind == 'actor':
        session.people[1].actions = process
    else:
        name = {'sleep': 'sleep_processes', 'memory': 'memory_processes',
                'working': 'working_stores', 'load': 'load_senses',
                'gastric': 'gastric_boluses', 'comparison': 'comparison_processes'}[kind]
        getattr(session, name)[1] = process


def prepared(kind, direction, *, connect):
    session, _, _ = scene()
    process = attach(session, kind)
    session.people[1].actions.experiences.observe(recipient=1, reference='owned-fixture-input',
        at=0., source_ref='synthetic-observation', source_at=0., content={'fixture': 'private current input'})
    control = IndividualControl(session)
    first, second = FixtureChooser([Wait(2., 'first')]), FixtureChooser([Wait(2., 'second')])
    if connect:
        control.connect(1, first)
        control.connect(2, second)
    if direction == 'ahead':
        advance_component(process, kind, .5)
    else:
        earlier = copy(process)
        if kind == 'actor':
            earlier.clock = copy(process.clock)
        session.advance_to(1.)
        install(session, kind, earlier)
        process = earlier
    assert (process.clock if kind == 'actor' else process).now_seconds != session.now_seconds
    if kind == 'gastric':
        assert process.body is session.intake_bodies[1]
        process.check_interval(process.now_seconds)
    return session, control, first, second


@pytest.mark.parametrize('kind', KINDS)
@pytest.mark.parametrize('direction', ['ahead', 'behind'])
@pytest.mark.parametrize('boundary', ['view', 'connect', 'choose', 'physical-action'])
def test_all_attached_clocks_reject_misalignment_before_private_or_physical_boundary(kind, direction, boundary):
    session, control, first, second = prepared(kind, direction, connect=boundary != 'connect')
    before = pickle.dumps((control, first, second))
    with pytest.raises(RuntimeError, match='clock'):
        if boundary == 'view':
            control.view(1)
        elif boundary == 'connect':
            control.connect(1, first)
        elif boundary == 'choose':
            control.choose_all()
        else:
            session.start_wait(1, duration_seconds=2., choice_ref='direct-explicit-wait')
    assert pickle.dumps((control, first, second)) == before
    assert first.views == second.views == []
    assert control.decisions == [] and control.delivered[1] == control.delivered[2] == set()
    assert all(entry.actions.clock.action is None for entry in session.people.values())


def test_all_aligned_clocks_advance_together_and_checkpoint_without_new_input_or_actions():
    session, _, _ = scene()
    for kind in ('sleep', 'memory', 'working', 'load', 'comparison'):
        attach(session, kind)
    control = IndividualControl(session)
    for person in (1, 2):
        control.connect(person, FixtureChooser([Wait(2., f'explicit-{person}')]))
    assert control.view(1).messages == control.view(2).messages == ()
    control.choose_all()
    control.advance_to(.5)
    restored = pickle.loads(pickle.dumps(control))
    for branch in (control, restored):
        branch.advance_to(1.)
        assert branch.view(1).messages == branch.view(2).messages == ()
        assert branch.session.people[1].actions.clock.now_seconds == 1.
        for name in ('sleep_processes', 'memory_processes', 'working_stores', 'load_senses',
                     'gastric_boluses', 'comparison_processes', 'native_water'):
            assert all(process.now_seconds == 1. for process in getattr(branch.session, name).values())
    assert control.decisions == restored.decisions and control.delivered == restored.delivered
    assert control.session.native_water[1].audit_state() == restored.session.native_water[1].audit_state()


def test_optional_older_checkpoint_without_native_or_comparison_process_gains_no_clock_or_state():
    session, _, _ = scene()
    del session.native_water
    del session.comparison_processes
    control = IndividualControl(session)
    for person in (1, 2):
        control.connect(person, FixtureChooser([Wait(2., f'explicit-{person}')]))
    control = pickle.loads(pickle.dumps(control))
    control.choose_all()
    control.advance_to(1.)
    assert not hasattr(control.session, 'native_water')
    assert not hasattr(control.session, 'comparison_processes')
    assert len(control.decisions) == 2 and control.session.now_seconds == 1.


def test_normal_concurrent_action_sensing_working_recall_comparison_continues_through_checkpoint():
    session, control, native = connected_native()
    restored = pickle.loads(pickle.dumps(control))
    assert finish(control) == finish(restored)
    assert control.decisions == restored.decisions and control.delivered == restored.delivered
    assert native.audit_state() == restored.session.native_water[1].audit_state()
    assert session.comparison_processes[1].audit_state() == restored.session.comparison_processes[1].audit_state()
