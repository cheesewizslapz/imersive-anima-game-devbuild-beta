"""Physical initial stock/rates remain synthetic; no plant ecology or chooser claim."""
from dataclasses import FrozenInstanceError
from fractions import Fraction
import pickle

import pytest

from action_execution import ElapsedClockUnavailable
from embodied_actions import CollectionRate, EmbodiedSession, Material
from plant_matter import (InitialPlantPart, PlantMatter, PlantMatterUnavailable,
                          PlantPartIdentity, event_at)
from test_ground_motion import Nature
from test_load_sensation import receiver


def identity(part='fruit', preparation='raw'):
    return PlantPartIdentity('synthetic-taxon-not-inferred-from-food-record', part, preparation,
                             'synthetic-part-identity', 'Software fixture only, not identified real vegetation')


def material(key='fixture', *, part='fruit', composition=None):
    return Material(key, 'kg', 1., 'one kg per kg of the explicitly supplied part', composition, identity(part))


def initial(key='fruit', mass='7.25', *, item=None, cell=(2, 3)):
    return InitialPlantPart(key, cell, material() if item is None else item, mass,
                            'synthetic-initial-plant-stock', 'Fixture, not a field measurement or generated biome estimate')


def inventory(parts=None, *, world=None):
    return PlantMatter((initial(),) if parts is None else parts,
        world=Nature().world if world is None else world,
        source_ref='synthetic-world-initialization', applicability='Finite stock fixture; biological growth not supplied')


def scene(mass='7.25', capacity=100., *, item=None):
    nature = Nature()
    nature.world.plant_matter = inventory((initial(mass=mass, item=item),), world=nature.world)
    session = EmbodiedSession(nature)
    for person in (1, 2):
        session.register(person, (2, 3), carrying_capacity_kg=capacity, body_source_ref='synthetic-body')
    source = session.bind_plant_source('patch', 'fruit')
    return session, source


def collect(session, person=1, *, duration=3., rate=.3):
    session.start_collection(person, 'patch', duration_seconds=duration,
        rate=CollectionRate(rate, 'synthetic-conditional-collection-rate'), choice_ref=f'collect-{person}')


def test_actual_plant_kg_debit_not_conversion_of_the_old_food_energy_array():
    session, source = scene()
    legacy_before = session.nature.world.forage.copy()
    collect(session)
    session.advance_to(3.)
    carried = session.people[1].inventory['fixture']
    assert carried == Fraction(.3)*3
    assert source.quantity+carried == Fraction('7.25')
    assert (session.nature.world.forage == legacy_before).all()
    assert session.people[1].materials['fixture'].plant_part == identity()
    assert session.outcomes[-1]['exact_removed_units'] == str(carried)
    assert session.people[2].inventory == {} and session.people[2].actions.experiences.records == ()


def test_partition_checkpoint_and_pure_source_queries_preserve_exact_source_cargo_and_sensation():
    full, source = scene()
    full.attach_load_sense(1, receiver())
    full.load_senses[1].request_sample(duration_seconds=3., request_ref='feel-collection', max_load_kg=100., initial_load_kg=0.)
    collect(full)
    split = pickle.loads(pickle.dumps(full))
    full.advance_to(3.)
    for time in (.25, .5, 1., 1.25, 2., 2.5, 3.):
        before = pickle.dumps(split)
        split.nature.world.plant_matter.audit_state()
        split.sources['patch'].quantity
        assert pickle.dumps(split) == before
        split.advance_to(time)
    assert source.quantity == split.sources['patch'].quantity
    assert full.people[1].inventory == split.people[1].inventory
    assert full.load_senses[1].history[-1].content == split.load_senses[1].history[-1].content
    assert full.load_senses[1].history[-1].content['reading'] == float(Fraction(.3)*Fraction(3, 2))


def test_full_load_between_timestamps_stops_only_that_physical_flow_without_scaling_other_rates():
    session, source = scene(mass='2')
    session.advance_to(5.)
    session.people[1].carrying_capacity_kg = .1  # explicit fixture setup before selection
    collect(session, rate=.3)
    collect(session, person=2, rate=.7)
    end = session.advance_to(100.)
    assert end == event_at(5., Fraction(.1)/Fraction(.3))
    first = session.people[1].inventory['fixture']
    second = session.people[2].inventory['fixture']
    assert first == Fraction(.1)
    assert second == Fraction(.7)*(Fraction(end)-5)
    assert source.quantity+first+second == 2
    assert session.people[1].actions.clock.action is not None


@pytest.mark.parametrize('order', [(1, 2), (2, 1)])
def test_joint_depletion_is_exact_and_registration_order_has_no_first_actor_advantage(order):
    session, source = scene(mass='1')
    rates = {1: .3, 2: .7}
    for person in order:
        collect(session, person=person, rate=rates[person])
    session.advance_to(100.)
    total_rate = Fraction(.3)+Fraction(.7)
    assert source.quantity == 0
    assert session.people[1].inventory['fixture'] == Fraction(.3)/total_rate
    assert session.people[2].inventory['fixture'] == Fraction(.7)/total_rate
    session.advance_to(100.)
    assert sum(entry.inventory['fixture'] for entry in session.people.values()) == 1


def test_distinct_parts_can_share_a_cell_but_not_duplicate_a_physical_stock_or_material_identity():
    session, source = scene()
    with pytest.raises(ValueError, match='bound twice'):
        session.bind_plant_source('alias', 'fruit')
    nature = Nature()
    mixed = inventory((initial(), initial('root', '2', item=material('root', part='root'))), world=nature.world)
    nature.world.plant_matter = mixed
    other = EmbodiedSession(nature)
    other.bind_plant_source('fruit', 'fruit')
    other.bind_plant_source('root', 'root')
    assert len(other.sources) == 2
    with pytest.raises(ValueError, match='identity'):
        inventory((initial(), initial('root', '2', item=material('fixture', part='root'))))


def test_both_directions_reject_unreconciled_legacy_proxy_and_actual_plant_source_in_one_cell():
    session, source = scene()
    before = pickle.dumps(session)
    with pytest.raises(PlantMatterUnavailable, match='reconciliation'):
        session.bind_source('legacy', 'forage', (2, 3), Material('old', 'person-day', 1., 'synthetic'))
    assert pickle.dumps(session) == before
    nature = Nature()
    nature.world.plant_matter = inventory(world=nature.world)
    other = EmbodiedSession(nature)
    other.bind_source('legacy', 'forage', (2, 3), Material('old', 'person-day', 1., 'synthetic'))
    before = pickle.dumps(other)
    with pytest.raises(PlantMatterUnavailable, match='reconciliation'):
        other.bind_plant_source('fruit', 'fruit')
    assert pickle.dumps(other) == before


def test_world_without_mass_inventory_does_not_invent_a_conversion_or_source():
    session = EmbodiedSession(Nature())
    with pytest.raises(PlantMatterUnavailable, match='No physical'):
        session.bind_plant_source('patch', 'fruit')
    assert session.sources == {}
    session.nature.world.plant_matter = inventory(world=session.nature.world)
    with pytest.raises(PlantMatterUnavailable, match='no such'):
        session.bind_plant_source('patch', 'unknown-part')


def test_replacing_source_inventory_halts_before_any_other_body_or_action_clock():
    session, source = scene()
    collect(session)
    session.nature.world.plant_matter = inventory()
    before = pickle.dumps(session)
    with pytest.raises(PlantMatterUnavailable, match='replaced'):
        session.advance_to(1.)
    assert pickle.dumps(session) == before


def test_unrepresented_negative_source_mutation_halts_before_clocks():
    session, source = scene()
    collect(session)
    source.inventory._remaining['fruit'] = -Fraction(1)
    before = pickle.dumps(session)
    with pytest.raises(PlantMatterUnavailable, match='outside'):
        session.advance_to(1.)
    assert pickle.dumps(session) == before


def test_pause_sleep_and_day_boundary_do_not_regrow_or_refill_plant_matter():
    from sleep_physiology import SleepHomeostat, adult_laboratory_reference
    session, source = scene()
    session.attach_sleep_process(1, SleepHomeostat(kinetics=adult_laboratory_reference(), initial_s=.2,
        sleeping=False, now_seconds=0.))
    collect(session, duration=10., rate=1.)
    session.advance_to(2.)
    session.set_actual_sleep(1, True, source_ref='fixture sleep onset, not a chosen schedule')
    session.advance_to(86401.)
    assert source.quantity == Fraction('5.25') and session.people[1].inventory['fixture'] == 2
    assert not source.inventory.audit_state()['growth_model_supplied']
    session.set_actual_sleep(1, False, source_ref='fixture wake, not a chosen schedule')
    assert session.people[1].actions.clock.paused and source.quantity == Fraction('5.25')
    session.resume(1)
    session.advance_to(86402.)
    assert source.quantity == Fraction('4.25')
    session.abandon(1)
    session.advance_to(86403.)
    assert source.quantity == Fraction('4.25')


def test_source_exhaustion_does_not_assign_a_followup_task_or_finish_the_attempt():
    session, source = scene(mass='1')
    collect(session, duration=10., rate=1.)
    assert session.advance_to(100.) == 1
    assert source.quantity == 0 and session.people[1].actions.clock.action is not None
    assert session.advance_to(100.) == 10
    assert session.people[1].inventory['fixture'] == 1


def test_source_plans_are_pure_and_account_for_capped_flow_over_the_whole_interval():
    session, source = scene(mass='5')
    before = pickle.dumps(session)
    plan = source.plan_harvest([(1, 1.), (2, 2.)], elapsed=Fraction(2), free_mass={1: Fraction(1), 2: Fraction(10)})
    assert pickle.dumps(session) == before
    assert dict(plan.allocations) == {1: 1, 2: 4} and plan.total == 5
    assert dict(plan.added_mass_time) == {1: Fraction(3, 2), 2: Fraction(4)}
    with pytest.raises(ValueError, match='Distinct'):
        source.plan_harvest([(1, 1.), (1, 2.)], elapsed=1, free_mass={1: 3})


@pytest.mark.parametrize('mass', [-1, '-0.1', 'NaN', 'inf', .5, True])
def test_invalid_initial_mass_is_not_clamped_converted_from_energy_or_filled_in(mass):
    with pytest.raises((ValueError, PlantMatterUnavailable)):
        initial(mass=mass)


def test_missing_part_identity_or_kg_units_are_not_assumed_and_initial_state_is_immutable():
    with pytest.raises(ValueError, match='physical kg'):
        initial(item=Material('unknown', 'kg', 1., 'synthetic'))
    with pytest.raises(ValueError, match='physical kg'):
        initial(item=Material('proxy', 'person-day', 1., 'synthetic', plant_part=identity()))
    with pytest.raises(ValueError, match='Distinct'):
        inventory((initial(), initial()))
    with pytest.raises(FrozenInstanceError):
        initial().wet_mass_kg = 100
    with pytest.raises(ValueError):
        PlantPartIdentity('', 'fruit', 'raw', 'synthetic', 'fixture')


def test_unresolvable_positive_stock_event_is_not_free_zero_yield_or_a_minimum_work_slice():
    session, source = scene(mass='1')
    session.advance_to(5.)
    collect(session, rate=1.e300)
    before = pickle.dumps(session)
    with pytest.raises(ElapsedClockUnavailable):
        session.advance_to(6.)
    assert pickle.dumps(session) == before


def test_exact_small_mass_is_not_lost_when_a_resolvable_duration_exists():
    tiny = Fraction(1, 10**400)
    session, source = scene(mass=tiny)
    collect(session, rate=1.e-300)
    session.advance_to(1.)
    assert source.quantity == 0 and session.people[1].inventory['fixture'] == tiny
    assert session.outcomes[-1]['exact_removed_units'] == str(tiny)


def test_other_worlds_cannot_alias_one_physical_plant_inventory():
    session = EmbodiedSession(Nature())
    session.nature.world.plant_matter = inventory()
    with pytest.raises(PlantMatterUnavailable, match='different world'):
        session.bind_plant_source('patch', 'fruit')


def test_positive_external_refill_is_not_silently_accepted_as_biological_regrowth():
    session, source = scene()
    collect(session, rate=1.)
    session.advance_to(1.)
    source.inventory._remaining['fruit'] += 1
    before = pickle.dumps(session)
    with pytest.raises(PlantMatterUnavailable, match='outside'):
        session.advance_to(2.)
    assert pickle.dumps(session) == before


def test_new_physical_source_connects_to_chosen_ingestion_real_record_and_private_memory_with_checkpoint():
    from individual_control import CollectionBinding, IndividualControl, IntakeBinding, Wait
    from oral_intake import SwallowedMatter
    from personal_context import ContextualConnection
    from test_cued_memory import FixtureChooser, memory
    from test_food_evidence import read
    from test_oral_intake import IntakeMemoryFixture, profile as intake_profile
    from test_personal_context import profile as context_profile
    from test_working_memory import store
    characterization = read().composition(statistic='reported', applicability='Record-specific body wiring test; taxon, initial stock and kinetics remain synthetic')
    session, source = scene(item=material(composition=characterization))
    session.attach_intake_body(1, SwallowedMatter(1))
    session.attach_load_sense(1, receiver())
    session.attach_working_store(1, store())
    session.attach_memory_process(1, memory())
    controller = IndividualControl(session)
    first = ContextualConnection(1, profile=context_profile(), initial_context=(0., 1.), chooser=IntakeMemoryFixture())
    other = FixtureChooser([Wait(1000., 'other-wait')])
    controller.connect(1, first, collection_binding=CollectionBinding('patch', CollectionRate(1., 'synthetic')),
                       intake_binding=IntakeBinding('fixture', intake_profile()))
    controller.connect(2, other)
    controller.choose_all()
    for _ in range(3):
        controller.advance_to(100.)
        controller.choose_all()
    controller.advance_to(7.)
    assert session.intake_bodies[1].mass_exact_kg == 1
    restored = pickle.loads(pickle.dumps(controller))
    for branch in (controller, restored):
        for _ in range(6):
            branch.advance_to(100.)
            branch.choose_all()
    body = session.intake_bodies[1]
    assert source.quantity == Fraction('3.25')
    assert source.quantity+session.people[1].load_exact_kg+body.mass_exact_kg == Fraction('7.25')
    assert body.composition_masses() == ({'water': Fraction('1.7096')}, Fraction('0.2904'))
    assert body._materials['fixture'].plant_part == identity()
    assert body.audit_state() == restored.session.intake_bodies[1].audit_state()
    assert source.quantity == restored.session.sources['patch'].quantity
    assert controller.decisions == restored.decisions and controller.delivered == restored.delivered
    assert session.working_stores[1].audit_state() == restored.session.working_stores[1].audit_state()
    assert session.memory_processes[1].audit_state() == restored.session.memory_processes[1].audit_state()
    records = session.people[1].actions.experiences.records
    observations = [r.content for r in records if r.kind == 'observation']
    recollections = [r.content for r in records if r.kind == 'recollection']
    assert [event['reading'] for event in observations] == [4., 2.]
    assert len(recollections) == 2 and recollections[-1]['impression']['load-impression'] not in (4., 2.)
    assert all('water' not in str(event) and 'taxon' not in str(event) for event in observations+recollections)
    assert len(other.views) == 1 and other.views[0].messages == ()
    assert vars(first.chooser) == {'stage': 10}


def test_missing_location_or_relocated_ownership_does_not_become_a_private_choice_or_remote_harvest():
    session, source = scene()
    session.people[1].cell = (2, 2)  # setup only; movement uses its existing process
    before = pickle.dumps(session)
    with pytest.raises(ValueError, match='actual presence'):
        collect(session)
    assert pickle.dumps(session) == before
    session.people[1].cell = (2, 3)
    collect(session)
    source.inventory.world = Nature().world
    before = pickle.dumps(session)
    with pytest.raises(PlantMatterUnavailable, match='replaced'):
        session.advance_to(1.)
    assert pickle.dumps(session) == before
