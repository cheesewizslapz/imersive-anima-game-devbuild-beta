"""Conditional static circular contact mechanics, not a feeling or hand model.

Flat rigid frictionless circular contact on a homogeneous isotropic linear
elastic half-space. Only normal stress on the central axis is represented.
The mathematical specialization is independently derived and checked by
integrating the point-force solution over the flat-punch traction boundary.
See research packet section 44 for source access and transfer limits.
No TouchSim code, skin parameters, nerve model or choice policy is imported.
"""
from dataclasses import dataclass
from fractions import Fraction
import math

from personal_experience import _reference


class ContactModelUnavailable(RuntimeError):
    pass


def _exact_nonnegative(value):
    if type(value) not in (int, float, str, Fraction):
        raise ValueError('An explicit nonnegative represented physical quantity is required')
    result = Fraction(value)
    if result < 0:
        raise ValueError('A negative physical quantity cannot become zero by rounding')
    return result


def _length(value, *, allow_zero):
    if type(value) not in (int, float, Fraction):
        raise ValueError('An explicit finite length in metres is required')
    if value < 0:
        raise ValueError('A negative physical depth/radius cannot become zero by rounding')
    result = float(value)
    if not math.isfinite(result) or result < 0 or (not allow_zero and result == 0):
        raise ValueError('A finite supported contact radius/depth is required')
    if Fraction(value) != 0 and result == 0:
        raise ContactModelUnavailable('The contact geometry is below numerical resolution; no replacement size is supplied')
    return result


def axis_normal_stress_pa(*, force_newtons, radius_m, depth_m):
    """Compressive-positive axial stress for the stated flat-punch boundary.

    sigma = F*(a*a+3*z*z)/(2*pi*(a*a+z*z)**2).
    Quantities are SI. Exact represented products avoid spurious overflow or
    loss of a real force before the final conversion; pi is math.pi. This is
    not an exact biological field or an off-axis/dynamic/frictional solution.
    """
    force = _exact_nonnegative(force_newtons)
    radius, depth = _length(radius_m, allow_zero=False), _length(depth_m, allow_zero=True)
    a2, z2 = Fraction(radius)**2, Fraction(depth)**2
    stress = force*(a2+3*z2)/(2*Fraction(math.pi)*(a2+z2)**2)
    try:
        result = float(stress)
    except OverflowError as exc:
        raise ContactModelUnavailable('The represented stress exceeds numerical range; no clipping is supplied') from exc
    if not math.isfinite(result) or (stress and result == 0):
        raise ContactModelUnavailable('The represented stress cannot be resolved; no zero or clipped pressure is fabricated')
    return result


@dataclass(frozen=True)
class StaticCircularContact:
    """Explicit geometry/load-sharing boundary, never inferred from inventory.

    Source/applicability records must justify this condition before any
    production transfer. A diagnostic declaration alone does not establish
    real hand posture, grip, skin properties, contact formation or sensation.
    """
    radius_m: float
    carried_force_fraction: Fraction
    configuration_ref: str
    medium_scope_ref: str
    source_ref: str
    applicability: str

    def __post_init__(self):
        object.__setattr__(self, 'radius_m', _length(self.radius_m, allow_zero=False))
        fraction = _exact_nonnegative(self.carried_force_fraction)
        if fraction > 1:
            raise ValueError('A carried-force contribution cannot exceed the stated carried load')
        object.__setattr__(self, 'carried_force_fraction', fraction)
        for name in ('configuration_ref', 'medium_scope_ref', 'source_ref', 'applicability'):
            _reference(getattr(self, name))

    def carried_force_newtons(self, carried_mass_kg, gravity_m_s2):
        mass = _exact_nonnegative(carried_mass_kg)
        gravity = _exact_nonnegative(gravity_m_s2)
        if gravity == 0:
            raise ValueError('This supported-load boundary requires explicit positive world gravity')
        return mass*gravity*self.carried_force_fraction

    def audit_for_carried_mass(self, carried_mass_kg, *, gravity_m_s2, depth_m):
        force = self.carried_force_newtons(carried_mass_kg, gravity_m_s2)
        stress = axis_normal_stress_pa(force_newtons=force, radius_m=self.radius_m, depth_m=depth_m)
        return dict(normal_force_newtons_exact=str(force), axis_normal_stress_pa=stress,
                    radius_m=self.radius_m, depth_m=float(depth_m),
                    carried_force_fraction_exact=str(self.carried_force_fraction),
                    configuration_ref=self.configuration_ref, medium_scope_ref=self.medium_scope_ref,
                    source_ref=self.source_ref, applicability=self.applicability,
                    force_source='Actual carried matter contribution under explicit static load sharing',
                    physical_domain='On-axis, quasistatic, frictionless flat circular punch, homogeneous isotropic linear-elastic half-space',
                    conditional_mechanics_only=True, contact_formation_or_posture_dynamics_supplied=False,
                    complete_body_weight_or_contact_dynamics_supplied=False,
                    receptor_felt_touch_identity_or_action_supplied=False)
