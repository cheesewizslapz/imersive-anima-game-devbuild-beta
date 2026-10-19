"""Conditional native-water integration; no fitted human thirst or chooser."""
from dataclasses import replace
from fractions import Fraction
import pickle

import pytest

from body_mass import BodyMass,BodyMassMeasurement
from individual_control import IndividualControl,Wait
from native_water import (IdealMembraneProfile,NativeWaterExchange,
                          NativeWaterInitialization,NativeWaterUnavailable)
from oral_intake import SwallowedMatter
from test_cued_memory import FixtureChooser
from test_gastric_inflow import scene as liquid_scene,drink
from test_sleep_physiology import body as sleep_body


def initialization(*,inside='20',outside='10',osmoles_inside='6.2',osmoles_outside='3'):
    return NativeWaterInitialization(inside,outside,osmoles_inside,osmoles_outside,
        'synthetic-explicit-native-state','Software fixture only; not measured human initial conditions',
        'Explicit effective impermeant particle amounts, not mass or a chemical dissociation assumption')


def membrane(*,valid=200000.):
    return IdealMembraneProfile(1.e-12,300.,1000.,valid,
        'synthetic-ideal-membrane','Ideal dilute isothermal baths, equal pressure, impermeant solutes; not a human fitted conductance')


def add_native(session,*,person=1,state=None,profile=None):
    if person not in session.intake_bodies:
        session.attach_intake_body(person,SwallowedMatter(person))
    mass=BodyMass(person,body=session.intake_bodies[person],measurement=BodyMassMeasurement(
        '70','synthetic-total-body-measurement','Software fixture; already includes initial retained swallowed matter'),
        at_seconds=session.now_seconds)
    session.attach_body_mass(person,mass)
    process=NativeWaterExchange(person,body_mass=mass,initialization=initialization() if state is None else state,
        profile=membrane() if profile is None else profile,now_seconds=session.now_seconds)
    session.attach_native_water(person,process)
    return process


def scene(*,state=None,profile=None):
    session,gastric=liquid_scene(profile=None)
    process=add_native(session,state=state,profile=profile)
    return session,process,gastric


def part(process):
    return process.check_interval(process.now_seconds)


def test_native_water_subdivides_existing_native_mass_and_is_not_an_additional_body_credit():
    session,p,gastric=scene()
    initial=part(p)
    assert initial.intracellular_water_kg+initial.extracellular_water_kg==30
    assert session.represented_body_mass_kg(1)==70
    assert session.represented_moving_mass_kg(1)==71
    assert gastric.body.mass_exact_kg==0
    session.advance_to(8.)
    later=part(p)
    assert later.intracellular_water_kg>initial.intracellular_water_kg
    assert later.extracellular_water_kg<initial.extracellular_water_kg
    assert later.intracellular_water_kg+later.extracellular_water_kg==30
    assert session.represented_body_mass_kg(1)==70 and gastric.body.mass_exact_kg==0


def test_actual_drinking_and_gastric_passage_do_not_silently_become_native_systemic_water():
    session,p,gastric=scene()
    drink(session)
    session.advance_to(4.)
    assert gastric.body.mass_exact_kg==Fraction(1,2)
    assert gastric._partition.passed_pylorus_units>0
    assert part(p).intracellular_water_kg+part(p).extracellular_water_kg==30
    assert session.represented_body_mass_kg(1)==Fraction('70.5')
    assert session.represented_moving_mass_kg(1)==71
    session.advance_to(8.)
    assert gastric.body.mass_exact_kg==1 and session.represented_body_mass_kg(1)==71
    assert part(p).intracellular_water_kg+part(p).extracellular_water_kg==30


def test_native_initialization_cannot_include_the_already_retained_gut_mass_again():
    from test_body_mass import scene as mass_scene
    session,mass,_=mass_scene(initial=Fraction(60))
    before=pickle.dumps(session)
    with pytest.raises((ValueError,NativeWaterUnavailable)):
        NativeWaterExchange(1,body_mass=mass,initialization=initialization(),profile=membrane(),now_seconds=0.)
    assert pickle.dumps(session)==before and mass.mass_exact_kg==70


def test_clock_partition_observer_and_checkpoint_preserve_internal_flow_and_actual_ingestion():
    first,p,_=scene(); drink(first)
    restored=pickle.loads(pickle.dumps(first))
    first.advance_to(8.)
    for end in (.25,1.,2.,3.5,4.,6.,8.):
        before=pickle.dumps(restored)
        restored.native_water[1].audit_state()
        restored.represented_body_mass_kg(1)
        assert pickle.dumps(restored)==before
        restored.advance_to(end)
    assert p.audit_state()==restored.native_water[1].audit_state()
    assert first.gastric_boluses[1].audit_state()==restored.gastric_boluses[1].audit_state()
    assert first.intake_bodies[1].audit_state()==restored.intake_bodies[1].audit_state()
    assert restored.native_water[1].body_mass is restored.body_masses[1]


def test_native_water_is_physiology_during_real_sleep_without_generated_feelings_or_commands():
    first,p,_=scene(); asleep=pickle.loads(pickle.dumps(first))
    asleep.attach_sleep_process(1,sleep_body())
    asleep.set_actual_sleep(1,True,source_ref='explicit-software-fixture-sleep')
    first.advance_to(10.); asleep.advance_to(10.)
    assert p.audit_state()==asleep.native_water[1].audit_state()
    assert all(entry.actions.clock.action is None for entry in asleep.people.values())
    assert asleep.people[1].actions.experiences.records==()


def test_validity_failure_precedes_world_body_and_other_person_work_commits():
    session,p,gastric=scene(profile=membrane(valid=1.))
    drink(session)
    control=IndividualControl(session)
    control.connect(1,FixtureChooser([None]))
    control.connect(2,FixtureChooser([Wait(10.,'explicit-other')]))
    control.choose_all()
    before=pickle.dumps((session,control.delivered,control.decisions))
    with pytest.raises(NativeWaterUnavailable):control.advance_to(2.)
    assert pickle.dumps((session,control.delivered,control.decisions))==before
    assert gastric.body.mass_exact_kg==0 and p.now_seconds==0.


def test_uninitialized_older_checkpoint_does_not_gain_a_native_process_or_water():
    session,gastric=liquid_scene()
    del session.native_water
    session=pickle.loads(pickle.dumps(session));session.advance_to(2.)
    assert not hasattr(session,'native_water') and session.intake_bodies[1].mass_exact_kg==0
    p=add_native(session)
    assert session.native_water[1] is p and p.now_seconds==2.


def test_broken_owner_or_shared_body_mass_cannot_be_attached_as_another_individual():
    session,p,_=scene()
    p.person=2
    with pytest.raises((ValueError,NativeWaterUnavailable)):session.attach_native_water(2,p)


def test_late_shared_private_state_is_rejected_before_view_or_time_progression():
    session,p,_=scene();second=add_native(session,person=2)
    # Deliberately foreign writable storage behind otherwise owned processes.
    p.extra_private=[];second.extra_private=p.extra_private
    control=IndividualControl(session)
    before=pickle.dumps(session)
    with pytest.raises(ValueError,match='share'):control.view(1)
    with pytest.raises(ValueError,match='share'):session.advance_to(1.)
    assert pickle.dumps(session)==before


def test_native_backend_state_is_not_observed_and_no_action_is_assigned_when_missing_a_mind():
    session,p,_=scene()
    control=IndividualControl(session)
    control.connect(1,FixtureChooser([Wait(2.,'explicit-one')]))
    control.connect(2,FixtureChooser([Wait(2.,'explicit-two')]))
    assert control.view(1).messages==control.view(2).messages==()
    control.choose_all();control.advance_to(1.)
    assert control.view(1).messages==control.view(2).messages==()
    assert part(p).intracellular_water_kg!=20


def test_wrong_native_clock_fails_before_committing_any_existing_physical_action():
    session,p,_=scene();drink(session);p.now_seconds=.5
    before=pickle.dumps(session)
    with pytest.raises(RuntimeError):session.advance_to(1.)
    assert pickle.dumps(session)==before


def test_replacing_the_original_body_mass_account_cannot_reset_native_water():
    session,p,_=scene();session.advance_to(1.)
    replacement=BodyMass(1,body=session.intake_bodies[1],measurement=BodyMassMeasurement(
        '70','synthetic-replacement','counterexample, not a represented native update'),at_seconds=1.)
    session.body_masses[1]=replacement
    before=pickle.dumps(session)
    with pytest.raises(NativeWaterUnavailable):session.advance_to(2.)
    assert pickle.dumps(session)==before


def test_day_boundary_does_not_refill_or_reset_the_native_pools():
    session,p,_=scene()
    # This fixture's gastric validity is short, so remove that unrelated
    # conditional process explicitly rather than extending its kinetics.
    del session.gastric_boluses[1]
    session.advance_to(86400.)
    assert session.nature.day==1 and p.now_seconds==86400.
    assert part(p).intracellular_water_kg+part(p).extracellular_water_kg==30
    assert part(p).intracellular_water_kg!=20 and session.represented_body_mass_kg(1)==70


def connected_native(*,osmoles_inside='6.2'):
    from test_load_sensation import scene as load_scene
    from test_working_memory import store
    from test_perceptual_comparison import process as comparison,LiveComparisonFixture
    from individual_control import CollectionBinding
    from embodied_actions import CollectionRate
    session,control=load_scene()
    native=add_native(session,state=initialization(osmoles_inside=osmoles_inside))
    session.attach_working_store(1,store())
    session.attach_comparison_process(1,comparison())
    control.connect(1,LiveComparisonFixture(),
        collection_binding=CollectionBinding('patch',CollectionRate(1.,'synthetic-explicit-rate')))
    control.connect(2,FixtureChooser([Wait(1000.,'explicit-other-wait')]))
    control.choose_all();control.advance_to(1.);control.choose_all()
    control.advance_to(2.);control.choose_all();control.advance_to(3.);control.choose_all()
    control.request_decision(1,source_ref='fixture-concurrent-sense');control.choose_all()
    control.request_decision(1,source_ref='fixture-concurrent-retrieval');control.choose_all()
    assert control.advance_to(100.)==4.
    control.choose_all()
    return session,control,native


def test_native_body_exchange_coexists_with_private_load_working_recall_comparison_and_checkpoint():
    from test_perceptual_comparison import finish
    session,control,native=connected_native()
    restored=pickle.loads(pickle.dumps(control))
    comparison=session.comparison_processes[1]
    control.advance_to((session.now_seconds+comparison.pending.ready_at)/2.)
    assert finish(control)==finish(restored)
    assert native.audit_state()==restored.session.native_water[1].audit_state()
    assert session.working_stores[1].audit_state()==restored.session.working_stores[1].audit_state()
    assert comparison.audit_state()==restored.session.comparison_processes[1].audit_state()
    assert control.delivered==restored.delivered and control.decisions==restored.decisions
    assert session.represented_body_mass_kg(1)==70
    assert part(native).intracellular_water_kg+part(native).extracellular_water_kg==30
    assert session.people[2].inventory=={} and control.view(2).messages==()


def test_unsupported_body_state_is_not_presented_as_felt_thirst_or_automatic_memory():
    from test_perceptual_comparison import finish
    results=[];native_states=[]
    for amount in ('6.2','6.3'):
        session,control,native=connected_native(osmoles_inside=amount)
        finish(control)
        native_states.append(part(native))
        results.append((control.controllers[1].seen,control.decisions,
                        session.working_stores[1].audit_state(),session.comparison_processes[1].audit_state()))
    assert native_states[0]!=native_states[1]
    assert results[0]==results[1]  # no represented osmotic receiver exists yet
