"""Opt-in carried-load signal candidate, not complete human proprioception.

Mechanical load contribution + explicitly profiled linear noisy integration.
The diffusion family supplies mathematics, not universal biological numbers:
Bogacz et al. 2006, DOI 10.1037/0033-295X.113.4.700. No decision threshold,
task policy or human weight-discrimination coefficient is imported.
"""
import copy
from dataclasses import asdict, dataclass
from fractions import Fraction
import math

from action_execution import elapsed_deadline
from personal_experience import _encode, _reference, _time
from sim_rng import Stream


class SensationUnavailable(RuntimeError):
    pass


class SensationBusy(RuntimeError):
    pass


def finite(value):
    value = float(value)
    if not math.isfinite(value):
        raise ValueError("A finite sensory-model value is required")
    return value


@dataclass(frozen=True)
class LoadSignalPhysics:
    gravity_m_s2: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        object.__setattr__(self, "gravity_m_s2", finite(self.gravity_m_s2))
        if self.gravity_m_s2 <= 0:
            raise ValueError("Supply positive gravity for this world")
        _reference(self.source_ref)
        _reference(self.applicability)


@dataclass(frozen=True)
class LoadSenseProfile:
    supported_fraction: float
    signal_units_per_newton: float
    baseline_units: float
    noise_units_sqrt_seconds: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        for name in ("supported_fraction", "signal_units_per_newton",
                     "baseline_units", "noise_units_sqrt_seconds"):
            object.__setattr__(self, name, finite(getattr(self, name)))
        if not 0 <= self.supported_fraction <= 1:
            raise ValueError("Supply a supported fraction in [0,1]")
        if self.signal_units_per_newton < 0 or self.noise_units_sqrt_seconds < 0:
            raise ValueError("Sensory gain and noise cannot be negative")
        _reference(self.source_ref)
        _reference(self.applicability)

    def drive(self, supported_force_newtons):
        value = self.baseline_units + self.signal_units_per_newton * supported_force_newtons
        if not math.isfinite(value):
            raise SensationUnavailable("Load signal exceeds this numerical model; no clipped perception is fabricated")
        return value


@dataclass
class PendingLoadSense:
    request_ref: str
    started_at: float
    ready_at: float
    max_load_kg: float
    noise_mean: float
    last_load_kg: float
    mass_time: Fraction = Fraction(0)


@dataclass(frozen=True)
class LoadSenseEvent:
    request_ref: str
    started_at: float
    end_at: float
    completed: bool
    content_json: str

    @property
    def content(self):
        import json
        return json.loads(self.content_json)


class LoadSense:
    """One private attended window; no automatic sampling or task selection.

Actual carried-load endpoints, or an explicit backend physical mass-time
integral, enter this adapter. Their integral supplies a noisy, unclassified signal. It is not
mass knowledge, food identification, fullness, fatigue or belief updating.
"""

    def __init__(self, person, *, physics, profile, run_seed, now_seconds):
        if (type(person) is not int or type(run_seed) is not int or not isinstance(profile, LoadSenseProfile)
                or not isinstance(physics, LoadSignalPhysics)):
            raise ValueError("Supply a private owner, run seed and explicit sensory profile")
        self.person, self.profile, self.now_seconds = person, profile, _time(now_seconds)
        self.physics = physics
        self.rng = Stream(run_seed, f"individual:{person}:load-sense")
        self.pending, self.history, self._requests = None, [], set()

    def _drive(self, load_kg):
        return self.profile.drive(self.physics.gravity_m_s2*self.profile.supported_fraction*load_kg)

    def check_sample(self, *, duration_seconds, request_ref, max_load_kg, initial_load_kg):
        _reference(request_ref)
        if self.pending is not None:
            raise SensationBusy("Finish or explicitly cancel this attended load window first")
        if request_ref in self._requests:
            raise ValueError("A new attended window needs a new request reference")
        duration, maximum, initial = map(finite, (duration_seconds, max_load_kg, initial_load_kg))
        if duration <= 0 or maximum <= 0 or not 0 <= initial <= maximum:
            raise ValueError("Supply a positive window/carrying profile and its actual valid load")
        ready = elapsed_deadline(self.now_seconds, duration)
        represented_duration = ready-self.now_seconds
        # Preview an exact private-stream copy: preflight cannot consume a draw
        # or fail only after another person's validated physical work starts.
        preview = copy.deepcopy(self.rng)
        noise = 0.
        if self.profile.noise_units_sqrt_seconds:
            scale = self.profile.noise_units_sqrt_seconds / math.sqrt(represented_duration)
            noise = scale*preview.gauss(0., 1.)
            if not math.isfinite(scale) or scale == 0 or not math.isfinite(noise):
                raise SensationUnavailable("Sensory noise is outside representable units; no floor or clipping is invented")
        for load in (0., maximum):
            if not math.isfinite(self._drive(load)+noise):
                raise SensationUnavailable("The requested sensory window exceeds numerical signal range")
        return PendingLoadSense(request_ref, self.now_seconds, ready, maximum, noise, initial), preview

    def request_sample(self, **kwargs):
        pending, preview = self.check_sample(**kwargs)
        self.pending, self.rng = pending, preview
        self._requests.add(pending.request_ref)
        return pending

    def check_interval(self, end_seconds, *, load_before_kg, load_after_kg, mass_time_kg_seconds=None):
        end = _time(end_seconds)
        if end < self.now_seconds:
            raise ValueError("Sensory time cannot move backwards")
        before, after = finite(load_before_kg), finite(load_after_kg)
        if min(before, after) < 0:
            raise ValueError("Actual carried load cannot be negative")
        if mass_time_kg_seconds is not None:
            if type(mass_time_kg_seconds) is not Fraction or mass_time_kg_seconds < 0:
                raise ValueError('A nonnegative exact physical load integral is required')
        pending = self.pending
        if pending is not None:
            if end > pending.ready_at:
                raise ValueError("Stop at the attended window's actual event boundary")
            if max(before, after) > pending.max_load_kg or before != pending.last_load_kg:
                raise SensationUnavailable("Carried-load history changed outside this represented source interval")
            if mass_time_kg_seconds is not None and mass_time_kg_seconds > Fraction(pending.max_load_kg)*(Fraction(end)-Fraction(self.now_seconds)):
                raise SensationUnavailable('Physical load integral exceeds this attended carrying profile')
        return end, before, after

    def advance_to(self, end_seconds, *, load_before_kg, load_after_kg, mass_time_kg_seconds=None):
        end, before, after = self.check_interval(end_seconds, load_before_kg=load_before_kg,
            load_after_kg=load_after_kg, mass_time_kg_seconds=mass_time_kg_seconds)
        pending = self.pending
        if pending is None:
            self.now_seconds = end
            return None
        dt = Fraction(end)-Fraction(self.now_seconds)
        pending.mass_time += (dt*(Fraction(before)+Fraction(after))/2 if mass_time_kg_seconds is None
                              else mass_time_kg_seconds)
        pending.last_load_kg = after
        self.now_seconds = end
        if end < pending.ready_at:
            return None
        mean_load = float(pending.mass_time/(Fraction(end)-Fraction(pending.started_at)))
        reading = self._drive(mean_load)+pending.noise_mean
        event = LoadSenseEvent(pending.request_ref, pending.started_at, end, True,
            _encode({"sensation": "carried-load", "reading": reading, "request_ref": pending.request_ref}))
        self.history.append(event)
        self.pending = None
        return event

    def cancel(self, *, source_ref):
        _reference(source_ref)
        if self.pending is None:
            raise SensationBusy("There is no attended load window to cancel")
        pending, self.pending = self.pending, None
        event = LoadSenseEvent(pending.request_ref, pending.started_at, self.now_seconds, False,
                              _encode({"interrupted_by": source_ref}))
        self.history.append(event)
        return event  # no finished percept or automatic restart

    def audit_state(self):
        pending = self.pending
        return dict(person=self.person, now_seconds=self.now_seconds, profile=asdict(self.profile), physics=asdict(self.physics),
                    pending=None if pending is None else dict(request_ref=pending.request_ref,
                        started_at=pending.started_at, ready_at=pending.ready_at, integrated_mass_time=str(pending.mass_time)),
                    completed_windows=sum(event.completed for event in self.history))
