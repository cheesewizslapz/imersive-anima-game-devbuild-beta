"""Synthetic scoped memory profiles; not empirical whole-human validation."""
from dataclasses import FrozenInstanceError
import math
import pickle

import pytest

from cued_memory import CuedMemory, MemoryBusy, MemoryModelUnavailable, MemoryProfile
from experienced_learning import LearningProfile, PerceivedState, PerceivedTransition, PrivateTransitionLearner
from individual_control import (CancelThinking, CollectHere, CollectionBinding, DecisionPending, EncodeMemory,
                                IndividualControl, MindMessage, MindView, RecallMemory, Wait)
from personal_experience import _encode


def profile(*, noise=0., threshold=-2., encoding=1.):
    return MemoryProfile(.5, noise, threshold, .5, encoding,
                         "synthetic-memory-fixture", "Software checks only; not a universal human profile")


def memory(person=1, *, noise=0., threshold=-2., now=0.):
    return CuedMemory(person, profile=profile(noise=noise, threshold=threshold), run_seed=9, now_seconds=now)


def observed(m, reference="seen", impression=None):
    impression = {"place": "past-impression"} if impression is None else impression
    m.receive(MindView(m.person, (MindMessage(reference, "observation", _encode(impression)),), None, False))
    return PerceivedState.encode(impression, evidence=(reference,))


def encode(m, *, key="trace", request="encode", ref="seen", impression=None):
    state = observed(m, reference=ref, impression=impression)
    m.request_encode(state=state, cue_tokens=("place",), trace_key=key, request_ref=request)
    return m.advance_to(m.now_seconds + 10.)


def test_receipt_is_not_automatic_encoding_or_perfect_recall():
    m = memory()
    observed(m)
    assert m.audit_state()["traces"] == []
    request = m.request_recall(cue_tokens=("place",), request_ref="try")
    assert request.ready_at == pytest.approx(.5*math.exp(2.))
    result = m.advance_to(100.)
    assert result.content["recalled"] is False and result.content["impression"] is None
    assert m.now_seconds == request.ready_at and m.audit_state()["traces"] == []


def test_encoding_and_retrieval_take_elapsed_cognitive_time():
    m = memory()
    state = observed(m)
    m.request_encode(state=state, cue_tokens=("place",), trace_key="trace", request_ref="encode")
    assert m.advance_to(.5) is None and m.audit_state()["traces"] == []
    assert m.advance_to(100.).content == {"completed": True, "operation": "encode", "request_ref": "encode"}
    assert m.now_seconds == 1. and m.base_activation("trace") == 0.
    request = m.request_recall(cue_tokens=("place",), request_ref="remember")
    assert request.ready_at == 1.5 and m.advance_to(1.25) is None
    result = m.advance_to(100.)
    assert result.content == {"recalled": True, "impression": {"place": "past-impression"}, "request_ref": "remember"}
    assert m.now_seconds == 1.5
    assert m.audit_state()["traces"][0]["presentations"] == [0., 1.]


def test_delay_can_make_a_trace_inaccessible_without_deletion_or_a_fixed_memory_cap():
    m = memory()
    encode(m)
    m.advance_to(100.)
    assert m.base_activation("trace") == pytest.approx(-.5*math.log(100.))
    m.request_recall(cue_tokens=("place",), request_ref="later")
    result = m.advance_to(200.)
    assert not result.content["recalled"]
    assert len(m.audit_state()["traces"]) == 1
    assert m.audit_state()["traces"][0]["presentations"] == [0.]
    encode(m, request="rehearse", ref="new-received-percept")
    m.request_recall(cue_tokens=("place",), request_ref="try-again")
    assert m.advance_to(300.).content["recalled"]


def test_remembered_impressions_can_stay_wrong_and_do_not_gain_world_truth_or_citations():
    m = memory()
    encode(m, impression={"believed": "water is safe"})
    m.request_recall(cue_tokens=("place",), request_ref="recall")
    result = m.advance_to(10.)
    assert result.content["impression"] == {"believed": "water is safe"}
    assert not set(result.content) & {"source_ref", "activation", "day", "actual_speaker", "evidence", "true_world"}
    result.content["impression"]["believed"] = "changed"
    assert m.audit_state()["traces"][0]["impression"] == {"believed": "water is safe"}


def test_cancelling_partial_encoding_or_retrieval_grants_no_finished_trace_or_rehearsal():
    m = memory()
    state = observed(m)
    m.request_encode(state=state, cue_tokens=("place",), trace_key="trace", request_ref="encode")
    m.advance_to(.5)
    assert not m.cancel(source_ref="fixture-attention-change").completed
    assert m.audit_state()["traces"] == [] and m.now_seconds == .5
    encode(m, request="encode-again")
    before = m.audit_state()["traces"][0]["presentations"]
    m.request_recall(cue_tokens=("place",), request_ref="recall")
    m.advance_to(m.now_seconds+.1)
    m.cancel(source_ref="fixture-interruption")
    assert m.audit_state()["traces"][0]["presentations"] == before
    with pytest.raises(ValueError, match="new request"):
        m.request_recall(cue_tokens=("place",), request_ref="recall")


def test_busy_request_and_observer_queries_cannot_resample_or_rehearse_a_pending_recall():
    m = memory(noise=.2)
    encode(m)
    request = m.request_recall(cue_tokens=("place",), request_ref="recall")
    index = m.rng._i
    for _ in range(10):
        m.audit_state()
        m.base_activation("trace")
    assert m.rng._i == index and m.pending == request
    with pytest.raises(MemoryBusy):
        m.request_recall(cue_tokens=("place",), request_ref="another")
    assert m.rng._i == index and m.pending == request


def test_individuals_with_the_same_cues_only_recall_their_own_encoded_lives():
    first, second = memory(1), memory(2)
    encode(first, impression={"place": "first-persons-experience"})
    encode(second, impression={"place": "second-persons-experience"})
    for m in (first, second):
        m.request_recall(cue_tokens=("place",), request_ref="recall")
    assert first.advance_to(10.).content["impression"] == {"place": "first-persons-experience"}
    assert second.advance_to(10.).content["impression"] == {"place": "second-persons-experience"}
    assert first.rng is not second.rng and first.rng._u != second.rng._u
    with pytest.raises(ValueError, match="individual"):
        second.receive(MindView(1, (), None, False))


def test_missing_private_evidence_or_changed_trace_cannot_silently_create_a_memory():
    m = memory()
    with pytest.raises(ValueError, match="never received"):
        m.request_encode(state=PerceivedState.encode({"secret": "hidden-world"}, evidence=("not-received",)),
                         cue_tokens=(), trace_key="secret", request_ref="encode")
    assert m.pending is None and m.audit_state()["traces"] == []
    encode(m)
    changed = observed(m, reference="other", impression={"place": "different"})
    with pytest.raises(ValueError, match="distinct trace"):
        m.request_encode(state=changed, cue_tokens=("place",), trace_key="trace", request_ref="rewrite")


def test_no_numerical_minimum_delay_is_invented_at_a_long_run_timestamp():
    m = CuedMemory(1, profile=profile(encoding=1e-20), run_seed=9, now_seconds=1e12)
    state = observed(m)
    with pytest.raises(MemoryModelUnavailable, match="minimum delay"):
        m.request_encode(state=state, cue_tokens=(), trace_key="trace", request_ref="encode")
    assert m.pending is None and m.now_seconds == 1e12


def test_checkpoint_preserves_pending_encoding_noise_stream_and_later_recollection():
    original = memory(noise=.2)
    state = observed(original)
    original.request_encode(state=state, cue_tokens=("place",), trace_key="trace", request_ref="encode")
    original.advance_to(.5)
    restored = pickle.loads(pickle.dumps(original))
    for m in (original, restored):
        m.advance_to(1.)
        m.request_recall(cue_tokens=("place",), request_ref="recall")
    assert original.pending == restored.pending and original.rng._i == restored.rng._i
    assert original.advance_to(100.) == restored.advance_to(100.)
    assert original.audit_state() == restored.audit_state()


def test_retrieval_result_does_not_depend_on_elapsed_time_partitioning():
    original = memory(noise=.2)
    encode(original)
    original.request_recall(cue_tokens=("place",), request_ref="recall")
    restored = pickle.loads(pickle.dumps(original))
    ready = restored.pending.ready_at
    for fraction in (.1, .3, .7):
        assert restored.advance_to(1. + (ready-1.)*fraction) is None
    assert original.advance_to(ready) == restored.advance_to(ready)
    assert original.audit_state() == restored.audit_state()


def test_older_traces_are_not_silently_dropped_at_the_legacy_400_event_cap():
    m = memory()
    for number in range(401):
        encode(m, key=f"trace-{number}", request=f"encode-{number}", ref=f"seen-{number}", impression={"event": number})
    assert len(m.audit_state()["traces"]) == 401
    assert m.audit_state()["traces"][0]["impression"] == {"event": 0}


class FixtureChooser:
    def __init__(self, intents):
        self.intents, self.views = list(intents), []
    def choose(self, view):
        self.views.append(view)
        return self.intents.pop(0) if self.intents else None


def scene():
    from test_ground_motion import Nature
    from embodied_actions import CollectionRate, EmbodiedSession, Material
    session = EmbodiedSession(Nature())
    for person in (1, 2):
        session.register(person, (2, 3), carrying_capacity_kg=100., body_source_ref="synthetic-fixture")
    session.bind_source("patch", "forage", (2, 3), Material("fixture", "unit", 1., "synthetic"))
    session.attach_memory_process(1, memory(1))
    session.receive_observation(1, reference="seen", source_ref="fixture-detection", source_at=0,
                                content={"place": "past-impression"})
    control = IndividualControl(session)
    state = PerceivedState.encode({"place": "past-impression"}, evidence=("seen",))
    first = FixtureChooser([EncodeMemory(state, ("place",), "trace", "encode"), CollectHere(10., "work"),
                            RecallMemory(("place",), "recall"), None])
    second = FixtureChooser([Wait(1000., "remote-wait")])
    control.connect(1, first, collection_binding=CollectionBinding("patch", CollectionRate(1., "synthetic")))
    control.connect(2, second)
    return session, control, first, second


def test_thinking_advances_without_assigning_rest_and_can_continue_alongside_chosen_work():
    session, control, first, second = scene()
    control.choose_all()
    assert session.people[1].actions.clock.action is None
    assert control.advance_to(100.) == 1.  # explicit encoding, no physical rest job
    assert session.people[1].actions.clock.history == [] and session.people[1].inventory == {}
    control.choose_all()  # person's supplied fixture chooses work
    control.advance_to(2.)
    control.request_decision(1, source_ref="fixture-private-thought")
    control.choose_all()  # requests recall while physical work continues
    request = session.memory_processes[1].pending
    assert session.people[1].actions.clock.action.key == "collect"
    assert control.advance_to(100.) == request.ready_at
    assert session.people[1].inventory["fixture"] == pytest.approx(request.ready_at-1.)
    control.choose_all()
    recalls = [m for m in first.views[-1].messages if m.kind == "recollection"]
    assert recalls[0].content["impression"] == {"place": "past-impression"}
    assert second.views[0].messages == () and len(second.views) == 1
    assert session.people[1].actions.clock.action.key == "collect"


def test_extra_global_calls_do_not_create_encoding_recall_or_new_personal_decisions():
    session, control, first, second = scene()
    control.choose_all()
    pending = session.memory_processes[1].pending
    for _ in range(10):
        control.choose_all()
        control.view(1)
    assert len(first.views) == len(second.views) == 1
    assert session.memory_processes[1].pending == pending


def test_actual_sleep_cancels_an_awake_cognitive_attempt_without_finishing_or_auto_restarting_it():
    from sleep_physiology import SleepHomeostat, adult_laboratory_reference
    session, control, first, _ = scene()
    session.attach_sleep_process(1, SleepHomeostat(kinetics=adult_laboratory_reference(), initial_s=.2,
                                                  sleeping=False, now_seconds=0.))
    control.choose_all()
    control.advance_to(.5)
    session.set_actual_sleep(1, True, source_ref="fixture-actual-sleep")
    assert session.memory_processes[1].pending is None
    assert session.memory_processes[1].audit_state()["traces"] == []
    assert control.advance_to(2.) == 2.
    session.set_actual_sleep(1, False, source_ref="fixture-actual-wake")
    assert session.memory_processes[1].pending is None
    assert len(first.views) == 1
    assert not any(e.kind in ("recollection", "cognitive-completion") for e in session.people[1].actions.experiences.records)


def test_sleep_interruption_keeps_existing_memories_but_does_not_rehearse_an_unfinished_recall():
    from sleep_physiology import SleepHomeostat, adult_laboratory_reference
    session, control, _, _ = scene()
    session.attach_sleep_process(1, SleepHomeostat(kinetics=adult_laboratory_reference(), initial_s=.2,
                                                  sleeping=False, now_seconds=0.))
    control.choose_all()
    control.advance_to(1.)
    control.choose_all()
    control.advance_to(2.)
    control.request_decision(1, source_ref="fixture-recall")
    control.choose_all()
    stored = session.memory_processes[1].audit_state()["traces"]
    session.set_actual_sleep(1, True, source_ref="fixture-sleep")
    control.advance_to(3.)
    session.set_actual_sleep(1, False, source_ref="fixture-wake")
    assert session.memory_processes[1].audit_state()["traces"] == stored
    assert session.memory_processes[1].pending is None


def test_memory_ownership_and_unanswered_decisions_remain_individual():
    session, control, _, _ = scene()
    with pytest.raises(ValueError, match="ownership"):
        session.attach_memory_process(2, session.memory_processes[1])
    with pytest.raises(DecisionPending):
        control.advance_to(10.)
    assert session.now_seconds == 0.


def test_recollection_is_not_a_new_direct_observation_for_transition_learning():
    learner = PrivateTransitionLearner(1, profile=LearningProfile(.5, "synthetic", "test"))
    learner.receive(MindView(1, (
        MindMessage("before", "observation", '{}'),
        MindMessage("finished", "own-action-finished", _encode({"action": "collect", "choice_ref": "attempt"})),
        MindMessage("remembered", "recollection", _encode({"recalled": True, "impression": {"food": "lots"}}))), None, False))
    transition = PerceivedTransition("not-another-encounter", PerceivedState.encode({}, evidence=("before",)), "finished",
        PerceivedState.encode({"food": "lots"}, evidence=("remembered",)), "fixture")
    with pytest.raises(ValueError, match="direct"):
        learner.learn((transition,))
    assert learner.audit_state()["learned_episodes"] == 0


def test_controller_and_partial_thinking_checkpoint_resume_without_repeated_private_input():
    session, control, _, _ = scene()
    control.choose_all()
    control.advance_to(.5)
    restored = pickle.loads(pickle.dumps(control))
    for branch in (control, restored):
        branch.advance_to(100.)
        branch.choose_all()
        branch.advance_to(2.)
        branch.request_decision(1, source_ref="fixture-private-thought")
        branch.choose_all()
        branch.advance_to(100.)
        branch.choose_all()
    assert control.decisions == restored.decisions and control.delivered == restored.delivered
    assert session.people[1].inventory == restored.session.people[1].inventory
    assert session.memory_processes[1].audit_state() == restored.session.memory_processes[1].audit_state()


def test_cancelling_thought_is_a_persons_intent_and_does_not_assign_another_task():
    session, control, first, _ = scene()
    first.intents = [first.intents[0], CancelThinking("cancel")]
    control.choose_all()
    control.advance_to(.5)
    control.request_decision(1, source_ref="fixture-interrupt")
    control.choose_all()
    assert session.memory_processes[1].pending is None and session.people[1].actions.clock.action is None
    with pytest.raises(DecisionPending):
        control.advance_to(10.)


def test_selected_encoding_crosses_midnight_without_a_new_day_reset_or_quota():
    session, control, _, _ = scene()
    session.advance_to(86400.-.5)  # explicit diagnostic clock setup, not an idle-person policy
    control.choose_all()
    assert control.advance_to(100000.) == 86400.+.5
    assert session.nature.day == 1
    assert len(session.memory_processes[1].audit_state()["traces"]) == 1
    assert session.people[1].inventory == {} and session.people[1].actions.clock.history == []


def test_external_observations_cannot_overwrite_the_cognitive_result_namespace():
    session, _, _, _ = scene()
    with pytest.raises(ValueError, match="namespace"):
        session.receive_observation(1, reference="cognition:1:1", source_ref="fixture", source_at=0, content={})


@pytest.mark.parametrize("bad", [-1., float('nan'), float('inf')])
def test_invalid_noise_profile_is_rejected(bad):
    with pytest.raises(ValueError):
        profile(noise=bad)
