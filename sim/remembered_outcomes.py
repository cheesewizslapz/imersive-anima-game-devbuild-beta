"""Current recalled sequences as tentative expectations, never a choice policy.

Bornstein et al. (2017), DOI 10.1038/ncomms15958, supports considering
individual remembered outcomes during choice in its rewarded laboratory task.
This adapter is OUR limited data connection, not that fitted choice model.
It imports no rewards, softmax, sampling quota, recipe, default task or timer.
Actual recall must arrive through the existing elapsed private memory process.
There is no persistent outcome table or lookup into the audit/trace archive.
"""
from dataclasses import dataclass
import json
import math

from experienced_learning import PerceivedState
from individual_control import MindView
from personal_experience import _encode, _reference
from working_memory import load_representation, load_working_recollection


_SEQUENCE = "perceived-sequence-v1"


@dataclass(frozen=True)
class SequenceImpression:
    """An interpreted remembered sequence, not a certificate of causation.

    The content may be mistaken. This format gives no recipe, skill, certainty,
    hidden source identity, original trace key or true outcome to its holder.
    Semantic interpretation and choosing to encode it remain separate work.
    """
    before_json: str
    attempt: str
    after_json: str
    interpretation_ref: str

    def __post_init__(self):
        for field in ("before_json", "after_json"):
            object.__setattr__(self, field, _encode(json.loads(getattr(self, field))))
        _reference(self.attempt)
        _reference(self.interpretation_ref)

    @classmethod
    def encode(cls, *, before, attempt, after, interpretation_ref):
        return cls(_encode(before), attempt, _encode(after), interpretation_ref)

    @property
    def before(self):
        return json.loads(self.before_json)

    @property
    def after(self):
        return json.loads(self.after_json)

    @property
    def content(self):
        return {_SEQUENCE: dict(before=self.before, attempt=self.attempt,
            after=self.after, interpretation_ref=self.interpretation_ref)}

    def as_state(self, *, evidence):
        """Prepare explicit encoding input; this performs no encoding/learning."""
        return PerceivedState.encode(self.content, evidence=evidence)

    @classmethod
    def from_content(cls, content):
        if type(content) is not dict or set(content) != {_SEQUENCE}:
            raise ValueError("A declared perceived-sequence impression is required")
        sequence = content[_SEQUENCE]
        if type(sequence) is not dict or set(sequence) != {"before", "attempt", "after", "interpretation_ref"}:
            raise ValueError("Unexpected perceived-sequence content")
        return cls.encode(**sequence)


def _current_messages(view):
    if type(view) is not MindView:
        raise ValueError("Only current copied private mind input is accepted")
    messages = {}
    for message in view.messages:
        previous = messages.get(message.reference)
        if previous is not None and previous != message:
            raise ValueError("A current message reference cannot change its content")
        messages[message.reference] = message
    return messages


def load_sequence_from_current(view, *, remembered_before, completed_attempt,
                               observed_after, interpretation_ref):
    """Narrow identity transform: reconstructed load -> own attempt -> signal.

    Before must be a currently received working recollection, not a retained
    old raw observation or a lookup into provenance. The observation and own
    completion must also be currently delivered. Completion precedes the
    after signal in receipt order; recall can arrive later. This establishes
    an interpreted sequence only, not the historical truth of its before or
    physical causation. No kg, food identity or collection yield is inferred.
    """
    messages = _current_messages(view)
    refs = (remembered_before, completed_attempt, observed_after)
    if len(set(refs)) != 3 or any(ref not in messages for ref in refs):
        raise ValueError("Three distinct current private inputs are required")
    before, completion, after = (messages[ref] for ref in refs)
    try:
        representation = load_working_recollection(before)
    except ValueError as exc:
        raise ValueError('A failed or incompatible recollection supplies no before impression') from exc
    if representation is None:
        raise ValueError("A failed or incompatible recollection supplies no before impression")
    values = representation.values
    feedback = completion.content
    if (completion.kind != "own-action-finished" or type(feedback) is not dict or
            set(feedback) != {"action", "choice_ref"}):
        raise ValueError("A personally received completed attempt is required")
    _reference(feedback["action"])
    _reference(feedback["choice_ref"])
    order = tuple(messages)
    if order.index(completed_attempt) >= order.index(observed_after):
        raise ValueError("Own completion must precede the received after observation")
    reading = load_representation(view, after.reference).values[0]
    impression = SequenceImpression.encode(before={"load-impression": values[0]},
        attempt=feedback["action"], after={"load-impression": reading},
        interpretation_ref=interpretation_ref)
    return impression.as_state(evidence=refs)


@dataclass(frozen=True)
class RecalledOutcome:
    message_ref: str
    request_ref: str
    impression: SequenceImpression

    @property
    def source_kind(self):
        return "recollection"


class CurrentRecalledOutcomes:
    """A stateless-per-view query port over current successful recollections.

    Exact subjective matching is an explicit limited representation, NOT a
    human similarity metric. Alternatives are left separate and unranked.
    Repeated recalls are not independent encounters or estimated probabilities.
    No remembered alternative means no supplied expectation, not zero return.
    A caller retaining this port across turns could still bypass forgetting:
    trusted Python choosers are not a production memory/attention sandbox.
    """
    def __init__(self, view):
        messages = _current_messages(view)
        self.person = view.person
        outcomes = []
        for message in messages.values():
            payload = message.content
            if message.kind != "recollection" or type(payload) is not dict:
                continue
            impression = payload.get("impression")
            if type(impression) is not dict or _SEQUENCE not in impression:
                continue  # failed, working or unrelated-domain recall
            if (set(payload) != {"recalled", "impression", "request_ref"} or
                    payload["recalled"] is not True):
                raise ValueError("Sequence content requires successful episodic recollection")
            _reference(payload["request_ref"])
            outcomes.append(RecalledOutcome(message.reference, payload["request_ref"],
                                             SequenceImpression.from_content(impression)))
        self.outcomes = tuple(outcomes)

    def for_attempt(self, *, before, attempt):
        _reference(attempt)
        encoded = _encode(before)
        return tuple(outcome for outcome in self.outcomes
            if outcome.impression.before_json == encoded and outcome.impression.attempt == attempt)


class RememberedOutcomeConnection:
    """Pass only this turn's recalled alternatives to an explicit chooser.

    No retrieval, encoding, consolidation, action selection or default mental
    operation is initiated here. This is a connection, not an autonomous mind.
    """
    def __init__(self, person, *, chooser):
        if type(person) is not int or not callable(getattr(chooser, "choose", None)):
            raise ValueError("An individual and explicit chooser are required")
        self.person, self.chooser = person, chooser

    def private_components(self):
        return (self.chooser,)

    def choose(self, view):
        if type(view) is not MindView or view.person != self.person:
            raise ValueError("Only this individual's current input is accepted")
        return self.chooser.choose(view, CurrentRecalledOutcomes(view))
