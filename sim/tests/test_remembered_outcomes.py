"""Private remembered expectations; synthetic commands are not human choices."""
import math
import pickle

import pytest

from experienced_learning import PerceivedState
from individual_control import MindMessage, MindView, Wait
from personal_experience import _encode
from remembered_outcomes import (CurrentRecalledOutcomes, RememberedOutcomeConnection,
    SequenceImpression, load_sequence_from_current)
from test_cued_memory import memory
from test_working_memory import store
from test_load_sensation import scene
from embodied_actions import CollectionRate
from working_memory import LOAD_SIGNAL_SPACE


def message(ref, kind, content):
    return MindMessage(ref, kind, _encode(content))


def sequence(before=2., after=3., attempt="collect"):
    return SequenceImpression.encode(before={"load-impression": before}, attempt=attempt,
        after={"load-impression": after}, interpretation_ref="synthetic-subjective-sequence")


def recalled(impression, *, ref="recall", request="think", person=1):
    return MindView(person, (message(ref, "recollection", dict(recalled=True,
        impression=impression.content, request_ref=request)),), None, False)


def inputs(before=1.2):
    return MindView(1, (
        message("done", "own-action-finished", dict(action="collect", choice_ref="my-attempt")),
        message("after", "observation", dict(sensation="carried-load", reading=3., request_ref="attend")),
        message("before", "recollection", dict(working_representation=[before], request_ref="retrieve",
                                                representation_space=LOAD_SIGNAL_SPACE))),
        None, False)


def interpret(view):
    return load_sequence_from_current(view, remembered_before="before", completed_attempt="done",
        observed_after="after", interpretation_ref="synthetic-load-identity-transform")


def test_recalled_sequence_is_tentative_unranked_content_not_a_reward_or_truth_table():
    port = CurrentRecalledOutcomes(recalled(sequence()))
    outcomes = port.for_attempt(before={"load-impression": 2.}, attempt="collect")
    assert len(outcomes) == 1 and outcomes[0].impression.after == {"load-impression": 3.}
    assert outcomes[0].source_kind == "recollection" and outcomes[0].message_ref == "recall"
    assert port.for_attempt(before={"load-impression": 7.}, attempt="collect") == ()
    assert port.for_attempt(before={"load-impression": 2.}, attempt="drink") == ()
    assert set(vars(port)) == {"person", "outcomes"}
    assert not hasattr(outcomes[0], "probability") and not hasattr(outcomes[0], "trace_key")


def test_old_expectations_do_not_persist_into_a_view_with_failed_or_no_recall():
    assert CurrentRecalledOutcomes(recalled(sequence())).outcomes
    failed = message("failure", "recollection", dict(recalled=False, impression=None, request_ref="miss"))
    assert CurrentRecalledOutcomes(MindView(1, (failed,), None, False)).outcomes == ()
    assert CurrentRecalledOutcomes(MindView(1, (), None, False)).outcomes == ()


def test_mistaken_recall_is_not_corrected_and_conflicting_recollections_are_not_averaged():
    first = recalled(sequence(after=-7.)).messages[0]
    other = recalled(sequence(after=20.), ref="other", request="other-request").messages[0]
    port = CurrentRecalledOutcomes(MindView(1, (first, other), None, False))
    assert [o.impression.after for o in port.outcomes] == [{"load-impression": -7.}, {"load-impression": 20.}]
    assert len(port.for_attempt(before={"load-impression": 2.}, attempt="collect")) == 2


def test_replaying_same_current_message_is_not_another_recollection_or_new_encounter():
    one = recalled(sequence()).messages[0]
    assert len(CurrentRecalledOutcomes(MindView(1, (one, one), None, False)).outcomes) == 1
    # Distinct recall events can recall the same underlying episode. No hidden
    # trace lookup, encounter count, probability or confidence is derived.
    two = recalled(sequence(), ref="again", request="again").messages[0]
    assert len(CurrentRecalledOutcomes(MindView(1, (one, two), None, False)).outcomes) == 2


def test_changed_duplicate_reference_is_rejected_without_mutating_the_view():
    one, two = recalled(sequence()).messages[0], recalled(sequence(after=9.)).messages[0]
    view = MindView(1, (one, two), None, False)
    before = pickle.dumps(view)
    with pytest.raises(ValueError, match="cannot change"):
        CurrentRecalledOutcomes(view)
    assert pickle.dumps(view) == before


@pytest.mark.parametrize("kind", ["observation", "report", "own-action-finished", "cognitive-completion"])
def test_other_input_is_not_promoted_to_personal_episodic_recollection(kind):
    payload = recalled(sequence()).messages[0].content
    assert CurrentRecalledOutcomes(MindView(1, (message("other", kind, payload),), None, False)).outcomes == ()


@pytest.mark.parametrize("change", [dict(recalled=False), dict(recalled=1), dict(extra="hidden-truth")])
def test_malformed_successful_sequence_envelope_is_rejected(change):
    payload = recalled(sequence()).messages[0].content
    payload.update(change)
    with pytest.raises(ValueError, match="successful"):
        CurrentRecalledOutcomes(MindView(1, (message("bad", "recollection", payload),), None, False))


def test_returned_mutable_content_is_copied_and_observation_does_not_rehearse_memory():
    view = recalled(sequence())
    before = pickle.dumps(view)
    for _ in range(5):
        port = CurrentRecalledOutcomes(view)
        port.outcomes[0].impression.after["load-impression"] = 999.
        port.for_attempt(before={"load-impression": 2.}, attempt="collect")
    assert pickle.dumps(view) == before
    assert port.outcomes[0].impression.after == {"load-impression": 3.}


def test_before_is_reconstructed_currently_not_read_from_a_raw_old_percept():
    state = interpret(inputs(before=-4.))
    impression = SequenceImpression.from_content(state.features)
    assert impression.before == {"load-impression": -4.}
    assert impression.after == {"load-impression": 3.}
    assert set(state.evidence) == {"before", "done", "after"}
    assert impression.attempt == "collect"


@pytest.mark.parametrize("values", [None, [], [1., 2.], [True], ["2"]])
def test_missing_or_incompatible_reconstruction_does_not_fall_back_to_raw_history(values):
    view = inputs()
    changed = message("before", "recollection", dict(working_representation=values, request_ref="r",
                                                    representation_space=LOAD_SIGNAL_SPACE))
    with pytest.raises(ValueError, match="no before"):
        interpret(MindView(1, (*view.messages[:2], changed), None, False))


def test_stale_evidence_or_reported_attempt_or_reversed_order_is_not_a_new_sequence():
    view = inputs()
    variants = [MindView(1, view.messages[:2], None, False),
        MindView(1, (message("done", "report", view.messages[0].content), *view.messages[1:]), None, False),
        MindView(1, (view.messages[1], view.messages[0], view.messages[2]), None, False),
        MindView(1, (*view.messages[:2], message("before", "observation", view.messages[2].content)), None, False)]
    for bad in variants:
        with pytest.raises(ValueError):
            interpret(bad)


class CaptureExpectation:
    """A recording fixture only; it does not select an activity."""
    def __init__(self):
        self.received = []

    def choose(self, view, outcomes):
        self.received.append(tuple(o.impression.content for o in outcomes.outcomes))
        return None


def test_connection_has_no_default_retrieval_or_choice_and_each_turn_is_fresh():
    chooser = CaptureExpectation()
    connection = RememberedOutcomeConnection(1, chooser=chooser)
    assert connection.choose(recalled(sequence())) is None
    assert connection.choose(MindView(1, (), None, False)) is None
    assert len(chooser.received[0]) == 1 and chooser.received[1] == ()
    with pytest.raises(ValueError, match="individual"):
        connection.choose(recalled(sequence(), person=2))
    with pytest.raises(ValueError, match="explicit"):
        RememberedOutcomeConnection(1, chooser=None)


def test_private_connection_cannot_share_mutable_chooser_with_another_person():
    session, control = scene()
    chooser = CaptureExpectation()
    control.connect(1, RememberedOutcomeConnection(1, chooser=chooser))
    with pytest.raises(ValueError, match="share"):
        control.connect(2, RememberedOutcomeConnection(2, chooser=chooser))


def advance(session, target):
    while session.now_seconds < target:
        session.advance_to(target)


def connected_encoding(stock=100.):
    """Explicit diagnostic actions, no production schedule or human chooser."""
    session, control = scene(stock=stock)
    session.attach_working_store(1, store())
    session.attach_memory_process(1, memory())
    sense = session.load_senses[1]
    working = session.working_stores[1]
    def collect(duration, ref):
        session.start_collection(1, "patch", duration_seconds=duration,
            rate=CollectionRate(1., "synthetic-rate"), choice_ref=ref)
        advance(session, session.now_seconds+duration)
    def attend(ref):
        sense.request_sample(duration_seconds=1., request_ref=ref,
            max_load_kg=100., initial_load_kg=session.people[1].load_kg)
        advance(session, session.now_seconds+1.)
        return next(m for m in control.view(1).messages if m.kind == "observation" and m.content["request_ref"] == ref)
    collect(2., "initial-collection")
    initial = attend("initial-sense")
    from working_memory import load_representation
    working.request_binding(control.view(1), representation=load_representation(control.view(1), initial.reference),
        context=(1., 0.), duration_seconds=1., request_ref="bind-initial")
    advance(session, 4.)
    collect(1., "later-attempt")
    after = attend("after-sense")
    working.request_retrieval(context=(1., 0.), request_ref="reconstruct-before")
    advance(session, working.pending.ready_at)
    view = control.view(1)
    before = next(m for m in view.messages if m.kind == "recollection")
    done = next(m for m in view.messages if m.kind == "own-action-finished" and m.content["choice_ref"] == "later-attempt")
    state = load_sequence_from_current(view, remembered_before=before.reference, completed_attempt=done.reference,
        observed_after=after.reference, interpretation_ref="synthetic-load-sequence")
    episodic = session.memory_processes[1]
    # This historical connection fixture manually drives the backend, before
    # connecting its later supplied chooser. Use the engine capability openly
    # here; this is not an autonomous selection or a callback permission.
    episodic.receive(view, _driver=session._memory_driver(1))
    episodic.request_encode(state=state, cue_tokens=("remembered-attempt",), trace_key="subjective-sequence",
        request_ref="encode-sequence", _driver=session._memory_driver(1))
    return session, control, state


def finish_recall(session, control):
    advance(session, 10.)
    episodic = session.memory_processes[1]
    episodic.request_recall(cue_tokens=("remembered-attempt",), request_ref="recall-sequence",
        _driver=session._memory_driver(1))
    # The expectation is unavailable until the actual recall finishes.
    assert CurrentRecalledOutcomes(control.view(1)).outcomes == ()
    advance(session, episodic.pending.ready_at)
    return CurrentRecalledOutcomes(control.view(1))


def test_real_carried_signal_working_reconstruction_elapsed_encoding_and_recall_connect_with_checkpoint():
    session, control, state = connected_encoding()
    # Initial physical signal was 2. The current working reconstruction is
    # weaker; neither the interpreter nor future expectation corrects it.
    expected_before = 2.*-math.expm1(-1.)
    assert SequenceImpression.from_content(state.features).before == {"load-impression": expected_before}
    restored = pickle.loads(pickle.dumps(control))
    ports = [finish_recall(session, control), finish_recall(restored.session, restored)]
    assert ports[0].outcomes == ports[1].outcomes
    outcome = ports[0].for_attempt(before={"load-impression": expected_before}, attempt="collect")[0]
    assert outcome.impression.after == {"load-impression": 3.}
    assert session.people[1].inventory == {"fixture": 3.}
    assert control.view(2).messages == () and session.people[2].inventory == {}
    assert session.memory_processes[1].audit_state() == restored.session.memory_processes[1].audit_state()
    before = pickle.dumps(control)
    for _ in range(4):
        CurrentRecalledOutcomes(control.view(1)).for_attempt(before={"load-impression": expected_before}, attempt="collect")
    assert pickle.dumps(control) == before


def test_hidden_stock_cannot_change_recalled_sequence_before_actual_depletion():
    outcomes = []
    for stock in (100., 10000.):
        session, control, _ = connected_encoding(stock)
        outcomes.append(finish_recall(session, control).outcomes)
    assert outcomes[0] == outcomes[1]
    session, control, _ = connected_encoding(0.)
    assert finish_recall(session, control).outcomes != outcomes[0]


def test_later_actual_recall_failure_does_not_recover_an_old_expectation_from_any_table():
    session, control, _ = connected_encoding()
    assert finish_recall(session, control).outcomes
    # Delivery is normally committed by choose_all. Here consume the diagnostic
    # view explicitly before testing an elapsed later recall with no chooser.
    control.delivered[1].update(m.reference for m in control.view(1).messages)
    advance(session, 10000.)
    episodic = session.memory_processes[1]
    episodic.request_recall(cue_tokens=("remembered-attempt",), request_ref="later-failed-recall",
        _driver=session._memory_driver(1))
    advance(session, episodic.pending.ready_at)
    assert CurrentRecalledOutcomes(control.view(1)).outcomes == ()
    assert episodic.history[-1].content["recalled"] is False
