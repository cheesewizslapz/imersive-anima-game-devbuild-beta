"""Represented elapsed arithmetic and feedback invariants; synthetic times only.

Observer cuts are diagnostics, not new movement, biological or choice events.
These fixtures set no human speed, work allowance, motivation or activity order.
"""
import pickle

from action_execution import Action, ActionExecution
from ground_motion import Motion, MotorProfile


ORIGIN = 9.899135276199322
MIDDLE = 41.82191284384042
END = 105.26342526275769


def _clock(origin=ORIGIN, duration=200.):
    clock = ActionExecution(1, origin)
    clock.start(Action(1, 'walk-forward', duration, 'explicit-fixture-choice',
                       'synthetic-duration-only'))
    return clock


def _direct_and_split():
    direct = _clock()
    split = pickle.loads(pickle.dumps(direct))
    direct.advance_to(END)
    split.advance_to(MIDDLE)
    split.advance_to(END)
    return direct, split


def test_original_bypass_observer_split_cannot_change_public_performed_time():
    direct, split = _direct_and_split()
    assert direct.performed_seconds == split.performed_seconds


def test_original_bypass_observer_split_cannot_change_actual_motion_pose():
    direct, split = _direct_and_split()
    profile = MotorProfile(2., 1., 1., 100., 'synthetic-kinematic-fixture',
                           'Numerical counterexample only; not human calibration')
    motion = Motion('walk-forward', 'explicit-fixture-choice', 0., 0., 0.,
                    400., 0., 200., profile)
    assert motion.pose(direct.performed_seconds) == motion.pose(split.performed_seconds)


def test_original_bypass_partial_observer_advance_cannot_move_completion_deadline():
    clock = _clock(origin=64.93836763490553)
    original_deadline = clock.completion_time
    clock.advance_to(128.26842703548127)
    assert clock.completion_time == original_deadline


def test_original_bypass_partial_logs_cannot_change_visible_completion_feedback_identity():
    from embodied_actions import EmbodiedSession
    from individual_control import IndividualControl
    from test_ground_motion import Nature
    direct = EmbodiedSession(Nature())
    direct.register(1, (2, 3), carrying_capacity_kg=100., body_source_ref='synthetic')
    direct.start_wait(1, duration_seconds=10., choice_ref='explicit-chosen-wait')
    split = pickle.loads(pickle.dumps(direct))
    direct.advance_to(10.)
    for target in (1., 3., 10.):
        split.advance_to(target)
    direct_view = IndividualControl(direct).view(1)
    split_view = IndividualControl(split).view(1)
    assert direct_view.messages == split_view.messages


# Compatibility and malformed-checkpoint cases below were added after the
# original four real counterexamples were preserved, not counted as old bugs.
from fractions import Fraction
import math

import pytest

from action_execution import ElapsedClockUnavailable


def _bytes(value):
    return pickle.dumps(value, protocol=pickle.HIGHEST_PROTOCOL)


def _same_active_state(first, second):
    assert first.now_seconds == second.now_seconds
    assert first.performed_seconds == second.performed_seconds
    assert first.performed_exact_seconds == second.performed_exact_seconds
    assert first.completion_time == second.completion_time
    assert first.completion_rounding_seconds_exact == second.completion_rounding_seconds_exact
    assert first.paused == second.paused and first.action == second.action


def test_exact_progress_is_derived_from_fixed_epoch_and_preview_is_pure():
    clock = _clock()
    before = _bytes(clock)
    preview = clock.preview_progress(END)
    for _ in range(4):
        assert clock.preview_progress(END) == preview
        clock.check_state()
        assert clock.performed_exact_seconds == 0
        assert clock.completion_time == float(Fraction(ORIGIN)+Fraction(200.))
    assert _bytes(clock) == before
    assert preview.performed_exact_seconds == Fraction(END)-Fraction(ORIGIN)
    assert preview.total_performed_exact_seconds == Fraction(END)-Fraction(ORIGIN)
    assert clock.advance_to(END) == preview
    assert clock.performed_seconds == float(Fraction(END)-Fraction(ORIGIN))


def test_many_observer_cuts_have_identical_exact_total_without_a_tolerance():
    origin = 1.45302794710103
    targets = (4.041950046993869, 8.59458783420021, 37.49018498930564,
               41.32587608703249, 45.464106591658755)
    direct = _clock(origin)
    split = pickle.loads(_bytes(direct))
    direct.advance_to(targets[-1])
    for target in targets:
        split.advance_to(target)
    _same_active_state(direct, split)
    assert sum((p.performed_exact_seconds for p in split.history), Fraction(0)) == Fraction(targets[-1])-Fraction(origin)


def test_pause_resume_is_a_real_epoch_boundary_but_paused_observer_cuts_are_not():
    direct, split = _direct_and_split()
    for clock in (direct, split):
        clock.pause()
        assert clock.completion_time is None
        assert clock.completion_rounding_seconds_exact is None
    work = Fraction(END)-Fraction(ORIGIN)
    direct.advance_to(150.)
    for target in (110., 120., 149., 150.):
        assert split.advance_to(target) is None
    _same_active_state(direct, split)
    assert direct.performed_exact_seconds == work
    for clock in (direct, split):
        clock.resume()
    expected_deadline = float(Fraction(150.)+Fraction(200.)-work)
    assert direct.completion_time == split.completion_time == expected_deadline
    direct.advance_to(151.)
    split.advance_to(150.25)
    split.advance_to(150.9)
    split.advance_to(151.)
    _same_active_state(direct, split)
    assert direct.performed_exact_seconds == work+1
    for clock in (direct, split):
        result = clock.advance_to(expected_deadline)
        assert result.completed and result.total_performed_exact_seconds == Fraction(200.)
        assert sum((p.performed_exact_seconds for p in clock.history), Fraction(0)) == Fraction(200.)
        assert clock.action is None and clock.performed_exact_seconds == 0


@pytest.mark.parametrize('phase', ['running', 'paused', 'resumed'])
def test_checkpoint_preserves_epoch_deadline_and_exact_continuation(phase):
    first = _clock()
    first.advance_to(MIDDLE)
    if phase in ('paused', 'resumed'):
        first.pause()
        first.advance_to(70.)
    if phase == 'resumed':
        first.resume()
    restored = pickle.loads(_bytes(first))
    _same_active_state(first, restored)
    if phase == 'paused':
        for clock in (first, restored):
            clock.advance_to(80.)
            clock.resume()
    deadline = first.completion_time
    first.advance_to((first.now_seconds+deadline)/2.)
    restored.advance_to((restored.now_seconds+deadline)/3.)
    restored.advance_to((first.now_seconds+deadline)/2.)
    for clock in (first, restored):
        record = clock.advance_to(deadline)
        assert record.completed and record.total_performed_exact_seconds == Fraction(200.)
    _same_active_state(first, restored)


def test_abandon_and_restart_do_not_refund_or_carry_old_work_into_new_action():
    clock = _clock()
    clock.advance_to(END)
    old, performed = clock.abandon()
    assert old.duration_seconds == 200.
    assert performed == float(Fraction(END)-Fraction(ORIGIN))
    assert clock.now_seconds == END and clock.performed_exact_seconds == 0
    clock.start(Action(1, 'another-explicit-action', .3, 'another-choice', 'synthetic'))
    deadline = clock.completion_time
    assert deadline == float(Fraction(END)+Fraction(.3))
    assert clock.advance_to(deadline).total_performed_exact_seconds == Fraction(.3)
    assert clock.advance_to(deadline+1.) is None and clock.action is None


@pytest.mark.parametrize('origin', [2_000_000., 15_000*365*86400.])
def test_late_clock_retains_one_rounded_deadline_and_declares_its_quantization(origin):
    clock = _clock(origin, .3)
    deadline = float(Fraction(origin)+Fraction(.3))
    residual = Fraction(deadline)-(Fraction(origin)+Fraction(.3))
    assert clock.completion_time == deadline
    assert clock.completion_rounding_seconds_exact == residual
    clock.advance_to(origin+.1)
    assert clock.completion_time == deadline
    assert clock.completion_rounding_seconds_exact == residual
    record = clock.advance_to(deadline)
    assert record.completed and record.total_performed_exact_seconds == Fraction(.3)
    assert clock.now_seconds == deadline


def test_unresolvable_resume_has_no_minimum_pulse_or_partial_mutation():
    clock = _clock(0., 1.e-9)
    clock.pause()
    clock.advance_to(1.e12)
    before = _bytes(clock)
    with pytest.raises(ElapsedClockUnavailable, match='clock'):
        clock.resume()
    assert _bytes(clock) == before and clock.paused


@pytest.mark.parametrize('invalid', [-1., float('nan'), float('inf')])
def test_invalid_preview_and_advance_leave_entire_clock_unchanged(invalid):
    clock = _clock()
    before = _bytes(clock)
    with pytest.raises(ValueError):
        clock.preview_progress(invalid)
    assert _bytes(clock) == before
    with pytest.raises(ValueError):
        clock.advance_to(invalid)
    assert _bytes(clock) == before


@pytest.mark.parametrize('phase', ['running', 'paused'])
def test_active_older_checkpoint_without_exact_account_is_explicitly_rejected(phase):
    clock = _clock()
    clock.advance_to(MIDDLE)
    if phase == 'paused':
        clock.pause()
    for field in clock._ACCOUNT_FIELDS:
        delattr(clock, field)
    clock = pickle.loads(_bytes(clock))
    before = _bytes(clock)
    with pytest.raises(ElapsedClockUnavailable, match='clock'):
        clock.check_state()
    with pytest.raises(ElapsedClockUnavailable, match='clock'):
        clock.advance_to(END)
    assert _bytes(clock) == before


def test_old_idle_clock_does_not_need_an_invented_past_and_observers_remain_pure():
    clock = ActionExecution(1, 123.)
    for field in clock._ACCOUNT_FIELDS:
        delattr(clock, field)
    before = _bytes(clock)
    clock.check_state()
    assert clock.completion_time is None and clock.performed_exact_seconds == 0
    assert clock.preview_progress(124.) is None
    assert _bytes(clock) == before
    clock.start(Action(1, 'chosen', 2., 'new-choice', 'synthetic'))
    assert clock.completion_time == 125.
    assert clock.advance_to(125.).completed


@pytest.mark.parametrize('field', ['_performed_exact', '_running_origin_exact',
    '_completion_at', '_account_action', '_action_account_version', 'performed_seconds', 'now_seconds'])
def test_malformed_account_cannot_be_erased_by_next_advance(field):
    clock = _clock()
    clock.advance_to(MIDDLE)
    if field == '_account_action':
        value = Action(1, 'walk-forward', 200., 'explicit-fixture-choice', 'synthetic-duration-only')
    elif field in ('_completion_at', 'performed_seconds', 'now_seconds'):
        value = math.nextafter(getattr(clock, field), math.inf)
    else:
        value = getattr(clock, field)+1
    setattr(clock, field, value)
    before = _bytes(clock)
    with pytest.raises(ElapsedClockUnavailable, match='clock'):
        clock.preview_progress(END)
    with pytest.raises(ElapsedClockUnavailable, match='clock'):
        clock.advance_to(END)
    assert _bytes(clock) == before


def _two_waits():
    from embodied_actions import EmbodiedSession
    from test_ground_motion import Nature
    session = EmbodiedSession(Nature())
    for person in (1, 2):
        session.register(person, (2, 3), carrying_capacity_kg=100., body_source_ref='synthetic')
        session.start_wait(person, duration_seconds=10., choice_ref=f'chosen-wait-{person}')
    return session


@pytest.mark.parametrize('checkpoint', [False, True])
@pytest.mark.parametrize('target', [2., 10.])
def test_restored_progress_archive_collision_rejects_before_any_actor_or_world_commit(target, checkpoint):
    session = _two_waits()
    clean = pickle.loads(_bytes(session))
    clean.advance_to(target)
    prospective = clean.people[2].actions.experiences.records[-1]
    archive = session.people[2].actions.experiences
    # Construct an older restored collision without using the now-reserved
    # external action: namespace. The clean copy discovers the real reference.
    archive._append(prospective.reference, 0., 'observation', 'older-input', 0.,
                    {'notice': 'preexisting unrelated event'})
    if checkpoint:
        session = pickle.loads(_bytes(session))
    before = _bytes(session)
    with pytest.raises(ValueError, match='reference'):
        session.advance_to(target)
    assert _bytes(session) == before


def test_exact_preexisting_progress_record_is_idempotent_without_duplicate_feedback():
    session = _two_waits()
    clean = pickle.loads(_bytes(session))
    clean.advance_to(10.)
    expected = clean.people[1].actions.experiences.records[-1]
    session.people[1].actions.experiences._records[expected.reference] = expected
    session.advance_to(10.)
    records = session.people[1].actions.experiences.records
    assert [record.reference for record in records].count(expected.reference) == 1
    assert session.people[1].actions.clock.action is None


def test_malformed_active_account_rejected_before_private_view_callback_or_other_actor():
    from individual_control import IndividualControl
    from test_cued_memory import FixtureChooser
    session = _two_waits()
    control = IndividualControl(session)
    first, second = FixtureChooser([]), FixtureChooser([])
    control.connect(1, first)
    control.connect(2, second)
    del session.people[2].actions.clock._duration_exact
    before = _bytes(session)
    with pytest.raises(ElapsedClockUnavailable, match='clock'):
        control.view(1)
    with pytest.raises(ElapsedClockUnavailable, match='clock'):
        control.choose_all()
    with pytest.raises(ElapsedClockUnavailable, match='clock'):
        session.advance_to(2.)
    assert _bytes(session) == before and first.views == second.views == []


def test_completion_quantization_stays_auditable_from_the_exact_record_not_extra_work():
    origin = 15_000*365*86400.
    clock = _clock(origin, .3)
    residual = clock.completion_rounding_seconds_exact
    deadline = clock.completion_time
    clock.advance_to(origin+.1)
    record = clock.advance_to(deadline)
    assert Fraction(record.end_seconds)-Fraction(record.start_seconds)-record.performed_exact_seconds == residual
    assert sum((p.performed_exact_seconds for p in clock.history), Fraction(0)) == Fraction(.3)


def test_unsupported_action_container_fails_before_creating_an_invalid_active_account():
    from types import SimpleNamespace
    clock = ActionExecution(1)
    before = _bytes(clock)
    candidate = SimpleNamespace(actor=1, key='walk', duration_seconds=1.,
                               choice_ref='synthetic', process_ref='synthetic')
    with pytest.raises(ValueError, match='Action'):
        clock.start(candidate)
    assert _bytes(clock) == before

