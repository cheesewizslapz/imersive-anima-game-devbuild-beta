"""Explicit initial body mass plus actual retained swallowed matter.

This is a represented-mass account, not water balance, metabolism, growth,
strength, felt weight or a choice model. The initial measurement includes
contents already in the attached swallowed-matter account: do not add them
twice. No default human weight, new inventory, energy or sensation is given.
Other native-body mass changes require their own future material processes.
"""
from dataclasses import dataclass
from fractions import Fraction
import math

from personal_experience import _reference, _time


class BodyMassUnavailable(RuntimeError):
    pass


def measured_mass(value):
    if type(value) not in (int, str, Fraction):
        raise ValueError('An explicit positive rational or decimal-string body measurement is required')
    mass = Fraction(value)
    try:
        finite = math.isfinite(float(mass))
    except OverflowError:
        finite = False
    if mass <= 0 or not finite:
        raise ValueError('A positive finite initial whole-body mass is required')
    return mass


@dataclass(frozen=True)
class BodyMassMeasurement:
    total_body_mass_kg: Fraction
    source_ref: str
    applicability: str

    def __post_init__(self):
        object.__setattr__(self, 'total_body_mass_kg', measured_mass(self.total_body_mass_kg))
        _reference(self.source_ref)
        _reference(self.applicability)


@dataclass(frozen=True)
class MassInitialization:
    measurement: BodyMassMeasurement
    retained_swallowed_mass_kg: Fraction
    at_seconds: float

    @property
    def other_initial_body_mass_kg(self):
        return self.measurement.total_body_mass_kg - self.retained_swallowed_mass_kg


class BodyMass:
    """Backend account, separately owned and derived without observer edits.

The measured initial total is evidence/initialization, not a renewable mass
source. The retained swallowed account remains authoritative for its matter.
Internal gastric/passed-pylorus subdivisions do not add further body mass.
Native composition and native mass-change mechanisms remain unspecified.
"""
    def __init__(self, person, *, body, measurement, at_seconds):
        from oral_intake import SwallowedMatter
        if type(person) is not int or type(body) is not SwallowedMatter or body.person != person:
            raise ValueError('The individual and separately owned swallowed-matter account must agree')
        if type(measurement) is not BodyMassMeasurement:
            raise ValueError('An explicit initial whole-body mass measurement is required')
        self.person, self.body = person, body
        retained = self._retained_mass()
        if retained >= measurement.total_body_mass_kg:
            raise BodyMassUnavailable('The supplied whole-body measurement does not include a positive other-body portion; no mass is added to repair it')
        self.initialization = MassInitialization(measurement, retained, _time(at_seconds))

    def _retained_mass(self):
        from embodied_actions import Material
        from oral_intake import SwallowedMatter
        if type(self.body) is not SwallowedMatter or self.body.person != self.person:
            raise BodyMassUnavailable('The swallowed-matter owner changed outside a represented body process')
        if set(self.body._units) != set(self.body._materials):
            raise BodyMassUnavailable('Retained material and its physical definition must remain paired')
        mass = Fraction(0)
        for key, units in self.body._units.items():
            material = self.body._materials[key]
            if type(units) is not Fraction or units < 0 or type(material) is not Material or material.key != key:
                raise BodyMassUnavailable('Retained body mass requires actual nonnegative exact material quantities')
            try:
                unit_mass = Fraction(material.mass_kg_per_unit)
            except (ValueError, OverflowError, TypeError) as exc:
                raise BodyMassUnavailable('Retained material has no represented physical mass') from exc
            if unit_mass <= 0:
                raise BodyMassUnavailable('Retained material has no positive physical unit mass')
            mass += units * unit_mass
        return mass

    def check_body(self, expected_body):
        if self.body is not expected_body:
            raise BodyMassUnavailable('The initial body measurement belongs to its original swallowed-matter account; no silent reset is supported')
        self._retained_mass()

    @property
    def mass_exact_kg(self):
        return self.initialization.other_initial_body_mass_kg + self._retained_mass()

    def audit_state(self):
        retained = self._retained_mass()
        initial = self.initialization
        return dict(person=self.person, measurement_at_seconds=initial.at_seconds,
                    initial_measured_total_kg_exact=str(initial.measurement.total_body_mass_kg),
                    retained_at_measurement_kg_exact=str(initial.retained_swallowed_mass_kg),
                    other_initial_body_mass_kg_exact=str(initial.other_initial_body_mass_kg),
                    current_retained_swallowed_mass_kg_exact=str(retained),
                    represented_body_mass_kg_exact=str(initial.other_initial_body_mass_kg+retained),
                    source_ref=initial.measurement.source_ref, applicability=initial.measurement.applicability,
                    native_composition_and_native_mass_changes_modeled=False,
                    hydration_energy_growth_or_subjective_weight_supplied=False,
                    initial_measurement_is_not_a_renewable_material_source=True)
