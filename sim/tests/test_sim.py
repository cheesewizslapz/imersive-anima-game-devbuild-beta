"""Legacy diagnostic regression checks. Passing does not approve its behaviour rules."""
"""Checks for the people-sim on a Land v2 world (test size, 256 cells a side).

Same seed gives the same years (herd totals included); no NaN; nobody appears from nothing; food is never
negative. Big game herds: no animal from nothing (calves only from adult females present, every animal
accounted for), no negative counts, a hunted herd's vigilance rises and it loses exactly the animals killed,
hunting a small area every day empties it, and stepping herds weekly matches stepping them daily.
"""
import math
import os
import sys

import numpy as np
import pytest

sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from land_adapter import LandMap  # noqa: E402
from sim import Sim, YEAR  # noqa: E402
from run_sim import run  # noqa: E402
from sim_rng import Streams  # noqa: E402
import herds as HM  # noqa: E402
import sim_ledger as SL  # noqa: E402

SIZE = 32768.0


def _quiet_map(seed):
    return LandMap(seed=seed, size_m=SIZE, years=3, log=lambda s: None)


def test_same_seed_same_years():
    _, a = run(seed=1, years=1, size=SIZE, quiet=True, export_files=False, mode="legacy-diagnostic")
    _, b = run(seed=1, years=1, size=SIZE, quiet=True, export_files=False, mode="legacy-diagnostic")
    assert a == b
    assert a[0]["herd"]["animals"] > 0          # the rows carry the herd totals, so those match too


def test_different_seed_differs():
    _, a = run(seed=1, years=1, size=SIZE, quiet=True, export_files=False, mode="legacy-diagnostic")
    _, b = run(seed=3, years=1, size=SIZE, quiet=True, export_files=False, mode="legacy-diagnostic")
    assert a != b


@pytest.fixture(scope="module")
def ran():
    """One run of 200 days, checking every day as it goes."""
    s = Sim(seed=3, world=_quiet_map(3), mode="legacy-diagnostic")
    pop0 = s.population()
    bad = []
    for _ in range(200):
        s.step()
        w = s.world
        for name in ("forage", "game", "fish", "wood"):
            a = getattr(w, name)
            if not np.isfinite(a).all():
                bad.append(f"{name} not finite on day {s.day}")
            if (a < 0).any():
                bad.append(f"{name} negative on day {s.day}")
        for b in s.bands:
            for st in [b.common] + list(b.hstore.values()):
                for k in ("fresh", "pres"):
                    if st[k] < -1e-9 or not math.isfinite(st[k]):
                        bad.append(f"band {b.id} {k} = {st[k]} on day {s.day}")
            for p in b.members:
                if not (math.isfinite(p.reserve) and math.isfinite(p.health)):
                    bad.append(f"person {p.id} NaN on day {s.day}")
        H = s.herds
        if (H.n < 0).any():
            bad.append(f"negative herd count on day {s.day}")
        if not (np.isfinite(H.S).all() and (H.S >= 0).all() and (H.occ >= -1e-9).all()):
            bad.append(f"herd food or crowding bad on day {s.day}")
        if not ((H.cond >= 0).all() and (H.cond <= 1).all() and np.isfinite(H.x).all()):
            bad.append(f"herd condition or position bad on day {s.day}")
        if (np.abs(H.x) > H.HALF).any() or (np.abs(H.z) > H.HALF).any():
            bad.append(f"herd off the map on day {s.day}")
    return s, pop0, bad


def test_no_nan_and_food_never_negative(ran):
    s, _, bad = ran
    assert not bad, bad[:5]


def test_population_never_from_nothing(ran):
    s, pop0, _ = ran
    assert s.population() == pop0 + s.stats["births"] - sum(s.deaths.values())


def test_placement_is_bounded_and_spaced():
    s = Sim(seed=1, world=_quiet_map(1), cfg=dict(bands=500), mode="legacy-diagnostic")
    R = s.cfg["radius_cells"]
    assert 0 < len(s.bands) < 500
    for i, a in enumerate(s.bands):
        assert s.world.habitable[a.r, a.c]
        for o in s.bands[i + 1:]:
            assert math.hypot(a.r - o.r, a.c - o.c) > 2 * R
        assert 20 <= len(a.members) <= 40


def test_run_length_does_not_change_the_past():
    _, a = run(seed=9, years=1, size=SIZE, quiet=True, export_files=False, mode="legacy-diagnostic")
    _, b = run(seed=9, years=2, size=SIZE, quiet=True, export_files=False, mode="legacy-diagnostic")
    assert a[0] == b[0]
    assert a[0]["herd"]["killed"] > 0           # people hunted real herds (moose, seed 9)


def test_herd_animals_all_accounted_for(ran):
    """Every animal now = start + born - natural deaths - killed by predators - starved - killed by people."""
    s, _, _ = ran
    H = s.herds
    start = sum(H.start_animals.values())
    now = int(H.n.sum())
    assert now == (start + int(H.born.sum()) - int(H.died.sum()) - int(H.preyed.sum()) - int(H.starved.sum())
                   - int(H.killed.sum()))


@pytest.fixture(scope="module")
def herds9():
    """Herds alone (no people) on seed 9 (cold winters, birth season), test size."""
    m = _quiet_map(9)
    R = Streams(9)
    sd = int(R.np("start_day").integers(0, YEAR))
    return m, R, sd


def test_calves_only_from_adult_females(herds9):
    """A year of monthly life (deaths, births, growing up) on every herd: with only adult males left (no
    females, and no young that could grow into females) there is not one calf; with the herds as they are,
    calves born in a month never pass twice the adult females present after growing up, and no count goes
    below zero."""
    m, R, sd = herds9
    H = HM.Herds(m, R, sd)
    spi = H.sp_info
    for females in (False, True):
        n = H.n.copy()
        if not females:
            n[:, :3] = 0
        born = np.zeros(len(spi.names), np.int64)
        died = np.zeros(len(spi.names), np.int64)
        preyed = np.zeros(len(spi.names), np.int64)
        last = np.full(len(n), sd - YEAR, np.int64)
        for mth in range(12):
            af_max = n[:, 2] + n[:, 1]                 # adult females after yearlings grow up, at most
            calves = n[:, 0].copy()
            b0 = born.copy()
            HM._life(7 + mth, sd + 31 * mth, mth, n, H.sp, H.cond, H.blk, last, born, died, preyed,
                     spi.surv ** (1.0 / 12.0), 1.0 - (1.0 - spi.pred) ** (1.0 / 12.0), spi.births, spi.seasonal,
                     H.birth_month, YEAR - 60)
            assert (n >= 0).all()
            assert (born - b0).sum() <= 2 * af_max.sum()
            assert (n[:, 0] <= calves + 2 * af_max).all()
        if females:
            assert born.sum() > 0
        else:
            assert born.sum() == 0


def test_strike_kills_real_animals_and_raises_vigilance(herds9):
    m, R, sd = herds9
    H = HM.Herds(m, Streams(9), sd)
    h = int(np.argmax(H.n[:, 1:].sum(1)))
    before = int(H.n[h].sum())
    v0 = H.vigilance(h)
    meat, sp = H.strike(h, 1.0, Streams(1).hunt_big)
    assert sp == H.sp_info.names[H.sp[h]] and meat == H.sp_info.meat_pd[H.sp[h]] > 0
    assert int(H.n[h].sum()) == before - 1     # exactly the animal killed
    assert H.killed.sum() == 1
    assert H.vigilance(h) > v0                 # the herd now watches more
    assert H.vigilance(h) <= SL.get("herd.vigilance_hunted") + 1e-9
    assert H.alert[h]                          # and flees at its next step (tomorrow)
    assert (H.n >= 0).all()


def test_overhunting_empties_a_small_area(herds9):
    """Hunt every herd inside a small area every day with a sure kill: its grown animals run out (herds that
    walk in are killed too), and every kill took one real animal."""
    m, R, sd = herds9
    H = HM.Herds(m, Streams(9), sd)
    cx, cz = float(np.median(H.x)), float(np.median(H.z))
    radius = 3000.0
    rnd = Streams(9).hunt_big

    def grown_in_area():
        idx = H.near(cx, cz, radius)
        return int(H.n[idx, 1:].sum()) if len(idx) else 0

    start_total = int(H.n.sum())
    g0 = grown_in_area()
    assert g0 > 0
    kills = 0
    for d in range(sd, sd + 120):
        H.day(d)
        for h in H.near(cx, cz, radius).tolist():
            while H.n[h, 1:].sum() > 0:
                before = int(H.n[h].sum())
                meat, _ = H.strike(h, 1.0, rnd)
                assert meat > 0 and int(H.n[h].sum()) == before - 1
                kills += 1
    H.day(sd + 120)
    assert grown_in_area() == 0
    assert kills == int(H.killed.sum()) >= g0
    assert int(H.n.sum()) == (start_total + int(H.born.sum()) - int(H.died.sum()) - int(H.preyed.sum())
                              - int(H.starved.sum()) - kills)


def test_weekly_herd_steps_match_daily():
    """The herd time step (sim_ledger herd.step_days) is a computing choice: herd totals after two years with
    weekly steps match daily steps (seed 1, about 120,000 animals, no people) within 3%."""
    m = _quiet_map(1)
    out = {}
    keep = SL.L["herd.step_days"]
    try:
        for k in (1, keep.value):
            SL.L["herd.step_days"] = SL.Entry(k, keep.units, keep.tag, keep.source)
            R = Streams(1)
            sd = int(R.np("start_day").integers(0, YEAR))
            H = HM.Herds(m, R, sd)
            for d in range(sd, sd + 2 * YEAR):
                H.day(d)
            out[k] = int(H.n.sum())
    finally:
        SL.L["herd.step_days"] = keep
    a, b = out[1], out[keep.value]
    assert abs(a - b) / a < 0.03, out


def test_predation_switch_and_loners(herds9):
    """Predation is a background rate that the ledger switch turns off; loners live as local populations
    (one per home range) that never join or split; woodland caribou no longer starve out in the first winter."""
    m, R, sd = herds9
    H = HM.Herds(m, Streams(9), sd)
    spi = H.sp_info
    mo = spi.names.index("moose")
    assert spi.local[mo] and (spi.pred[mo] > 0).all()
    wc = spi.names.index("woodland_caribou")
    start_wc = int(H.n[H.sp == wc].sum())
    for d in range(sd, sd + YEAR):
        H.day(d)
    assert H.preyed.sum() > 0
    assert int(H.n[H.sp == wc].sum()) > start_wc // 2       # was 58 -> 1 (one block fed a 90-animal herd)
    keep = SL.L["herd.predation_on"]
    try:
        SL.L["herd.predation_on"] = SL.Entry(False, keep.units, keep.tag, keep.source)
        H2 = HM.Herds(m, Streams(9), sd)
        for d in range(sd, sd + 62):
            H2.day(d)
        assert H2.preyed.sum() == 0 and (H2.sp_info.pred == 0).all()
    finally:
        SL.L["herd.predation_on"] = keep
