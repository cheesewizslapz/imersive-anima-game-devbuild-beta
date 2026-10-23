"""Random streams for the people-sim: one independent stream per purpose.

Each stream comes from the run seed and its purpose name, so a new draw for one purpose (say, an
extra hunting roll) never changes another purpose's results (weather, births, who gets sick).
Never use Python's `random` or numpy's global state in the sim.

A stream offers the few calls the sim needs (random, uniform, randint, gauss, choice, sample,
shuffle) and serves them from pre-drawn blocks for speed. Same seed and purpose, same numbers.
"""
import hashlib

import numpy as np

BLOCK = 4096


class Stream:
    """A seeded random stream with a Python-random-like interface, backed by numpy."""

    def __init__(self, seed, purpose):
        digest = hashlib.sha256(f"sim:{seed}:{purpose}".encode()).digest()
        self.g = np.random.default_rng(np.random.SeedSequence(int.from_bytes(digest[:16], "little")))
        self._u = self.g.random(BLOCK).tolist()
        self._i = 0
        self._n = self.g.standard_normal(BLOCK).tolist()
        self._j = 0

    def __deepcopy__(self, memo):
        # Mind-loop v1 (Claude, Oct 20): a preview copy of a stream is taken before every attended
        # sense window; copying the pre-drawn blocks element by element cost 12 ms a time (most of
        # a long run). The blocks hold plain floats, so a slice copy is the same copy, 100x faster.
        import copy
        clone = object.__new__(Stream)
        clone.g = copy.deepcopy(self.g, memo)
        clone._u, clone._i = self._u[:], self._i
        clone._n, clone._j = self._n[:], self._j
        memo[id(self)] = clone
        return clone

    def random(self):
        """A uniform number in [0, 1)."""
        if self._i >= BLOCK:
            self._u = self.g.random(BLOCK).tolist()
            self._i = 0
        v = self._u[self._i]
        self._i += 1
        return v

    def uniform(self, a, b):
        return a + (b - a) * self.random()

    def randint(self, a, b):
        """A whole number from a to b, both ends included."""
        return a + min(b - a, int(self.random() * (b - a + 1)))

    def gauss(self, mu, sd):
        if self._j >= BLOCK:
            self._n = self.g.standard_normal(BLOCK).tolist()
            self._j = 0
        v = self._n[self._j]
        self._j += 1
        return mu + sd * v

    def choice(self, seq):
        return seq[min(len(seq) - 1, int(self.random() * len(seq)))]

    def sample(self, seq, k):
        seq = list(seq)
        self.shuffle(seq)
        return seq[:k]

    def shuffle(self, seq):
        """Fisher-Yates shuffle in place."""
        for i in range(len(seq) - 1, 0, -1):
            j = self.randint(0, i)
            seq[i], seq[j] = seq[j], seq[i]


class Streams:
    """All the sim's streams, made on first use, keyed by purpose."""

    def __init__(self, seed):
        self.seed = seed
        self._s = {}

    def __getattr__(self, purpose):
        if purpose.startswith("_"):
            raise AttributeError(purpose)
        s = self._s.get(purpose)
        if s is None:
            s = self._s[purpose] = Stream(self.seed, purpose)
        return s

    def np(self, purpose):
        """The numpy Generator behind a stream (for array draws)."""
        return getattr(self, purpose).g
