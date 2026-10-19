"""Resource conservation and observation boundaries, not preferred outcomes."""
from collections import defaultdict
from types import SimpleNamespace

import numpy as np
import pytest

from sim import Band, Person, Sim
from sim_rng import Streams


def person(pid, band):
    return Person(pid, f"Person {pid}", "F", 30, band,
                  np.array([.5, 1., 0., .5, .5]), np.ones(2), 0)


def bare_sim():
    sim = Sim.__new__(Sim)
    sim.day = 100
    sim.R = Streams(27)
    sim.stats = defaultdict(int)
    sim.people = {}
    sim._event = lambda *args: None
    return sim


@pytest.mark.parametrize("fresh,preserved", [(100., 0.), (0., 100.), (35., 65.)])
def test_repeated_gifts_conserve_each_food_and_donor_reserve(fresh, preserved):
    sim = bare_sim()
    band = Band(0, "Camp", 0, 0, 0)
    households = {i: [person(i, band)] for i in range(1, 6)}
    band.hstore[1].update(fresh=fresh, pres=preserved)
    sim.R = SimpleNamespace(share=SimpleNamespace(choice=lambda xs: xs[0], random=lambda: 0.))
    hungry = [(i, households[i], 20.) for i in range(2, 6)]
    sim._need_and_surplus(band, households, hungry, {})
    assert sum(st["fresh"] for st in band.hstore.values()) == pytest.approx(fresh)
    assert sum(st["pres"] for st in band.hstore.values()) == pytest.approx(preserved)
    assert sum(band.hstore[1].values()) >= 10.
    assert all(v >= 0 for st in band.hstore.values() for v in st.values())
    assert all(sum(band.hstore[i].values()) > 0 for i in range(2, 6))


def test_split_only_transfers_existing_supplies():
    sim = bare_sim()
    band = Band(0, "Camp", 0, 0, 0)
    band.members = [person(i, band) for i in range(1, 101)]
    sim.people = {p.id: p for p in band.members}
    sim.bands = [band]
    sim.cfg = {"radius_cells": 1}
    band.leader = 100
    founder = band.members[0]
    founder.rep = 10
    founder.kids = list(range(2, 14))
    band.sites[(20, 20)] = 1
    band.common.update(fresh=23., pres=49., hides=8., wood=31., pots=7., clothes=26.)
    for p in band.members:
        band.hstore[p.id].update(fresh=2., pres=3.)
    original_common = band.common.copy()
    sim.R.social = SimpleNamespace(random=lambda: 0., randint=lambda a, b: a)
    sim._consider_split(band)
    assert len(sim.bands) == 2
    assert sum(len(b.members) for b in sim.bands) == 100
    assert len({p.id for b in sim.bands for p in b.members}) == 100
    for key, value in original_common.items():
        assert sum(b.common[key] for b in sim.bands) == pytest.approx(value)
    for key, value in (("fresh", 200.), ("pres", 300.)):
        assert sum(st[key] for b in sim.bands for st in b.hstore.values()) == pytest.approx(value)


@pytest.mark.parametrize("hidden_remote_score", [0., 10000.])
def test_move_uses_observed_report_even_when_remote_truth_changes(hidden_remote_score):
    sim = bare_sim()
    sim.CELL = 1000
    band = Band(0, "Camp", 0, 0, 0)
    lead = person(1, band)
    band.members = [lead]
    band.leader = 1
    sim.people = {1: lead}
    band.sites = {(20, 0): 100., (0, 20): 10.}
    observed_calls = []

    def score(r, c, b):
        observed_calls.append((r, c))
        return 1. if (r, c) == (0, 0) else hidden_remote_score

    sim._site_score = score
    sim._consider_move(band, {"winter": False, "stock": 10})
    assert observed_calls == [(0, 0)]
    assert band.dest == (20, 0)
    assert band.sites == {(0, 20): 10.}
