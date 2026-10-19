"""Encoding input is current experience/recollection, not perfect audit recall."""
from dataclasses import replace
import pickle

import pytest

from cued_memory import MemoryModelUnavailable
from experienced_learning import PerceivedState
from individual_control import EncodeMemory, MindMessage, MindView, Wait
from personal_experience import _encode
from test_cued_memory import FixtureChooser, memory, observed, scene


def empty(person=1):
    return MindView(person, (), None, False)


def request(model, state, ref="encode"):
    return model.request_encode(state=state, cue_tokens=("experience",), trace_key=ref, request_ref=ref)


def test_previous_receipt_is_not_current_input_or_automatic_recall():
    model = memory()
    old = observed(model)
    model.receive(empty())
    before = pickle.dumps(model)
    with pytest.raises(ValueError, match="current private input"):
        request(model, old)
    assert pickle.dumps(model) == before


def test_elapsed_time_without_another_input_cannot_make_old_raw_data_newly_encodable():
    model = memory()
    old = observed(model)
    model.advance_to(100.)
    before = pickle.dumps(model)
    with pytest.raises(ValueError, match="current private input"):
        request(model, old)
    assert pickle.dumps(model) == before


def test_mixing_current_and_old_evidence_does_not_smuggle_raw_history_into_encoding():
    model = memory()
    observed(model, reference="old")
    observed(model, reference="new")
    state = PerceivedState.encode({"mistaken-explanation": "allowed as an interpretation"}, evidence=("old", "new"))
    before = pickle.dumps(model)
    with pytest.raises(ValueError, match="current private input"):
        request(model, state)
    assert pickle.dumps(model) == before


@pytest.mark.parametrize("kind", ["observation", "report", "recollection", "own-action-finished"])
def test_current_received_impression_can_be_encoded_without_claiming_its_truth(kind):
    model = memory()
    view = MindView(1, (MindMessage("now", kind, _encode({"believed": "possibly wrong"})),), None, False)
    model.receive(view)
    state = PerceivedState.encode({"believed": "possibly wrong"}, evidence=("now",))
    request(model, state)
    event = model.advance_to(1.)
    assert event.completed and model.audit_state()["traces"][0]["impression"] == state.features


def test_a_real_elapsed_recollection_can_support_encoding_but_the_old_observation_cannot():
    model = memory()
    old = observed(model)
    request(model, old, "initial")
    model.advance_to(2.)
    model.request_recall(cue_tokens=("experience",), request_ref="recall")
    event = model.advance_to(model.pending.ready_at)
    view = MindView(1, (MindMessage("remembered-now", "recollection", event.encoded_content),), None, False)
    model.receive(view)
    recalled = PerceivedState.encode(event.content["impression"], evidence=("remembered-now",))
    request(model, recalled, "reconstructed")
    model.advance_to(model.pending.ready_at)
    assert len(model.audit_state()["traces"]) == 2
    model.receive(empty())
    with pytest.raises(ValueError, match="current private input"):
        request(model, old, "resurrect-old")


def test_selecting_encoding_holds_its_input_through_elapsed_processing_and_later_input():
    model = memory()
    state = observed(model)
    request(model, state)
    model.advance_to(.5)
    model.receive(empty())
    restored = pickle.loads(pickle.dumps(model))
    for branch in (model, restored):
        assert branch.advance_to(1.).completed
    assert model.audit_state() == restored.audit_state()
    assert model.audit_state()["traces"][0]["impression"] == state.features


def test_current_window_survives_checkpoint_and_queries_do_not_consume_or_rehearse_it():
    model = memory()
    state = observed(model)
    restored = pickle.loads(pickle.dumps(model))
    for branch in (model, restored):
        before = pickle.dumps(branch)
        for _ in range(5):
            branch.audit_state()
            branch.check_encode(state=state, cue_tokens=("experience",), trace_key="encode", request_ref="encode")
            branch.advance_to(branch.now_seconds)
        assert pickle.dumps(branch) == before
        request(branch, state)
        branch.advance_to(1.)
    assert model.audit_state() == restored.audit_state()


def test_invalid_input_does_not_partially_replace_a_valid_current_window():
    model = memory()
    state = observed(model)
    before = pickle.dumps(model)
    with pytest.raises(ValueError, match="individual"):
        model.receive(empty(2))
    changed = MindView(1, (MindMessage("seen", "observation", '{"changed":true}'),), None, False)
    with pytest.raises(ValueError, match="cannot change"):
        model.receive(changed)
    assert pickle.dumps(model) == before
    request(model, state)


def test_old_checkpoint_without_a_current_input_window_cannot_promote_audit_to_memory():
    model = memory()
    state = observed(model)
    model.__dict__.pop("_current_input", None)
    model.__dict__.pop("_current_input_at", None)
    restored = pickle.loads(pickle.dumps(model))
    before = pickle.dumps(restored)
    with pytest.raises(ValueError, match="current private input"):
        request(restored, state)
    assert pickle.dumps(restored) == before
    observed(restored, reference="newly-received")
    request(restored, PerceivedState.encode({"new": "impression"}, evidence=("newly-received",)))


def old_pending(model):
    # Simulate a checkpoint whose in-progress encoding predates the new
    # validation. No old evidence is silently declared freshly available.
    object.__delattr__(model.pending, "current_input_validated")


def test_old_unvalidated_pending_encoding_fails_without_advancing_any_cognitive_state():
    model = memory()
    request(model, observed(model))
    if hasattr(model.pending, "current_input_validated"):
        old_pending(model)
    before = pickle.dumps(model)
    with pytest.raises(MemoryModelUnavailable, match="current-input validation"):
        model.advance_to(1.)
    assert pickle.dumps(model) == before
    model.cancel(source_ref="explicit-cancel-old-request")
    assert model.pending is None and model.audit_state()["traces"] == []


def test_session_preflights_old_pending_encoding_before_any_person_or_world_advances():
    session, control, _, _ = scene()
    control.choose_all()
    model = session.memory_processes[1]
    if hasattr(model.pending, "current_input_validated"):
        old_pending(model)
    before = pickle.dumps(session)
    with pytest.raises(MemoryModelUnavailable, match="current-input validation"):
        session.advance_to(1.)
    assert pickle.dumps(session) == before


def test_normal_control_cannot_encode_a_previously_delivered_event_from_its_log():
    session, control, first, _ = scene()
    state = PerceivedState.encode({"place": "past-impression"}, evidence=("seen",))
    first.intents = [Wait(1., "chosen-wait"), EncodeMemory(state, ("place",), "trace", "late-encode")]
    control.choose_all()
    control.advance_to(1.)
    original_delivered = set(control.delivered[1])
    with pytest.raises(ValueError, match="current private input"):
        control.choose_all()
    assert control.delivered[1] == original_delivered
    assert session.memory_processes[1].pending is None
    assert session.memory_processes[1].audit_state()["traces"] == []
    assert session.people[1].inventory == {} and session.now_seconds == 1.
