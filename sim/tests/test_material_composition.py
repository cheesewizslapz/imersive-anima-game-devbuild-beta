"""Synthetic composition: conservation/privacy, not a wild-food dataset."""
from dataclasses import FrozenInstanceError
from fractions import Fraction
import pickle

import pytest

from embodied_actions import CollectionRate, Material
from individual_control import EatCarried, IndividualControl, IntakeBinding, Wait
from material_composition import MaterialComposition
from oral_intake import Ingestion, IntakeModelUnavailable, SwallowedMatter
from test_cued_memory import FixtureChooser
from test_load_sensation import scene as source_scene
from test_oral_intake import profile


def composition(parts=(('water', '0.6'), ('glucose', '0.2'))):
    return MaterialComposition(parts, 'synthetic-composition',
        'Conservation fixture only; no real food, digestibility or human calibration',
        'Disjoint constituent identities on whole wet mass, not dry or equivalent mass')


def scene(parts=(('water', '0.6'), ('glucose', '0.2'))):
    session, _ = source_scene()
    # Bind the actual source before any collection, not a parallel food ledger.
    session.sources.clear()
    session.bind_source('patch', 'forage', (2, 3),
        Material('fixture', 'unit', .5, 'synthetic-mass', composition(parts)))
    session.start_collection(1, 'patch', duration_seconds=4.,
        rate=CollectionRate(1., 'fixture-rate'), choice_ref='collect')
    session.advance_to(4.)
    session.attach_intake_body(1, SwallowedMatter(1))
    return session


def test_partial_ingestion_preserves_same_material_composition_from_actual_stock():
    session = scene()
    session.start_ingestion(1, 'fixture', profile=profile(.5), duration_seconds=2., choice_ref='eat')
    session.advance_to(5.)
    body = session.intake_bodies[1]
    assert body.composition_masses() == ({'glucose': Fraction(1, 10), 'water': Fraction(3, 10)}, Fraction(1, 10))
    carried = session.people[1].load_exact_kg
    portions, unknown = session.people[1].materials['fixture'].composition.partition(carried)
    inside, unknown_inside = body.composition_masses()
    assert carried+body.mass_exact_kg == 2
    assert portions['water']+inside['water'] == Fraction(6, 5)
    assert portions['glucose']+inside['glucose'] == Fraction(2, 5)
    assert unknown+unknown_inside == Fraction(2, 5)


def test_unknown_material_never_becomes_carbohydrate_energy_or_hydration():
    body = SwallowedMatter(1)
    body.accept(Material('unidentified', 'unit', 1., 'fixture'), Fraction(3))
    assert body.composition_masses() == ({}, Fraction(3))
    assert not body.audit_state()['absorbed_energy_model_supplied']
    assert not hasattr(body, 'energy') and not hasattr(body, 'hydration')


def test_mixture_keeps_unknown_remainders_and_combines_only_supplied_constituents():
    body = SwallowedMatter(1)
    body.accept(Material('first', 'unit', 2., 'fixture', composition()), Fraction(1))
    body.accept(Material('second', 'unit', 1., 'fixture', composition((('water', '0.5'),))), Fraction(3))
    body.accept(Material('third', 'unit', .25, 'fixture'), Fraction(4))
    masses, unknown = body.composition_masses()
    assert masses == {'glucose': Fraction(2, 5), 'water': Fraction(27, 10)}
    assert unknown == Fraction(29, 10)
    assert sum(masses.values())+unknown == body.mass_exact_kg == 6


def test_partition_checkpoint_pause_and_observer_reads_preserve_component_totals():
    session = scene()
    session.start_ingestion(1, 'fixture', profile=profile(.3), duration_seconds=3., choice_ref='eat')
    branch = pickle.loads(pickle.dumps(session))
    session.advance_to(7.)
    for timestamp in (4.25, 4.5, 5., 5.5, 6., 6.25, 7.):
        before = pickle.dumps(branch)
        branch.intake_bodies[1].audit_state()
        branch.intake_bodies[1].composition_masses()
        assert pickle.dumps(branch) == before
        branch.advance_to(timestamp)
    assert session.intake_bodies[1].audit_state() == branch.intake_bodies[1].audit_state()
    assert session.people[1].inventory == branch.people[1].inventory
    branch.advance_to(8.)
    assert branch.intake_bodies[1].audit_state() == session.intake_bodies[1].audit_state()


def test_changed_composition_under_same_material_key_fails_before_other_body_clocks():
    session = scene()
    original = session.people[1].materials['fixture']
    session.intake_bodies[1].accept(original, Fraction(0))  # zero grants no material/identity
    session.start_ingestion(1, 'fixture', profile=profile(.5), duration_seconds=3., choice_ref='eat')
    session.advance_to(5.)
    session.abandon(1)
    session.people[1].materials['fixture'] = Material('fixture', 'unit', .5, 'synthetic-mass',
        composition((('water', '1'),)))
    session.start_ingestion(1, 'fixture', profile=profile(.5), duration_seconds=1., choice_ref='changed')
    before = pickle.dumps(session)
    with pytest.raises(IntakeModelUnavailable, match='properties'):
        session.advance_to(6.)
    assert pickle.dumps(session) == before


def test_same_key_different_source_composition_cannot_replace_collection_properties():
    session = scene()
    with pytest.raises(ValueError, match='properties'):
        session.bind_source('different', 'forage', (2, 4),
            Material('fixture', 'unit', .5, 'synthetic-mass', composition((('water', '1'),))))


def test_hidden_composition_does_not_supply_nutritional_knowledge_or_change_scripted_commands():
    histories = []
    for parts in ((('water', '1'),), (('glucose', '1'),)):
        session = scene(parts)
        controller = IndividualControl(session)
        chooser = FixtureChooser([EatCarried(1., 'eat'), None])
        bystander = FixtureChooser([Wait(100., 'other-wait')])
        controller.connect(1, chooser, intake_binding=IntakeBinding('fixture', profile(.5)))
        controller.connect(2, bystander)
        controller.choose_all()
        controller.advance_to(100.)
        controller.choose_all()
        histories.append((controller.decisions, [view.messages for view in chooser.views]))
        assert len(bystander.views) == 1 and bystander.views[0].messages == ()
        assert all(not hasattr(view, 'composition') and not hasattr(view, 'gut') for view in chooser.views)
    assert histories[0] == histories[1]


@pytest.mark.parametrize('parts', [
    (('water', '-0.01'),), (('water', '1.01'),),
    (('water', '0.5'), ('water', '0.5')),
    (('water', '0.6'), ('fat', '0.5')),
    (('water', .5),), (('water', True),),
    (('water', 'nan'),), (('water', 'inf'),),
])
def test_invalid_compositions_are_not_normalized_or_silently_clamped(parts):
    with pytest.raises((ValueError, ZeroDivisionError)):
        composition(parts)


def test_no_model_or_empty_characterization_preserves_all_mass_as_unknown():
    assert composition(()).partition(Fraction(5)) == ({}, Fraction(5))
    assert composition((('water', '1'),)).partition(Fraction(5)) == ({'water': Fraction(5)}, Fraction(0))
    with pytest.raises(ValueError, match='negative'):
        composition().partition(-Fraction(1, 10**400))
    with pytest.raises(ValueError, match='composition'):
        Material('x', 'kg', 1., 'fixture', {'water': 1})


def test_immutable_canonical_composition_and_returned_accounting_are_not_shared_mutable_state():
    parts = [['water', '0.6'], ['glucose', '0.2']]
    physical = composition(parts)
    parts[0][1] = '1'
    assert physical == composition(tuple(reversed((('water', '0.6'), ('glucose', '0.2')))))
    with pytest.raises(FrozenInstanceError):
        physical.source_ref = 'changed'
    body = SwallowedMatter(1)
    body.accept(Material('fixture', 'kg', 1., 'fixture', physical), Fraction(1))
    masses, _ = body.composition_masses()
    masses['water'] = 999
    assert body.composition_masses()[0]['water'] == Fraction(3, 5)
    other = SwallowedMatter(2)
    assert other.composition_masses() == ({}, 0)


def test_subnormal_exact_swallowed_component_is_not_discarded_or_given_a_minimum_bite():
    body = SwallowedMatter(1)
    tiny = Fraction(1, 10**400)
    body.accept(Material('fixture', 'kg', 1., 'fixture', composition()), tiny)
    masses, unknown = body.composition_masses()
    assert masses['water'] > 0 and masses['glucose'] > 0 and unknown > 0
    assert sum(masses.values())+unknown == tiny
    with pytest.raises(ValueError, match='nonnegative'):
        Ingestion.start(Material('fixture', 'kg', 1., 'fixture'), profile(), 'bad', -tiny)


@pytest.mark.parametrize('field', ['source_ref', 'applicability', 'constituent_basis_ref'])
def test_characterization_requires_explicit_scope_source_and_constituent_definitions(field):
    args = dict(wet_mass_fractions=(('water', '1'),), source_ref='fixture',
        applicability='fixture only', constituent_basis_ref='wet, nonoverlapping')
    args[field] = ''
    with pytest.raises(ValueError):
        MaterialComposition(**args)
