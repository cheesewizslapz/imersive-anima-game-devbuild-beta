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
    comfortable_gut_kcal: float = float('inf')   # gut content above which stretch discomfort is felt
    units_per_kcal_over_full: float = 0.         # felt discomfort per kcal above that (0 = no fullness sense, v1)
    units_per_kcal_recent: float = 0.            # hunger lowered per kcal recently absorbed (post-absorptive satiety)
    scale_min: float = float('-inf')             # instrument range: a VAS runs 0..100 mm; v1 synthetic profiles are unbounded
    scale_max: float = float('inf')
    tiredness_units_per_s: float = 0.            # felt tiredness per unit of Process S (0 = no tiredness sense)
    craving_units: float = 0.                    # felt social craving per mm of the social state (1 = as is; 0 = no sense)
    thirst_base_mm: float = 0.                   # felt thirst with no deficit and no recent drink (0 = no thirst sense)
    thirst_mm_per_percent_body_water: float = 0. # rise per 1 % of body water missing
    thirst_relief_mm_per_kg: float = 0.          # fall per kg drunk recently (fades with the water body's recent half-time)

    def __post_init__(self):
        for name in ('baseline_units', 'units_per_kcal_deficit', 'units_per_kcal_in_gut',
                     'reference_store_kcal', 'noise_units_sqrt_seconds'):
            object.__setattr__(self, name, _finite(getattr(self, name)))
        if self.units_per_kcal_deficit < 0 or self.units_per_kcal_in_gut < 0 or self.noise_units_sqrt_seconds < 0:
            raise ValueError('Hunger gains and noise cannot be negative')
        if self.reference_store_kcal <= 0:
            raise ValueError('A positive reference store is required')
        if float(self.comfortable_gut_kcal) <= 0 or _finite(self.units_per_kcal_over_full) < 0:
            raise ValueError('Fullness needs a positive comfortable gut load and a nonnegative gain')
        object.__setattr__(self, 'comfortable_gut_kcal', float(self.comfortable_gut_kcal))
        if _finite(self.units_per_kcal_recent) < 0:
            raise ValueError('Recent-energy satiety gain cannot be negative')
        if _finite(self.craving_units) < 0:
            raise ValueError('Craving gain cannot be negative')
        for name in ('thirst_base_mm', 'thirst_mm_per_percent_body_water', 'thirst_relief_mm_per_kg'):
            if _finite(getattr(self, name)) < 0:
                raise ValueError('Thirst gains cannot be negative')
        if _finite(self.tiredness_units_per_s) < 0:
            raise ValueError('Tiredness gain cannot be negative')
        if not float(self.scale_min) < float(self.scale_max):
            raise ValueError('The instrument range must be ordered')
        object.__setattr__(self, 'scale_min', float(self.scale_min))
        object.__setattr__(self, 'scale_max', float(self.scale_max))
        _reference(self.source_ref)
        _reference(self.applicability)

    def drive(self, snapshot):
        deficit = max(0., self.reference_store_kcal - snapshot.store_kcal)
        value = (self.baseline_units + self.units_per_kcal_deficit * deficit
                 - self.units_per_kcal_in_gut * snapshot.gut_kcal
                 - self.units_per_kcal_recent * getattr(snapshot, 'recent_kcal', 0.))
        if not math.isfinite(value):
            raise HungerSenseUnavailable('Hunger signal exceeds this numerical model; no clipping is fabricated')
        # The scale's own range (0 = not hungry at all on a VAS), not a numerical clip:
        # below the floor there is no 'negative hunger' to feel.
        return min(max(value, self.profile_min()), self.profile_max())

    def profile_min(self):
        return self.scale_min

    def profile_max(self):
        return self.scale_max

    def tiredness(self, snapshot):
        """Felt tiredness from Process S. Direction: S is the homeostatic sleep-pressure
        variable of the two-process model (Borbely & Achermann 1999); the linear
        map to a 0-100 feeling is ASSUMPTION."""
        value = self.tiredness_units_per_s * getattr(snapshot, 'sleep_pressure', 0.)
        if not math.isfinite(value):
            raise HungerSenseUnavailable('Tiredness signal exceeds this numerical model')
        return min(max(value, self.scale_min), self.scale_max)

    def discomfort(self, snapshot):
        """Stomach-stretch discomfort above a comfortable load. Direction SOURCED
        (fullness VAS rises with gastric content: Sturm 2004); form and gain ASSUMPTION.
        Energy in the gut stands in for volume, which is crude for dense foods."""
        over = max(0., snapshot.gut_kcal - self.comfortable_gut_kcal)
        value = self.units_per_kcal_over_full * over
        if not math.isfinite(value):
            raise HungerSenseUnavailable('Fullness signal exceeds this numerical model; no clipping is fabricated')
        return value


@dataclass
class PendingHungerSense:
    request_ref: str
    started_at: float
    ready_at: float
    noise_mean: float
    fullness_noise: float = 0.
    tiredness_noise: float = 0.
    craving_noise: float = 0.
    thirst_noise: float = 0.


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
        noise = fullness_noise = tiredness_noise = craving_noise = thirst_noise = 0.
        if self.profile.noise_units_sqrt_seconds:
            scale = self.profile.noise_units_sqrt_seconds / math.sqrt(ready - self.now_seconds)
            noise = scale * preview.gauss(0., 1.)
            if not math.isfinite(scale) or scale == 0 or not math.isfinite(noise):
                raise HungerSenseUnavailable('Sensory noise is outside representable units')
            if self.profile.units_per_kcal_over_full:
                fullness_noise = scale * preview.gauss(0., 1.)
            if self.profile.tiredness_units_per_s:
                tiredness_noise = scale * preview.gauss(0., 1.)
            if self.profile.craving_units:
                craving_noise = scale * preview.gauss(0., 1.)
            if self.profile.thirst_base_mm or self.profile.thirst_mm_per_percent_body_water:
                thirst_noise = scale * preview.gauss(0., 1.)
        return PendingHungerSense(request_ref, self.now_seconds, ready, noise, fullness_noise, tiredness_noise,
                                  craving_noise, thirst_noise), preview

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
        # The scale's range applies to what is finally felt, noise included: a VAS
        # cannot read below 0 or above 100 mm, and there is no negative discomfort
        # (mind-loop v1, Claude: before this the noise was added after the clip and
        # a 'relief' of -36 mm discomfort could be felt and learned from).
        lo, hi = self.profile.scale_min, self.profile.scale_max
        reading = min(max(self.profile.drive(snapshot) + pending.noise_mean, lo), hi)
        content = {'sensation': 'hunger', 'reading': reading, 'request_ref': pending.request_ref}
        if self.profile.units_per_kcal_over_full:
            content['discomfort'] = min(max(self.profile.discomfort(snapshot) + pending.fullness_noise, max(lo, 0.)), hi)
        if self.profile.tiredness_units_per_s:
            content['tiredness'] = min(max(self.profile.tiredness(snapshot) + pending.tiredness_noise, lo), hi)
        if self.profile.craving_units:
            craving = self.profile.craving_units * float(getattr(snapshot, 'social_craving', 0.))
            content['craving'] = min(max(craving + pending.craving_noise, lo), hi)
        if self.profile.thirst_base_mm or self.profile.thirst_mm_per_percent_body_water:
            water = getattr(snapshot, 'water', None)
            if water is not None:
                # Direction SOURCED (thirst rises with body water deficit and falls within minutes of
                # drinking: Adams 2020, Rolls 1980); the linear form and gains are ESTIMATE/ASSUMPTION.
                percent = 100. * float(water.deficit_kg) / float(water.body_water_kg)
                thirst = (self.profile.thirst_base_mm + self.profile.thirst_mm_per_percent_body_water * percent
                          - self.profile.thirst_relief_mm_per_kg * float(water.recent_drink_kg))
                content['thirst'] = min(max(thirst + pending.thirst_noise, lo), hi)
        return HungerSenseEvent(pending.request_ref, pending.started_at, end, True, _encode(content))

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
