"""Actual passive heat -> selected thermal prediction -> imperfect private memory.

Every operation is explicitly supplied by a diagnostic command fixture.
Synthetic body/basis/reference values are not calibrated human founders.
"""
import pickle

import pytest

from body_mass import BodyMass, BodyMassMeasurement
from individual_control import (AttendThermal, BindWorking, CancelThermal, DecisionPending,
    EncodeMemory, RecallMemory, RetrieveWorking, Wait)
from oral_intake import SwallowedMatter
from thermal_body import (PassiveThermalProfile, SkinHeatExchange, ThermalBody,
    ThermalBodyInitialization, ThermalEnvironment, ThermalModelUnavailable, ThermalSkinInitialization)
from thermal_response import SkinMeanBasis, published_hand_profile
from thermal_sensation import (ThermalSense, thermal_representation,
    thermal_representation_space, thermal_state_from_current)
from test_cued_memory import FixtureChooser, memory
from test_load_sensation import scene as load_scene
from working_memory import AssociativeWorkingStore, WorkingStoreProfile

SITE='hand-dorsum'


def thermal_initialization():
    return ThermalBodyInitialization('50',3500.,310.15,(
        ThermalSkinInitialization(SITE,'5',3500.,306.15),
        ThermalSkinInitialization('trunk','15',3500.,307.15)),
        'synthetic-body-thermal-partition','Software test, not measured human tissue masses/capacities')


def thermal_profile(*,valid=1000.):
    return PassiveThermalProfile((SkinHeatExchange(SITE,2.,.1,5.,.9),
        SkinHeatExchange('trunk',20.,.8,5.,.9)),valid,
        'synthetic-passive-heat-profile','Fixed passive approximation, no metabolism or thermoregulation')


def add_thermal(session,*,person=1,valid=1000.,response=None):
    if person not in session.intake_bodies:session.attach_intake_body(person,SwallowedMatter(person))
    if person not in session.body_masses:
        session.attach_body_mass(person,BodyMass(person,body=session.intake_bodies[person],
            measurement=BodyMassMeasurement('70','synthetic-measurement','Fixture measurement only'),
            at_seconds=session.now_seconds))
    if session.thermal_environment is None:
        session.attach_thermal_environment(ThermalEnvironment(295.15,290.15,
            'synthetic-distinct-air-and-radiant-bath','Explicit fixed external reservoir; no generated daily weather'))
    body=ThermalBody(person,body_mass=session.body_masses[person],initialization=thermal_initialization(),
        profile=thermal_profile(valid=valid),environment=session.thermal_environment,now_seconds=session.now_seconds)
    session.attach_thermal_body(person,body)
    basis=SkinMeanBasis('synthetic-two-site-basis',((SITE,'0.1'),('trunk','0.9')),
        'synthetic-weights','Not the verified original seven-site human measurement protocol')
    response=published_hand_profile(site=SITE,local_neutral_celsius=33.,mean_neutral_celsius=33.9,
        measurement_basis_ref=basis.reference,
        applicability='Published cohort law with SYNTHETIC references/basis; not human calibration') if response is None else response
    sense=ThermalSense(person,profile=response,mean_skin_basis=basis,now_seconds=session.now_seconds)
    session.attach_thermal_sense(person,sense)
    return body,sense


def scene(*,valid=1000.,stock=100.,response=None):
    session,control=load_scene(stock)
    body,sense=add_thermal(session,valid=valid,response=response)
    control.connect(1,FixtureChooser([]))
    control.connect(2,FixtureChooser([Wait(1000.,'explicit-other-wait')]))
    return session,control,body,sense


def command(control,intent):
    control.controllers[1].intents=[intent]
    control.request_decision(1,source_ref='explicit-command-fixture:'+intent.choice_ref)
    control.choose_all()


def thermal_observation(control):
    return next(m for m in control.view(1).messages
        if m.kind=='observation' and m.content.get('sensation')=='local-thermal')


def prepared_memory_connection(*,stock=100.):
    session,control,body,sense=scene(stock=stock)
    session.attach_memory_process(1,memory())
    profile=WorkingStoreProfile(2,1,1.,1.,.5,'synthetic-working-store',
        'Synthetic binding dynamics, no human attention model',thermal_representation_space(SITE))
    session.attach_working_store(1,AssociativeWorkingStore(1,profile=profile,now_seconds=0.))
    command(control,AttendThermal(1.,'first-attention'))
    assert control.advance_to(1.)==1.
    observed=thermal_observation(control)
    first=observed.content['prediction']
    command(control,BindWorking(thermal_representation(control.view(1),observed.reference,site=SITE),
        (1.,0.),1.,'selected-thermal-binding'))
    control.advance_to(2.)
    command(control,RetrieveWorking((1.,0.),'actual-working-retrieval'))
    control.advance_to(2.5)
    view=control.view(1)
    recalled=next(m for m in view.messages if m.kind=='recollection')
    state=thermal_state_from_current(view,recalled.reference,site=SITE)
    reconstructed=state.features['local-thermal-impression-v1']['prediction']
    assert reconstructed!=first
    command(control,EncodeMemory(state,('thermal-place',),'thermal-episode','encode-reconstruction'))
    control.advance_to(3.5)
    command(control,Wait(1.,'explicit-passage'))
    control.advance_to(4.5)
    command(control,RecallMemory(('thermal-place',),'actual-episodic-recall'))
    return session,control,body,sense,first,reconstructed


def finish_memory_connection(control):
    model=control.session.memory_processes[1]
    control.advance_to(model.pending.ready_at)
    recalled=next(m for m in control.view(1).messages if m.kind=='recollection')
    assert recalled.content['recalled'] is True
    return recalled.content['impression']['local-thermal-impression-v1']['prediction']


def test_passive_heat_is_actual_native_mass_physics_and_not_automatic_attention_or_memory():
    session,control,body,sense=scene()
    initial=body.check_interval(0.)
    assert control.view(1).messages==control.view(2).messages==()
    command(control,Wait(2.,'explicit-physical-time'))
    control.advance_to(1.)
    state=body.check_interval(1.)
    assert state.skin_temperatures_kelvin!=initial.skin_temperatures_kelvin
    assert state.core_temperature_kelvin!=session.thermal_environment.air_temperature_kelvin
    assert abs(state.energy_residual_j)<=state.energy_tolerance_j
    assert sense.pending is None and sense.history==[] and control.view(1).messages==()
    assert session.represented_body_mass_kg(1)==70


def test_selected_thermal_input_contains_no_physical_truth_comfort_reward_or_assigned_action():
    session,control,body,sense=scene()
    command(control,AttendThermal(1.,'selected-attention'))
    control.advance_to(.5)
    assert control.view(1).messages==()
    control.advance_to(1.)
    message=thermal_observation(control)
    assert set(message.content)=={'sensation','site','prediction','request_ref'}
    assert message.content['site']==SITE
    assert message.content['prediction']==sense.profile.predict(sense.check_physical_snapshot(
        session._thermal_snapshot(1,body.check_interval(1.))))
    assert control.view(2).messages==() and session.people[1].actions.clock.action is None


def test_heat_to_private_working_reconstruction_and_actual_episodic_recall_checkpoint():
    session,control,body,sense,original,reconstructed=prepared_memory_connection()
    restored=pickle.loads(pickle.dumps(control))
    deadline=session.memory_processes[1].pending.ready_at
    control.advance_to((session.now_seconds+deadline)/2.)
    assert finish_memory_connection(control)==finish_memory_connection(restored)==reconstructed
    assert reconstructed!=original
    assert body.audit_state()==restored.session.thermal_bodies[1].audit_state()
    assert control.decisions==restored.decisions and control.delivered==restored.delivered
    assert session.people[2].inventory=={} and control.view(2).messages==()
    command(control,AttendThermal(1.,'new-current-attention'))
    control.advance_to(session.now_seconds+1.)
    current=thermal_observation(control).content['prediction']
    assert current!=reconstructed
    trace=session.memory_processes[1].audit_state()['traces'][0]
    assert trace['impression']['local-thermal-impression-v1']['prediction']==reconstructed


def test_observers_and_clock_partition_do_not_change_thermal_receipt_or_body():
    session,control,body,_=scene()
    command(control,AttendThermal(1.,'selected-attention'))
    restored=pickle.loads(pickle.dumps(control))
    control.advance_to(1.)
    for target in (.1,.25,.75,1.):
        before=pickle.dumps(restored)
        restored.session.thermal_bodies[1].audit_state()
        restored.view(1)
        assert pickle.dumps(restored)==before
        restored.advance_to(target)
    assert thermal_observation(control)==thermal_observation(restored)
    assert body.audit_state()==restored.session.thermal_bodies[1].audit_state()


def test_sleep_interrupts_attention_without_stopping_passive_heat_or_restarting_sensation():
    from test_sleep_physiology import body as sleep_body
    session,control,body,sense=scene()
    session.attach_sleep_process(1,sleep_body())
    command(control,AttendThermal(2.,'selected-attention'))
    control.advance_to(.5)
    session.set_actual_sleep(1,True,source_ref='explicit-diagnostic-sleep')
    assert sense.pending is None and not sense.history[-1].completed
    control.advance_to(1.)
    assert body.now_seconds==1. and control.view(1).messages==()
    session.set_actual_sleep(1,False,source_ref='explicit-diagnostic-wake')
    assert sense.pending is None
    with pytest.raises(DecisionPending):control.advance_to(2.)


@pytest.mark.parametrize('component',['body','sense'])
def test_both_new_clocks_reject_out_of_band_progress_before_private_view(component):
    session,control,body,sense=scene()
    state=body.check_interval(.5)
    if component=='body':body.advance_to(.5)
    else:sense.advance_to(.5,session._thermal_snapshot(1,state))
    before=pickle.dumps(control)
    with pytest.raises(RuntimeError,match='clock'):control.view(1)
    assert pickle.dumps(control)==before


@pytest.mark.parametrize('failure',['scope','archive'])
def test_unsupported_thermal_completion_rejects_before_physical_memory_and_other_work_commits(failure):
    session,control,body,sense=scene(valid=.25 if failure=='scope' else 1000.)
    command(control,AttendThermal(1.,'selected-attention'))
    if failure=='archive':
        session.people[1].actions.experiences._append('thermal:1:1',0.,'observation',
            'old-checkpoint-input',0.,{'old':'conflicting record'})
        control.controllers[1].intents=[None]
        control.choose_all()
    before=pickle.dumps(control)
    with pytest.raises((RuntimeError,ValueError)):control.advance_to(1.)
    assert pickle.dumps(control)==before and body.now_seconds==sense.now_seconds==0.


def test_native_isothermal_water_and_changing_temperature_require_a_real_joint_model():
    from native_water import NativeWaterExchange,NativeWaterUnavailable
    from test_native_water_session import initialization,membrane,scene as native_scene
    session,_,_,_=scene()
    native=NativeWaterExchange(1,body_mass=session.body_masses[1],initialization=initialization(),
        profile=membrane(),now_seconds=0.)
    with pytest.raises(NativeWaterUnavailable,match='Joint'):session.attach_native_water(1,native)
    other,_,_=native_scene()
    with pytest.raises(ThermalModelUnavailable,match='transport'):add_thermal(other)


def test_new_optional_processes_are_not_invented_for_old_checkpoints():
    session,control=load_scene()
    del session.thermal_bodies,session.thermal_senses,session.thermal_environment
    control.connect(1,FixtureChooser([Wait(2.,'explicit-one')]))
    control.connect(2,FixtureChooser([Wait(2.,'explicit-two')]))
    control=pickle.loads(pickle.dumps(control));control.choose_all();control.advance_to(1.)
    assert not hasattr(control.session,'thermal_bodies') and not hasattr(control.session,'thermal_senses')


def test_hidden_stock_does_not_change_unreceived_thermal_sensation_or_recollection():
    results=[]
    for stock in (100.,10000.):
        session,control,body,sense,first,reconstructed=prepared_memory_connection(stock=stock)
        answer=finish_memory_connection(control)
        results.append((first,reconstructed,answer,body.audit_state(),control.decisions,control.controllers[1].views))
    assert results[0]==results[1]


@pytest.mark.parametrize('route',['observe','hear'])
def test_external_inputs_cannot_claim_thermal_recorder_namespace(route):
    from personal_experience import ExperienceArchive
    archive=ExperienceArchive(1)
    with pytest.raises(ValueError,match='namespace'):
        if route=='observe':archive.observe(recipient=1,reference='thermal:1:1',at=0.,source_ref='external',source_at=0.,content={})
        else:archive.hear(recipient=1,speaker=2,reference='thermal:1:1',at=0.,communication_ref='external',spoken_at=0.,content={})
    assert archive.records==()
