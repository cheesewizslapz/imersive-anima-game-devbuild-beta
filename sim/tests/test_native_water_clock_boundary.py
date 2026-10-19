"""Invalid native clocks cannot cross physical or private delivery boundaries.

The fixture issues explicit commands; it is not a production human chooser.
No new physiological coefficient, task order or sensory input is installed.
"""
from copy import copy
import pickle

import pytest

from individual_control import IndividualControl, Wait
from test_cued_memory import FixtureChooser
from test_native_water_session import scene


def fixture(*, connect=True):
    session, native, _ = scene()
    session.people[1].actions.experiences.observe(recipient=1, reference='explicit-private-fixture',
        at=0., source_ref='synthetic-observation', source_at=0.,
        content={'fixture-observation': 'current owned message, not native body truth'})
    control = IndividualControl(session)
    first, second = FixtureChooser([Wait(2., 'first-wait')]), FixtureChooser([Wait(2., 'second-wait')])
    if connect:
        control.connect(1, first)
        control.connect(2, second)
    return session, control, native, first, second


def diverge(session, native, direction):
    if direction == 'ahead':
        native.advance_to(.5)
    else:
        # This earlier valid process retains its actual original BodyMass and
        # swallowed-account identities. This is not a forged partition/clock.
        earlier = copy(native)
        session.advance_to(1.)
        session.native_water[1] = earlier
        native = earlier
    native.check_body(session.body_masses[1])
    assert native.check_interval(native.now_seconds) is native._partition
    assert native.now_seconds != session.now_seconds


@pytest.mark.parametrize('direction', ['ahead', 'behind'])
@pytest.mark.parametrize('boundary', ['view', 'connect', 'choose', 'physical-action'])
def test_valid_but_misaligned_native_clock_is_rejected_before_callbacks_delivery_or_actions(direction, boundary):
    session, control, native, first, second = fixture(connect=boundary != 'connect')
    diverge(session, native, direction)
    before = pickle.dumps((control, first, second))
    with pytest.raises(RuntimeError, match='Native-water.*clock'):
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
    assert control.decisions == []
    assert control.delivered[1] == control.delivered[2] == set()
    assert all(person.actions.clock.action is None for person in session.people.values())


@pytest.mark.parametrize('boundary', ['view', 'connect', 'choose', 'physical-action'])
def test_aligned_native_clock_preserves_existing_explicit_boundaries(boundary):
    session, control, native, first, second = fixture(connect=boundary != 'connect')
    if boundary == 'view':
        assert [message.reference for message in control.view(1).messages] == ['explicit-private-fixture']
        assert first.views == second.views == []
    elif boundary == 'connect':
        control.connect(1, first)
        assert control.controllers[1] is first and first.views == []
    elif boundary == 'choose':
        control.choose_all()
        assert len(first.views) == len(second.views) == 1
        assert len(control.decisions) == 2
        assert control.delivered[1] == {'explicit-private-fixture'}
    else:
        session.start_wait(1, duration_seconds=2., choice_ref='direct-explicit-wait')
        assert session.people[1].actions.clock.action.choice_ref == 'direct-explicit-wait'
    assert native.now_seconds == session.now_seconds == 0.


def test_legacy_checkpoint_missing_native_process_does_not_gain_state_or_block_explicit_actions():
    session, control, _, first, second = fixture()
    del session.native_water
    control = pickle.loads(pickle.dumps(control))
    control.choose_all()
    control.advance_to(1.)
    assert not hasattr(control.session, 'native_water')
    assert len(control.decisions) == 2
    assert len(control.controllers[1].views) == len(control.controllers[2].views) == 1
    assert control.session.now_seconds == 1.


def test_aligned_checkpoint_continuation_preserves_native_state_and_private_input_delivery():
    session, control, native, _, _ = fixture()
    control.choose_all()
    control.advance_to(.5)
    restored = pickle.loads(pickle.dumps(control))
    control.advance_to(1.)
    restored.advance_to(1.)
    assert control.decisions == restored.decisions
    assert control.delivered == restored.delivered
    assert native.audit_state() == restored.session.native_water[1].audit_state()
    assert [message.reference for message in control.controllers[1].views[0].messages] == ['explicit-private-fixture']
    assert restored.session.native_water[1].body_mass is restored.session.body_masses[1]
