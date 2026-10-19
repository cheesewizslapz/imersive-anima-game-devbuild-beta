"""Distances and walking, in metres and days. Every number is tagged.
Source docs (Tyler's Project): research/2026-10-14-sim-forager-densities-for-checking.md (section 4, quoting Kelly 2013
'The Lifeways of Hunter-Gatherers', ch.4 and Table 4-1; Binford 2001 via Zhu et al. 2021).
Nothing here is chosen to make results look right; cells are only a unit conversion (see cells())."""
from land import ledger as _land_ledger

CELL = _land_ledger.get("cell_m")   # Land v2 cell size (Tyler's decision A1); unit conversion only

# SOURCED (Kelly ch.4): effective daily foraging radius ~5.75 km at 50% dietary dependence on foraged food;
# observed 3-6 km for gatherers, up to 10 km for tethered Ju/'hoansi, 5 km Mbuti, 5-6 km Birhor.
FORAGE_RADIUS_M = 5750.0

# SOURCED (Kelly Table 4-1 / Binford 2001 via Zhu 2021): residential move 5-25 km typical, Binford mean 27 km,
# Hadza mean ~11 km per camp. Used as how far a hungry leader looks for new ground (upper end of typical).
RESIDENTIAL_SEARCH_M = 25000.0

# ESTIMATE: one-day march for a fit adult scout. Kelly ch.4 (Goddard 1917): Beaver hunters could do 32-48 km on a
# first day without food, exhausted by day 3-4 in cold. Take the lower bound's ~60% as a sustained daily march
# over several days: 0.6 x 32 = ~20 km. VERIFY against a direct walking-energetics source before locking.
TREK_KM_PER_DAY = 20.0
# SOURCED (same): exhaustion by day 3-4 => out-leg at most 3 days (then equal days back).
TREK_MAX_OUT_DAYS = 3

# SOURCED (Binford 2001 via Zhu 2021): mean ~27 km per move, ~280 km/yr => ~10 moves/yr.
# ESTIMATE: mean stay = 365 / (280/27) = ~35 days.
MEAN_STAY_DAYS = 365.0 / (280.0 / 27.0)
# SOURCED (Kelly Table 4-1): Hadza move ~11 km per camp. ESTIMATE: band (children, elders) covers ~11 km/day.
BAND_MOVE_KM_PER_DAY = 11.0

# ASSUMPTION: a move shorter than this is not a move (noise filter), 400 m. Flagged for ledger.
MIN_MOVE_M = 400.0


def cells(m):
    """metres -> whole cells (unit conversion only)."""
    return max(1, int(round(m / CELL)))
