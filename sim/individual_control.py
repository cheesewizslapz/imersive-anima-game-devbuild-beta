"""Private controller input -> individual intent -> represented physical action.

This is a connected controller PORT, not a supplied human thinking model.
There is deliberately no default/fallback chooser or prescribed priority.
Physical sensing and cognitive interpretation/learning still require models.
"""
from dataclasses import dataclass

from action_execution import Action, elapsed_deadline
from embodied_actions import CollectionRate, positive
from personal_experience import MIND_INPUT_KINDS, _encode, _reference


class MindNotConnected(RuntimeError):
    pass


class DecisionPending(RuntimeError):
    pass


@dataclass(frozen=True)
class MindMessage:
    reference: str
    kind: str
    content_json: str
    speaker: int | None = None

    def __post_init__(self):
        import json
        _reference(self.reference)
        if self.kind not in MIND_INPUT_KINDS:
            raise ValueError("Only private percepts, reports and own action/cognitive feedback may enter a mind")
        object.__setattr__(self, "content_json", _encode(json.loads(self.content_json)))
        if self.speaker is not None and type(self.speaker) is not int:
            raise ValueError("Believed speaker must be a plain identity or unknown, never a live object")
        if self.kind != "report" and self.speaker is not None:
            raise ValueError("Speaker identity belongs to received reports")

    @property
    def content(self):
        import json
        return json.loads(self.content_json)


@dataclass(frozen=True)
class MindView:
    person: int
    messages: tuple
    current_action: str | None
    paused: bool

    def __post_init__(self):
        if type(self.person) is not int or type(self.paused) is not bool:
            raise ValueError("Mind input needs a plain personal identity and action status")
        messages = tuple(self.messages)
        if not all(type(message) is MindMessage for message in messages):
            raise ValueError("Mind input requires copied plain-data messages")
        object.__setattr__(self, "messages", messages)
        if self.current_action is not None:
            _reference(self.current_action)
    # No absolute calendar, world object, true stocks, physical rates, target
    # population, recipe list, private neighbours or whole perfect-recall archive.


@dataclass(frozen=True)
class CollectHere:
    duration_seconds: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "basis", tuple(self.basis))
        object.__setattr__(self, "duration_seconds", positive(self.duration_seconds))


@dataclass(frozen=True)
class Pause:
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "basis", tuple(self.basis))


@dataclass(frozen=True)
class Resume:
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "basis", tuple(self.basis))


@dataclass(frozen=True)
class Abandon:
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "basis", tuple(self.basis))


@dataclass(frozen=True)
class Wait:
    duration_seconds: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "basis", tuple(self.basis))
        object.__setattr__(self, "duration_seconds", positive(self.duration_seconds))


@dataclass(frozen=True)
class CollectionBinding:
    source_key: str
    rate: CollectionRate


@dataclass(frozen=True)
class IntakeBinding:
    material_key: str
    profile: object


@dataclass(frozen=True)
class EatCarried:
    duration_seconds: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, 'basis', tuple(self.basis))
        object.__setattr__(self, 'duration_seconds', positive(self.duration_seconds))


@dataclass(frozen=True)
class WalkForward:
    distance_m: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "basis", tuple(self.basis))
        object.__setattr__(self, "distance_m", positive(self.distance_m))


@dataclass(frozen=True)
class Turn:
    angle_radians: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        from ground_motion import finite
        angle = finite(self.angle_radians)
        if angle == 0:
            raise ValueError("A selected turn must have a nonzero angle")
        object.__setattr__(self, "angle_radians", angle)
        object.__setattr__(self, "basis", tuple(self.basis))


@dataclass(frozen=True)
class EncodeMemory:
    state: object
    cue_tokens: tuple
    trace_key: str
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        from experienced_learning import PerceivedState
        if not isinstance(self.state, PerceivedState):
            raise ValueError("Memory encoding requires an interpreted private impression")
        object.__setattr__(self, "cue_tokens", tuple(sorted(set(_reference(c) for c in self.cue_tokens))))
        object.__setattr__(self, "basis", tuple(self.basis))
        _reference(self.trace_key)


@dataclass(frozen=True)
class RecallMemory:
    cue_tokens: tuple
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "cue_tokens", tuple(sorted(set(_reference(c) for c in self.cue_tokens))))
        object.__setattr__(self, "basis", tuple(self.basis))


@dataclass(frozen=True)
class CancelThinking:
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "basis", tuple(self.basis))


@dataclass(frozen=True)
class FeelLoad:
    duration_seconds: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "duration_seconds", positive(self.duration_seconds))
        object.__setattr__(self, "basis", tuple(self.basis))


@dataclass(frozen=True)
class CancelLoadSensing:
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "basis", tuple(self.basis))


@dataclass(frozen=True)
class BindWorking:
    representation: object
    context: tuple
    duration_seconds: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        from working_memory import WorkingRepresentation
        if not isinstance(self.representation, WorkingRepresentation):
            raise ValueError("Working binding needs an interpreted numerical representation")
        object.__setattr__(self, "context", tuple(self.context))
        object.__setattr__(self, "duration_seconds", positive(self.duration_seconds))
        object.__setattr__(self, "basis", tuple(self.basis))


@dataclass(frozen=True)
class RetrieveWorking:
    context: tuple
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "context", tuple(self.context))
        object.__setattr__(self, "basis", tuple(self.basis))


@dataclass(frozen=True)
class CancelWorking:
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, "basis", tuple(self.basis))


@dataclass(frozen=True)
class CompareLoad:
    current_ref: str
    remembered_ref: str
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        _reference(self.current_ref)
        _reference(self.remembered_ref)
        object.__setattr__(self, 'basis', tuple(self.basis))


@dataclass(frozen=True)
class CancelComparison:
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, 'basis', tuple(self.basis))


@dataclass(frozen=True)
class AttendThermal:
    duration_seconds: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, 'duration_seconds', positive(self.duration_seconds))
        object.__setattr__(self, 'basis', tuple(self.basis))


@dataclass(frozen=True)
class AttendHunger:
    """Attend to one's own felt hunger for a window (mind-loop v1)."""
    duration_seconds: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, 'duration_seconds', positive(self.duration_seconds))
        object.__setattr__(self, 'basis', tuple(self.basis))


@dataclass(frozen=True)
class CancelHunger:
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, 'basis', tuple(self.basis))


@dataclass(frozen=True)
class CancelThermal:
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, 'basis', tuple(self.basis))


class IndividualControl:
    """Route independent decisions without pooling information or picking jobs.

Controllers are trusted application components: this Python API is not a
security sandbox against a malicious callback that captured the world itself.
The approved call supplies only immutable plain-data input. A future cognitive
model owns its own memory; this port delivers new messages once, with no
forced forgetting cap or automatic repeated recall from the audit archive.
"""

    def __init__(self, session):
        self.session = session
        self.controllers = {}
        self._controller_components = {}
        self.bindings = {}
        self.intake_bindings = {}
        self.delivered = {person: set() for person in session.people}
        self.decisions = []
        self._used_choices = {person: set() for person in session.people}
        self._paused_wait_until = {}
        self._called = set()
        self._decision_requests = {}
        self._body_events_seen = {}
        self.attention_events = []

    def _check_private_state(self, *, extra=(), force=False):
        roots = []
        for person, controller in self.controllers.items():
            roots.append((person, 'controller', controller))
            roots.extend((person, f'declared-component[{i}]', item)
                         for i, item in enumerate(self._controller_components[person]))
        self.session.check_private_state(extra=(*roots, *extra), force=force)
        for person, controller in self.controllers.items():
            from learned_context_connection import LearnedContextConnection
            candidate = getattr(self.session, 'learned_contexts', {}).get(person)
            if type(controller) is LearnedContextConnection and candidate is None:
                raise ValueError('The dedicated connection needs its registered owned context')
            if candidate is not None:
                if type(controller) is not LearnedContextConnection:
                    raise ValueError('Attached learned context needs its single engine-delivery connection')
                controller.check_binding(person, candidate)

    def connect(self, person, controller, *, collection_binding=None, intake_binding=None):
        if person not in self.session.people:
            raise ValueError("Unknown person")
        if person in self.controllers:
            raise ValueError("Person already has a controller")
        if any(controller is other for other in self.controllers.values()):
            raise ValueError("Each individual needs a separate controller instance")
        if not callable(getattr(controller, "choose", None)):
            raise ValueError("A controller must provide choose(view)")
        describe_components = getattr(controller, "private_components", None)
        components = (controller,) + (tuple(describe_components()) if callable(describe_components) else ())
        if any(component is previous for component in components
               for previous_components in self._controller_components.values() for previous in previous_components):
            raise ValueError("Individuals cannot share stateful thinking, interpretation or learning components")
        if collection_binding is not None:
            if not isinstance(collection_binding, CollectionBinding):
                raise ValueError("Collection requires a physical binding")
            if collection_binding.source_key not in self.session.sources:
                raise ValueError("Unknown physical source")
            if not isinstance(collection_binding.rate, CollectionRate):
                raise ValueError("Collection requires an explicit physical rate")
        if intake_binding is not None:
            from oral_intake import IntakeProfile
            if not isinstance(intake_binding, IntakeBinding) or not isinstance(intake_binding.profile, IntakeProfile):
                raise ValueError('Ingestion requires an explicit physical material/profile binding')
            _reference(intake_binding.material_key)
            if person not in self.session.intake_bodies:
                raise ValueError('Connect this individual body-side intake compartment first')
        # Connecting a controller is rare: always run the full ownership walk.
        self._check_private_state(extra=tuple((person, f'candidate-component[{i}]', item)
                                             for i, item in enumerate(components)), force=True)
        candidate = getattr(self.session, 'learned_contexts', {}).get(person)
        from learned_context_connection import LearnedContextConnection
        if type(controller) is LearnedContextConnection and candidate is None:
            raise ValueError('The dedicated connection needs its registered owned context')
        if candidate is not None:
            if type(controller) is not LearnedContextConnection:
                raise ValueError('Attached learned context needs its single engine-delivery connection')
            controller.check_binding(person, candidate)
        self.controllers[person] = controller
        self._controller_components[person] = components
        self.bindings[person] = collection_binding
        self.intake_bindings[person] = intake_binding
        self.delivered.setdefault(person, set())
        self._used_choices.setdefault(person, set())
        self._decision_requests[person] = []
        self._body_events_seen[person] = 0

    def request_decision(self, person, *, source_ref):
        """A private internal/thought event, not a global simulation-tick trigger.

Future cognitive processes must provide their own event timing/provenance.
Calling this is not evidence that such a process is already implemented.
"""
        if person not in self.controllers:
            raise MindNotConnected("Connect this individual's controller first")
        _reference(source_ref)
        request = (self.session.now_seconds, person, source_ref)
        self._decision_requests[person].append(request)
        self.attention_events.append(request)

    def _eligible(self, person, view):
        if self.session.is_asleep(person):
            return False
        if person not in self._called or view.messages or self._decision_requests[person]:
            return True
        until = self._paused_wait_until.get(person)
        if until is not None and until <= self.session.now_seconds:
            return True
        process = self.session.sleep_processes.get(person)
        return process is not None and any(not asleep for _, asleep, _ in
                                           process.state_events[self._body_events_seen[person]:])

    def view(self, person):
        self._check_private_state()
        entry = self.session.people[person]
        messages = []
        for record in entry.actions.experiences.records:
            if record.reference in self.delivered[person] or record.received_at > self.session.now_seconds:
                continue
            if record.kind in ("observation", "report", "recollection", "cognitive-completion"):
                messages.append(MindMessage(record.reference, record.kind, record.encoded_content, record.believed_speaker))
            elif record.kind == "performed-action" and record.content["completed"]:
                # A completed intended action is motor feedback, not proof of
                # success or a grant of knowledge about the hidden outcome.
                content = _encode({"action": record.content["action"], "choice_ref": record.source_ref})
                messages.append(MindMessage(record.reference, "own-action-finished", content))
        clock = entry.actions.clock
        return MindView(person, tuple(messages), clock.action.key if clock.action else None, clock.paused)

    def _check(self, person, intent, view):
        if intent is None:
            return  # means undecided, never assigned rest or another activity
        if type(intent) not in (CollectHere, EatCarried, Pause, Resume, Abandon, Wait, WalkForward, Turn, EncodeMemory, RecallMemory, CancelThinking, FeelLoad, CancelLoadSensing, BindWorking, RetrieveWorking, CancelWorking, CompareLoad, CancelComparison, AttendThermal, CancelThermal, AttendHunger, CancelHunger):
            raise ValueError("Unsupported intent; no alternative will be assigned")
        _reference(intent.choice_ref)
        entry = self.session.people[person]
        if intent.choice_ref in self._used_choices[person] or intent.choice_ref in entry.actions._choices:
            raise ValueError("An intent needs a new choice reference")
        allowed = self.delivered[person] | {message.reference for message in view.messages}
        if any(reference not in allowed for reference in intent.basis):
            raise ValueError("Intent cites information not delivered to this person's controller")
        clock = entry.actions.clock
        if isinstance(intent, EatCarried):
            binding = self.intake_bindings[person]
            if binding is None:
                raise MindNotConnected('Ingestion physical process is not connected')
            self.session.prepare_ingestion(person, binding.material_key, profile=binding.profile,
                duration_seconds=intent.duration_seconds, choice_ref=intent.choice_ref, basis=intent.basis)
        elif isinstance(intent, AttendHunger):
            self.session.awake_hunger_sense(person).check_sample(
                duration_seconds=intent.duration_seconds, request_ref=intent.choice_ref)
        elif isinstance(intent, CancelHunger):
            if self.session.awake_hunger_sense(person).pending is None:
                raise ValueError('There is no selected hunger attention window to cancel')
        elif isinstance(intent, AttendThermal):
            self.session.awake_thermal_sense(person).check_sample(
                duration_seconds=intent.duration_seconds, request_ref=intent.choice_ref)
        elif isinstance(intent, CancelThermal):
            if self.session.awake_thermal_sense(person).pending is None:
                raise ValueError('There is no selected thermal attention window to cancel')
        elif isinstance(intent, CompareLoad):
            self.session.awake_comparison(person).check_comparison(view, current_ref=intent.current_ref,
                remembered_ref=intent.remembered_ref, request_ref=intent.choice_ref)
        elif isinstance(intent, CancelComparison):
            if self.session.awake_comparison(person).pending is None:
                raise ValueError('There is no comparison to interrupt')
        elif isinstance(intent, BindWorking):
            self.session.awake_working_store(person).check_binding(view, representation=intent.representation,
                context=intent.context, duration_seconds=intent.duration_seconds, request_ref=intent.choice_ref)
        elif isinstance(intent, RetrieveWorking):
            self.session.awake_working_store(person).check_retrieval(context=intent.context, request_ref=intent.choice_ref)
        elif isinstance(intent, CancelWorking):
            if self.session.awake_working_store(person).pending is None:
                raise ValueError("There is no working-store operation to interrupt")
        elif isinstance(intent, FeelLoad):
            self.session.awake_load_sense(person).check_sample(duration_seconds=intent.duration_seconds,
                request_ref=intent.choice_ref, max_load_kg=entry.carrying_capacity_kg, initial_load_kg=entry.load_kg)
        elif isinstance(intent, CancelLoadSensing):
            if self.session.awake_load_sense(person).pending is None:
                raise ValueError("There is no attended load window to cancel")
        elif isinstance(intent, EncodeMemory):
            # The callback can hold its own memory component and re-offer an
            # old raw view to it. Its mutable receipt window is therefore not
            # authority for what this selection port actually delivered now.
            # Preserve actual current recall/feedback as eligible evidence;
            # this does not certify an interpretation or sandbox retention.
            current = {message.reference for message in view.messages}
            if any(reference not in current for reference in intent.state.evidence):
                raise ValueError('Encoding requires this chooser current private input, not a reoffered old view')
            self.session.awake_memory(person).check_encode(state=intent.state, cue_tokens=intent.cue_tokens,
                trace_key=intent.trace_key, request_ref=intent.choice_ref)
        elif isinstance(intent, RecallMemory):
            self.session.awake_memory(person).check_recall(cue_tokens=intent.cue_tokens, request_ref=intent.choice_ref)
        elif isinstance(intent, CancelThinking):
            if self.session.awake_memory(person).pending is None:
                raise ValueError("There is no ongoing thinking operation to cancel")
        elif isinstance(intent, CollectHere):
            self.session.check_motor_available(person)
            binding = self.bindings[person]
            if binding is None:
                raise MindNotConnected("Collection physical process is not connected")
            source = self.session.sources[binding.source_key]
            if entry.cell != source.cell:
                raise ValueError("The selected physical source is not at this person's location")
            entry.actions.check_selection(
                Action(person, "collect", intent.duration_seconds, intent.choice_ref, binding.rate.source_ref),
                basis=intent.basis)
        elif isinstance(intent, (WalkForward, Turn)):
            motion = self.session.prepare_motion(person, choice_ref=intent.choice_ref,
                **({"distance_m": intent.distance_m} if isinstance(intent, WalkForward) else {"angle_radians": intent.angle_radians}))
            entry.actions.check_selection(
                Action(person, motion.key, motion.duration_seconds, intent.choice_ref, motion.profile.source_ref), basis=intent.basis)
        elif isinstance(intent, Pause):
            if clock.action is None or clock.paused:
                raise ValueError("No running action to pause")
            self.session.check_thermal_transition(person, 'pause')
        elif isinstance(intent, Resume):
            self.session.check_motor_available(person)
            if clock.action is None or not clock.paused:
                raise ValueError("No paused action to resume")
            clock.check_resume()
            self.session.check_thermal_transition(person, 'resume')
        elif isinstance(intent, Abandon):
            if clock.action is None:
                raise ValueError("No action to abandon")
            self.session.check_thermal_transition(person, 'abandon')
        elif isinstance(intent, Wait):
            action = Action(person, "wait", intent.duration_seconds, intent.choice_ref, "elapsed-inaction")
            elapsed_deadline(self.session.now_seconds, intent.duration_seconds)
            if not clock.paused:
                entry.actions.check_selection(action, basis=intent.basis)

    def choose_all(self):
        """Give everyone their private pre-decision input, then apply valid intents.

Does not advance time, impose a rethink interval, or implement a human mind.
No response remains an outstanding decision. The caller must not turn it
into an arbitrary interval of rest/sleep or skip that person's opportunities.
"""
        self._check_private_state()
        people = sorted(self.session.people)
        if set(people) != set(self.controllers):
            raise MindNotConnected("Every represented individual needs their own connected controller")
        views = {person: self.view(person) for person in people}
        eligible = {person for person in people if self._eligible(person, views[person])}
        context_receipts = {}
        for person in sorted(eligible):
            candidate = getattr(self.session, 'learned_contexts', {}).get(person)
            if candidate is not None:
                inputs = self.controllers[person].observation_inputs(views[person])
                context_receipts[person] = candidate.context.preview_receive(
                    views[person], inputs, _driver=self.session._memory_driver(person))
        # All current observation interpretations are checked before one owned
        # context changes. Recollections are reinstated only at completion.
        for person, plan in context_receipts.items():
            self.session.learned_contexts[person].context.commit_receive(
                plan, _driver=self.session._memory_driver(person))
        for person in sorted(eligible):
            memory = self.session.memory_processes.get(person)
            if memory is not None:
                # Receipt provenance only: no automatic encoding, recall or
                # rehearsal merely because a message was offered to the mind.
                memory.receive(views[person], _driver=self.session._memory_driver(person))
        intents = {person: (self.controllers[person].choose(views[person]) if person in eligible else None)
                   for person in people}
        # Trusted callbacks can edit their own structures. Recheck before any
        # physical intent or message-delivery commit; this is not a sandbox.
        self._check_private_state()
        # Validate all before mutating the physical world or consuming messages.
        for person in people:
            self._check(person, intents[person], views[person])
        encoding_plans = {}
        for person in people:
            candidate = getattr(self.session, 'learned_contexts', {}).get(person)
            intent = intents[person]
            if candidate is not None and isinstance(intent, EncodeMemory):
                encoding_plans[person] = candidate.preview_encode_start(state=intent.state,
                    cue_tokens=intent.cue_tokens, trace_key=intent.trace_key,
                    request_ref=intent.choice_ref, _driver=self.session._memory_driver(person))
            elif candidate is not None and isinstance(intent, CancelThinking):
                candidate.check_cancel_memory(source_ref=intent.choice_ref,
                    _driver=self.session._memory_driver(person))
        for person in people:
            intent = intents[person]
            if person not in eligible:
                continue
            self._called.add(person)
            self._decision_requests[person].clear()
            until = self._paused_wait_until.get(person)
            if until is not None and until <= self.session.now_seconds:
                self._paused_wait_until.pop(person)
            process = self.session.sleep_processes.get(person)
            if process is not None:
                self._body_events_seen[person] = len(process.state_events)
            self.delivered[person].update(message.reference for message in views[person].messages)
            if intent is None:
                continue
            if isinstance(intent, EatCarried):
                self._paused_wait_until.pop(person, None)
                binding = self.intake_bindings[person]
                self.session.start_ingestion(person, binding.material_key, profile=binding.profile,
                    duration_seconds=intent.duration_seconds, choice_ref=intent.choice_ref, basis=intent.basis)
            elif isinstance(intent, AttendHunger):
                self.session.awake_hunger_sense(person).request_sample(
                    duration_seconds=intent.duration_seconds, request_ref=intent.choice_ref)
            elif isinstance(intent, CancelHunger):
                self.session.awake_hunger_sense(person).cancel(source_ref=intent.choice_ref)
            elif isinstance(intent, AttendThermal):
                self.session.awake_thermal_sense(person).request_sample(
                    duration_seconds=intent.duration_seconds, request_ref=intent.choice_ref)
            elif isinstance(intent, CancelThermal):
                self.session.awake_thermal_sense(person).cancel(source_ref=intent.choice_ref)
            elif isinstance(intent, CompareLoad):
                self.session.awake_comparison(person).request_comparison(views[person], current_ref=intent.current_ref,
                    remembered_ref=intent.remembered_ref, request_ref=intent.choice_ref)
            elif isinstance(intent, CancelComparison):
                self.session.awake_comparison(person).cancel(source_ref=intent.choice_ref)
            elif isinstance(intent, BindWorking):
                self.session.awake_working_store(person).request_binding(views[person], representation=intent.representation,
                    context=intent.context, duration_seconds=intent.duration_seconds, request_ref=intent.choice_ref)
            elif isinstance(intent, RetrieveWorking):
                self.session.awake_working_store(person).request_retrieval(context=intent.context, request_ref=intent.choice_ref)
            elif isinstance(intent, CancelWorking):
                self.session.awake_working_store(person).cancel(source_ref=intent.choice_ref)
            elif isinstance(intent, FeelLoad):
                entry = self.session.people[person]
                self.session.awake_load_sense(person).request_sample(duration_seconds=intent.duration_seconds,
                    request_ref=intent.choice_ref, max_load_kg=entry.carrying_capacity_kg, initial_load_kg=entry.load_kg)
            elif isinstance(intent, CancelLoadSensing):
                self.session.awake_load_sense(person).cancel(source_ref=intent.choice_ref)
            elif isinstance(intent, EncodeMemory):
                candidate = getattr(self.session, 'learned_contexts', {}).get(person)
                if candidate is not None:
                    candidate.commit_encode_start(encoding_plans[person], _driver=self.session._memory_driver(person))
                else:
                    self.session.awake_memory(person).request_encode(state=intent.state, cue_tokens=intent.cue_tokens,
                        trace_key=intent.trace_key, request_ref=intent.choice_ref, _driver=self.session._memory_driver(person))
            elif isinstance(intent, RecallMemory):
                self.session.awake_memory(person).request_recall(cue_tokens=intent.cue_tokens, request_ref=intent.choice_ref,
                    _driver=self.session._memory_driver(person))
            elif isinstance(intent, CancelThinking):
                candidate = getattr(self.session, 'learned_contexts', {}).get(person)
                (candidate.cancel_memory if candidate is not None else self.session.awake_memory(person).cancel)(
                    source_ref=intent.choice_ref, _driver=self.session._memory_driver(person))
            elif isinstance(intent, CollectHere):
                self._paused_wait_until.pop(person, None)
                binding = self.bindings[person]
                self.session.start_collection(person, binding.source_key, duration_seconds=intent.duration_seconds,
                                              rate=binding.rate, choice_ref=intent.choice_ref, basis=intent.basis)
            elif isinstance(intent, (WalkForward, Turn)):
                self._paused_wait_until.pop(person, None)
                self.session.start_motion(person, choice_ref=intent.choice_ref, basis=intent.basis,
                    **({"distance_m": intent.distance_m} if isinstance(intent, WalkForward) else {"angle_radians": intent.angle_radians}))
            elif isinstance(intent, Pause):
                self.session.pause(person)
            elif isinstance(intent, Resume):
                self._paused_wait_until.pop(person, None)
                self.session.resume(person)
            elif isinstance(intent, Abandon):
                self._paused_wait_until.pop(person, None)
                self.session.abandon(person)
            elif isinstance(intent, Wait):
                if self.session.people[person].actions.clock.paused:
                    # Wait by this person's explicit choice while preserving
                    # unfinished work; do not pretend it was continued work.
                    self._paused_wait_until[person] = self.session.now_seconds + intent.duration_seconds
                else:
                    self.session.start_wait(person, duration_seconds=intent.duration_seconds,
                                            choice_ref=intent.choice_ref, basis=intent.basis)
            self._used_choices[person].add(intent.choice_ref)
            self.decisions.append((self.session.now_seconds, person, intent))
        return intents

    def advance_to(self, target_seconds):
        """Advance committed action/wait/thinking, never invent an idle schedule."""
        self._check_private_state()
        if set(self.session.people) != set(self.controllers):
            raise MindNotConnected("Every individual needs a controller before advancing")
        end = target_seconds
        pending = []
        for person, entry in self.session.people.items():
            if self.session.is_asleep(person):
                continue  # actual ongoing physiology; no fabricated wait/rest intent
            if self._eligible(person, self.view(person)):
                pending.append(person)
                continue
            clock = entry.actions.clock
            memory = self.session.memory_processes.get(person)
            sense = self.session.load_senses.get(person)
            store = self.session.working_stores.get(person)
            comparison = getattr(self.session, 'comparison_processes', {}).get(person)
            thermal = getattr(self.session, 'thermal_senses', {}).get(person)
            hunger = getattr(self.session, 'hunger_senses', {}).get(person)
            thinking = ((hunger is not None and hunger.pending is not None)
                        or (thermal is not None and thermal.pending is not None)
                        or (comparison is not None and comparison.pending is not None)
                        or (memory is not None and memory.pending is not None)
                        or (sense is not None and sense.pending is not None)
                        or (store is not None and store.pending is not None))
            if clock.action is None:
                if not thinking:
                    pending.append(person)
            elif clock.paused:
                until = self._paused_wait_until.get(person)
                if until is None or until <= self.session.now_seconds:
                    if not thinking:
                        pending.append(person)
                else:
                    end = min(end, until)
        if pending:
            raise DecisionPending(f"No committed action, chosen wait or ongoing cognitive operation for individuals {pending}")
        return self.session.advance_to(end)
