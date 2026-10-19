"""Accounting checks only: synthetic durations are not human performance evidence."""
import pytest

from action_execution import Action, ActionExecution


def action(seconds, key="walk", actor=1):
    return Action(actor, key, seconds, "test-choice", "synthetic-test-duration")


def test_crosses_midnight_without_reset_or_allowance():
    clock = ActionExecution(1, 23 * 3600)
    clock.start(action(3 * 3600))
    first = clock.advance_to(24 * 3600)
    assert first.performed_seconds == 3600 and not first.completed
    last = clock.advance_to(26 * 3600)
    assert last.completed and last.total_performed_seconds == 3 * 3600
    clock.start(action(3600, "continue-walking"))
    assert clock.advance_to(27 * 3600).completed


def test_no_daily_ceiling_no_forced_water_or_rest():
    clock = ActionExecution(1)
    # This checks absence of an artificial ceiling, NOT physical feasibility.
    clock.start(action(30 * 3600, "selected-action"))
    assert clock.advance_to(30 * 3600).completed
    assert clock.action is None
    assert clock.advance_to(40 * 3600) is None
    assert len(clock.history) == 1


def test_paused_action_remembers_progress_but_does_no_work():
    clock = ActionExecution(1)
    clock.start(action(10))
    clock.advance_to(3)
    clock.pause()
    assert clock.advance_to(100) is None
    assert clock.performed_seconds == 3
    clock.resume()
    result = clock.advance_to(107)
    assert result.completed and result.performed_seconds == 7


def test_cannot_overlap_actions_or_silently_assign_another_person():
    clock = ActionExecution(1)
    with pytest.raises(ValueError):
        clock.start(action(10, actor=2))
    clock.start(action(10))
    with pytest.raises(RuntimeError):
        clock.start(action(5, "gather"))
    clock.advance_to(4)
    old, performed = clock.abandon()
    assert performed == 4 and clock.now_seconds == 4
    clock.start(action(5, "gather"))
    assert clock.advance_to(9).completed


def test_partitioned_time_has_same_work_and_completion():
    totals = []
    for steps in ([20], [1, 4, 9, 10, 20]):
        clock = ActionExecution(1)
        clock.start(action(10))
        for target in steps:
            while clock.now_seconds < target:
                clock.advance_to(target)
        totals.append((sum(r.performed_seconds for r in clock.history),
                       sum(r.completed for r in clock.history), clock.action, clock.now_seconds))
    assert totals == [(10, 1, None, 20)] * 2


def test_completion_stops_clock_for_next_decision_even_on_large_step():
    clock = ActionExecution(1)
    clock.start(action(5))
    result = clock.advance_to(100)
    assert result.completed and clock.now_seconds == 5
    clock.start(action(2, "different-selected-action"))
    assert clock.advance_to(100).end_seconds == 7


@pytest.mark.parametrize("invalid", [-1, float("inf"), float("nan")])
def test_invalid_time_does_not_mutate(invalid):
    clock = ActionExecution(1, 5)
    clock.start(action(10))
    with pytest.raises(ValueError):
        clock.advance_to(invalid)
    assert clock.now_seconds == 5 and not clock.history
    with pytest.raises(ValueError):
        action(invalid)


def test_no_backwards_clock_or_unreferenced_action():
    clock = ActionExecution(1, 5)
    with pytest.raises(ValueError):
        clock.advance_to(4)
    with pytest.raises(ValueError):
        Action(1, "walk", 10, "", "test")
    with pytest.raises(ValueError):
        action(0)


@pytest.mark.parametrize("start", [2_000_000., 15_000 * 365 * 86400.])
def test_fractional_action_finishes_at_its_represented_absolute_deadline(start):
    clock = ActionExecution(1, start)
    clock.start(action(.3))
    clock.advance_to(start + .1)
    deadline = clock.now_seconds + (clock.action.duration_seconds - clock.performed_seconds)
    assert clock.advance_to(deadline).completed
    assert clock.action is None
    assert sum(r.performed_seconds for r in clock.history) == pytest.approx(.3)
