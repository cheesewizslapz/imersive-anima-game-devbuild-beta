"""Conserved per-person water account: losses by the body, intake by drinking and by food.

Built by Claude (Oct 20, 2026) for the Living World sim mind-loop v1, in the same
discipline as `energy_body.py`: an explicit ledger for one body, audited to the
microlitre, no number seen by the mind (a separate thirst reading in
`hunger_sense.py` turns a snapshot into a private noisy feeling).

What it is: body water leaves at an obligatory resting rate plus a sweat term
that grows with activity; it enters from water this person actually drank and
from the water in food it actually swallowed, plus metabolic water. The
DEFICIT below the body's normal water content is what matters: excess passes
(urine) and is not stored.

What it is NOT: osmoregulation, plasma osmolality, kidney physiology, water in
the gut as a volume (Codex's gastric-liquid and native-water models cover the
inner physics and are not reused here: they have no losses or thirst), heat
balance, or any drinking policy.

Evidence (all tagged in the ledger):
- Obligatory losses at rest, thermoneutral: skin ~0.5 L/day, breath ~0.5 L/day,
  urine minimum ~0.5 L/day (Tipton & Montgomery 2025, Exp Physiol review):
  1.5 L/day SOURCED (review figures, no primary cited there).
- Metabolic water 350-500 mL/day (same review): 0.4 L/day ESTIMATE.
- Sweat up to 2 L/h in hard work (Anderson 1977 via the review); the linear
  rise with activity here is an ASSUMPTION scaled to that ceiling.
- 24 h without fluid, food allowed: body mass -2.12 %/24 h (Adams et al. 2020,
  Nutrients 12:2554, 18 men): a cross-check of the net loss, not a parameter.
- Death: acute loss of 15-20 % of body water (Wolf 1958 via the review); 15 %
  of body water ESTIMATE; body water 60 % of mass for men, 50 % for women
  (standard textbook fractions, ESTIMATE).
"""
from dataclasses import dataclass
from fractions import Fraction
import math

from personal_experience import _reference, _time


class WaterModelUnavailable(RuntimeError):
    pass


_QUANTUM = 10 ** 6   # transfer amounts are exact multiples of one microlitre (1e-6 kg of water)


def _q(value):
    return Fraction(max(0, int(round(float(value) * _QUANTUM))), _QUANTUM)


def _finite(value):
    value = float(value)
    if not math.isfinite(value):
        raise ValueError('A finite water-model value is required')
    return value


@dataclass(frozen=True)
class WaterProfile:
    body_water_kg: float              # normal body water content (deficit is measured below it)
    resting_loss_kg_per_day: float    # obligatory losses at rest (skin, breath, urine minimum)
    metabolic_water_kg_per_day: float # water made by metabolism
    sweat_kg_per_hour_per_met: float  # extra loss per MET above 1 (linear ASSUMPTION)
    activity_met: dict                # action key -> MET (same table as the energy body)
    lethal_deficit_fraction: float    # of body water
    source_ref: str
    applicability: str

    def __post_init__(self):
        for name in ('body_water_kg', 'resting_loss_kg_per_day', 'metabolic_water_kg_per_day',
                     'sweat_kg_per_hour_per_met', 'lethal_deficit_fraction'):
            value = _finite(getattr(self, name))
            if value < 0:
                raise ValueError(f'{name} cannot be negative')
            object.__setattr__(self, name, value)
        if self.body_water_kg <= 0:
            raise ValueError('Body water must be positive')
        if 'idle' not in self.activity_met or 'asleep' not in self.activity_met:
            raise ValueError("Activity table must include 'idle' and 'asleep'")
        _reference(self.source_ref)
        _reference(self.applicability)

    def net_loss_kg_per_second(self, activity_key):
        if activity_key not in self.activity_met:
            raise WaterModelUnavailable(f'No represented water cost for activity {activity_key!r}; nothing is assumed')
        met = float(self.activity_met[activity_key])
        per_day = self.resting_loss_kg_per_day - self.metabolic_water_kg_per_day
        per_hour = self.sweat_kg_per_hour_per_met * max(0., met - 1.)
        return per_day / 86400. + per_hour / 3600.


@dataclass(frozen=True)
class FoodWater:
    """Water fraction of each food material (kg water per kg), with provenance."""
    fraction_per_kg: dict
    source_ref: str

    def __post_init__(self):
        for key, value in self.fraction_per_kg.items():
            value = _finite(value)
            if not 0. <= value <= 1.:
                raise ValueError('A water fraction lies in [0, 1]')
        _reference(self.source_ref)

    def of(self, material):
        if material.key not in self.fraction_per_kg:
            raise WaterModelUnavailable(f'No represented water content for {material.key!r}; nothing is assumed')
        return float(self.fraction_per_kg[material.key])


@dataclass(frozen=True)
class WaterPlan:
    end_seconds: float
    activity_key: str
    lost_kg: Fraction


@dataclass(frozen=True)
class WaterSnapshot:
    """Physical truth for a private receiver; never delivered to a mind directly."""
    deficit_kg: float
    body_water_kg: float
    at_seconds: float
    recent_drink_kg: float = 0.   # water drunk recently (a signal for the thirst sense, not a store)


class WaterBody:
    def __init__(self, person, *, profile, foods, now_seconds, recent_half_time_seconds=3600.):
        if type(person) is not int or type(profile) is not WaterProfile or type(foods) is not FoodWater:
            raise ValueError('Supply a private owner, an explicit water profile and a food-water table')
        self.person, self.profile, self.foods = person, profile, foods
        self.now_seconds = _time(now_seconds)
        half = _finite(recent_half_time_seconds)
        if half <= 0:
            raise ValueError('The recent-drink half-time must be positive')
        self.recent_half_time_seconds = half
        self.deficit_kg = Fraction(0)
        self.recent_drink_kg = Fraction(0)
        self.lost_total_kg = Fraction(0)
        self.drunk_total_kg = Fraction(0)
        self.food_water_total_kg = Fraction(0)
        self.passed_total_kg = Fraction(0)    # intake beyond the deficit: passed, not stored
        self.dead_at_seconds = None
        self.history = []

    def lethal_deficit_kg(self):
        return Fraction(_q(self.profile.body_water_kg * self.profile.lethal_deficit_fraction))

    def check_interval(self, end_seconds, *, activity_key):
        end = _time(end_seconds)
        if end < self.now_seconds:
            raise ValueError('Water time cannot move backwards')
        dt = Fraction(end) - Fraction(self.now_seconds)
        lost = _q(self.profile.net_loss_kg_per_second(activity_key) * float(dt))
        return WaterPlan(end, activity_key, lost)

    def _recent_kept(self, dt):
        return math.exp(-math.log(2.) * float(dt) / self.recent_half_time_seconds)

    def advance_to(self, end_seconds, *, activity_key):
        plan = self.check_interval(end_seconds, activity_key=activity_key)
        dt = Fraction(plan.end_seconds) - Fraction(self.now_seconds)
        self.deficit_kg += plan.lost_kg
        self.lost_total_kg += plan.lost_kg
        self.recent_drink_kg = _q(float(self.recent_drink_kg) * self._recent_kept(dt))
        if self.dead_at_seconds is None and self.deficit_kg >= self.lethal_deficit_kg():
            self.dead_at_seconds = plan.end_seconds
        self.now_seconds = plan.end_seconds
        self.history.append((plan.end_seconds, activity_key, plan.lost_kg))
        return plan

    def _accept(self, kg):
        """Water entering the body: fills the deficit; the rest passes."""
        kg = _q(kg)
        kept = min(kg, self.deficit_kg)
        self.deficit_kg -= kept
        self.passed_total_kg += kg - kept
        return kg

    def check_drink(self, kg):
        kg = _q(kg)
        if kg < 0:
            raise WaterModelUnavailable('Drunk water cannot be negative')
        return kg

    def accept_drink(self, kg):
        kg = self._accept(self.check_drink(kg))
        self.drunk_total_kg += kg
        self.recent_drink_kg += kg
        return kg

    def check_food(self, material, units):
        kg = _q(float(Fraction(units) * Fraction(material.mass_kg_per_unit)) * self.foods.of(material))
        return kg

    def accept_food(self, material, units):
        kg = self._accept(self.check_food(material, units))
        self.food_water_total_kg += kg
        return kg

    def preview_snapshot(self, plan, drunk_kg=Fraction(0), food_kg=Fraction(0)):
        """Pure preview of the state after a plan commits plus intake credited at its end."""
        dt = Fraction(plan.end_seconds) - Fraction(self.now_seconds)
        deficit = self.deficit_kg + plan.lost_kg
        intake = _q(drunk_kg) + _q(food_kg)
        deficit = max(Fraction(0), deficit - intake)
        recent = _q(float(self.recent_drink_kg) * self._recent_kept(dt)) + _q(drunk_kg)
        return WaterSnapshot(float(deficit), self.profile.body_water_kg, plan.end_seconds, float(recent))

    def snapshot(self):
        return WaterSnapshot(float(self.deficit_kg), self.profile.body_water_kg, self.now_seconds, float(self.recent_drink_kg))

    @property
    def dead(self):
        return self.dead_at_seconds is not None

    def balance_residual(self):
        """Exact: lost - drunk - food water + passed == deficit (everything that entered either filled the deficit or passed)."""
        return self.lost_total_kg - self.drunk_total_kg - self.food_water_total_kg + self.passed_total_kg - self.deficit_kg

    def audit_state(self):
        return dict(deficit_kg=float(self.deficit_kg), recent_drink_kg=float(self.recent_drink_kg),
                    lost_total_kg=float(self.lost_total_kg), drunk_total_kg=float(self.drunk_total_kg),
                    food_water_total_kg=float(self.food_water_total_kg), passed_total_kg=float(self.passed_total_kg),
                    dead_at_seconds=self.dead_at_seconds, intervals=len(self.history))
