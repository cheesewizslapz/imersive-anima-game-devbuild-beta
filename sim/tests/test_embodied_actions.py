"""Physical integration using synthetic profiles; no human-choice claims."""
from types import SimpleNamespace
import pickle

import numpy as np
import pytest

from embodied_actions import CollectionRate, DAY_SECONDS, EmbodiedSession, LandStock, Material
from simulation_mode import NATURE


def scene(quantity=10., start_day=0, dtype=np.float64):
    nature = SimpleNamespace(mode=NATURE, day=start_day, people={}, bands=[], travellers=[], N=2,
                             world=SimpleNamespace(forage=np.array([[quantity, 0.], [0., 0.]], dtype=dtype)))
    def step():
        nature.day += 1
    nature.step = step
    world = EmbodiedSession(nature)
    material = Material("test-plants", "test-unit", 1., "synthetic-material-fixture")
    source = world.bind_source("patch", "forage", (0, 0), material)
    return world, source


def person(world, pid=1, capacity=100., cell=(0, 0)):
    return world.register(pid, cell, carrying_capacity_kg=capacity, body_source_ref="synthetic-body-fixture")


def collect(world, pid=1, duration=5., rate=1., choice="choice-1"):
    world.start_collection(pid, "patch", duration_seconds=duration,
                           rate=CollectionRate(rate, "synthetic-collection-fixture"), choice_ref=choice)


def test_selected_work_removes_actual_stock_and_records_only_actual_yield():
    world, source = scene()
    actor = person(world)
    assert actor.inventory == {}
    collect(world)
    assert world.advance_to(100) == 5
    assert source.quantity == actor.inventory["test-plants"] == 5
    assert world.jobs == {} and actor.actions.clock.action is None
    assert world.outcomes[0]["amount"] == 5
    # Physical audit events do not automatically become observations or skills.
    assert {e.kind for e in actor.actions.experiences.records} == {"performed-action", "physical-outcome"}


def test_interrupt_abandon_and_resume_neither_refund_nor_award_unperformed_work():
    world, source = scene()
    actor = person(world)
    collect(world, duration=10)
    world.advance_to(2)
    world.pause(1)
    world.advance_to(100)
    assert actor.inventory["test-plants"] == 2 and source.quantity == 8
    world.resume(1)
    world.advance_to(103)
    assert actor.inventory["test-plants"] == 5
    assert world.abandon(1)[1] == 5
    world.advance_to(1000)
    assert source.quantity == 5


@pytest.mark.parametrize("order", [(1, 2), (2, 1)])
def test_simultaneous_competition_is_conserved_and_has_no_first_actor_advantage(order):
    world, source = scene(quantity=8)
    for pid in order:
        person(world, pid)
        collect(world, pid, duration=10, rate=1 if pid == 1 else 3, choice=f"choice-{pid}")
    assert world.advance_to(100) == 2  # source depleted at the combined physical rate
    assert source.quantity == 0
    assert world.people[1].inventory["test-plants"] == 2
    assert world.people[2].inventory["test-plants"] == 6
    world.advance_to(100)
    assert sum(p.inventory["test-plants"] for p in world.people.values()) == 8


def test_full_load_is_a_physical_event_not_a_daily_work_allowance():
    world, source = scene()
    actor = person(world, capacity=2)
    collect(world, duration=10)
    assert world.advance_to(100) == 2
    assert actor.load_kg == 2 and source.quantity == 8
    assert actor.actions.clock.action is not None
    # Continuing the selected attempt is possible; it cannot overfill the load.
    assert world.advance_to(100) == 10
    assert actor.load_kg == 2 and source.quantity == 8
    assert sum(e.content["performed_seconds"] for e in actor.actions.experiences.records
               if e.kind == "performed-action") == 10


def test_work_crosses_midnight_and_nature_ticks_without_resetting_work():
    world, source = scene()
    actor = person(world)
    world.advance_to(DAY_SECONDS - 2)
    collect(world, duration=5)
    assert world.advance_to(2 * DAY_SECONDS) == DAY_SECONDS + 3
    assert world.nature.day == 1
    assert actor.inventory["test-plants"] == source.quantity == 5
    assert sum(o["amount"] for o in world.outcomes) == 5


def test_other_people_do_not_inherit_collection_information_or_materials():
    world, _ = scene()
    first, second = person(world), person(world, 2)
    collect(world)
    world.advance_to(5)
    assert second.inventory == {} and second.actions.experiences.records == ()
    assert first.inventory["test-plants"] == 5


def test_cannot_collect_remotely_or_charge_no_elapsed_work():
    world, source = scene()
    actor = person(world, cell=(1, 1))
    with pytest.raises(ValueError, match="actual presence"):
        collect(world)
    assert actor.actions.clock.action is None and source.quantity == 10
    actor.cell = (0, 0)  # fixture setup, not a claim that travel is implemented
    collect(world)
    world.advance_to(0)
    assert source.quantity == 10 and actor.inventory == {}


def test_duplicate_source_binding_cannot_double_count_an_array_cell():
    world, source = scene()
    with pytest.raises(ValueError, match="bound twice"):
        world.bind_source("duplicate", "forage", (0, 0), source.material)
    with pytest.raises(ValueError, match="Animals"):
        world.bind_source("animal", "game", (0, 0), source.material)


def test_float32_rounding_cannot_create_material_for_a_subprecision_removal():
    world, source = scene(quantity=1e8, dtype=np.float32)
    actor = person(world)
    collect(world, duration=1)
    world.advance_to(1)
    assert source.quantity == 1e8
    assert actor.inventory["test-plants"] == 0
    assert source.debit(5) <= 5
    assert source.quantity >= 1e8 - 5


def test_partitioning_observation_horizons_preserves_physical_results():
    results = []
    for horizons in ([10.], [1., 3., 7., 10.]):
        world, source = scene(quantity=100)
        actor = person(world)
        collect(world, duration=10, rate=.3)
        for target in horizons:
            world.advance_to(target)
        results.append((source.quantity, actor.inventory["test-plants"], world.now_seconds))
    assert results[0] == pytest.approx(results[1])


def test_action_abandoned_before_work_still_has_a_selection_record():
    world, source = scene()
    actor = person(world)
    collect(world)
    world.abandon(1)
    selected = actor.actions.selections[0]
    assert selected.action.key == "collect" and selected.at_seconds == 0
    assert actor.actions.experiences.records == ()
    assert source.quantity == 10 and actor.inventory == {}


def test_fractional_action_on_nonzero_calendar_does_not_stall_at_completion():
    world, source = scene(start_day=22)
    actor = person(world)
    collect(world, duration=.3)
    target = world.now_seconds + .3
    assert world.advance_to(target) == target
    assert actor.actions.clock.action is None
    assert actor.inventory["test-plants"] == pytest.approx(.3)


def test_external_nature_advance_is_rejected_before_work_or_materials_change():
    world, source = scene()
    actor = person(world)
    collect(world)
    world.nature.step()
    with pytest.raises(RuntimeError, match="outside the shared"):
        world.advance_to(5)
    assert actor.inventory == {} and source.quantity == 10
    assert actor.actions.clock.now_seconds == 0


def test_connection_uses_the_real_generated_land_and_herds_without_old_people_dispatch():
    from sim import Sim
    from test_sim import _quiet_map
    nature = Sim(seed=9, world=_quiet_map(9), mode=NATURE)
    world = EmbodiedSession(nature)
    # A synthetic physical profile exercises real source removal; not empirical yield validation.
    r, c = np.unravel_index(np.argmax(nature.world.forage), nature.world.forage.shape)
    original = float(nature.world.forage[r, c])
    assert original > 0
    actor = world.register(1, (r, c), carrying_capacity_kg=original * 2, body_source_ref="synthetic-fixture")
    source = world.bind_source("actual-land-patch", "forage", (r, c), Material("food-unit", "person-day", 1., "synthetic-mass-conversion"))
    world.start_collection(1, "actual-land-patch", duration_seconds=2,
                           rate=CollectionRate(original / 4, "synthetic-test-rate"), choice_ref="fixture-choice")
    world.advance_to(world.now_seconds + 2)
    assert original - source.quantity == pytest.approx(actor.inventory["food-unit"])
    assert nature.people == {} and nature.bands == []
    assert world.people[1].actions.clock.action is None


def test_saved_partial_action_resumes_without_duplicate_materials_or_lost_evidence():
    from sim import Sim
    from test_sim import _quiet_map
    nature = Sim(seed=9, world=_quiet_map(9), mode=NATURE)
    world = EmbodiedSession(nature)
    cell = tuple(int(v) for v in np.unravel_index(np.argmax(nature.world.forage), nature.world.forage.shape))
    person = world.register(1, cell, carrying_capacity_kg=1000., body_source_ref="synthetic-fixture")
    material = Material("food-unit", "person-day", 1., "synthetic-fixture")
    world.bind_source("patch", "forage", cell, material)
    person.actions.experiences.observe(recipient=1, reference="fixture-past-experience", at=world.now_seconds,
                                       source_ref="fixture-observation", source_at=world.now_seconds, content={"seen": "plant material"})
    world.start_collection(1, "patch", duration_seconds=1.3,
                           rate=CollectionRate(.01, "synthetic-test-rate"), choice_ref="fixture-choice",
                           basis=("fixture-past-experience",))
    world.advance_to(world.now_seconds + .4)
    world.pause(1)
    checkpoint = pickle.dumps(world)
    restored = pickle.loads(checkpoint)
    assert restored.sources["patch"].world is restored.nature.world
    target = world.now_seconds + 10
    for session in (world, restored):
        session.advance_to(target)  # paused time cannot create work on either branch
        session.resume(1)
        session.advance_to(target + 1)
    assert restored.now_seconds == world.now_seconds
    assert restored.sources["patch"].quantity == world.sources["patch"].quantity
    assert restored.people[1].inventory == world.people[1].inventory
    assert restored.people[1].actions.experiences.records == world.people[1].actions.experiences.records
    assert restored.people[1].actions.selections == world.people[1].actions.selections
    assert restored.outcomes == world.outcomes
