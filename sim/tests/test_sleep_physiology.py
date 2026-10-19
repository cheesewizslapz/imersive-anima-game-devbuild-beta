"""Conditional physiological dynamics, never a prescribed sleep/work schedule."""
import math
import pickle

import pytest

from embodied_actions import ConsciousInputUnavailable, MotorUnavailable
from sleep_physiology import SleepHomeostat, SleepKinetics, adult_laboratory_reference
from test_embodied_actions import scene, person, collect


def body(now=0., sleeping=False, initial=.2):
    return SleepHomeostat(kinetics=adult_laboratory_reference(), initial_s=initial,
                          sleeping=sleeping, now_seconds=now)


def test_reference_equations_are_conditional_on_actual_wake_and_sleep():
    awake, asleep = body(), body(sleeping=True)
    assert awake.advance_to(18.2 * 3600) == pytest.approx(1 - .8 / math.e)
    assert asleep.advance_to(4.2 * 3600) == pytest.approx(.2 / math.e)
    assert awake.sleeping is False and asleep.sleeping is True


def test_partitioned_steps_have_same_physiological_result():
    direct, split = body(), body()
    direct.advance_to(3 * 3600)
    for t in (1, 7, 100, 1200, 3 * 3600):
        split.advance_to(t)
    assert split.s == pytest.approx(direct.s)


def test_no_midnight_reset_no_work_quota_and_no_automatic_bedtime():
    state = body(now=23 * 3600)
    state.advance_to(72 * 3600)
    assert state.s > .2 and state.sleeping is False and state.state_events == []


def test_actual_sleep_change_accounts_for_prior_waking_interval_without_rewriting_it():
    state = body()
    state.set_actual_sleep(True, at_seconds=10 * 3600, source_ref="fixture-physiological-event")
    onset = 1 - .8 * math.exp(-10 / 18.2)
    assert state.s == pytest.approx(onset)
    assert state.advance_to(12 * 3600) == pytest.approx(onset * math.exp(-2 / 4.2))


def test_pressure_changes_even_without_work_and_wait_is_not_sleep():
    world, _ = scene()
    actor = person(world)
    state = body()
    world.attach_sleep_process(1, state)
    world.start_wait(1, duration_seconds=3600, choice_ref="chosen-wait")
    world.advance_to(3600)
    assert state.s > .2 and not state.sleeping
    assert actor.inventory == {} and state.state_events == []


def test_actual_sleep_interrupts_motor_work_and_waking_does_not_choose_resume():
    world, source = scene()
    actor = person(world)
    state = body()
    world.attach_sleep_process(1, state)
    collect(world, duration=10)
    world.advance_to(2)
    world.set_actual_sleep(1, True, source_ref="fixture-sleep-onset")
    assert actor.actions.clock.paused
    onset_s = state.s
    world.advance_to(3602)
    assert state.s < onset_s
    assert actor.inventory["test-plants"] == 2 and source.quantity == 8
    with pytest.raises(MotorUnavailable):
        world.resume(1)
    world.set_actual_sleep(1, False, source_ref="fixture-wake-event")
    assert actor.actions.clock.paused
    world.resume(1)  # explicit resumed action, not an automatic bodily assignment
    assert world.advance_to(4000) == 3610
    assert actor.inventory["test-plants"] == 10


def test_body_clock_and_individuality_are_checked_before_work():
    world, source = scene()
    person(world)
    person(world, 2)
    first = body()
    world.attach_sleep_process(1, first)
    with pytest.raises(ValueError, match="shared"):
        world.attach_sleep_process(2, first)
    collect(world)
    first.advance_to(1)  # out-of-band physiological mutation must not become free recovery/work
    with pytest.raises(RuntimeError, match="Bodily and world clocks"):
        world.advance_to(5)
    assert source.quantity == 10


def test_save_resume_preserves_pressure_actual_state_and_event_history():
    first = body()
    first.set_actual_sleep(True, at_seconds=3600, source_ref="fixture-sleep-event")
    second = pickle.loads(pickle.dumps(first))
    assert second.advance_to(7200) == first.advance_to(7200)
    assert second.state_events == first.state_events and second.sleeping


def test_unconscious_body_is_not_asked_for_awake_choices_or_granted_unheard_reports():
    from individual_control import IndividualControl
    world, _ = scene()
    actor = person(world)
    state = body(sleeping=True)
    world.attach_sleep_process(1, state)
    control = IndividualControl(world)
    class NoAwakeChoice:
        def choose(self, view):
            pytest.fail("An asleep body was asked to supply an awake action")
    control.connect(1, NoAwakeChoice())
    assert control.choose_all() == {1: None}
    assert control.advance_to(3600) == 3600
    assert state.s < .2 and actor.inventory == {}
    with pytest.raises(ConsciousInputUnavailable):
        world.receive_report(1, speaker=2, reference="unheard", communication_ref="fixture", spoken_at=3600,
                             content={"claim": "secret information"})
    with pytest.raises(ConsciousInputUnavailable):
        world.receive_observation(1, reference="unseen", source_ref="fixture", source_at=3600, content={})
    assert actor.actions.experiences.records == ()


def test_awake_receipt_uses_actual_current_time_and_does_not_copy_true_speaker_identity():
    world, _ = scene()
    actor = person(world)
    world.advance_to(5)
    heard = world.receive_report(1, speaker=2, reference="heard", communication_ref="fixture", spoken_at=4,
                                 content={"claim": "hello"})
    assert heard.received_at == 5 and heard.speaker == 2 and heard.believed_speaker is None
    with pytest.raises(ValueError, match="future"):
        world.receive_observation(1, reference="future", source_ref="fixture", source_at=6, content={})
    assert len(actor.actions.experiences.records) == 1


@pytest.mark.parametrize("bad", [-1., float("inf"), float("nan")])
def test_invalid_time_or_initial_state_does_not_advance_body(bad):
    state = body()
    with pytest.raises(ValueError):
        state.advance_to(bad)
    assert state.now_seconds == 0 and state.s == .2
    with pytest.raises(ValueError):
        body(initial=bad)


def test_profile_is_explicit_and_normalization_is_not_a_work_limit():
    with pytest.raises(ValueError):
        SleepKinetics(0, 1, "fixture", "fixture")
    with pytest.raises(ValueError):
        body(initial=1.1)
    state = body(initial=1.)
    state.advance_to(30 * 24 * 3600)
    assert state.sleeping is False and state.s == 1.
