"""Original attachment/delivery counterexamples, synthetic software fixtures."""
import pickle

import pytest

from cued_memory import CuedMemory, MemoryProfile
from embodied_actions import EmbodiedSession
from individual_control import IndividualControl
from learned_context_connection import LearnedContextConnection
from learned_trace_context import LearnedTraceContext, AssociationProfile
from personal_context import PersonalContext, ContextProfile
from test_ground_motion import Nature
from working_memory import LOAD_SIGNAL_SPACE


class NoChoice:
    def choose(self, view, current_context):
        return None


def scene():
    session = EmbodiedSession(Nature())
    session.register(1, (1, 1), carrying_capacity_kg=10., body_source_ref='synthetic-body')
    session.attach_memory_process(1, CuedMemory(1, profile=MemoryProfile(.5, 0., -2., .5, 1.,
        'synthetic-memory', 'Software only'), run_seed=9, now_seconds=0.))
    context = PersonalContext(1, profile=ContextProfile(.4, .5, ((1.,), (.1,)), (0., 1.),
        'synthetic-context', 'Software only'), initial_context=(1., 0.))
    profile = AssociationProfile(.3, .2, 'synthetic-basis', 'synthetic-association', 'Software only')
    return session, context, profile


def test_original_bypass_dedicated_delivery_requires_registered_candidate_before_connect():
    session, context, profile = scene()
    process = LearnedTraceContext(1, memory=session.memory_processes[1], context=context,
                                  profile=profile, _driver=session._memory_driver(1))
    connection = LearnedContextConnection(1, associations=process, chooser=NoChoice(),
                                          observation_space=LOAD_SIGNAL_SPACE)
    control = IndividualControl(session)
    graph = (session, control, context, process, connection)
    before = pickle.dumps(graph)
    with pytest.raises(ValueError):
        control.connect(1, connection)
    assert pickle.dumps(graph) == before


def test_original_bypass_aliased_empty_binding_registry_rejects_before_context_binding():
    session, context, profile = scene()
    session._learned_context_bindings = session.working_stores
    before = pickle.dumps((session, context))
    with pytest.raises(ValueError):
        session.check_private_state()
    assert pickle.dumps((session, context)) == before
    with pytest.raises(ValueError):
        session.attach_learned_context(1, context=context, profile=profile)
    assert pickle.dumps((session, context)) == before


@pytest.mark.parametrize('name',['learned_contexts','_learned_context_bindings'])
@pytest.mark.parametrize('other',['working_stores','memory_processes','_memory_drivers','comparison_processes'])
def test_either_new_registry_cannot_alias_another_engine_registry(name,other):
    session, context, profile = scene()
    setattr(session,name,getattr(session,other))
    before=pickle.dumps((session,context))
    with pytest.raises((ValueError,RuntimeError)):
        session.attach_learned_context(1,context=context,profile=profile)
    assert pickle.dumps((session,context))==before
