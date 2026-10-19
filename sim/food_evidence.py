"""Offline, record-specific SR Legacy water characterization.

No network access, species matching, calorie-to-mass conversion, body reward,
default statistic or food selection. Point values retain their empirical scope;
reported minima/maxima are not population bounds or a sampling distribution.
"""
from dataclasses import dataclass
from decimal import Decimal
from fractions import Fraction
import hashlib
import json

from material_composition import MaterialComposition
from personal_experience import _reference


class FoodEvidenceUnavailable(ValueError):
    pass


def _amount(value):
    if type(value) not in (int, Decimal):
        raise FoodEvidenceUnavailable('A reported numeric amount, not an imputed zero, is required')
    if isinstance(value, Decimal) and not value.is_finite():
        raise FoodEvidenceUnavailable('A finite reported amount is required')
    result = Fraction(value)
    if not 0 <= result <= 100:
        raise FoodEvidenceUnavailable('Water mass must be reported in grams per 100 grams')
    return result


@dataclass(frozen=True)
class ReportedFoodWater:
    fdc_id: int
    description: str
    source_sha256: str
    reported_g_per_100g: Fraction
    observed_min_g_per_100g: Fraction | None
    observed_max_g_per_100g: Fraction | None
    data_points: int | None
    derivation: str | None
    scientific_name_fields: tuple
    footnote: str | None

    def composition(self, *, statistic, applicability):
        _reference(applicability)
        fields = {'reported': self.reported_g_per_100g,
                  'observed-min': self.observed_min_g_per_100g,
                  'observed-max': self.observed_max_g_per_100g}
        if statistic not in fields or fields[statistic] is None:
            raise FoodEvidenceUnavailable('That water statistic is not available; no fallback or distribution is invented')
        return MaterialComposition((('water', fields[statistic]/100),),
            f'https://fdc.nal.usda.gov/food-details/{self.fdc_id}/nutrients ; sha256:{self.source_sha256} ; water:{statistic}',
            f'{applicability} | Record-specific {self.description}; reported point statistic, not an exact measurement or population bound',
            'USDA SR Legacy nutrient 1051, water grams per 100 g edible portion; all other mass remains uncharacterized')


def read_sr_legacy_water(raw, *, expected_fdc_id, expected_description, expected_sha256):
    """Validate an explicitly selected saved record, retaining source metadata.

    A matching local hash is an integrity check, not publisher authentication.
    Identity fields remain separate; this adapter cannot resolve plant taxonomy.
    """
    if type(raw) is not bytes or hashlib.sha256(raw).hexdigest() != expected_sha256:
        raise FoodEvidenceUnavailable('The saved food record does not match its supplied local checksum')
    def invalid_constant(value):
        raise FoodEvidenceUnavailable('A non-finite JSON amount is not usable food evidence')
    data = json.loads(raw, parse_float=Decimal, parse_constant=invalid_constant)
    if (type(expected_fdc_id) is not int or data.get('fdcId') != expected_fdc_id
            or data.get('description') != expected_description):
        raise FoodEvidenceUnavailable('The food identity/preparation record does not match the explicit request')
    _reference(expected_description)
    if data.get('dataType') != 'SR Legacy':
        raise FoodEvidenceUnavailable('This adapter supports the documented SR Legacy 100-g basis only')
    rows = [row for row in data.get('foodNutrients', []) if row.get('nutrient', {}).get('id') == 1051]
    if len(rows) != 1:
        raise FoodEvidenceUnavailable('One unambiguous water measurement is required; missing does not mean zero')
    row = rows[0]
    if row['nutrient'].get('unitName') != 'g' or row['nutrient'].get('name') != 'Water':
        raise FoodEvidenceUnavailable('The expected water definition/gram units are missing')
    reported = _amount(row.get('amount'))
    minimum = _amount(row['min']) if row.get('min') is not None else None
    maximum = _amount(row['max']) if row.get('max') is not None else None
    if (minimum is not None and minimum > reported) or (maximum is not None and maximum < reported):
        raise FoodEvidenceUnavailable('Reported water statistics are inconsistent; no correction is invented')
    count = row.get('dataPoints')
    if count is not None and (type(count) is not int or count < 0):
        raise FoodEvidenceUnavailable('An available analysis count must be a nonnegative integer')
    names = []
    if data.get('scientificName'):
        names.append(('scientificName', data['scientificName']))
    for attribute in data.get('foodAttributes', []):
        if attribute.get('name') == 'Scientific Name':
            names.append((f'foodAttribute:{attribute.get("id")}', attribute.get('value')))
    return ReportedFoodWater(expected_fdc_id, expected_description, expected_sha256, reported,
        minimum, maximum, count, row.get('foodNutrientDerivation', {}).get('description'),
        tuple(names), data.get('footnote'))
