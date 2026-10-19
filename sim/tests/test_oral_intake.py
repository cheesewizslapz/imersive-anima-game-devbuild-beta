"""Actual cargo-to-body conservation and private feedback, not human calibration."""
from fractions import Fraction
import pickle

import pytest

from action_execution import ElapsedClockUnavailable
from embodied_actions import CollectionRate, Material
from individual_control import (CollectHere, CollectionBinding, EatCarried, FeelLoad,
    IndividualControl, IntakeBinding, MindNotConnected, Wait)
from oral_intake import Ingestion, IntakeModelUnavailable, IntakeProfile, SwallowedMatter
from sleep_physiology import SleepHomeostat, adult_laboratory_reference
from test_cued_memory import FixtureChooser
from test_load_sensation import scene as source_scene


def profile(rate=1.):
    return IntakeProfile(rate, 'synthetic-oral-rate', 'Software transfer fixture, not a measured human eating rate')


def scene(stock=100.):
    session, _ = source_scene(stock)
    session.start_collection(1, 'patch', duration_seconds=4., rate=CollectionRate(1., 'fixture'), choice_ref='initial-collection')
    session.advance_to(4.)
    session.attach_intake_body(1, SwallowedMatter(1))
    return session


def start(session, *, duration=3., rate=1., ref='chosen-ingestion'):
    session.start_ingestion(1, 'fixture', profile=profile(rate), duration_seconds=duration, choice_ref=ref)


def conserved(session):
    return Fraction(session.people[1].inventory['fixture']) + session.intake_bodies[1].mass_exact_kg


def test_selected_ingestion_moves_actual_material_over_elapsed_time_without_granting_energy():
    session = scene()
    assert session.intake_bodies[1].audit_state()['retained_swallowed_mass_kg'] == 0.
    start(session)
    assert session.people[1].inventory == {'fixture': 4.}
    assert session.advance_to(5.) == 5.
    assert session.people[1].inventory == {'fixture': 3.}
    assert session.intake_bodies[1].mass_exact_kg == 1 and conserved(session) == 4
    assert session.advance_to(100.) == 7.
    assert session.people[1].inventory == {'fixture': 1.}
    assert session.intake_bodies[1].mass_exact_kg == 3 and conserved(session) == 4
    assert not session.intake_bodies[1].audit_state()['absorbed_energy_model_supplied']
    assert session.ingestions == {}


def test_pause_resume_abandon_and_actual_sleep_preserve_only_swallowed_material():
    session = scene()
    start(session, duration=10.)
    session.advance_to(5.)
    session.pause(1)
    session.advance_to(50.)
    assert session.intake_bodies[1].mass_exact_kg == 1
    session.resume(1)
    session.advance_to(51.)
    assert session.intake_bodies[1].mass_exact_kg == 2
    session.abandon(1)
    session.advance_to(100.)
    assert conserved(session) == 4 and session.people[1].inventory['fixture'] == 2
    session.attach_sleep_process(1, SleepHomeostat(kinetics=adult_laboratory_reference(),
        initial_s=.2, sleeping=False, now_seconds=100.))
    start(session, duration=10., ref='second-ingestion')
    session.advance_to(101.)
    session.set_actual_sleep(1, True, source_ref='fixture-onset')
    session.advance_to(200.)
    assert session.intake_bodies[1].mass_exact_kg == 3
    session.set_actual_sleep(1, False, source_ref='fixture-wake')
    session.advance_to(201.)
    assert session.intake_bodies[1].mass_exact_kg == 3
    session.resume(1)
    assert session.advance_to(1000.) == 202.  # actual empty-cargo opportunity
    assert session.people[1].inventory['fixture'] == 0 and conserved(session) == 4


def test_empty_supplies_do_not_create_food_and_action_completion_is_not_proof_of_consumption():
    session = scene(stock=0.)
    assert session.people[1].inventory.get('fixture', 0.) == 0.
    start(session, duration=2.)
    assert session.advance_to(100.) == 6.
    assert session.intake_bodies[1].mass_exact_kg == 0
    assert not [outcome for outcome in session.outcomes if outcome.get('action') == 'ingest-carried']
    assert session.people[1].actions.clock.action is None


def test_depletion_is_a_new_opportunity_without_stopping_or_choosing_for_the_person():
    session = scene()
    start(session, duration=10., rate=3.)
    assert session.advance_to(100.) == pytest.approx(4.+4./3.)
    assert session.people[1].inventory['fixture'] == 0 and conserved(session) == 4
    assert session.people[1].actions.clock.action is not None
    assert session.advance_to(100.) == pytest.approx(14.)
    assert session.intake_bodies[1].mass_exact_kg == 4


def test_interval_partition_and_checkpoint_do_not_change_retained_material():
    session = scene()
    start(session, duration=3., rate=.3)
    restored = pickle.loads(pickle.dumps(session))
    session.advance_to(7.)
    for timestamp in (4.25, 4.5, 5., 5.5, 6., 6.25, 7.):
        restored.intake_bodies[1].audit_state()
        restored.advance_to(timestamp)
    assert session.people[1].inventory == restored.people[1].inventory
    assert session.intake_bodies[1].audit_state() == restored.intake_bodies[1].audit_state()
    assert conserved(session) == conserved(restored) == 4


def test_ingestion_reduces_actual_supported_cargo_signal_without_inventing_taste_hunger_or_stock_knowledge():
    session = scene()
    sense = session.load_senses[1]
    # It was attached before collection and already shares the session clock.
    sense.request_sample(duration_seconds=2., request_ref='attend-while-ingesting', max_load_kg=100., initial_load_kg=4.)
    start(session, duration=2.)
    session.advance_to(100.)
    signal = sense.history[-1].content
    assert signal == {'sensation': 'carried-load', 'reading': 3., 'request_ref': 'attend-while-ingesting'}
    assert session.intake_bodies[1].mass_exact_kg == 2
    assert conserved(session) == 4
    assert not any(record.content.get('sensation') in ('hunger', 'taste')
                   for record in session.people[1].actions.experiences.records)


def test_private_intent_and_feedback_do_not_reveal_body_contents_or_assign_other_people_to_eat():
    session = scene()
    control = IndividualControl(session)
    first = FixtureChooser([EatCarried(2., 'eat'), None])
    other = FixtureChooser([Wait(100., 'other-wait')])
    control.connect(1, first, intake_binding=IntakeBinding('fixture', profile()))
    control.connect(2, other)
    control.choose_all()
    assert control.advance_to(100.) == 6.
    control.choose_all()
    feedback = [m for m in first.views[-1].messages if m.kind == 'own-action-finished']
    assert any(m.content == {'action': 'ingest-carried', 'choice_ref': 'eat'} for m in feedback)
    assert all(m.kind == 'own-action-finished' for m in first.views[-1].messages)
    assert len(other.views) == 1 and other.views[0].messages == ()
    assert conserved(session) == 4
    assert not hasattr(first.views[-1], 'inventory') and not hasattr(first.views[-1], 'gut')


def test_missing_intake_binding_or_body_cannot_start_other_peoples_valid_actions():
    session = scene()
    control = IndividualControl(session)
    control.connect(1, FixtureChooser([EatCarried(2., 'eat')]))
    control.connect(2, FixtureChooser([Wait(10., 'wait')]))
    before = pickle.dumps(session)
    with pytest.raises(MindNotConnected, match='Ingestion'):
        control.choose_all()
    assert pickle.dumps(session) == before and control.decisions == []
    session.intake_bodies.clear()
    with pytest.raises(ValueError, match='body-side'):
        start(session)


@pytest.mark.parametrize('rate', [0., -1., float('nan'), float('inf')])
def test_no_default_or_invalid_ingestion_rate(rate):
    with pytest.raises(ValueError):
        profile(rate)


def test_body_compartments_are_separate_and_shared_underlying_inventory_is_rejected():
    session = scene()
    other = SwallowedMatter(2)
    other._units = session.intake_bodies[1]._units
    with pytest.raises(ValueError, match='share'):
        session.attach_intake_body(2, other)
    with pytest.raises(ValueError, match='owned'):
        session.attach_intake_body(2, SwallowedMatter(1))
    other = SwallowedMatter(2)
    session.attach_intake_body(2, other)
    start(session, duration=1.)
    session.advance_to(5.)
    assert other.mass_exact_kg == 0


def test_external_inventory_changes_are_detected_before_any_body_clock_or_world_mutation():
    session = scene()
    start(session)
    session.people[1].inventory['fixture'] = 9.
    before = pickle.dumps(session)
    with pytest.raises(IntakeModelUnavailable, match='history'):
        session.advance_to(5.)
    assert pickle.dumps(session) == before


def test_sub_float_precision_transfer_is_preserved_exactly_without_a_minimum_bite_or_clipped_rate():
    session = scene()
    start(session, rate=1.e-300)
    session.start_wait(2, duration_seconds=100., choice_ref='other-wait')
    session.advance_to(5.)
    assert session.intake_bodies[1].mass_exact_kg == Fraction(1.e-300)
    assert conserved(session) == 4
    assert session.people[1].inventory['fixture'] < 4
    assert session.people[2].actions.clock.now_seconds == 5.


def test_unresolvable_depletion_is_rejected_before_selection_or_time_mutation():
    session = scene()
    before = pickle.dumps(session)
    with pytest.raises(ElapsedClockUnavailable, match='depletion'):
        start(session, rate=1.e300)
    assert pickle.dumps(session) == before


def test_preserved_material_identity_mass_and_daily_boundary_have_no_automatic_reset():
    session = scene()
    entry = session.people[1]
    entry.materials['preserved'] = Material('preserved', 'lot-unit', .5, 'synthetic-preserved-mass')
    entry.inventory['preserved'] = 2.
    session.start_ingestion(1, 'preserved', profile=profile(.5), duration_seconds=2., choice_ref='preserved')
    session.advance_to(6.)
    assert session.intake_bodies[1].mass_exact_kg == 1
    session.advance_to(86401.)
    assert session.nature.day == 1 and session.intake_bodies[1].audit_state()['units'] == {'preserved': '2'}
    assert entry.inventory['fixture'] == 4 and entry.inventory['preserved'] == 0


class IntakeMemoryFixture:
    """Scripted wiring check. No meal policy, human profile or old percept."""
    def __init__(self):
        self.stage = 0

    def choose(self, view, current_context):
        from experienced_learning import PerceivedState
        from individual_control import BindWorking, EncodeMemory, RecallMemory, RetrieveWorking
        from working_memory import load_representation
        stage, self.stage = self.stage, self.stage+1
        if stage == 0:
            return CollectHere(4., 'collect')
        if stage in (1, 4):
            return FeelLoad(1., f'sense-{stage}')
        if stage in (2, 5):
            message = next(m for m in view.messages if m.kind == 'observation')
            return BindWorking(load_representation(view, message.reference), current_context, 1., f'bind-{stage}')
        if stage == 3:
            return EatCarried(2., 'eat')
        if stage == 6:
            return RetrieveWorking(current_context, 'working-recall')
        if stage == 7:
            message = next(m for m in view.messages if m.kind == 'recollection')
            state = PerceivedState.encode({'load-impression': message.content['working_representation'][0]}, evidence=(message.reference,))
            return EncodeMemory(state, ('load-impression',), 'reconstruction', 'encode')
        if stage == 8:
            return RecallMemory(('load-impression',), 'episodic-recall')
        return None


def connected_intake_scene(stock=100.):
    from personal_context import ContextualConnection
    from test_personal_context import profile as context_profile
    from test_working_memory import store
    from test_cued_memory import memory
    session, control = source_scene(stock)
    session.attach_intake_body(1, SwallowedMatter(1))
    session.attach_working_store(1, store())
    session.attach_memory_process(1, memory())
    first = ContextualConnection(1, profile=context_profile(), initial_context=(0., 1.), chooser=IntakeMemoryFixture())
    other = FixtureChooser([Wait(1000., 'other-wait')])
    control.connect(1, first, collection_binding=CollectionBinding('patch', CollectionRate(1., 'synthetic')),
                    intake_binding=IntakeBinding('fixture', profile()))
    control.connect(2, other)
    return session, control, first, other


def finish_intake(control):
    for _ in range(9):
        control.advance_to(control.session.now_seconds+100.)
        control.choose_all()


def test_actual_selected_ingestion_changes_sensation_and_private_context_memory_with_checkpoint():
    session, control, first, other = connected_intake_scene()
    control.choose_all()
    control.advance_to(2.)
    restored = pickle.loads(pickle.dumps(control))
    for branch in (control, restored):
        finish_intake(branch)
    assert control.decisions == restored.decisions and control.delivered == restored.delivered
    assert first.context.audit_state() == restored.controllers[1].context.audit_state()
    assert session.intake_bodies[1].audit_state() == restored.session.intake_bodies[1].audit_state()
    assert session.working_stores[1].audit_state() == restored.session.working_stores[1].audit_state()
    assert session.memory_processes[1].audit_state() == restored.session.memory_processes[1].audit_state()
    records = session.people[1].actions.experiences.records
    signals = [r.content['reading'] for r in records if r.kind == 'observation']
    assert signals == [4., 2.]
    assert conserved(session) == 4 and session.intake_bodies[1].mass_exact_kg == 2
    recollections = [r.content for r in records if r.kind == 'recollection']
    reconstructed = recollections[0]['working_representation'][0]
    assert recollections[1]['impression'] == {'load-impression': reconstructed}
    assert reconstructed != signals[0] and reconstructed != signals[1]  # no hidden correction to original/current cargo
    assert first.context.audit_state()['received_context_updates'] == 4
    assert vars(first.chooser) == {'stage': 10}
    assert len(other.views) == 1 and other.views[0].messages == ()


def test_hidden_food_abundance_does_not_supply_intake_knowledge_or_change_private_history():
    histories = []
    for stock in (10., 10000.):
        session, control, first, _ = connected_intake_scene(stock)
        control.choose_all()
        finish_intake(control)
        histories.append((control.decisions, first.context.audit_state(), session.intake_bodies[1].audit_state()))
    assert histories[0] == histories[1]


def test_two_individuals_own_separate_consumed_material_not_a_shared_stomach():
    session = scene()
    session.attach_intake_body(2, SwallowedMatter(2))
    session.start_collection(2, 'patch', duration_seconds=2., rate=CollectionRate(1., 'fixture'), choice_ref='second-collection')
    session.advance_to(6.)
    start(session, duration=1.)
    session.start_ingestion(2, 'fixture', profile=profile(.5), duration_seconds=1., choice_ref='second-ingestion')
    session.advance_to(7.)
    assert session.intake_bodies[1].mass_exact_kg == 1
    assert session.intake_bodies[2].mass_exact_kg == Fraction(1, 2)
    assert session.people[1].inventory['fixture'] == 3.
    assert session.people[2].inventory['fixture'] == 1.5


def test_fractional_material_units_preserve_exact_actual_debit_under_many_observer_partitions():
    mat = Material('fractional', 'units', .37, 'synthetic')
    process = Ingestion.start(mat, profile(.17), 'test', 3.7)
    total = Fraction(0)
    prior = 0.
    for i in range(1, 31):
        end = i/10.
        process, removed = process.plan(carried_units=process.remaining_units, start_seconds=prior, end_seconds=end)
        total += removed
        prior = end
    whole = Ingestion.start(mat, profile(.17), 'test', 3.7)
    whole, actual = whole.plan(carried_units=whole.remaining_units, start_seconds=0., end_seconds=3.)
    assert process == whole and total == actual
    assert total+Fraction(process.remaining_units) == Fraction(3.7)


@pytest.mark.parametrize('rate', [.3, .17, .7])
def test_observer_interval_partition_cannot_change_the_sensed_consequence_of_ingestion(rate):
    histories = []
    for times in ((7.,), (4.25, 4.5, 5., 5.5, 6., 6.25, 7.)):
        session = scene()
        sense = session.load_senses[1]
        sense.request_sample(duration_seconds=3., request_ref='attend', max_load_kg=100., initial_load_kg=4.)
        start(session, duration=3., rate=rate)
        for timestamp in times:
            session.advance_to(timestamp)
        histories.append((session.people[1].inventory, session.intake_bodies[1].audit_state(),
                          sense.history[-1].content, pickle.dumps(sense.rng)))
    assert histories[0] == histories[1]


def test_a_second_ingestion_and_later_collection_preserve_the_exact_remainder():
    session = scene()
    start(session, duration=1., rate=.3)
    session.advance_to(5.)
    first_remaining = session.people[1].inventory['fixture']
    assert first_remaining == Fraction(4)-Fraction(.3)
    start(session, duration=1., rate=.3, ref='second')
    session.advance_to(6.)
    assert session.people[1].inventory['fixture'] == first_remaining-Fraction(.3)
    session.start_collection(1, 'patch', duration_seconds=1., rate=CollectionRate(1., 'synthetic'), choice_ref='later-collection')
    session.advance_to(7.)
    assert conserved(session) == 5


@pytest.mark.parametrize('integral', [-1, Fraction(-1), Fraction(1000)])
def test_invalid_supplied_load_integrals_are_rejected_without_mutation(integral):
    session = scene()
    sense = session.load_senses[1]
    sense.request_sample(duration_seconds=1., request_ref='attend', max_load_kg=100., initial_load_kg=4.)
    before = pickle.dumps(sense)
    with pytest.raises((ValueError, RuntimeError)):
        sense.advance_to(5., load_before_kg=4., load_after_kg=3., mass_time_kg_seconds=integral)
    assert pickle.dumps(sense) == before
