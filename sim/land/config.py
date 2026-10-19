"""World settings and random streams for Land v2.

Every random draw in the land generator comes from rng(spec, purpose): one independent stream per
purpose, derived from the world seed. Adding a draw in one module can never change another module's
results, which keeps "same seed, same world" true as the code grows.
"""
from dataclasses import dataclass
import hashlib
import operator

import numpy as np


# Random-address convention, not a physical cycle or a requested run horizon.
# Fixed canonical blocks preserve the former first 2,000 years' draws while
# allowing disjoint continuation blocks and length-independent prefixes.
ANNUAL_DRAW_BLOCK_YEARS = 2000


def annual_draw_blocks(n_years, start_year=0):
    """Return validated count and (absolute block, offset, take) segments."""
    try:
        if isinstance(n_years, (bool, np.bool_)) or isinstance(start_year, (bool, np.bool_)):
            raise TypeError
        count, start = operator.index(n_years), operator.index(start_year)
    except TypeError as exc:
        raise ValueError("Annual draws require nonnegative integer counts and absolute years") from exc
    if count < 0 or start < 0:
        raise ValueError("Annual draws require nonnegative integer counts and absolute years")
    segments, remaining = [], count
    while remaining:
        block, offset = divmod(start, ANNUAL_DRAW_BLOCK_YEARS)
        take = min(remaining, ANNUAL_DRAW_BLOCK_YEARS-offset)
        segments.append((block, offset, take))
        start += take
        remaining -= take
    return count, tuple(segments)


@dataclass(frozen=True)
class WorldSpec:
    seed: int = 1
    size_m: float = 220_000.0     # map side length in metres (Tyler's decision A2)
    cell_m: float = 128.0         # grid cell size in metres (Tyler's decision A1)
    start_ka: float = 12.0        # start era, thousands of years before present

    @property
    def N(self) -> int:
        """Cells per side."""
        return int(round(self.size_m / self.cell_m))

    @property
    def half_m(self) -> float:
        return self.N * self.cell_m / 2.0


def rng(spec: WorldSpec, purpose: str) -> np.random.Generator:
    """An independent random stream for one purpose, fixed by the seed and the purpose name."""
    digest = hashlib.sha256(f"{spec.seed}:{purpose}".encode()).digest()
    key = int.from_bytes(digest[:16], "little")
    return np.random.default_rng(np.random.SeedSequence(key))


def coords(spec: WorldSpec):
    """Cell-centre coordinates in metres from the map centre: X east, Z south. Shape (N, N)."""
    n = spec.N
    v = (np.arange(n, dtype=np.float32) + 0.5) * spec.cell_m - spec.half_m
    X, Z = np.meshgrid(v, v)
    return X, Z
