"""Private felt hunger: an attended window over the person's own energy body.

Built by Claude (Oct 19-20, 2026) for the Living World sim mind-loop v1.
Modelled on load_sensation.py: one selected window, elapsed time, noisy signal,
no automatic sampling, no task selection, no number the person can read as
kilocalories.

Evidence boundary. Human studies of subjective hunger (visual-analogue scales)
show hunger falls after a meal and rises with time since eating, and that both
gastric content and energy deficit predict it (see the research record in the
packet section for this build). The direction of effect is SOURCED; the linear
form and every coefficient below are ASSUMPTION, supplied by the caller and
tagged in the ledger. This is not appetite, satiety hormones, taste, nausea,
mood or a drive to act.
"""
import copy
from dataclasses import dataclass
import math

from action_execution import elapsed_deadline
from personal_experience import _encode, _reference, _time
from sim_rng import Stream


class HungerSenseUnavailable(RuntimeError):
    pass


class HungerSenseBusy(RuntimeError):
    pass


def _finite(value):
    value = float(value)
    if not math.isfinite(value):
        raise ValueError('A finite sensory-model value is required')
    return value


@dataclass(frozen=True)
class HungerSenseProfile:
    baseline_units: float
    units_per_kcal_deficit: float      # rise in felt hunger per kcal the store is below reference
    units_per_kcal_in_gut: float       # fall in felt hunger per kcal still in the gut (fullness)
    reference_store_kcal: float        # store at which deficit is zero
    noise_units_sqrt_seconds: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        for name in ('baseline_units', 'units_per_kcal_deficit', 'units_per_kcal_in_gut',
                     'reference_store_kcal', 'noise_units_sqrt_seconds'):
            object.__setattr__(self, name, _finite(getattr(self, name)))
        if self.units_per_kcal_deficit < 0 or self.units_per_kcal_in_gut < 0 or self.noise_units_sqrt_seconds < 0:
            raise ValueError('Hunger gains and noise cannot be negative')
        if self.reference_store_kcal <= 0:
            raise ValueError('A positive reference store is required')
        _reference(self.source_ref)
        _reference(self.applicability)

    def drive(self, snapshot):
        deficit = max(0., self.reference_store_kcal - snapshot.store_kcal)
        value = (self.baseline_units + self.units_per_kcal_deficit * deficit
                 - self.units_per_kcal_in_gut * snapshot.gut_kcal)
        if not math.isfinite(value):
            raise HungerSenseUnavailable('Hunger signal exceeds this numerical model; no clipping is fabricated')
        return value


@dataclass
class PendingHungerSense:
    request_ref: str
    started_at: float
    ready_at: float
    noise_mean: float


@dataclass(frozen=True)
class HungerSenseEvent:
    request_ref: str
    started_at: float
    end_at: float
    completed: bool
    content_json: str

    @property
    def content(self):
        import json
        return json.loads(self.content_json)


class HungerSense:
    def __init__(self, person, *, profile, run_seed, now_seconds):
        if type(person) is not int or type(run_seed) is not int or type(profile) is not HungerSenseProfile:
            raise ValueError('Supply a private owner, run seed and explicit hunger profile')
        self.person, self.profile, self.now_seconds = person, profile, _time(now_seconds)
        self.rng = Stream(run_seed, f'individual:{person}:hunger-sense')
        self.pending, self.history, self._requests = None, [], set()

    def check_sample(self, *, duration_seconds, request_ref):
        _reference(request_ref)
        if self.pending is not None:
            raise HungerSenseBusy('Finish or explicitly cancel this attended hunger window first')
        if request_ref in self._requests:
            raise ValueError('A new attended window needs a new request reference')
        duration = _finite(duration_seconds)
        if duration <= 0:
            raise ValueError('Supply a positive attention window')
        ready = elapsed_deadline(self.now_seconds, duration)
        preview = copy.deepcopy(self.rng)
        noise = 0.
        if self.profile.noise_units_sqrt_seconds:
            scale = self.profile.noise_units_sqrt_seconds / math.sqrt(ready - self.now_seconds)
            noise = scale * preview.gauss(0., 1.)
            if not math.isfinite(scale) or scale == 0 or not math.isfinite(noise):
                raise HungerSenseUnavailable('Sensory noise is outside representable units')
        return PendingHungerSense(request_ref, self.now_seconds, ready, noise), preview

    def request_sample(self, **kwargs):
        pending, preview = self.check_sample(**kwargs)
        self.pending, self.rng = pending, preview
        self._requests.add(pending.request_ref)
        return pending

    def check_interval(self, end_seconds):
        end = _time(end_seconds)
        if end < self.now_seconds:
            raise ValueError('Sensory time cannot move backwards')
        if self.pending is not None and end > self.pending.ready_at:
            raise ValueError("Stop at the attended window's actual event boundary")
        return end

    def _event(self, end, snapshot):
        pending = self.pending
        reading = self.profile.drive(snapshot) + pending.noise_mean
        return HungerSenseEvent(pending.request_ref, pending.started_at, end, True,
            _encode({'sensation': 'hunger', 'reading': reading, 'request_ref': pending.request_ref}))

    def preview_completion(self, end_seconds, snapshot):
        end = self.check_interval(end_seconds)
        if self.pending is None or end < self.pending.ready_at:
            return None
        return self._event(end, snapshot)

    def advance_to(self, end_seconds, snapshot):
        end = self.check_interval(end_seconds)
        pending = self.pending
        self.now_seconds = end
        if pending is None or end < pending.ready_at:
            return None
        event = self._event(end, snapshot)
        self.history.append(event)
        self.pending = None
        return event

    def cancel(self, *, source_ref):
        _reference(source_ref)
        if self.pending is None:
            raise HungerSenseBusy('There is no attended hunger window to cancel')
        pending, self.pending = self.pending, None
        event = HungerSenseEvent(pending.request_ref, pending.started_at, self.now_seconds, False,
                                 _encode({'interrupted_by': source_ref}))
        self.history.append(event)
        return event

    def audit_state(self):
        return dict(pending=None if self.pending is None else self.pending.request_ref,
                    events=len(self.history), now_seconds=self.now_seconds)
