# REJECTED legacy patch-choice policy; personal records remain useful, policy is not approved.
"""A bounded, personal gathering loop, not a measured model of human thought.

Planning receives geometry and personal experiences only, never world stocks.
See sim_ledger forage.* for the explicit policy and physical approximations.
Time is a fraction of the existing work-day, not a complete hourly account.
"""
from dataclasses import dataclass

import numpy as np


@dataclass(frozen=True)
class ForagePlan:
    day: int
    camp: tuple
    cell: tuple
    reason: str
    remembered_day: int | None
    expected_food: float
    travel_fraction: float
    collect_fraction: float


@dataclass(frozen=True)
class ForageExperience:
    plan: ForagePlan
    food: float

    @property
    def rate(self):
        """What this person achieved per collecting work-day on that visit."""
        return self.food / self.plan.collect_fraction


def plan_trip(experiences, *, day, camp, rr, cc, cell_m, available,
              capacity, travel_m_per_day, curiosity, rng):
    """Choose using remembered returns or an explicitly uncertain exploration.

    Policy assumption: curiosity is the chance of trying an unremembered patch;
    otherwise revisit the best remembered return after distance costs. With no
    remembered positive return, try somewhere unremembered if there is room.
    Unknown returns use one's collecting capacity as an optimistic hypothesis.
    No observation ages into fresh knowledge, and no calendar unlocks anything.
    """
    available = min(1., max(0., float(available)))
    if available <= 0 or capacity <= 0:
        return None
    travel = 2 * np.hypot(rr - camp[0], cc - camp[1]) * cell_m / travel_m_per_day
    indices = np.flatnonzero(travel < available)
    if not len(indices):
        return None
    # Latest actual experience of each site; nothing from other people's memories.
    latest = {e.plan.cell: e for e in experiences}
    known_indices = set()
    known = []
    for cell, exp in latest.items():
        matches = indices[(rr[indices] == cell[0]) & (cc[indices] == cell[1])]
        if len(matches):
            i = int(matches[0])
            known_indices.add(i)
            expected = min(capacity, exp.rate) * (available - float(travel[i]))
            known.append((expected, i, exp.plan.day))
    unknown = indices[~np.isin(indices, list(known_indices))]
    best_return = max((k[0] for k in known), default=0.)
    explore = len(unknown) and (not known or best_return <= 0 or rng.random() < curiosity)
    if explore:
        i = int(rng.choice(unknown))
        source_day = None
        expected = capacity * (available - float(travel[i]))
        reason = "try an unremembered patch"
    else:
        # Random tie-breaking avoids a north/west preference from array order.
        expected, i, source_day = rng.choice([k for k in known if k[0] == best_return])
        reason = "return based on own experience"
    return ForagePlan(day, camp, (int(rr[i]), int(cc[i])), reason, source_day,
                      float(expected), float(travel[i]), available - float(travel[i]))
