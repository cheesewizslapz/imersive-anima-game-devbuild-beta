"""Conditional equation checks; synthetic physical states are not human fits."""
import copy
from dataclasses import FrozenInstanceError, replace
from fractions import Fraction
import math
import pickle

import pytest

from thermal_response import (SkinMeanBasis, ThermalResponseInput, ThermalResponseProfile,
                              ThermalResponseUnavailable, published_hand_profile)


def profile():
    return published_hand_profile(site='left-hand-dorsum', local_neutral_celsius=33.,
        mean_neutral_celsius=34., measurement_basis_ref='synthetic-mean',
        applicability='Synthetic software scene; supplied baselines/basis are not human calibration')


def inputs(local=33., mean=34., skin_rate=0., core_rate=0.):
    return ThermalResponseInput('left-hand-dorsum', local, mean, skin_rate, core_rate, 'synthetic-mean')


@pytest.mark.parametrize('local,mean,rate', [(31., 34., -.003), (35., 34., .003), (33., 35., 0.),
                                           (34., 32., -.005), (32., 35., .006)])
def test_matches_independent_original_logistic_and_branch_expression(local, mean, rate):
    p = profile()
    delta, overall = local-33., mean-34.
    c1 = .2 if delta < 0 else .45
    c2 = 19. if rate < 0 else 46.
    expected = 4.*(2./(1.+math.exp(-c1*delta-.15*(delta-overall)))-1.)+c2*rate
    assert p.predict(inputs(local, mean, rate)) == pytest.approx(expected, abs=2.e-15)


def test_seconds_units_and_core_term_are_independent_of_skin_branch():
    p = replace(profile(), c3_core=-100.)
    assert p.predict(inputs(skin_rate=.01, core_rate=.002)) == pytest.approx(.46-.2)
    assert p.predict(inputs(skin_rate=-.01, core_rate=.002)) == pytest.approx(-.19-.2)
    # Replacing seconds by minutes without conversion changes the result;
    # no observer-frame interval is consulted or inferred by this pure law.
    assert p.predict(inputs(skin_rate=.01/60., core_rate=.002/60.)) == pytest.approx((.46-.2)/60.)


def test_temperature_and_rate_branches_are_separate_and_zero_is_warm_branch():
    p = replace(profile(), c1_cold=1., k1_cold=2., c1_warm=3., k1_warm=4.,
                c2_cooling=5., c2_warming=6.)
    # At the temperature reference a nonzero whole-body departure exposes K1.
    assert p.predict(inputs(mean=35.)) == pytest.approx(4.*math.tanh(-4./2.))
    # Cooling rate can coexist with a warm local temperature.
    assert p.predict(inputs(local=34., skin_rate=-.01)) == pytest.approx(4.*math.tanh(7./2.)-.05)


def test_raw_dynamic_prediction_is_not_clipped_to_experimental_scale():
    p = profile()
    assert p.predict(inputs(skin_rate=1.)) == 46.
    assert p.predict(inputs(skin_rate=-1.)) == -19.
    # These are equation outputs for deliberate synthetic stress inputs, not
    # evidence that humans give out-of-scale experimental questionnaire votes.


def test_static_extremes_do_not_overflow_and_compensated_products_do_not_disappear():
    p = replace(profile(), c1_cold=1.e308, k1_cold=0., c1_warm=1.e308, k1_warm=0.)
    assert p.predict(inputs(local=1.e308)) == 4.
    assert p.predict(inputs(local=-200.)) == -4.
    p = replace(profile(), c2_warming=1.e308, c3_core=-1.e308)
    assert p.predict(inputs(skin_rate=1.e308, core_rate=1.e308)) == 0.


def test_unrepresentable_dynamic_output_fails_instead_of_clipping_or_neutralizing():
    p = replace(profile(), c2_warming=1.e308)
    with pytest.raises(ThermalResponseUnavailable):
        p.predict(inputs(skin_rate=1.e308))
    p = replace(profile(), c2_warming=1.e-300)
    with pytest.raises(ThermalResponseUnavailable):
        p.predict(inputs(skin_rate=1.e-300))


def numeric_tiny_profile(**changes):
    # A mathematical precision fixture, not a fitted human thermal profile.
    p = replace(profile(), local_neutral_celsius=0., mean_neutral_celsius=0.,
                c1_cold=1., k1_cold=0., c1_warm=1., k1_warm=0.,
                c2_cooling=1., c2_warming=1., c3_core=1.)
    return replace(p, **changes)


@pytest.mark.parametrize('units', [-3, -1, 1, 3])
def test_subnormal_static_result_does_not_round_exponent_half_before_scaling(units):
    tiny = math.ulp(0.)
    value = numeric_tiny_profile().predict(inputs(local=units*tiny, mean=0.))
    # The cubic correction is far below the output's minimum resolution.
    # Scale the original exact exponent before converting to an output float.
    assert value == float(2*Fraction(units*tiny))


@pytest.mark.parametrize('units,skin_units', [(1, 1), (-1, 1), (3, -1), (-3, -1)])
def test_subnormal_static_and_finite_dynamic_terms_are_summed_before_conversion(units, skin_units):
    tiny = math.ulp(0.)
    value = numeric_tiny_profile().predict(inputs(local=units*tiny, mean=0.,
                                                 skin_rate=skin_units*tiny))
    assert value == float(2*Fraction(units*tiny)+Fraction(skin_units*tiny))
    # Compensating finite dynamic terms do not erase the surviving static term.
    value = numeric_tiny_profile().predict(inputs(local=units*tiny, mean=0.,
                                                 skin_rate=1.25, core_rate=-1.25))
    assert value == float(2*Fraction(units*tiny))


@pytest.mark.parametrize('units', [-3, -1, 1, 3])
def test_subnormal_linear_cancellation_cannot_be_claimed_as_exact_neutral(units):
    tiny = math.ulp(0.)
    # 2*x cancels, but 4*tanh(x/2)-2*x is nonzero and unrepresentable.
    p = numeric_tiny_profile(c2_cooling=-2., c2_warming=-2.)
    with pytest.raises(ThermalResponseUnavailable):
        p.predict(inputs(local=units*tiny, mean=0., skin_rate=units*tiny))


def test_true_unrepresentable_static_response_fails_instead_of_becoming_neutral():
    p = numeric_tiny_profile(c1_warm=.1)
    with pytest.raises(ThermalResponseUnavailable):
        p.predict(inputs(local=math.ulp(0.), mean=0.))


@pytest.mark.parametrize('sign', [-1, 1])
def test_tiny_cubic_direction_resolves_a_dynamic_rounding_midpoint(sign):
    tiny = math.ulp(0.)
    p = numeric_tiny_profile(c2_cooling=-.5, c2_warming=-.5)
    # The linear sum is exactly +/-1.5 minimum subnormals, a rounding tie.
    # The true negative cubic correction moves it toward +/-1, not +/-2.
    assert p.predict(inputs(local=sign*tiny, mean=0., skin_rate=sign*tiny)) == sign*tiny


@pytest.mark.parametrize('sign', [-1, 1])
@pytest.mark.parametrize('magnitude', [float.fromhex('0x1p-1022'),
                                     math.nextafter(float.fromhex('0x1p-1022'), 0.)])
def test_minimum_normal_numeric_branch_boundary_preserves_static_and_cancellation(sign, magnitude):
    x = sign*magnitude
    assert numeric_tiny_profile().predict(inputs(local=x, mean=0.)) == 2*x
    p = numeric_tiny_profile(c2_cooling=-2., c2_warming=-2.)
    with pytest.raises(ThermalResponseUnavailable):
        p.predict(inputs(local=x, mean=0., skin_rate=x))


@pytest.mark.parametrize('x', [float.fromhex('0x1p-1000'), 1.e-5])
def test_ordinary_branch_rounded_cancellation_is_not_an_established_neutral(x):
    p = numeric_tiny_profile()
    rounded_static = 4.*math.tanh(x/2.)
    # A dynamic rational can cancel this rounded value without cancelling
    # the underlying transcendental response. More precision is needed.
    with pytest.raises(ThermalResponseUnavailable, match='precision'):
        p.predict(inputs(local=x, mean=0., skin_rate=-rounded_static))


@pytest.mark.parametrize('skin_rate,core_rate', [(0., 0.), (1.25, -1.25)])
def test_exact_neutral_exponent_and_exact_dynamic_cancellation_remain_valid(skin_rate, core_rate):
    assert numeric_tiny_profile().predict(inputs(local=0., mean=0.,
        skin_rate=skin_rate, core_rate=core_rate)) == 0.


@pytest.mark.parametrize('bad', [True, '33', None, float('inf'), float('nan'), 10**400])
def test_unsupported_physical_temperature_not_a_default(bad):
    with pytest.raises(ValueError):
        inputs(local=bad)


@pytest.mark.parametrize('field', ['skin_rate_celsius_per_second', 'core_rate_celsius_per_second'])
def test_missing_or_nonfinite_rates_are_not_zero(field):
    for bad in (None, True, float('nan'), float('inf')):
        with pytest.raises(ValueError):
            replace(inputs(), **{field: bad})
    with pytest.raises(TypeError):
        ThermalResponseInput(site='left-hand-dorsum', local_skin_celsius=33., mean_skin_celsius=34.,
                             measurement_basis_ref='synthetic-mean')


@pytest.mark.parametrize('bad', [-273.15, -274., -1.e300])
def test_absolute_zero_bound_is_physical_not_a_thermal_preference(bad):
    with pytest.raises(ValueError):
        inputs(local=bad)
    with pytest.raises(ValueError):
        replace(profile(), local_neutral_celsius=bad)


def test_wrong_site_basis_or_untyped_input_fail_without_mutation():
    p = profile()
    before = pickle.dumps(p)
    for value in (replace(inputs(), site='right-hand-dorsum'),
                  replace(inputs(), measurement_basis_ref='other-basis'), vars(inputs()), None):
        with pytest.raises(ValueError):
            p.predict(value)
    assert pickle.dumps(p) == before


def test_profile_is_explicit_and_contains_published_coefficients_only_when_requested():
    p = profile()
    assert (p.c1_cold, p.k1_cold, p.c1_warm, p.k1_warm, p.c2_cooling, p.c2_warming, p.c3_core) == (
        .2, .15, .45, .15, 19., 46., 0.)
    assert p.site == 'left-hand-dorsum'
    assert '2009.06.018' in p.source_ref
    assert p.local_neutral_celsius == 33. and p.mean_neutral_celsius == 34.
    with pytest.raises(TypeError):
        published_hand_profile()
    with pytest.raises(ValueError):
        published_hand_profile(site='palm', local_neutral_celsius=33., mean_neutral_celsius=34.,
                               measurement_basis_ref='synthetic-mean', applicability='unsupported site')
    with pytest.raises(FrozenInstanceError):
        p.c2_warming = 0.


@pytest.mark.parametrize('field', ['c1_cold', 'k1_cold', 'c1_warm', 'k1_warm', 'c2_cooling',
                                  'c2_warming', 'c3_core'])
def test_invalid_coefficients_fail_during_declaration(field):
    with pytest.raises(ValueError):
        replace(profile(), **{field: float('nan')})


def basis():
    return SkinMeanBasis('synthetic-mean', (('skin-a', '0.25'), ('skin-b', '0.75')),
                         'synthetic-weight-source', 'Software scene only; not the original seven-site protocol')


def test_weighted_mean_uses_all_explicit_skin_sites_without_normalizing():
    b = basis()
    assert b.weights == (('skin-a', Fraction(1, 4)), ('skin-b', Fraction(3, 4)))
    assert b.mean({'skin-a': 20., 'skin-b': 36.}) == 32.
    assert b.mean({'skin-a': 33., 'skin-b': 33.}) == 33.
    # A convex mean crossing zero Celsius is valid, not missing temperature.
    assert b.mean({'skin-a': -30., 'skin-b': 10.}) == 0.
    assert SkinMeanBasis('decimal', (('a', .25), ('b', .75)), 'source', 'declared decimal weights').weights == (
        ('a', Fraction(1, 4)), ('b', Fraction(3, 4)))


@pytest.mark.parametrize('weights', [(), [('a', 1)], (('a', 0),), (('a', -1), ('b', 2)),
                                     (('a', '.2'), ('b', '.7')), (('a', '.5'), ('a', '.5')),
                                     (('a', True),), (('a', float('nan')),), (('a', 'inf'),)])
def test_missing_or_incoherent_mean_basis_not_repaired(weights):
    with pytest.raises(ValueError):
        SkinMeanBasis('basis', weights, 'source', 'explicit test')


@pytest.mark.parametrize('values', [{'skin-a': 30.}, {'skin-a': 30., 'skin-b': 34., 'air': 10.},
                                   {'skin-a': 30., 'skin-b': None}, {'skin-a': 30., 'skin-b': True},
                                   {'skin-a': 30., 'skin-b': -273.15}, None])
def test_missing_skin_measurement_is_not_core_air_or_local_substitute(values):
    with pytest.raises(ValueError):
        basis().mean(values)


def test_repeated_observation_copy_and_checkpoint_do_not_change_response():
    p, b, value = profile(), basis(), inputs(local=32., mean=33., skin_rate=-.003, core_rate=.001)
    before = pickle.dumps((p, b, value))
    expected = p.predict(value)
    assert all(p.predict(value) == expected for _ in range(20))
    clone, cloned_basis, cloned_value = pickle.loads(before)
    assert clone.predict(cloned_value) == expected
    assert copy.deepcopy(p).predict(value) == expected
    assert cloned_basis.mean({'skin-a': 20., 'skin-b': 36.}) == 32.
    assert pickle.dumps((p, b, value)) == before
