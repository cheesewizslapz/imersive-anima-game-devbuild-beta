"""Mind loop v1: the Living World adapter around the game-neutral `mind_core`.

Built by Claude (Oct 19-20, 2026). This is the first REAL driver for a person
in the Living World sim: it chooses from what it has felt and remembered, with
no task list, no priority table, no daily allowance and no rule that says what
to do when hungry. The learning itself lives in `mind_core.LearningCore`
(instance-based learning with ACT-R memory, foresight, refusal handling); this
file only translates the sim's private port into the core's three calls:

- messages -> feelings: one attention window reports hunger, stomach-stretch
  discomfort, tiredness and (when attached) the want for company (all VAS mm);
  total felt discomfort is their sum
  (ASSUMPTION: equal weight). Lower is better: the seeded survive drive. The
  three components are the SITUATION the memory is matched against (ACT-R
  partial matching), so what helped when hungry is not confused with what
  helped when stuffed or sleepy.
- messages -> refusals: `own-action-refused` means the body said "can't".
- option keys -> intents: collect / eat / wait / sleep / goto with the chosen
  duration or remembered place.
- the habit of attending: before every choice the person looks around and
  attends to the body for a short window (ASSUMPTION about attention, not a
  task).

Cognitive map (Oct 20). The person keeps a PRIVATE map in its own frame: a
dead-reckoned pose that starts at (0, 0, heading 0) wherever it happens to
stand, and is advanced only by its own finished turns and walks (path
integration: Etienne & Jeffery 2004, Hippocampus 14:180; Loomis et al. 1993,
JEP:General 122:73). Things seen are placed on that map from their bearing and
distance; a later sighting of the same kind within `merge_m` is the same place.
Nothing here reads the world's coordinates: the map can be wrong, and a walk
to a remembered place can arrive at empty ground (then the body says
nothing-here and the mind learns that). An abandoned walk is credited with
the sensed fraction of its planned distance (ASSUMPTION: a person senses how
far along its own walk it is; half if that is unknown). Dead-reckoning noise hooks exist
(`walk_error_fraction`, `turn_error_fraction`, default 0 = perfect integration,
ASSUMPTION until sourced); with 0 the only way to be wrong is to stop partway.

Speech (Oct 20, first step): `tell` says aloud what this person remembers
seeing, in its own body frame (bearing and distance from where it stands);
whoever is awake within earshot hears it as a report with the speaker's
bearing, distance and facing, and places the told things on its OWN map from
there (hearsay never overrules its own eyes). Speaking is not rewarded by any
social feeling in this version (none is sourced); it is tried by curiosity and
valued by what the speaker felt afterwards, like everything else. Other people
in view are seen as 'person' and are not places.

What is NOT here: invention, plans longer than one
action, or any knowledge of inventory, calories, stock or the calendar. The
repertoire is the set of bodily things this person can try; it says nothing
about which is good.
"""
from dataclasses import dataclass
import math

from individual_control import (Abandon, AttendHunger, CollectHere, DrinkHere, EatCarried, GiveCarried, GoToSleep,
                                LookAround, MindView, TellSeen, Turn, WalkForward, Wait)
from mind_core import CoreProfile, Instance, LearningCore
from personal_experience import _reference
from sim_rng import Stream

__all__ = ['MindProfile', 'Option', 'Instance', 'IBLMind', 'ARRIVED_WITHIN_M']

ARRIVED_WITHIN_M = 0.5      # closer than this to a remembered place counts as "already here" (ASSUMPTION)
SHORE_STOP_M = 20.          # walk to within a cell of remembered water, not into it (ASSUMPTION: 20 m cells)
APPROACH_STOP_M = 1.5       # walk up to within arm's length of a person, not onto them (ASSUMPTION)
NOT_SLEEPY_RISE_MM = 5.     # after "not sleepy", try again once felt tiredness has risen this much (ASSUMPTION: one rating-noise sd)


@dataclass(frozen=True)
class MindProfile:
    decay: float                 # ACT-R base-level decay d
    noise_scale: float           # ACT-R activation noise s (logistic scale)
    mismatch_penalty: float      # per unit of felt-hunger distance (negative weight)
    default_value: float         # blended value of an untried option (curiosity seed)
    attention_seconds: float     # length of one interoceptive window
    source_ref: str
    applicability: str
    foresight_steps: int = 1     # how many following felt changes count toward an option's value
    foresight_discount: float = 0.   # weight of each further step (0 = only the next feeling, v1)
    look_seconds: float = 0.     # length of the look-around window in the perceptual habit (0 = no sight)
    prior_activation: float = None   # curiosity as a never-fading pseudo-memory (see mind_core); None = off
    merge_m: float = 5.          # a sighting of the same kind within this distance is the same remembered place
    sight_m: float = 0.          # how far the person believes it can see (0 = never concludes "it's gone")
    walk_error_fraction: float = 0.   # dead-reckoning: per-walk distance error scale (0 = perfect)
    turn_error_fraction: float = 0.   # dead-reckoning: per-turn angle error scale (0 = perfect)

    def __post_init__(self):
        for name in ('look_seconds', 'merge_m', 'sight_m', 'walk_error_fraction', 'turn_error_fraction'):
            value = float(getattr(self, name))
            if not math.isfinite(value) or value < 0:
                raise ValueError(f'{name} must be finite and nonnegative')
            object.__setattr__(self, name, value)
        attention = float(self.attention_seconds)
        if not math.isfinite(attention) or attention <= 0:
            raise ValueError('Attention window must be positive')
        object.__setattr__(self, 'attention_seconds', attention)
        core = self.core   # validates the learning parameters
        for name in ('decay', 'noise_scale', 'mismatch_penalty', 'default_value', 'foresight_discount'):
            object.__setattr__(self, name, getattr(core, name))
        _reference(self.source_ref)
        _reference(self.applicability)

    @property
    def core(self):
        return CoreProfile(self.decay, self.noise_scale, self.mismatch_penalty, self.default_value,
                           self.foresight_steps, self.foresight_discount, self.prior_activation)

    @property
    def temperature(self):
        return self.core.temperature


@dataclass(frozen=True)
class Option:
    """Something this body can try. A repertoire entry, never a priority."""
    key: str
    kind: str          # 'collect', 'eat', 'wait', 'sleep', 'goto'
    duration_seconds: float

    def __post_init__(self):
        _reference(self.key)
        if self.kind not in ('collect', 'eat', 'wait', 'sleep', 'goto', 'tell', 'wander', 'give', 'approach', 'drink'):
            raise ValueError('Unsupported option kind')
        if self.kind not in ('sleep', 'goto', 'approach') and not (float(self.duration_seconds) > 0):   # wander: metres
            raise ValueError('Options need a positive duration')


def _wrap(angle):
    return (angle + math.pi) % math.tau - math.pi


class IBLMind(LearningCore):
    """One person's private chooser on the sim's port. Owns its memory; shares nothing."""

    def __init__(self, person, *, profile, options, run_seed):
        if type(person) is not int or type(profile) is not MindProfile or type(run_seed) is not int:
            raise ValueError('Supply a private owner, explicit mind profile and run seed')
        options = tuple(options)
        if not options or len({o.key for o in options}) != len(options):
            raise ValueError('Supply a nonempty repertoire with distinct keys')
        super().__init__(profile=profile.core, option_keys=[o.key for o in options],
                         rng=Stream(run_seed, f'individual:{person}:mind-ibl'))
        self.person, self.mind_profile, self.options = person, profile, options
        self._by_key = {o.key: o for o in options}
        self.awaiting_feeling = False   # an attention window has been requested
        self._choice_counter = 0
        self.program = []               # the rest of a motor/attention sequence already begun
        # the cognitive map: own frame, dead-reckoned
        self.map_pose = (0., 0., 0.)    # (x, z, heading) in the person's own frame; starts where it stands
        self.places = {}                # label -> dict(kind, x, z, amount, seen_count) in the map frame
        self._place_counter = {}        # kind -> how many distinct places of that kind are remembered
        self._moves = {}                # choice_ref -> ('turn', angle) | ('walk', distance) not yet finished
        self._issued = {}               # choice_ref -> option kind, for acts not yet finished
        # What the body already told this person it cannot do right now, and what
        # would change that (own bodily knowledge, not world knowledge):
        #   nothing-to-eat -> until a collect finishes; nothing-here -> until a walk
        #   finishes; hands-full -> until an eat finishes; not-sleepy -> until felt
        #   tiredness has risen by NOT_SLEEPY_RISE_MM since the refusal.
        self.known_cant = {}            # option key -> reason
        self.people_in_view = 0         # others seen in the last look (not places: they move)
        self.people_seen = []           # (bearing, distance) of each person in the last look, nearest first
        self.heard = 0                  # sayings received
        self.received = 0               # things put into my hands by others
        self._not_sleepy_at = None      # felt tiredness when the body last said not-sleepy

    # the sim-facing name for the core's felt reading
    @property
    def felt_hunger(self):
        return self.felt

    @felt_hunger.setter
    def felt_hunger(self, value):
        self.felt, self.situation = value, None

    # kept for existing checks and audits
    def _valued(self, instance):
        return self.valued(instance)

    def _blended(self, option_key, situation):
        return self.blended(option_key, situation)

    def _ref(self, label):
        self._choice_counter += 1
        return f'mind:{self.person}:{self._choice_counter}:{label}'

    @staticmethod
    def _key_of(ref):
        """The option key inside one of this mind's own choice references (keys may contain ':')."""
        label = ref.split(':', 3)[3] if ref.count(':') >= 3 else ref
        return label[:-5] if label.endswith(':turn') else label

    # ---- the map -----------------------------------------------------------
    def _apply_move(self, move, fraction=1.):
        """Advance the private pose by a finished (or partly finished) own movement."""
        kind, size = move
        x, z, heading = self.map_pose
        if kind == 'turn':
            err = self.mind_profile.turn_error_fraction
            size *= 1. + (err * (2. * self.rng.random() - 1.) if err else 0.)
            self.map_pose = (x, z, (heading + size * fraction) % math.tau)
        else:
            err = self.mind_profile.walk_error_fraction
            size *= 1. + (err * (2. * self.rng.random() - 1.) if err else 0.)
            d = size * fraction
            self.map_pose = (x + math.cos(heading) * d, z + math.sin(heading) * d, heading)

    def _place_from_sighting(self, thing, origin=None):
        x, z, heading = origin or self.map_pose
        angle = heading + float(thing['bearing_radians'])
        d = float(thing['distance_m'])
        return x + math.cos(angle) * d, z + math.sin(angle) * d

    def _remember_place(self, kind, px, pz, amount, matched, source):
        best, best_d = None, self.mind_profile.merge_m
        for label, place in self.places.items():
            if place['kind'] != kind or label in matched:
                continue
            d = math.hypot(place['x'] - px, place['z'] - pz)
            if d < best_d:
                best, best_d = label, d
        if best is None:
            n = self._place_counter.get(kind, 0) + 1
            self._place_counter[kind] = n
            best = f'{kind}#{n}'
            self.places[best] = dict(kind=kind, x=px, z=pz, amount=amount, seen_count=0, source=source)
        place = self.places[best]
        if source == 'seen' or place['seen_count'] == 0:
            place.update(x=px, z=pz, amount=amount)   # own eyes overrule hearsay; hearsay fills what was never seen
        if source == 'seen':
            place['seen_count'] += 1
        matched.add(best)
        if amount != 'none':
            self.add_option('goto:' + best)
            self.known_cant = {k: r for k, r in self.known_cant.items() if r != 'nothing-to-tell'}
        return best

    def _pose_now(self, view):
        """Where I am by my own reckoning right now, part-way through a walk included."""
        if view is not None and view.current_action is not None and view.progress:
            x, z, heading = self.map_pose
            for move in self._moves.values():
                if move[0] == 'walk' and view.current_action.startswith('walk'):
                    d = move[1] * view.progress if view.walked_m is None else view.walked_m
                    return (x + math.cos(heading) * d, z + math.sin(heading) * d, heading)
                if move[0] == 'turn' and view.current_action == 'turn':
                    return (x, z, (heading + move[1] * view.progress) % math.tau)
        return self.map_pose

    def _hear(self, content, view=None):
        """Someone said what they remember seeing: place it on my map from where I see them standing."""
        self.heard += 1
        x, z, heading = self._pose_now(view)
        a = heading + float(content['speaker_bearing_radians'])
        d = float(content['speaker_distance_m'])
        speaker = (x + math.cos(a) * d, z + math.sin(a) * d, heading + float(content['speaker_facing_radians']))
        matched = set()
        for item in content.get('said', []):
            px, pz = self._place_from_sighting(item, speaker)
            self._remember_place(item['kind'], px, pz, item['amount'], matched, 'heard')
        self.known_cant = {k: r for k, r in self.known_cant.items() if r != 'nobody-near'}

    def _see(self, seen):
        """Merge one look's sightings into the map (same kind within merge_m = same place)."""
        matched = set()
        self.people_in_view, self.people_seen = 0, []
        for thing in seen:
            if thing['kind'] == 'person':
                self.people_in_view += 1            # people are not places
                self.people_seen.append((float(thing['bearing_radians']), float(thing['distance_m'])))
                self.known_cant = {k: r for k, r in self.known_cant.items() if r not in ('nobody-near', 'nobody-seen')}
                continue
            px, pz = self._place_from_sighting(thing)
            self._remember_place(thing['kind'], px, pz, thing['amount'], matched, 'seen')
        # A remembered place that should be in view but was not seen: as far as this person knows, it is gone.
        sight = self.mind_profile.sight_m
        if sight:
            x, z, _ = self.map_pose
            for label, place in self.places.items():
                if label not in matched and math.hypot(place['x'] - x, place['z'] - z) < 0.9 * sight:
                    place['amount'] = 'none'

    def _heading_to(self, place):
        x, z, heading = self.map_pose
        dx, dz = place['x'] - x, place['z'] - z
        return _wrap(math.atan2(dz, dx) - heading), math.hypot(dx, dz)

    def _intent(self, option):
        if option.kind == 'goto':
            place = self.places.get(option.key[5:])
            if place is None:
                return None
            bearing, distance = self._heading_to(place)
            if place['kind'] == 'water':
                distance -= SHORE_STOP_M         # one does not walk into the water; the shore is within a cell
            if distance < ARRIVED_WITHIN_M:
                return None                      # already there (as far as the map knows)
            walk_ref = self._ref(option.key)
            walk = WalkForward(distance, walk_ref)
            self._moves[walk_ref] = ('walk', distance)
            self._issued[walk_ref] = 'goto'
            if abs(bearing) < 1e-6:
                return walk
            turn_ref = self._ref(option.key + ':turn')
            self._moves[turn_ref] = ('turn', bearing)
            self.program = [walk]
            return Turn(bearing, turn_ref)
        if option.kind == 'approach':
            # walk up to the nearest person seen in the last look (they may have moved since: that is honest)
            if not self.people_seen:
                return None
            bearing, distance = min(self.people_seen, key=lambda bd: bd[1])
            distance -= APPROACH_STOP_M
            if distance <= ARRIVED_WITHIN_M:
                self.known_cant[option.key] = 'already-together'   # until I have walked somewhere
                return None                      # already beside them
            walk_ref = self._ref(option.key)
            walk = WalkForward(distance, walk_ref)
            self._moves[walk_ref] = ('walk', distance)
            self._issued[walk_ref] = 'goto'
            if abs(bearing) < 1e-6:
                return walk
            turn_ref = self._ref(option.key + ':turn')
            self._moves[turn_ref] = ('turn', bearing)
            self.program = [walk]
            return Turn(bearing, turn_ref)
        if option.kind == 'wander':
            # walk some way in a direction of one's own choosing (the body can go anywhere; the
            # direction comes from this mind's own stream, so it is private and seedable)
            angle = (2. * self.rng.random() - 1.) * math.pi
            distance = float(option.duration_seconds)
            if self.mind_profile.sight_m:
                distance = min(distance, self.mind_profile.sight_m)   # one walks toward what one can see
            walk_ref = self._ref(option.key)
            walk = WalkForward(distance, walk_ref)
            self._moves[walk_ref] = ('walk', distance)
            self._issued[walk_ref] = 'goto'
            turn_ref = self._ref(option.key + ':turn')
            self._moves[turn_ref] = ('turn', angle)
            self.program = [walk]
            return Turn(angle, turn_ref)
        if option.kind == 'tell':
            told = []
            for place in self.places.values():
                if place['amount'] == 'none':
                    continue
                bearing, distance = self._heading_to(place)
                told.append(dict(kind=place['kind'], amount=place['amount'], bearing_radians=bearing, distance_m=distance))
            if not told:
                return None                      # nothing to tell
            ref = self._ref(option.key)
            self._issued[ref] = option.kind
            return TellSeen(option.duration_seconds, ref, told=told)
        ref = self._ref(option.key)
        self._issued[ref] = option.kind
        if option.kind == 'collect':
            return CollectHere(option.duration_seconds, ref)
        if option.kind == 'give':
            return GiveCarried(option.duration_seconds, ref)
        if option.kind == 'drink':
            return DrinkHere(option.duration_seconds, ref)
        if option.kind == 'eat':
            return EatCarried(option.duration_seconds, ref)
        if option.kind == 'sleep':
            return GoToSleep(ref)
        return Wait(option.duration_seconds, ref)

    _CLEARED_BY = {'collect': 'nothing-to-eat', 'goto': 'nothing-here', 'eat': 'hands-full', 'sleep': 'not-sleepy',
                   'tell': 'nothing-to-tell'}
    _REMEMBERED_REASONS = ('nothing-to-eat', 'nothing-here', 'hands-full', 'not-sleepy', 'nobody-near', 'nothing-to-tell',
                           'no-ground-that-way', 'nothing-to-give', 'nobody-here', 'nobody-seen', 'already-together',
                           'no-water-here', 'no-way-through')
    # (they-are-asleep / they-are-busy / their-hands-full are not remembered: the other person changes on their own)

    def _finished(self, kind):
        cleared = {self._CLEARED_BY.get(kind)}
        if kind == 'collect':
            cleared.add('nothing-to-give')
        if kind == 'goto':
            cleared.add('nobody-near')              # moved: someone may be near now
            cleared.add('nobody-here')
            cleared.add('already-together')
            cleared.add('no-water-here')
            cleared.add('no-way-through')
            cleared.add('no-ground-that-way')       # moved: a different line to that place
        self.known_cant = {k: r for k, r in self.known_cant.items() if r not in cleared}

    def _attend(self):
        """The perceptual habit: look around, then attend to the body (ASSUMPTION, not a task)."""
        self.awaiting_feeling = True
        attend = AttendHunger(self.mind_profile.attention_seconds, self._ref('attend'))
        if not self.mind_profile.look_seconds:
            return attend
        self.program = [attend]
        return LookAround(self.mind_profile.look_seconds, self._ref('look'))

    def _unreachable_gotos(self):
        """goto options that are not choosable now: forgotten, believed empty, or already here."""
        out = []
        for k in self.option_keys:
            if not k.startswith('goto:'):
                continue
            place = self.places.get(k[5:])
            if place is None or place['amount'] == 'none':
                out.append(k)
                continue
            distance = self._heading_to(place)[1] - (SHORE_STOP_M if place['kind'] == 'water' else 0.)
            if distance < ARRIVED_WITHIN_M:
                out.append(k)
        return out

    # ---- the port ----------------------------------------------------------
    def choose(self, view):
        if type(view) is not MindView or view.person != self.person:
            raise ValueError('This mind only receives its own individual view')
        self.begin_opportunity()
        felt_now, situation_now = None, None
        refused_now = False
        for message in view.messages:
            if message.kind == 'own-action-refused':
                refused_now = True
                ref = message.content['choice_ref']
                self._moves.pop(ref, None)                       # a refused move never happened
                self._issued.pop(ref, None)
                key, reason = self._key_of(ref), message.content.get('reason')
                option = self._by_key.get(key)
                if reason in self._REMEMBERED_REASONS and not (option is not None and option.kind == 'wander'):
                    self.known_cant[key] = reason        # (a wander refused one way can be tried another way)
                    if reason == 'not-sleepy':
                        self._not_sleepy_at = self.situation[2] if isinstance(self.situation, tuple) else None
                self.note_refusal(key, reason)
            elif message.kind == 'own-action-finished':
                ref = message.content.get('choice_ref')
                move = self._moves.pop(ref, None)
                if move is not None:
                    if move[0] == 'walk' and 'distance_m' in message.content:
                        move = ('walk', float(message.content['distance_m']))   # how far my legs really took me
                    self._apply_move(move)
                self._finished(self._issued.pop(ref, None))
            elif message.kind == 'observation' and message.content.get('interrupted_by'):
                # an attention window that never completed (sleep took me): attend again when awake
                self.awaiting_feeling = False
                self.program = [p for p in self.program if not isinstance(p, AttendHunger)]
            elif message.kind == 'observation' and message.content.get('sensation') == 'sight':
                self._see(message.content.get('seen', []))
            elif message.kind == 'report' and 'said' in message.content:
                self._hear(message.content, view)
            elif message.kind == 'observation' and message.content.get('sensation') == 'drowsy':
                # the body says sleep is possible now: an earlier "not sleepy" no longer holds
                self.known_cant = {k: r for k, r in self.known_cant.items() if r != 'not-sleepy'}
                self._not_sleepy_at = None
            elif message.kind == 'observation' and message.content.get('sensation') == 'received':
                # something was put in my hands: eating may be possible again
                self.received = getattr(self, 'received', 0) + 1
                self.known_cant = {k: r for k, r in self.known_cant.items() if r != 'nothing-to-eat'}
            elif message.kind == 'observation' and message.content.get('sensation') == 'hunger':
                # the situation keeps the components apart (hungry is not stuffed, even
                # if the two feel equally bad); the felt total is what it would rather lower
                situation_now = (float(message.content['reading']), float(message.content.get('discomfort', 0.)),
                                 float(message.content.get('tiredness', 0.)))
                if 'craving' in message.content:
                    situation_now += (float(message.content['craving']),)
                if 'thirst' in message.content:
                    situation_now += (float(message.content['thirst']),)
                felt_now = sum(situation_now)
        if felt_now is not None:
            self.awaiting_feeling = False
            self.note_feeling(felt_now, situation_now)
            if self._not_sleepy_at is None or situation_now[2] >= self._not_sleepy_at + NOT_SLEEPY_RISE_MM:
                self.known_cant = {k: r for k, r in self.known_cant.items() if r != 'not-sleepy'}
                self._not_sleepy_at = None
        if view.current_action is not None:
            if view.paused:
                # Woke (or was interrupted) in the middle of an act: let it go and
                # reassess from fresh feelings rather than resume blindly. A walk
                # stopped partway is credited with the sensed fraction of it
                # (ASSUMPTION: own progress is sensed exactly; 0.5 if unknown).
                for ref, move in list(self._moves.items()):
                    under_way = ((move[0] == 'walk' and view.current_action in ('walk-forward', 'walk-load', 'walk-heavy-load'))
                                 or (move[0] == 'turn' and view.current_action == 'turn'))
                    if under_way:
                        if move[0] == 'walk' and view.walked_m is not None:
                            self._apply_move(('walk', view.walked_m))          # exactly as far as my legs went
                        else:
                            self._apply_move(move, 0.5 if view.progress is None else view.progress)
                    self._moves.pop(ref)
                self.program = []
                self.open_episode = None
                self._issued = {}
                self.log.append(dict(opportunity=self.opportunity, abandoned=view.current_action))
                return Abandon(self._ref('abandon'), reconsider=True)
            return None  # something is already under way; nothing to decide
        if self.program:
            return self.program.pop(0)   # continue a sequence already begun (a look, a turn-then-walk)
        if self.awaiting_feeling:
            return None  # the attention window is still running
        if felt_now is None and not refused_now:
            return self._attend()   # no fresh feeling this opportunity: attend to the body first
        if self.felt is None:
            return self._attend()
        key = super().choose(exclude=self._unreachable_gotos() + list(self.known_cant))
        if key is None:
            # Everything was refused since the last feeling: attend to the body again
            # (time passes, the body changes) rather than stay frozen. Not a task.
            return self._attend()
        option = self._by_key.get(key) or Option(key, 'goto', 0.)
        intent = self._intent(option)
        if intent is None:
            reason = self.known_cant.get(key) or {'tell': 'nothing-to-tell', 'approach': 'nobody-seen'}.get(option.kind, 'already-here-or-unknown')
            if option.kind in ('tell', 'approach'):
                self.known_cant[key] = reason        # until a place is seen or heard of / a person is seen / I moved
            self.note_refusal(key, reason)
            return self._attend()
        return intent

    def private_components(self):
        return (self.rng,)

    def audit_state(self):
        state = super().audit_state()
        state.update(felt_hunger=self.felt, awaiting_feeling=self.awaiting_feeling, program=len(self.program),
                     map_pose=tuple(round(v, 3) for v in self.map_pose),
                     known_cant=dict(sorted(self.known_cant.items())), heard=self.heard, people_in_view=self.people_in_view,
                     places={k: (round(p['x'], 1), round(p['z'], 1), p['amount']) for k, p in sorted(self.places.items())})
        return state
