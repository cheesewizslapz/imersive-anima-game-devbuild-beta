"""Actual optional private receipt/encoding/reinstatement, no human chooser."""
from dataclasses import replace
from fractions import Fraction
import copy
import pickle

import pytest

from embodied_actions import EmbodiedSession
from experienced_learning import PerceivedState
from individual_control import (AttendThermal, BindWorking, CancelThinking, EncodeMemory,
    IndividualControl, RecallMemory, RetrieveWorking, Wait, WalkForward)
from learned_context_connection import LearnedContextConnection
from learned_trace_context import AssociationProfile, AssociationStateUnavailable, normalized_step
from personal_context import ContextProfile, PersonalContext, ContextOperationUnavailable
from thermal_sensation import thermal_representation, thermal_representation_space, thermal_state_from_current
from working_memory import AssociativeWorkingStore, WorkingStoreProfile, LOAD_SIGNAL_SPACE
from test_cued_memory import memory
from test_ground_motion import Nature
from test_spatial_thermal_memory import scene as spatial_scene
from test_thermal_session import SITE, thermal_observation


class ExplicitCommands:
    def __init__(self):self.intents=[];self.received=[]
    def choose(self, view, context):
        self.received.append((view,context))
        return self.intents.pop(0) if self.intents else None


def profile():
    return ContextProfile(.4,.5,((1.,),(.1,)),(0.,1.),
        'synthetic-context-projection','Software geometry, not thermal valence or human fit')


def attach(session, person, *, space=LOAD_SIGNAL_SPACE, site=None):
    session.attach_memory_process(person,memory(person,now=session.now_seconds,noise=.2))
    context=PersonalContext(person,profile=profile(),initial_context=(1.,0.))
    associations=session.attach_learned_context(person,context=context,profile=AssociationProfile(
        .3,.2,'synthetic-owned-context-basis','synthetic-association-fixture','Unfitted trace aggregate, no choice policy'))
    connection=LearnedContextConnection(person,associations=associations,chooser=ExplicitCommands(),
        observation_space=space,thermal_site=site)
    return associations,connection


def simple(people=(1,)):
    session=EmbodiedSession(Nature())
    for person in people:session.register(person,(1,1),carrying_capacity_kg=10.,body_source_ref='synthetic-body')
    control=IndividualControl(session);models={}
    for person in people:
        model,connection=attach(session,person);models[person]=model;control.connect(person,connection)
    return session,control,models


def select(control,intent,*,person=1):
    controller=control.controllers[person].chooser
    controller.intents.append(intent)
    reference=intent.choice_ref if intent is not None else 'explicit-receipt-'+str(len(controller.received))
    control.request_decision(person,source_ref=reference)
    return control.choose_all()


def observation(session,person=1,ref='seen',value=2.):
    session.receive_observation(person,reference=ref,source_ref='synthetic-received-observation',
        source_at=session.now_seconds,content={'sensation':'carried-load','reading':value,'request_ref':'explicit-sample-'+ref})
    return PerceivedState.encode({'believed-place':'same-impression'},evidence=(ref,))


def prepared_spatial():
    session,_,body,sense=spatial_scene()
    model,connection=attach(session,1,space=thermal_representation_space(SITE),site=SITE)
    session.attach_working_store(1,AssociativeWorkingStore(1,profile=WorkingStoreProfile(
        2,1,1.,1.,.5,'synthetic-working-profile','Unfitted working binding',thermal_representation_space(SITE)),now_seconds=0.))
    control=IndividualControl(session);control.connect(1,connection)
    select(control,WalkForward(20.,'selected-walk'));control.advance_to(10.)
    select(control,AttendThermal(1.,'selected-thermal-input'));control.advance_to(11.)
    received=thermal_observation(control)
    select(control,BindWorking(thermal_representation(control.view(1),received.reference,site=SITE),
        (1.,0.),1.,'selected-working-binding'));control.advance_to(12.)
    select(control,RetrieveWorking((1.,0.),'selected-working-readout'));control.advance_to(12.5)
    recalled=next(m for m in control.view(1).messages if m.kind=='recollection')
    state=thermal_state_from_current(control.view(1),recalled.reference,site=SITE)
    select(control,EncodeMemory(state,('walk-episode',),'owned-episode','selected-encode'))
    return session,control,model,received.content['prediction'],state.features['local-thermal-impression-v1']['prediction']


@pytest.mark.parametrize('checkpoint',[False,True])
def test_actual_walk_heat_working_encoding_start_context_and_recall_are_connected_once(checkpoint):
    session,control,model,raw,reconstructed=prepared_spatial()
    captured=model._encoding.values
    assert captured==model.context.current and raw!=reconstructed
    select(control,AttendThermal(.25,'selected-later-input'));control.advance_to(12.75)
    select(control,None)
    assert model.context.current!=captured and model._rows=={}
    if checkpoint:
        control=pickle.loads(pickle.dumps(control));session=control.session;model=session.learned_contexts[1]
    control.advance_to(13.5)
    row=model._rows['owned-episode']
    assert row.u==tuple(Fraction(.3)*Fraction(value) for value in captured)
    assert row.v==tuple(Fraction(.2)*Fraction(value) for value in captured) and row.completed_encodes==1
    assert row.trace is model.memory._traces['owned-episode']
    select(control,Wait(1.,'selected-delay'));control.advance_to(14.5)
    before=model.context.current;u,v,count=row.u,row.v,row.completed_encodes
    select(control,RecallMemory(('walk-episode',),'selected-recall'))
    ready=model.memory.pending.ready_at
    control.advance_to(ready)
    from learned_trace_context import direction
    assert model.context.current==pytest.approx(normalized_step(before,direction(u),.5))
    assert (row.u,row.v,row.completed_encodes)==(u,v,count)
    received=next(m for m in control.view(1).messages if m.kind=='recollection')
    assert set(received.content)=={'recalled','impression','request_ref'}
    assert received.content['impression']['local-thermal-impression-v1']['prediction']==reconstructed
    state=pickle.dumps(model.context)
    select(control,None)
    assert pickle.dumps(model.context)==state  # no raw recall projection or duplicate reinstatement
    assert model._reinstatements==1


@pytest.mark.parametrize('checkpoint',[False,True])
def test_actual_encoding_recorder_conflict_rejects_before_every_owned_and_physical_commit(checkpoint):
    session,control,models=simple((1,2));state=observation(session)
    control.controllers[1].chooser.intents.append(EncodeMemory(state,('place',),'key','encode'))
    control.controllers[2].chooser.intents.append(Wait(100.,'concurrent-explicit-wait'))
    control.choose_all();model=models[1]
    session.people[1].actions.experiences._append('cognition:1:1',0.,'observation','restored-conflict',0.,{'other':'record'})
    if checkpoint:control=pickle.loads(pickle.dumps(control));session=control.session;model=session.learned_contexts[1]
    before=pickle.dumps(control)
    with pytest.raises(ValueError):session.advance_to(model.memory.pending.ready_at)
    assert pickle.dumps(control)==before


@pytest.mark.parametrize('route',['selected-cancel','sleep-change','sleep-attachment'])
def test_cancel_and_both_sleep_routes_discard_start_capture_without_learning(route):
    from test_sleep_physiology import body as sleep_process
    session,control,models=simple();state=observation(session);model=models[1]
    if route=='sleep-change':session.attach_sleep_process(1,sleep_process())
    select(control,EncodeMemory(state,('place',),'key','encode'))
    assert model._encoding is not None
    if route=='selected-cancel':select(control,CancelThinking('selected-cancel'))
    elif route=='sleep-change':session.set_actual_sleep(1,True,source_ref='actual-sleep')
    else:
        process=sleep_process();process.set_actual_sleep(True,at_seconds=0.,source_ref='actual-initial-sleep')
        session.attach_sleep_process(1,process)
    assert model._encoding is None and model.memory.pending is None and model._rows=={}
    assert model.memory.history[-1].completed is False


@pytest.mark.parametrize('fault',['context-profile','partial-registry','copied-candidate','shared-context-array'])
def test_invalid_owned_context_connection_rejects_at_public_boundary_without_mutation(fault):
    session,control,models=simple((1,2));model=models[1]
    if fault=='context-profile':model.context.profile=replace(model.context.profile,source_ref='replaced-profile')
    elif fault=='partial-registry':del session._learned_context_bindings
    elif fault=='copied-candidate':session.learned_contexts[1]=copy.deepcopy(model)
    else:models[2].context._current=model.context._current
    before=pickle.dumps(control)
    with pytest.raises((ValueError,RuntimeError)):control.view(1)
    assert pickle.dumps(control)==before


def test_direct_bound_context_receipt_and_old_wrapper_cannot_become_second_writer():
    from personal_context import ContextualConnection
    session,control,models=simple();model=models[1]
    before=pickle.dumps(model.context)
    with pytest.raises(ContextOperationUnavailable):model.context.receive(control.view(1),())
    assert pickle.dumps(model.context)==before
    other=IndividualControl(session)
    with pytest.raises(ValueError):other.connect(1,ContextualConnection(1,profile=profile(),initial_context=(1.,0.),chooser=ExplicitCommands()))


def test_current_observation_receipt_and_observer_replays_are_not_automatic_encoding():
    session,control,models=simple();model=models[1];observation(session)
    select(control,None)
    assert model.context._updates==1 and model.memory._traces=={} and model._rows=={}
    before=pickle.dumps(control)
    for _ in range(3):control.view(1);model.audit_state();session.check_private_state()
    assert pickle.dumps(control)==before
    select(control,None)
    assert model.context._updates==1 and model.memory.pending is None


@pytest.mark.parametrize('checkpoint',[False,True])
def test_bad_later_observation_rejects_before_any_person_receives_context_or_memory(checkpoint):
    session,control,models=simple((1,2))
    observation(session,1,'first-valid',2.)
    observation(session,2,'second-invalid','not-a-numerical-reading')
    if checkpoint:control=pickle.loads(pickle.dumps(control))
    before=pickle.dumps(control)
    with pytest.raises((ValueError,RuntimeError)):control.choose_all()
    assert pickle.dumps(control)==before


def test_bad_later_encoding_intent_cannot_start_earlier_encoding_or_consume_control_input():
    session,control,models=simple((1,2))
    state=observation(session,1,'first-input');observation(session,2,'second-input')
    control.controllers[1].chooser.intents.append(EncodeMemory(state,('place',),'key1','encode1'))
    absent=PerceivedState.encode({'unreceived':'impression'},evidence=('not-in-private-view',))
    control.controllers[2].chooser.intents.append(EncodeMemory(absent,('place',),'key2','encode2'))
    prior=(copy.deepcopy(control.delivered),copy.deepcopy(control._used_choices),list(control.decisions),set(control._called))
    with pytest.raises(ValueError):control.choose_all()
    assert prior==(control.delivered,control._used_choices,control.decisions,control._called)
    assert all(model.memory.pending is None and model._encoding is None and model._rows=={} for model in models.values())
    assert models[1].context._updates==models[2].context._updates==1  # legitimate receipt preceded the rejected choices


def test_absent_old_optional_registries_stay_absent_until_explicit_attachment():
    session=EmbodiedSession(Nature());session.register(1,(1,1),carrying_capacity_kg=10.,body_source_ref='synthetic-body')
    del session.learned_contexts;del session._learned_context_bindings
    before=pickle.dumps(session);session.check_private_state()
    assert pickle.dumps(session)==before and not hasattr(session,'learned_contexts')
    model,connection=attach(session,1)
    assert session.learned_contexts[1] is model and model.context._engine_key is session._memory_driver(1)


@pytest.mark.parametrize('space,site',[(LOAD_SIGNAL_SPACE,None),(thermal_representation_space(SITE),SITE)])
def test_uninterpreted_modality_or_other_thermal_site_cannot_become_context_input(space,site):
    session=EmbodiedSession(Nature());session.register(1,(1,1),carrying_capacity_kg=10.,body_source_ref='synthetic-body')
    model,connection=attach(session,1,space=space,site=site)
    control=IndividualControl(session);control.connect(1,connection)
    session.receive_observation(1,reference='uninterpreted-thermal-site',source_ref='explicit-test-input',source_at=0.,
        content={'sensation':'local-thermal','site':'uninterpreted-other-site','prediction':2.,'request_ref':'other-site-sample'})
    select(control,None)
    assert model.context.current==(1.,0.) and model.context._updates==0 and model._rows=={}
