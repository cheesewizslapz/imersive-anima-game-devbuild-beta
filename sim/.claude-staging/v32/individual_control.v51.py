"""Private controller input -> individual intent -> represented physical action.

This is a connected controller PORT, not a supplied human thinking model.
There is deliberately no default/fallback chooser or prescribed priority.
Physical sensing and cognitive interpretation/learning still require models.
"""
import itertools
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
    progress: float | None = None   # mind-loop v1 (Claude): own sense of how far along the current act is (0..1)
    walked_m: float | None = None   # mind-loop v1 (Claude): how far my own legs have carried me in the current walk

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
    reconsider: bool = False   # mind-loop v1: the mind's own "I stopped; ask me again now" (never implied)

    def __post_init__(self):
        object.__setattr__(self, "basis", tuple(self.basis))
        if type(self.reconsider) is not bool:
            raise ValueError('reconsider is a plain flag')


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
class LookAround:
    """Look around for a window (mind-loop v1): what is in view, as the person would report it."""
    duration_seconds: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, 'duration_seconds', positive(self.duration_seconds))
        object.__setattr__(self, 'basis', tuple(self.basis))


@dataclass(frozen=True)
class TellSeen:
    """Say aloud what you remember seeing (mind-loop v1, Claude). `told` is the
    speaker's own words in its own body frame: per item kind, amount word,
    bearing from the speaker's heading and distance. Whoever is awake within
    earshot when the saying ends receives it as a report (believed speaker
    unknown: recognition is not modelled); nobody is made to listen or believe."""
    duration_seconds: float
    choice_ref: str
    told: tuple = ()
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, 'duration_seconds', positive(self.duration_seconds))
        object.__setattr__(self, 'basis', tuple(self.basis))
        told = tuple(dict(kind=str(i['kind']), amount=str(i['amount']), bearing_radians=float(i['bearing_radians']),
                          distance_m=float(i['distance_m'])) for i in self.told)
        object.__setattr__(self, 'told', _encode(list(told)) and told)


@dataclass(frozen=True)
class GiveCarried:
    """Hand some of what you carry to the person within arm's reach (mind-loop v1, Claude).
    No target is named: the body gives to whoever is nearest and in reach; the receiver
    feels something put in its hands. Nobody is made to accept, thank or reciprocate."""
    duration_seconds: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, 'duration_seconds', positive(self.duration_seconds))
        object.__setattr__(self, 'basis', tuple(self.basis))


@dataclass(frozen=True)
class DrinkHere:
    """Drink from surface water within reach (own cell or a neighbouring one), for a while (mind-loop v1, Claude)."""
    duration_seconds: float
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
        object.__setattr__(self, 'duration_seconds', positive(self.duration_seconds))
        object.__setattr__(self, 'basis', tuple(self.basis))


@dataclass(frozen=True)
class GoToSleep:
    """Lie down and let the body sleep (mind-loop v1). Waking is physiology."""
    choice_ref: str
    basis: tuple = ()

    def __post_init__(self):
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
            if collection_binding.source_key != '*' and collection_binding.source_key not in self.session.sources:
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

    def __getstate__(self):
        # The view cursor is a pure cache over the append-only experience log; it is
        # rebuilt on demand and must not change what a checkpoint looks like.
        state = dict(self.__dict__)
        state.pop('_view_cursors', None)
        return state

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
        if self.session.is_asleep(person) or self.session.is_dead(person):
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
        # Mind-loop v1 (Claude): the experience log is append-only and records are
        # immutable, so scan only records not yet examined, and keep the still
        # undelivered mind-kind ones. Same messages as a full rescan, without
        # re-reading a whole life on every decision.
        cursors = getattr(self, '_view_cursors', None)
        if cursors is None:
            cursors = self._view_cursors = {}
        scanned, pending = cursors.get(person, (0, []))
        store = entry.actions.experiences._records
        if len(store) < scanned:
            raise RuntimeError('The experience log shrank; it must be append-only')
        if len(store) > scanned:
            # the newest len(store)-scanned records, read from the end (a dict walks backwards in O(1) a step)
            new = list(itertools.islice(reversed(store.values()), len(store) - scanned))[::-1]
            pending = pending + [r for r in new if r.kind in ("observation", "report", "recollection",
                                                             "cognitive-completion", "own-action-refused")
                                 or (r.kind == "performed-action" and r.content["completed"])]
            scanned = len(store)
        pending = [r for r in pending if r.reference not in self.delivered[person]]
        cursors[person] = (scanned, pending)
        messages = []
        for record in pending:
            if record.received_at > self.session.now_seconds:
                continue
            if record.kind in ("observation", "report", "recollection", "cognitive-completion"):
                messages.append(MindMessage(record.reference, record.kind, record.encoded_content, record.believed_speaker))
            elif record.kind == "performed-action" and record.content["completed"]:
                # A completed intended action is motor feedback, not proof of
                # success or a grant of knowledge about the hidden outcome.
                feedback = {"action": record.content["action"], "choice_ref": record.source_ref}
                state = self.session.motor_states.get(person) if hasattr(self.session, 'motor_states') else None
                if state is not None and record.content["action"] in ("walk-forward", "turn"):
                    # the body's own sense of how far it walked or turned (mind-loop v1, Claude): its own
                    # legs' work over the time performed, never a position in the world
                    performed = float(record.content.get("total_performed_seconds", 0.))
                    if record.content["action"] == "walk-forward":
                        feedback["distance_m"] = state.profile.horizontal_speed_m_s * performed
                    else:
                        feedback["turned_seconds"] = performed
                content = _encode(feedback)
                messages.append(MindMessage(record.reference, "own-action-finished", content))
            elif record.kind == "own-action-refused":
                # Mind-loop v1 (Claude): the body could not even begin the chosen
                # act (e.g. hands already full). Bodily feedback, not a hint.
                messages.append(MindMessage(record.reference, "own-action-refused", record.encoded_content))
        clock = entry.actions.clock
        progress, walked = None, None
        if clock.action is not None:
            progress = min(1., max(0., float(clock.performed_seconds) / float(clock.action.duration_seconds)))
            state = self.session.motor_states.get(person) if hasattr(self.session, 'motor_states') else None
            if state is not None and clock.action.key == 'walk-forward':
                walked = state.profile.horizontal_speed_m_s * float(clock.performed_seconds)
        return MindView(person, tuple(messages), clock.action.key if clock.action else None, clock.paused, progress, walked)

    def _stopped_at_the_shore(self, person, intent):
        """Mind-loop v1 (Claude): a walk whose line crosses water the person cannot see is a walk the body
        will take until it reaches the water's edge, then stop. The intent is shortened to that distance
        (same choice reference); the person learns how far it went from its own finished-walk feedback.
        If the water is in sight the refusal path handles it; a blind fixture without eyes still halts."""
        session = self.session
        if person not in session.motor_states or person not in getattr(session, 'sight_senses', {}):
            return intent
        from ground_motion import MotionModelUnavailable
        try:
            session.prepare_motion(person, choice_ref=intent.choice_ref, distance_m=intent.distance_m)
            return intent
        except MotionModelUnavailable as exc:
            if 'Water/ice' not in str(exc) or self._water_in_sight(person):
                return intent
        except Exception:
            return intent
        # the longest walk along this line that the ground model accepts, less a metre (ASSUMPTION), found
        # with the model's own check so that a path grazing a pond's corner is judged the same way
        from ground_motion import checked_straight_ground
        import math
        world = session.nature.world
        state, entry = session.motor_states[person], session.people[person]
        def clear(d):
            x = state.x_m + math.cos(state.heading_radians) * d
            z = state.z_m + math.sin(state.heading_radians) * d
            try:
                checked_straight_ground(world, (state.x_m, state.z_m), (x, z), profile=state.profile, load_kg=entry.load_exact_kg)
                return True
            except Exception:
                return False
        lo, hi = 0., float(intent.distance_m)
        if not clear(1.):
            return intent                      # already at the edge: the original halt stands
        lo = 1.
        while hi - lo > 0.25:
            mid = (lo + hi) / 2.
            if clear(mid):
                lo = mid
            else:
                hi = mid
        shortened = lo - 1.
        if shortened < 0.5:
            return intent
        return WalkForward(shortened, intent.choice_ref, intent.basis)

    def _water_in_sight(self, person):
        """Does this person, with its own eyes, currently have surface water in view?"""
        sense = getattr(self.session, 'sight_senses', {}).get(person)
        if sense is None:
            return False
        try:
            return any(t['kind'] == 'water' for t in self.session._seen_by(person))
        except Exception:
            return False

    def _resolved_intake(self, person):
        """An intake binding whose material_key is '*' means: whatever I am carrying (the first kind in hand)."""
        binding = self.intake_bindings.get(person)
        if binding is None or binding.material_key != '*':
            return binding
        entry = self.session.people[person]
        for key, units in entry.inventory.items():
            if units and key in entry.materials:
                return IntakeBinding(key, binding.profile)
        return None

    def _resolved_binding(self, person):
        """A binding whose source_key is '*' means: whatever plant stock is at my feet."""
        binding = self.bindings.get(person)
        if binding is None or binding.source_key != '*':
            return binding
        here = self.session.sources_at(self.session.people[person].cell)
        if not here:
            return None
        return CollectionBinding(here[0], binding.rate)

    def _refusal(self, person, intent):
        """Mind-loop v1 (Claude): is this intent physically impossible to begin right now?

        Returns a reason string or None. Only cases where the engine would refuse
        to invent a sub-resolution event are turned into bodily feedback; nothing
        is fabricated and no alternative is assigned.
        """
        if isinstance(intent, EatCarried):
            binding = self.intake_bindings.get(person)
            if binding is None:
                return None
            if binding.material_key == '*':
                binding = self._resolved_intake(person)
                if binding is None:
                    return 'nothing-to-eat'
            entry = self.session.people[person]
            units = entry.inventory.get(binding.material_key, 0)
            if not units:
                return 'nothing-to-eat'
            material = entry.materials.get(binding.material_key)
            if material is not None:
                from oral_intake import Ingestion
                from action_execution import ElapsedClockUnavailable
                try:
                    Ingestion.start(material, binding.profile, intent.choice_ref, units).depletion_at(self.session.now_seconds)
                except ElapsedClockUnavailable:
                    return 'nothing-to-eat'   # a crumb too small for the clock to resolve
            return None
        if isinstance(intent, CollectHere):
            binding = self.bindings.get(person)
            if binding is not None and binding.source_key == '*' and self._resolved_binding(person) is None:
                return 'nothing-here'
        if isinstance(intent, GoToSleep):
            if (person in self.session.sleep_processes and person in self.session.wake_thresholds
                    and not self.session.is_asleep(person) and not self.session.can_fall_asleep(person)):
                return 'not-sleepy'
            return None
        if isinstance(intent, TellSeen):
            if not self.session.listeners_of(person):
                return 'nobody-near'     # nobody living within earshot: the words would reach no one
            return None
        if isinstance(intent, GiveCarried):
            return self.session.give_refusal(person)
        if isinstance(intent, DrinkHere):
            if person not in self.session.water_bodies:
                return None
            if not self.session.water_within_reach(person):
                return 'no-water-here'
            return None
        if isinstance(intent, WalkForward) and person in self.session.motor_states:
            from terrain_sight import OutsideTerrainModel
            from ground_motion import MotionModelUnavailable
            try:
                self.session.prepare_motion(person, choice_ref=intent.choice_ref, distance_m=intent.distance_m)
            except OutsideTerrainModel:
                return 'no-ground-that-way'   # the represented world ends before the walk does (a wrong map, usually)
            except MotionModelUnavailable as exc:
                # Water or ice on that line. Codex's rule: a profile-domain failure halts rather than
                # handing the chooser remote knowledge. So this becomes a bodily "can't" ONLY when the
                # person can see that water from where it stands (it is in its sight, which it has);
                # a blind walker still halts the diagnostic as before.
                has_eyes = person in getattr(self.session, 'sight_senses', {})
                if 'Water/ice' in str(exc) and has_eyes and (self._water_in_sight(person)
                                                            or self.session.water_within_reach(person)):
                    return 'no-way-through'     # a sighted person: the water is in view, or right at its feet
                return None
            except Exception:
                return None                   # anything else is checked and raised as before
            return None
        if not isinstance(intent, CollectHere):
            return None
        binding = self._resolved_binding(person)
        if binding is None:
            return None
        from fractions import Fraction
        from plant_matter import event_at
        from action_execution import ElapsedClockUnavailable
        entry = self.session.people[person]
        source = self.session.sources.get(binding.source_key)
        if source is None or entry.cell != source.cell:
            return None
        free_mass = Fraction(entry.carrying_capacity_kg) - entry.load_exact_kg
        if free_mass <= 0:
            return None  # exactly full: the engine runs the act at zero yield, a real failed attempt
        try:
            event_at(self.session.now_seconds, free_mass / Fraction(binding.rate.units_per_second)
                     / Fraction(source.material.mass_kg_per_unit))
        except ElapsedClockUnavailable:
            return 'hands-full'
        if source.quantity > 0:
            try:
                event_at(self.session.now_seconds, Fraction(source.quantity) / Fraction(binding.rate.units_per_second))
            except ElapsedClockUnavailable:
                return 'nothing-here'   # a speck too small for the clock to resolve
        return None

    def _check(self, person, intent, view):
        if intent is None:
            return  # means undecided, never assigned rest or another activity
        if type(intent) not in (CollectHere, EatCarried, Pause, Resume, Abandon, Wait, WalkForward, Turn, EncodeMemory, RecallMemory, CancelThinking, FeelLoad, CancelLoadSensing, BindWorking, RetrieveWorking, CancelWorking, CompareLoad, CancelComparison, AttendThermal, CancelThermal, AttendHunger, CancelHunger, GoToSleep, LookAround, TellSeen, GiveCarried, DrinkHere):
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
            binding = self._resolved_intake(person)
            if binding is None:
                raise MindNotConnected('Ingestion physical process is not connected')
            self.session.prepare_ingestion(person, binding.material_key, profile=binding.profile,
                duration_seconds=intent.duration_seconds, choice_ref=intent.choice_ref, basis=intent.basis)
        elif isinstance(intent, LookAround):
            self.session.awake_sight_sense(person).check_sample(
                duration_seconds=intent.duration_seconds, request_ref=intent.choice_ref)
        elif isinstance(intent, GoToSleep):
            if person not in self.session.sleep_processes:
                raise MindNotConnected('This body has no sleep physiology attached')
            if self.session.is_asleep(person):
                raise ValueError('Already asleep')
            if person not in self.session.wake_thresholds:
                raise MindNotConnected('A body needs its sleep-regulation thresholds before it can be put to sleep')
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
            binding = self._resolved_binding(person)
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
        elif isinstance(intent, TellSeen):
            if clock.paused:
                raise ValueError('Finish or abandon the paused act before speaking')
            self.session.check_talk(person, duration_seconds=intent.duration_seconds, choice_ref=intent.choice_ref,
                                    basis=intent.basis)
        elif isinstance(intent, GiveCarried):
            if clock.paused:
                raise ValueError('Finish or abandon the paused act before giving')
            self.session.check_give(person, duration_seconds=intent.duration_seconds, choice_ref=intent.choice_ref,
                                    basis=intent.basis)
        elif isinstance(intent, DrinkHere):
            if clock.paused:
                raise ValueError('Finish or abandon the paused act before drinking')
            self.session.check_drink(person, duration_seconds=intent.duration_seconds, choice_ref=intent.choice_ref,
                                     basis=intent.basis)

    def choose_all(self):
        """Give everyone their private pre-decision input, then apply valid intents.

Does not advance time, impose a rethink interval, or implement a human mind.
No response remains an outstanding decision. The caller must not turn it
into an arbitrary interval of rest/sleep or skip that person's opportunities.

Mind-loop v1 (Claude): a bodily refusal ("can't") happens at the same instant,
so the refused person is offered the decision again within this call, with the
refusal now delivered; bounded so a mind that keeps asking for the impossible
is left undecided rather than looped forever. Nothing is assigned.
"""
        intents = self._choose_round()
        for _ in range(8):
            again_for = self._ask_again()
            if not again_for:
                break
            again = self._choose_round(only=again_for)
            intents.update({p: i for p, i in again.items() if p in again_for})
        return intents

    def _ask_again(self):
        """People left at this same instant with a fresh refusal or a just-stopped act."""
        again = set()
        for person in self.controllers:
            if self.session.is_asleep(person) or self.session.is_dead(person):
                continue
            records = list(itertools.islice(reversed(self.session.people[person].actions.experiences._records.values()), 3))
            if any(r.kind == 'own-action-refused' and r.reference not in self.delivered[person] for r in records):
                again.add(person)
            elif self._decision_requests[person] and self.session.people[person].actions.clock.action is None:
                again.add(person)
        return again

    def _choose_round(self, only=None):
        self._check_private_state()
        people = sorted(self.session.people)
        if set(people) != set(self.controllers):
            raise MindNotConnected("Every represented individual needs their own connected controller")
        views = {person: self.view(person) for person in people}
        eligible = {person for person in people if self._eligible(person, views[person])
                    and (only is None or person in only)}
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
        # Mind-loop v1 (Claude): an intent the body cannot begin becomes a private
        # refusal message and the person stays undecided; no alternative is assigned.
        refusals = {}
        for person in people:
            if person in eligible and isinstance(intents[person], WalkForward):
                intents[person] = self._stopped_at_the_shore(person, intents[person])
            reason = self._refusal(person, intents[person]) if person in eligible else None
            if reason is not None:
                refusals[person] = (intents[person], reason)
                intents[person] = None
        counts = getattr(self, '_refusal_counts', None)
        if counts is None:   # first time (or a checkpoint from before this counter): count once from the record
            counts = self._refusal_counts = {
                person: sum(1 for r in self.session.people[person].actions.experiences._records.values()
                            if r.kind == 'own-action-refused') for person in self.controllers}
        for person, (intent, reason) in refusals.items():
            n = counts.get(person, 0) + 1
            self.session.people[person].actions.experiences.check_append(
                f'action:{person}:refused:{n}', self.session.now_seconds, 'own-action-refused',
                intent.choice_ref, self.session.now_seconds,
                {'action': type(intent).__name__, 'choice_ref': intent.choice_ref, 'reason': reason})
        # Validate all before mutating the physical world or consuming messages.
        for person in people:
            self._check(person, intents[person], views[person])
        for person, (intent, reason) in refusals.items():
            n = counts[person] = counts.get(person, 0) + 1
            self.session.people[person].actions.experiences._append(
                f'action:{person}:refused:{n}', self.session.now_seconds, 'own-action-refused',
                intent.choice_ref, self.session.now_seconds,
                {'action': type(intent).__name__, 'choice_ref': intent.choice_ref, 'reason': reason})
            self._used_choices[person].add(intent.choice_ref)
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
                binding = self._resolved_intake(person)
                self.session.start_ingestion(person, binding.material_key, profile=binding.profile,
                    duration_seconds=intent.duration_seconds, choice_ref=intent.choice_ref, basis=intent.basis)
            elif isinstance(intent, LookAround):
                self.session.awake_sight_sense(person).request_sample(
                    duration_seconds=intent.duration_seconds, request_ref=intent.choice_ref)
            elif isinstance(intent, GoToSleep):
                self._paused_wait_until.pop(person, None)
                self.session.set_actual_sleep(person, True, source_ref=intent.choice_ref)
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
                binding = self._resolved_binding(person)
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
                if intent.reconsider:
                    # the mind's own internal event: it stopped and wants to decide again now
                    self._decision_requests[person].append((self.session.now_seconds, person, intent.choice_ref))
            elif isinstance(intent, TellSeen):
                self.session.start_talk(person, duration_seconds=intent.duration_seconds, told=intent.told,
                                        choice_ref=intent.choice_ref, basis=intent.basis)
            elif isinstance(intent, GiveCarried):
                self.session.start_give(person, duration_seconds=intent.duration_seconds,
                                        choice_ref=intent.choice_ref, basis=intent.basis)
            elif isinstance(intent, DrinkHere):
                self.session.start_drink(person, duration_seconds=intent.duration_seconds,
                                         choice_ref=intent.choice_ref, basis=intent.basis)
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
            if self.session.is_asleep(person) or self.session.is_dead(person):
                continue  # actual ongoing physiology (or none left); no fabricated wait/rest intent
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
            sight = getattr(self.session, 'sight_senses', {}).get(person)
            thinking = ((hunger is not None and hunger.pending is not None)
                        or (sight is not None and sight.pending is not None)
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
