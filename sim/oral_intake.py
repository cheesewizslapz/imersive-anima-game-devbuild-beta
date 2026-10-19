"""Selected carried-material ingestion, not meals, hunger or digestion.

Conserves material from cargo into an individual's retained swallowed matter.
An explicit constant mass-rate is a scoped physical approximation, not a
universal human eating rate. No food identification, energy absorption,
satiety, nutrition, toxicity, decision policy or default rate is supplied.
"""
from dataclasses import dataclass, replace
from fractions import Fraction
import math

from action_execution import ElapsedClockUnavailable
from personal_experience import _reference


class IntakeModelUnavailable(RuntimeError):
    pass


def nonnegative(value):
    # Check the original sign too: a negative exact remainder must not pass
    # validation by underflowing to a floating-point negative zero.
    if value < 0:
        raise ValueError('A finite nonnegative carried amount is required')
    value = float(value)
    if not math.isfinite(value) or value < 0:
        raise ValueError('A finite nonnegative carried amount is required')
    return value


@dataclass(frozen=True)
class IntakeProfile:
    mass_kg_per_second: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        rate = nonnegative(self.mass_kg_per_second)
        if rate == 0:
            raise ValueError('An explicit positive conditional ingestion rate is required')
        object.__setattr__(self, 'mass_kg_per_second', rate)
        _reference(self.source_ref)
        _reference(self.applicability)


@dataclass(frozen=True)
class Ingestion:
    material: object
    profile: IntakeProfile
    choice_ref: str
    initial_units: Fraction
    remaining_units: Fraction
    performed_seconds: Fraction = Fraction(0)

    @classmethod
    def start(cls, material, profile, choice_ref, units):
        if not isinstance(profile, IntakeProfile):
            raise ValueError('A separately supplied conditional ingestion profile is required')
        _reference(choice_ref)
        # Starting another ingestion must not round away a previous remainder.
        nonnegative(units)
        units = Fraction(units)
        return cls(material, profile, choice_ref, units, units)

    def depletion_at(self, now):
        if self.remaining_units == 0:
            return None
        remaining = (Fraction(self.initial_units)*Fraction(self.material.mass_kg_per_unit)
                     / Fraction(self.profile.mass_kg_per_second) - self.performed_seconds)
        if remaining <= 0:
            raise IntakeModelUnavailable('Unaccounted carried matter remains after the represented transfer')
        exact = Fraction(now) + remaining
        try:
            result = float(exact)
        except OverflowError as exc:
            raise ElapsedClockUnavailable('Ingestion depletion time is outside the represented clock') from exc
        if not math.isfinite(result) or result <= now:
            raise ElapsedClockUnavailable('The clock cannot resolve ingestion depletion; no minimum eating interval is invented')
        # Round an event upward to a represented timestamp, never below its
        # exact represented rate/inventory intersection. This is not a rate cap.
        if Fraction(result) < exact:
            result = math.nextafter(result, math.inf)
        if not math.isfinite(result):
            raise ElapsedClockUnavailable('Ingestion depletion time is outside the represented clock')
        return result

    def plan(self, *, carried_units, start_seconds, end_seconds):
        # Cargo originating in a float source becomes an exact represented
        # quantity during ingestion. Subsequent transfers preserve it.
        if carried_units < 0 or Fraction(carried_units) != self.remaining_units:
            raise IntakeModelUnavailable('Carried material changed outside the represented ingestion history')
        elapsed = Fraction(end_seconds)-Fraction(start_seconds)
        if elapsed <= 0:
            raise ValueError('Ingestion requires positive performed elapsed time')
        performed = self.performed_seconds + elapsed
        initial = Fraction(self.initial_units)
        desired_total = min(initial, Fraction(self.profile.mass_kg_per_second)*performed
                            / Fraction(self.material.mass_kg_per_unit))
        remaining = initial-desired_total
        removed = self.remaining_units-remaining
        if removed < 0:
            raise IntakeModelUnavailable('Ingestion cannot return material to cargo without a represented process')
        return replace(self, remaining_units=remaining, performed_seconds=performed), removed

    def cargo_mass_time(self, elapsed_seconds):
        """Exact integral of this material's actual remaining cargo mass.

        Uses the represented constant-flow law, including a possible final
        empty interval, rather than re-fitting rounded load endpoints per frame.
        """
        duration = Fraction(elapsed_seconds)
        if duration < 0:
            raise ValueError('An elapsed integration interval is required')
        mass0 = Fraction(self.initial_units)*Fraction(self.material.mass_kg_per_unit)
        rate = Fraction(self.profile.mass_kg_per_second)
        def primitive(t):
            t = min(t, mass0/rate)
            return mass0*t-rate*t*t/2
        return primitive(self.performed_seconds+duration)-primitive(self.performed_seconds)


class SwallowedMatter:
    """One body-side compartment; swallowed is NOT absorbed or metabolized.

Exact rational unit totals preserve the actual represented cargo debit.
Nothing empties automatically, resets daily or refills bodily energy.
Gut mechanics, elimination and digestion need their own physical models.
"""
    def __init__(self, person):
        if type(person) is not int:
            raise ValueError('Swallowed matter needs an individual owner')
        self.person = person
        self._units, self._materials = {}, {}

    def check_transfer(self, material, units):
        if type(units) is not Fraction or units < 0:
            raise ValueError('The exact nonnegative cargo debit is required')
        old = self._materials.get(material.key)
        if old is not None and old != material:
            raise IntakeModelUnavailable('Swallowed material cannot change its physical units/properties')
        total = self.mass_exact_kg + units*Fraction(material.mass_kg_per_unit)
        try:
            valid = math.isfinite(float(total))
        except OverflowError:
            valid = False
        if not valid:
            raise IntakeModelUnavailable('The body-side material amount exceeds the represented numerical model')

    def accept(self, material, units):
        self.check_transfer(material, units)
        if units:
            self._materials[material.key] = material
            self._units[material.key] = self._units.get(material.key, Fraction(0)) + units

    @property
    def mass_exact_kg(self):
        return sum((units*Fraction(self._materials[key].mass_kg_per_unit)
                    for key, units in self._units.items()), Fraction(0))

    def composition_masses(self):
        """Backend accounting only; never a sensory or recalled nutrition fact.

        Derive from the same immutable material and exact actual cargo debit.
        Unknown composition stays unknown, not carbohydrate by subtraction.
        This represents retained swallowed matter, NOT absorption or hydration.
        """
        constituents, uncharacterized = {}, Fraction(0)
        for key, units in self._units.items():
            material = self._materials[key]
            mass = units*Fraction(material.mass_kg_per_unit)
            if material.composition is None:
                uncharacterized += mass
                continue
            portions, remainder = material.composition.partition(mass)
            for constituent, amount in portions.items():
                constituents[constituent] = constituents.get(constituent, Fraction(0))+amount
            uncharacterized += remainder
        return dict(sorted(constituents.items())), uncharacterized

    def audit_state(self):
        constituents, uncharacterized = self.composition_masses()
        return dict(person=self.person, retained_swallowed_mass_kg=float(self.mass_exact_kg),
                    units={key: str(value) for key, value in sorted(self._units.items())},
                    retained_constituent_mass_kg_exact={key: str(value) for key, value in constituents.items()},
                    uncharacterized_swallowed_mass_kg_exact=str(uncharacterized),
                    absorbed_energy_model_supplied=False)
