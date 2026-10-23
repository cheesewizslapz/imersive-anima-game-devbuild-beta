"""mind_core: a game-neutral learning chooser (instance-based learning, ACT-R memory).

Built by Claude, Oct 2026, for the Living World sim and reusable anywhere an
agent has (a) a small repertoire of things it can try, (b) a felt signal it
would rather have lower, and (c) a world that sometimes answers "can't".
It knows nothing about bodies, screens, games or clocks. Plug it into any
loop with three calls per decision opportunity:

    core.begin_opportunity()
    core.note_feeling(felt)         # when a fresh felt reading arrives (optional)
    core.note_refusal(key)          # when the world refused the last choice (optional)
    key = core.choose()             # -> an option key, or None if nothing is choosable

Theory: Instance-Based Learning (Gonzalez, Lerch & Lebiere 2003, Cognitive
Science 27:591-635; Lejarraga, Dutt & Gonzalez 2012). Each finished attempt is
an INSTANCE (situation, option, outcome). Activation of instance i at
opportunity t:
    A_i = ln( sum_j (t - t_j)^-d ) + mismatch_penalty * d(situation_i, situation_now) + noise,
(d = mean absolute difference over the situation's components: ACT-R partial
matching; a situation may be one felt number or a tuple of felt components)
noise logistic with scale s; retrieval probability is a Boltzmann softmax with
temperature tau = s*sqrt(2); an option's value is the probability-weighted mean
of its instances' valued outcomes; an untried option is worth `default_value`
(curiosity). Highest value wins, ties by the agent's own random stream.
Outcome = -(felt after - felt before), i.e. relief is good, and with foresight
the next N felt changes count, geometrically discounted.

Defaults d = 0.5 and s = 0.25 are the ACT-R defaults (Anderson & Lebiere).
Everything else here is a modelling choice, stated in the profile.
"""
from dataclasses import dataclass
import math


@dataclass(frozen=True)
class CoreProfile:
    decay: float = 0.5                # ACT-R base-level decay d
    noise_scale: float = 0.25         # ACT-R activation noise s (logistic scale)
    mismatch_penalty: float = -0.05   # activation per unit of situation distance (L1, nonpositive)
    default_value: float = 1.0        # value of an untried option (curiosity)
    foresight_steps: int = 1          # how many following felt changes count toward an option's value
    foresight_discount: float = 0.    # weight of each further step (0 = only the next feeling)
    prior_activation: float = None    # if set, curiosity enters every blend as a pseudo-instance with this fixed
                                      # activation: as real memories of an option fade below it, the option's value
                                      # drifts back toward default_value (forgetting restores exploration)

    def __post_init__(self):
        for name in ('decay', 'noise_scale', 'mismatch_penalty', 'default_value'):
            value = float(getattr(self, name))
            if not math.isfinite(value):
                raise ValueError('A finite mind parameter is required')
            object.__setattr__(self, name, value)
        if self.decay <= 0 or self.noise_scale <= 0:
            raise ValueError('Decay and noise must be positive')
        if self.mismatch_penalty > 0:
            raise ValueError('Mismatch penalty is a nonpositive activation term')
        if type(self.foresight_steps) is not int or self.foresight_steps < 1:
            raise ValueError('Foresight needs at least the next feeling')
        if not 0. <= float(self.foresight_discount) <= 1.:
            raise ValueError('Foresight discount lies in [0, 1]')
        object.__setattr__(self, 'foresight_discount', float(self.foresight_discount))
        if self.prior_activation is not None:
            prior = float(self.prior_activation)
            if not math.isfinite(prior):
                raise ValueError('A finite prior activation is required')
            object.__setattr__(self, 'prior_activation', prior)

    @property
    def temperature(self):
        return self.noise_scale * math.sqrt(2.)


def _situation(value):
    """A situation is one finite number or a tuple of them (components of what was felt)."""
    if isinstance(value, (tuple, list)):
        out = tuple(float(v) for v in value)
        if not out or not all(math.isfinite(v) for v in out):
            raise ValueError('A situation needs finite components')
        return out
    value = float(value)
    if not math.isfinite(value):
        raise ValueError('A finite situation is required')
    return value


def situation_distance(a, b):
    """L1 distance between situations. A plain number is a felt total, so against a
    tuple of components it is compared with the components' sum."""
    if isinstance(a, tuple) and isinstance(b, tuple):
        if len(a) != len(b):
            raise ValueError('Situations compared must have the same components')
        # mean absolute difference per component, so that adding a felt component does not make every
        # remembered situation farther away (a scalar situation keeps its plain distance)
        return sum(abs(x - y) for x, y in zip(a, b)) / len(a)
    a = sum(a) if isinstance(a, tuple) else a
    b = sum(b) if isinstance(b, tuple) else b
    return abs(a - b)


@dataclass(frozen=True)
class Instance:
    situation: object  # felt value (or tuple of felt components) at choice
    option: str
    outcome: float     # -(felt after - felt before): positive means relief (the next feeling only)
    created_at: int    # this mind's own opportunity counter
    feeling_index: int = -1   # position of the 'before' reading in this mind's own felt sequence


class LearningCore:
    """One agent's private chooser. Owns its memory; shares nothing.

    `rng` must offer random() in [0,1) and randint(a, b) inclusive, and be this
    agent's own stream (two agents must never share one).
    """

    def __init__(self, *, profile, option_keys, rng):
        if type(profile) is not CoreProfile:
            raise ValueError('Supply an explicit CoreProfile')
        keys = tuple(option_keys)
        if not keys or len(set(keys)) != len(keys) or not all(type(k) is str and k for k in keys):
            raise ValueError('Supply a nonempty repertoire of distinct string keys')
        if not callable(getattr(rng, 'random', None)) or not callable(getattr(rng, 'randint', None)):
            raise ValueError('rng needs random() and randint(a, b)')
        self.profile, self.option_keys, self.rng = profile, keys, rng
        self.instances = []
        self.feelings = []              # this agent's own felt readings, in order
        self.opportunity = 0            # private time: decision opportunities seen
        self.felt = None                # last felt reading (one number: what the agent would rather have lower)
        self.situation = None           # last situation (the felt reading, or its components as a tuple)
        self.open_episode = None        # (felt, situation, option_key, feeling_index) awaiting its outcome
        self.refused_since_feeling = set()
        self.log = []                   # plain-data trace for audits/visuals

    # ---- memory -------------------------------------------------------------
    def _activation(self, instance, situation):
        age = self.opportunity - instance.created_at
        if age <= 0:
            age = 1  # an instance formed this opportunity counts as one unit old
        base = math.log(age ** (-self.profile.decay))
        mismatch = self.profile.mismatch_penalty * situation_distance(instance.situation, situation)
        u = self.rng.random()
        u = min(max(u, 1e-12), 1 - 1e-12)
        noise = self.profile.noise_scale * math.log((1 - u) / u)
        return base + mismatch + noise

    def valued(self, instance):
        """What was felt after that choice, over the agent's own following feelings."""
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

    def blended(self, option_key, situation):
        pool = [i for i in self.instances if i.option == option_key]
        if not pool:
            return self.profile.default_value, 0
        activations = [self._activation(i, situation) for i in pool]
        values = [self.valued(i) for i in pool]
        if self.profile.prior_activation is not None:
            activations.append(self.profile.prior_activation)     # curiosity, as a memory that never fades
            values.append(self.profile.default_value)
        tau = self.profile.temperature
        top = max(activations)
        weights = [math.exp((a - top) / tau) for a in activations]
        total = sum(weights)
        return sum(w * v for w, v in zip(weights, values)) / total, len(pool)

    def add_option(self, key):
        """A newly possible thing to try (e.g. a place just seen). Untried until tried."""
        if type(key) is not str or not key:
            raise ValueError('Option keys are nonempty strings')
        if key not in self.option_keys:
            self.option_keys = self.option_keys + (key,)

    # ---- the three calls -------------------------------------------------------
    def begin_opportunity(self):
        self.opportunity += 1

    def note_refusal(self, key, reason=None):
        """The world could not even begin the last choice.

        A "can't" is not an outcome of the option, so it is NOT stored as an
        instance (an early version did, and one refusal then poisoned the option
        for good: a person who once had nothing to eat never tried eating again).
        The option is simply off the table until the next fresh feeling.
        """
        self.refused_since_feeling.add(key)
        if self.open_episode is not None and self.open_episode[2] == key:
            self.open_episode = None
        self.log.append(dict(opportunity=self.opportunity, refused=key, reason=reason))

    def note_feeling(self, felt, situation=None):
        """A fresh felt reading (and optionally its components): closes the open episode with its outcome."""
        felt = float(felt)
        if not math.isfinite(felt):
            raise ValueError('A finite felt reading is required')
        situation = felt if situation is None else _situation(situation)
        self.feelings.append(felt)
        self.refused_since_feeling = set()      # the world may have changed
        if self.open_episode is not None:
            before, before_situation, option_key, start_index = self.open_episode
            outcome = -(felt - before)
            self.instances.append(Instance(before_situation, option_key, outcome, self.opportunity, start_index))
            self.log.append(dict(opportunity=self.opportunity, learned=option_key,
                                 before=before, after=felt, outcome=outcome))
            self.open_episode = None
        self.felt, self.situation = felt, situation

    def choose(self, exclude=()):
        """Pick an option key from memory, or None if nothing is choosable right now."""
        if self.felt is None:
            return None
        situation = self.felt if self.situation is None else self.situation
        excluded = set(exclude) | self.refused_since_feeling
        scored = []
        for key in self.option_keys:
            if key in excluded:
                continue
            value, support = self.blended(key, situation)
            scored.append((value, key, support))
        if not scored:
            return None
        best_value = max(v for v, _, _ in scored)
        best = [k for v, k, _ in scored if v == best_value]
        key = best[0] if len(best) == 1 else best[self.rng.randint(0, len(best) - 1)]
        self.open_episode = (self.felt, situation, key, len(self.feelings) - 1)
        self.log.append(dict(opportunity=self.opportunity, chose=key, felt=self.felt,
                             values={k: round(v, 4) for v, k, _ in scored},
                             support={k: s for _, k, s in scored}))
        return key

    def audit_state(self):
        return dict(opportunity=self.opportunity, instances=len(self.instances), felt=self.felt,
                    situation=self.situation, open_episode=self.open_episode)
