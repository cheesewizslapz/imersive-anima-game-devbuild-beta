"""Scoped binding/interference checks; not empirical whole-human validation."""
from dataclasses import replace
import math
import pickle

import numpy as np
import pytest

from individual_control import (BindWorking, CancelWorking, CollectHere, CollectionBinding,
    FeelLoad, MindMessage, MindView, RetrieveWorking, Wait)
from personal_experience import _encode
from working_memory import (LOAD_SIGNAL_SPACE, AssociativeWorkingStore, WorkingMemoryUnavailable,
    WorkingRepresentation, WorkingStoreProfile, load_representation)


def profile():
    return WorkingStoreProfile(2, 1, 1., 1., 1., "synthetic-binding-fixture",
        "Software experiment; no calibrated human representation or profile", LOAD_SIGNAL_SPACE)


def store(person=1, now=0.):
    return AssociativeWorkingStore(person, profile=profile(), now_seconds=now)


def seen(value, *, ref="input", person=1, kind="observation"):
    return MindView(person, (MindMessage(ref, kind, _encode(dict(sensation="carried-load", reading=value,
        request_ref="physical-attention"))),), None, False)


def bind(memory, value, cue=(1., 0.), *, ref="bind", duration=1.):
    view = seen(value, ref=ref, person=memory.person)
    memory.request_binding(view, representation=load_representation(view, ref), context=cue,
                           duration_seconds=duration, request_ref=ref)
    return memory.advance_to(memory.pending.ready_at)


def retrieve(memory, cue=(1., 0.), *, ref="retrieve"):
    memory.request_retrieval(context=cue, request_ref=ref)
    return memory.advance_to(memory.pending.ready_at)


def test_empty_store_does_not_supply_a_fabricated_zero_impression():
    memory = store()
    assert retrieve(memory).content == {"working_representation": None, "request_ref": "retrieve",
                                       "representation_space": LOAD_SIGNAL_SPACE}
    assert memory.audit_state()["weights"] == [[0.], [0.]]


def test_retrieval_returns_distributed_crosstalk_without_original_item_lookup():
    memory = store()
    bind(memory, 2., ref="first")
    bind(memory, 5., (.6, .8), ref="overlap")
    output = retrieve(memory).content["working_representation"][0]
    strength = -math.expm1(-1.)
    assert output == pytest.approx(strength*(2.+.6*5.))
    assert output != pytest.approx(strength*2.)
    assert not hasattr(memory, "_items") and not hasattr(memory, "_received")
    assert not hasattr(memory, "_traces")


def test_orthogonal_contexts_do_not_create_cross_talk_in_this_scoped_kernel():
    memory = store()
    bind(memory, 2., ref="first")
    bind(memory, 5., (0., 1.), ref="orthogonal")
    assert retrieve(memory).content["working_representation"] == pytest.approx([2.*-math.expm1(-1.)])


def test_known_scalar_transform_has_no_history_and_cannot_use_other_kinds_of_input():
    view = seen(-3.)  # negative baseline-relative sensation is allowed
    result = load_representation(view, "input")
    assert result.values == (-3.,) and result.evidence == ("input",)
    with pytest.raises(ValueError, match="current"):
        load_representation(MindView(1, (), None, False), "input")
    for kind in ("report", "recollection", "cognitive-completion"):
        with pytest.raises(ValueError, match="direct"):
            load_representation(seen(3., kind=kind), "input")
    with pytest.raises(ValueError, match="carried-load"):
        load_representation(MindView(1, (MindMessage("x", "observation", '{"true_stock":100}'),), None, False), "x")


def test_old_raw_evidence_and_another_person_cannot_bind_from_the_audit_index():
    memory = store()
    view = seen(3.)
    representation = load_representation(view, "input")
    with pytest.raises(ValueError, match="current private"):
        memory.request_binding(MindView(1, (), None, False), representation=representation,
            context=(1., 0.), duration_seconds=1., request_ref="bad")
    with pytest.raises(ValueError, match="receiving individual"):
        store(2).request_binding(view, representation=representation, context=(1., 0.),
                                duration_seconds=1., request_ref="bad")
    assert memory.pending is None and memory.history == []


def test_encoding_uses_only_performed_elapsed_time_and_cancellation_keeps_partial_binding():
    memory = store()
    view = seen(4.)
    memory.request_binding(view, representation=load_representation(view, "input"), context=(1., 0.),
                           duration_seconds=2., request_ref="bind")
    assert memory.advance_to(.5) is None
    memory.cancel(source_ref="chosen-interruption")
    assert retrieve(memory).content["working_representation"] == pytest.approx([4.*-math.expm1(-.5)])
    memory.advance_to(1000.)
    assert memory.pending is None and len(memory.history) == 2


def test_partition_observer_queries_and_checkpoint_do_not_change_binding():
    direct, partitioned = store(), store()
    for memory in (direct, partitioned):
        view = seen(2.)
        memory.request_binding(view, representation=load_representation(view, "input"), context=(.6, .8),
                               duration_seconds=2., request_ref="bind")
    direct.advance_to(2.)
    for at in (.1, .5, 1.):
        partitioned.advance_to(at)
        before = pickle.dumps(partitioned)
        partitioned.audit_state()
        assert pickle.dumps(partitioned) == before
    restored = pickle.loads(pickle.dumps(partitioned))
    for branch in (partitioned, restored):
        branch.advance_to(2.)
    assert direct.audit_state() == partitioned.audit_state() == restored.audit_state()
    assert retrieve(direct, (.6, .8)).content == retrieve(restored, (.6, .8)).content


def test_repeated_binding_competes_through_weights_without_a_fixed_item_count_or_daily_reset():
    memory = store()
    for number in range(12):
        bind(memory, 1., ref=f"binding-{number}")
    before = memory.audit_state()["weights"]
    memory.advance_to(86400.*2)
    assert memory.audit_state()["weights"] == before
    assert retrieve(memory).content["working_representation"] == pytest.approx([12.*-math.expm1(-1.)])
    # This no-time-decay candidate is not evidence against all human time effects.
    assert len(memory._weights) == 2 and memory._weights.shape == (2, 1)


def test_retrieved_output_is_not_a_new_direct_world_encounter():
    from experienced_learning import PrivateTransitionLearner, LearningProfile, PerceivedState, PerceivedTransition
    memory = store()
    bind(memory, 2.)
    recalled = retrieve(memory)
    learner = PrivateTransitionLearner(1, profile=LearningProfile(.5, "fixture", "software-only"))
    messages = (seen(0.).messages[0], MindMessage("finished", "own-action-finished", '{"action":"collect","choice_ref":"try"}'),
                MindMessage("remembered", "recollection", _encode(recalled.content)))
    learner.receive(MindView(1, messages, None, False))
    with pytest.raises(ValueError, match="direct"):
        learner.learn((PerceivedTransition("not-new", PerceivedState.encode([0.], evidence=("input",)), "finished",
            PerceivedState.encode([2.], evidence=("remembered",)), "fixture"),))


@pytest.mark.parametrize("changes", [dict(context_units=0), dict(content_units=True), dict(encoding_rate_per_second=0),
    dict(encoding_asymptote=2), dict(retrieval_seconds=float("nan"))])
def test_no_implicit_or_invalid_human_profile_is_supplied(changes):
    with pytest.raises(ValueError):
        replace(profile(), **changes)


@pytest.mark.parametrize("cue", [(0., 0.), (1., 1.), (float("nan"), 0.), (1.,)])
def test_invalid_context_cannot_mutate_the_store_or_silently_be_normalized(cue):
    memory = store()
    before = pickle.dumps(memory)
    with pytest.raises(ValueError):
        memory.check_retrieval(context=cue, request_ref="bad")
    assert pickle.dumps(memory) == before


def test_failed_preflight_busy_clock_and_reused_reference_leave_no_new_binding():
    from action_execution import ElapsedClockUnavailable
    late = store(now=1.e20)
    with pytest.raises(ElapsedClockUnavailable):
        late.check_retrieval(context=(1., 0.), request_ref="bad")
    assert late.pending is None
    memory = store()
    memory.request_retrieval(context=(1., 0.), request_ref="read")
    with pytest.raises(WorkingMemoryUnavailable):
        memory.check_retrieval(context=(1., 0.), request_ref="another")
    memory.advance_to(1.)
    with pytest.raises(ValueError, match="new request"):
        memory.check_retrieval(context=(1., 0.), request_ref="read")


def scene():
    from test_load_sensation import scene as physical_scene
    session, control = physical_scene()
    session.attach_working_store(1, store())
    return session, control


class WorkingLoadFixture:
    """Only explicit integration commands; NO production choice model.

    No old percept/view/value is retained in this fixture. Contexts are
    synthetic external test patterns, not a theory of human context creation.
    """
    def __init__(self):
        self.stage = 0

    def choose(self, view):
        stage, self.stage = self.stage, self.stage+1
        if stage == 0:
            return CollectHere(1., "first-work")
        if stage in (1, 4):
            return FeelLoad(1., f"sense-{stage}")
        if stage in (2, 5):
            message = next(m for m in view.messages if m.kind == "observation")
            return BindWorking(load_representation(view, message.reference),
                (1., 0.) if stage == 2 else (.6, .8), 1., f"bind-{stage}")
        if stage == 3:
            return CollectHere(2., "second-work")
        if stage == 6:
            return RetrieveWorking((1., 0.), "remember-first")
        return None


def test_actual_sensed_material_enters_private_distributed_binding_and_cued_readout():
    from embodied_actions import CollectionRate
    from test_cued_memory import FixtureChooser
    session, control = scene()
    first, second = WorkingLoadFixture(), FixtureChooser([Wait(1000., "remote-wait")])
    control.connect(1, first, collection_binding=CollectionBinding("patch", CollectionRate(1., "synthetic")))
    control.connect(2, second)
    control.choose_all()
    for _ in range(7):
        control.advance_to(100.)
        control.choose_all()
    events = session.people[1].actions.experiences.records
    recalled = next(e.content for e in events if e.kind == "recollection")
    assert recalled["working_representation"] == pytest.approx([-math.expm1(-1.)*(1.+.6*3.)])
    assert session.people[1].inventory == {"fixture": 3.}
    assert vars(first) == {"stage": 8}
    assert len(second.views) == 1 and second.views[0].messages == ()
    assert set(recalled) == {"working_representation", "request_ref", "representation_space"}


def test_pending_working_operation_allows_elapsed_cognition_without_assigned_rest():
    from test_cued_memory import FixtureChooser
    session, control = scene()
    first = FixtureChooser([RetrieveWorking((1., 0.), "read-empty"), None])
    control.connect(1, first)
    control.connect(2, FixtureChooser([Wait(100., "remote")]))
    control.choose_all()
    assert session.people[1].actions.clock.action is None
    assert control.advance_to(100.) == 1.
    control.choose_all()
    assert first.views[-1].messages[0].content["working_representation"] is None
    from individual_control import DecisionPending
    with pytest.raises(DecisionPending):
        control.advance_to(100.)


def test_missing_working_store_cannot_start_someone_elses_work_before_preflight_failure():
    from test_cued_memory import FixtureChooser
    from test_load_sensation import scene as physical_scene
    session, control = physical_scene()
    control.connect(1, FixtureChooser([Wait(1., "wait")]))
    control.connect(2, FixtureChooser([RetrieveWorking((1., 0.), "missing")]))
    with pytest.raises(WorkingMemoryUnavailable, match="not connected"):
        control.choose_all()
    assert not control.decisions and all(p.actions.clock.action is None for p in session.people.values())


def test_sleep_interrupts_only_unfinished_encoding_preserves_performed_binding_and_does_not_restart():
    from test_sleep_physiology import body
    from test_cued_memory import FixtureChooser
    session, control = scene()
    session.attach_sleep_process(1, body())
    session.receive_observation(1, reference="observed", source_ref="fixture", source_at=0.,
        content={"sensation": "carried-load", "reading": 2., "request_ref": "fixture"})
    first = FixtureChooser([BindWorking(WorkingRepresentation((2.,), ("observed",), LOAD_SIGNAL_SPACE), (1., 0.), 2., "bind"), None])
    control.connect(1, first)
    control.connect(2, FixtureChooser([Wait(100., "remote")]))
    control.choose_all()
    control.advance_to(.5)
    session.set_actual_sleep(1, True, source_ref="actual-sleep")
    assert session.working_stores[1].pending is None
    assert session.working_stores[1].audit_state()["weights"][0] == pytest.approx([2.*-math.expm1(-.5)])
    session.set_actual_sleep(1, False, source_ref="actual-wake")
    assert session.working_stores[1].pending is None


def test_private_attachment_and_reserved_namespace_reject_shared_or_forged_memory():
    session, _ = scene()
    other = store(2)
    other._weights = session.working_stores[1]._weights
    with pytest.raises(ValueError, match="share"):
        session.attach_working_store(2, other)
    for method in (session.receive_observation, session.receive_report):
        kwargs = dict(reference="working:1:1", content={}, **(
            dict(source_ref="fixture", source_at=0.) if method == session.receive_observation else
            dict(speaker=2, communication_ref="fixture", spoken_at=0.)))
        with pytest.raises(ValueError, match="namespace"):
            method(1, **kwargs)


class EpisodicWorkingFixture(WorkingLoadFixture):
    """Selected working reconstruction -> selected episodic encoding/recall.

    Retains only an instruction position, not previous raw percepts. This
    remains a test script, not a spontaneous human attention/choice model.
    """
    def choose(self, view):
        stage = self.stage
        result = super().choose(view)
        if stage == 7:
            from experienced_learning import PerceivedState
            from individual_control import EncodeMemory
            message = next(m for m in view.messages if m.kind == "recollection")
            state = PerceivedState.encode({"load-impression": message.content["working_representation"][0]},
                                          evidence=(message.reference,))
            return EncodeMemory(state, ("load-impression",), "reconstructed", "encode-reconstruction")
        if stage == 8:
            from individual_control import RecallMemory
            return RecallMemory(("load-impression",), "recall-reconstruction")
        return result


def test_reconstructed_impression_can_be_encoded_and_recalled_without_hidden_truth_repair_or_raw_history():
    from test_cued_memory import memory, FixtureChooser
    from embodied_actions import CollectionRate
    session, control = scene()
    session.attach_memory_process(1, memory())
    first = EpisodicWorkingFixture()
    control.connect(1, first, collection_binding=CollectionBinding("patch", CollectionRate(1., "synthetic")))
    control.connect(2, FixtureChooser([Wait(1000., "remote")]))
    control.choose_all()
    control.advance_to(.5)
    restored = pickle.loads(pickle.dumps(control))
    for branch in (control, restored):
        for _ in range(9):
            branch.advance_to(100.)
            branch.choose_all()
    assert control.decisions == restored.decisions and control.delivered == restored.delivered
    assert session.working_stores[1].audit_state() == restored.session.working_stores[1].audit_state()
    assert session.memory_processes[1].audit_state() == restored.session.memory_processes[1].audit_state()
    recollections = [e.content for e in session.people[1].actions.experiences.records if e.kind == "recollection"]
    working = recollections[0]["working_representation"][0]
    assert recollections[1]["impression"] == {"load-impression": working}
    assert working != 1. and working != 3.  # original percept and present true owned load are not substituted
    assert vars(first) == {"stage": 10}


def test_hidden_food_stock_changes_cannot_change_initial_sensing_or_working_readout():
    from test_cued_memory import FixtureChooser
    from embodied_actions import CollectionRate
    readouts = []
    for hidden in (100., 10000.):
        session, control = scene()
        session.nature.world.forage[2, 3] = hidden
        control.connect(1, WorkingLoadFixture(), collection_binding=CollectionBinding("patch", CollectionRate(1., "synthetic")))
        control.connect(2, FixtureChooser([Wait(1000., "remote")]))
        control.choose_all()
        for _ in range(7):
            control.advance_to(100.)
            control.choose_all()
        readouts.append(([e.content for e in session.people[1].actions.experiences.records
                          if e.kind in ("observation", "recollection")], control.decisions))
    assert readouts[0] == readouts[1]


def test_cancelled_readout_does_not_emit_an_impression_or_rewrite_the_weights():
    memory = store()
    bind(memory, 3.)
    before = memory.audit_state()["weights"]
    memory.request_retrieval(context=(1., 0.), request_ref="attempt")
    assert memory.advance_to(memory.now_seconds+.5) is None
    cancelled = memory.cancel(source_ref="changed-attention")
    memory.advance_to(100.)
    assert not cancelled.completed and "working_representation" not in cancelled.content
    assert memory.audit_state()["weights"] == before and memory.pending is None


def test_received_input_alone_does_not_create_a_working_binding():
    from test_cued_memory import FixtureChooser
    session, control = scene()
    session.receive_observation(1, reference="seen", source_ref="fixture", source_at=0., content={"reading": 2.})
    control.connect(1, FixtureChooser([None]))
    control.connect(2, FixtureChooser([Wait(100., "remote")]))
    control.choose_all()
    assert session.working_stores[1].audit_state()["has_binding"] is False
    assert session.working_stores[1].pending is None


def test_stale_input_binding_cannot_partly_apply_another_persons_valid_action():
    from test_cued_memory import FixtureChooser
    session, control = scene()
    control.connect(1, FixtureChooser([BindWorking(WorkingRepresentation((2.,), ("never-delivered",), LOAD_SIGNAL_SPACE),
        (1., 0.), 1., "invalid-binding")]))
    control.connect(2, FixtureChooser([Wait(1., "valid-wait")]))
    with pytest.raises(ValueError, match="current private"):
        control.choose_all()
    assert session.working_stores[1].pending is None and not control.decisions
    assert all(p.actions.clock.action is None for p in session.people.values())


def test_unrepresentable_partial_binding_stops_before_other_people_or_body_time_advance():
    from test_load_sensation import scene as physical_scene
    from test_cued_memory import FixtureChooser
    from embodied_actions import CollectionRate
    session, control = physical_scene()
    tiny = AssociativeWorkingStore(1, profile=replace(profile(), encoding_rate_per_second=1.e-300), now_seconds=0.)
    session.attach_working_store(1, tiny)
    session.receive_observation(1, reference="seen", source_ref="fixture", source_at=0., content={})
    control.connect(1, FixtureChooser([BindWorking(WorkingRepresentation((1.e-300,), ("seen",), LOAD_SIGNAL_SPACE),
        (1., 0.), 1.e300, "encode")]))
    control.connect(2, FixtureChooser([CollectHere(1., "work")]),
        collection_binding=CollectionBinding("patch", CollectionRate(1., "fixture")))
    control.choose_all()
    before = pickle.dumps(session)
    with pytest.raises(WorkingMemoryUnavailable, match="precision"):
        control.advance_to(1.e-100)
    assert pickle.dumps(session) == before
