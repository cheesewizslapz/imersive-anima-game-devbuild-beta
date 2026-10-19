"""Conditional initial free-water bolus partition, not digestion or hydration.

First-order candidate G(t)=G(0)*2**(-elapsed/half_time), evaluated from its
fixed origin rather than repeatedly decaying an observer-dependent state.
The caller must supply kinetics, a validity window and a liquid-state basis.
There is no default human half-time, volume-to-mass conversion, secretion,
mixed-meal model, new inflow, absorption, thirst, energy or action policy.

Primary context: Mudie et al. 2014 DOI 10.1021/mp500210c, early fasted-water
MRI curves. A mean fitted T50 is NOT a universal rate or whole-gut mass law.
This simple equation is a scoped candidate, not a reproduction of that fit.
"""
from dataclasses import dataclass
from fractions import Fraction
import math

from personal_experience import _reference


class GastricModelUnavailable(RuntimeError):
    pass


def _positive(value):
    if value <= 0:
        raise ValueError('Explicit positive finite kinetic/time values are required')
    value = float(value)
    if not math.isfinite(value) or value <= 0:
        raise ValueError('Explicit positive finite kinetic/time values are required')
    return value


def _time(value):
    if value < 0:
        raise ValueError('A finite nonnegative bodily time is required')
    value = float(value)
    if not math.isfinite(value) or value < 0:
        raise ValueError('A finite nonnegative bodily time is required')
    return value


@dataclass(frozen=True)
class LiquidBolusKinetics:
    half_time_seconds: float
    valid_for_seconds: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        for key in ('half_time_seconds','valid_for_seconds'):
            object.__setattr__(self,key,_positive(getattr(self,key)))
        _reference(self.source_ref)
        _reference(self.applicability)


@dataclass(frozen=True)
class LiquidPartition:
    at_seconds: float
    gastric_units: Fraction
    passed_pylorus_units: Fraction


class GastricLiquidBolus:
    """One owned body's existing, explicitly scoped initial liquid bolus.

The swallowed-matter ledger remains the authoritative whole-body material
total. These are mutually exclusive internal portions of that SAME matter,
not new inventories or an absorption/food source. Nothing leaves the body.
All receipts must already exist at initialization. Later inputs require a
different supported flow model, not a silent bolus reset or lost new food.
"""
    def __init__(self,person,*,body,material_key,kinetics,now_seconds,liquid_state_ref,initial_state_ref):
        from oral_intake import SwallowedMatter
        if type(person) is not int or type(body) is not SwallowedMatter or body.person != person:
            raise ValueError('A separately owned swallowed-matter body is required')
        if type(kinetics) is not LiquidBolusKinetics:
            raise ValueError('A separately supplied conditional liquid-bolus model is required')
        for ref in (material_key,liquid_state_ref,initial_state_ref):
            _reference(ref)
        if set(body._units) != {material_key} or set(body._materials) != {material_key}:
            raise GastricModelUnavailable('This initial-bolus model does not represent mixed contents or missing swallowed matter')
        material = body._materials[material_key]
        if (material.composition is None
                or material.composition.wet_mass_fractions != (('water',Fraction(1)),)
                or material.plant_part is not None):
            raise GastricModelUnavailable('Water contained in food, unknown contents or plant parts cannot become a free-water bolus')
        units = body._units[material_key]
        if type(units) is not Fraction or units <= 0:
            raise ValueError('An actual positive exact swallowed bolus is required')
        self.person,self.body,self.material,self.kinetics = person,body,material,kinetics
        self.liquid_state_ref,self.initial_state_ref = liquid_state_ref,initial_state_ref
        self.initial_units = units
        self.origin_seconds = self.now_seconds = _time(now_seconds)
        self._partition = LiquidPartition(self.now_seconds,units,Fraction(0))

    def _check_source(self):
        if (self.body.person != self.person or set(self.body._units) != {self.material.key}
                or set(self.body._materials) != {self.material.key}
                or self.body._materials[self.material.key] != self.material
                or type(self.body._units[self.material.key]) is not Fraction
                or self.body._units[self.material.key] != self.initial_units):
            raise GastricModelUnavailable('Swallowed matter changed outside this fixed initial-bolus model; no reset or extra transfer is invented')

    def check_interval(self,target_seconds):
        """Pure preflight; validity limits halt the ENGINE, not a person's intent."""
        self._check_source()
        target = _time(target_seconds)
        if target < self.now_seconds:
            raise ValueError('Bodily time cannot move backwards')
        elapsed = Fraction(target)-Fraction(self.origin_seconds)
        if elapsed > Fraction(self.kinetics.valid_for_seconds):
            raise GastricModelUnavailable('The elapsed liquid-bolus model is outside its supplied validity window; no empty stomach or replacement rate is fabricated')
        x = math.log(2.)*float(elapsed)/self.kinetics.half_time_seconds
        if not math.isfinite(x):
            raise GastricModelUnavailable('The liquid-bolus exponent is outside the represented numerical model')
        # Compute the smaller portion directly so a rounded 1-exp(-x) cannot
        # invent complete emptying, or erase a small positive transfer.
        if x <= math.log(2.):
            fraction = -math.expm1(-x)
            if elapsed > 0 and fraction == 0:
                raise GastricModelUnavailable('The positive bolus transfer cannot be resolved; no minimum transfer is inserted')
            passed = self.initial_units*Fraction(fraction)
            gastric = self.initial_units-passed
        else:
            fraction = math.exp(-x)
            if fraction == 0:
                raise GastricModelUnavailable('The remaining bolus cannot be resolved; no premature empty state is inserted')
            gastric = self.initial_units*Fraction(fraction)
            passed = self.initial_units-gastric
        if min(gastric,passed) < 0 or gastric+passed != self.initial_units:
            raise GastricModelUnavailable('The represented liquid partition does not conserve matter')
        return LiquidPartition(target,gastric,passed)

    def advance_to(self,target_seconds):
        partition = self.check_interval(target_seconds)
        self._partition,self.now_seconds = partition,partition.at_seconds
        return partition

    def audit_state(self):
        self._check_source()
        part = self._partition
        mass = Fraction(self.material.mass_kg_per_unit)
        return dict(person=self.person,now_seconds=self.now_seconds,origin_seconds=self.origin_seconds,
            material=self.material.key,initial_state_ref=self.initial_state_ref,
            liquid_state_ref=self.liquid_state_ref,kinetic_source_ref=self.kinetics.source_ref,
            applicability=self.kinetics.applicability,
            retained_whole_bolus_mass_kg_exact=str(self.initial_units*mass),
            gastric_mass_kg_exact=str(part.gastric_units*mass),
            passed_pylorus_retained_mass_kg_exact=str(part.passed_pylorus_units*mass),
            mass_residual_exact=str((self.initial_units-part.gastric_units-part.passed_pylorus_units)*mass),
            absorption_or_hydration_supplied=False,gastric_volume_or_secretion_supplied=False,
            conscious_fullness_or_thirst_supplied=False)
