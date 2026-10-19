"""Finite world-owned plant-part wet mass, not inferred food-energy stocks.

Initial matter and identity require explicit provenance and applicability.
No generation, growth, regrowth, processing, edibility, discovery or choice
model is supplied. Exact amounts preserve the represented model, not exact
knowledge of biology. Collection kinetics still require a scoped profile.
"""
from dataclasses import dataclass
from fractions import Fraction
import math

from action_execution import ElapsedClockUnavailable
from personal_experience import _reference


class PlantMatterUnavailable(RuntimeError):
    pass


def amount(value):
    if type(value) not in (int, str, Fraction):
        raise ValueError('An explicit rational or decimal-string wet mass is required')
    result = Fraction(value)
    if result < 0:
        raise ValueError('Plant wet mass cannot be negative')
    try:
        finite = math.isfinite(float(result))
    except OverflowError:
        finite = False
    if not finite:
        raise PlantMatterUnavailable('Plant wet mass exceeds the represented physical range')
    return result


def event_at(now, duration):
    """Ceiling of an exact physical intersection, never an earlier event."""
    duration = Fraction(duration)
    exact = Fraction(now)+duration
    try:
        end = float(exact)
    except OverflowError as exc:
        raise ElapsedClockUnavailable('Plant-mass event exceeds the represented clock') from exc
    if duration <= 0 or not math.isfinite(end) or end <= now:
        raise ElapsedClockUnavailable('The clock cannot resolve this plant-mass event; no minimum time or altered rate is invented')
    if Fraction(end) < exact:
        end = math.nextafter(end, math.inf)
    if not math.isfinite(end):
        raise ElapsedClockUnavailable('Plant-mass event exceeds the represented clock')
    return end


@dataclass(frozen=True)
class PlantPartIdentity:
    taxon_ref: str
    part: str
    preparation: str
    source_ref: str
    applicability: str

    def __post_init__(self):
        for value in (self.taxon_ref, self.part, self.preparation, self.source_ref, self.applicability):
            _reference(value)


@dataclass(frozen=True)
class InitialPlantPart:
    key: str
    cell: tuple
    material: object
    wet_mass_kg: Fraction
    source_ref: str
    applicability: str

    def __post_init__(self):
        from embodied_actions import Material
        for value in (self.key, self.source_ref, self.applicability):
            _reference(value)
        cell = tuple(self.cell)
        if len(cell) != 2 or any(type(v) is not int or v < 0 for v in cell):
            raise ValueError('An explicit physical grid cell is required')
        if (type(self.material) is not Material or self.material.unit != 'kg'
                or self.material.mass_kg_per_unit != 1. or self.material.plant_part is None):
            raise ValueError('Plant matter requires a named part in physical kg, not an energy-budget conversion')
        object.__setattr__(self, 'cell', cell)
        object.__setattr__(self, 'wet_mass_kg', amount(self.wet_mass_kg))


class PlantMatter:
    """Explicit initial world state; there is no refill/reset/insert API.

    Future biological changes require represented growth, loss and processing
    mechanisms. This finite store must not be described as that ecology model.
    """
    def __init__(self, parts, *, world, source_ref, applicability):
        _reference(source_ref)
        _reference(applicability)
        if world is None:
            raise ValueError('Physical plant matter requires its owning world')
        self.world = world
        self.source_ref, self.applicability = source_ref, applicability
        definitions = {}
        for part in parts:
            if type(part) is not InitialPlantPart or part.key in definitions:
                raise ValueError('Distinct explicitly defined initial plant parts are required')
            for other in definitions.values():
                if other.material.key == part.material.key and other.material != part.material:
                    raise ValueError('One plant material key cannot change its physical identity')
            definitions[part.key] = part
        self._definitions = definitions
        self._remaining = {key: part.wet_mass_kg for key, part in definitions.items()}
        self._removed = {key: Fraction(0) for key in definitions}

    def source(self, key):
        if key not in self._definitions:
            raise PlantMatterUnavailable('The world has no such physical plant-part stock')
        return PlantMassStock(self, key)

    def audit_state(self):
        return dict(source_ref=self.source_ref, applicability=self.applicability,
            remaining_wet_mass_kg_exact={key: str(self.source(key).quantity) for key in sorted(self._remaining)},
            growth_model_supplied=False, food_energy_to_mass_conversion_supplied=False)


@dataclass(frozen=True)
class HarvestPlan:
    allocations: tuple
    total: Fraction
    added_mass_time: tuple


class PlantMassStock:
    """View of one existing world-owned part, with exact kg debit."""
    def __init__(self, inventory, key):
        self.inventory, self.key = inventory, key

    @property
    def definition(self):
        return self.inventory._definitions[self.key]

    @property
    def cell(self):
        return self.definition.cell

    @property
    def material(self):
        return self.definition.material

    @property
    def field_name(self):
        return 'physical-plant-part'

    @property
    def quantity(self):
        value = self.inventory._remaining[self.key]
        removed = self.inventory._removed[self.key]
        if (type(value) is not Fraction or type(removed) is not Fraction or min(value, removed) < 0
                or value+removed != self.definition.wet_mass_kg):
            raise PlantMatterUnavailable('Plant stock changed outside the represented mass model')
        return value

    def preview_debit(self, requested):
        if type(requested) is not Fraction or requested < 0 or requested > self.quantity:
            raise PlantMatterUnavailable('An exact available plant-mass debit is required')
        return requested

    def debit(self, requested):
        removed = self.preview_debit(requested)
        self.inventory._remaining[self.key] -= removed
        self.inventory._removed[self.key] += removed
        return removed

    def plan_harvest(self, members, *, elapsed, free_mass):
        """Exact joint constant-flow transfer, including physical event slivers.

        Individual carrying profiles can be reached between floating clock
        timestamps. Other flows continue until the represented timestamp; no
        extra mass, first-actor priority or scaled collection rate is invented.
        """
        duration = Fraction(elapsed)
        if duration <= 0:
            raise ValueError('Harvest needs positive actual elapsed time')
        rates = {person: Fraction(rate) for person, rate in members}
        if len(rates) != len(members) or any(r <= 0 for r in rates.values()):
            raise ValueError('Distinct positive physical collector rates are required')
        capacities = {person: Fraction(free_mass[person]) for person in rates}
        if any(v < 0 for v in capacities.values()):
            raise PlantMatterUnavailable('Cargo exceeds the supplied physical carrying profile')
        collected = {person: Fraction(0) for person in rates}
        integrated = dict(collected)
        remaining, at = self.quantity, Fraction(0)
        while remaining and at < duration:
            active = {p: r for p, r in rates.items() if capacities[p] > 0}
            if not active:
                break
            total_rate = sum(active.values(), Fraction(0))
            dt = min(duration-at, remaining/total_rate,
                     min(capacities[p]/r for p, r in active.items()))
            assert dt > 0
            for person, rate in active.items():
                taken = rate*dt
                collected[person] += taken
                capacities[person] -= taken
                integrated[person] += taken*(duration-at-dt/2)
                remaining -= taken
            at += dt
        total = sum(collected.values(), Fraction(0))
        assert total == self.quantity-remaining
        return HarvestPlan(tuple(sorted(collected.items())), total, tuple(sorted(integrated.items())))
