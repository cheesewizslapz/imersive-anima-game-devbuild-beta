"""Primary USDA snapshots; data handling and physical connection, not diet tuning."""
from dataclasses import FrozenInstanceError
from fractions import Fraction
import hashlib
import json
from pathlib import Path

import pytest

from embodied_actions import Material
from food_evidence import FoodEvidenceUnavailable, read_sr_legacy_water
from oral_intake import SwallowedMatter

DATA = Path(__file__).resolve().parents[1]/'data/food-evidence/usda-sr'
IDENTITIES = {
    167640: ('Blueberries, wild, raw (Alaska Native)', '85.48'),
    169804: ('Cranberries, wild, bush, raw (Alaska Native)', '86.0'),
    169818: ('Prairie Turnips, raw (Northern Plains Indians)', '60.69'),
}


def raw(identifier=167640):
    return (DATA/f'usda-{identifier}.json').read_bytes()


def read(value=None, *, identifier=167640, **overrides):
    value = raw(identifier) if value is None else value
    args = dict(expected_fdc_id=identifier, expected_description=IDENTITIES[identifier][0],
                expected_sha256=hashlib.sha256(value).hexdigest())
    args.update(overrides)
    return read_sr_legacy_water(value, **args)


def changed(mutator):
    data = json.loads(raw())
    water = next(n for n in data['foodNutrients'] if n['nutrient']['id'] == 1051)
    mutator(data, water)
    return json.dumps(data).encode()


@pytest.mark.parametrize('identifier', IDENTITIES)
def test_original_record_amounts_and_integrity_match_retained_official_snapshots(identifier):
    item = read(identifier=identifier)
    assert item.reported_g_per_100g == Fraction(IDENTITIES[identifier][1])
    manifest = json.loads((DATA/'retrieval-manifest.json').read_text())
    original = next(entry for entry in manifest if entry['fdc_id'] == identifier)
    assert item.source_sha256 == original['sha256']
    assert item.description == original['description']
    assert item.data_points == (1 if identifier == 169804 else 2)
    assert item.derivation


def test_reported_statistics_are_explicit_choices_without_sampling_or_default_bounds():
    item = read()
    assert item.observed_min_g_per_100g == Fraction('85.03')
    assert item.observed_max_g_per_100g == Fraction('85.93')
    for statistic, amount in [('reported', '85.48'), ('observed-min', '85.03'), ('observed-max', '85.93')]:
        profile = item.composition(statistic=statistic, applicability='Record-specific conditional characterization only')
        assert profile.wet_mass_fractions == (('water', Fraction(amount)/100),)
        assert profile.uncharacterized_fraction == 1-Fraction(amount)/100
        assert statistic in profile.source_ref and item.source_sha256 in profile.source_ref
        assert 'not an exact measurement or population bound' in profile.applicability
    with pytest.raises(TypeError):
        item.composition(applicability='No implicit mean')
    with pytest.raises(FoodEvidenceUnavailable, match='fallback'):
        read(identifier=169804).composition(statistic='observed-min', applicability='Missing statistic')


def test_real_record_characterization_reaches_retained_swallowed_matter_without_granting_hydration():
    item = read()
    profile = item.composition(statistic='reported', applicability='Example of this raw edible-portion record only')
    material = Material('usda-167640-record-example', 'kg', 1., 'one kg per kg, whole edible portion', profile)
    body = SwallowedMatter(1)
    body.accept(material, Fraction(1, 10))
    portions, unknown = body.composition_masses()
    assert portions == {'water': Fraction('0.08548')}
    assert unknown == Fraction('0.01452')
    assert sum(portions.values())+unknown == body.mass_exact_kg == Fraction(1, 10)
    assert not body.audit_state()['absorbed_energy_model_supplied']
    assert not hasattr(body, 'hydration') and not hasattr(body, 'energy')


def test_record_profile_follows_actual_selected_ingestion_and_existing_private_memory_loop():
    from test_oral_intake import connected_intake_scene, finish_intake
    session, controller, first, other = connected_intake_scene()
    characterization = read().composition(statistic='reported',
        applicability='Record-specific integration check; stock quantities, kg mapping, rates and cognitive profiles remain synthetic')
    # Before any action or collection, replace the fixture's explicitly
    # synthetic material characterization. This does not identify real plants.
    session.sources.clear()
    session.bind_source('patch', 'forage', (2, 3), Material('fixture', 'synthetic-stock-unit', 1.,
        'Synthetic kg mapping; not a conversion of the actual map food budget', characterization))
    controller.choose_all()
    finish_intake(controller)
    body = session.intake_bodies[1]
    assert body.composition_masses() == ({'water': Fraction('1.7096')}, Fraction('0.2904'))
    assert session.people[1].load_exact_kg+body.mass_exact_kg == 4
    records = session.people[1].actions.experiences.records
    observed = [r.content for r in records if r.kind == 'observation']
    assert [item['reading'] for item in observed] == [4., 2.]
    remembered = [r.content for r in records if r.kind == 'recollection']
    assert len(remembered) == 2 and 'load-impression' in remembered[-1]['impression']
    assert all('water' not in json.dumps(item) and '167640' not in json.dumps(item) for item in observed+remembered)
    assert first.context.audit_state()['received_context_updates'] == 4
    assert len(other.views) == 1 and other.views[0].messages == ()
    assert not body.audit_state()['absorbed_energy_model_supplied']


def test_conflicting_botanical_fields_and_record_footnotes_are_preserved_not_auto_resolved():
    blueberries = read()
    assert blueberries.scientific_name_fields == (('scientificName', 'Vaccinium alaskaenese'),
        ('foodAttribute:3351392', 'Vaccinium angustifolium'))
    assert blueberries.footnote
    cranberry = read(identifier=169804)
    assert cranberry.scientific_name_fields == (('scientificName', 'Viburnum edule'),
        ('foodAttribute:3351210', 'Viburnum trilobum'))
    assert all('Vaccinium vitis-idaea' != name for _, name in cranberry.scientific_name_fields)
    with pytest.raises(FrozenInstanceError):
        cranberry.description = 'lingonberry'


@pytest.mark.parametrize('override', [dict(expected_fdc_id=169804),
    dict(expected_description='Blueberries, cooked'), dict(expected_sha256='0'*64)])
def test_wrong_record_preparation_or_local_integrity_is_not_silently_substituted(override):
    with pytest.raises(FoodEvidenceUnavailable):
        read(**override)


@pytest.mark.parametrize('mutator', [
    lambda d, w: d.update(dataType='Branded'),
    lambda d, w: d['foodNutrients'].remove(w),
    lambda d, w: d['foodNutrients'].append(w.copy()),
    lambda d, w: w['nutrient'].update(unitName='mg'),
    lambda d, w: w['nutrient'].update(name='Water equivalent'),
    lambda d, w: w.pop('amount'),
    lambda d, w: w.update(amount=-.01),
    lambda d, w: w.update(amount=100.01),
    lambda d, w: w.update(amount='85.48'),
    lambda d, w: w.update(amount=float('nan')),
    lambda d, w: w.update(min=90),
    lambda d, w: w.update(max=80),
    lambda d, w: w.update(dataPoints=-1),
    lambda d, w: w.update(dataPoints=True),
])
def test_missing_conflicting_or_incompatible_measurements_are_not_given_fallback_values(mutator):
    with pytest.raises(FoodEvidenceUnavailable):
        read(changed(mutator))


def test_numeric_zero_remains_distinct_from_missing_and_no_randomness_is_used():
    item = read(changed(lambda d, w: w.update(amount=0, min=0, max=0)))
    assert item.reported_g_per_100g == 0
    profile = item.composition(statistic='reported', applicability='Explicit hypothetical zero-water fixture')
    assert profile.uncharacterized_fraction == 1
    assert item.composition(statistic='reported', applicability='Explicit hypothetical zero-water fixture') == profile


def test_other_nutrient_or_energy_rows_are_not_reinterpreted_as_water_or_glucose():
    modified = changed(lambda d, w: next(n for n in d['foodNutrients']
        if n['nutrient']['id'] == 1008).update(amount=9999999))
    before = read().composition(statistic='reported', applicability='Test')
    after = read(modified).composition(statistic='reported', applicability='Test')
    assert before.wet_mass_fractions == after.wet_mass_fractions == (('water', Fraction('0.8548')),)


def test_ecology_food_energy_entries_match_records_and_do_not_claim_lingonberry_identity():
    from land.ledger import L
    pairs = [(167640, 'eco.food.kcal_per_kg.blueberry'),
             (169804, 'eco.food.kcal_per_kg.bush_cranberry_usda169804'),
             (169818, 'eco.food.kcal_per_kg.prairie_turnip')]
    for identifier, key in pairs:
        data = json.loads(raw(identifier))
        energy = next(n for n in data['foodNutrients'] if n['nutrient']['id'] == 1008)
        assert energy['nutrient']['unitName'] == 'kcal'
        assert L[key].value == energy['amount']*10  # 100 g -> kg, not a digestion law
        assert str(identifier) in L[key].source
    assert 'eco.food.kcal_per_kg.lingonberry' not in L
    assert L['eco.forage.boreal_forest'].tag == 'ASSUMPTION'
