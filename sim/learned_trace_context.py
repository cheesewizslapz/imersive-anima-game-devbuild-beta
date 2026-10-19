"""Conditional trace-aggregate context prototype; not a complete mind.

The one-hot row/column reduction of CMR-family learned associations is used
without preexperimental, semantic, primacy or emotion terms. This is a declared
hybrid representation alongside existing ACT-R retrieval, not fitted human
cognition. No recall competition, activity chooser or reward is supplied.
The encoding-start snapshot and existing signed context geometry are explicit
prototype transfers. See source-equation-transfer-review.json.
"""
from dataclasses import asdict, dataclass, field
from fractions import Fraction
import math

import numpy as np

from cued_memory import CuedMemory, MemoryBusy, MemoryCompletionPlan
from experienced_learning import PerceivedState
from personal_context import ContextModelUnavailable, ContextProfile, PersonalContext
from personal_experience import _reference


class AssociationStateUnavailable(RuntimeError):
    pass


def signature(value):
    if value is None or type(value) in (str, int, bool):
        return (type(value).__name__, value)
    if type(value) is float and math.isfinite(value):
        return ('float', value.hex())
    if type(value) is Fraction:
        return ('fraction', value.numerator, value.denominator)
    if type(value) in (tuple, list):
        return (type(value).__name__, tuple(signature(item) for item in value))
    if type(value) is dict and all(type(key) is str for key in value):
        return ('dict', tuple((key, signature(item)) for key, item in sorted(value.items())))
    raise AssociationStateUnavailable('Unsupported learned-context state')


@dataclass(frozen=True)
class AssociationProfile:
    gamma_fc: float
    gamma_cf: float
    basis_ref: str
    source_ref: str
    applicability: str

    def __post_init__(self):
        for name in ('gamma_fc', 'gamma_cf'):
            value = float(getattr(self, name))
            if not math.isfinite(value) or value < 0:
                raise ValueError('Explicit finite nonnegative association gains are required')
            object.__setattr__(self, name, value)
        for value in (self.basis_ref, self.source_ref, self.applicability):
            _reference(value)


@dataclass(frozen=True)
class EncodingContext:
    pending: object = field(repr=False, compare=False)
    values: tuple
    basis_ref: str


@dataclass(frozen=True)
class AssociationRow:
    trace: object = field(repr=False, compare=False)
    basis_ref: str
    u: tuple
    v: tuple
    completed_encodes: int


@dataclass(frozen=True)
class EncodingStartPlan:
    component: object = field(repr=False, compare=False)
    driver: object = field(repr=False, compare=False)
    source_signature: tuple = field(repr=False)
    memory_signature: tuple = field(repr=False)
    state: PerceivedState
    cue_tokens: tuple
    trace_key: str
    request_ref: str
    context_start: tuple
    checked_payload: tuple = field(repr=False)


@dataclass(frozen=True)
class AssociationCompletionPlan:
    component: object = field(repr=False, compare=False)
    driver: object = field(repr=False, compare=False)
    source_signature: tuple = field(repr=False)
    memory_plan: MemoryCompletionPlan = field(repr=False, compare=False)
    source_rows: tuple = field(repr=False, compare=False)
    source_encoding: EncodingContext | None = field(repr=False, compare=False)
    status: str
    row_key: str | None
    row_u: tuple | None
    row_v: tuple | None
    row_count: int | None
    context_after: tuple | None
    checked_payload: tuple = field(repr=False)


def direction(aggregate):
    """Normalize exact learned sums before float conversion; zero is absent."""
    scale = max(abs(value) for value in aggregate)
    if scale == 0:
        return None
    scaled = tuple(float(value/scale) for value in aggregate)
    norm = math.hypot(*scaled)
    if not math.isfinite(norm) or norm == 0:
        raise ContextModelUnavailable('The learned direction cannot be represented')
    return tuple(value/norm for value in scaled)


def normalized_step(current, incoming, beta):
    """Existing normalized context law, with no raw-input projection again.

    This retains the source's positive-root law on declared signed coordinates.
    In particular beta=1 and exactly opposing vectors retains old current;
    it is not advertised as a calibrated full-replacement rule.
    """
    dot = math.fsum(a*b for a, b in zip(current, incoming))
    if not -1.-1e-12 <= dot <= 1.+1e-12:
        raise ContextModelUnavailable('Context geometry is outside the normalized model')
    dot = max(-1., min(1., dot))  # existing numerical unit-roundoff convention
    complement = (1.-beta)*(1.+beta)
    root = math.hypot(math.sqrt(complement), beta*dot)
    denominator = root+beta*dot
    rho = (complement/denominator if denominator else 0.) if dot >= 0 else root-beta*dot
    updated = tuple(rho*a+beta*b for a, b in zip(current, incoming))
    if (not all(math.isfinite(value) for value in updated) or
            not math.isclose(math.hypot(*updated), 1., rel_tol=1e-10, abs_tol=1e-10)):
        raise ContextModelUnavailable('The normalized learned-context update cannot be represented')
    scale = max(abs(value) for value in updated)
    scaled = tuple(value/scale for value in updated)
    norm = math.hypot(*scaled)
    return tuple(value/norm for value in scaled)


class LearnedTraceContext:
    """Owned experimental mechanism, with no input/choice scheduling.

    This staged combined transaction owns explicit encode admission and memory
    completion so a first learned row can bind the actual newly created Trace.
    It does not reconstruct associations from an archive or presentations.
    Exact context/profile identity is pinned; basis_ref remains an explicit
    declaration because current PersonalContext has no typed semantic basis.
    """
    def __init__(self, person, *, memory, context, profile, _driver=None):
        if type(memory) is not CuedMemory:
            raise ValueError('Supply the exact separately owned CuedMemory')
        memory._check_engine_driver(_driver)
        if (type(person) is not int or type(context) is not PersonalContext or
                type(profile) is not AssociationProfile or memory.person != person or context.person != person):
            raise ValueError('Memory, context and associations need the same individual owner')
        if hasattr(context, '_check_engine_driver'):
            # Session may construct and purely validate before the one-time
            # binding. This grants no operation authority: _check_driver still
            # requires the supplied original driver at every public boundary.
            unbound = (getattr(context, '_engine_key', None) is None and
                       getattr(context, '_engine_owner', None) is None)
            context._check_engine_driver(None if unbound else _driver)
        self.person, self.memory, self.context, self.profile = person, memory, context, profile
        self._owner, self._memory, self._context = person, memory, context
        self._memory_profile, self._context_profile, self._profile = memory.profile, context.profile, profile
        self._driver = _driver
        self._rows, self._completed_encodings = {}, {}
        self._encoding = None
        self._reinstatements = 0

    def _check_driver(self, driver):
        self._memory._check_engine_driver(driver)
        if hasattr(self._context, '_check_engine_driver'):
            self._context._check_engine_driver(driver)
        if (driver is not self._driver or self.person != self._owner or self.memory is not self._memory or
                self.context is not self._context or self.profile is not self._profile or
                self.memory.person != self._owner or self.context.person != self._owner or
                self.memory.profile is not self._memory_profile or self.context.profile is not self._context_profile):
            raise AssociationStateUnavailable('The original individual memory/context/profile binding changed')

    def _source_signature(self):
        current = self.context.current
        dimension = self.context.profile.dimensions
        if (len(current) != dimension or not all(math.isfinite(value) for value in current) or
                not math.isclose(math.hypot(*current), 1., rel_tol=1e-12, abs_tol=1e-12)):
            raise AssociationStateUnavailable('An explicit current owned unit context is required')
        rows = []
        for key, row in self._rows.items():
            if (type(row) is not AssociationRow or row.trace is not self.memory._traces.get(key) or
                    row.basis_ref != self.profile.basis_ref or len(row.u) != dimension or len(row.v) != dimension or
                    any(type(value) is not Fraction for value in (*row.u, *row.v)) or
                    type(row.completed_encodes) is not int or row.completed_encodes <= 0):
                raise AssociationStateUnavailable('Learned row lost its original trace/basis binding')
            count = sum(record[0] == key for record in self._completed_encodings.values())
            if count != row.completed_encodes:
                raise AssociationStateUnavailable('Completed encoding receipts and learned row disagree')
            rows.append((key, row.basis_ref, row.u, row.v, row.completed_encodes))
        captured = self._encoding
        captured_values = None if captured is None else (captured.pending.request_ref,
            captured.pending.trace_key, captured.pending.started_at, captured.pending.ready_at,
            captured.values, captured.basis_ref)
        if captured is not None and (captured.pending is not self.memory.pending or
                captured.pending.operation != 'encode' or captured.basis_ref != self.profile.basis_ref or
                len(captured.values) != dimension or
                not all(math.isfinite(value) for value in captured.values) or
                not math.isclose(math.hypot(*captured.values), 1., rel_tol=1e-12, abs_tol=1e-12)):
            raise AssociationStateUnavailable('An encoding start snapshot was orphaned or changed')
        return signature((self.person, asdict(self.profile), asdict(self.context.profile), current,
            self.context._receipts, self.context._updates, rows, self._completed_encodings,
            captured_values, self._reinstatements))

    def check_state(self, *, _driver=None):
        """Pure backend source capture for original-owner Session checks."""
        self._check_driver(_driver)
        return self._source_signature()

    def preview_encode_start(self, *, state, cue_tokens, trace_key, request_ref, _driver=None):
        self._check_driver(_driver)
        source = self._source_signature()
        cue_tokens = self.memory.check_encode(state=state, cue_tokens=cue_tokens,
                                               trace_key=trace_key, request_ref=request_ref)
        if self._encoding is not None:
            raise AssociationStateUnavailable('Finish or cancel the original selected encoding')
        values = self.context.current
        payload = signature((state.features_json, state.evidence, cue_tokens, trace_key, request_ref, values))
        return EncodingStartPlan(self, _driver, source, self.memory._completion_source_signature(),
                                 state, cue_tokens, trace_key, request_ref, values, payload)

    def commit_encode_start(self, plan, *, _driver=None):
        self._check_driver(_driver)
        if (type(plan) is not EncodingStartPlan or plan.component is not self or plan.driver is not _driver or
                plan.source_signature != self._source_signature() or
                plan.memory_signature != self.memory._completion_source_signature() or
                plan.checked_payload != signature((plan.state.features_json, plan.state.evidence,
                    plan.cue_tokens, plan.trace_key, plan.request_ref, plan.context_start))):
            raise AssociationStateUnavailable('Stale or altered selected encoding-start plan')
        pending = self.memory.request_encode(state=plan.state, cue_tokens=plan.cue_tokens,
            trace_key=plan.trace_key, request_ref=plan.request_ref, _driver=_driver)
        self._encoding = EncodingContext(pending, plan.context_start, self.profile.basis_ref)
        return pending

    def request_encode(self, **arguments):
        driver = arguments.get('_driver')
        return self.commit_encode_start(self.preview_encode_start(**arguments), _driver=driver)

    def check_cancel_memory(self, *, source_ref, _driver=None):
        self._check_driver(_driver)
        self._source_signature()
        _reference(source_ref)
        if self.memory.pending is None:
            raise MemoryBusy('There is no selected memory operation to cancel')
        # Deliberately do not demand a valid encoding payload here: the old
        # memory API permits explicit cancellation of unsupported pending work.
        return self.memory.pending

    def cancel_memory(self, *, source_ref, _driver=None):
        self.check_cancel_memory(source_ref=source_ref, _driver=_driver)
        event = self.memory.cancel(source_ref=source_ref, _driver=_driver)
        self._encoding = None
        return event

    def _check_memory_plan(self, plan, driver):
        return self.memory.check_completion_plan(plan, _driver=driver)

    def preview_completion(self, memory_plan, *, _driver=None):
        self._check_driver(_driver)
        self._check_memory_plan(memory_plan, _driver)
        source = self._source_signature()
        event = memory_plan.event
        status, key, u, v, count, context_after = 'partial-or-idle', None, None, None, None, None
        if event is not None:
            key = memory_plan.trace_key
            if event.operation == 'encode':
                captured = self._encoding
                if captured is None or captured.pending is not memory_plan.source_pending:
                    raise AssociationStateUnavailable('No actual selected encoding-start context was captured')
                if event.request_ref in self._completed_encodings:
                    raise AssociationStateUnavailable('An encoding completion cannot strengthen associations twice')
                old = self._rows.get(key)
                zero = (Fraction(0),)*self.context.profile.dimensions
                before_u, before_v = (old.u, old.v) if old is not None else (zero, zero)
                u = tuple(a+Fraction(self.profile.gamma_fc)*Fraction(c) for a, c in zip(before_u, captured.values))
                v = tuple(a+Fraction(self.profile.gamma_cf)*Fraction(c) for a, c in zip(before_v, captured.values))
                count = 1 if old is None else old.completed_encodes+1
                status = 'encoding-association'
            elif key is None:
                status = 'failed-recall'
            else:
                row = self._rows.get(key)
                incoming = None if row is None else direction(row.u)
                status = 'missing-learned-row' if row is None else 'zero-learned-direction' if incoming is None else 'reinstatement'
                if incoming is not None:
                    context_after = normalized_step(self.context.current, incoming, self.context.profile.recalled_update)
        payload = signature((memory_plan.checked_payload, status, key, u, v, count, context_after))
        return AssociationCompletionPlan(self, _driver, source, memory_plan,
            tuple(self._rows.items()), self._encoding, status, key, u, v, count, context_after, payload)

    def commit_completion(self, plan, *, _driver=None):
        self._check_driver(_driver)
        if (type(plan) is not AssociationCompletionPlan or plan.component is not self or plan.driver is not _driver or
                plan.source_encoding is not self._encoding or plan.source_signature != self._source_signature() or
                tuple(key for key, _ in plan.source_rows) != tuple(self._rows) or
                any(self._rows.get(key) is not row for key, row in plan.source_rows) or
                plan.checked_payload != signature((plan.memory_plan.checked_payload, plan.status, plan.row_key, plan.row_u, plan.row_v,
                                                  plan.row_count, plan.context_after))):
            raise AssociationStateUnavailable('Stale or altered learned-context completion plan')
        self._check_memory_plan(plan.memory_plan, _driver)
        # No model math or content/occurrence lookup after this commit starts.
        # Existing checked CuedMemory commits create a first Trace here; bind
        # that actual object using only its already-selected exact private key.
        event = self.memory.commit_completion(plan.memory_plan, _driver=_driver)
        if plan.status == 'encoding-association':
            self._rows[plan.row_key] = AssociationRow(self.memory._traces[plan.row_key],
                self.profile.basis_ref, plan.row_u, plan.row_v, plan.row_count)
            self._completed_encodings[event.request_ref] = (plan.row_key, self._encoding.values)
            self._encoding = None
        elif plan.context_after is not None:
            self.context._current = np.array(plan.context_after, dtype=float)
            self._reinstatements += 1
        return event

    def audit_state(self):
        """Backend diagnostic only; never supplied to MindView or a chooser."""
        return {'person': self.person, 'basis_ref': self.profile.basis_ref,
                'current_context': self.context.current,
                'rows': {key: {'u': row.u, 'v': row.v, 'completed_encodes': row.completed_encodes}
                         for key, row in self._rows.items()},
                'completed_encoding_receipts': tuple(self._completed_encodings),
                'learned_reinstatements': self._reinstatements}
