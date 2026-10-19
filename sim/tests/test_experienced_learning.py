"""Private associative-learning wiring, not validation of a human mind model."""
from dataclasses import FrozenInstanceError
import json
import pickle

import pytest

from experienced_learning import (LearningConnection, LearningProfile, PerceivedState,
                                  PerceivedTransition, PrivateTransitionLearner)
from individual_control import MindMessage, MindView, Wait
from personal_experience import ExperienceArchive


def profile(rate=.5):
    return LearningProfile(rate, "synthetic-learning-fixture", "Software experiment only; no universal human rate")


def percept(reference, content, kind="observation", speaker=None):
    return MindMessage(reference, kind, json.dumps(content), speaker)


def view(messages, person=1):
    return MindView(person, tuple(messages), None, False)


def episode(number, outcome="feels-light"):
    before, finished, after = f"seen-before-{number}", f"finished-{number}", f"seen-after-{number}"
    messages = [percept(before, {"appearance": "familiar"}),
                percept(finished, {"action": "collect", "choice_ref": f"attempt-{number}"}, "own-action-finished"),
                percept(after, {"sensation": outcome})]
    transition = PerceivedTransition(f"learning-{number}",
        PerceivedState.encode({"appearance": "familiar"}, evidence=(before,)), finished,
        PerceivedState.encode({"sensation": outcome}, evidence=(after,)), "fixture-percept-interpretation")
    return view(messages), transition


def probabilities(prediction):
    return {outcome.features["sensation"]: outcome.probability for outcome in prediction.outcomes}


def test_new_context_starts_unknown_without_inventing_a_good_or_bad_return():
    learner = PrivateTransitionLearner(1, profile=profile())
    initial = learner.predict({"appearance": "familiar"}, "collect")
    assert initial.outcomes == () and initial.unobserved_probability == 1.
    assert learner.audit_state()["learned_episodes"] == 0
    assert not hasattr(initial, "model_ref") and not hasattr(initial, "learned_episodes")
    assert not hasattr(initial, "reward") and not hasattr(initial, "recommended_action")


def test_encountered_outcomes_change_expectations_but_no_fact_skill_or_recipe_is_awarded():
    learner = PrivateTransitionLearner(1, profile=profile())
    first_view, first = episode(1)
    learner.receive(first_view)
    assert learner.learn((first,)) == 1
    p = learner.predict({"appearance": "familiar"}, "collect")
    assert probabilities(p) == {"feels-light": .5} and p.unobserved_probability == .5
    second_view, second = episode(2, "feels-heavy")
    learner.receive(second_view)
    learner.learn((second,))
    p = learner.predict({"appearance": "familiar"}, "collect")
    assert probabilities(p) == {"feels-light": .25, "feels-heavy": .5}
    assert p.unobserved_probability == .25 and learner.audit_state()["learned_episodes"] == 2
    assert sum(probabilities(p).values()) + p.unobserved_probability == 1.
    # No automatic generalization to another action, state or recipe name.
    assert learner.predict({"appearance": "familiar"}, "invent-pottery").outcomes == ()
    assert learner.predict({"appearance": "unfamiliar"}, "collect").outcomes == ()


def test_another_persons_experience_cannot_enter_or_update_the_private_learner():
    first, second = PrivateTransitionLearner(1, profile=profile()), PrivateTransitionLearner(2, profile=profile())
    seen, interpreted = episode(1)
    first.receive(seen)
    first.learn((interpreted,))
    with pytest.raises(ValueError, match="individual"):
        second.receive(seen)
    with pytest.raises(ValueError, match="never received"):
        second.learn((interpreted,))
    assert second.audit_state()["learned_episodes"] == 0


def test_reports_are_received_claims_and_do_not_count_as_personally_observed_attempts():
    learner = PrivateTransitionLearner(1, profile=profile())
    seen, interpreted = episode(1)
    messages = list(seen.messages)
    messages[2] = percept(messages[2].reference, {"claim": "it feels heavy"}, "report", 99)
    learner.receive(view(messages))
    with pytest.raises(ValueError, match="direct"):
        learner.learn((interpreted,))
    assert learner.audit_state()["learned_episodes"] == 0


def test_mistaken_interpretation_is_learned_as_perceived_not_corrected_from_hidden_truth():
    learner = PrivateTransitionLearner(1, profile=profile())
    seen, interpreted = episode(1, "mistaken-impression")
    learner.receive(seen)
    learner.learn((interpreted,))
    assert probabilities(learner.predict({"appearance": "familiar"}, "collect")) == {"mistaken-impression": .5}


def test_replay_global_calls_and_relabelled_same_evidence_do_not_create_more_encounters():
    learner = PrivateTransitionLearner(1, profile=profile())
    seen, interpreted = episode(1)
    learner.receive(seen)
    learner.learn((interpreted,))
    before = learner.predict({"appearance": "familiar"}, "collect")
    for _ in range(10):
        learner.receive(seen)
        assert learner.learn((interpreted,)) == 0
        learner.predict({"appearance": "familiar"}, "collect")
    alias = PerceivedTransition("same-encounter-new-label", interpreted.before, interpreted.completed_action,
                                interpreted.after, interpreted.interpretation_ref)
    assert learner.learn((alias,)) == 0
    assert learner.predict({"appearance": "familiar"}, "collect") == before


def test_bad_batch_or_reference_reuse_cannot_partly_train_a_person():
    learner = PrivateTransitionLearner(1, profile=profile())
    seen, first = episode(1)
    learner.receive(seen)
    _, missing = episode(2)
    with pytest.raises(ValueError, match="never received"):
        learner.learn((first, missing))
    assert learner.audit_state()["learned_episodes"] == 0
    learner.learn((first,))
    changed = PerceivedTransition(first.reference, first.before, first.completed_action,
        PerceivedState.encode({"sensation": "rewritten"}, evidence=first.after.evidence), "different-interpretation")
    with pytest.raises(ValueError, match="reassigned"):
        learner.learn((changed,))
    assert learner.audit_state()["learned_episodes"] == 1


@pytest.mark.parametrize("sequence", [(2, 1, 0), (0, 2, 1), (1, 0, 2)])
def test_future_or_reversed_before_action_after_cannot_be_used_as_an_encounter(sequence):
    learner = PrivateTransitionLearner(1, profile=profile())
    seen, interpreted = episode(1)
    learner.receive(view([seen.messages[index] for index in sequence]))
    with pytest.raises(ValueError, match="before/action/after"):
        learner.learn((interpreted,))
    assert learner.predict({"appearance": "familiar"}, "collect").outcomes == ()


def test_messages_and_percepts_are_copied_and_predictions_do_not_return_mutable_state():
    learner = PrivateTransitionLearner(1, profile=profile())
    seen, interpreted = episode(1)
    learner.receive(seen)
    learner.learn((interpreted,))
    prediction = learner.predict({"appearance": "familiar"}, "collect")
    prediction.outcomes[0].features["sensation"] = "changed"
    assert probabilities(learner.predict({"appearance": "familiar"}, "collect")) == {"feels-light": .5}
    with pytest.raises(FrozenInstanceError):
        prediction.unobserved_probability = 0.
    mutable = {"appearance": ["first"]}
    state = PerceivedState.encode(mutable, evidence=["seen"])
    mutable["appearance"].clear()
    assert state.features == {"appearance": ["first"]}


def test_message_metadata_cannot_smuggle_a_live_object_or_nonfinite_data_to_a_mind():
    with pytest.raises(ValueError, match="live object"):
        percept("heard", {"claim": "hello"}, "report", object())
    with pytest.raises(ValueError):
        MindMessage("bad", "observation", '{"secret":NaN}')
    with pytest.raises(ValueError):
        MindView(1, (object(),), None, False)
    with pytest.raises(ValueError):
        MindMessage("physical", "physical-outcome", '{}')
    archive = ExperienceArchive(1)
    for field in ("speaker", "believed_speaker"):
        arguments = dict(recipient=1, speaker=2, believed_speaker=None, reference="heard", at=0,
                         communication_ref="fixture", spoken_at=0, content={"claim": "hello"})
        arguments[field] = object()
        with pytest.raises(ValueError, match="plain identity"):
            archive.hear(**arguments)
    assert archive.records == ()


def test_failed_message_receipt_preserves_old_index_and_checkpoint_preserves_learning_and_deduplication():
    learner = PrivateTransitionLearner(1, profile=profile())
    seen, interpreted = episode(1)
    learner.receive(seen)
    learner.learn((interpreted,))
    changed = percept("seen-before-1", {"appearance": "new"})
    with pytest.raises(ValueError, match="cannot change"):
        learner.receive(view([percept("must-not-partly-enter", {}), changed]))
    assert "must-not-partly-enter" not in learner._received
    restored = pickle.loads(pickle.dumps(learner))
    restored.receive(seen)
    assert restored.learn((interpreted,)) == 0
    next_seen, next_interpreted = episode(2, "feels-heavy")
    for branch in (learner, restored):
        branch.receive(next_seen)
        branch.learn((next_interpreted,))
    assert learner.predict({"appearance": "familiar"}, "collect") == restored.predict({"appearance": "familiar"}, "collect")


@pytest.mark.parametrize("rate", [0, -.1, 1.01, float('nan'), float('inf')])
def test_no_unstated_or_invalid_learning_rate_is_assigned(rate):
    with pytest.raises(ValueError):
        LearningProfile(rate, "fixture", "test")


def test_canonical_interpretations_do_not_depend_on_json_key_order():
    first = PerceivedState('{"b":2,"a":1}', ("seen",))
    second = PerceivedState('{"a":1,"b":2}', ("seen",))
    assert first == second


def test_evidence_order_and_duplicate_labels_do_not_make_the_same_encounter_happen_again():
    learner = PrivateTransitionLearner(1, profile=profile())
    seen, interpreted = episode(1)
    learner.receive(seen)
    learner.learn((interpreted,))
    alias = PerceivedTransition("duplicated-evidence", PerceivedState.encode(interpreted.before.features,
        evidence=interpreted.before.evidence * 2), interpreted.completed_action,
        PerceivedState.encode(interpreted.after.features, evidence=interpreted.after.evidence * 2), "same-fixture")
    assert learner.learn((alias,)) == 0
    assert learner.audit_state()["learned_episodes"] == 1


def test_reinterpreting_the_same_received_evidence_is_not_silently_counted_as_a_new_encounter():
    learner = PrivateTransitionLearner(1, profile=profile())
    seen, interpreted = episode(1)
    learner.receive(seen)
    learner.learn((interpreted,))
    changed = PerceivedTransition("different-explanation", interpreted.before, interpreted.completed_action,
        PerceivedState.encode({"sensation": "different-interpretation"}, evidence=interpreted.after.evidence), "new-fixture")
    with pytest.raises(ValueError, match="reinterpretation"):
        learner.learn((changed,))
    assert learner.audit_state()["learned_episodes"] == 1


def test_explicit_learning_connection_feeds_changed_expectations_to_a_chooser_without_prescribing_its_choice():
    class Interpreter:
        def interpret(self, received):
            return (interpreted,) if received.messages else ()
    class Chooser:
        def __init__(self):
            self.predictions = []
        def choose(self, received, predict):
            self.predictions.append(predict({"appearance": "familiar"}, "collect"))
            return None
    seen, interpreted = episode(1)
    chooser = Chooser()
    connection = LearningConnection(1, profile=profile(), interpreter=Interpreter(), chooser=chooser)
    assert connection.choose(seen) is None
    assert probabilities(chooser.predictions[0]) == {"feels-light": .5}
    assert connection.choose(view([])) is None
    assert connection.learning.audit_state()["learned_episodes"] == 1
    with pytest.raises(ValueError, match="explicit"):
        LearningConnection(1, profile=profile(), interpreter=None, chooser=chooser)


class FixtureInterpreter:
    """Handwritten test interpretation; not a production sensory/recall model."""
    def __init__(self):
        self.before, self.finished = None, None
        self.number = 0

    def interpret(self, received):
        transitions = []
        for message in received.messages:
            if message.kind == "observation" and "appearance" in message.content:
                self.before = PerceivedState.encode(message.content, evidence=(message.reference,))
            elif message.kind == "own-action-finished" and message.content["action"] == "collect":
                self.finished = message.reference
            elif message.kind == "observation" and "sensation" in message.content and self.finished:
                self.number += 1
                transitions.append(PerceivedTransition(f"fixture-interpretation-{self.number}", self.before,
                    self.finished, PerceivedState.encode(message.content, evidence=(message.reference,)),
                    "fixture-interpretation-process"))
                self.finished = None
        return transitions


class FixtureChooser:
    """Exercise responses to learned input; no general human policy claimed."""
    def __init__(self):
        self.predictions = []
        self.number = 0

    def choose(self, received, predict):
        from individual_control import CollectHere
        estimate = predict({"appearance": "familiar"}, "collect")
        self.predictions.append(estimate)
        if self.number == 0:
            self.number += 1
            return CollectHere(2., "fixture-attempt")
        if received.current_action is None and estimate.outcomes:
            self.number += 1
            if probabilities(estimate).get("felt-heavy", 0.) > 0.:
                return CollectHere(1., f"fixture-later-choice-{self.number}")
            return Wait(2., f"fixture-later-choice-{self.number}")
        return None


def connected_scene(stock):
    from test_individual_control import setup
    from individual_control import CollectionBinding, IndividualControl
    from embodied_actions import CollectionRate
    session, control = setup()
    # Retain one individual in this narrow fixture, not a population initializer.
    session.people.pop(2)
    control = IndividualControl(session)
    session.nature.world.forage[0, 0] = stock
    session.receive_observation(1, reference="perceived-before", source_ref="fixture-sensor",
                                source_at=0, content={"appearance": "familiar"})
    chooser = FixtureChooser()
    connection = LearningConnection(1, profile=profile(), interpreter=FixtureInterpreter(), chooser=chooser)
    control.connect(1, connection, collection_binding=CollectionBinding("hidden-source-key", CollectionRate(1., "synthetic-rate")))
    return session, control, connection, chooser


def test_actual_action_feedback_connects_to_private_learning_without_reading_true_yield():
    first_session, first_control, first, first_chooser = connected_scene(100.)
    empty_session, empty_control, empty, empty_chooser = connected_scene(0.)
    for session, control, connection, chooser in ((first_session, first_control, first, first_chooser),
                                                  (empty_session, empty_control, empty, empty_chooser)):
        control.choose_all()
        assert control.advance_to(100.) == 2.
        control.choose_all()  # completed physical attempt is NOT perceived yield
        assert chooser.predictions[-1].outcomes == ()
        # Same deliberately mistaken sensor fixture for both actual worlds.
        session.receive_observation(1, reference="perceived-after", source_ref="fixture-sensor",
                                    source_at=2, content={"sensation": "felt-empty"})
        control.choose_all()
        assert probabilities(chooser.predictions[-1]) == {"felt-empty": .5}
        assert session.people[1].actions.clock.action.key == "wait"
    assert first_session.people[1].inventory["hidden-phys-material"] == 2.
    assert empty_session.people[1].inventory.get("hidden-phys-material", 0.) == 0.
    assert first_control.decisions == empty_control.decisions
    assert first_chooser.predictions == empty_chooser.predictions


def test_different_received_outcomes_can_affect_a_supplied_choosers_later_intent():
    branches = [connected_scene(100.) for _ in range(2)]
    for (session, control, _, _), impression in zip(branches, ("felt-empty", "felt-heavy")):
        control.choose_all()
        control.advance_to(2.)
        session.receive_observation(1, reference="after", source_ref="fixture-sensing", source_at=2.,
                                    content={"sensation": impression})
        control.choose_all()
    # Fixture policy only: demonstrate the connection, not what humans should do.
    assert branches[0][0].people[1].actions.clock.action.key == "wait"
    assert branches[1][0].people[1].actions.clock.action.key == "collect"
    assert branches[0][0].people[1].inventory == branches[1][0].people[1].inventory


def test_learning_connection_checkpoint_keeps_received_messages_interpretation_and_later_learning():
    from test_ground_motion import Nature
    from embodied_actions import EmbodiedSession, Material, CollectionRate
    from individual_control import IndividualControl, CollectionBinding
    session = EmbodiedSession(Nature())
    session.register(1, (2, 3), carrying_capacity_kg=10., body_source_ref="synthetic")
    session.bind_source("source", "forage", (2, 3), Material("fixture", "unit", 1., "synthetic"))
    session.receive_observation(1, reference="before", source_ref="fixture-sensing", source_at=0,
                                content={"appearance": "familiar"})
    control = IndividualControl(session)
    connection = LearningConnection(1, profile=profile(), interpreter=FixtureInterpreter(), chooser=FixtureChooser())
    control.connect(1, connection, collection_binding=CollectionBinding("source", CollectionRate(1., "fixture")))
    control.choose_all()
    control.advance_to(1.)
    restored = pickle.loads(pickle.dumps(control))
    for branch in (control, restored):
        branch.advance_to(10.)
        branch.session.receive_observation(1, reference="after", source_ref="fixture-sensing", source_at=2.,
                                           content={"sensation": "felt-heavy"})
        branch.choose_all()
    assert control.decisions == restored.decisions
    assert control.controllers[1].learning.predict({"appearance": "familiar"}, "collect") == restored.controllers[1].learning.predict({"appearance": "familiar"}, "collect")
    assert control.session.people[1].inventory == restored.session.people[1].inventory


@pytest.mark.parametrize("shared", ["interpreter", "chooser"])
def test_distinct_controller_wrappers_cannot_hide_shared_private_thinking_state(shared):
    from test_individual_control import setup
    _, control = setup()
    first_interpreter, first_chooser = FixtureInterpreter(), FixtureChooser()
    first = LearningConnection(1, profile=profile(), interpreter=first_interpreter, chooser=first_chooser)
    second = LearningConnection(2, profile=profile(),
        interpreter=first_interpreter if shared == "interpreter" else FixtureInterpreter(),
        chooser=first_chooser if shared == "chooser" else FixtureChooser())
    control.connect(1, first)
    with pytest.raises(ValueError, match="share stateful"):
        control.connect(2, second)
    assert set(control.controllers) == {1}
