"""Elapsed action progress, without a daily allowance or a choice policy.

Execution foundation: callers supply an already selected action and its
physical duration. This module does not select work, estimate bodily costs,
grant resources, award knowledge, or claim to implement a mind. Duration must
come from the eventual physical process, not a desired production rate.
"""
from dataclasses import dataclass
from fractions import Fraction
import math


class ElapsedClockUnavailable(RuntimeError):
    """The numerical clock cannot resolve an event; not a bodily restriction."""


def elapsed_deadline(now_seconds, duration_seconds):
    end = now_seconds + duration_seconds
    if not math.isfinite(end) or duration_seconds <= 0 or end <= now_seconds:
        raise ElapsedClockUnavailable(
            "The elapsed clock cannot resolve this positive physical duration; no minimum delay or completed work is invented")
    return end


def _seconds(value, *, positive=False):
    value = float(value)
    if not math.isfinite(value) or value < 0 or (positive and value == 0):
        raise ValueError("Seconds must be finite and nonnegative (duration must be positive)")
    return value


@dataclass(frozen=True)
class Action:
    actor: int
    key: str
    duration_seconds: float
    choice_ref: str
    process_ref: str

    def __post_init__(self):
        if not self.key or not self.choice_ref or not self.process_ref:
            raise ValueError("Action, recorded choice and physical process references are required")
        object.__setattr__(self, "duration_seconds", _seconds(self.duration_seconds, positive=True))


@dataclass(frozen=True)
class Progress:
    action: Action
    start_seconds: float
    end_seconds: float
    performed_seconds: float
    total_performed_seconds: float
    completed: bool
    performed_exact_seconds: Fraction | None = None
    total_performed_exact_seconds: Fraction | None = None


class ActionExecution:
    """One person's sequential action progress on an absolute elapsed clock.

No default task is selected when idle or when an action completes. An action
can span midnight, pause, resume or be abandoned. Idle elapsed time is not
sleep, rest or learning; those require their own represented processes.
"""

    def __init__(self, actor, now_seconds=0):
        self.actor = actor
        self.now_seconds = _seconds(now_seconds)
        self.action = None
        self.performed_seconds = 0.
        self.paused = False
        self.history = []
        self._clear_account()

    _ACCOUNT_FIELDS = ('_action_account_version', '_committed_now_exact',
        '_account_action', '_account_action_signature', '_duration_exact',
        '_performed_exact', '_running_origin_exact', '_running_base_exact',
        '_completion_at', '_completion_rounding_exact')

    @staticmethod
    def _signature(action):
        return (action.actor, action.key, action.duration_seconds,
                action.choice_ref, action.process_ref)

    @staticmethod
    def _unavailable():
        raise ElapsedClockUnavailable(
            'The elapsed clock account is missing or changed; an active older '
            'checkpoint needs explicit trusted migration, not reconstructed work')

    @staticmethod
    def _deadline(origin, remaining):
        """Round the represented exact sum once; never invent a clock pulse."""
        exact_end = origin + remaining
        try:
            end = float(exact_end)
        except OverflowError as exc:
            raise ElapsedClockUnavailable('The elapsed clock cannot resolve this positive physical duration') from exc
        if not math.isfinite(end) or remaining <= 0 or end <= float(origin):
            raise ElapsedClockUnavailable(
                'The elapsed clock cannot resolve this positive physical duration; '
                'no minimum delay or completed work is invented')
        return end, Fraction(end)-exact_end

    def _clear_account(self):
        self._action_account_version = 1
        self._committed_now_exact = Fraction(self.now_seconds)
        self._account_action, self._account_action_signature = None, None
        self._duration_exact, self._performed_exact = Fraction(0), Fraction(0)
        self._running_origin_exact, self._running_base_exact = None, Fraction(0)
        self._completion_at, self._completion_rounding_exact = None, None

    def check_state(self):
        """Pure consistency check; no active history is inferred from floats.

        An old idle clock has no uncertain work to reconstruct and remains
        usable. An old active/paused clock without this exact account cannot
        be silently declared equivalent to a newly represented trajectory.
        """
        now = _seconds(self.now_seconds)
        performed = _seconds(self.performed_seconds)
        if type(self.paused) is not bool:
            self._unavailable()
        present = tuple(hasattr(self, name) for name in self._ACCOUNT_FIELDS)
        if not any(present):
            if self.action is None and performed == 0 and not self.paused:
                return
            self._unavailable()
        if not all(present) or self._action_account_version != 1:
            self._unavailable()
        if (type(self._committed_now_exact) is not Fraction
                or self._committed_now_exact != Fraction(now)
                or type(self._duration_exact) is not Fraction
                or type(self._performed_exact) is not Fraction
                or type(self._running_base_exact) is not Fraction):
            self._unavailable()
        if self.action is None:
            if (performed != 0 or self.paused or self._account_action is not None
                    or self._account_action_signature is not None
                    or self._duration_exact != 0 or self._performed_exact != 0
                    or self._running_origin_exact is not None or self._running_base_exact != 0
                    or self._completion_at is not None or self._completion_rounding_exact is not None):
                self._unavailable()
            return
        if (not isinstance(self.action, Action) or self.action.actor != self.actor
                or self._account_action is not self.action
                or self._account_action_signature != self._signature(self.action)
                or self._duration_exact != Fraction(self.action.duration_seconds)
                or not 0 <= self._performed_exact < self._duration_exact
                or performed != float(self._performed_exact)):
            self._unavailable()
        if self.paused:
            if (self._running_origin_exact is not None
                    or self._running_base_exact != self._performed_exact
                    or self._completion_at is not None or self._completion_rounding_exact is not None):
                self._unavailable()
            return
        if (type(self._running_origin_exact) is not Fraction
                or not 0 <= self._running_base_exact <= self._performed_exact
                or self._running_origin_exact > Fraction(now)
                or self._performed_exact != self._running_base_exact + Fraction(now)-self._running_origin_exact):
            self._unavailable()
        deadline, residual = self._deadline(
            self._running_origin_exact, self._duration_exact-self._running_base_exact)
        if (self._completion_at != deadline or self._completion_rounding_exact != residual
                or type(self._completion_rounding_exact) is not Fraction or now >= deadline):
            self._unavailable()

    @property
    def performed_exact_seconds(self):
        self.check_state()
        return Fraction(0) if self.action is None else self._performed_exact

    @property
    def completion_rounding_seconds_exact(self):
        """Backend timestamp quantization, not extra physical work or a delay.

        The finite float session clock retains its nearest-rounded endpoint.
        Its difference from exact start+requested work is explicit here; this
        account is exact for represented inputs, not exact-real physics.
        """
        self.check_state()
        return None if self.action is None or self.paused else self._completion_rounding_exact

    def check_start(self, action):
        self.check_state()
        if not isinstance(action, Action):
            raise ValueError('An explicitly represented Action is required')
        if action.actor != self.actor:
            raise ValueError("This action belongs to a different person")
        if self.action is not None:
            raise RuntimeError("Finish or explicitly abandon the current action first")
        self._deadline(Fraction(self.now_seconds), Fraction(action.duration_seconds))

    def start(self, action):
        self.check_start(action)
        origin, duration = Fraction(self.now_seconds), Fraction(action.duration_seconds)
        deadline, rounding = self._deadline(origin, duration)
        self._clear_account()
        self.action = action
        self.performed_seconds = 0.
        self.paused = False
        self._account_action, self._account_action_signature = action, self._signature(action)
        self._duration_exact, self._running_origin_exact = duration, origin
        self._completion_at, self._completion_rounding_exact = deadline, rounding

    def pause(self):
        self.check_state()
        if self.action is None or self.paused:
            raise RuntimeError("No running action to pause")
        self.paused = True
        self._running_origin_exact = None
        self._running_base_exact = self._performed_exact
        self._completion_at, self._completion_rounding_exact = None, None

    def check_resume(self):
        self.check_state()
        if self.action is None or not self.paused:
            raise RuntimeError("No paused action to resume")
        self._deadline(Fraction(self.now_seconds), self._duration_exact-self._performed_exact)

    def resume(self):
        self.check_resume()
        origin = Fraction(self.now_seconds)
        deadline, rounding = self._deadline(origin, self._duration_exact-self._performed_exact)
        self.paused = False
        self._running_origin_exact, self._running_base_exact = origin, self._performed_exact
        self._completion_at, self._completion_rounding_exact = deadline, rounding

    @property
    def completion_time(self):
        self.check_state()
        if self.action is None or self.paused:
            return None
        return self._completion_at

    def abandon(self):
        self.check_state()
        if self.action is None:
            raise RuntimeError("No action to abandon")
        result = (self.action, self.performed_seconds)
        self.action = None
        self.performed_seconds = 0.
        self.paused = False
        self._clear_account()
        return result  # no refund of elapsed time or automatic material return

    def preview_progress(self, target_seconds):
        """Pure prospective record for joint preflight; no observer event.

        A running epoch ends only at its canonical completion deadline or an
        explicit pause/abandon. Observer cuts never replace its origin.
        """
        target = _seconds(target_seconds)
        self.check_state()
        if target < self.now_seconds:
            raise ValueError('Time cannot move backwards')
        if self.action is None or self.paused or target == self.now_seconds:
            return None
        completed = target >= self._completion_at
        end = self._completion_at if completed else target
        total = (self._duration_exact if completed else self._running_base_exact
                 + Fraction(end)-self._running_origin_exact)
        spent = total-self._performed_exact
        return Progress(self.action, self.now_seconds, end, float(spent), float(total),
                        completed, spent, total)

    def advance_to(self, target_seconds):
        """Return only performed work; never invent a follow-on activity.

        Stop the clock at completion so the caller can ask the person again
        before advancing further. Completion is an event, not a grant of output.
        The eventual world process must separately enforce inputs, intermediate
        effects and bodily consequences.
        """
        target = _seconds(target_seconds)
        record = self.preview_progress(target)
        if record is None:
            self.now_seconds = target
            if self.action is None:
                self._clear_account()
            else:
                self._committed_now_exact = Fraction(target)
            return None
        self.history.append(record)
        self.performed_seconds = record.total_performed_seconds
        self._performed_exact = record.total_performed_exact_seconds
        self.now_seconds = record.end_seconds
        self._committed_now_exact = Fraction(self.now_seconds)
        if record.completed:
            self.action = None
            self.performed_seconds = 0.
            self.paused = False
            self._clear_account()
        return record
