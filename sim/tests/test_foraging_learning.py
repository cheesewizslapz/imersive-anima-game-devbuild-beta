# Legacy diagnostic tests: verify historical mechanics, not user approval.
"""Information boundaries, paid attempts, personal learning and repeatability.

No test requires a preferred population, diet, invention or historical result.
"""
from collections import defaultdict
from dataclasses import asdict
from types import SimpleNamespace

import numpy as np
import pytest

from foraging import ForageExperience, ForagePlan, plan_trip
from action_time import DayTime
from sim import Band, Person, Sim
from sim_rng import Streams


def scene(seed=27):
    s = Sim.__new__(Sim)
    s.day, s.CELL, s.N = 100, 1000., 21
    s.R = Streams(seed)
    s.cfg = {"think_every": 7}
    s.world = SimpleNamespace(**{name: np.zeros((21, 21)) for name in
                               ("forage", "game", "fish", "wood", "dist_fresh")})
    b = Band(0, "Camp", 10, 10, 0)
    p = Person(1, "Gatherer", "F", 30, b, np.array([.5, .5, .5, 0., .5]), np.ones(2), 0)
    p.task, p.next_think = "forage", 107
    p.time = DayTime(s.day)
    b.members = [p]
    s.people = {1: p}
    ctx = dict(rr=np.array([10, 10]), cc=np.array([14, 6]),
               n=1, season=0, stock=0., pres=0., winter=False, temp=20., sick=0,
               hunt_E=0., night_risk=0., load=defaultdict(int),
               avail={"forage": 0., "game": 0., "fish": 0., "wood": 0.})
    return s, b, p, ctx


def remember(p, cell, rate, day=90):
    plan = ForagePlan(day, (10, 10), cell, "prior visit", None, 0., .4, .6)
    p.mem.foraging.append(ForageExperience(plan, rate * .6))


def test_unseen_food_cannot_change_task_or_destination_but_visit_changes_belief():
    runs = []
    for stock in (0., 1000.):
        s, b, p, ctx = scene()
        remember(p, (10, 14), 3.)
        remember(p, (10, 6), 1.5)
        s.world.forage[10, 14] = stock
        ctx["avail"]["forage"] = stock
        s._decide(p, b, ctx)
        choice = (p.task, p.forage_plan)
        s._work(p, b, ctx)
        runs.append((choice, p.mem.foraging[-1]))
    assert runs[0][0] == runs[1][0]
    assert runs[0][0][0] == "forage"
    assert runs[0][1].food == 0
    assert runs[1][1].food > 0


def test_failed_visit_costs_time_and_changes_next_choice_without_teaching_neighbor():
    s, b, p, ctx = scene()
    remember(p, (10, 14), 3.)
    remember(p, (10, 6), 1.5)
    neighbor = Person(2, "Neighbor", "M", 30, b, p.temper.copy(), p.drive.copy(), 0)
    s._work(p, b, ctx)
    attempt = p.mem.foraging[-1]
    assert attempt.plan.cell == (10, 14)
    assert attempt.food == 0
    assert attempt.plan.travel_fraction == pytest.approx(.4)
    assert attempt.plan.collect_fraction == pytest.approx(.6)
    assert p.soul["gathering"] == pytest.approx(.6)
    assert p.next_think == 101
    assert not neighbor.mem.foraging
    assert not neighbor.mem.events
    s.day += 1
    next_trip = s._plan_forage(p, b, ctx)
    assert next_trip.cell == (10, 6)
    assert next_trip.remembered_day == 90
    assert p.mem.about("empty_forage")[-1][4] == (10, 14)


@pytest.mark.parametrize("water_time", [0., .5, 1., 2.])
def test_output_time_and_practice_are_bounded_by_available_work(water_time):
    s, b, p, ctx = scene()
    p.time.spend("water_trip", min(1., water_time))
    s.world.forage[:] = 100.
    capacity = s._forage_capacity(p)
    before = s.world.forage.sum()
    s._work(p, b, ctx)
    stored = b.common["fresh"] + sum(h["fresh"] for h in b.hstore.values())
    assert before - s.world.forage.sum() == pytest.approx(stored)
    if water_time >= 1:
        assert not p.mem.foraging
        assert not p.soul
        assert stored == 0
    else:
        attempt = p.mem.foraging[-1]
        plan = attempt.plan
        assert water_time + plan.travel_fraction + plan.collect_fraction == pytest.approx(1.)
        assert attempt.food == pytest.approx(capacity * plan.collect_fraction)
        assert p.soul["gathering"] == pytest.approx(plan.collect_fraction)
        assert stored == pytest.approx(attempt.food)


def test_plan_cannot_consult_world_and_changes_with_the_persons_own_experience():
    s, b, p, ctx = scene()
    # Deliberately no world available during planning.
    del s.world
    remember(p, (10, 14), 3.)
    remember(p, (10, 6), 1.)
    first = s._plan_forage(p, b, ctx)
    remember(p, (10, 14), 0., day=100)
    s.day += 1
    second = s._plan_forage(p, b, ctx)
    assert first.cell != second.cell


def test_new_person_explores_without_being_given_a_food_map_or_an_invention():
    s, b, p, ctx = scene()
    s._work(p, b, ctx)
    assert p.mem.foraging[-1].plan.reason == "try an unremembered patch"
    assert p.mem.foraging[-1].plan.remembered_day is None
    assert p.mem.foraging[-1].food == 0
    assert not p.know


def test_unreachable_or_empty_candidate_set_has_no_trip():
    for rr, cc in ((np.array([]), np.array([])), (np.array([10]), np.array([20]))):
        assert plan_trip([], day=0, camp=(0, 0), rr=rr, cc=cc, cell_m=1000.,
                         available=.2, capacity=3.4, travel_m_per_day=20000.,
                         curiosity=.5, rng=Streams(1).forage) is None


def test_seeded_experience_loop_replays_and_retains_only_bounded_personal_history():
    traces = []
    for _ in range(2):
        s, b, p, ctx = scene()
        p.temper[3] = .5
        s.world.forage[10, 14] = 30.
        for _ in range(40):
            s._work(p, b, ctx)
            s.day += 1
        assert len(p.mem.foraging) == 24
        traces.append(([asdict(e) for e in p.mem.foraging], dict(p.soul),
                       s.world.forage.tolist(), b.common, dict(b.hstore)))
    assert traces[0] == traces[1]
