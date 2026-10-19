"""Synthetic physical fixtures: source algebra, ownership and actual memory path.

These tests fit no human physiology or endogenous attention/decision model.
"""
from dataclasses import replace
import math
import pickle

import pytest

from body_mass import BodyMass, BodyMassMeasurement
from oral_intake import SwallowedMatter
from thermal_body import (ThermalBody,ThermalBodyInitialization,ThermalSkinInitialization,
    ThermalEnvironment,PassiveThermalProfile,SkinHeatExchange)
from thermal_response import SkinMeanBasis,ThermalResponseInput
from thermal_body_inputs import published_site,ThermalBodyInputs
from overall_thermal_response import SITES,OverallThermalUnavailable


def fixture(person=1,*,temperature=308.15,bath=306.15):
    sites=tuple(s for s in SITES if s!='breathing-zone')
    mass=BodyMass(person,body=SwallowedMatter(person),
        measurement=BodyMassMeasurement('70','synthetic-mass','Not human calibration'),at_seconds=0.)
    initialization=ThermalBodyInitialization('52',3500.,temperature,
        tuple(ThermalSkinInitialization(s,'1',3500.,temperature) for s in sites),
        'synthetic-18-skin-partition','Software test only, not measured anatomy')
    profile=PassiveThermalProfile(tuple(SkinHeatExchange(s,.1,.01,1.,.1) for s in sites),
        100.,'synthetic-exchange','No metabolism, regulation, clothing or exercise')
    body=ThermalBody(person,body_mass=mass,initialization=initialization,profile=profile,
        environment=ThermalEnvironment(bath,bath,'synthetic-bath','External fixed test reservoir'),now_seconds=0.)
    basis=SkinMeanBasis('synthetic-mean',(('chest','1'),),'synthetic-one-site-weight',
        'Deliberately synthetic, NOT the original seven-site Hardy-DuBois protocol')
    bindings=tuple(published_site(report_site=s,physical_site='face' if s=='breathing-zone' else s,
        local_neutral_celsius=33.,mean_neutral_celsius=33.,measurement_basis_ref=basis.reference,
        applicability='Synthetic references and anatomy, not calibrated human reports') for s in SITES)
    return body,basis,bindings,ThermalBodyInputs(person,body=body,bindings=bindings,
        mean_skin_basis=basis,applicability='Conditional physical software example only')


# Independently transcribed source rows, not imported runtime coefficient data.
ROWS=[('head',(.4,.2,3.9,.2,543,90,0)),('face',(.15,.1,.7,.1,37,105,-2289)),
    ('breathing-zone',(.1,.2,.6,.2,68,741,0)),('neck',(.4,.15,1.25,.15,173,217,0)),
    ('chest',(.35,.1,1.,.1,39,136,-2135)),('back',(.3,.1,1.,.1,88,192,-4054)),
    ('pelvis',(.2,.15,.4,.15,75,137,-5053)),('left-upper-arm',(.3,.1,.4,.1,156,167,0)),
    ('right-upper-arm',(.3,.1,.4,.1,156,167,0)),('left-lower-arm',(.3,.1,.7,.1,144,125,0)),
    ('right-lower-arm',(.3,.1,.7,.1,144,125,0)),('left-hand',(.2,.15,.45,.15,19,46,0)),
    ('right-hand',(.2,.15,.45,.15,19,46,0)),('left-thigh',(.2,.1,.3,.1,151,263,0)),
    ('right-thigh',(.2,.1,.3,.1,151,263,0)),('left-lower-leg',(.3,.1,.4,.1,206,212,0)),
    ('right-lower-leg',(.3,.1,.4,.1,206,212,0)),('left-foot',(.25,.15,.25,.15,109,162,0)),
    ('right-foot',(.25,.15,.25,.15,109,162,0))]


@pytest.mark.parametrize('site,row',ROWS)
@pytest.mark.parametrize('local,rate',[(31.,-.001),(35.,.002)])
def test_each_source_row_matches_independent_logistic_and_derivative_expression(site,row,local,rate):
    b=published_site(report_site=site,physical_site='explicit-measurement',local_neutral_celsius=33.,
        mean_neutral_celsius=33.,measurement_basis_ref='basis',applicability='Synthetic references')
    c1,k1=(row[:2] if local<33. else row[2:4]);c2=row[4] if rate<0 else row[5]
    expected=8/(1+math.exp(-(c1*(local-33.)+k1*((local-33.)-(34.-33.)))))-4+c2*rate+row[6]*.0001
    actual=b.profile.predict(ThermalResponseInput('explicit-measurement',local,34.,rate,.0001,'basis'))
    assert actual==pytest.approx(expected,abs=3.e-15)


def test_actual_owned_heat_supplies_full_frame_and_source_overall_without_mutation():
    body,basis,bindings,bank=fixture()
    before=pickle.dumps(bank)
    frame=bank.preview_frame(3.,request_ref='backend-preview')
    overall=bank.preview_overall(3.,request_ref='backend-preview')
    state=body.check_interval(3.)
    assert len(frame.votes)==19 and len(state.skin_temperatures_kelvin)==18
    assert all(v.person==1 and v.at_seconds==3. for v in frame.votes)
    assert 2.<overall.prediction<4.
    assert pickle.dumps(bank)==before and body.now_seconds==0.
    assert abs(state.energy_residual_j)<=state.energy_tolerance_j
    values={v.site:v.prediction for v in frame.votes}
    assert values['face']!=values['breathing-zone'] # same cheek, distinct fitted response
    assert values['head']!=values['chest']


def test_checkpoint_and_observer_partition_preserve_actual_inputs():
    body,_,_,bank=fixture()
    expected=bank.preview_frame(3.,request_ref='same')
    body.advance_to(1.)
    bank=pickle.loads(pickle.dumps(bank))
    for _ in range(3):bank.preview_frame(2.,request_ref='observer')
    bank.body.advance_to(3.)
    assert bank.preview_frame(3.,request_ref='same')==expected


@pytest.mark.parametrize('kind',['owner','body','basis','bindings','profile'])
def test_replaced_owned_connections_are_rejected_before_state_change(kind):
    body,basis,bindings,bank=fixture()
    if kind=='owner':bank.person=2
    elif kind=='body':bank.body=fixture(1)[0]
    elif kind=='basis':bank.mean_skin_basis=replace(basis)
    elif kind=='bindings':bank.bindings=tuple(reversed(bindings))
    else:object.__setattr__(bindings[0].profile,'c3_core',999.)
    before=pickle.dumps(bank)
    with pytest.raises(ValueError):bank.preview_frame(1.,request_ref='rejected')
    assert pickle.dumps(bank)==before


@pytest.mark.parametrize('kind',['missing','duplicate','fake-breath','merged-limbs','missing-mean','wrong-basis'])
def test_no_missing_inputs_or_anatomical_substitutions_are_filled(kind):
    body,basis,bindings,_=fixture()
    changed=list(bindings)
    if kind=='missing':changed.pop()
    elif kind=='duplicate':changed[-1]=changed[-2]
    elif kind=='fake-breath':
        index=SITES.index('breathing-zone')
        changed[index]=replace(changed[index],physical_site='neck',profile=replace(changed[index].profile,site='neck'))
    elif kind=='merged-limbs':
        index=SITES.index('right-hand')
        changed[index]=replace(changed[index],physical_site='left-hand',profile=replace(changed[index].profile,site='left-hand'))
    elif kind=='missing-mean':basis=replace(basis,weights=(('not-represented','1'),))
    else:basis=replace(basis,reference='different-basis')
    before=pickle.dumps(body)
    with pytest.raises(ValueError):ThermalBodyInputs(1,body=body,bindings=tuple(changed),mean_skin_basis=basis,applicability='Synthetic')
    assert pickle.dumps(body)==before


def test_body_changes_drive_predictions_but_neutral_overall_is_explicitly_unsupported():
    body,_,_,bank=fixture()
    first=bank.preview_frame(0.,request_ref='before')
    later=bank.preview_frame(20.,request_ref='after')
    assert [v.prediction for v in first.votes]!=[v.prediction for v in later.votes]
    _,_,_,neutral=fixture(temperature=306.15,bath=306.15)
    # Decimal Kelvin/Celsius conversion has ordinary binary rounding; this
    # near-neutral fixture is not an exactly zero affine difference.
    assert all(abs(v.prediction)<1.e-10 for v in neutral.preview_frame(0.,request_ref='neutral').votes)
    before=pickle.dumps(neutral)
    with pytest.raises(OverallThermalUnavailable):neutral.preview_overall(0.,request_ref='no-average')
    assert pickle.dumps(neutral)==before


def test_extreme_dynamic_response_is_not_clipped_into_report_scale():
    # Deliberately extreme synthetic radiant boundary produces an actual
    # derivative outside the reported coordinate. A 100K bath in this small
    # conductance fixture did not do so; expecting rejection there was wrong.
    body,_,_,bank=fixture(bath=2000.)
    before=pickle.dumps(bank)
    with pytest.raises(OverallThermalUnavailable,match='do not clip'):
        bank.preview_frame(0.,request_ref='outside-domain')
    assert pickle.dumps(bank)==before


@pytest.mark.parametrize('time',[True,-1.,float('nan'),float('inf'),2**60+1])
def test_bad_or_silently_rounded_time_cannot_create_input(time):
    body,_,_,bank=fixture()
    before=pickle.dumps(bank)
    with pytest.raises(ValueError):bank.preview_frame(time,request_ref='invalid')
    assert pickle.dumps(bank)==before


def test_nonhand_source_row_connects_actual_session_input_working_and_episodic_memory():
    from test_load_sensation import scene
    from test_cued_memory import FixtureChooser,memory
    from test_thermal_session import command
    from individual_control import AttendThermal,BindWorking,RetrieveWorking,EncodeMemory,RecallMemory,Wait
    from thermal_sensation import ThermalSense,thermal_representation_space,thermal_representation,thermal_state_from_current
    from working_memory import WorkingStoreProfile,AssociativeWorkingStore
    session,control=scene(100.)
    body,basis,bindings,bank=fixture()
    session.attach_intake_body(1,body.body_mass.body)
    session.attach_body_mass(1,body.body_mass)
    session.attach_thermal_environment(body.environment)
    session.attach_thermal_body(1,body)
    chest=next(b for b in bindings if b.report_site=='chest')
    sense=ThermalSense(1,profile=chest.profile,mean_skin_basis=basis,now_seconds=0.)
    session.attach_thermal_sense(1,sense)
    session.attach_memory_process(1,memory())
    session.attach_working_store(1,AssociativeWorkingStore(1,profile=WorkingStoreProfile(2,1,1.,1.,.5,
        'synthetic-binding','Not fitted human memory',thermal_representation_space('chest')),now_seconds=0.))
    control.connect(1,FixtureChooser([]))
    control.connect(2,FixtureChooser([Wait(100.,'explicit-other-wait')]))
    # Backend previews alone never enter either individual's memory or view.
    bank.preview_overall(1.,request_ref='backend-only')
    assert control.view(1).messages==control.view(2).messages==()
    command(control,AttendThermal(1.,'explicit-chest-attention'));control.advance_to(1.)
    view=control.view(1)
    observed=next(m for m in view.messages if m.kind=='observation')
    predicted=next(v.prediction for v in bank.preview_frame(1.,request_ref='compare-actual').votes if v.site=='chest')
    assert observed.content['prediction']==predicted
    assert set(observed.content)=={'sensation','site','prediction','request_ref'}
    command(control,BindWorking(thermal_representation(view,observed.reference,site='chest'),(1.,0.),1.,'bind'))
    control.advance_to(2.)
    command(control,RetrieveWorking((1.,0.),'retrieve'));control.advance_to(2.5)
    view=control.view(1);recalled=next(m for m in view.messages if m.kind=='recollection')
    state=thermal_state_from_current(view,recalled.reference,site='chest')
    reconstructed=state.features['local-thermal-impression-v1']['prediction']
    assert reconstructed!=predicted
    command(control,EncodeMemory(state,('chest-place',),'thermal-episode','encode'));control.advance_to(3.5)
    control=pickle.loads(pickle.dumps(control))
    command(control,RecallMemory(('chest-place',),'recall'))
    control.advance_to(control.session.memory_processes[1].pending.ready_at)
    recalled=next(m for m in control.view(1).messages if m.kind=='recollection')
    assert recalled.content['impression']['local-thermal-impression-v1']['prediction']==reconstructed
    assert not any(m.kind in ('observation','recollection') for m in control.view(2).messages)
