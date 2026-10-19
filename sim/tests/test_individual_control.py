"""Fixture controllers exercise wiring; none is claimed as a human mind model."""
from dataclasses import FrozenInstanceError
from types import SimpleNamespace
import pickle

import numpy as np
import pytest

from embodied_actions import CollectionRate, EmbodiedSession, Material
from individual_control import Abandon, CollectHere, CollectionBinding, DecisionPending, IndividualControl, MindNotConnected, Pause, Resume, Wait
from simulation_mode import NATURE


def setup():
    nature = SimpleNamespace(mode=NATURE, day=0, people={}, bands=[], travellers=[], N=2,
                             world=SimpleNamespace(forage=np.array([[100., 0.], [0., 0.]])))
    nature.step = lambda: setattr(nature, "day", nature.day + 1)
    session = EmbodiedSession(nature)
    for person in (1, 2):
        session.register(person, (0, 0), carrying_capacity_kg=100., body_source_ref="synthetic-fixture")
    session.bind_source("hidden-source-key", "forage", (0, 0), Material("hidden-phys-material", "unit", 1., "synthetic-fixture"))
    return session, IndividualControl(session)


def observation(session, person=1, ref="seen-1", at=0):
    return session.people[person].actions.experiences.observe(recipient=person, reference=ref, at=at,
        source_ref="fixture-sensing-event", source_at=at, content={"impression": "plant material"})


class FixtureController:
    def __init__(self, replies=()):
        self.replies = list(replies)
        self.views = []
    def choose(self, view):
        self.views.append(view)
        return self.replies.pop(0) if self.replies else None


def connect(control, person, controller):
    control.connect(person, controller,
                    collection_binding=CollectionBinding("hidden-source-key", CollectionRate(1., "hidden-physical-rate")))


def test_no_connected_mind_has_no_fallback_job_or_rest_assignment():
    session, control = setup()
    with pytest.raises(MindNotConnected):
        control.choose_all()
    assert session.now_seconds == 0 and session.jobs == {}


def test_same_controller_instance_cannot_pool_two_individuals_private_messages():
    session, control = setup()
    controller = FixtureController()
    connect(control, 1, controller)
    with pytest.raises(ValueError, match="separate controller"):
        connect(control, 2, controller)
    assert set(control.controllers) == {1}


def test_choice_evidence_is_detached_from_mutable_caller_state():
    evidence = ["seen-1"]
    intent = CollectHere(2, "choice", evidence)
    evidence.append("other-persons-private-memory")
    assert intent.basis == ("seen-1",)


def test_controller_receives_private_plain_data_and_not_physical_world_or_calendar():
    session, control = setup()
    observation(session)
    first, second = FixtureController(), FixtureController()
    connect(control, 1, first)
    connect(control, 2, second)
    control.choose_all()
    assert first.views[0].messages[0].content == {"impression": "plant material"}
    assert second.views[0].messages == ()
    for attribute in ("world", "session", "stock", "seed", "day", "source_key", "rate", "recipes"):
        assert not hasattr(first.views[0], attribute)
    with pytest.raises(FrozenInstanceError):
        first.views[0].person = 2
    first.views[0].messages[0].content["impression"] = "changed"
    assert session.people[1].actions.experiences.records[0].content["impression"] == "plant material"


def test_future_delivery_is_withheld_and_not_lost_when_older_messages_are_delivered():
    session, control = setup()
    observation(session, ref="future", at=10)
    observation(session, ref="now", at=0)
    first = FixtureController()
    connect(control, 1, first)
    connect(control, 2, FixtureController())
    control.choose_all()
    assert [m.reference for m in first.views[-1].messages] == ["now"]
    session.advance_to(10)
    control.choose_all()
    assert [m.reference for m in first.views[-1].messages] == ["future"]
    control.choose_all()
    assert len(first.views) == 2  # an extra global call is not another private thought


def test_performed_material_audit_is_not_automatic_sensory_truth_or_repeated_recall():
    session, control = setup()
    observation(session)
    first = FixtureController([CollectHere(2, "choice-1", ("seen-1",))])
    connect(control, 1, first)
    connect(control, 2, FixtureController())
    control.choose_all()
    session.advance_to(100)
    assert session.people[1].inventory["hidden-phys-material"] == 2
    control.choose_all()
    assert [m.kind for m in first.views[-1].messages] == ["own-action-finished"]
    content = first.views[-1].messages[0].content
    assert content == {"action": "collect", "choice_ref": "choice-1"}
    assert "physical-outcome" not in [m.kind for m in first.views[-1].messages]
    control.choose_all()
    assert len(first.views) == 2
    # Full evidence persists for inspection, not automatic perfect mental recall.
    assert len(session.people[1].actions.experiences.records) == 3


def test_report_retains_speaker_and_kind_without_becoming_observation():
    session, control = setup()
    session.people[1].actions.experiences.hear(recipient=1, speaker=2, reference="report-1", at=0,
        communication_ref="fixture-conversation", spoken_at=0, content={"claim": "there is food elsewhere"}, believed_speaker=2)
    controller = FixtureController()
    connect(control, 1, controller)
    connect(control, 2, FixtureController())
    control.choose_all()
    message = controller.views[0].messages[0]
    assert message.kind == "report" and message.speaker == 2


@pytest.mark.parametrize("believed", [None, 99])
def test_ground_truth_speaker_does_not_override_unknown_or_mistaken_identity(believed):
    session, control = setup()
    report = session.people[1].actions.experiences.hear(recipient=1, speaker=2, reference="report-1", at=0,
        communication_ref="fixture-conversation", spoken_at=0, content={"claim": "hello"}, believed_speaker=believed)
    first = FixtureController()
    connect(control, 1, first)
    connect(control, 2, FixtureController())
    control.choose_all()
    assert report.speaker == 2  # actual provenance remains inspectable in the audit
    assert first.views[0].messages[0].speaker == believed


def test_controller_cannot_cite_another_person_or_hidden_physical_audit():
    session, control = setup()
    observation(session, person=2, ref="other-memory")
    connect(control, 1, FixtureController([CollectHere(2, "invalid", ("other-memory",))]))
    connect(control, 2, FixtureController())
    with pytest.raises(ValueError, match="not delivered"):
        control.choose_all()
    assert session.jobs == {} and control.decisions == []
    assert control.delivered[1] == control.delivered[2] == set()


def test_all_intents_validate_before_any_individual_is_assigned_work():
    session, control = setup()
    connect(control, 1, FixtureController([CollectHere(2, "valid")]))
    connect(control, 2, FixtureController(["unimplemented-invention-command"]))
    with pytest.raises(ValueError, match="Unsupported"):
        control.choose_all()
    assert session.jobs == {}
    assert session.people[1].actions.selections == ()


def test_pause_resume_and_abandon_require_that_persons_explicit_intents():
    session, control = setup()
    first = FixtureController([CollectHere(10, "start"), Pause("pause"), Resume("resume"), Abandon("abandon")])
    second = FixtureController()
    connect(control, 1, first)
    connect(control, 2, second)
    control.choose_all()
    session.advance_to(2)
    control.request_decision(1, source_ref="fixture-own-thought-pause")
    control.choose_all()
    session.advance_to(100)
    assert session.people[1].inventory["hidden-phys-material"] == 2
    control.request_decision(1, source_ref="fixture-own-thought-resume")
    control.choose_all()
    session.advance_to(103)
    control.request_decision(1, source_ref="fixture-own-thought-abandon")
    control.choose_all()
    assert session.people[1].inventory["hidden-phys-material"] == 5
    assert session.people[1].actions.clock.action is None
    assert session.people[2].inventory == {}


def test_controller_may_leave_decision_open_without_forced_task_or_time_advance():
    session, control = setup()
    connect(control, 1, FixtureController())
    connect(control, 2, FixtureController())
    assert control.choose_all() == {1: None, 2: None}
    assert session.now_seconds == 0 and session.jobs == {}
    assert all(p.actions.clock.action is None for p in session.people.values())
    with pytest.raises(DecisionPending):
        control.advance_to(100)
    assert session.now_seconds == 0


def test_chosen_wait_finishes_at_its_own_boundary_without_recovery_or_work_awards():
    session, control = setup()
    connect(control, 1, FixtureController([Wait(3, "wait-1")]))
    connect(control, 2, FixtureController([CollectHere(10, "collect-2")]))
    control.choose_all()
    assert control.advance_to(100) == 3
    assert session.people[1].inventory == {}
    assert session.people[2].inventory["hidden-phys-material"] == 3
    assert session.people[1].actions.clock.action is None
    with pytest.raises(DecisionPending):
        control.advance_to(100)


def test_waiting_during_a_pause_preserves_progress_and_does_not_skip_next_decision():
    session, control = setup()
    first = FixtureController([CollectHere(10, "start"), Pause("pause"), Wait(3, "wait-paused"), Resume("resume")])
    connect(control, 1, first)
    connect(control, 2, FixtureController([Wait(100, "wait-2")]))
    control.choose_all()
    assert control.advance_to(2) == 2
    control.request_decision(1, source_ref="fixture-own-thought-pause")
    control.choose_all()
    with pytest.raises(DecisionPending):
        control.advance_to(100)
    control.request_decision(1, source_ref="fixture-own-plan-wait")
    control.choose_all()
    assert control.advance_to(100) == 5
    assert session.people[1].inventory["hidden-phys-material"] == 2
    with pytest.raises(DecisionPending):
        control.advance_to(100)
    control.choose_all()
    assert control.advance_to(100) == 13
    assert session.people[1].inventory["hidden-phys-material"] == 10


def test_repeated_inspection_does_not_consume_messages_or_call_the_controller():
    session, control = setup()
    observation(session)
    first = FixtureController()
    connect(control, 1, first)
    connect(control, 2, FixtureController())
    assert control.view(1) == control.view(1)
    assert first.views == [] and control.delivered[1] == set()
    control.choose_all()
    assert len(first.views[-1].messages) == 1


def test_other_persons_completion_and_extra_global_calls_do_not_trigger_private_reconsideration():
    session, control = setup()
    first = FixtureController([CollectHere(10, "work-1"), Abandon("must-not-be-triggered-remotely")])
    second = FixtureController([Wait(2, "wait-2"), None])
    connect(control, 1, first)
    connect(control, 2, second)
    control.choose_all()
    control.advance_to(100)  # second person's chosen wait ends
    control.choose_all()
    for _ in range(10):
        control.choose_all()
        control.view(1)
    assert len(first.views) == 1
    assert len(second.views) == 2
    assert session.people[1].actions.clock.action.key == "collect"
    control.request_decision(1, source_ref="fixture-local-internal-thought")
    control.choose_all()
    assert len(first.views) == 2
    assert session.people[1].actions.clock.action is None


def test_a_private_new_message_is_not_silently_skipped_during_committed_work():
    session, control = setup()
    first = FixtureController([CollectHere(10, "work-1"), None])
    connect(control, 1, first)
    connect(control, 2, FixtureController([Wait(20, "wait-2")]))
    control.choose_all()
    control.advance_to(2)
    session.receive_report(1, speaker=2, reference="new-report", communication_ref="fixture-contact", spoken_at=2,
                            content={"claim": "a sound nearby"})
    with pytest.raises(DecisionPending):
        control.advance_to(3)
    assert session.now_seconds == 2
    control.choose_all()  # this controller chooses no change to its existing action
    assert control.advance_to(3) == 3
    assert len(first.views) == 2


def test_new_information_does_not_cancel_a_previously_chosen_wait_without_an_intent():
    session, control = setup()
    first = FixtureController([CollectHere(10, "start"), Pause("pause"), Wait(3, "wait"), None, Resume("resume")])
    connect(control, 1, first)
    connect(control, 2, FixtureController([Wait(100, "wait-2")]))
    control.choose_all()
    control.advance_to(2)
    control.request_decision(1, source_ref="fixture-internal-pause")
    control.choose_all()
    control.request_decision(1, source_ref="fixture-internal-wait")
    control.choose_all()
    control.advance_to(3)
    session.receive_report(1, speaker=2, reference="heard", communication_ref="fixture", spoken_at=3, content={"claim": "hello"})
    control.choose_all()
    assert control.advance_to(100) == 5
    control.choose_all()
    assert control.advance_to(100) == 13


def test_controller_inbox_body_and_partial_physical_work_survive_checkpoint_together():
    from sim import Sim
    from test_sim import _quiet_map
    from sleep_physiology import SleepHomeostat, adult_laboratory_reference
    nature = Sim(seed=9, world=_quiet_map(9), mode=NATURE)
    session = EmbodiedSession(nature)
    cell = tuple(int(v) for v in np.unravel_index(np.argmax(nature.world.forage), nature.world.forage.shape))
    for person in (1, 2):
        session.register(person, cell, carrying_capacity_kg=1000., body_source_ref="synthetic-fixture")
    session.bind_source("hidden-source-key", "forage", cell, Material("hidden-phys-material", "unit", 1., "synthetic-fixture"))
    session.attach_sleep_process(1, SleepHomeostat(kinetics=adult_laboratory_reference(), initial_s=.2,
                                                  sleeping=False, now_seconds=session.now_seconds))
    session.receive_observation(1, reference="fixture-percept", source_ref="fixture-detection",
                                source_at=session.now_seconds, content={"impression": "material"})
    control = IndividualControl(session)
    connect(control, 1, FixtureController([CollectHere(2, "start", ("fixture-percept",)), None]))
    connect(control, 2, FixtureController([Wait(10, "wait-2")]))
    control.choose_all()
    control.advance_to(session.now_seconds + .5)
    restored = pickle.loads(pickle.dumps(control))
    target = session.now_seconds + 1.5
    for branch in (control, restored):
        branch.advance_to(target)
        branch.choose_all()
    assert restored.session.sources["hidden-source-key"].world is restored.session.nature.world
    assert restored.delivered == control.delivered
    assert restored.decisions == control.decisions
    assert restored.session.people[1].inventory == control.session.people[1].inventory
    assert restored.session.sleep_processes[1].s == control.session.sleep_processes[1].s
    assert [m.kind for m in restored.controllers[1].views[-1].messages] == ["own-action-finished"]
