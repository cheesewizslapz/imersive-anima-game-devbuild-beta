"""Necessary terrain line-of-sight, NOT visual detection or recognition.

The represented surface is piecewise bilinear through cell-centre heights.
Each ray interval is tested at its true quadratic extremum, not an arbitrary
sampling distance. Fractions avoid a floating-point clearance fudge.

An explicitly supplied radius adds a parabolic curvature approximation.
None explicitly selects a planar diagnostic. No sight-range default, acuity,
attention, vegetation, darkness, refraction or ability to identify is supplied.
Nothing in this module writes observations or selects an action.
"""
from dataclasses import dataclass
from fractions import Fraction
import math

import numpy as np


def number(value):
    value = float(value)
    if not math.isfinite(value):
        raise ValueError("Geometry needs finite coordinates")
    return Fraction(value)


class OutsideTerrainModel(ValueError):
    pass


@dataclass(frozen=True)
class SightPoint:
    x_m: float
    z_m: float
    height_m: float


@dataclass(frozen=True)
class EyeGeometry:
    height_above_ground_m: float
    source_ref: str

    def __post_init__(self):
        if (not math.isfinite(self.height_above_ground_m) or self.height_above_ground_m <= 0
                or not isinstance(self.source_ref, str) or not self.source_ref.strip()):
            raise ValueError("Eye height needs a positive measured/profile value and provenance")


@dataclass(frozen=True)
class SightLine:
    geometrically_clear: bool
    obstruction_fraction: float | None
    model: str


class TerrainSight:
    def __init__(self, heights, *, cell_m, origin_x_m, origin_z_m, earth_radius_m):
        self.heights = np.asarray(heights)
        if self.heights.ndim != 2 or min(self.heights.shape) < 2 or not np.isfinite(self.heights).all():
            raise ValueError("A finite height field with at least two nodes per side is required")
        self.cell = number(cell_m)
        if self.cell <= 0:
            raise ValueError("Cell spacing must be positive")
        self.origin_x, self.origin_z = number(origin_x_m), number(origin_z_m)
        self.radius = None if earth_radius_m is None else number(earth_radius_m)
        if self.radius is not None and self.radius <= 0:
            raise ValueError("Curvature radius must be positive")
        self.model = "piecewise-bilinear terrain; " + ("planar" if self.radius is None else "parabolic curvature approximation")

    @classmethod
    def from_land(cls, world, *, earth_radius_m):
        return cls(world.land.surface_height, cell_m=world.CELL,
                   origin_x_m=-world.HALF + world.CELL / 2,
                   origin_z_m=-world.HALF + world.CELL / 2, earth_radius_m=earth_radius_m)

    def _grid(self, x, z):
        u, v = (x - self.origin_x) / self.cell, (z - self.origin_z) / self.cell
        rows, cols = self.heights.shape
        if not (0 <= u <= cols - 1 and 0 <= v <= rows - 1):
            raise OutsideTerrainModel("No represented terrain here; do not turn missing geometry into clear sight or physical blindness")
        return u, v

    def _height(self, x, z):
        u, v = self._grid(x, z)
        rows, cols = self.heights.shape
        c, r = min(u.numerator // u.denominator, cols - 2), min(v.numerator // v.denominator, rows - 2)
        fu, fv = u - c, v - r
        a, b = number(self.heights[r, c]), number(self.heights[r, c + 1])
        d, e = number(self.heights[r + 1, c]), number(self.heights[r + 1, c + 1])
        return (1-fv) * ((1-fu)*a + fu*b) + fv*((1-fu)*d + fu*e)

    def height_at(self, x_m, z_m):
        return float(self._height(number(x_m), number(z_m)))

    def trace(self, observer, target):
        x0, z0, h0 = map(number, (observer.x_m, observer.z_m, observer.height_m))
        x1, z1, h1 = map(number, (target.x_m, target.z_m, target.height_m))
        u0, v0 = self._grid(x0, z0)
        u1, v1 = self._grid(x1, z1)
        if h0 <= self._height(x0, z0):
            raise ValueError("The observer eye must be above the represented surface")
        if h1 < self._height(x1, z1):
            return SightLine(False, 1., self.model)
        breaks = {Fraction(0), Fraction(1)}
        for start, stop in ((u0, u1), (v0, v1)):
            if start == stop:
                continue
            for k in range(math.floor(min(start, stop)) + 1, math.ceil(max(start, stop))):
                t = (k - start) / (stop - start)
                if 0 < t < 1:
                    breaks.add(t)
        distance_squared = (x1-x0)**2 + (z1-z0)**2
        curvature = Fraction(0) if self.radius is None else distance_squared / (2*self.radius)
        def obstruction(t):
            ground = self._height(x0 + t*(x1-x0), z0 + t*(z1-z0))
            ray = h0 + t*(h1-h0)
            return ground - ray + curvature*t*(1-t)
        points = sorted(breaks)
        for start, end in zip(points, points[1:]):
            left, middle, right = obstruction(start), obstruction((start+end)/2), obstruction(end)
            # In local interval coordinates f(v)=a*v^2+b*v+c.
            a, b = 2*(left+right-2*middle), 4*middle-3*left-right
            candidates = [(left, start), (right, end)]
            if a < 0:
                vertex = -b/(2*a)
                if 0 < vertex < 1:
                    candidates.append((a*vertex**2 + b*vertex + left, start + vertex*(end-start)))
            highest, at = max(candidates)
            if highest > 0:
                return SightLine(False, float(at), self.model)
        return SightLine(True, None, self.model)
