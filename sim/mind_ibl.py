"""Mind loop v1: an instance-based-learning chooser on the private controller port.

Built by Claude (Oct 19-20, 2026). This is the first REAL driver for a person
in the Living World sim: it chooses from what it has felt and remembered, with
no task list, no priority table, no daily allowance and no rule that says what
to do when hungry.

How it thinks (Instance-Based Learning Theory, Gonzalez, Lerch & Lebiere 2003,
Cognitive Science 27:591-635; repeated-choice form in Lejarraga, Dutt &
Gonzalez 2012). Every finished attempt is stored as an INSTANCE: the felt
situation when the option was chosen, the option, and the felt outcome. When
choosing, each remembered instance has an ACT-R activation
    A_i = ln( sum_j (t - t_j)^-d ) + mismatch_penalty * |situation_i - situation_now| + noise,
where t counts this mind's own decision opportunities (its private sense of
time; ASSUMPTION that decay runs per opportunity rather than per second), d is
the decay (ACT-R default 0.5), and noise is logistic with scale s (default
0.25). Retrieval probability is a Boltzmann softmax over activations with
temperature tau = s*sqrt(2). The BLENDED value of an option is the
probability-weighted mean outcome of its instances. An option never tried gets
a default value (the seeded "curiosity" of this person's temperament). The
highest blended value is chosen.

What the person feels. The only outcome signal in v1 is the change in felt
hunger between choosing and the next time they attend to it. Lower hunger
counts as better: this is the seeded survive-and-continue drive from the
founding principles, stated here as an ASSUMPTION and nowhere else.

Habit of attending. Before every choice the person attends to their own
hunger for a short window (interoception), and after a finished action they
attend again. That fixed habit is an ASSUMPTION about attention, not a task.

What is NOT here: feelings beyond hunger, speech, other people, invention,
a plan longer than one action, or any knowledge of inventory, calories, stock
or the calendar. The repertoire of options is the set of bodily things this
person can try; it says nothing about which is good.
"""
from dataclasses import dataclass
import math

from individual_control import (AttendHunger, CollectHere, EatCarried, MindView, Wait)
from personal_experience import _reference
from sim_rng import Stream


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

    def __post_init__(self):
        for name in ('decay', 'noise_scale', 'mismatch_penalty', 'default_value', 'attention_seconds'):
            value = float(getattr(self, name))
            if not math.isfinite(value):
                raise ValueError('A finite mind parameter is required')
            object.__setattr__(self, name, value)
        if self.decay <= 0 or self.noise_scale <= 0 or self.attention_seconds <= 0:
            raise ValueError('Decay, noise and attention window must be positive')
        if self.mismatch_penalty > 0:
            raise ValueError('Mismatch penalty is a nonpositive activation term')
        if type(self.foresight_steps) is not int or self.foresight_steps < 1:
            raise ValueError('Foresight needs at least the next feeling')
        if not 0. <= float(self.foresight_discount) <= 1.:
            raise ValueError('Foresight discount lies in [0, 1]')
        object.__setattr__(self, 'foresight_discount', float(self.foresight_discount))
        _reference(self.source_ref)
        _reference(self.applicability)

    @property
    def temperature(self):
        return self.noise_scale * math.sqrt(2.)


@dataclass(frozen=True)
class Option:
    """Something this body can try. A repertoire entry, never a priority."""
    key: str
    kind: str          # 'collect', 'eat', 'wait'
    duration_seconds: float

    def __post_init__(self):
        _reference(self.key)
        if self.kind not in ('collect', 'eat', 'wait'):
            raise ValueError('Unsupported option kind')
        if not (float(self.duration_seconds) > 0):
            raise ValueError('Options need a positive duration')


@dataclass(frozen=True)
class Instance:
    situation: float   # felt hunger at choice
    option: str
    outcome: float     # -(hunger after - hunger before): positive means relief (the next feeling only)
    created_at: int    # this mind's own opportunity counter
    feeling_index: int = -1   # position of the 'before' reading in this mind's own felt sequence


class IBLMind:
    """One person's private chooser. Owns its memory; shares nothing."""

    def __init__(self, person, *, profile, options, run_seed):
        if type(person) is not int or type(profile) is not MindProfile or type(run_seed) is not int:
            raise ValueError('Supply a private owner, explicit mind profile and run seed')
        options = tuple(options)
        if not options or len({o.key for o in options}) != len(options):
            raise ValueError('Supply a nonempty repertoire with distinct keys')
        self.person, self.profile, self.options = person, profile, options
        self.rng = Stream(run_seed, f'individual:{person}:mind-ibl')
        self.instances = []
        self.feelings = []              # this person's own felt readings, in order
        self.opportunity = 0            # private time: decision opportunities seen
        self.felt_hunger = None         # last attended reading
        self.open_episode = None        # (situation, option_key) awaiting its outcome
        self.awaiting_feeling = False   # an attention window has been requested
        self._choice_counter = 0
        self.log = []                   # plain-data trace for audits/visuals

    # ---- private helpers -------------------------------------------------
    def _ref(self, label):
        self._choice_counter += 1
        return f'mind:{self.person}:{self._choice_counter}:{label}'

    def _activation(self, instance, situation):
        age = self.opportunity - instance.created_at
        if age <= 0:
            age = 1  # an instance formed this opportunity counts as one unit old
        base = math.log(age ** (-self.profile.decay))
        mismatch = self.profile.mismatch_penalty * abs(instance.situation - situation)
        u = self.rng.random()
        u = min(max(u, 1e-12), 1 - 1e-12)
        noise = self.profile.noise_scale * math.log((1 - u) / u)
        return base + mismatch + noise

    def _valued(self, instance):
        """What this person felt after that choice, over their own following feelings.

        Step 1 is the next feeling (v1). Further steps add the later felt changes,
        each discounted. ASSUMPTION: a fixed horizon and geometric discount; no
        causal model of which later change belongs to which earlier action.
        """
        start = instance.feeling_index
        if start < 0 or self.profile.foresight_steps == 1 or self.profile.foresight_discount == 0.:
            return instance.outcome
        total, weight = 0., 1.
        for j in range(1, self.profile.foresight_steps + 1):
            if start + j >= len(self.feelings):
                break
            total += weight * -(self.feelings[start + j] - self.feelings[start + j - 1])
            weight *= self.profile.foresight_discount
        return total

    def _blended(self, option_key, situation):
        pool = [i for i in self.instances if i.option == option_key]
        if not pool:
            return self.profile.default_value, 0
        activations = [self._activation(i, situation) for i in pool]
        tau = self.profile.temperature
        top = max(activations)
        weights = [math.exp((a - top) / tau) for a in activations]
        total = sum(weights)
        return sum(w * self._valued(i) for w, i in zip(weights, pool)) / total, len(pool)

    def _intent(self, option):
        if option.kind == 'collect':
            return CollectHere(option.duration_seconds, self._ref(option.key))
        if option.kind == 'eat':
            return EatCarried(option.duration_seconds, self._ref(option.key))
        return Wait(option.duration_seconds, self._ref(option.key))

    # ---- the port ----------------------------------------------------------
    def choose(self, view):
        if type(view) is not MindView or view.person != self.person:
            raise ValueError('This mind only receives its own individual view')
        self.opportunity += 1
        felt_now = None
        finished = False
        for message in view.messages:
            if message.kind == 'observation' and message.content.get('sensation') == 'hunger':
                felt_now = float(message.content['reading'])
            elif message.kind == 'own-action-finished':
                finished = True
        if felt_now is not None:
            self.awaiting_feeling = False
            self.feelings.append(felt_now)
            if self.open_episode is not None:
                situation, option_key, start_index = self.open_episode
                outcome = -(felt_now - situation)
                self.instances.append(Instance(situation, option_key, outcome, self.opportunity, start_index))
                self.log.append(dict(opportunity=self.opportunity, learned=option_key,
                                     before=situation, after=felt_now, outcome=outcome))
                self.open_episode = None
            self.felt_hunger = felt_now
        if view.current_action is not None:
            return None  # something is already under way; nothing to decide
        if self.awaiting_feeling:
            return None  # the attention window is still running
        if felt_now is None:
            # No fresh feeling this opportunity: attend to the body first.
            self.awaiting_feeling = True
            return AttendHunger(self.profile.attention_seconds, self._ref('attend'))
        # Choose from memory.
        scored = []
        for option in self.options:
            value, support = self._blended(option.key, self.felt_hunger)
            scored.append((value, option, support))
        best_value = max(v for v, _, _ in scored)
        best = [o for v, o, _ in scored if v == best_value]
        option = best[0] if len(best) == 1 else best[self.rng.randint(0, len(best) - 1)]
        self.open_episode = (self.felt_hunger, option.key, len(self.feelings) - 1)
        self.log.append(dict(opportunity=self.opportunity, chose=option.key, felt=self.felt_hunger,
                             values={o.key: round(v, 4) for v, o, _ in scored},
                             support={o.key: s for _, o, s in scored}))
        return self._intent(option)

    def private_components(self):
        return (self.rng,)

    def audit_state(self):
        return dict(opportunity=self.opportunity, instances=len(self.instances),
                    felt_hunger=self.felt_hunger, open_episode=self.open_episode,
                    awaiting_feeling=self.awaiting_feeling)
