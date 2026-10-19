"""Synthetic liquid-flow candidates: material/time ownership, not human fitting."""
from dataclasses import replace
from decimal import Decimal,localcontext
from fractions import Fraction
import math
import pickle

import pytest

from embodied_actions import EmbodiedSession,Material
from gastric_inflow import GastricLiquidFlow,LiquidFlowKinetics
from gastric_liquid import GastricModelUnavailable
from material_composition import MaterialComposition
from oral_intake import IntakeProfile,SwallowedMatter
from sleep_physiology import SleepHomeostat,adult_laboratory_reference
from test_gastric_liquid import water
from test_ground_motion import Nature
from test_load_sensation import receiver


def kinetics(half=10.,valid=100.):
    return LiquidFlowKinetics(half,valid,'synthetic-stationary-kernel',
        'Conditional software example, not a clinical or universal gastric model',
        'Explicit linear continuous-input engineering extension, not an imported human fit')


def component(person=1,*,initial=Fraction(0),profile=None,item=None,now=0.):
    item=water() if item is None else item
    body=SwallowedMatter(person)
    body.accept(item,initial)
    return GastricLiquidFlow(person,body=body,material=item,kinetics=kinetics() if profile is None else profile,
        now_seconds=now,liquid_state_ref='synthetic-free-liquid-water-state',
        initial_state_ref='Explicit synthetic retained initial matter, including empty if zero')


def scene(*,cargo=Fraction(1),now=0.,item=None,profile=None):
    session=EmbodiedSession(Nature())
    for person in (1,2):
        session.register(person,(2,1),carrying_capacity_kg=100.,body_source_ref='synthetic-body')
    session.advance_to(now)
    process=component(item=item,profile=profile,now=now)
    session.attach_intake_body(1,process.body)
    session.attach_gastric_bolus(1,process)
    session.people[1].materials[process.material.key]=process.material
    session.people[1].inventory[process.material.key]=cargo
    return session,process


def drink(session,*,rate=.125,duration=8.,ref='selected-drink',key='water'):
    session.start_ingestion(1,key,profile=IntakeProfile(rate,'synthetic-oral-rate','Software fixture'),
        duration_seconds=duration,choice_ref=ref)


def apply_input(process,*,end,units,rate):
    plan=process.plan_interval(end,incoming_material=process.material,
        incoming_units=units,units_per_second=rate)
    process.body.accept(process.material,units)
    return process.commit(plan)


def conserved(session):
    return session.people[1].load_exact_kg+session.intake_bodies[1].mass_exact_kg


def test_empty_initial_body_does_not_get_water_from_attaching_the_flow_model():
    session,process=scene()
    session.advance_to(10.)
    assert process.body.mass_exact_kg==0 and process.body._units=={}
    assert process.audit_state()['gastric_mass_kg_exact']=='0'
    assert conserved(session)==1 and session.outcomes==[]


def test_actual_selected_drinking_supplies_the_body_flow_before_the_drink_finishes():
    session,process=scene()
    drink(session)
    session.advance_to(2.)
    assert process.body.mass_exact_kg==Fraction(1,4) and conserved(session)==1
    part=process._partition
    assert 0<part.passed_pylorus_units<part.gastric_units<Fraction(1,4)
    assert part.gastric_units+part.passed_pylorus_units==Fraction(1,4)
    assert session.people[1].actions.clock.action is not None
    assert not process.audit_state()['absorption_or_hydration_supplied']
    assert not process.audit_state()['conscious_fullness_thirst_or_drinking_policy_supplied']


def test_uniform_input_matches_an_independent_high_precision_linear_mass_balance():
    process=component()
    part=apply_input(process,end=10.,units=Fraction(1),rate=Fraction(1,10))
    with localcontext() as ctx:
        ctx.prec=60
        k=Decimal(2).ln()/Decimal(10)
        expected=Decimal('0.1')*(1-(-k*10).exp())/k
    assert float(part.gastric_units)==pytest.approx(float(expected),rel=2.e-15,abs=0.)
    assert part.gastric_units+part.passed_pylorus_units==1


def test_observer_partition_checkpoint_and_load_sensing_do_not_create_input_epochs_or_change_water():
    original,process=scene()
    original.attach_load_sense(1,receiver())
    original.load_senses[1].request_sample(duration_seconds=6.,request_ref='attend-drinking',
        max_load_kg=100.,initial_load_kg=1.)
    drink(original)
    restored=pickle.loads(pickle.dumps(original))
    original.advance_to(6.)
    for end in (.25,1.,2.,3.,3.5,5.,6.):
        before=pickle.dumps(restored)
        restored.gastric_boluses[1].audit_state()
        assert pickle.dumps(restored)==before
        restored.advance_to(end)
    assert process.audit_state()==restored.gastric_boluses[1].audit_state()
    assert len(process._segments)==len(restored.gastric_boluses[1]._segments)==1
    assert process._segments[0].start_seconds==0 and process._segments[0].end_seconds==6
    assert original.intake_bodies[1].audit_state()==restored.intake_bodies[1].audit_state()
    assert original.load_senses[1].history[-1].content==restored.load_senses[1].history[-1].content
    assert conserved(original)==conserved(restored)==1
    assert restored.gastric_boluses[1].body is restored.intake_bodies[1]


def test_pausing_drinking_leaves_a_real_input_gap_while_internal_passage_continues():
    session,process=scene()
    drink(session)
    session.advance_to(2.)
    gastric_before=process._partition.gastric_units
    session.pause(1)
    session.advance_to(6.)
    assert process.body.mass_exact_kg==Fraction(1,4) and process._partition.gastric_units<gastric_before
    session.resume(1)
    session.advance_to(8.)
    assert process.body.mass_exact_kg==Fraction(1,2) and conserved(session)==1
    assert [(s.start_seconds,s.end_seconds) for s in process._segments]==[(0,2),(6,8)]


def test_repeated_drinks_do_not_reset_origin_drop_existing_water_or_restart_old_passage():
    session,process=scene()
    drink(session,duration=2.,ref='first')
    session.advance_to(2.)
    first_passed=process._partition.passed_pylorus_units
    session.advance_to(4.)
    drink(session,duration=2.,ref='second')
    session.advance_to(6.)
    assert process.origin_seconds==0. and process.initial_units==0
    assert process.body.mass_exact_kg==Fraction(1,2) and conserved(session)==1
    assert process._partition.passed_pylorus_units>first_passed
    assert [(s.start_seconds,s.end_seconds) for s in process._segments]==[(0,2),(4,6)]


def test_source_depletion_between_float_timestamps_does_not_extend_actual_inflow_into_the_sliver():
    session,process=scene(cargo=Fraction('0.1'))
    session.advance_to(2.)
    drink(session,rate=.3,duration=5.)
    end=session.advance_to(10.)
    physical_stop=Fraction(2)+Fraction('0.1')/Fraction(.3)
    assert Fraction(end)>=physical_stop and process._segments[-1].end_seconds==physical_stop
    assert process._segments[-1].units==Fraction('0.1')
    assert process.body.mass_exact_kg==Fraction('0.1') and conserved(session)==Fraction('0.1')
    assert session.people[1].load_exact_kg==0
    session.advance_to(3.)
    assert process._segments[-1].end_seconds==physical_stop and conserved(session)==Fraction('0.1')


def test_actual_sleep_pauses_oral_work_but_not_body_passage_and_wake_does_not_resume_drinking():
    session,process=scene()
    drink(session)
    session.advance_to(2.)
    session.attach_sleep_process(1,SleepHomeostat(kinetics=adult_laboratory_reference(),
        initial_s=.2,sleeping=False,now_seconds=2.))
    session.set_actual_sleep(1,True,source_ref='synthetic-actual-onset')
    before=process._partition.gastric_units
    session.advance_to(8.)
    assert process.body.mass_exact_kg==Fraction(1,4) and process._partition.gastric_units<before
    session.set_actual_sleep(1,False,source_ref='synthetic-actual-wake')
    session.advance_to(9.)
    assert process.body.mass_exact_kg==Fraction(1,4)
    session.resume(1)
    session.advance_to(10.)
    assert process.body.mass_exact_kg==Fraction(3,8) and conserved(session)==1


def test_day_boundary_does_not_refill_cargo_or_restart_input_or_reset_body():
    session,process=scene(now=86399.)
    drink(session,duration=4.)
    session.advance_to(86401.)
    assert session.nature.day==1 and process.origin_seconds==86399.
    assert process.body.mass_exact_kg==Fraction(1,4) and conserved(session)==1
    assert len(process._segments)==1


def test_physical_material_units_are_used_without_a_hidden_volume_or_density_conversion():
    item=replace(water(),unit='synthetic-unit',mass_kg_per_unit=.25)
    session,process=scene(cargo=Fraction(4),item=item)
    drink(session,rate=1.,duration=1.)
    session.advance_to(.125)
    assert process.body._units['water']==Fraction(1,2)
    assert process.body.mass_exact_kg==Fraction(1,8) and conserved(session)==1


@pytest.mark.parametrize('change',['extra-water','missing-properties','changed-properties','body-replaced'])
def test_unsupported_body_changes_stop_before_any_other_session_clock_moves(change):
    session,process=scene()
    if change=='extra-water':
        process.body.accept(process.material,Fraction(1))
    elif change=='missing-properties':
        process.body._units['water']=Fraction(1)
    elif change=='changed-properties':
        process.body._materials['water']=replace(water(),source_ref='other')
    else:
        session.intake_bodies[1]=SwallowedMatter(1)
    before=pickle.dumps(session)
    with pytest.raises((GastricModelUnavailable,RuntimeError)):
        session.advance_to(1.)
    assert pickle.dumps(session)==before


def test_different_food_or_water_identity_does_not_use_the_free_water_kernel_or_grant_an_action():
    session,_=scene()
    item=Material('food','kg',1.,'synthetic-food',
        MaterialComposition((('water','0.8548'),),'synthetic-food-composition','Fixture','wet mass'))
    session.people[1].materials['food']=item
    session.people[1].inventory['food']=Fraction(1)
    before=pickle.dumps(session)
    with pytest.raises(GastricModelUnavailable,match='mixed'):
        drink(session,key='food')
    assert pickle.dumps(session)==before


def test_pure_preflight_stale_and_other_person_plans_cannot_commit_another_bodys_state():
    first,second=component(),component(2)
    before=pickle.dumps(first)
    plan=first.plan_interval(1.)
    assert pickle.dumps(first)==before
    other_before=pickle.dumps(second)
    with pytest.raises(GastricModelUnavailable,match='stale'):
        second.commit(plan)
    assert pickle.dumps(second)==other_before
    first.commit(plan)
    before=pickle.dumps(first)
    with pytest.raises(GastricModelUnavailable,match='stale'):
        first.commit(plan)
    assert pickle.dumps(first)==before


@pytest.mark.parametrize('units,rate',[(Fraction(-1),Fraction(1)),(1.,Fraction(1)),(Fraction(1),Fraction(0)),(Fraction(1),1.)])
def test_actual_exact_input_and_flow_are_required_instead_of_replacing_missing_values(units,rate):
    process=component()
    before=pickle.dumps(process)
    with pytest.raises(ValueError):
        process.plan_interval(1.,incoming_material=process.material,incoming_units=units,units_per_second=rate)
    assert pickle.dumps(process)==before


def test_an_input_cannot_arrive_before_its_actual_performed_flow_time():
    process=component()
    before=pickle.dumps(process)
    with pytest.raises(GastricModelUnavailable,match='performed'):
        process.plan_interval(1.,incoming_material=process.material,incoming_units=Fraction(2),units_per_second=Fraction(1))
    assert pickle.dumps(process)==before


def test_validity_scope_is_not_restarted_by_a_later_drink_and_failure_preflights_other_actors():
    session,process=scene(profile=kinetics(valid=10.))
    drink(session,duration=2.)
    session.advance_to(2.)
    session.advance_to(8.)
    drink(session,duration=8.,ref='later')
    session.start_wait(2,duration_seconds=100.,choice_ref='other-selected-wait')
    before=pickle.dumps(session)
    with pytest.raises(GastricModelUnavailable,match='validity'):
        session.advance_to(11.)
    assert pickle.dumps(session)==before and process.origin_seconds==0.


@pytest.mark.parametrize('x',['1e-15','1e-8','0.5','1','30'])
def test_uniform_flow_kernel_matches_decimal_reference_without_cancellation_or_mass_creation(x):
    # Choose half_time=ln(2) so the exponent is the represented duration.
    duration=float(x)
    process=component(profile=kinetics(half=math.log(2.),valid=100.))
    part=apply_input(process,end=duration,units=Fraction(1),rate=Fraction(1)/Fraction(duration))
    with localcontext() as ctx:
        ctx.prec=80
        d=Decimal.from_float(duration)
        expected=(1-(-d).exp())/d
    assert float(part.gastric_units)==pytest.approx(float(expected),rel=3.e-15,abs=0.)
    assert part.gastric_units+part.passed_pylorus_units==1
    assert part.gastric_units>0 and part.passed_pylorus_units>0


def test_sub_float_material_mass_and_small_positive_passage_are_retained_as_exact_portions():
    process=component(profile=kinetics(half=math.log(2.),valid=1.))
    incoming=Fraction(1,10**400)
    part=apply_input(process,end=1.e-300,units=incoming,rate=incoming/Fraction(1.e-300))
    assert 0<part.passed_pylorus_units<part.gastric_units<incoming
    assert part.gastric_units+part.passed_pylorus_units==incoming
    assert process.body.mass_exact_kg==incoming


def test_numerical_inability_to_keep_a_positive_remainder_does_not_fabricate_emptying():
    process=component(profile=kinetics(half=1.e-300,valid=10.))
    before=pickle.dumps(process)
    with pytest.raises(GastricModelUnavailable,match='remaining'):
        process.plan_interval(2.,incoming_material=process.material,incoming_units=Fraction(1),units_per_second=Fraction(1))
    assert pickle.dumps(process)==before
