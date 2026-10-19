"""Synthetic closed membrane candidates: mathematical checks, not human fits."""
from dataclasses import replace
from decimal import Decimal, Inexact, Rounded, ROUND_DOWN, ROUND_UP, localcontext
from fractions import Fraction
import pickle

import pytest
from scipy.integrate import solve_ivp

from body_mass import BodyMass, BodyMassMeasurement
from native_water import (IdealMembraneProfile, MOLAR_GAS_CONSTANT,
                          NativeWaterExchange, NativeWaterInitialization,
                          NativeWaterPartition, NativeWaterUnavailable)
from oral_intake import SwallowedMatter


def initialization(inside='2', outside='2', inner_osmoles='3', outer_osmoles='1'):
    return NativeWaterInitialization(inside, outside, inner_osmoles, outer_osmoles,
        'synthetic-native-state', 'Synthetic closed two-reservoir example, not a human composition',
        'Synthetic fixed effective particles; mass already included in native nonwater material')


def profile(conductance=.0001, temperature=2., density=3., valid=100.):
    return IdealMembraneProfile(conductance, temperature, density, valid,
        'synthetic-membrane', 'Ideal dilute isothermal impermeant-solute/equal-pressure software fixture')


def account(person=1, mass='10', now=0., swallowed=None):
    body = SwallowedMatter(person) if swallowed is None else swallowed
    return BodyMass(person, body=body,
        measurement=BodyMassMeasurement(mass, 'synthetic-whole-mass', 'Synthetic exact initial measurement'),
        at_seconds=now)


def component(person=1, *, state=None, membrane=None, mass=None, now=0.):
    return NativeWaterExchange(person, body_mass=account(person, now=now) if mass is None else mass,
        initialization=initialization() if state is None else state,
        profile=profile() if membrane is None else membrane, now_seconds=now)


def exact_decimal(value):
    value = Fraction(value)
    return Decimal(value.numerator)/Decimal(value.denominator)


def independent_root(process, elapsed):
    """100-digit direct separated-variable root, without the production z form."""
    state, p = process.initialization, process.profile
    with localcontext() as ctx:
        ctx.prec = 100
        total = exact_decimal(state.intracellular_water_kg+state.extracellular_water_kg)
        n = exact_decimal(state.intracellular_osmoles+state.extracellular_osmoles)
        e = exact_decimal(state.intracellular_osmoles)/n
        start = exact_decimal(state.intracellular_water_kg)/total
        target = (exact_decimal(p.hydraulic_conductance_m3_per_pa_second)*exact_decimal(MOLAR_GAS_CONSTANT)
                  * exact_decimal(p.temperature_kelvin)*exact_decimal(p.water_density_kg_per_m3)**2
                  * n*exact_decimal(elapsed)/(total*total))
        def primitive(u):
            return u*u/2+(e-1)*u+e*(e-1)*(abs(u-e)).ln()
        initial = primitive(start)
        low, high = sorted((start, e))
        for _ in range(340):
            middle = (low+high)/2
            if middle == e:
                break
            value = primitive(middle)-initial
            if (value < target) == (start < e):
                low = middle
            else:
                high = middle
        return ((low+high)/2)*total


@pytest.mark.parametrize('state', [initialization(), initialization(inner_osmoles='1', outer_osmoles='3')])
def test_implicit_kernel_matches_independent_100_digit_separated_root_and_ode(state):
    process = component(state=state)
    before = pickle.dumps(process)
    for elapsed in (.1, 1., 4., 10.):
        part = process.check_interval(elapsed)
        reference = independent_root(process, elapsed)
        with localcontext() as ctx:
            ctx.prec = 90
            assert abs(exact_decimal(part.intracellular_water_kg)-reference) < Decimal('1e-57')
        p, init = process.profile, process.initialization
        coefficient = float(Fraction(p.hydraulic_conductance_m3_per_pa_second)*MOLAR_GAS_CONSTANT
                            * Fraction(p.temperature_kelvin)*Fraction(p.water_density_kg_per_m3)**2)
        total = float(init.intracellular_water_kg+init.extracellular_water_kg)
        ni, ne = float(init.intracellular_osmoles), float(init.extracellular_osmoles)
        solution = solve_ivp(lambda t, x: [coefficient*(ni/x[0]-ne/(total-x[0]))],
            (0., elapsed), [float(init.intracellular_water_kg)], method='DOP853', rtol=3e-14, atol=1e-14)
        assert solution.success
        assert float(part.intracellular_water_kg) == pytest.approx(solution.y[0, -1], rel=3e-13, abs=1e-13)
        assert part.intracellular_water_kg+part.extracellular_water_kg == 4
    assert pickle.dumps(process) == before


def test_exchange_direction_and_exact_equilibrium_follow_particles_not_an_activity_rule():
    first, second = component(), component(state=initialization(inner_osmoles='1', outer_osmoles='3'))
    positive, negative = first.advance_to(4.), second.advance_to(4.)
    assert 2 < positive.intracellular_water_kg < 3
    assert 1 < negative.intracellular_water_kg < 2
    assert positive.intracellular_water_kg+negative.intracellular_water_kg == 4
    balanced = component(state=initialization(inside='3', outside='1'))
    assert balanced.advance_to(100.) == NativeWaterPartition(100., Fraction(3), Fraction(1))
    assert balanced.audit_state()['water_residual_exact'] == '0'


def test_time_conductance_temperature_density_and_osmole_scaling_follow_the_physical_law():
    reference = component().check_interval(4.)
    cases = [
        component(membrane=profile(conductance=.0002)).check_interval(2.),
        component(membrane=profile(temperature=4.)).check_interval(2.),
        component(membrane=profile(density=6.)).check_interval(1.),
        component(state=initialization(inner_osmoles='6', outer_osmoles='2')).check_interval(2.),
    ]
    for other in cases:
        assert other.intracellular_water_kg == reference.intracellular_water_kg
        assert other.extracellular_water_kg == reference.extracellular_water_kg


def test_fixed_origin_observer_partition_and_mid_process_checkpoint_are_identical():
    first, second = component(), component()
    first.advance_to(10.)
    for target in (.1, .5, 1., 2., 4., 10.):
        before = pickle.dumps(second)
        second.audit_state()
        second.check_interval(target)
        assert pickle.dumps(second) == before
        second.advance_to(target)
        if target == 2.:
            second = pickle.loads(pickle.dumps(second))
    assert first.audit_state() == second.audit_state()
    assert first._partition == second._partition
    assert second.body_mass is second._original_body_mass
    assert second.body_mass.body is second._original_swallowed_body


@pytest.mark.parametrize('rounding', [ROUND_UP, ROUND_DOWN])
def test_ambient_decimal_rounding_exponents_flags_and_traps_cannot_change_physical_continuation(rounding):
    process = component()
    process.advance_to(1.)
    expected = process.check_interval(4.)
    restored = pickle.loads(pickle.dumps(process))
    with localcontext() as ambient:
        ambient.prec = 2
        ambient.rounding = rounding
        ambient.Emin, ambient.Emax = -2, 2
        ambient.capitals, ambient.clamp = 0, 1
        ambient.traps[Inexact] = ambient.traps[Rounded] = True
        ambient.flags[Inexact] = True
        before_flags = dict(ambient.flags)
        assert restored.check_interval(4.) == expected
        restored.advance_to(2.)
        restored = pickle.loads(pickle.dumps(restored))
        assert restored.advance_to(4.) == expected
        assert dict(ambient.flags) == before_flags


def test_native_water_is_a_partition_of_existing_mass_and_later_gut_input_is_not_systemic_input():
    from embodied_actions import Material
    swallowed = SwallowedMatter(1)
    water = Material('water', 'kg', 1., 'synthetic-water')
    swallowed.accept(water, Fraction(1))
    mass = account(mass='10', swallowed=swallowed)
    process = component(mass=mass)
    assert mass.mass_exact_kg == 10
    state = process.audit_state()
    assert state['native_body_mass_kg_exact'] == '9'
    assert state['native_water_mass_kg_exact'] == '4'
    assert state['native_nonwater_mass_kg_exact'] == '5'
    before = process.check_interval(4.)
    swallowed.accept(water, Fraction(1, 4))
    assert mass.mass_exact_kg == Fraction('10.25')
    assert process.check_interval(4.) == before
    assert not state['gastric_or_systemic_input_and_losses_modeled']
    assert not state['sensation_affect_reward_or_choice_supplied']


@pytest.mark.parametrize('state', [initialization(inside='5', outside='5'), initialization(inside='5', outside='6')])
def test_native_water_cannot_add_mass_or_consume_the_positive_nonwater_remainder(state):
    with pytest.raises(NativeWaterUnavailable, match='contained'):
        component(state=state)


@pytest.mark.parametrize('field', ['intracellular_water_kg', 'extracellular_water_kg',
                                 'intracellular_osmoles', 'extracellular_osmoles'])
@pytest.mark.parametrize('value', [0, -1, True, 1.2, 'NaN', 'Infinity'])
def test_exact_positive_initial_amounts_have_no_default(field, value):
    with pytest.raises(ValueError):
        replace(initialization(), **{field: value})


@pytest.mark.parametrize('field', ['hydraulic_conductance_m3_per_pa_second', 'temperature_kelvin',
                                 'water_density_kg_per_m3', 'valid_for_seconds'])
@pytest.mark.parametrize('value', [0., -1., True, float('nan'), float('inf')])
def test_explicit_finite_positive_profile_fields_have_no_default(field, value):
    with pytest.raises(ValueError):
        replace(profile(), **{field: value})


def test_wrong_owner_missing_profiles_and_time_before_measurement_are_rejected():
    with pytest.raises(ValueError, match='owned'):
        component(person=2, mass=account())
    with pytest.raises(ValueError, match='Explicit'):
        NativeWaterExchange(1, body_mass=account(), initialization=None, profile=profile(), now_seconds=0.)
    with pytest.raises(ValueError, match='Explicit'):
        NativeWaterExchange(1, body_mass=account(), initialization=initialization(), profile=None, now_seconds=0.)
    with pytest.raises(ValueError, match='precede'):
        component(mass=account(now=2.), now=1.)


@pytest.mark.parametrize('change', ['owner', 'body-account', 'body-initialization', 'body-measurement',
                                  'swallowed-body', 'profile', 'initialization', 'partition', 'partition-value', 'clock', 'origin'])
def test_out_of_model_replacement_or_corruption_cannot_be_silently_reset_by_future_evolution(change):
    process = component()
    process.advance_to(1.)
    if change == 'owner':
        process.body_mass.person = 2
    elif change == 'body-account':
        process.body_mass = account()
    elif change == 'body-initialization':
        process.body_mass.initialization = replace(process.body_mass.initialization)
    elif change == 'body-measurement':
        object.__setattr__(process.body_mass.initialization.measurement, 'total_body_mass_kg', Fraction(11))
    elif change == 'swallowed-body':
        process.body_mass.body = SwallowedMatter(1)
    elif change == 'profile':
        process.profile = replace(process.profile, temperature_kelvin=3.)
    elif change == 'initialization':
        process.initialization = replace(process.initialization)
    elif change == 'partition':
        process._partition = replace(process._partition)
    elif change == 'partition-value':
        object.__setattr__(process._partition, 'intracellular_water_kg', Fraction(2))
    elif change == 'clock':
        process.now_seconds = 2.
    else:
        process.origin_seconds = .5
    before = pickle.dumps(process)
    with pytest.raises(RuntimeError):
        process.advance_to(4.)
    assert pickle.dumps(process) == before


def test_invalid_elapsed_scope_backward_clock_and_old_incomplete_state_fail_before_mutation():
    process = component()
    process.advance_to(1.)
    for target in (101., .5, float('nan'), -1., True):
        before = pickle.dumps(process)
        with pytest.raises((ValueError, NativeWaterUnavailable)):
            process.advance_to(target)
        assert pickle.dumps(process) == before
    del process._committed_partition
    before = pickle.dumps(process)
    with pytest.raises(NativeWaterUnavailable, match='incomplete'):
        process.advance_to(2.)
    assert pickle.dumps(process) == before


def test_unsupported_numerical_precision_does_not_clip_transfer_or_jump_to_equilibrium():
    process = component(state=initialization(inner_osmoles='1', outer_osmoles='1e-100'))
    before = pickle.dumps(process)
    with pytest.raises(NativeWaterUnavailable, match='numerical|resolved'):
        process.advance_to(1.)
    assert pickle.dumps(process) == before


def test_persons_own_separate_native_partitions_and_their_queries_do_not_change_the_other():
    first, second = component(), component(2)
    before = pickle.dumps(second)
    first.advance_to(2.)
    first.audit_state()
    assert pickle.dumps(second) == before
    with pytest.raises(NativeWaterUnavailable, match='original'):
        first.check_body(second.body_mass)
