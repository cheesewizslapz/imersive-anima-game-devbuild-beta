"""Conservation, depletion, density response and seed isolation for shared hunting."""
from collections import defaultdict
from types import SimpleNamespace

import numpy as np
import pytest

import hunting
import sim_ledger as SL
from sim import Sim
from sim_rng import Streams


def test_returns_vanish_with_prey_and_saturate_with_density():
    density = hunting.reference_biomass()
    assert 700 < density < 900       # independently summed published stock/mass rows
    values = [hunting.expected_return(density * ratio, 1) for ratio in (0, .01, 1, 100, 1e9)]
    assert values[0] == 0 and np.all(np.diff(values) > 0)
    ceiling = SL.get("hunt.handling_kcal_h") * SL.get("hunt.work_hours") / SL.get("kcal_per_person_day")
    assert values[-1] < ceiling
    assert hunting.expected_return(density, 1, 0) == 0
    assert hunting.expected_return(density, 1, .5) == pytest.approx(values[2] / 2)
    assert hunting.expected_return(density * 4, 4) == pytest.approx(values[2])


@pytest.mark.parametrize("args", [(float('nan'), 1), (1, 0), (-1, 1), (1, 1, -1)])
def test_bad_hunting_inputs_fail(args):
    with pytest.raises(ValueError):
        hunting.expected_return(*args)


class Prey:
    def __init__(self, n):
        self.n = np.array([n], dtype=np.int64)
        self.sp = np.array([0])
        self.x = self.z = np.array([0.])
        self.sp_info = SimpleNamespace(mass=np.array([40.]), meat_pd=np.array([4.]))
        self.killed = 0

    def grown(self, idx):
        return self.n[idx].copy()

    def approach(self, idx):
        return np.ones(len(idx))

    def strike(self, h, chance, rnd):
        assert chance == 1 and self.n[h] > 0
        self.n[h] -= 1
        self.killed += 1
        return 4., "prey"


def scene(seed=4, grown=6, small=1.):
    s = Sim.__new__(Sim)
    s.R, s.stats, s.herds = Streams(seed), defaultdict(int), Prey(grown)
    s.world = SimpleNamespace(game=np.array([[small]], np.float32),
                             game_item_pd=np.array([[.25]], np.float32), cell_of=lambda x, z: (0, 0))
    deposited = []
    s._deposit = lambda p, b, kind, amount: deposited.append(amount)
    s._remember_herds = lambda b, idx: None
    p = SimpleNamespace(know={"spear"}, cell=None, rep=0.)
    b = SimpleNamespace(common=defaultdict(float), kills=defaultdict(int))
    ctx = dict(herds=np.array([0]), rr=np.array([0]), cc=np.array([0]), hunt_area_km2=.01)
    return s, p, b, ctx, deposited


def test_hunters_cannot_duplicate_or_create_meat():
    s, p, b, ctx, deposited = scene()
    start = 4 * int(s.herds.n.sum()) + float(s.world.game.sum())
    for _ in range(100):
        s._hunt_day(p, b, ctx, 1.)
    remaining = 4 * int(s.herds.n.sum()) + float(s.world.game.sum())
    assert sum(deposited) == pytest.approx(start - remaining)
    assert s.stats["big_kills"] == s.herds.killed == 6
    assert s.stats["small_kills"] == 4
    assert remaining == 0
    assert s._hunt_day(p, b, ctx, 1.) == 0


def test_partial_small_animal_and_zero_effort_produce_no_food():
    s, p, b, ctx, deposited = scene(grown=0, small=.1)
    assert s._hunt_day(p, b, ctx, 1.) == 0
    assert not deposited and s.world.game[0, 0] == np.float32(.1)
    s, p, b, ctx, deposited = scene()
    before = s.herds.n.copy(), s.world.game.copy()
    assert s._hunt_day(p, b, ctx, 0.) == 0
    assert np.array_equal(s.herds.n, before[0]) and np.array_equal(s.world.game, before[1])


def test_thinly_distributed_stock_remains_huntable():
    s, p, b, ctx, deposited = scene(grown=0, small=.1)
    s.world.game = np.full((1, 10), .1, np.float32)
    s.world.game_item_pd = np.full((1, 10), .25, np.float32)
    ctx.update(rr=np.zeros(10, np.int64), cc=np.arange(10))
    before = float(s.world.game.astype(np.float64).sum())
    for _ in range(100):
        s._hunt_day(p, b, ctx, 1.)
    assert s.stats["small_kills"] == 4
    assert sum(deposited) == pytest.approx(before - s.world.game.astype(np.float64).sum())


def test_catch_stream_repeats_and_leaves_other_purposes_alone():
    sequences = []
    for _ in range(2):
        s, p, b, ctx, _ = scene(grown=1000, small=1000.)
        sequences.append([s._hunt_day(p, b, ctx, 1.) for _ in range(30)])
        assert s.R.birth.random() == Streams(4).birth.random()
    assert sequences[0] == sequences[1]
    assert len(set(sequences[0])) > 1


def test_small_and_large_game_share_the_same_daily_budget():
    s, p, b, ctx, _ = scene(grown=10000, small=40000.)
    initial = s.world.game.copy()
    amounts = []
    for _ in range(4000):
        s.herds.n[:] = 10000
        s.world.game[:] = initial
        amounts.append(s._hunt_day(p, b, ctx, 1.))
    biomass = 10000 * 40 + 40000 * SL.get("kcal_per_person_day") / SL.get("game.kcal_per_kg_live")
    expected = hunting.expected_return(biomass, ctx["hunt_area_km2"])
    assert abs(np.mean(amounts) - expected) < 5 * np.std(amounts) / np.sqrt(len(amounts))
    assert s.stats["big_kills"] > 0 and s.stats["small_kills"] > 0
