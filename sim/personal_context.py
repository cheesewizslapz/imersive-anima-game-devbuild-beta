"""Private event-driven context candidate; no tasks, policy or world lookup.

Normalized context-update family: Polyn/Norman/Kahana 2009 CMR, DOI
10.1037/a0014420; indexed original follow-up equations explicitly inspected:
https://pmc.ncbi.nlm.nih.gov/articles/PMC5358688/ (equations 11--12).

This is NOT complete CMR or a calibrated human context/attention mechanism.
The fixed numerical input projection below is an explicit implementation
variant; there is no imported word corpus, recipe knowledge, primacy rule,
recall competition, task schedule or fitted coefficient. See section 28.
"""
from dataclasses import asdict, dataclass, field
import hashlib
import math

import numpy as np

from individual_control import MindView
from personal_experience import _encode, _reference
from working_memory import LOAD_SIGNAL_SPACE, _vector, load_representation, load_working_recollection


class ContextModelUnavailable(RuntimeError):
    pass


class ContextOperationUnavailable(ValueError):
    """An attached context accepts receipt only from its original driver."""


@dataclass(frozen=True)
class ContextReceiptPlan:
    """Pure backend receipt delta, not an additional input to a person.

    Mutable links are checked by identity; the source and prospective payload
    are copied as immutable plain values. Joint pickle preserves those links.
    This is an operation contract, not an arbitrary-Python security sandbox.
    """
    component: object = field(repr=False, compare=False)
    driver: object = field(repr=False, compare=False)
    owner: int
    source_profile: object = field(repr=False, compare=False)
    source_array: object = field(repr=False, compare=False)
    source_receipts: object = field(repr=False, compare=False)
    source_signature: tuple = field(repr=False)
    current_after: tuple
    receipts_after: tuple = field(repr=False)
    updates: int
    checked_payload: tuple = field(repr=False)


def _receipt_payload(current, receipts, updates):
    if (type(current) is not tuple or type(receipts) is not tuple or
            type(updates) is not int or updates < 0):
        raise ContextOperationUnavailable("Unsupported context receipt payload")
    if any(type(value) is not float or not math.isfinite(value) for value in current):
        raise ContextOperationUnavailable("Unsupported context coordinates")
    if any(type(item) is not tuple or len(item) != 2 or
           type(item[0]) is not str or type(item[1]) is not str for item in receipts):
        raise ContextOperationUnavailable("Unsupported context receipt evidence")
    return (tuple(value.hex() for value in current), receipts, updates)


def _unit(values):
    vector = np.array(values, dtype=float)
    if not np.isfinite(vector).all():
        raise ContextModelUnavailable("The context projection is outside the declared numerical model")
    scale = float(np.max(np.abs(vector)))
    if scale == 0:
        raise ContextModelUnavailable("A zero pattern supplies no direction; no replacement context is invented")
    scaled = vector / scale
    return scaled / math.hypot(*scaled)


def _checked_unit(values, dimension):
    vector = _vector(values, dimension)
    if not math.isclose(math.hypot(*vector), 1., rel_tol=1.e-12, abs_tol=1.e-12):
        raise ValueError("Supply an explicit unit initial context")
    return vector


@dataclass(frozen=True)
class ContextProfile:
    observed_update: float
    recalled_update: float
    input_weights: tuple
    input_bias: tuple
    source_ref: str
    applicability: str

    def __post_init__(self):
        for name in ("observed_update", "recalled_update"):
            value = float(getattr(self, name))
            if not math.isfinite(value) or not 0 <= value <= 1:
                raise ValueError("Explicit context-update coefficients in [0, 1] are required")
            object.__setattr__(self, name, value)
        bias = tuple(self.input_bias)
        _vector(bias, len(bias))
        weights = tuple(tuple(row) for row in self.input_weights)
        if not bias or len(weights) != len(bias) or not weights[0]:
            raise ValueError("A nonempty explicit input projection and matching bias are required")
        for row in weights:
            _vector(row, len(weights[0]))
        object.__setattr__(self, "input_weights", weights)
        object.__setattr__(self, "input_bias", bias)
        _reference(self.source_ref)
        _reference(self.applicability)

    @property
    def dimensions(self):
        return len(self.input_bias)

    @property
    def input_dimensions(self):
        return len(self.input_weights[0])


@dataclass(frozen=True)
class ContextInput:
    reference: str
    source_kind: str
    values: tuple

    def __post_init__(self):
        _reference(self.reference)
        if self.source_kind not in ("observation", "recollection"):
            raise ValueError("This context candidate distinguishes experienced and recalled inputs")
        values = tuple(self.values)
        _vector(values, len(values))
        if not values:
            raise ValueError("A context input needs a numerical representation")
        object.__setattr__(self, "values", values)


def load_context_inputs(view):
    """Known-source scalar transform; not a general interpreter of a person.

Only this load subcomponent is interpreted. Other modalities/reports/action
feedback are left to their own still-missing models, not classified as false
or supplied with fabricated scalar values. No input history is read or kept.
"""
    if type(view) is not MindView:
        raise ValueError("A copied current private view is required")
    result = []
    for message in view.messages:
        content = message.content
        if message.kind == "observation" and type(content) is dict and content.get("sensation") == "carried-load":
            representation = load_representation(view, message.reference)
            result.append(ContextInput(message.reference, "observation", representation.values))
        elif message.kind == "recollection" and type(content) is dict:
            if "working_representation" in content:
                if content.get('representation_space') == LOAD_SIGNAL_SPACE:
                    representation = load_working_recollection(message)
                    if representation is not None:
                        result.append(ContextInput(message.reference, "recollection", representation.values))
            elif content.get("recalled") is True and type(content.get("impression")) is dict:
                impression = content["impression"]
                if set(impression) == {"load-impression"}:
                    result.append(ContextInput(message.reference, "recollection", (impression["load-impression"],)))
    return tuple(result)


class PersonalContext:
    """A current compressed personal state, not a catalogue of old contents.

Receipt digests are provenance/replay bookkeeping only. They are never
supplied as memories to a chooser; there is no old-percept lookup interface.
The update is an event-level approximation on delivered interpreted input,
not a separately timed human neural computation or a claim of instant work.
"""
    def __init__(self, person, *, profile, initial_context):
        if type(person) is not int or not isinstance(profile, ContextProfile):
            raise ValueError("Supply an individual owner and explicit context profile")
        self.person, self.profile = person, profile
        self._current = _checked_unit(initial_context, profile.dimensions)
        self._receipts = {}
        self._updates = 0
        self._engine_key, self._engine_owner = None, None

    def _bind_engine_driver(self, driver):
        """Seal only explicitly attached contexts; standalone use is unchanged."""
        if (type(driver) is not object or getattr(self, '_engine_key', None) is not None
                or getattr(self, '_engine_owner', None) is not None):
            raise ContextOperationUnavailable("Context receipt needs its original engine driver")
        self._receipt_source_signature()
        self._engine_key, self._engine_owner = driver, self.person

    def _check_engine_binding(self, person, driver):
        """Pure owner/driver check callable by a session registry boundary."""
        if (type(person) is not int or type(self.person) is not int or self.person != person or
                type(driver) is not object or getattr(self, '_engine_key', None) is not driver or
                type(getattr(self, '_engine_owner', None)) is not int or
                getattr(self, '_engine_owner', None) != person):
            raise ContextOperationUnavailable("Attached context receipt lost its original individual/engine driver")

    def _check_engine_driver(self, driver):
        key, owner = getattr(self, '_engine_key', None), getattr(self, '_engine_owner', None)
        if key is None and owner is None and driver is None:
            return
        self._check_engine_binding(self.person, driver)

    def _receipt_source_signature(self):
        """Validate and snapshot the represented state without mutating it."""
        try:
            if type(self.person) is not int or not isinstance(self.profile, ContextProfile):
                raise ValueError("Unsupported context owner or profile")
            profile = self.profile
            coefficients = (float(profile.observed_update), float(profile.recalled_update))
            if any(not math.isfinite(value) or not 0 <= value <= 1 for value in coefficients):
                raise ValueError("Unsupported context coefficient")
            _reference(profile.source_ref)
            _reference(profile.applicability)
            bias = tuple(float(value) for value in _vector(profile.input_bias, profile.dimensions))
            weights = tuple(tuple(float(value) for value in _vector(row, profile.input_dimensions))
                            for row in profile.input_weights)
            if not bias or len(weights) != len(bias) or not weights[0]:
                raise ValueError("Unsupported context projection")
            current = self._current
            if (type(current) is not np.ndarray or current.dtype != np.dtype(float) or
                    current.shape != (profile.dimensions,) or not np.isfinite(current).all() or
                    not math.isclose(math.hypot(*current), 1., rel_tol=1e-12, abs_tol=1e-12)):
                raise ValueError("Unsupported current context")
            if type(self._receipts) is not dict or type(self._updates) is not int or self._updates < 0:
                raise ValueError("Unsupported context receipt bookkeeping")
            for reference, digest in self._receipts.items():
                _reference(reference)
                if (type(digest) is not str or len(digest) != 64 or
                        any(character not in '0123456789abcdef' for character in digest)):
                    raise ValueError("Unsupported context receipt digest")
            if self._updates != len(self._receipts):
                raise ValueError("Context receipt count disagrees with its evidence")
            return (self.person, tuple(value.hex() for value in coefficients),
                    tuple(tuple(value.hex() for value in row) for row in weights),
                    tuple(value.hex() for value in bias), profile.source_ref, profile.applicability,
                    current.dtype.str, current.strides, bool(current.flags.writeable),
                    tuple(float(value).hex() for value in current), tuple(self._receipts.items()), self._updates)
        except (ValueError, TypeError, AttributeError, IndexError) as exc:
            raise ContextModelUnavailable("Unsupported or inconsistent restored context receipt state") from exc

    @property
    def current(self):
        return tuple(float(value) for value in self._current)

    def _project(self, values):
        vector = _vector(values, self.profile.input_dimensions)
        with np.errstate(over="ignore", invalid="ignore"):
            projected = np.array(self.profile.input_weights) @ vector + np.array(self.profile.input_bias)
        return _unit(projected)

    def _updated(self, current, values, coefficient):
        incoming = self._project(values)
        dot = math.fsum(float(a)*float(b) for a, b in zip(current, incoming))
        if not -1.-1.e-12 <= dot <= 1.+1.e-12:
            raise ContextModelUnavailable("Context geometry is outside the normalized model")
        dot = max(-1., min(1., dot))  # unit-roundoff only, not a behavioural bound
        # Stable algebraic form of sqrt(1-beta^2*(1-dot^2))-beta*dot.
        # Factoring avoids cancellation near beta=1 and aligned contexts.
        complement = (1.-coefficient)*(1.+coefficient)
        root = math.hypot(math.sqrt(complement), coefficient*dot)
        denominator = root + coefficient*dot
        rho = (complement/denominator if denominator else 0.) if dot >= 0 else root-coefficient*dot
        updated = rho*current + coefficient*incoming
        if not np.isfinite(updated).all() or not math.isclose(math.hypot(*updated), 1., rel_tol=1.e-10, abs_tol=1.e-10):
            raise ContextModelUnavailable("The normalized context update cannot be represented")
        return _unit(updated)  # restore the mathematical unit convention after float roundoff

    def preview_receive(self, view, inputs, *, _driver=None):
        """Check all offered inputs, without receipt, context or RNG mutation."""
        self._check_engine_driver(_driver)
        source = self._receipt_source_signature()
        if type(view) is not MindView or view.person != self.person:
            raise ValueError("Context uses only this individual's current private input")
        inputs = tuple(inputs)
        messages = {message.reference: message for message in view.messages}
        if len(messages) != len(view.messages):
            raise ValueError("A current view cannot repeat the same evidence reference")
        # Validate/stage every input before committing any context or receipt.
        receipts, current, updates = dict(self._receipts), self._current.copy(), 0
        for item in inputs:
            if not isinstance(item, ContextInput):
                raise ValueError("An explicitly interpreted current context input is required")
            message = messages.get(item.reference)
            if message is None or message.kind != item.source_kind:
                raise ValueError("Context input must cite the matching current private message")
            _vector(item.values, self.profile.input_dimensions)
            signature = hashlib.sha256(_encode(dict(kind=message.kind, content=message.content,
                interpretation=item.values)).encode()).hexdigest()
            previous = receipts.get(item.reference)
            if previous is not None:
                if previous != signature:
                    raise ValueError("Received evidence or its interpretation cannot change under an old context reference")
                continue
            coefficient = self.profile.observed_update if item.source_kind == "observation" else self.profile.recalled_update
            current = self._updated(current, item.values, coefficient)
            receipts[item.reference] = signature
            updates += 1
        values, evidence = tuple(float(value) for value in current), tuple(receipts.items())
        payload = _receipt_payload(values, evidence, updates)
        return ContextReceiptPlan(self, _driver, self.person, self.profile, self._current,
                                  self._receipts, source, values, evidence, updates, payload)

    def commit_receive(self, plan, *, _driver=None):
        """Apply the checked receipt once; no projection or model math again."""
        self._check_engine_driver(_driver)
        if (type(plan) is not ContextReceiptPlan or plan.component is not self or
                plan.driver is not _driver or type(plan.owner) is not int or plan.owner != self.person or
                plan.source_profile is not self.profile or plan.source_array is not self._current or
                plan.source_receipts is not self._receipts or
                plan.source_signature != self._receipt_source_signature() or
                plan.checked_payload != _receipt_payload(plan.current_after, plan.receipts_after, plan.updates)):
            raise ContextOperationUnavailable("Stale, foreign or altered context receipt plan")
        if plan.updates == 0:
            # Empty/replayed current input is observation, not another context
            # event, including for old unbound checkpoints without driver fields.
            return 0
        current = np.array(plan.current_after, dtype=float)
        receipts = dict(plan.receipts_after)
        self._current, self._receipts = current, receipts
        self._updates += plan.updates
        return plan.updates

    def receive(self, view, inputs, *, _driver=None):
        return self.commit_receive(self.preview_receive(view, inputs, _driver=_driver), _driver=_driver)

    def audit_state(self):
        return dict(person=self.person, current=self.current, profile=asdict(self.profile),
                    received_context_updates=self._updates)


class ContextualConnection:
    """Connect scoped private context to an explicitly supplied chooser.

No chooser/default activity is provided. Arbitrary callbacks remain trusted
integration ports and can retain inputs outside this component. This class
does not close that whole-controller bypass or supply a production mind.
"""
    def __init__(self, person, *, profile, initial_context, chooser):
        if not callable(getattr(chooser, "choose", None)):
            raise ValueError("An explicit individual chooser is required")
        self.context = PersonalContext(person, profile=profile, initial_context=initial_context)
        self.chooser = chooser

    def private_components(self):
        return self.context, self.chooser

    def choose(self, view):
        self.context.receive(view, load_context_inputs(view))
        return self.chooser.choose(view, self.context.current)
