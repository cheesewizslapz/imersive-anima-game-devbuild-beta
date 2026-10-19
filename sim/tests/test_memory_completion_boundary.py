"""Real selected cognitive completions must preflight their recorder output.

Synthetic software profiles only; these fixtures do not model a production mind.
The internal archive insertion represents a restored conflicting record, not
permission for an individual to write engine-owned reference namespaces.
"""
import pickle

import pytest

from embodied_actions import EmbodiedSession
from experienced_learning import PerceivedState
from individual_control import EncodeMemory, IndividualControl, RecallMemory, Wait
from test_cued_memory import FixtureChooser, memory
from test_ground_motion import Nature


def selected_pending(operation, owner, checkpoint):
    session = EmbodiedSession(Nature())
    for person in (1, 2):
        session.register(person, (2, 3), carrying_capacity_kg=100.,
                         body_source_ref="synthetic-software-body")
        session.attach_memory_process(person, memory(person, noise=.2))
    reference = f"seen-{owner}"
    session.receive_observation(owner, reference=reference,
                                source_ref="synthetic-personal-observation", source_at=0.,
                                content={"place": f"person-{owner}-impression"})
    state = PerceivedState.encode({"place": f"person-{owner}-impression"}, evidence=(reference,))
    control = IndividualControl(session)
    for person in (1, 2):
        intents = ([EncodeMemory(state, ("place",), "trace", "encode"),
                    RecallMemory(("place",), "recall")] if person == owner else
                   [Wait(1000., "selected-concurrent-physical-wait")])
        control.connect(person, FixtureChooser(intents))
    control.choose_all()
    if operation == "recall":
        ready = session.memory_processes[owner].pending.ready_at
        assert control.advance_to(ready) == ready
        assert session.memory_processes[owner].history[-1].operation == "encode"
        control.choose_all()
        assert session.memory_processes[owner].pending.trace_key == "trace"
    if checkpoint:
        control = pickle.loads(pickle.dumps(control))
    session = control.session
    model = session.memory_processes[owner]
    assert model.pending.operation == operation
    assert session.people[3-owner].actions.clock.action is not None
    assert model.pending.ready_at > session.now_seconds
    return control, model.pending.ready_at


@pytest.mark.parametrize("operation", ["encode", "recall"])
@pytest.mark.parametrize("owner", [1, 2])
@pytest.mark.parametrize("checkpoint", [False, True])
def test_original_bypass_completion_archive_collision_is_precommit(operation, owner, checkpoint):
    control, ready = selected_pending(operation, owner, checkpoint)
    session = control.session
    model = session.memory_processes[owner]
    reference = f"cognition:{owner}:{len(model.history)+1}"
    session.people[owner].actions.experiences._append(
        reference, session.now_seconds, "observation", "restored-other-record",
        session.now_seconds, {"notice": "conflicting restored record"})
    before = pickle.dumps(control)
    # Drive the already selected interval directly: the restored collision is
    # backend recorder state, and must not trigger a fresh chooser call.
    with pytest.raises(ValueError):
        session.advance_to(ready)
    assert pickle.dumps(control) == before, (
        "A rejected cognitive-completion recorder collision committed part of "
        "the physical/cognitive/session graph")


@pytest.mark.parametrize("operation", ["encode", "recall"])
@pytest.mark.parametrize("owner", [1, 2])
def test_existing_exact_completion_record_is_idempotent_and_does_not_redraw(operation, owner):
    control, ready = selected_pending(operation, owner, True)
    clean = pickle.loads(pickle.dumps(control))
    assert clean.advance_to(ready) == ready
    expected = clean.session.people[owner].actions.experiences.records[-1]
    assert expected.reference.startswith(f"cognition:{owner}:")
    archive = control.session.people[owner].actions.experiences
    archive._records[expected.reference] = expected
    model = control.session.memory_processes[owner]
    rng_before = pickle.dumps(model.rng)
    assert control.advance_to(ready) == ready
    assert archive.by_ref(expected.reference) == expected
    assert sum(record.reference == expected.reference for record in archive.records) == 1
    assert pickle.dumps(model.rng) == rng_before
    assert model.history[-1].operation == operation
    if operation == "recall":
        assert model.history[-1].content["recalled"] is True
        assert model._traces["trace"].presentations == [0., 1.]


@pytest.mark.parametrize('fault',['archive','missing-selected-trace','malformed-trace-json'])
@pytest.mark.parametrize('checkpoint',[False,True])
def test_private_thermal_recall_failure_cannot_advance_body_path_memory_or_another_person(fault,checkpoint):
    from dataclasses import replace
    from test_spatial_thermal_memory import prepared_connection
    session,control,body,sense,received,reconstructed=prepared_connection()
    session.register(0,(2,1),carrying_capacity_kg=10.,body_source_ref='synthetic-other-body')
    session.start_wait(0,duration_seconds=100.,choice_ref='explicit-concurrent-physical-wait')
    model=session.memory_processes[1]
    if fault=='archive':
        session.people[1].actions.experiences._append(f'cognition:1:{len(model.history)+1}',
            session.now_seconds,'observation','conflicting-restored-input',session.now_seconds,{'old':'other event'})
    elif fault=='missing-selected-trace':
        model.pending=replace(model.pending,trace_key='missing-restored-selection')
    else:
        model._traces[model.pending.trace_key].features_json='{malformed-restored-json'
    if checkpoint:control=pickle.loads(pickle.dumps(control));session=control.session;model=session.memory_processes[1]
    before=pickle.dumps(control)
    with pytest.raises((ValueError,RuntimeError)):
        session.advance_to(model.pending.ready_at)
    assert pickle.dumps(control)==before


def test_memory_preflight_keeps_completed_recall_private_schema_and_actual_reconstruction():
    from test_spatial_thermal_memory import prepared_connection
    from test_thermal_session import finish_memory_connection
    session,control,body,sense,received,reconstructed=prepared_connection()
    model=session.memory_processes[1]
    plan=model.preview_completion(model.pending.ready_at,_driver=session._memory_driver(1))
    assert plan.event.content['impression']['local-thermal-impression-v1']['prediction']==reconstructed
    assert set(plan.event.content)=={'recalled','impression','request_ref'}
    assert finish_memory_connection(control)==reconstructed!=received
    current=next(message for message in control.view(1).messages if message.kind=='recollection')
    assert set(current.content)=={'recalled','impression','request_ref'}
