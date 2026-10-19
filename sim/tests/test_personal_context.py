"""Private cue formation/checkpoint checks; not empirical human validation."""
from dataclasses import replace
import math
import pickle

import pytest

from personal_context import (ContextInput, ContextModelUnavailable, ContextProfile,
    ContextualConnection, PersonalContext, load_context_inputs)
from individual_control import (BindWorking, CollectHere, CollectionBinding, EncodeMemory,
    FeelLoad, MindMessage, MindView, RecallMemory, RetrieveWorking, Wait)
from experienced_learning import PerceivedState
from personal_experience import _encode
from working_memory import LOAD_SIGNAL_SPACE, load_representation
from test_cued_memory import FixtureChooser, memory
from test_working_memory import seen, store
from test_load_sensation import scene as physical_scene


def profile():
    return ContextProfile(.5, .25, ((1.,), (0.,)), (0., 1.),
        "synthetic-context-fixture", "Software experiment; not calibrated human context or attention")


def context(person=1):
    return PersonalContext(person, profile=profile(), initial_context=(0., 1.))


def receive(model, value, *, reference="sense", kind="observation"):
    payload = (dict(sensation="carried-load", reading=value, request_ref=reference) if kind == "observation"
               else dict(working_representation=[value], request_ref=reference, representation_space=LOAD_SIGNAL_SPACE))
    view = MindView(model.person, (MindMessage(reference, kind, _encode(payload)),), None, False)
    return model.receive(view, load_context_inputs(view))


def test_current_context_grows_from_only_the_persons_received_experiences():
    first, second = context(), context(2)
    receive(first, 1., reference="first")
    receive(second, 4., reference="different")
    # The same present signal can cue a different state after a different life.
    receive(first, 2., reference="present")
    receive(second, 2., reference="present")
    assert first.current != second.current
    assert math.hypot(*first.current) == pytest.approx(1.)
    assert math.hypot(*second.current) == pytest.approx(1.)
    assert not hasattr(first, "_items") and not hasattr(first, "_received")
    assert not hasattr(first, "world") and not hasattr(first, "archive")


def test_context_normalization_family_has_the_expected_orthogonal_geometry():
    p = ContextProfile(.6, .2, ((1., 0.), (0., 1.)), (0., 0.), "synthetic", "geometrical test only")
    model = PersonalContext(1, profile=p, initial_context=(1., 0.))
    view = MindView(1, (MindMessage("input", "observation", '{}'),), None, False)
    model.receive(view, (ContextInput("input", "observation", (0., 1.)),))
    assert model.current == pytest.approx((.8, .6))


def test_receipt_replay_or_observer_calls_do_not_make_another_context_event():
    model = context()
    view = seen(2.)
    inputs = load_context_inputs(view)
    assert model.receive(view, inputs) == 1
    before = pickle.dumps(model)
    for _ in range(5):
        assert model.receive(view, inputs) == 0
        model.current
        model.audit_state()
        assert pickle.dumps(model) == before
    assert model.receive(MindView(1, (), None, False), ()) == 0
    assert pickle.dumps(model) == before


def test_recall_can_change_context_without_becoming_a_new_direct_encounter():
    physical, remembered = context(), context()
    receive(physical, 2.)
    receive(remembered, 2., kind="recollection")
    assert physical.current != remembered.current
    assert physical.audit_state()["received_context_updates"] == remembered.audit_state()["received_context_updates"] == 1
    # Input kind is preserved for downstream interpretation/learning checks.
    view = MindView(1, (MindMessage("r", "recollection", _encode(dict(working_representation=[2], request_ref='r',
                                                                 representation_space=LOAD_SIGNAL_SPACE))),), None, False)
    assert load_context_inputs(view)[0].source_kind == "recollection"


def test_failed_or_other_domain_recall_does_not_invent_a_load_context_input():
    messages = (MindMessage("failed", "recollection", '{"recalled":false,"impression":null,"request_ref":"r"}'),
        MindMessage("empty-working", "recollection", '{"working_representation":null,"request_ref":"w"}'),
        MindMessage("other", "recollection", '{"recalled":true,"impression":{"place":"elsewhere"},"request_ref":"q"}'),
        MindMessage("done", "own-action-finished", '{"action":"collect","choice_ref":"a"}'))
    model = context()
    view = MindView(1, messages, None, False)
    assert load_context_inputs(view) == ()
    assert model.receive(view, ()) == 0 and model.current == (0., 1.)


def test_told_claim_is_not_silently_transformed_into_a_direct_body_sensation():
    message = MindMessage("heard", "report", '{"sensation":"carried-load","reading":3,"request_ref":"r"}', 2)
    view = MindView(1, (message,), None, False)
    assert load_context_inputs(view) == ()
    with pytest.raises(ValueError):
        ContextInput("heard", "report", (3.,))


def test_altered_or_stale_evidence_is_rejected_without_partial_new_context():
    model = context()
    receive(model, 2., reference="old")
    before = pickle.dumps(model)
    changed = seen(3., ref="old")
    with pytest.raises(ValueError, match="cannot change"):
        model.receive(changed, load_context_inputs(changed))
    with pytest.raises(ValueError, match="current private"):
        model.receive(MindView(1, (), None, False), (ContextInput("old", "observation", (2.,)),))
    assert pickle.dumps(model) == before


def test_bad_batch_or_zero_projection_cannot_partly_write_a_persons_context():
    p = replace(profile(), input_bias=(0., 0.))
    model = PersonalContext(1, profile=p, initial_context=(0., 1.))
    view = MindView(1, (seen(1., ref="first").messages[0], seen(0., ref="zero").messages[0]), None, False)
    before = pickle.dumps(model)
    with pytest.raises(ContextModelUnavailable, match="zero"):
        model.receive(view, load_context_inputs(view))
    assert pickle.dumps(model) == before


def test_renaming_an_interpretation_of_old_input_does_not_rewrite_the_same_context_event():
    model = context()
    view = seen(2.)
    model.receive(view, load_context_inputs(view))
    before = pickle.dumps(model)
    with pytest.raises(ValueError, match="interpretation"):
        model.receive(view, (ContextInput("input", "observation", (7.,)),))
    assert pickle.dumps(model) == before


@pytest.mark.parametrize("changes", [dict(observed_update=-.1), dict(recalled_update=1.1),
    dict(observed_update=float("nan")), dict(input_weights=((1.,),)),
    dict(input_weights=((float("inf"),), (0.,))), dict(input_bias=()), dict(input_weights=((1., 2.), (1.,)))])
def test_no_invalid_or_implicit_context_profile_is_supplied(changes):
    with pytest.raises(ValueError):
        replace(profile(), **changes)


def test_copying_checkpoint_and_mutating_observer_data_cannot_change_the_private_state():
    model = context()
    receive(model, 1.)
    restored = pickle.loads(pickle.dumps(model))
    audited = model.audit_state()
    audited["current"] = (999., 999.)
    for branch in (model, restored):
        receive(branch, -2., reference="later")  # relative signals may be negative; no truth correction
        receive(branch, 3., reference="remembered", kind="recollection")
    assert model.audit_state() == restored.audit_state()


def test_context_receives_no_other_persons_message_or_hidden_source_data():
    model = context(2)
    with pytest.raises(ValueError, match="individual"):
        model.receive(seen(2.), load_context_inputs(seen(2.)))
    bad = MindView(2, (MindMessage("leak", "observation",
        '{"sensation":"carried-load","reading":2,"request_ref":"s","true_stock":100}'),), None, False)
    with pytest.raises(ValueError, match="carried-load"):
        load_context_inputs(bad)
    assert model.current == (0., 1.)


def test_signed_projection_and_many_events_preserve_the_normalized_geometry_without_a_timer_or_slot_cap():
    model = context()
    for number in range(1000):
        receive(model, -3. if number % 2 else 4., reference=f"actual-percept-{number}")
    assert math.hypot(*model.current) == pytest.approx(1.)
    assert model.audit_state()["received_context_updates"] == 1000
    assert len(model.current) == 2  # representation dimensions, not two remembered items


class ContextualLoadFixture:
    """Explicit test commands, no human policy and no retained old raw percept.

    Binding/readout cues come from the individual's current integrated context,
    rather than external per-stage vectors or original-item lookup keys.
    """
    def __init__(self):
        self.stage = 0

    def choose(self, view, current_context):
        stage, self.stage = self.stage, self.stage+1
        if stage == 0:
            return CollectHere(1., "first-work")
        if stage in (1, 4):
            return FeelLoad(1., f"sense-{stage}")
        if stage in (2, 5):
            message = next(m for m in view.messages if m.kind == "observation")
            return BindWorking(load_representation(view, message.reference), current_context, 1., f"bind-{stage}")
        if stage == 3:
            return CollectHere(2., "second-work")
        if stage == 6:
            return RetrieveWorking(current_context, "remember-now")
        if stage == 7:
            message = next(m for m in view.messages if m.kind == "recollection")
            state = PerceivedState.encode({"load-impression": message.content["working_representation"][0]},
                evidence=(message.reference,))
            return EncodeMemory(state, ("load-impression",), "reconstructed", "encode-reconstruction")
        if stage == 8:
            return RecallMemory(("load-impression",), "recall-reconstruction")
        return None


def connected_scene(stock=100.):
    from embodied_actions import CollectionRate
    session, control = physical_scene(stock=stock)
    session.attach_working_store(1, store())
    session.attach_memory_process(1, memory())
    first = ContextualConnection(1, profile=profile(), initial_context=(0., 1.), chooser=ContextualLoadFixture())
    second = FixtureChooser([Wait(1000., "other-wait")])
    control.connect(1, first, collection_binding=CollectionBinding("patch", CollectionRate(1., "synthetic")))
    control.connect(2, second)
    return session, control, first, second


def finish(control):
    for _ in range(9):
        control.advance_to(control.session.now_seconds+100.)
        control.choose_all()


def test_current_private_context_supplies_real_binding_cues_and_recall_can_update_it_with_checkpoint():
    session, control, first, second = connected_scene()
    control.choose_all()
    control.advance_to(.5)
    restored = pickle.loads(pickle.dumps(control))
    for branch in (control, restored):
        finish(branch)
    assert control.decisions == restored.decisions and control.delivered == restored.delivered
    assert first.context.audit_state() == restored.controllers[1].context.audit_state()
    assert session.working_stores[1].audit_state() == restored.session.working_stores[1].audit_state()
    assert session.memory_processes[1].audit_state() == restored.session.memory_processes[1].audit_state()
    assert session.people[1].inventory == {"fixture": 3.}
    bindings = [intent.context for _, p, intent in control.decisions if p == 1 and isinstance(intent, BindWorking)]
    assert len(bindings) == 2 and bindings[0] != bindings[1]
    assert first.context.audit_state()["received_context_updates"] == 4  # two experienced, two remembered
    assert vars(first.chooser) == {"stage": 10}
    assert len(second.views) == 1 and second.views[0].messages == ()


def test_hidden_source_changes_do_not_change_context_until_actually_sensed():
    histories = []
    for hidden in (100., 10000.):
        session, control, first, _ = connected_scene(hidden)
        control.choose_all()
        finish(control)
        histories.append((first.context.audit_state(), control.decisions))
    assert histories[0] == histories[1]
    # An actual encounter with no carried food produces different sensations.
    session, control, empty, _ = connected_scene(0.)
    control.choose_all()
    finish(control)
    assert empty.context.current != histories[0][0]["current"]


def test_distinct_wrappers_cannot_share_a_context_or_chooser_and_no_default_is_installed():
    session, control = physical_scene()
    first = ContextualConnection(1, profile=profile(), initial_context=(0., 1.), chooser=ContextualLoadFixture())
    second = ContextualConnection(2, profile=profile(), initial_context=(0., 1.), chooser=ContextualLoadFixture())
    second.context = first.context
    control.connect(1, first)
    with pytest.raises(ValueError, match="share"):
        control.connect(2, second)
    with pytest.raises(ValueError, match="explicit"):
        ContextualConnection(1, profile=profile(), initial_context=(0., 1.), chooser=None)
