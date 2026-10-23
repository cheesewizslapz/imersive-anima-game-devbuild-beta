"""Chosen local motor movement, not route selection or a human movement policy.

Conditional kinematics only: profiles and starting pose are explicit inputs.
No default speed, compass knowledge, fatigue formula, daily distance or route
finder is supplied. Terrain follows the same bilinear surface as sight.
Water/ice, unrepresented ground and an exceeded profile domain STOP THE ENGINE
as missing models; they are not invisible walls or knowledge sent to a mind.
"""
from dataclasses import dataclass
from fractions import Fraction
import math

from personal_experience import _reference
from terrain_sight import TerrainSight, number


class MotionModelUnavailable(RuntimeError):
    pass


def finite(value):
    value = float(value)
    if not math.isfinite(value):
        raise ValueError("Motor geometry requires finite values")
    return value


@dataclass(frozen=True)
class MotorProfile:
    horizontal_speed_m_s: float
    turning_radians_s: float
    max_path_grade: float
    max_load_kg: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        for key in ("horizontal_speed_m_s", "turning_radians_s", "max_path_grade", "max_load_kg"):
            value = finite(getattr(self, key))
            if value <= 0:
                raise ValueError("Conditional motor profile values must be positive")
            object.__setattr__(self, key, value)
        _reference(self.source_ref)
        _reference(self.applicability)


@dataclass
class MotorState:
    x_m: float
    z_m: float
    heading_radians: float
    profile: MotorProfile

    def __post_init__(self):
        self.x_m, self.z_m = finite(self.x_m), finite(self.z_m)
        self.heading_radians = finite(self.heading_radians) % math.tau
        if not isinstance(self.profile, MotorProfile):
            raise ValueError("A separately supplied conditional motor profile is required")


@dataclass(frozen=True)
class Motion:
    key: str
    choice_ref: str
    start_x_m: float
    start_z_m: float
    start_heading_radians: float
    distance_m: float
    angle_radians: float
    duration_seconds: float
    profile: MotorProfile

    def pose(self, performed_seconds):
        fraction = min(1., max(0., performed_seconds / self.duration_seconds))
        heading = (self.start_heading_radians + self.angle_radians * fraction) % math.tau
        if heading >= math.tau:
            heading = 0.   # (-tiny) % tau rounds to tau in floating point; a heading is in [0, tau)
        return (self.start_x_m + math.cos(self.start_heading_radians) * self.distance_m * fraction,
                self.start_z_m + math.sin(self.start_heading_radians) * self.distance_m * fraction,
                heading)


def checked_straight_ground(world, start, stop, *, profile, load_kg):
    """Validate this physical model's domain without assigning another route.

    This is not a person's perception of obstacles. Profile-domain failure
    must halt a diagnostic, rather than giving the chooser remote knowledge.
    Checking all represented intervals avoids jumping across narrow cells.
    """
    if load_kg > profile.max_load_kg:
        raise MotionModelUnavailable("No represented movement process for this load")
    surface = TerrainSight.from_land(world, earth_radius_m=None)
    x0, z0 = map(number, start)
    x1, z1 = map(number, stop)
    u0, v0 = surface._grid(x0, z0)
    u1, v1 = surface._grid(x1, z1)
    breaks = {Fraction(0), Fraction(1)}
    # Cell-centre lines partition bilinear polynomials; half lines partition
    # the actual source cells used for water/ice contact checks.
    for a, b in ((u0, u1), (v0, v1)):
        if a != b:
            for k in range(math.floor(2 * min(a, b)) + 1, math.ceil(2 * max(a, b))):
                t = (Fraction(k, 2) - a) / (b - a)
                if 0 < t < 1:
                    breaks.add(t)
    def cell_at(t):
        return world.cell_of(float(x0 + (x1-x0)*t), float(z0 + (z1-z0)*t))
    def check_cell(cell):
        if (world.land.hydro.water_frac[cell] > 0 or world.land.ice_thickness[cell] > 0):
            raise MotionModelUnavailable("Water/ice crossing physics is not represented by this ground profile")
    check_cell(cell_at(Fraction(0)))
    check_cell(cell_at(Fraction(1)))
    horizontal_length = math.hypot(float(x1-x0), float(z1-z0))
    points = sorted(breaks)
    for lo, hi in zip(points, points[1:]):
        check_cell(cell_at((lo+hi)/2))
        if horizontal_length == 0:
            continue
        def h(t):
            return surface._height(x0 + (x1-x0)*t, z0 + (z1-z0)*t)
        left, middle, right = h(lo), h((lo+hi)/2), h(hi)
        a, b = 2*(left+right-2*middle), 4*middle-3*left-right
        max_derivative = max(abs(b), abs(2*a+b))
        grade = float(max_derivative / (hi-lo)) / horizontal_length
        if grade > profile.max_path_grade:
            raise MotionModelUnavailable("Path grade is outside this supplied motor model's validity")
    return surface
