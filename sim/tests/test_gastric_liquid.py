"""Synthetic initial-liquid profiles; conservation/scope, not human calibration."""
from dataclasses import replace
from fractions import Fraction
import pickle

import pytest

from embodied_actions import EmbodiedSession, Material
from gastric_liquid import GastricLiquidBolus, GastricModelUnavailable, LiquidBolusKinetics
from material_composition import MaterialComposition
from oral_intake import IntakeProfile, SwallowedMatter
from plant_matter import PlantPartIdentity
from sleep_physiology import SleepHomeostat, adult_laboratory_reference
from test_ground_motion import Nature


def water():
    return Material('water','kg',1.,'synthetic-pure-water',
        MaterialComposition((('water','1'),),'synthetic-composition','Software fixture only','nonoverlapping wet mass'))


def kinetics(half=10.,valid=100.):
    return LiquidBolusKinetics(half,valid,'synthetic-bolus-kinetics','Software fixture, not fitted human data')


def initial_body(person=1,*,material=None,units=Fraction('0.24')):
    body = SwallowedMatter(person)
    body.accept(water() if material is None else material,units)
    return body


def bolus(*,person=1,body=None,now=0.,profile=None):
    return GastricLiquidBolus(person,body=initial_body(person) if body is None else body,
        material_key='water',kinetics=kinetics() if profile is None else profile,now_seconds=now,
        liquid_state_ref='explicitly-synthetic-free-liquid-water-state',
        initial_state_ref='explicit-already-swallowed-initial-bolus')


def scene(*,now=0.):
    session = EmbodiedSession(Nature())
    for person in (1,2):
        session.register(person,(2,1),carrying_capacity_kg=10.,body_source_ref='synthetic-body')
    session.advance_to(now)
    body = initial_body()
    session.attach_intake_body(1,body)
    process = bolus(body=body,now=now)
    session.attach_gastric_bolus(1,process)
    return session,process


def test_actual_existing_bolus_has_disjoint_half_time_portions_without_leaving_the_body():
    process = bolus()
    before = process.body.audit_state()
    part = process.advance_to(10.)
    assert part.gastric_units == part.passed_pylorus_units == Fraction('0.12')
    assert process.body.audit_state() == before
    assert process.audit_state()['mass_residual_exact'] == '0'
    assert not process.audit_state()['absorption_or_hydration_supplied']
    assert not process.audit_state()['conscious_fullness_or_thirst_supplied']


def test_fixed_origin_partition_and_checkpoint_do_not_depend_on_observer_intervals():
    full = bolus()
    split = pickle.loads(pickle.dumps(full))
    full.advance_to(25.)
    for time in (.125,1.,3.5,10.,12.,25.):
        prior = pickle.dumps(split)
        split.check_interval(time)
        split.audit_state()
        assert pickle.dumps(split) == prior
        split.advance_to(time)
    assert full.audit_state() == split.audit_state()
    assert full.body.mass_exact_kg == split.body.mass_exact_kg == Fraction('0.24')
    part = split.check_interval(30.)
    assert float(part.gastric_units) == pytest.approx(.03,rel=1.e-14,abs=0.)
    assert part.gastric_units+part.passed_pylorus_units == Fraction('0.24')


@pytest.mark.parametrize('now',[0.,100000000000.])
def test_absolute_origin_is_not_an_invention_date_or_a_claim_of_long_history(now):
    process = bolus(now=now)
    part = process.advance_to(now+10.)
    assert part.gastric_units == Fraction('0.12')


def test_passive_bodily_progress_assigns_no_activity_sensation_memory_or_energy():
    session,process = scene()
    session.advance_to(10.)
    assert process.audit_state()['gastric_mass_kg_exact'] == '3/25'
    for entry in session.people.values():
        assert entry.actions.selections == () and entry.actions.experiences.records == ()
        assert entry.inventory == {}
    assert session.outcomes == [] and session.people[2].actions.clock.now_seconds == 10.
    assert session.intake_bodies[1].mass_exact_kg == Fraction('0.24')


def test_two_people_have_separate_bodies_and_conditional_kinetics_without_sharing_contents():
    session,first = scene()
    second_body = initial_body(2)
    session.attach_intake_body(2,second_body)
    second = bolus(person=2,body=second_body,profile=kinetics(half=20.))
    session.attach_gastric_bolus(2,second)
    session.advance_to(10.)
    assert first.audit_state()['gastric_mass_kg_exact'] != second.audit_state()['gastric_mass_kg_exact']
    assert first.body is not second.body and first.body._units is not second.body._units
    assert first.body.mass_exact_kg == second.body.mass_exact_kg == Fraction('0.24')
    assert all(entry.actions.experiences.records == () for entry in session.people.values())


def test_selected_work_pause_and_actual_sleep_do_not_pause_the_conditional_body_process():
    session,process = scene()
    session.start_wait(1,duration_seconds=50.,choice_ref='explicit-wait-not-assigned-by-gut')
    session.advance_to(2.)
    session.pause(1)
    session.attach_sleep_process(1,SleepHomeostat(kinetics=adult_laboratory_reference(),
        initial_s=.2,sleeping=False,now_seconds=2.))
    session.set_actual_sleep(1,True,source_ref='synthetic-actual-sleep')
    restored = pickle.loads(pickle.dumps(session))
    session.advance_to(10.)
    for end in (4.,6.,10.):
        restored.advance_to(end)
    assert process.audit_state() == restored.gastric_boluses[1].audit_state()
    assert process.body is session.intake_bodies[1]
    assert restored.gastric_boluses[1].body is restored.intake_bodies[1]
    assert session.people[1].actions.clock.paused and session.people[1].actions.clock.performed_seconds == 2.


def test_day_boundary_has_no_refill_reset_automatic_meal_or_bodily_input():
    session,process = scene(now=86399.)
    session.advance_to(86409.)
    assert session.nature.day == 1 and process.now_seconds == 86409.
    assert process.check_interval(86409.).gastric_units == Fraction('0.12')
    assert session.people[1].actions.selections == ()
    assert session.intake_bodies[1].mass_exact_kg == Fraction('0.24')


def test_validity_failure_preflights_the_whole_session_without_inventing_complete_emptying():
    session,process = scene()
    session.start_wait(2,duration_seconds=1000.,choice_ref='another-person-selected-wait')
    before = pickle.dumps(session)
    with pytest.raises(GastricModelUnavailable,match='validity'):
        session.advance_to(101.)
    assert pickle.dumps(session) == before and process.now_seconds == 0.


def test_additional_ingestion_is_an_explicit_missing_model_before_action_selection():
    session,_ = scene()
    entry = session.people[1]
    entry.materials['water'] = water()
    entry.inventory['water'] = Fraction(1)
    before = pickle.dumps(session)
    with pytest.raises(GastricModelUnavailable,match='inflow'):
        session.start_ingestion(1,'water',profile=IntakeProfile(.1,'synthetic-rate','Fixture'),
            duration_seconds=1.,choice_ref='person-selected-more-drinking')
    assert pickle.dumps(session) == before


@pytest.mark.parametrize('change',['new-units','properties','body-owner','body-replacement'])
def test_external_body_changes_fail_before_other_physical_cognitive_or_nature_clocks(change):
    session,process = scene()
    if change == 'new-units':
        process.body.accept(water(),Fraction(1,10**400))
    elif change == 'properties':
        process.body._materials['water'] = replace(water(),source_ref='changed-properties')
    elif change == 'body-owner':
        process.body.person = 2
    else:
        session.intake_bodies[1] = initial_body()
    before = pickle.dumps(session)
    with pytest.raises((GastricModelUnavailable,RuntimeError)):
        session.advance_to(1.)
    assert pickle.dumps(session) == before


@pytest.mark.parametrize('case',['uncharacterized','food-water','plant-part','mixed'])
def test_a_food_water_fraction_or_unknown_material_does_not_become_a_free_water_bolus(case):
    item = water()
    if case == 'uncharacterized':
        item = replace(item,composition=None)
    elif case == 'food-water':
        item = replace(item,composition=MaterialComposition((('water','0.8548'),),
            'synthetic-food-record-use','Not free water','wet mass'))
    elif case == 'plant-part':
        item = replace(item,plant_part=PlantPartIdentity('synthetic-taxon','fruit','raw','fixture','Fixture only'))
    body = initial_body(material=item)
    if case == 'mixed':
        body.accept(Material('other-food','kg',1.,'fixture'),Fraction(1))
    with pytest.raises(GastricModelUnavailable):
        bolus(body=body)


def test_body_ownership_clock_and_active_ingestion_must_match_before_attachment():
    session = EmbodiedSession(Nature())
    for person in (1,2):
        session.register(person,(2,1),carrying_capacity_kg=10.,body_source_ref='synthetic')
    body = initial_body()
    session.attach_intake_body(1,body)
    for process in (bolus(now=1.,body=body),bolus(body=initial_body()),bolus(person=2)):
        before = pickle.dumps(session)
        with pytest.raises(ValueError,match='ownership'):
            session.attach_gastric_bolus(1,process)
        assert pickle.dumps(session) == before
    session.people[1].materials['water'] = water()
    session.people[1].inventory['water'] = Fraction(1)
    session.start_ingestion(1,'water',profile=IntakeProfile(.1,'synthetic','Fixture'),
        duration_seconds=1.,choice_ref='currently-drinking')
    before = pickle.dumps(session)
    with pytest.raises(ValueError,match='ownership'):
        session.attach_gastric_bolus(1,bolus(body=body))
    assert pickle.dumps(session) == before


@pytest.mark.parametrize('half,valid',[(0.,10.),(-1.,10.),(float('nan'),10.),(float('inf'),10.),(1.,0.)])
def test_no_missing_invalid_or_universal_default_kinetics_are_inserted(half,valid):
    with pytest.raises(ValueError):
        kinetics(half,valid)


@pytest.mark.parametrize('half,time',[(1.e300,1.e-300),(1.e-300,1.)])
def test_numerical_limits_do_not_become_a_zero_transfer_or_premature_empty_stomach(half,time):
    process = bolus(profile=kinetics(half=half))
    before = pickle.dumps(process)
    with pytest.raises(GastricModelUnavailable,match='resolved'):
        process.advance_to(time)
    assert pickle.dumps(process) == before
