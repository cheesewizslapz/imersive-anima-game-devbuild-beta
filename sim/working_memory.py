"""Scoped associative working-store candidate, NOT a production human mind.

The binding/readout algebra and saturating encoding family were inspected in
Oberauer et al. 2012's author-hosted SOB-CS code (DOI 10.3758/s13423-012-0272-4).
This is deliberately NOT SOB-CS: there is no novelty gating, list vocabulary,
automatic distractor removal, response suppression or response-selection rule.
Its constant encoding asymptote and unit-context convention are explicit
variants, not empirical human constants. See research packet section 27.

Only the distributed weights persist as remembered content. No dictionary of
original items supplies a perfect answer when a cue is read. Interpretation,
context construction, attention and choosing operations remain outside this
component; they are not implemented by naming a vector a thought.
"""
from dataclasses import asdict, dataclass
import json
import math

import numpy as np

from action_execution import elapsed_deadline
from personal_experience import _encode, _reference, _time


class WorkingMemoryUnavailable(RuntimeError):
    pass


LOAD_SIGNAL_SPACE = 'carried-load-signal-v1'


def _positive(value):
    value = float(value)
    if not math.isfinite(value) or value <= 0:
        raise ValueError("An explicit positive finite working-store value is required")
    return value


def _vector(values, count):
    values = tuple(values)
    try:
        valid = len(values) == count and all(type(v) in (int, float) and math.isfinite(v) for v in values)
    except OverflowError:
        valid = False
    if not valid:
        raise ValueError("A finite numerical representation of the declared dimension is required")
    return np.array(values, dtype=float)


@dataclass(frozen=True)
class WorkingStoreProfile:
    context_units: int
    content_units: int
    encoding_rate_per_second: float
    encoding_asymptote: float
    retrieval_seconds: float
    source_ref: str
    applicability: str
    representation_space: str | None = None

    def __post_init__(self):
        for name in ("context_units", "content_units"):
            if type(getattr(self, name)) is not int or getattr(self, name) < 1:
                raise ValueError("Explicit positive representation dimensions are required; these are not item slots")
        for name in ("encoding_rate_per_second", "encoding_asymptote", "retrieval_seconds"):
            object.__setattr__(self, name, _positive(getattr(self, name)))
        if self.encoding_asymptote > 1:
            raise ValueError("This scoped encoding asymptote must be in (0, 1]")
        _reference(self.source_ref)
        _reference(self.applicability)
        if self.representation_space is not None:
            _reference(self.representation_space)
        if self.representation_space == LOAD_SIGNAL_SPACE and self.content_units != 1:
            raise ValueError('This declared load signal representation has one coordinate')


@dataclass(frozen=True)
class WorkingRepresentation:
    values: tuple
    evidence: tuple
    representation_space: str | None = None

    def __post_init__(self):
        values = tuple(self.values)
        _vector(values, len(values))
        if not values:
            raise ValueError("An interpreted representation cannot be empty")
        evidence = tuple(sorted(set(_reference(r) for r in self.evidence)))
        if not evidence:
            raise ValueError("Representation requires current private input evidence")
        object.__setattr__(self, "values", values)
        object.__setattr__(self, "evidence", evidence)
        if self.representation_space is not None:
            _reference(self.representation_space)


def load_representation(view, reference):
    """Identity-transduction fixture for an actually delivered scalar signal.

This known-source transform has no state, archive, world access or heaviness
threshold. It is not a validated human perceptual/conceptual representation.
"""
    from individual_control import MindView
    if type(view) is not MindView:
        raise ValueError("A current copied private mind view is required")
    messages = [message for message in view.messages if message.reference == reference]
    if len(messages) != 1 or messages[0].kind != "observation":
        raise ValueError("This scalar transform requires one current direct load signal")
    content = messages[0].content
    if (type(content) is not dict or set(content) != {"sensation", "reading", "request_ref"}
            or content["sensation"] != "carried-load"):
        raise ValueError("A delivered carried-load signal is required")
    return WorkingRepresentation((content["reading"],), (reference,), LOAD_SIGNAL_SPACE)


def load_working_recollection(message):
    """Read a compatible represented channel, never infer a modality from size.

The space marker identifies numerical model coordinates, not an object's
identity, physical units/truth, or a learned human concept. Generic/foreign
working outputs cannot be reinterpreted as load merely for being scalar.
"""
    from individual_control import MindMessage
    if type(message) is not MindMessage or message.kind != 'recollection':
        raise ValueError('A current private working recollection is required')
    content = message.content
    if (type(content) is not dict or
            set(content) != {'working_representation', 'request_ref', 'representation_space'} or
            content['representation_space'] != LOAD_SIGNAL_SPACE):
        raise ValueError('A compatible explicitly declared load representation space is required')
    _reference(content['request_ref'])
    values = content['working_representation']
    if values is None:
        return None
    if type(values) is not list or len(values) != 1:
        raise ValueError('A scalar load recollection is required')
    return WorkingRepresentation(tuple(values), (message.reference,), LOAD_SIGNAL_SPACE)


@dataclass
class PendingWorking:
    operation: str
    request_ref: str
    started_at: float
    ready_at: float
    context: np.ndarray
    values: np.ndarray | None = None
    initial_weights: np.ndarray | None = None
    evidence: tuple = ()
    representation_space: str | None = None


@dataclass(frozen=True)
class WorkingEvent:
    operation: str
    request_ref: str
    started_at: float
    end_at: float
    completed: bool
    content_json: str

    @property
    def content(self):
        return json.loads(self.content_json)


class AssociativeWorkingStore:
    """Explicitly selected, elapsed binding/readout with overlap interference.

The same unit context reads a superposition, not an original-item lookup.
This limited no-time-decay kernel does not establish that humans never forget
with time, or close retention bypasses elsewhere in arbitrary callbacks.
"""

    def __init__(self, person, *, profile, now_seconds):
        if type(person) is not int or not isinstance(profile, WorkingStoreProfile):
            raise ValueError("Supply an individual owner and explicit working-store profile")
        self.person, self.profile = person, profile
        self.now_seconds = _time(now_seconds)
        self._weights = np.zeros((profile.context_units, profile.content_units))
        self._has_binding = False
        # This records the coordinates of the actual distributed weights.
        # Replacing a profile must not silently relabel existing contents.
        self._representation_space = profile.representation_space
        self._used_requests = set()
        self.pending, self.history = None, []

    def _checked_space(self):
        space = getattr(self.profile, 'representation_space', None)
        if space != getattr(self, '_representation_space', None):
            raise WorkingMemoryUnavailable('Changing representation space requires a represented conversion; stored weights cannot be relabelled')
        return space

    def _context(self, context):
        vector = _vector(context, self.profile.context_units)
        if not math.isclose(math.hypot(*vector), 1., rel_tol=1e-12, abs_tol=1e-12):
            raise ValueError("This variant requires an explicitly constructed unit context; no normalization is invented")
        return vector

    def _check_request(self, request_ref):
        _reference(request_ref)
        if self.pending is not None:
            raise WorkingMemoryUnavailable("Complete or explicitly interrupt this working-store operation")
        if request_ref in self._used_requests:
            raise ValueError("A working-store operation needs a new request reference")

    def _strength(self, duration):
        return self.profile.encoding_asymptote * -math.expm1(-self.profile.encoding_rate_per_second * duration)

    def _bound(self, initial, context, values, duration):
        strength = self._strength(duration)
        with np.errstate(over="ignore", invalid="ignore", under="ignore"):
            addition = strength * np.outer(context, values)
            result = initial + addition
        if not np.isfinite(result).all():
            raise WorkingMemoryUnavailable("Binding exceeds this numerical model; no clipping or replacement memory is supplied")
        # Tiny positive work must not silently disappear into a numerical zero.
        if duration > 0 and np.any(values != 0) and not np.any(addition != 0):
            raise WorkingMemoryUnavailable("Numerical precision cannot represent this binding; no minimum duration is imposed")
        return result

    def check_binding(self, view, *, representation, context, duration_seconds, request_ref):
        from individual_control import MindView
        self._check_request(request_ref)
        if type(view) is not MindView or view.person != self.person:
            raise ValueError("Working representations belong to the receiving individual")
        if not isinstance(representation, WorkingRepresentation):
            raise ValueError("Supply an explicitly interpreted numerical representation")
        if getattr(representation, 'representation_space', None) != self._checked_space():
            raise ValueError('Binding and store representation spaces must agree; no implicit cross-modal conversion')
        # No receipt-history/archive accessor: old raw input cannot be reached
        # through this component. Recalled representations need actual delivery.
        current = {message.reference for message in view.messages
                   if message.kind in ("observation", "report", "recollection")}
        if any(reference not in current for reference in representation.evidence):
            raise ValueError("Binding requires current private input, not a retained audit-history reference")
        vector = _vector(representation.values, self.profile.content_units)
        cue = self._context(context)
        duration = _positive(duration_seconds)
        ready = elapsed_deadline(self.now_seconds, duration)
        self._bound(self._weights, cue, vector, ready-self.now_seconds)
        return cue, vector, ready

    def request_binding(self, view, *, representation, context, duration_seconds, request_ref):
        cue, vector, ready = self.check_binding(view, representation=representation, context=context,
            duration_seconds=duration_seconds, request_ref=request_ref)
        self.pending = PendingWorking("bind", request_ref, self.now_seconds, ready,
                                      cue, vector, self._weights.copy(), representation.evidence,
                                      self._checked_space())
        self._used_requests.add(request_ref)
        return self.pending

    def check_retrieval(self, *, context, request_ref):
        self._check_request(request_ref)
        self._checked_space()
        cue = self._context(context)
        ready = elapsed_deadline(self.now_seconds, self.profile.retrieval_seconds)
        with np.errstate(over="ignore", invalid="ignore"):
            output = cue @ self._weights
        if not np.isfinite(output).all():
            raise WorkingMemoryUnavailable("Cue readout exceeds this numerical model")
        return cue, ready

    def request_retrieval(self, *, context, request_ref):
        cue, ready = self.check_retrieval(context=context, request_ref=request_ref)
        self.pending = PendingWorking("retrieve", request_ref, self.now_seconds, ready, cue,
                                      representation_space=self._checked_space())
        self._used_requests.add(request_ref)
        return self.pending

    def check_interval(self, target_seconds):
        """Pure domain preflight before any shared body/world time advances."""
        target = _time(target_seconds)
        space = self._checked_space()
        if target < self.now_seconds:
            raise ValueError("Working-store time cannot move backwards")
        pending = self.pending
        if pending is None:
            return target, None
        if getattr(pending, 'representation_space', None) != space:
            raise WorkingMemoryUnavailable('Pending working state has no compatible representation space')
        end = min(target, pending.ready_at)
        weights = None
        if pending.operation == "bind" and end > self.now_seconds:
            weights = self._bound(pending.initial_weights, pending.context, pending.values, end-pending.started_at)
        return end, weights

    def advance_to(self, target_seconds):
        end, weights = self.check_interval(target_seconds)
        pending = self.pending
        if pending is None:
            self.now_seconds = end
            return None
        if weights is not None:
            self._weights = weights
            self._has_binding = True
        self.now_seconds = end
        if end < pending.ready_at:
            return None
        if pending.operation == "retrieve":
            # Availability of a distributed output is not certainty, accuracy,
            # physical truth, food identity or recovery of an original item.
            output = (pending.context @ self._weights).tolist() if self._has_binding else None
            content = dict(working_representation=output, request_ref=pending.request_ref)
            if self._checked_space() is not None:
                content['representation_space'] = self._checked_space()
        else:
            content = dict(operation="working-bind", completed=True, request_ref=pending.request_ref)
        event = WorkingEvent(pending.operation, pending.request_ref, pending.started_at,
                             end, True, _encode(content))
        self.pending = None
        self.history.append(event)
        return event

    def cancel(self, *, source_ref):
        _reference(source_ref)
        if self.pending is None:
            raise WorkingMemoryUnavailable("There is no working-store operation to interrupt")
        pending = self.pending
        event = WorkingEvent(pending.operation, pending.request_ref, pending.started_at,
            self.now_seconds, False, _encode(dict(interrupted_by=source_ref)))
        self.pending = None
        self.history.append(event)
        return event  # performed partial binding persists; no automatic restart

    def audit_state(self):
        return dict(person=self.person, now_seconds=self.now_seconds, profile=asdict(self.profile),
                    weights=self._weights.tolist(), has_binding=self._has_binding,
                    pending_operation=None if self.pending is None else self.pending.operation)
