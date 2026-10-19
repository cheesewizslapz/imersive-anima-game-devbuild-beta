"""The constants ledger for Land v2: every hand-set number, with where it came from.

Tags:
  SOURCED    - a published measurement or formula; `source` holds the citation and URL.
  ESTIMATE   - arithmetic from sourced numbers; `source` shows the arithmetic.
  ASSUMPTION - an openly listed guess; `source` says why no source exists.

Modules read numbers with get("name"). Each module owns one clearly marked block below.
"""
from dataclasses import dataclass


@dataclass(frozen=True)
class Entry:
    value: object
    units: str
    tag: str
    source: str


L = {}


def add(name, value, units, tag, source):
    assert tag in ("SOURCED", "ESTIMATE", "ASSUMPTION"), tag
    assert name not in L, f"duplicate ledger entry {name}"
    L[name] = Entry(value, units, tag, source)


def get(name):
    return L[name].value


def table():
    """All entries as rows, for reports and Mother Sentinel's ledger check."""
    return [(k, e.value, e.units, e.tag, e.source) for k, e in sorted(L.items())]


# ===== config (coordinator) =====
add("cell_m", 128.0, "m", "ASSUMPTION", "Tyler's decision A1 (cost vs detail); not a physical constant")
add("map_size_m", 220_000.0, "m", "ASSUMPTION", "Tyler's decision A2, sized from the biome-area research")
add("start_ka", 12.0, "ka BP", "ASSUMPTION", "Tyler's decision: end of the last ice age")

# Each helper adds its block below, in a separate file imported here to avoid edit clashes.
from land import ledger_terrain, ledger_hydro, ledger_climate, ledger_geology, ledger_ecology, ledger_render  # noqa: E402,F401
