"""Body-mass accounting checks; initial measurements/profiles are synthetic."""
from fractions import Fraction
import pickle

import pytest

from body_mass import BodyMass, BodyMassMeasurement, BodyMassUnavailable
from embodied_actions import EmbodiedSession, Material
from oral_intake import IntakeProfile, SwallowedMatter
from test_ground_motion import Nature


def measurement(value='70'):
    return BodyMassMeasurement(value, 'synthetic-initial-measurement', 'Software fixture, not a population mean/default')


def item(key='matter', unit_mass=1.):
    return Material(key, 'unit', unit_mass, 'synthetic-physical-properties')


def scene(*, initial=Fraction(0), cargo=Fraction(1), total='70', material=None):
    material = item() if material is None else material
    session = EmbodiedSession(Nature())
    for person in (1, 2):
        session.register(person, (2, 1), carrying_capacity_kg=100., body_source_ref='synthetic-body')
    body = SwallowedMatter(1)
    body.accept(material, initial)
    session.attach_intake_body(1, body)
    mass = BodyMass(1, body=body, measurement=measurement(total), at_seconds=session.now_seconds)
    session.attach_body_mass(1, mass)
    session.people[1].materials[material.key] = material
    session.people[1].inventory[material.key] = cargo
    return session, mass, material


def ingest(session, material, *, duration=8., rate=.125, ref='selected-ingestion'):
    session.start_ingestion(1, material.key,
        profile=IntakeProfile(rate, 'synthetic-flow', 'Software fixture'), duration_seconds=duration, choice_ref=ref)


@pytest.mark.parametrize('value', [0, -1, '-0.1', True, 70., 'nan', 'inf', '1e1000', '0'])
def test_invalid_or_implicit_measurements_cannot_create_native_mass(value):
    with pytest.raises((ValueError, OverflowError, ZeroDivisionError)):
        measurement(value)


def test_measured_total_already_includes_existing_retained_material():
    session, mass, _ = scene(initial=Fraction(3))
    assert mass.initialization.other_initial_body_mass_kg == 67
    assert mass.mass_exact_kg == session.represented_body_mass_kg(1) == 70
    assert session.represented_moving_mass_kg(1) == 71
    assert mass.audit_state()['retained_at_measurement_kg_exact'] == '3'


@pytest.mark.parametrize('initial', [Fraction(70), Fraction(71)])
def test_inconsistent_measurement_is_rejected_without_added_body_material(initial):
    body = SwallowedMatter(1)
    body.accept(item(), initial)
    before = pickle.dumps(body)
    with pytest.raises(BodyMassUnavailable):
        BodyMass(1, body=body, measurement=measurement(), at_seconds=0.)
    assert pickle.dumps(body) == before


def test_unknown_contents_still_have_their_actual_physical_mass_without_nutrition():
    session, mass, material = scene(material=item(unit_mass=2.5))
    assert material.composition is None
    assert session.represented_moving_mass_kg(1) == Fraction('72.5')
    ingest(session, material)
    session.advance_to(4.)
    assert mass.mass_exact_kg == Fraction('70.5')
    assert session.represented_moving_mass_kg(1) == Fraction('72.5')
    assert not mass.audit_state()['hydration_energy_growth_or_subjective_weight_supplied']


def test_swallowing_moves_mass_from_cargo_to_body_without_changing_total_moving_mass():
    session, mass, material = scene()
    initial_total = session.represented_moving_mass_kg(1)
    ingest(session, material)
    session.advance_to(4.)
    assert mass.mass_exact_kg == Fraction('70.5')
    assert session.people[1].load_exact_kg == Fraction(1, 2)
    assert session.represented_moving_mass_kg(1) == initial_total == 71
    session.advance_to(8.)
    assert mass.mass_exact_kg == 71 and session.people[1].load_exact_kg == 0
    assert session.represented_moving_mass_kg(1) == 71


def test_tiny_actual_transfer_is_not_rounded_out_of_the_body_mass_account():
    tiny = Fraction(1, 2**80)
    session, mass, material = scene(cargo=tiny)
    ingest(session, material, duration=1., rate=float(tiny))
    session.advance_to(1.)
    assert mass.mass_exact_kg == 70+tiny
    assert session.represented_moving_mass_kg(1) == 70+tiny
    assert float(mass.mass_exact_kg) == 70.  # display precision cannot define the body state


def test_observer_calls_and_checkpoint_partition_do_not_reset_the_measurement():
    session, mass, material = scene(initial=Fraction(2), cargo=Fraction(1))
    ingest(session, material)
    session.advance_to(3.)
    restored = pickle.loads(pickle.dumps(session))
    session.advance_to(8.)
    for end in (4., 5., 7., 8.):
        before = pickle.dumps(restored)
        restored.body_masses[1].audit_state()
        restored.represented_body_mass_kg(1)
        restored.represented_moving_mass_kg(1)
        assert pickle.dumps(restored) == before
        restored.advance_to(end)
    assert mass.audit_state() == restored.body_masses[1].audit_state()
    assert mass.initialization.other_initial_body_mass_kg == 68
    assert restored.body_masses[1].body is restored.intake_bodies[1]
    assert session.represented_moving_mass_kg(1) == restored.represented_moving_mass_kg(1) == 71


def test_attachment_grants_no_cargo_food_water_or_personal_input():
    session, mass, _ = scene(cargo=Fraction(0))
    assert session.intake_bodies[1].mass_exact_kg == session.people[1].load_exact_kg == 0
    assert session.people[1].actions.experiences.records == ()
    session.advance_to(10.)
    assert mass.mass_exact_kg == 70
    assert session.people[1].actions.experiences.records == ()
    assert not mass.audit_state()['native_composition_and_native_mass_changes_modeled']


def test_attachment_needs_original_owner_body_and_measurement_time():
    session, mass, _ = scene()
    body = SwallowedMatter(2)
    session.attach_intake_body(2, body)
    other = BodyMass(2, body=body, measurement=measurement(), at_seconds=1.)
    before = pickle.dumps(session)
    with pytest.raises(ValueError):
        session.attach_body_mass(2, other)
    assert pickle.dumps(session) == before
    with pytest.raises(ValueError):
        session.attach_body_mass(2, mass)
    with pytest.raises(ValueError):
        session.attach_body_mass(1, mass)


def test_body_graph_replacement_fails_before_any_session_clock_mutates():
    session, mass, _ = scene()
    mass.body = SwallowedMatter(1)
    before = pickle.dumps(session)
    with pytest.raises(BodyMassUnavailable, match='original'):
        session.advance_to(1.)
    assert pickle.dumps(session) == before


def test_negative_or_undefined_retained_quantities_are_not_mass_losses():
    session, mass, material = scene()
    session.intake_bodies[1]._units[material.key] = Fraction(-1)
    session.intake_bodies[1]._materials[material.key] = material
    before = pickle.dumps(session)
    with pytest.raises(BodyMassUnavailable):
        session.advance_to(1.)
    assert pickle.dumps(session) == before


def test_people_without_an_attached_measurement_get_no_default_weight():
    session, _, _ = scene()
    before = pickle.dumps(session)
    with pytest.raises(BodyMassUnavailable, match='not connected'):
        session.represented_body_mass_kg(2)
    assert pickle.dumps(session) == before


def test_old_checkpoint_without_optional_mass_account_is_not_given_one():
    session = EmbodiedSession(Nature())
    session.register(1, (2, 1), carrying_capacity_kg=100., body_source_ref='synthetic')
    del session.body_masses
    restored = pickle.loads(pickle.dumps(session))
    restored.advance_to(1.)
    assert not hasattr(restored, 'body_masses')
    with pytest.raises(BodyMassUnavailable):
        restored.represented_body_mass_kg(1)


def test_internal_gastric_passage_is_not_added_again_as_new_body_mass():
    from test_gastric_inflow import scene as liquid_scene, drink
    session, flow = liquid_scene()
    mass = BodyMass(1, body=flow.body, measurement=measurement(), at_seconds=0.)
    session.attach_body_mass(1, mass)
    drink(session)
    session.advance_to(8.)
    gastric_before = flow._partition.gastric_units
    assert mass.mass_exact_kg == 71
    session.advance_to(20.)
    assert flow._partition.gastric_units < gastric_before
    assert mass.mass_exact_kg == session.represented_moving_mass_kg(1) == 71


def test_same_immutable_measurement_does_not_share_individual_body_state():
    session, first, material = scene()
    second_body = SwallowedMatter(2)
    session.attach_intake_body(2, second_body)
    second = BodyMass(2, body=second_body, measurement=first.initialization.measurement, at_seconds=0.)
    session.attach_body_mass(2, second)
    ingest(session, material)
    session.advance_to(4.)
    assert first.mass_exact_kg == Fraction('70.5') and second.mass_exact_kg == 70
    assert second_body.mass_exact_kg == 0


def test_actual_mass_lookup_does_not_deliver_body_truth_to_a_mind():
    from individual_control import IndividualControl
    from test_cued_memory import FixtureChooser
    session, mass, _ = scene()
    control = IndividualControl(session)
    for owner in (1, 2):
        control.connect(owner, FixtureChooser([]))
    before = pickle.dumps(control)
    for _ in range(3):
        session.represented_body_mass_kg(1)
        session.represented_moving_mass_kg(1)
        mass.audit_state()
    assert pickle.dumps(control) == before
    assert control.view(1).messages == control.view(2).messages == ()


def test_body_owner_change_is_detected_before_shared_time_advances():
    session, mass, _ = scene()
    mass.body.person = 2
    before = pickle.dumps(session)
    with pytest.raises(BodyMassUnavailable, match='owner'):
        session.advance_to(1.)
    assert pickle.dumps(session) == before
