"""Explicitly scoped, individual cued-retrieval candidate; NOT a whole mind.

Base-level/latency model family: Anderson et al. 2004, DOI
10.1037/0033-295X.111.4.1036; no model defaults or production rules imported.
All coefficients/encoding timing require an explicit profile. Examples are
synthetic. Cue interpretation, reconstruction, affect and calibration remain
open. Original encoded impressions can be wrong; no world access is supplied.
"""
from dataclasses import asdict, dataclass, field
import json
import math

from experienced_learning import PerceivedState
from personal_experience import _encode, _reference, _time, received_input
from sim_rng import Stream


class MemoryBusy(RuntimeError):
    pass


class MemoryModelUnavailable(RuntimeError):
    pass


class MemoryOperationUnavailable(ValueError):
    """An attached process may mutate only through its owning engine driver."""


def finite(value, *, positive=False):
    value = float(value)
    if not math.isfinite(value) or (positive and value <= 0):
        raise ValueError("A finite scoped memory-model value is required")
    return value


def cues(values):
    return tuple(sorted(set(_reference(value) for value in values)))


@dataclass(frozen=True)
class MemoryProfile:
    decay_exponent: float
    noise_scale: float
    retrieval_threshold: float
    latency_factor_seconds: float
    encoding_seconds: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        for key in ("decay_exponent", "latency_factor_seconds", "encoding_seconds"):
            object.__setattr__(self, key, finite(getattr(self, key), positive=True))
        object.__setattr__(self, "retrieval_threshold", finite(self.retrieval_threshold))
        object.__setattr__(self, "noise_scale", finite(self.noise_scale))
        if self.noise_scale < 0:
            raise ValueError("Noise scale cannot be negative")
        _reference(self.source_ref)
        _reference(self.applicability)
        self.latency(self.retrieval_threshold)

    def latency(self, activation):
        try:
            result = self.latency_factor_seconds * math.exp(-activation)
        except OverflowError as exc:
            raise MemoryModelUnavailable("Memory latency is outside representable time") from exc
        if not math.isfinite(result) or result <= 0:
            raise MemoryModelUnavailable("Memory latency is outside representable time")
        return result


@dataclass
class Trace:
    key: str
    cue_tokens: tuple
    features_json: str
    evidence: tuple
    presentations: list


@dataclass(frozen=True)
class PendingMemory:
    request_ref: str
    operation: str
    started_at: float
    ready_at: float
    trace_key: str | None
    encoded_trace: tuple | None = None
    current_input_validated: bool = False


@dataclass(frozen=True)
class MemoryEvent:
    request_ref: str
    operation: str
    started_at: float
    end_at: float
    completed: bool
    encoded_content: str

    @property
    def content(self):
        return json.loads(self.encoded_content)


@dataclass(frozen=True)
class _TraceCompletion:
    key: str
    existing_trace: Trace | None = field(repr=False, compare=False)
    cue_tokens: tuple
    features_json: str
    evidence: tuple
    presentation: float


@dataclass(frozen=True)
class MemoryCompletionPlan:
    """Backend-only checked delta; never a person's remembered content.

    Frozen payload and source signatures protect the engine operation contract,
    not arbitrary Python code. Object links deliberately survive joint pickle
    checkpoints through aliases. No plan is registered on the component.
    """
    component: object = field(repr=False, compare=False)
    driver: object = field(repr=False, compare=False)
    owner: int
    version: int
    source_signature: tuple = field(repr=False)
    source_profile: MemoryProfile = field(repr=False, compare=False)
    source_pending: PendingMemory | None = field(repr=False, compare=False)
    source_traces: tuple = field(repr=False, compare=False)
    source_rng: object = field(repr=False, compare=False)
    target_seconds: float
    prospective_seconds: float
    trace_key: str | None
    trace_delta: _TraceCompletion | None = field(repr=False)
    event: MemoryEvent | None
    checked_payload: tuple = field(repr=False)


def _signature(value):
    """Immutable exact plain-state signature, without retaining mutable data."""
    if value is None or type(value) in (str, bool, int):
        return (type(value).__name__, value)
    if type(value) is float and math.isfinite(value):
        return ('float', value.hex())
    if type(value) in (tuple, list):
        return (type(value).__name__, tuple(_signature(item) for item in value))
    if type(value) in (set, frozenset):
        return (type(value).__name__, tuple(sorted(_signature(item) for item in value)))
    if type(value) is dict and all(type(key) is str for key in value):
        return ('dict', tuple((key, _signature(item)) for key, item in sorted(value.items())))
    raise MemoryModelUnavailable('Unsupported restored memory state needs explicit migration')


def _event_signature(event):
    if event is None:
        return None
    if type(event) is not MemoryEvent:
        raise MemoryModelUnavailable('Unsupported memory history event')
    return _signature((event.request_ref, event.operation, event.started_at,
                       event.end_at, event.completed, event.encoded_content))


def _payload_signature(target, prospective, trace_key, delta, event):
    if delta is not None and type(delta) is not _TraceCompletion:
        raise MemoryOperationUnavailable('Unsupported memory trace completion delta')
    trace_values = None if delta is None else (
        delta.key, delta.cue_tokens, delta.features_json, delta.evidence,
        delta.presentation)
    return (_signature((target, prospective, trace_key, trace_values)),
            _event_signature(event))


class CuedMemory:
    """One person's fallible access to explicitly encoded private impressions.

One cognitive operation is represented at a time, independently of physical
work. No daily quota or default encoding/recall schedule exists. Encoding is
requested explicitly; receipt bookkeeping does not become conscious recall.
This candidate uses base-level activation only, not full ACT-R cognition.
"""

    def __init__(self, person, *, profile, run_seed, now_seconds):
        if type(person) is not int or type(run_seed) is not int or not isinstance(profile, MemoryProfile):
            raise ValueError("Supply an individual, explicit profile and run seed")
        self.person, self.profile = person, profile
        self.now_seconds = _time(now_seconds)
        self.rng = Stream(run_seed, f"individual:{person}:cued-memory")
        self._received, self._traces, self._used_requests = {}, {}, set()
        # Receipt provenance is not an indefinitely accessible mental buffer.
        # This marks the input snapshot at which an operation can be selected;
        # it is not a biological forgetting rate or an encoding schedule.
        self._current_input, self._current_input_at = frozenset(), None
        self.pending, self.history = None, []
        self._engine_key, self._engine_owner = None, None
        # Engine transaction bookkeeping only. Observer partitions can change
        # this counter; it is not cognition, time, history or a learning input.
        self._completion_version = 0

    def _bind_engine_driver(self, driver):
        """Seal this exact component on attachment; no world backreference.

        This is an engine API contract, not a Python security sandbox. Detached
        scientific components retain explicit standalone operation. A bound
        component cannot be rebound or silently treated as standalone.
        """
        if (type(driver) is not object or getattr(self, '_engine_key', None) is not None
                or getattr(self, '_engine_owner', None) is not None):
            raise MemoryOperationUnavailable('Attached current private input and operations need their original engine driver')
        self._engine_key, self._engine_owner = driver, self.person

    def _check_engine_binding(self, person, driver):
        if (driver is None or type(driver) is not object or self.person != person
                or getattr(self, '_engine_owner', None) != person
                or getattr(self, '_engine_key', None) is not driver):
            raise MemoryOperationUnavailable('Attached current private input and operations lost their original engine driver; unsupported checkpoints need explicit trusted migration')

    def _check_engine_driver(self, driver):
        key, owner = getattr(self, '_engine_key', None), getattr(self, '_engine_owner', None)
        if key is None and owner is None and driver is None:
            return  # explicit standalone component, not a session attachment
        self._check_engine_binding(self.person, driver)

    def receive(self, view, *, _driver=None):
        self._check_engine_driver(_driver)
        received = received_input(self.person, self._received, view)
        current = frozenset(message.reference for message in view.messages)
        self._received = received
        self._current_input, self._current_input_at = current, self.now_seconds

    def _check_request(self, request_ref):
        _reference(request_ref)
        if self.pending is not None:
            raise MemoryBusy("Finish or explicitly cancel this person's current cognitive operation")
        if request_ref in self._used_requests:
            raise ValueError("A new cognitive operation requires a new request reference")

    def _ready(self, duration):
        result = self.now_seconds + duration
        if not math.isfinite(result) or result <= self.now_seconds:
            raise MemoryModelUnavailable("The elapsed clock cannot represent this cognitive duration; no minimum delay is invented")
        return result

    def check_encode(self, *, state, cue_tokens, trace_key, request_ref):
        self._check_request(request_ref)
        if not isinstance(state, PerceivedState):
            raise ValueError("Encoding needs an explicitly interpreted personal impression")
        _reference(trace_key)
        cue_tokens = cues(cue_tokens)
        if any(reference not in self._received for reference in state.evidence):
            raise ValueError("Cannot encode evidence this person never received")
        if (getattr(self, "_current_input_at", None) != self.now_seconds or
                any(reference not in getattr(self, "_current_input", ()) for reference in state.evidence)):
            raise ValueError("Encoding requires current private input, not raw receipt history; retain or recall an impression through a represented process")
        old = self._traces.get(trace_key)
        if old is not None and (old.features_json != state.features_json or old.cue_tokens != cue_tokens):
            raise ValueError("A changed impression needs a distinct trace or represented reconstruction process")
        self._ready(self.profile.encoding_seconds)
        return cue_tokens

    def request_encode(self, *, state, cue_tokens, trace_key, request_ref, _driver=None):
        self._check_engine_driver(_driver)
        cue_tokens = self.check_encode(state=state, cue_tokens=cue_tokens, trace_key=trace_key, request_ref=request_ref)
        self.pending = PendingMemory(request_ref, "encode", self.now_seconds, self._ready(self.profile.encoding_seconds),
                                     trace_key, (cue_tokens, state.features_json, state.evidence),
                                     current_input_validated=True)
        self._used_requests.add(request_ref)
        return self.pending

    def base_activation(self, trace_key, *, at_seconds=None):
        # Observer/model inspection only: no noise draw, rehearsal or state edit.
        at = self.now_seconds if at_seconds is None else _time(at_seconds)
        ages = [at-t for t in self._traces[trace_key].presentations]
        if not ages or min(ages) <= 0:
            raise MemoryModelUnavailable("The point-presentation model needs positive elapsed ages")
        terms = [-self.profile.decay_exponent * math.log(age) for age in ages]
        peak = max(terms)
        result = peak + math.log(math.fsum(math.exp(term-peak) for term in terms))
        if not math.isfinite(result):
            raise MemoryModelUnavailable("Activation is outside this numerical model's domain")
        return result

    def _matching(self, cue_tokens):
        required = set(cues(cue_tokens))
        return [(key, self.base_activation(key)) for key, trace in self._traces.items()
                if required.issubset(trace.cue_tokens)]

    def check_recall(self, *, cue_tokens, request_ref):
        self._check_request(request_ref)
        matching = self._matching(cue_tokens)
        self._ready(self.profile.latency(self.profile.retrieval_threshold))
        if matching:
            # Stream uniforms have 53 bits. Preflight the greatest possible
            # activation before sampling, so clock precision cannot fail after
            # some other individual's already-validated task has begun.
            peak = max(value for _, value in matching) + self.profile.noise_scale * math.log(2**53-1)
            self._ready(self.profile.latency(max(peak, self.profile.retrieval_threshold)))
        return matching

    def request_recall(self, *, cue_tokens, request_ref, _driver=None):
        self._check_engine_driver(_driver)
        matching = self.check_recall(cue_tokens=cue_tokens, request_ref=request_ref)
        activations = []
        for key, value in matching:
            if self.profile.noise_scale:
                u = self.rng.random()
                while u == 0:  # numerical open interval, not a cognitive cutoff
                    u = self.rng.random()
                value += self.profile.noise_scale * (math.log(u)-math.log1p(-u))
            activations.append((key, value))
        trace_key, activation = None, self.profile.retrieval_threshold
        if activations:
            peak = max(value for _, value in activations)
            if peak > self.profile.retrieval_threshold:
                tied = [key for key, value in activations if value == peak]
                # Unbiased finite-precision tie resolution, not identifier order.
                trace_key = tied[0] if len(tied) == 1 else self.rng.choice(tied)
                activation = peak
        self.pending = PendingMemory(request_ref, "recall", self.now_seconds,
            self._ready(self.profile.latency(activation)), trace_key)
        self._used_requests.add(request_ref)
        return self.pending

    def cancel(self, *, source_ref, _driver=None):
        self._check_engine_driver(_driver)
        _reference(source_ref)
        if self.pending is None:
            raise MemoryBusy("There is no cognitive operation to cancel")
        pending, self.pending = self.pending, None
        event = MemoryEvent(pending.request_ref, pending.operation, pending.started_at, self.now_seconds,
                            False, _encode({"interrupted_by": source_ref}))
        self.history.append(event)
        return event  # no completed encoding or successful-retrieval rehearsal

    def check_interval(self, target_seconds):
        """Pure preflight, including checkpoints predating input validation."""
        target = _time(target_seconds)
        if target < self.now_seconds:
            raise ValueError("Cognitive time cannot move backwards")
        if (self.pending is not None and self.pending.operation == "encode" and
                not getattr(self.pending, "current_input_validated", False)):
            raise MemoryModelUnavailable("Pending encoding has no current-input validation; explicitly cancel it and supply current experience or recollection")
        return target

    def _completion_source_signature(self):
        """Validate supported state and copy all completion-relevant contents.

        The admission snapshot remains sufficient for pending encoding even if
        another private input has since arrived. It is not checked against the
        current input window again. Recall was selected at request time.
        """
        try:
            now = _time(self.now_seconds)
            if type(self.person) is not int or not isinstance(self.profile, MemoryProfile):
                raise ValueError('Unsupported owner or profile')
            version = getattr(self, '_completion_version', 0)
            if type(version) is not int or version < 0:
                raise ValueError('Unsupported completion version')
            if type(self._traces) is not dict or type(self.history) is not list:
                raise ValueError('Unsupported trace or history container')
            if type(self._used_requests) is not set:
                raise ValueError('Unsupported request history')
            for reference in self._used_requests:
                _reference(reference)
            traces = []
            for key, trace in self._traces.items():
                _reference(key)
                if type(trace) is not Trace or trace.key != key:
                    raise ValueError('A retained trace must match its original key')
                if type(trace.cue_tokens) is not tuple or cues(trace.cue_tokens) != trace.cue_tokens:
                    raise ValueError('Unsupported trace cues')
                if type(trace.features_json) is not str or _encode(json.loads(trace.features_json)) != trace.features_json:
                    raise ValueError('Unsupported trace impression')
                if (type(trace.evidence) is not tuple or not trace.evidence or
                        tuple(sorted(set(_reference(ref) for ref in trace.evidence))) != trace.evidence):
                    raise ValueError('Unsupported trace evidence')
                if type(trace.presentations) is not list or not trace.presentations:
                    raise ValueError('Unsupported trace presentations')
                times = tuple(_time(at) for at in trace.presentations)
                if tuple(sorted(times)) != times or times[-1] > now:
                    raise ValueError('Unsupported trace presentation clock')
                traces.append((key, trace.key, trace.cue_tokens, trace.features_json,
                               trace.evidence, tuple(trace.presentations)))
            for event in self.history:
                _event_signature(event)
                _reference(event.request_ref)
                if (event.operation not in ('encode', 'recall') or type(event.completed) is not bool or
                        not _time(event.started_at) <= _time(event.end_at) <= now or
                        _encode(json.loads(event.encoded_content)) != event.encoded_content):
                    raise ValueError('Unsupported memory history')
            pending = self.pending
            pending_values = None
            if pending is not None:
                if type(pending) is not PendingMemory:
                    raise ValueError('Unsupported pending memory operation')
                _reference(pending.request_ref)
                if (pending.request_ref not in self._used_requests or
                        pending.operation not in ('encode', 'recall') or
                        not _time(pending.started_at) <= now <= _time(pending.ready_at) or
                        pending.ready_at <= pending.started_at):
                    raise ValueError('Unsupported pending operation clock or request')
                if pending.operation == 'encode':
                    if pending.current_input_validated is not True:
                        raise MemoryModelUnavailable('Pending encoding has no current-input validation; explicitly cancel it and supply current experience or recollection')
                    _reference(pending.trace_key)
                    encoded = pending.encoded_trace
                    if type(encoded) is not tuple or len(encoded) != 3:
                        raise ValueError('Unsupported pending encoding payload')
                    cue_tokens, features, evidence = encoded
                    if (type(cue_tokens) is not tuple or cues(cue_tokens) != cue_tokens or
                            type(features) is not str or _encode(json.loads(features)) != features or
                            type(evidence) is not tuple or not evidence or
                            tuple(sorted(set(_reference(ref) for ref in evidence))) != evidence or
                            any(ref not in self._received for ref in evidence)):
                        raise ValueError('Unsupported pending encoding snapshot')
                    trace = self._traces.get(pending.trace_key)
                    if trace is not None and (trace.cue_tokens != cue_tokens or trace.features_json != features):
                        raise ValueError('Pending encoding conflicts with the retained trace impression')
                elif (pending.encoded_trace is not None or pending.current_input_validated is not False or
                      (pending.trace_key is not None and pending.trace_key not in self._traces)):
                    raise ValueError('Selected recall trace is missing or the pending recall is unsupported')
                pending_values = (pending.request_ref, pending.operation, pending.started_at,
                                  pending.ready_at, pending.trace_key, pending.encoded_trace,
                                  pending.current_input_validated)
            rng = self.rng
            random_state = (rng._i, rng._j, rng._u, rng._n, rng.g.bit_generator.state)
            return _signature((self.person, now, asdict(self.profile), version,
                               self._received, getattr(self, '_current_input', frozenset()),
                               getattr(self, '_current_input_at', None), self._used_requests,
                               tuple(traces), pending_values,
                               tuple(_event_signature(event) for event in self.history), random_state))
        except (ValueError, TypeError, AttributeError, KeyError) as exc:
            if isinstance(exc, MemoryModelUnavailable):
                raise
            raise MemoryModelUnavailable('Unsupported or inconsistent restored memory completion state') from exc

    def preview_completion(self, target_seconds, *, _driver=None):
        """Pure backend plan: no noise draw, retrieval choice or rehearsal."""
        self._check_engine_driver(_driver)  # before reading a selected key
        target = self.check_interval(target_seconds)
        signature = self._completion_source_signature()
        pending, event, delta = self.pending, None, None
        prospective, trace_key = target, None if pending is None else pending.trace_key
        if pending is not None and target >= pending.ready_at:
            prospective = pending.ready_at
            trace = self._traces.get(trace_key)
            if pending.operation == 'encode':
                cue_tokens, features, evidence = pending.encoded_trace
                evidence = evidence if trace is None else tuple(sorted(set(trace.evidence) | set(evidence)))
                delta = _TraceCompletion(trace_key, trace, cue_tokens, features, evidence, pending.started_at)
                content = {'operation': 'encode', 'completed': True, 'request_ref': pending.request_ref}
            else:
                if trace is not None:
                    delta = _TraceCompletion(trace_key, trace, trace.cue_tokens, trace.features_json,
                                             trace.evidence, pending.started_at)
                content = {'recalled': trace is not None,
                           'impression': json.loads(trace.features_json) if trace is not None else None,
                           'request_ref': pending.request_ref}
            event = MemoryEvent(pending.request_ref, pending.operation, pending.started_at,
                                prospective, True, _encode(content))
        payload = _payload_signature(target, prospective, trace_key, delta, event)
        return MemoryCompletionPlan(self, _driver, self.person,
            getattr(self, '_completion_version', 0), signature, self.profile, pending,
            tuple(self._traces.items()), self.rng, target, prospective, trace_key, delta, event, payload)

    def check_completion_plan(self, plan, *, _driver=None):
        """Pure shared validator for an owned prospective completion."""
        self._check_engine_driver(_driver)
        if (type(plan) is not MemoryCompletionPlan or plan.component is not self or
                plan.driver is not _driver or type(plan.owner) is not int or plan.owner != self.person or
                type(plan.version) is not int or
                plan.version != getattr(self, '_completion_version', 0) or
                plan.source_profile is not self.profile or plan.source_pending is not self.pending or
                plan.source_rng is not self.rng or
                len(plan.source_traces) != len(self._traces) or
                tuple(key for key, _ in plan.source_traces) != tuple(self._traces) or
                any(self._traces.get(key) is not trace for key, trace in plan.source_traces)):
            raise MemoryOperationUnavailable('Stale or foreign memory completion plan')
        if (plan.source_signature != self._completion_source_signature() or
                plan.checked_payload != _payload_signature(plan.target_seconds, plan.prospective_seconds,
                                                           plan.trace_key, plan.trace_delta, plan.event)):
            raise MemoryOperationUnavailable('Stale or altered memory completion plan')
        delta = plan.trace_delta
        if delta is not None and self._traces.get(delta.key) is not delta.existing_trace:
            raise MemoryOperationUnavailable('Stale memory trace completion link')
        return plan

    def commit_completion(self, plan, *, _driver=None):
        """Apply the checked event and delta, with no model recomputation."""
        self.check_completion_plan(plan, _driver=_driver)
        delta = plan.trace_delta
        if plan.event is None and plan.prospective_seconds == self.now_seconds:
            # The old standalone API treats advance_to(now) as observation.
            # A repeated checked no-op is idempotent, not a cognitive event.
            return None
        # All validation precedes mutation. Preserve an existing Trace and its
        # presentation list aliases; a successful recall is rehearsal only.
        if delta is not None:
            if delta.existing_trace is None:
                self._traces[delta.key] = Trace(delta.key, delta.cue_tokens,
                    delta.features_json, delta.evidence, [delta.presentation])
            else:
                delta.existing_trace.presentations.append(delta.presentation)
                if plan.event.operation == 'encode':
                    delta.existing_trace.evidence = delta.evidence
        self.now_seconds = plan.prospective_seconds
        if plan.event is not None:
            self.pending = None
            self.history.append(plan.event)
        self._completion_version = plan.version + 1
        return plan.event

    def advance_to(self, target_seconds, *, _driver=None):
        return self.commit_completion(self.preview_completion(target_seconds, _driver=_driver), _driver=_driver)

    def audit_state(self):
        return dict(person=self.person, now_seconds=self.now_seconds,
                    traces=[dict(key=t.key, cue_tokens=t.cue_tokens, impression=json.loads(t.features_json),
                                 evidence=t.evidence, presentations=list(t.presentations)) for t in self._traces.values()],
                    profile=asdict(self.profile))
