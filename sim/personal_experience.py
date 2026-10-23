"""Private experience provenance and selected-action recording.

This is infrastructure, NOT a model of perception, memory recall or choice.
The world must eventually determine what was physically detectable; minds
must determine attention, interpretation, remembering and decisions. No
schedule, utility scores, belief weights, forgetting curve or skill gains
are supplied here. The archive is an audit trail, not perfect human recall.
"""
from dataclasses import dataclass
import json
import math

from action_execution import Action, ActionExecution

MIND_INPUT_KINDS = ("observation", "report", "own-action-finished", "own-action-refused", "recollection", "cognitive-completion")
_EXECUTION_NAMESPACES = ("action:", "physical:", "cognition:", "sense:", "working:", "comparison:", "thermal:", "hunger:", "sight:",
                         "drowsy:", "received:")


def _time(value):
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise ValueError("Time must be numeric")
    value = float(value)
    if not math.isfinite(value) or value < 0:
        raise ValueError("Time must be finite and nonnegative")
    return value


def _reference(value):
    if not isinstance(value, str) or not value.strip():
        raise ValueError("A nonempty reference is required")
    return value


def _encode(content):
    """Copy plain data; never retain a live world object, array or callable."""
    def validate(value):
        if value is None or type(value) in (str, bool, int):
            return
        if type(value) is float and math.isfinite(value):
            return
        if type(value) in (list, tuple):
            for item in value:
                validate(item)
            return
        if type(value) is dict and all(type(k) is str for k in value):
            for item in value.values():
                validate(item)
            return
        raise ValueError("Experience content must contain only finite plain data")
    validate(content)
    return json.dumps(content, sort_keys=True, separators=(",", ":"), allow_nan=False)


def received_input(person, previous, view):
    """Validate/copy private receipt provenance; this is not conscious recall."""
    from individual_control import MindView
    if not isinstance(view, MindView) or view.person != person:
        raise ValueError("Learning can receive only this individual's controller input")
    staged = dict(previous)
    for message in view.messages:
        if message.kind not in MIND_INPUT_KINDS:
            raise ValueError("Physical audit records are not perceived experience")
        _reference(message.reference)
        signature = (message.kind, _encode(message.content), message.speaker)
        prior = staged.get(message.reference)
        if prior is not None:
            if prior[1:] != signature:
                raise ValueError("A received message reference cannot change its content")
            continue
        staged[message.reference] = (len(staged), *signature)
    return staged


@dataclass(frozen=True)
class Experience:
    reference: str
    person: int
    received_at: float
    kind: str
    source_ref: str
    source_at: float
    speaker: int | None
    encoded_content: str
    believed_speaker: int | None = None

    @property
    def content(self):
        # Each reader gets a copy; changing it cannot alter the original event.
        return json.loads(self.encoded_content)


class ExperienceArchive:
    """One person's inspectable evidence, with no automatic belief updates.

Observed content is supplied by a future perception process; this class does
not certify sensory access or accuracy. Reports record received words/data,
not the truth of a speaker's claims. No band-wide union or broadcast exists.
"""

    def __init__(self, person):
        if type(person) is not int:
            raise ValueError("A personal evidence archive requires a plain individual identity")
        self.person = person
        self._records = {}

    @property
    def records(self):
        return tuple(self._records.values())

    def by_ref(self, reference):
        return self._records[reference]

    def check_append(self, reference, received_at, kind, source_ref, source_at, content, speaker=None, believed_speaker=None):
        """Pure recorder preflight; not a conscious memory/readout interface.

        A restored archive may predate a recorder namespace reservation. Check
        its prospective output before elapsed actors/body/cognition commit,
        retaining exact replay idempotence without overwriting other input.
        """
        for identity in (speaker, believed_speaker):
            if identity is not None and type(identity) is not int:
                raise ValueError("Speaker provenance/recognition must be a plain identity or unknown")
        record = Experience(_reference(reference), self.person, _time(received_at), kind,
                            _reference(source_ref), _time(source_at), speaker, _encode(content), believed_speaker)
        if record.source_at > record.received_at:
            raise ValueError("A source event cannot be in the recipient's future")
        previous = self._records.get(reference)
        if previous is not None:
            if previous != record:
                raise ValueError("An experience reference cannot be reused for different content")
            return previous  # exact replay is idempotent
        return record

    def _append(self, reference, received_at, kind, source_ref, source_at, content, speaker=None, believed_speaker=None):
        record = self.check_append(reference, received_at, kind, source_ref, source_at,
                                   content, speaker, believed_speaker)
        self._records[reference] = record
        return record

    def observe(self, *, recipient, reference, at, source_ref, source_at, content):
        if recipient != self.person:
            raise ValueError("Observation was delivered to a different person")
        if _reference(reference).startswith(_EXECUTION_NAMESPACES):
            raise ValueError("This namespace belongs to the execution recorder")
        return self._append(reference, at, "observation", source_ref, source_at, content)

    def hear(self, *, recipient, speaker, reference, at, communication_ref, spoken_at, content, believed_speaker=None):
        if recipient != self.person:
            raise ValueError("Communication was delivered to a different person")
        if _reference(reference).startswith(_EXECUTION_NAMESPACES):
            raise ValueError("This namespace belongs to the execution recorder")
        if speaker == recipient:
            raise ValueError("Another person's report requires a different speaker")
        # source_at is utterance time, not the date claimed by its contents.
        # False claims and predictions are allowed as reports, never observations.
        # Actual provenance belongs to the audit. Recognition can be absent or
        # mistaken; a source ID must not magically identify itself to a listener.
        return self._append(reference, at, "report", communication_ref, spoken_at, content, speaker, believed_speaker)


@dataclass(frozen=True)
class Selection:
    action: Action
    at_seconds: float
    basis: tuple


class IndividualActions:
    """Connect a selected action's execution to its owner's experience trail.

Selection is supplied by a caller; there is no default or fallback mind.
Tests use explicit fixtures, not evidence that autonomous decisions exist.
The archive stays separate from a future limited, fallible mental memory.
"""

    def __init__(self, person, now_seconds=0):
        self.person = person
        self.clock = ActionExecution(person, now_seconds)
        self.experiences = ExperienceArchive(person)
        self._choices = {}
        self._attempt = 0

    @property
    def selections(self):
        # Retain even a choice abandoned before any work, without turning it
        # into performed work, practice or an automatically recalled memory.
        return tuple(self._choices.values())

    def check_selection(self, action: Action, *, basis=()):
        """Cite only already received personal evidence; no forced rationale.

An empty basis is permitted: this layer must not require every spontaneous
or exploratory action to cite a past event. Reference checks do not prove
the validity or origin of a caller's thinking model.
"""
        basis = tuple(basis)
        self.clock.check_start(action)
        for reference in (action.key, action.choice_ref, action.process_ref):
            _reference(reference)
        if action.choice_ref in self._choices:
            raise ValueError("A new selection needs a new choice reference")
        for reference in basis:
            try:
                evidence = self.experiences.by_ref(reference)
            except KeyError as exc:
                raise ValueError("Selection cites evidence this person never received") from exc
            if evidence.received_at > self.clock.now_seconds:
                raise ValueError("Selection cites an experience from the future")
        return basis

    def select(self, action: Action, *, basis=()):
        basis = self.check_selection(action, basis=basis)
        self.clock.start(action)  # validates ownership and overlap before recording selection
        self._attempt += 1
        self._choices[action.choice_ref] = Selection(action, self.clock.now_seconds, basis)

    def _progress_record_arguments(self, result, sequence):
        # The completion identity belongs to the selected attempt. Extra
        # diagnostic interval records must not change the person's input cue.
        reference = (f"action:{self.person}:{self._attempt}:completed" if result.completed
                     else f"action:{self.person}:{self._attempt}:{sequence}")
        return (reference, result.end_seconds, "performed-action", result.action.choice_ref,
                result.start_seconds,
                dict(action=result.action.key, process_ref=result.action.process_ref,
                     performed_seconds=result.performed_seconds,
                     total_performed_seconds=result.total_performed_seconds,
                     completed=result.completed,
                     basis=list(self._choices[result.action.choice_ref].basis)))

    def check_interval(self, target_seconds):
        """Pure action/recorder preflight before any shared interval commits."""
        result = self.clock.preview_progress(target_seconds)
        if result is not None:
            self.experiences.check_append(*self._progress_record_arguments(result, len(self.clock.history)+1))
        return result

    def advance_to(self, target_seconds):
        self.check_interval(target_seconds)
        result = self.clock.advance_to(target_seconds)
        if result is not None:
            # A record of performed work is not automatic awareness, competence,
            # fatigue, food, materials or understanding. Those processes remain open.
            self.experiences._append(*self._progress_record_arguments(result, len(self.clock.history)))
        return result

    def pause(self):
        self.clock.pause()

    def resume(self):
        self.clock.resume()

    def abandon(self):
        return self.clock.abandon()
