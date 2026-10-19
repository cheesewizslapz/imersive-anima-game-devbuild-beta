# Legacy diagnostic tests: verify historical mechanics, not user approval.
"""Same-day costs and no work without time; no population targets."""
from types import SimpleNamespace

import numpy as np
import pytest

from action_time import DayTime
from sim import Person
from test_foraging_learning import scene


def child(pid, b, mother=None):
    return Person(pid, "Child", "F", 1, b, np.full(5, .5), np.ones(2), 100, mother=mother)


def test_account_rejects_overspending_and_invalid_time():
    budget = DayTime(100)
    budget.spend("travel", .4)
    for amount in (.7, -1., float("nan"), float("inf")):
        with pytest.raises(ValueError):
            budget.spend("work", amount)
    assert budget.remaining == pytest.approx(.6)


def test_drinking_uses_today_and_no_cost_carries_to_tomorrow():
    s, b, p, ctx = scene()
    b.water_mode = "fetch"
    s.world.dist_fresh[:] = 8000.  # half of the provisional walking-day
    s.world.forage[:] = 100.
    s._drink(b, ctx)
    s._work(p, b, ctx)
    first = p.mem.foraging[-1]
    assert first.plan.collect_fraction == pytest.approx(.1)  # .5 water + .4 gathering travel
    assert sum(v for _, v in p.time.entries) == pytest.approx(1.)
    s.day += 1
    ctx = dict(ctx)
    ctx.pop("water_done")
    s.world.dist_fresh[:] = 0.
    s._drink(b, ctx)
    s._work(p, b, ctx)
    assert p.mem.foraging[-1].plan.collect_fraction == pytest.approx(.6)
    assert p.wcost == 0


def test_paid_carrier_capacity_is_reused_but_extra_trip_is_charged():
    s, b, p, ctx = scene()
    b.water_mode = "fetch"
    s.world.dist_fresh[:] = 8000.
    p.task = "water"
    b.members += [child(i, b) for i in range(2, 12)]
    s._drink(b, ctx)
    assert p.wcost == pytest.approx(1.)  # own trip carrying 11 L plus one more 11 L
    assert len(ctx["water_deliveries"]) == 8  # eight complete 2.5-L needs
    assert sum(q.thirst == 0 for q in b.members[1:]) == 8
    assert sum(q.thirst == 1 for q in b.members[1:]) == 2
    assert p.soul["hauling"] == pytest.approx(1.)
    s._work(p, b, ctx)
    s._drink(b, ctx)  # phase cannot be executed twice with the same context
    assert p.soul["hauling"] == pytest.approx(1.)
    assert len(ctx["water_deliveries"]) == 8


def test_kin_carries_on_paid_personal_trip_without_fractional_extra_journey():
    s, b, p, ctx = scene()
    b.water_mode = "fetch"
    s.world.dist_fresh[:] = 8000.
    b.members += [child(2, b, mother=p.id)]
    s._drink(b, ctx)
    assert p.wcost == pytest.approx(.5)
    assert ctx["water_deliveries"] == [(1, 2, 2.5)]
    assert b.members[1].thirst == 0


def test_unreachable_water_does_not_quench_thirst_or_create_a_delivery():
    s, b, p, ctx = scene()
    b.water_mode = "fetch"
    s.world.dist_fresh[:] = 17000.
    p.task = "water"
    b.members.append(child(2, b, mother=p.id))
    s._drink(b, ctx)
    assert p.thirst == b.members[1].thirst == 1
    assert not ctx["water_deliveries"]
    assert not p.time.entries


def test_recipient_cannot_be_reused_as_a_carrier_without_a_trip():
    s, b, p, ctx = scene()
    b.water_mode = "fetch"
    s.world.dist_fresh[:] = 8000.
    dependent = child(2, b, mother=1)
    dependent.age, dependent.health = 30, .05
    grandchild = child(3, b, mother=2)
    b.members += [dependent, grandchild]
    s._drink(b, ctx)
    assert dependent.thirst == 0
    assert grandchild.thirst == 1
    assert ctx["water_deliveries"] == [(1, 2, 2.5)]
    assert not dependent.time.entries


@pytest.mark.parametrize("task", ["forage", "hunt", "fish", "wood", "preserve", "build", "craft", "farm", "heal", "teach", "scout"])
def test_exhausted_day_cannot_produce_work_or_practice(task):
    s, b, p, ctx = scene()
    p.task = task
    p.time.spend("water_trip", 1.)
    b.common.update(fresh=100., hides=20., wood=100.)
    p.know.update(pottery=1., sewing=1.)
    before = b.common.copy()
    s._work(p, b, ctx)
    assert b.common == before
    assert not b.fields and b.huts == 0
    assert not p.soul and not p.mem.foraging


def test_repeated_work_call_cannot_spend_the_day_twice():
    s, b, p, ctx = scene()
    s.world.forage[:] = 100.
    s._work(p, b, ctx)
    stored = b.common.copy()
    practice = dict(p.soul)
    s._work(p, b, ctx)
    assert b.common == stored and dict(p.soul) == practice
    assert len(p.mem.foraging) == 1


def test_band_day_orders_choices_then_drinking_then_work():
    s, b, p, ctx = scene()
    s.day = 101  # avoid periodic politics
    s.rain = 0.
    s.world.season = lambda *a: 0
    s.world.temperature = lambda *a: 20.
    s.world.is_winter = lambda *a: False
    s._catch = lambda b: (ctx["rr"], ctx["cc"])
    s._water_mode = lambda b: "fetch"
    s._herds_in_view = lambda b: ([], 0.)
    s.herds = SimpleNamespace()
    s._night_risk = lambda *a: 0.
    order = []
    s._decide = lambda *a: order.append("choose")
    s._drink = lambda *a: order.append("drink")
    s._work = lambda *a: order.append("work")
    s._consume = lambda *a: order.append("consume")
    s._sickness = s._discover_and_learn = s._lifecycle = lambda *a: None
    p.next_think = 0
    s._band_day(b, 101)
    assert order == ["choose", "drink", "work", "consume"]


def test_an_assigned_healer_without_time_does_not_provide_care():
    outcomes = []
    for paid_care in (False, True):
        s, b, p, ctx = scene()
        p.task, p.immune = "heal", 1000
        p.know["herbs"] = 1.
        patient = child(2, b)
        patient.age, patient.sick, patient.sick_t, patient.sick_len = 30, .5, 4, 10
        b.members.append(patient)
        ctx["sick"], ctx["n"] = 1, 2
        p.time.spend("heal" if paid_care else "water_trip", 1.)
        s.R.sickness = SimpleNamespace(random=lambda: .005)
        s._outbreak_response = lambda *a: None
        s._sickness(b, ctx)
        outcomes.append(patient.health)
    assert outcomes[0] == -1
    assert outcomes[1] > 0
