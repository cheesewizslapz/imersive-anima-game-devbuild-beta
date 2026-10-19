"""Conditional continuous free-water inflow, not a drinking or hydration policy.

Engineering extension of the explicitly scoped first-order gastric candidate:
G'=input-k*G. Actual accepted oral transfers supply its input. No clinical
coefficient, new intake, secretions, food-matrix transfer or decision is
inferred. The original MRI bolus results do not validate repeated drinks.
Physical constant-rate input segments are merged across observer calls;
fixed-origin convolution keeps those calls from resetting the model.
"""
from dataclasses import dataclass
from fractions import Fraction
import math

from gastric_liquid import (GastricModelUnavailable,LiquidBolusKinetics,
                            LiquidPartition,_time)
from personal_experience import _reference


@dataclass(frozen=True)
class LiquidFlowKinetics(LiquidBolusKinetics):
    inflow_basis_ref: str

    def __post_init__(self):
        super().__post_init__()
        _reference(self.inflow_basis_ref)


@dataclass(frozen=True)
class LiquidInputSegment:
    start_seconds: Fraction
    end_seconds: Fraction
    units_per_second: Fraction

    @property
    def units(self):
        return (self.end_seconds-self.start_seconds)*self.units_per_second


@dataclass(frozen=True)
class LiquidFlowPlan:
    owner: object
    start_seconds: float
    before_units: Fraction
    segments: tuple
    total_units: Fraction
    partition: LiquidPartition


def _loss_during_uniform_input(x):
    """1-(1-exp(-x))/x without cancellation for small positive x."""
    if x < .5:
        term=total=x/2.
        denominator=3
        while True:
            term *= -x/denominator
            updated=total+term
            if updated==total:
                return total
            total=updated
            denominator+=1
    return 1.-(-math.expm1(-x)/x)


def _portion(total,*,x,y=None):
    """Retained/passed portions of an initial impulse or uniform input.

Transcendental evaluation is floating-point; both disjoint represented mass
portions and their sum remain exact. No threshold is a biological rule.
"""
    if not math.isfinite(x) or x < 0 or (y is not None and (not math.isfinite(y) or y < 0)):
        raise GastricModelUnavailable('The conditional liquid-flow exponent is outside the numerical model')
    if y is None:
        lost=-math.expm1(-x)
        remaining=math.exp(-x)
        positive_loss=x>0
    else:
        if x<=0:
            raise GastricModelUnavailable('A positive inflow interval cannot be resolved; no impulse or minimum interval is substituted')
        surviving_age=math.exp(-y)
        lost=-math.expm1(-y)+surviving_age*_loss_during_uniform_input(x)
        remaining=surviving_age*(-math.expm1(-x)/x)
        positive_loss=True
    if lost<=.5:
        if positive_loss and lost<=0:
            raise GastricModelUnavailable('The positive liquid passage cannot be resolved; no zero transfer is substituted')
        passed=total*Fraction(lost)
        gastric=total-passed
    else:
        if remaining<=0:
            raise GastricModelUnavailable('The remaining liquid cannot be resolved; no empty stomach is substituted')
        gastric=total*Fraction(remaining)
        passed=total-gastric
    if min(gastric,passed)<0 or gastric+passed!=total:
        raise GastricModelUnavailable('The represented liquid-flow portions do not conserve material')
    return gastric,passed


class GastricLiquidFlow:
    """An owned body's explicitly scoped initial liquid plus actual oral input.

The body ledger retains all material. Gastric/passed portions partition that
same whole amount and cannot supply a second source of water or nutrition.
Only actual constant-flow oral input is represented. Mixed food, secretions,
systemic absorption, elimination, bodily perception and choice remain absent.
"""
    def __init__(self,person,*,body,material,kinetics,now_seconds,liquid_state_ref,initial_state_ref):
        from embodied_actions import Material
        from oral_intake import SwallowedMatter
        if type(person) is not int or type(body) is not SwallowedMatter or body.person!=person:
            raise ValueError('A separately owned swallowed-matter body is required')
        if type(kinetics) is not LiquidFlowKinetics or type(material) is not Material:
            raise ValueError('Explicit inflow-specific kinetics and material properties are required')
        for ref in (liquid_state_ref,initial_state_ref):
            _reference(ref)
        if (material.composition is None or material.plant_part is not None
                or material.composition.wet_mass_fractions!=(('water',Fraction(1)),)):
            raise GastricModelUnavailable('This conditional model requires separately declared free liquid water, not food water or unknown contents')
        self.person,self.body,self.material,self.kinetics=person,body,material,kinetics
        self.liquid_state_ref,self.initial_state_ref=liquid_state_ref,initial_state_ref
        self.origin_seconds=self.now_seconds=_time(now_seconds)
        initial=body._units.get(material.key,Fraction(0))
        if type(initial) is not Fraction or initial<0:
            raise ValueError('An exact nonnegative actual initial body amount is required')
        self.initial_units=self._accounted_units=initial
        self._segments=()
        self._partition=LiquidPartition(self.now_seconds,initial,Fraction(0))
        self._check_body(initial)

    def _check_body(self,expected):
        if (self.body.person!=self.person or set(self.body._units)-{self.material.key}
                or set(self.body._materials)-{self.material.key}
                or (self.body._materials and self.body._materials.get(self.material.key)!=self.material)):
            raise GastricModelUnavailable('Body ownership, contents or material properties changed outside the liquid-flow model')
        units=self.body._units.get(self.material.key,Fraction(0))
        if (type(units) is not Fraction or units!=expected
                or (units and self.body._materials.get(self.material.key)!=self.material)):
            raise GastricModelUnavailable('Actual swallowed material does not match represented input; no stomach reset or additional water is inserted')

    def check_ingestion_material(self,material):
        self._check_body(self._accounted_units)
        if material!=self.material:
            raise GastricModelUnavailable('A different liquid/food needs an applicable mixed-content model; no water fraction or substitute law is inferred')

    def _partition_for(self,target,segments,total_units):
        half=self.kinetics.half_time_seconds
        elapsed=Fraction(target)-Fraction(self.origin_seconds)
        gastric=passed=Fraction(0)
        if self.initial_units:
            x=math.log(2.)*float(elapsed)/half
            if elapsed>0 and x==0:
                raise GastricModelUnavailable('Positive initial-liquid passage cannot be resolved')
            gastric,passed=_portion(self.initial_units,x=x)
        for segment in segments:
            duration=segment.end_seconds-segment.start_seconds
            age=Fraction(target)-segment.end_seconds
            if duration<=0 or age<0:
                raise GastricModelUnavailable('Physical inflow has invalid elapsed timing')
            x=math.log(2.)*float(duration)/half
            y=math.log(2.)*float(age)/half
            if age>0 and y==0:
                raise GastricModelUnavailable('Positive post-inflow passage cannot be resolved')
            g,p=_portion(segment.units,x=x,y=y)
            gastric+=g
            passed+=p
        if gastric+passed!=total_units:
            raise GastricModelUnavailable('The represented input history and retained body material differ')
        return LiquidPartition(target,gastric,passed)

    def plan_interval(self,target_seconds,*,incoming_material=None,incoming_units=Fraction(0),units_per_second=None):
        """Pure joint physical preflight; accepted oral material is the only input."""
        self._check_body(self._accounted_units)
        target=_time(target_seconds)
        if target<self.now_seconds:
            raise ValueError('Bodily time cannot move backwards')
        elapsed=Fraction(target)-Fraction(self.origin_seconds)
        if elapsed>Fraction(self.kinetics.valid_for_seconds):
            raise GastricModelUnavailable('The conditional liquid-flow model is outside its supplied validity scope; no replacement rate or empty state is supplied')
        if type(incoming_units) is not Fraction or incoming_units<0:
            raise ValueError('An exact actual nonnegative oral transfer is required')
        segments=self._segments
        if incoming_units:
            self.check_ingestion_material(incoming_material)
            if type(units_per_second) is not Fraction or units_per_second<=0:
                raise ValueError('Actual positive constant-flow oral units per second are required')
            start=Fraction(self.now_seconds)
            stop=start+incoming_units/units_per_second
            if stop>Fraction(target):
                raise GastricModelUnavailable('The supplied oral amount requires more performed flow time than elapsed')
            segment=LiquidInputSegment(start,stop,units_per_second)
            if segments and segments[-1].end_seconds==start and segments[-1].units_per_second==units_per_second:
                segment=LiquidInputSegment(segments[-1].start_seconds,stop,units_per_second)
                segments=segments[:-1]
            segments=segments+(segment,)
        total=self._accounted_units+incoming_units
        partition=self._partition_for(target,segments,total)
        return LiquidFlowPlan(self,self.now_seconds,self._accounted_units,segments,total,partition)

    def commit(self,plan):
        if (type(plan) is not LiquidFlowPlan or plan.owner is not self or plan.start_seconds!=self.now_seconds
                or plan.before_units!=self._accounted_units):
            raise GastricModelUnavailable('This physical liquid-flow plan is stale or belongs to another interval')
        self._check_body(plan.total_units)
        if (min(plan.partition.gastric_units,plan.partition.passed_pylorus_units)<0
                or plan.partition.gastric_units+plan.partition.passed_pylorus_units!=plan.total_units):
            raise GastricModelUnavailable('The proposed internal portions do not conserve body material')
        self._segments,self._accounted_units=plan.segments,plan.total_units
        self._partition,self.now_seconds=plan.partition,plan.partition.at_seconds
        return self._partition

    def check_interval(self,target_seconds):
        return self.plan_interval(target_seconds)

    def advance_to(self,target_seconds):
        return self.commit(self.plan_interval(target_seconds))

    def audit_state(self):
        self._check_body(self._accounted_units)
        part=self._partition
        mass=Fraction(self.material.mass_kg_per_unit)
        return dict(person=self.person,now_seconds=self.now_seconds,origin_seconds=self.origin_seconds,
            material=self.material.key,initial_state_ref=self.initial_state_ref,liquid_state_ref=self.liquid_state_ref,
            kinetic_source_ref=self.kinetics.source_ref,inflow_basis_ref=self.kinetics.inflow_basis_ref,
            applicability=self.kinetics.applicability,initial_mass_kg_exact=str(self.initial_units*mass),
            retained_whole_liquid_mass_kg_exact=str(self._accounted_units*mass),
            gastric_mass_kg_exact=str(part.gastric_units*mass),
            passed_pylorus_retained_mass_kg_exact=str(part.passed_pylorus_units*mass),
            mass_residual_exact=str((self._accounted_units-part.gastric_units-part.passed_pylorus_units)*mass),
            physical_input_segments=[dict(start_seconds_exact=str(s.start_seconds),end_seconds_exact=str(s.end_seconds),
                units_per_second_exact=str(s.units_per_second)) for s in self._segments],
            absorption_or_hydration_supplied=False,gastric_volume_secretion_or_food_matrix_supplied=False,
            conscious_fullness_thirst_or_drinking_policy_supplied=False)
