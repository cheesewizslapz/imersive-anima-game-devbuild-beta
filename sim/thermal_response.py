"""Conditional human local thermal-report prediction, not comfort or choice.

Zhang et al. Part I, DOI 10.1016/j.buildenv.2009.06.018, equations 3-5.
Inputs must come from actual OWNED skin/core thermal state. Environmental air,
core temperature and local skin temperature are not interchangeable. Explicit
neutral references are calibration observations, not a goal or an instruction.
No profile, founder baseline, biological noise, attention or work is installed.

The static logistic approaches the experiment's -4 to +4 cold/warm coordinate;
the added dynamic terms can exceed it. No final clipping rule was established
in the inspected source, so this module returns the raw finite prediction.
This empirical response candidate is not an exact person's feeling or a model
of hedonic comfort. Its sedentary human domain must not be silently expanded.
"""
from dataclasses import dataclass
from fractions import Fraction
import math
import sys

from personal_experience import _reference


class ThermalResponseUnavailable(RuntimeError):
    pass


def _finite(value, label):
    if type(value) not in (int, float):
        raise ValueError(f'An explicit finite {label} is required')
    try:
        result = float(value)
    except OverflowError as exc:
        raise ValueError(f'An explicit finite {label} is required') from exc
    if not math.isfinite(result):
        raise ValueError(f'An explicit finite {label} is required')
    return result


def _temperature(value):
    value = _finite(value, 'physical temperature in Celsius')
    if value <= -273.15:
        raise ValueError('Physical tissue temperature must be above absolute zero')
    return value


def _as_represented_float(value):
    try:
        result = float(value)
    except OverflowError as exc:
        raise ThermalResponseUnavailable('The conditional thermal response is not representable') from exc
    if not math.isfinite(result) or (value and result == 0.):
        raise ThermalResponseUnavailable('The conditional thermal response is not representable')
    return result


@dataclass(frozen=True)
class SkinMeanBasis:
    """Declared measurement weighting, never an invented uniform body mean.

Weights are explicit decimal/rational quantities and must sum exactly to one.
Float weights, when supplied, use their displayed decimal values rather than
silently rescaling their sum. Names and source metadata do not themselves
prove compatibility with a human calibration protocol.
"""
    reference: str
    weights: tuple
    source_ref: str
    applicability: str

    def __post_init__(self):
        for name in ('reference', 'source_ref', 'applicability'):
            _reference(getattr(self, name))
        if type(self.weights) is not tuple or not self.weights:
            raise ValueError('Supply an immutable explicit skin measurement basis')
        weights, names = [], set()
        for item in self.weights:
            if type(item) is not tuple or len(item) != 2:
                raise ValueError('Each skin measurement requires a site and weight')
            site, weight = item
            _reference(site)
            if site in names or type(weight) not in (int, float, str, Fraction):
                raise ValueError('Skin sites must be unique with explicit positive weights')
            try:
                weight = Fraction(str(weight)) if type(weight) is float else Fraction(weight)
            except (ValueError, ZeroDivisionError, OverflowError) as exc:
                raise ValueError('A finite positive rational skin weight is required') from exc
            if weight <= 0:
                raise ValueError('A finite positive rational skin weight is required')
            names.add(site)
            weights.append((site, weight))
        if sum((weight for _, weight in weights), Fraction(0)) != 1:
            raise ValueError('Skin measurement weights must sum exactly to one; no normalization is invented')
        object.__setattr__(self, 'weights', tuple(weights))

    def mean(self, temperatures):
        if type(temperatures) is not dict or set(temperatures) != {site for site, _ in self.weights}:
            raise ValueError('Every declared skin measurement is required, with no substitute or extra site')
        values = {site: _temperature(value) for site, value in temperatures.items()}
        result = sum((weight*Fraction(values[site]) for site, weight in self.weights), Fraction(0))
        return _as_represented_float(result)


@dataclass(frozen=True)
class ThermalResponseInput:
    site: str
    local_skin_celsius: float
    mean_skin_celsius: float
    skin_rate_celsius_per_second: float
    core_rate_celsius_per_second: float
    measurement_basis_ref: str

    def __post_init__(self):
        _reference(self.site)
        _reference(self.measurement_basis_ref)
        for name in ('local_skin_celsius', 'mean_skin_celsius'):
            object.__setattr__(self, name, _temperature(getattr(self, name)))
        for name in ('skin_rate_celsius_per_second', 'core_rate_celsius_per_second'):
            object.__setattr__(self, name, _finite(getattr(self, name), 'physical temperature rate in Celsius/second'))


@dataclass(frozen=True)
class ThermalResponseProfile:
    site: str
    local_neutral_celsius: float
    mean_neutral_celsius: float
    c1_cold: float
    k1_cold: float
    c1_warm: float
    k1_warm: float
    c2_cooling: float
    c2_warming: float
    c3_core: float
    source_ref: str
    applicability: str
    measurement_basis_ref: str

    def __post_init__(self):
        for name in ('site', 'source_ref', 'applicability', 'measurement_basis_ref'):
            _reference(getattr(self, name))
        for name in ('local_neutral_celsius', 'mean_neutral_celsius'):
            object.__setattr__(self, name, _temperature(getattr(self, name)))
        for name in ('c1_cold', 'k1_cold', 'c1_warm', 'k1_warm', 'c2_cooling', 'c2_warming', 'c3_core'):
            object.__setattr__(self, name, _finite(getattr(self, name), 'declared thermal-response coefficient'))

    def predict(self, inputs):
        if type(inputs) is not ThermalResponseInput:
            raise ValueError('An explicit typed physical thermal input is required')
        if inputs.site != self.site or inputs.measurement_basis_ref != self.measurement_basis_ref:
            raise ValueError('The physical site and declared measurement basis must match this response profile')
        # Exact arithmetic for the finite declared affine combinations prevents
        # intermediate floating overflow/cancellation from changing the law.
        local = Fraction(inputs.local_skin_celsius)-Fraction(self.local_neutral_celsius)
        mean = Fraction(inputs.mean_skin_celsius)-Fraction(self.mean_neutral_celsius)
        c1, k1 = ((self.c1_cold, self.k1_cold) if local < 0
                  else (self.c1_warm, self.k1_warm))
        exponent = Fraction(c1)*local+Fraction(k1)*(local-mean)
        # 4*tanh(x/2) is algebraically 8*sigmoid(x)-4. Do not round x/2
        # while x is subnormal: that can lose a representable final 2*x.
        # At |x| <= the minimum normal float, the omitted fifth-order term
        # is far below the minimum float resolution. Keep the leading cubic
        # exactly too: if dynamic terms cancel 2*x, the actual response is
        # nonzero/unrepresentable, rather than a newly invented neutral zero.
        # This is a numerical-resolution branch, not a biological threshold.
        if abs(exponent) <= Fraction(sys.float_info.min):
            static = 2*exponent-exponent**3/6
        else:
            # A huge exponent has a representable floating asymptote; that
            # numerical limit does not clip the additive dynamic response.
            try:
                static = 4.*math.tanh(float(exponent/2))
            except OverflowError:
                static = 4. if exponent > 0 else -4.
        c2 = self.c2_cooling if inputs.skin_rate_celsius_per_second < 0 else self.c2_warming
        result = (Fraction(static)+Fraction(c2)*Fraction(inputs.skin_rate_celsius_per_second)
                  +Fraction(self.c3_core)*Fraction(inputs.core_rate_celsius_per_second))
        if result == 0 and exponent != 0:
            # Cancellation of a rounded transcendental value does not prove
            # cancellation of the underlying law for a nonzero exact input.
            raise ThermalResponseUnavailable('Cancellation needs more numerical precision; no neutral prediction supplied')
        return _as_represented_float(result)


def published_hand_profile(*, site, local_neutral_celsius, mean_neutral_celsius,
                           measurement_basis_ref, applicability):
    """Opt-in candidate using Part-I Tables 1/2 BACK-OF-HAND coefficients.

Caller supplies both neutral references and an explicitly compatible mean
basis. This does not establish calibration of that basis, an individual or
an arbitrary hand site. No founder receives this profile automatically.
"""
    if site not in ('hand-dorsum', 'left-hand-dorsum', 'right-hand-dorsum'):
        raise ValueError('Published coefficients concern the back of a hand, not another site')
    return ThermalResponseProfile(site, local_neutral_celsius, mean_neutral_celsius,
        .2, .15, .45, .15, 19., 46., 0.,
        'https://doi.org/10.1016/j.buildenv.2009.06.018',
        applicability, measurement_basis_ref)
