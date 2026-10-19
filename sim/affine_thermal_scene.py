"""Staged static physical reservoir fields; not attached to the simulation.

The explicit rectangle and two affine Kelvin fields describe externally
maintained conditions, not generated weather or a conserved atmosphere.
Every coefficient is supplied; no climate, human, radiation-geometry or
choice defaults are installed. Scene lookup is backend physics, not an
observation, feeling, comfort prediction or source of map knowledge.

Coordinates and coefficients use exact Fractions of their represented
inputs. A float is interpreted as its actual binary value; a decimal string
is interpreted as that exact decimal. Float temperature views are returned
only after the complete exact affine expression has been evaluated.
"""
from dataclasses import dataclass, field
from fractions import Fraction
import math


class ThermalSceneUnavailable(RuntimeError):
    """The requested position is outside this declared physical scene."""


def _reference(value):
    if type(value) is not str or not value.strip():
        raise ValueError("Explicit nonempty physical source and applicability references are required")
    return value


def _rational(value):
    if type(value) not in (int, float, str, Fraction):
        raise ValueError("Supply a finite represented scalar, not a callback, boolean or mutable object")
    if type(value) is float and not math.isfinite(value):
        raise ValueError("Spatial thermal quantities must be finite")
    try:
        return Fraction(value)
    except (ValueError, ZeroDivisionError, OverflowError) as exc:
        raise ValueError("Spatial thermal quantities must be finite exact rational representations") from exc


def _kelvin_view(value):
    if value <= 0:
        raise ValueError("The declared scene must have strictly positive absolute temperature everywhere")
    try:
        result = float(value)
    except OverflowError as exc:
        raise ValueError("The physical temperature exceeds the finite float interface") from exc
    if not math.isfinite(result) or result <= 0:
        raise ValueError("A positive finite temperature must remain representable; no clipping or heat pulse is supplied")
    return result


@dataclass(frozen=True)
class AffineKelvinField:
    """Exact affine coefficients relative to the scene's explicit origin.

    A gradient is a supplied reservoir field, not a human response gain.
    The reference origin need not lie inside the field's declared rectangle.
    """
    at_origin_kelvin: Fraction
    x_gradient_kelvin_per_m: Fraction
    z_gradient_kelvin_per_m: Fraction
    source_ref: str
    applicability: str

    def __post_init__(self):
        for name in ("at_origin_kelvin", "x_gradient_kelvin_per_m", "z_gradient_kelvin_per_m"):
            object.__setattr__(self, name, _rational(getattr(self, name)))
        _kelvin_view(self.at_origin_kelvin)
        _reference(self.source_ref)
        _reference(self.applicability)

    def _at(self, x, z, origin_x, origin_z):
        return (self.at_origin_kelvin + self.x_gradient_kelvin_per_m*(x-origin_x)
                + self.z_gradient_kelvin_per_m*(z-origin_z))


@dataclass(frozen=True)
class ThermalBoundarySnapshot:
    """Backend position and physical reservoir values, never private input."""
    x_m: Fraction
    z_m: Fraction
    air_kelvin_exact: Fraction
    radiant_kelvin_exact: Fraction
    air_temperature_kelvin: float
    radiant_temperature_kelvin: float
    source_ref: str
    applicability: str
    air_source_ref: str
    air_applicability: str
    radiant_source_ref: str
    radiant_applicability: str

    def __post_init__(self):
        for name in ("x_m", "z_m", "air_kelvin_exact", "radiant_kelvin_exact"):
            object.__setattr__(self, name, _rational(getattr(self, name)))
        for kind in ("air", "radiant"):
            expected = _kelvin_view(getattr(self, kind+"_kelvin_exact"))
            supplied = getattr(self, kind+"_temperature_kelvin")
            if type(supplied) is not float or supplied != expected:
                raise ValueError("A snapshot's float temperature must match its exact physical value")
        for name in ("source_ref", "applicability", "air_source_ref", "air_applicability",
                     "radiant_source_ref", "radiant_applicability"):
            _reference(getattr(self, name))


@dataclass(frozen=True, kw_only=True)
class AffineThermalScene:
    """Immutable, explicitly bounded, independent air and radiant fields.

    Affine extrema over a rectangle occur at its corners. Checking the four
    exact corner values therefore establishes positivity and finite float
    temperature views throughout the rectangle. It does not establish that
    the coefficients are real measured climate or that a body's exposure
    equals this field without an actual performed-trajectory connection.
    """
    x_min_m: Fraction
    x_max_m: Fraction
    z_min_m: Fraction
    z_max_m: Fraction
    origin_x_m: Fraction
    origin_z_m: Fraction
    air_field: AffineKelvinField
    radiant_field: AffineKelvinField
    source_ref: str
    applicability: str
    air_corner_extrema_kelvin: tuple = field(init=False)
    radiant_corner_extrema_kelvin: tuple = field(init=False)

    def __post_init__(self):
        for name in ("x_min_m", "x_max_m", "z_min_m", "z_max_m", "origin_x_m", "origin_z_m"):
            object.__setattr__(self, name, _rational(getattr(self, name)))
        if self.x_min_m >= self.x_max_m or self.z_min_m >= self.z_max_m:
            raise ValueError("The explicit physical rectangle needs positive width and height")
        if type(self.air_field) is not AffineKelvinField or type(self.radiant_field) is not AffineKelvinField:
            raise ValueError("Two explicitly supplied typed physical fields are required")
        _reference(self.source_ref)
        _reference(self.applicability)
        for kind, law in (("air", self.air_field), ("radiant", self.radiant_field)):
            values = tuple(law._at(x, z, self.origin_x_m, self.origin_z_m)
                           for x in (self.x_min_m, self.x_max_m)
                           for z in (self.z_min_m, self.z_max_m))
            for value in values:
                _kelvin_view(value)
            object.__setattr__(self, kind+"_corner_extrema_kelvin", (min(values), max(values)))

    def boundary_at(self, x_m, z_m):
        """Pure backend lookup at an actual represented position.

        Inclusive exact edges; no clipping, extrapolation, cell-center lookup,
        time argument, path selection, side effect or delivered observation.
        """
        x, z = _rational(x_m), _rational(z_m)
        if not (self.x_min_m <= x <= self.x_max_m and self.z_min_m <= z <= self.z_max_m):
            raise ThermalSceneUnavailable("Position is outside the explicit spatial thermal domain; no replacement bath is invented")
        air = self.air_field._at(x, z, self.origin_x_m, self.origin_z_m)
        radiant = self.radiant_field._at(x, z, self.origin_x_m, self.origin_z_m)
        return ThermalBoundarySnapshot(x, z, air, radiant, _kelvin_view(air), _kelvin_view(radiant),
                                       self.source_ref, self.applicability,
                                       self.air_field.source_ref, self.air_field.applicability,
                                       self.radiant_field.source_ref, self.radiant_field.applicability)
