"""Conditional, non-overlapping wet-mass composition; no food/energy policy.

The caller supplies the constituent definitions, measurement provenance and
scope. Names do not establish digestibility, safety, sensory identity or
nutritional usefulness. An unspecified remainder stays uncharacterized.
Fractions are exact represented quantities, not claims of exact measurement.
"""
from dataclasses import dataclass
from fractions import Fraction

from personal_experience import _reference


@dataclass(frozen=True)
class MaterialComposition:
    # kg of each non-overlapping constituent per kg of the whole material,
    # including its water. NOT dry mass or monosaccharide-equivalent mass.
    wet_mass_fractions: tuple
    source_ref: str
    applicability: str
    constituent_basis_ref: str

    def __post_init__(self):
        for ref in (self.source_ref, self.applicability, self.constituent_basis_ref):
            _reference(ref)
        values, seen = [], set()
        for key, amount in self.wet_mass_fractions:
            _reference(key)
            if key in seen:
                raise ValueError('A constituent must not be counted twice')
            # Decimal strings are intentional decimal input, unlike binary
            # floats that silently approximate a published composition table.
            if type(amount) not in (str, int, Fraction):
                raise ValueError('Use explicit rational/decimal-string wet-mass fractions')
            amount = Fraction(amount)
            if amount < 0:
                raise ValueError('A constituent cannot have negative mass')
            seen.add(key)
            values.append((key, amount))
        values = tuple(sorted(values))
        if sum((amount for _, amount in values), Fraction(0)) > 1:
            raise ValueError('Constituent masses exceed the whole; no normalization is invented')
        object.__setattr__(self, 'wet_mass_fractions', values)

    @property
    def uncharacterized_fraction(self):
        return 1-sum((amount for _, amount in self.wet_mass_fractions), Fraction(0))

    def partition(self, mass_kg):
        mass = Fraction(mass_kg)
        if mass < 0:
            raise ValueError('A material portion cannot have negative mass')
        return ({key: mass*fraction for key, fraction in self.wet_mass_fractions},
                mass*self.uncharacterized_fraction)
