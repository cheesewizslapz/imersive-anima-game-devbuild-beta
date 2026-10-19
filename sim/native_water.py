"""Conditional native-water osmosis, not thirst, absorption or a choice model.

This closed two-reservoir candidate assumes ideal dilute solutions, fixed
impermeant effective osmoles, one constant temperature and water density,
constant area-times-hydraulic-permeability, and equal hydrostatic pressure.
Native water partitions EXISTING non-gut body mass. Gut contents are never
an input here. Effective osmoles are amounts of particles, not solute mass.
All coefficients, initial states and applicability statements are explicit.

The physical law is evaluated from its fixed origin by a monotone implicit
solution. Decimal arithmetic is a numerical representation, not biological
precision or a fitted human coefficient. Unsupported precision fails before
mutation; no minimum transfer, instantaneous equilibrium or clipping is used.
"""
from dataclasses import dataclass
from decimal import (Context, Decimal, DecimalException, DivisionByZero,
                     InvalidOperation, Overflow, ROUND_HALF_EVEN, localcontext)
from fractions import Fraction
import math

from body_mass import BodyMass
from personal_experience import _reference, _time


class NativeWaterUnavailable(RuntimeError):
    pass


# R = exact SI defining constants N_A * k_B; not a biological parameter.
# https://www.bipm.org/en/measurement-units/si-defining-constants
MOLAR_GAS_CONSTANT = Fraction('8.31446261815324')
_PRECISION = 80


def _exact_positive(value):
    if type(value) not in (int, str, Fraction):
        raise ValueError('An explicit positive rational or decimal-string amount is required')
    try:
        result = Fraction(value)
        valid = result > 0 and math.isfinite(float(result))
    except (ValueError, OverflowError, ZeroDivisionError) as exc:
        raise ValueError('An explicit positive finite exact amount is required') from exc
    if not valid:
        raise ValueError('An explicit positive finite exact amount is required')
    return result


def _positive_coefficient(value):
    if type(value) not in (int, float):
        raise ValueError('An explicit positive finite numerical coefficient is required')
    try:
        result = float(value)
    except OverflowError as exc:
        raise ValueError('An explicit positive finite numerical coefficient is required') from exc
    if not math.isfinite(result) or result <= 0:
        raise ValueError('An explicit positive finite numerical coefficient is required')
    return result


@dataclass(frozen=True)
class NativeWaterInitialization:
    intracellular_water_kg: Fraction
    extracellular_water_kg: Fraction
    intracellular_osmoles: Fraction
    extracellular_osmoles: Fraction
    source_ref: str
    applicability: str
    osmole_basis_ref: str

    def __post_init__(self):
        for name in ('intracellular_water_kg', 'extracellular_water_kg',
                     'intracellular_osmoles', 'extracellular_osmoles'):
            object.__setattr__(self, name, _exact_positive(getattr(self, name)))
        for name in ('source_ref', 'applicability', 'osmole_basis_ref'):
            _reference(getattr(self, name))


@dataclass(frozen=True)
class IdealMembraneProfile:
    hydraulic_conductance_m3_per_pa_second: float
    temperature_kelvin: float
    water_density_kg_per_m3: float
    valid_for_seconds: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        for name in ('hydraulic_conductance_m3_per_pa_second', 'temperature_kelvin',
                     'water_density_kg_per_m3', 'valid_for_seconds'):
            object.__setattr__(self, name, _positive_coefficient(getattr(self, name)))
        _reference(self.source_ref)
        _reference(self.applicability)


@dataclass(frozen=True)
class NativeWaterPartition:
    at_seconds: float
    intracellular_water_kg: Fraction
    extracellular_water_kg: Fraction


def _signature(value):
    return tuple(getattr(value, field) for field in value.__dataclass_fields__)


def _decimal(value):
    return Decimal(value.numerator) / Decimal(value.denominator)


def _expm1(value):
    """Small arguments must not disappear when exp(value) rounds to one."""
    if abs(value) >= Decimal('.5'):
        return value.exp() - 1
    term = total = value
    denominator = 2
    while True:
        term = term * value / denominator
        updated = total + term
        if updated == total:
            return total
        total = updated
        denominator += 1


def _implicit_displacement(u0_exact, equilibrium_exact, forcing_exact):
    """Return exact represented fractional-water transfer from a fixed origin.

    u'=a*(e-u)/(u*(1-u)), z=-log((u-e)/(u0-e)). H'(z)=u*(1-u)>0.
    The root tolerance controls this numerical implementation only. Fraction
    reconstruction preserves the paired water masses, including small changes.
    """
    # Specify the complete numerical context: unrelated caller Decimal settings
    # must not alter physical continuation, trigger traps or select a result.
    numerical_context = Context(prec=_PRECISION, rounding=ROUND_HALF_EVEN,
        Emin=-999999, Emax=999999, capitals=1, clamp=0, flags=[],
        traps=[InvalidOperation, DivisionByZero, Overflow])
    with localcontext(numerical_context):
        e, u0 = _decimal(equilibrium_exact), _decimal(u0_exact)
        d0_exact = u0_exact-equilibrium_exact
        d0, target = _decimal(d0_exact), _decimal(forcing_exact)
        if not (0 < e < 1 and 0 < u0 < 1 and target.is_finite() and target > 0):
            raise NativeWaterUnavailable('The normalized osmotic state is outside the represented numerical domain')
        q = e*(1-e)
        lower_derivative = min(u0*(1-u0), q)
        if lower_derivative <= 0 or not lower_derivative.is_finite():
            raise NativeWaterUnavailable('The positive membrane state cannot be resolved')

        def evaluate(z):
            h = ((2*e-1)*d0*_expm1(-z)
                 + d0*d0*_expm1(-2*z)/2 + q*z)
            u = e+d0*(-z).exp()
            derivative = u*(1-u)
            if not h.is_finite() or not derivative.is_finite() or h < 0 or derivative <= 0:
                raise NativeWaterUnavailable('The implicit osmotic solution cannot be resolved without replacing its physical law')
            return h, derivative

        low = Decimal(0)
        high = 2*target/lower_derivative
        high_value, _ = evaluate(high)
        if high_value < target:
            raise NativeWaterUnavailable('The implicit osmotic root cannot be bracketed at the supplied precision')
        candidate = target/(u0*(1-u0))
        if not low < candidate < high:
            candidate = high/2
        tolerance = Decimal(10) ** -60
        while True:
            value, derivative = evaluate(candidate)
            error = value-target
            if abs(error) <= target*tolerance:
                break
            if error < 0:
                low = candidate
            else:
                high = candidate
            proposed = candidate-error/derivative
            if not low < proposed < high:
                proposed = (low+high)/2
            if proposed == candidate or proposed == low or proposed == high:
                raise NativeWaterUnavailable('The positive osmotic interval cannot be resolved; no minimum transfer is supplied')
            candidate = proposed

        if candidate <= 0:
            raise NativeWaterUnavailable('The positive osmotic interval cannot be resolved')
        if candidate <= Decimal(2).ln():
            change = d0_exact*Fraction(_expm1(-candidate))
            result = u0_exact+change
        else:
            residual = (-candidate).exp()
            if residual <= 0:
                raise NativeWaterUnavailable('The remaining osmotic disequilibrium cannot be resolved; no instantaneous equilibrium is supplied')
            result = equilibrium_exact+d0_exact*Fraction(residual)
            change = result-u0_exact
        if not min(u0_exact, equilibrium_exact) < result < max(u0_exact, equilibrium_exact):
            raise NativeWaterUnavailable('A finite elapsed osmotic solution must preserve a positive disequilibrium and transfer')
        return change


class NativeWaterExchange:
    """One owned, closed native-water partition within existing body mass.

    Effective osmoles remain fixed in their original reservoirs. Their mass
    and all other nonwater material are already in the body's native remainder;
    osmoles cannot be converted to kilograms without a separate chemical model.
    No native/gut transfer, loss, pressure regulation or sensory event is added.
    """
    def __init__(self, person, *, body_mass, initialization, profile, now_seconds):
        if type(person) is not int or type(body_mass) is not BodyMass or body_mass.person != person:
            raise ValueError('An individual needs its separately owned original body-mass account')
        if type(initialization) is not NativeWaterInitialization or type(profile) is not IdealMembraneProfile:
            raise ValueError('Explicit native-water initialization and a conditional membrane profile are required')
        now = _time(now_seconds)
        if now < body_mass.initialization.at_seconds:
            raise ValueError('Native-water initialization cannot precede its body-mass measurement')
        body_mass.check_body(body_mass.body)
        native = body_mass.initialization.other_initial_body_mass_kg
        total = initialization.intracellular_water_kg+initialization.extracellular_water_kg
        if total >= native:
            raise NativeWaterUnavailable('Native water must be contained within the existing positive non-gut body mass with a positive nonwater remainder')
        self.person, self.body_mass = person, body_mass
        self._owner = person
        self.initialization, self.profile = initialization, profile
        self.origin_seconds = self.now_seconds = now
        self._original_body_mass = body_mass
        self._original_swallowed_body = body_mass.body
        self._body_initialization = body_mass.initialization
        self._body_initialization_signature = _signature(body_mass.initialization)
        self._body_measurement_signature = _signature(body_mass.initialization.measurement)
        self._original_initialization, self._original_profile = initialization, profile
        self._initialization_signature, self._profile_signature = _signature(initialization), _signature(profile)
        self._native_mass, self._water_mass, self._origin = native, total, now
        self._partition = NativeWaterPartition(now, initialization.intracellular_water_kg,
                                               initialization.extracellular_water_kg)
        self._committed_partition = self._partition
        self._committed_signature = _signature(self._partition)

    def check_body(self, expected_body_mass):
        required = ('_owner', '_original_body_mass', '_original_swallowed_body', '_body_initialization',
                    '_body_initialization_signature', '_body_measurement_signature', '_original_initialization',
                    '_original_profile', '_initialization_signature', '_profile_signature', '_native_mass',
                    '_water_mass', '_origin', '_partition', '_committed_partition', '_committed_signature')
        if any(not hasattr(self, name) for name in required):
            raise NativeWaterUnavailable('Old or incomplete native-water state cannot inherit a fabricated initialization or committed partition')
        if (type(self.person) is not int or self.person != self._owner
                or self.body_mass is not expected_body_mass or self.body_mass is not self._original_body_mass
                or type(self.body_mass) is not BodyMass or self.body_mass.person != self.person
                or self.body_mass.initialization is not self._body_initialization
                or _signature(self.body_mass.initialization) != self._body_initialization_signature
                or _signature(self.body_mass.initialization.measurement) != self._body_measurement_signature):
            raise NativeWaterUnavailable('Native water belongs to its original body owner and measured native remainder; no reset is supported')
        self.body_mass.check_body(self._original_swallowed_body)
        if (self.initialization is not self._original_initialization or self.profile is not self._original_profile
                or _signature(self.initialization) != self._initialization_signature
                or _signature(self.profile) != self._profile_signature):
            raise NativeWaterUnavailable('Native initialization or membrane coefficients changed outside a represented physical process')
        part = self._partition
        if (self.origin_seconds != self._origin or type(part) is not NativeWaterPartition
                or part is not self._committed_partition or _signature(part) != self._committed_signature
                or part.at_seconds != self.now_seconds
                or type(part.intracellular_water_kg) is not Fraction
                or type(part.extracellular_water_kg) is not Fraction
                or min(part.intracellular_water_kg, part.extracellular_water_kg) <= 0
                or part.intracellular_water_kg+part.extracellular_water_kg != self._water_mass
                or self.body_mass.initialization.other_initial_body_mass_kg != self._native_mass):
            raise NativeWaterUnavailable('The committed owned native-water partition or its clock changed outside the represented process')

    def check_interval(self, target_seconds):
        """Pure preflight; unsupported physical/numerical scope halts the engine."""
        self.check_body(self.body_mass)
        target = _time(target_seconds)
        if target < self.now_seconds:
            raise ValueError('Native bodily time cannot move backwards')
        elapsed = Fraction(target)-Fraction(self.origin_seconds)
        if elapsed > Fraction(self.profile.valid_for_seconds):
            raise NativeWaterUnavailable('The membrane candidate is outside its supplied elapsed validity scope')
        if target == self.now_seconds:
            return self._partition
        initial = self.initialization
        total = self._water_mass
        osmoles = initial.intracellular_osmoles+initial.extracellular_osmoles
        equilibrium = initial.intracellular_osmoles/osmoles
        u0 = initial.intracellular_water_kg/total
        if elapsed == 0 or u0 == equilibrium:
            return NativeWaterPartition(target, initial.intracellular_water_kg, initial.extracellular_water_kg)
        profile = self.profile
        forcing = (Fraction(profile.hydraulic_conductance_m3_per_pa_second)*MOLAR_GAS_CONSTANT
                   * Fraction(profile.temperature_kelvin)*Fraction(profile.water_density_kg_per_m3)**2
                   * osmoles*elapsed/(total*total))
        try:
            delta = _implicit_displacement(u0, equilibrium, forcing)*total
        except (DecimalException, OverflowError, ValueError) as exc:
            raise NativeWaterUnavailable('The membrane candidate is outside its represented numerical precision/domain') from exc
        intracellular = initial.intracellular_water_kg+delta
        extracellular = total-intracellular
        if min(intracellular, extracellular) <= 0 or intracellular+extracellular != total:
            raise NativeWaterUnavailable('The represented native-water exchange must conserve both positive reservoirs')
        return NativeWaterPartition(target, intracellular, extracellular)

    def advance_to(self, target_seconds):
        part = self.check_interval(target_seconds)
        self._partition, self.now_seconds = part, part.at_seconds
        self._committed_partition, self._committed_signature = part, _signature(part)
        return part

    def audit_state(self):
        self.check_body(self.body_mass)
        part, initial, profile = self._partition, self.initialization, self.profile
        return dict(person=self.person, now_seconds=self.now_seconds, origin_seconds=self.origin_seconds,
                    native_body_mass_kg_exact=str(self._native_mass),
                    native_water_mass_kg_exact=str(self._water_mass),
                    native_nonwater_mass_kg_exact=str(self._native_mass-self._water_mass),
                    intracellular_water_kg_exact=str(part.intracellular_water_kg),
                    extracellular_water_kg_exact=str(part.extracellular_water_kg),
                    intracellular_osmoles_exact=str(initial.intracellular_osmoles),
                    extracellular_osmoles_exact=str(initial.extracellular_osmoles),
                    water_residual_exact=str(self._water_mass-part.intracellular_water_kg-part.extracellular_water_kg),
                    source_ref=initial.source_ref, osmole_basis_ref=initial.osmole_basis_ref,
                    initialization_applicability=initial.applicability,
                    membrane_source_ref=profile.source_ref, membrane_applicability=profile.applicability,
                    ideal_dilute_isothermal_impermeant_equal_hydrostatic_candidate=True,
                    osmoles_are_particle_amounts_not_additional_solute_mass=True,
                    gastric_or_systemic_input_and_losses_modeled=False,
                    sensation_affect_reward_or_choice_supplied=False)
