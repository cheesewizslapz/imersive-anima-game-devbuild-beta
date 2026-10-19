"""Conditional symmetric Wiener first passage; no human policy or defaults.

dX = drift*dt + noise_sd*dW, X(0)=0, absorbing boundaries +/- bound.
The image/Fourier densities follow Drugowitsch 2016, doi:10.1038/srep20490.
The one-sided hitting-time envelope here is an independently derived variant,
not that paper's optimized proposal implementation. Floating arithmetic and
finite random streams are approximations; no exact-real sampling claim.
"""
import copy
from dataclasses import dataclass
from fractions import Fraction
import math

from sim_rng import Stream


class PassageUnavailable(RuntimeError):
    pass


@dataclass(frozen=True)
class PassageSample:
    seconds: float
    upper_boundary: bool


def _finite(value):
    if type(value) not in (int, float):
        raise ValueError('Supply plain finite numerical diffusion values')
    try:
        value = float(value)
    except OverflowError as exc:
        raise ValueError('Supply representable diffusion values') from exc
    if not math.isfinite(value):
        raise ValueError('Supply finite diffusion values')
    return value


def _open_unit(rng):
    value = rng.random()
    while value == 0.:
        value = rng.random()
    return value


def _accept_ratio(t, uniform):
    """g_0,upper(t) / unrestricted one-sided h_0(t), alternating bounds.

The series switch at normalized t=1 selects a numerical representation;
it is not a biological duration or a decision deadline.
"""
    if not math.isfinite(t) or t <= 0. or not 0. < uniform < 1.:
        raise PassageUnavailable('Unrepresentable proposal or open uniform')
    if t <= 1.:
        coefficient = -2./t
    else:
        log_a = (math.log(math.pi/4.) + .5*math.log(2.*math.pi)
                 + 1.5*math.log(t) + .5/t - (math.pi**2/8.)*t)
        log_u = math.log(uniform)
        if log_u > log_a:
            return False
        uniform = math.exp(log_u-log_a)
        coefficient = -(math.pi**2/2.)*t
    total, lower, upper, k = 1., 0., 1., 1
    while True:
        term = (2*k+1)*math.exp(coefficient*k*(k+1))
        updated = total-term if k % 2 else total+term
        if k % 2:
            lower = updated
        else:
            upper = updated
        if uniform < lower:
            return True
        if uniform > upper:
            return False
        if term == 0. or updated == total:
            raise PassageUnavailable('Floating series bounds cannot resolve this sample')
        total, k = updated, k+1


def _normalized_sample(rng, mu):
    """Mutates only its supplied private preview stream. mu >= 0.

The first +1 hit of an unrestricted drift-mu process envelopes the joint
first exit at +1. Its image-density acceptance ratio is independent of mu.
The envelope's mass factor is 1+exp(-2*mu), hence >=1/2 acceptance in reals.
"""
    while True:
        z = rng.gauss(0., 1.)
        y = z*z
        if y == 0.:
            continue
        if mu == 0.:
            t = 1./y
        else:
            # Roots of y=(mu*t-1)^2/t; rationalized small root avoids
            # catastrophic subtraction. The Jacobian supplies the mixture.
            denominator = mu+y/2.+math.sqrt(y)*math.sqrt(mu+y/4.)
            t = 1./denominator
            if _open_unit(rng) > 1./(1.+mu*t):
                t = float(Fraction(1)/(Fraction(mu)**2*Fraction(t)))
        if _accept_ratio(t, _open_unit(rng)):
            return t


def preview_passage(rng, *, drift, noise_sd, bound):
    """Return sample + advanced clone; preflight never consumes original RNG.

Only constant coefficients, centered start and symmetric fixed boundaries
are supported. No elapsed observation steps or inserted thinking interval.
"""
    if type(rng) is not Stream:
        raise ValueError('Supply a separately owned simulation stream')
    drift, noise_sd, bound = map(_finite, (drift, noise_sd, bound))
    if noise_sd <= 0. or bound <= 0.:
        raise ValueError('Positive explicit diffusion noise and boundary required')
    preview = copy.deepcopy(rng)
    try:
        mu_exact = Fraction(drift)*Fraction(bound)/Fraction(noise_sd)**2
        mu = float(abs(mu_exact))
        if not math.isfinite(mu) or (mu_exact and mu == 0.) or not math.isfinite(2.*mu):
            raise PassageUnavailable('Normalized drift is not representable')
        t = _normalized_sample(preview, mu)
        seconds = float(Fraction(t)*(Fraction(bound)/Fraction(noise_sd))**2)
        if not math.isfinite(seconds) or seconds <= 0.:
            raise PassageUnavailable('First passage is outside representable time')
        # In the centered symmetric model, side and passage time are independent.
        log_small = -2.*mu-math.log1p(math.exp(-2.*mu))
        rare_side = math.log(_open_unit(preview)) < log_small
        upper = (not rare_side) if drift >= 0. else rare_side
    except (OverflowError, ZeroDivisionError) as exc:
        raise PassageUnavailable('Diffusion arithmetic is outside this numerical model') from exc
    return PassageSample(seconds, upper), preview
