"""Conserved per-person energy account: expenditure by activity, intake by swallowing.

Built by Claude (Oct 19-20, 2026) for the Living World sim mind-loop v1.

What this is: an explicit chemical-energy ledger for one body. Energy leaves at
a resting rate scaled by an activity multiplier, and enters only from material
that this person actually swallowed, through a first-order absorption lag.
Nothing appears from nowhere; a finished run can be audited to the kilocalorie.

What this is NOT: metabolism, fat/glycogen partition, growth, protein turnover,
thermoregulation cost, digestion chemistry, hunger, death or a choice policy.
The person never sees a number from here; a separately owned hunger sense
(hunger_sense.py) reads a snapshot and turns it into a private noisy feeling.

Evidence boundary (all tagged in the ledger, none a universal fact):
- Resting rate: caller supplies kcal/day computed from a published equation
  (e.g. Henry 2005 Oxford equations), with its source ref. SOURCED per profile.
- Activity multipliers: caller supplies MET values from the Compendium of
  Physical Activities, with codes. Using MET x resting rate is the standard
  ESTIMATE; 1 MET is defined relative to resting, not basal, metabolism, so a
  small bias exists and is recorded, not hidden.
- Food energy: caller supplies metabolizable kcal/kg per material. SOURCED per
  material, or ASSUMPTION when a stand-in.
- Absorption lag: a single first-order half-time. ASSUMPTION; the gastric
  liquid model elsewhere in this repo is not reused because it covers water.
"""
from dataclasses import dataclass
from fractions import Fraction
import math

from personal_experience import _reference, _time


class EnergyModelUnavailable(RuntimeError):
    pass


_QUANTUM = 10 ** 9   # transfer amounts are exact multiples of one nanocalorie


def _q(value):
    """Quantise a transfer amount to a nanocalorie as an exact Fraction.

    Conservation stays exact because the same Fraction is debited and credited;
    only the amount itself is rounded (never below zero), which also keeps
    denominators bounded instead of growing with every step."""
    return Fraction(max(0, int(round(float(value) * _QUANTUM))), _QUANTUM)


def _finite(value):
    value = float(value)
    if not math.isfinite(value):
        raise ValueError('A finite energy-model value is required')
    return value


@dataclass(frozen=True)
class EnergyProfile:
    resting_kcal_per_day: float
    activity_met: dict            # action key -> MET multiplier; must include 'idle' and 'asleep'
    absorption_half_time_seconds: float
    source_ref: str
    applicability: str
    recent_half_time_seconds: float = 10800.   # how fast 'recently absorbed' energy fades from the body's signals

    def __post_init__(self):
        rest = _finite(self.resting_kcal_per_day)
        if rest <= 0:
            raise ValueError('A positive resting rate is required')
        object.__setattr__(self, 'resting_kcal_per_day', rest)
        met = dict(self.activity_met)
        for key in ('idle', 'asleep'):
            if key not in met:
                raise ValueError("Activity multipliers must cover 'idle' and 'asleep'")
        for key, value in met.items():
            _reference(key)
            if _finite(value) <= 0:
                raise ValueError('Activity multipliers must be positive')
            met[key] = float(value)
        object.__setattr__(self, 'activity_met', met)
        half = _finite(self.absorption_half_time_seconds)
        if half <= 0:
            raise ValueError('A positive absorption half-time is required')
        object.__setattr__(self, 'absorption_half_time_seconds', half)
        if _finite(self.recent_half_time_seconds) <= 0:
            raise ValueError('A positive recent-energy half-time is required')
        _reference(self.source_ref)
        _reference(self.applicability)

    def met(self, activity_key):
        if activity_key not in self.activity_met:
            raise EnergyModelUnavailable(
                f'No activity multiplier is supplied for {activity_key!r}; no default cost is invented')
        return self.activity_met[activity_key]

    def expenditure_kcal_per_second(self, activity_key):
        return self.resting_kcal_per_day / 86400. * self.met(activity_key)


@dataclass(frozen=True)
class FoodEnergy:
    kcal_per_kg: dict   # material key -> metabolizable kcal per kg wet mass
    source_ref: str

    def __post_init__(self):
        table = dict(self.kcal_per_kg)
        for key, value in table.items():
            _reference(key)
            if _finite(value) < 0:
                raise ValueError('Food energy cannot be negative')
            table[key] = float(value)
        object.__setattr__(self, 'kcal_per_kg', table)
        _reference(self.source_ref)

    def of(self, material):
        if material.key not in self.kcal_per_kg:
            raise EnergyModelUnavailable(
                f'No energy value is supplied for swallowed material {material.key!r}; none is invented')
        return self.kcal_per_kg[material.key]


@dataclass(frozen=True)
class EnergyPlan:
    end_seconds: float
    activity_key: str
    spent_kcal: Fraction
    absorbed_kcal: Fraction


@dataclass(frozen=True)
class EnergySnapshot:
    """Physical truth for a private receiver; never delivered to a mind directly."""
    store_kcal: float
    gut_kcal: float
    at_seconds: float
    recent_kcal: float = 0.
    sleep_pressure: float = 0.   # Process S (0..1) at the same instant, if a sleep process is attached
    social_craving: float = 0.   # felt want for company (VAS mm) at the same instant, if a social state is attached
    water: object = None         # WaterSnapshot at the same instant, if a water body is attached (mind-loop v1)


class EnergyBody:
    """One person's energy ledger on the shared elapsed timeline."""

    def __init__(self, person, *, profile, foods, initial_store_kcal, now_seconds, lean_reserve_kcal=0.):
        if type(person) is not int or type(profile) is not EnergyProfile or type(foods) is not FoodEnergy:
            raise ValueError('Supply a private owner, an explicit energy profile and a food-energy table')
        self.person, self.profile, self.foods = person, profile, foods
        self.now_seconds = _time(now_seconds)
        store = _finite(initial_store_kcal)
        if store < 0:
            raise ValueError('An initial energy store cannot be negative')
        self.store_kcal = Fraction(store)
        # Lean reserve: energy the body can take from protein once fat is gone (Cahill
        # 1968 Table 1: ~24,000 kcal of protein for a 70 kg man). When it too is spent
        # the body dies. 0 = no death modelled (v1 fixtures).
        reserve = _finite(lean_reserve_kcal)
        if reserve < 0:
            raise ValueError('A lean reserve cannot be negative')
        self.lean_reserve_kcal = Fraction(reserve)
        self.initial_lean_reserve_kcal = Fraction(reserve)
        self.dead_at_seconds = None
        self.gut_kcal = Fraction(0)          # swallowed, not yet absorbed
        self.recent_kcal = Fraction(0)       # absorbed energy still 'recent' to the body's signals (a signal, not a store)
        self.spent_total_kcal = Fraction(0)
        self.absorbed_total_kcal = Fraction(0)
        self.swallowed_total_kcal = Fraction(0)
        self.starved_seconds = Fraction(0)   # time spent with an empty store
        self.history = []                    # (end, activity, spent, absorbed)

    def _absorbed_fraction(self, dt):
        k = math.log(2.) / self.profile.absorption_half_time_seconds
        return Fraction(1. - math.exp(-k * float(dt)))

    def _recent_kept_fraction(self, dt):
        k = math.log(2.) / self.profile.recent_half_time_seconds
        return Fraction(math.exp(-k * float(dt)))

    def check_interval(self, end_seconds, *, activity_key):
        end = _time(end_seconds)
        if end < self.now_seconds:
            raise ValueError('Energy time cannot move backwards')
        dt = Fraction(end) - Fraction(self.now_seconds)
        rate = self.profile.expenditure_kcal_per_second(activity_key)
        spent = _q(rate * float(dt))
        absorbed = min(self.gut_kcal, _q(float(self.gut_kcal) * float(self._absorbed_fraction(dt)))) if dt > 0 else Fraction(0)
        if absorbed > self.gut_kcal:
            raise EnergyModelUnavailable('Absorption cannot exceed swallowed energy')
        return EnergyPlan(end, activity_key, spent, absorbed)

    def advance_to(self, end_seconds, *, activity_key):
        plan = self.check_interval(end_seconds, activity_key=activity_key)
        dt = Fraction(plan.end_seconds) - Fraction(self.now_seconds)
        self.gut_kcal -= plan.absorbed_kcal
        self.absorbed_total_kcal += plan.absorbed_kcal
        self.recent_kcal = _q(float(self.recent_kcal) * float(self._recent_kept_fraction(dt))) + plan.absorbed_kcal
        available = self.store_kcal + plan.absorbed_kcal
        if plan.spent_kcal > available:
            # The fat store is empty: the body draws on its lean reserve (protein).
            # When that is gone too, it dies. Time on reserve is recorded as starved.
            shortfall = plan.spent_kcal - available
            self.starved_seconds += dt * shortfall / plan.spent_kcal if plan.spent_kcal else 0
            from_reserve = min(shortfall, self.lean_reserve_kcal)
            self.lean_reserve_kcal -= from_reserve
            actually_spent = available + from_reserve
            if self.initial_lean_reserve_kcal > 0 and self.lean_reserve_kcal == 0 and self.dead_at_seconds is None:
                self.dead_at_seconds = plan.end_seconds
        else:
            actually_spent = plan.spent_kcal
        self.store_kcal = max(Fraction(0), available - actually_spent)
        self.spent_total_kcal += actually_spent
        self.now_seconds = plan.end_seconds
        self.history.append((plan.end_seconds, activity_key, actually_spent, plan.absorbed_kcal))
        return plan

    def preview_snapshot(self, plan, swallowed_kcal=Fraction(0)):
        """Pure preview of the state after a plan commits plus swallowed energy credited at its end."""
        available = self.store_kcal + plan.absorbed_kcal
        spent = min(plan.spent_kcal, available)
        dt = Fraction(plan.end_seconds) - Fraction(self.now_seconds)
        return EnergySnapshot(float(available - spent),
                              float(self.gut_kcal - plan.absorbed_kcal + Fraction(swallowed_kcal)),
                              plan.end_seconds,
                              float(_q(float(self.recent_kcal) * float(self._recent_kept_fraction(dt))) + plan.absorbed_kcal))

    def check_swallow(self, material, units):
        kcal = _q(float(Fraction(units) * Fraction(material.mass_kg_per_unit)) * self.foods.of(material))
        if kcal < 0:
            raise EnergyModelUnavailable('Swallowed energy cannot be negative')
        return kcal

    def accept_swallowed(self, material, units):
        kcal = self.check_swallow(material, units)
        self.gut_kcal += kcal
        self.swallowed_total_kcal += kcal
        return kcal

    def snapshot(self):
        return EnergySnapshot(float(self.store_kcal), float(self.gut_kcal), self.now_seconds, float(self.recent_kcal))

    @property
    def dead(self):
        return self.dead_at_seconds is not None

    def balance_residual(self, initial_store_kcal):
        """Exact conservation check: initial + reserve + swallowed - spent - store - gut - reserve_left == 0."""
        return (Fraction(initial_store_kcal) + self.initial_lean_reserve_kcal + self.swallowed_total_kcal
                - self.spent_total_kcal - self.store_kcal - self.gut_kcal - self.lean_reserve_kcal)

    def audit_state(self):
        return dict(store_kcal=float(self.store_kcal), gut_kcal=float(self.gut_kcal), recent_kcal=float(self.recent_kcal),
                    lean_reserve_kcal=float(self.lean_reserve_kcal), dead_at_seconds=self.dead_at_seconds,
                    spent_total_kcal=float(self.spent_total_kcal),
                    swallowed_total_kcal=float(self.swallowed_total_kcal),
                    absorbed_total_kcal=float(self.absorbed_total_kcal),
                    starved_seconds=float(self.starved_seconds), intervals=len(self.history))
