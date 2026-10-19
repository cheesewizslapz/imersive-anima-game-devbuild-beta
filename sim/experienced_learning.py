"""Opt-in associative transition learning from private perceived experiences.

This is NOT a full memory, emotion, creativity or human-choice model. The
delta-update family is described in Glascher et al. 2010, Neuron, DOI
10.1016/j.neuron.2010.04.016. The sparse unknown-outcome prior here is OUR
declared implementation variant, not an empirically measured human prior.
No fitted coefficient or default learning/choice policy is supplied.

Interpretation and choice must be separately connected. World states,
recipes, true outcomes and the audit archive are never supplied here.
"""
from dataclasses import dataclass
import hashlib
import json
import math

from individual_control import MindView
from personal_experience import _encode, _reference, received_input


@dataclass(frozen=True)
class LearningProfile:
    rate_per_episode: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        rate = float(self.rate_per_episode)
        if not math.isfinite(rate) or not 0 < rate <= 1:
            raise ValueError("An explicit learning rate in (0, 1] is required")
        object.__setattr__(self, "rate_per_episode", rate)
        _reference(self.source_ref)
        _reference(self.applicability)


@dataclass(frozen=True)
class PerceivedState:
    features_json: str
    evidence: tuple

    @classmethod
    def encode(cls, features, *, evidence):
        return cls(_encode(features), tuple(evidence))

    def __post_init__(self):
        # Canonical plain data makes predictions independent of caller mutation
        # and JSON formatting. Concept interpretation belongs to the interpreter.
        object.__setattr__(self, "features_json", _encode(json.loads(self.features_json)))
        object.__setattr__(self, "evidence", tuple(sorted(set(_reference(r) for r in self.evidence))))
        if not self.evidence:
            raise ValueError("An experiential state requires personally received perceptual evidence")

    @property
    def features(self):
        return json.loads(self.features_json)


@dataclass(frozen=True)
class PerceivedTransition:
    reference: str
    before: PerceivedState
    completed_action: str
    after: PerceivedState
    interpretation_ref: str

    def __post_init__(self):
        for value in (self.reference, self.completed_action, self.interpretation_ref):
            _reference(value)
        if not isinstance(self.before, PerceivedState) or not isinstance(self.after, PerceivedState):
            raise ValueError("A transition requires interpreted before/after percepts")


@dataclass(frozen=True)
class PredictedOutcome:
    features_json: str
    probability: float

    @property
    def features(self):
        return json.loads(self.features_json)


@dataclass(frozen=True)
class Prediction:
    outcomes: tuple
    unobserved_probability: float


class PrivateTransitionLearner:
    """Learn perceived sequences, never certify their physical truth/causality.

The message receipt/index and episode deduplication are audit bookkeeping,
not human recall. Estimates persist in this limited learner; fallible recall,
generalization, episodic sampling, affect and development are still missing.
There is no elapsed-time decay, memory cap, skill gain or option ranking.
"""

    def __init__(self, person, *, profile):
        if not isinstance(profile, LearningProfile):
            raise ValueError("Supply an explicit, scoped learning profile")
        self.person, self.profile = person, profile
        self._received, self._references = {}, {}
        self._episodes, self._fingerprints, self._estimates = {}, {}, {}

    def receive(self, view):
        self._received = received_input(self.person, self._received, view)

    def _validate(self, transition):
        if not isinstance(transition, PerceivedTransition):
            raise ValueError("Interpreted transitions are required")
        before_order, after_order = [], []
        for state, orders in ((transition.before, before_order), (transition.after, after_order)):
            for reference in state.evidence:
                record = self._received.get(reference)
                if record is None:
                    raise ValueError("Learning cites information this person never received")
                if record[1] != "observation":
                    raise ValueError("A report/completion is not a direct before/after observation")
                orders.append(record[0])
        completion = self._received.get(transition.completed_action)
        if completion is None or completion[1] != "own-action-finished":
            raise ValueError("Learning requires feedback about the person's completed attempt")
        action = json.loads(completion[2])
        if set(action) != {"action", "choice_ref"}:
            raise ValueError("Unexpected own-action feedback content")
        _reference(action["action"])
        _reference(action["choice_ref"])
        if not max(before_order) < completion[0] < min(after_order):
            raise ValueError("Experiential learning needs distinct received before/action/after evidence")
        # This establishes a perceived sequence, NOT causal identification.
        # Unnoticed changes, confounding and mistaken interpretation can remain.
        fingerprint = hashlib.sha256(_encode(dict(
            before_evidence=transition.before.evidence, choice_ref=action["choice_ref"],
            after_evidence=transition.after.evidence)).encode()).hexdigest()
        return action["action"], fingerprint

    def learn(self, transitions):
        transitions = tuple(transitions)
        validated, references = [], dict(self._references)
        fingerprints = dict(self._fingerprints)
        for transition in transitions:
            action, fingerprint = self._validate(transition)
            previous = references.get(transition.reference)
            if previous is not None and previous != transition:
                raise ValueError("A learning reference cannot be reassigned to another interpretation")
            signature = (transition.before.features_json, action, transition.after.features_json)
            prior_interpretation = fingerprints.get(fingerprint)
            if prior_interpretation is not None and prior_interpretation != signature:
                raise ValueError("An explicit reinterpretation process is required; old evidence is not a new encounter")
            fingerprints[fingerprint] = signature
            references[transition.reference] = transition
            validated.append((transition, action, fingerprint, signature))
        updates = 0
        for transition, action, fingerprint, signature in validated:
            self._references[transition.reference] = transition
            if fingerprint in self._fingerprints:
                continue  # replay/relabelled same evidence is not another encounter
            self._fingerprints[fingerprint] = signature
            self._episodes[transition.reference] = transition
            key = (transition.before.features_json, action)
            probabilities, unknown, count = self._estimates.get(key, ({}, 1., 0))
            alpha = self.profile.rate_per_episode
            probabilities = {outcome: probability*(1-alpha) for outcome, probability in probabilities.items()}
            outcome = transition.after.features_json
            probabilities[outcome] = probabilities.get(outcome, 0.) + alpha
            unknown *= 1-alpha
            self._estimates[key] = (probabilities, unknown, count+1)
            updates += 1
        return updates

    def predict(self, perceived_features, action):
        _reference(action)
        key = (_encode(perceived_features), action)
        probabilities, unknown, _ = self._estimates.get(key, ({}, 1., 0))
        return Prediction(tuple(PredictedOutcome(features, probability) for features, probability
                                in sorted(probabilities.items())), unknown)

    def audit_state(self):
        """Observer provenance only; never passed to the interpreter or chooser."""
        return dict(person=self.person, learned_episodes=len(self._episodes),
                    profile=dict(rate_per_episode=self.profile.rate_per_episode,
                                 source_ref=self.profile.source_ref, applicability=self.profile.applicability),
                    episodes=[dict(reference=e.reference, before=e.before.features,
                                   before_evidence=list(e.before.evidence), completed_action=e.completed_action,
                                   after=e.after.features, after_evidence=list(e.after.evidence),
                                   interpretation_ref=e.interpretation_ref) for e in self._episodes.values()])


class LearningConnection:
    """Connect an explicitly supplied interpreter/chooser to private learning.

Neither callback is a supplied human model. Existing controller fixtures can
exercise the connection, but a full cognitive/perceptual implementation must
replace them before an autonomous population can be advertised. Trusted
callbacks are not sandboxed against capturing outside state in Python.
"""

    def __init__(self, person, *, profile, interpreter, chooser):
        if not callable(getattr(interpreter, "interpret", None)) or not callable(getattr(chooser, "choose", None)):
            raise ValueError("An explicit percept interpreter and individual chooser are required")
        self.learning = PrivateTransitionLearner(person, profile=profile)
        self.interpreter, self.chooser = interpreter, chooser

    def private_components(self):
        # Let the existing individual-control boundary reject shared stateful
        # components hidden behind two otherwise distinct wrapper instances.
        # This is explicit ownership metadata, not passed to the mind.
        return self.learning, self.interpreter, self.chooser

    def choose(self, view):
        self.learning.receive(view)
        self.learning.learn(self.interpreter.interpret(view))
        # The query port exposes only this person's learned estimates. It does
        # not pass the receipt/audit index as perfect episodic recall.
        return self.chooser.choose(view, self.learning.predict)
