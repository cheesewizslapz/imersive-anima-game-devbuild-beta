"""Conditional Process S: a physiological marker, never a work allowance.

Equations: Borbely/Achermann 1999 appendix, DOI 10.1177/074873099129000894.
The 18.2h/4.2h reference kinetics are also explicitly used in Tinguely et al.
2006, DOI 10.1186/1471-2202-7-2. Their limited laboratory context is NOT a
universal body model. Profiles and initial states must be explicitly supplied.

This component does not decide sleep onset/waking, map S to subjective fatigue,
alter task preferences or work speed, or implement circadian rhythms, sleep
stages, deprivation harm, age/development or other bodily processes.
"""
from dataclasses import dataclass
import math


def _finite(value, *, positive=False):
    value = float(value)
    if not math.isfinite(value) or value < 0 or (positive and value == 0):
        raise ValueError("A finite nonnegative quantity is required")
    return value


@dataclass(frozen=True)
class SleepKinetics:
    wake_rise_seconds: float
    sleep_decay_seconds: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        object.__setattr__(self, "wake_rise_seconds", _finite(self.wake_rise_seconds, positive=True))
        object.__setattr__(self, "sleep_decay_seconds", _finite(self.sleep_decay_seconds, positive=True))
        if not self.source_ref or not self.applicability:
            raise ValueError("Kinetics require provenance and applicability")


def adult_laboratory_reference():
    """Explicit research reference, not a default assigned to every person."""
    return SleepKinetics(18.2 * 3600, 4.2 * 3600,
                         "https://doi.org/10.1186/1471-2202-7-2; https://doi.org/10.1177/074873099129000894",
                         "Research Process-S kinetics; laboratory adult context; not validated for all ages/populations or fatigue/choice")


class SleepHomeostat:
    def __init__(self, *, kinetics, initial_s, sleeping, now_seconds):
        if not isinstance(kinetics, SleepKinetics):
            raise ValueError("A sourced kinetic profile is required")
        self.kinetics = kinetics
        self.s = _finite(initial_s)
        if self.s > 1:
            raise ValueError("Normalized initial S must be between zero and one")
        if type(sleeping) is not bool:
            raise ValueError("Actual sleep/wake state must be explicit")
        self.sleeping = sleeping
        self.now_seconds = _finite(now_seconds)
        self.state_events = []

    def advance_to(self, target_seconds):
        target = _finite(target_seconds)
        if target < self.now_seconds:
            raise ValueError("Physiological time cannot move backwards")
        elapsed = target - self.now_seconds
        if self.sleeping:
            self.s *= math.exp(-elapsed / self.kinetics.sleep_decay_seconds)
        else:
            self.s += (1 - self.s) * -math.expm1(-elapsed / self.kinetics.wake_rise_seconds)
        self.now_seconds = target
        return self.s

    def set_actual_sleep(self, sleeping, *, at_seconds, source_ref):
        if type(sleeping) is not bool or not isinstance(source_ref, str) or not source_ref.strip():
            raise ValueError("A bodily sleep/wake event and source reference are required")
        self.advance_to(at_seconds)
        if sleeping != self.sleeping:
            self.sleeping = sleeping
            self.state_events.append((self.now_seconds, sleeping, source_ref))
