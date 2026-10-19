"""Opt-in fallible comparison of current load signal and actual recollection.

A scoped single-stage candidate, NOT a human chooser, feeling, or motivation.
No activity is selected, and no lab-fitted coefficients are installed. Linear
signal difference -> drift is an explicit uncalibrated engineering variant.
See research packet section 49 for applicability and missing mechanisms.
"""
from dataclasses import asdict, dataclass
from fractions import Fraction
import json
import math

from action_execution import elapsed_deadline
from diffusion_passage import PassageUnavailable, preview_passage
from personal_experience import _encode, _reference, _time
from sim_rng import Stream
from working_memory import load_representation, load_working_recollection


@dataclass(frozen=True)
class ComparisonProfile:
    drift_per_signal_second: float
    noise_per_sqrt_second: float
    boundary: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        for name in ('drift_per_signal_second', 'noise_per_sqrt_second', 'boundary'):
            value = getattr(self, name)
            if type(value) not in (int, float) or not math.isfinite(value):
                raise ValueError('Explicit finite comparison profile required')
            if value < 0. or (name != 'drift_per_signal_second' and value == 0.):
                raise ValueError('Nonnegative gain and positive noise/boundary required')
            object.__setattr__(self, name, float(value))
        _reference(self.source_ref)
        _reference(self.applicability)


@dataclass(frozen=True)
class PendingComparison:
    request_ref: str
    started_at: float
    ready_at: float
    upper_boundary: bool
    evidence: tuple


@dataclass(frozen=True)
class ComparisonEvent:
    request_ref: str
    started_at: float
    end_at: float
    completed: bool
    content_json: str

    @property
    def content(self):
        return json.loads(self.content_json)


def _remembered_scalar(view, reference):
    matches = [m for m in view.messages if m.reference == reference]
    if len(matches) != 1 or matches[0].kind != 'recollection':
        raise ValueError('Comparison needs an actual current private recollection')
    content = matches[0].content
    if type(content) is not dict:
        raise ValueError('Unsupported recalled representation')
    if 'working_representation' in content:
        representation = load_working_recollection(matches[0])
        value = representation.values[0] if representation is not None else None
    elif (set(content) == {'recalled', 'impression', 'request_ref'}
          and content['recalled'] is True and type(content['impression']) is dict
          and set(content['impression']) == {'load-impression'}):
        value = content['impression']['load-impression']
    else:
        raise ValueError('Only an actually recalled scalar load impression is supported')
    if type(value) not in (int, float) or not math.isfinite(value):
        raise ValueError('Missing/failed recall is not a zero impression')
    return value


class PerceptualComparison:
    """Separately owned, explicitly selected elapsed cognitive operation.

Inputs are copied current messages, never physical truth or an old audit.
Selected operands are held only through the pending operation, whose result
is not delivered before completion. A wrong recollection is not corrected.
Cancellation supplies no judgment; sleep interrupts without restarting it.
"""
    def __init__(self, person, *, profile, run_seed, now_seconds):
        if type(person) is not int or type(run_seed) is not int or type(profile) is not ComparisonProfile:
            raise ValueError('Supply individual ownership, run seed and explicit comparison profile')
        self.person, self.profile, self.now_seconds = person, profile, _time(now_seconds)
        self.rng = Stream(run_seed, f'individual:{person}:perceptual-comparison')
        self.pending, self.history, self._requests = None, [], set()

    def check_comparison(self, view, *, current_ref, remembered_ref, request_ref):
        from individual_control import MindView
        if type(view) is not MindView or view.person != self.person:
            raise ValueError('Only this individual current private input is available')
        _reference(request_ref)
        if self.pending is not None:
            raise PassageUnavailable('Finish or explicitly cancel the pending comparison')
        if request_ref in self._requests:
            raise ValueError('Each comparison requires a new request reference')
        current = load_representation(view, current_ref).values[0]
        remembered = _remembered_scalar(view, remembered_ref)
        try:
            exact_drift = (Fraction(current)-Fraction(remembered))*Fraction(self.profile.drift_per_signal_second)
            drift = float(exact_drift)
        except OverflowError as exc:
            raise PassageUnavailable('Signal contrast is not representable') from exc
        if not math.isfinite(drift) or (exact_drift and drift == 0.):
            raise PassageUnavailable('Signal contrast is not representable')
        sample, preview = preview_passage(self.rng, drift=drift,
            noise_sd=self.profile.noise_per_sqrt_second, bound=self.profile.boundary)
        ready = elapsed_deadline(self.now_seconds, sample.seconds)
        return PendingComparison(request_ref, self.now_seconds, ready, sample.upper_boundary,
                                 (current_ref, remembered_ref)), preview

    def request_comparison(self, view, **kwargs):
        pending, preview = self.check_comparison(view, **kwargs)
        self.pending, self.rng = pending, preview
        self._requests.add(pending.request_ref)
        return pending

    def check_interval(self, end_seconds):
        end = _time(end_seconds)
        if end < self.now_seconds:
            raise ValueError('Comparison time cannot move backwards')
        if self.pending is not None and end > self.pending.ready_at:
            raise ValueError('Stop at the comparison completion boundary')
        return end

    def preview_completion(self, end_seconds):
        """Pure backend output preflight, never an early personal judgment.

        Session recording must validate the prospective private event before
        committing elapsed physical/cognitive state. No stream is sampled and
        the result remains backend state until its actual completion time.
        """
        end = self.check_interval(end_seconds)
        pending = self.pending
        if pending is None or end < pending.ready_at:
            return None
        return ComparisonEvent(pending.request_ref, pending.started_at, end, True,
            _encode({'judgment': 'current_signal_greater' if pending.upper_boundary else 'current_signal_less',
                     'request_ref': pending.request_ref}))

    def advance_to(self, end_seconds):
        event = self.preview_completion(end_seconds)
        self.now_seconds = _time(end_seconds)
        if event is None:
            return None
        self.history.append(event)
        self.pending = None
        return event

    def cancel(self, *, source_ref):
        _reference(source_ref)
        if self.pending is None:
            raise ValueError('No comparison to cancel')
        pending = self.pending
        event = ComparisonEvent(pending.request_ref, pending.started_at, self.now_seconds, False,
                                _encode({'cancelled': True, 'request_ref': pending.request_ref}))
        self.history.append(event)
        self.pending = None
        return event

    def audit_state(self):
        """Backend diagnostic only, not a personal memory/readout channel."""
        return dict(person=self.person, now_seconds=self.now_seconds,
                    pending=asdict(self.pending) if self.pending else None,
                    history=[asdict(e) for e in self.history])
