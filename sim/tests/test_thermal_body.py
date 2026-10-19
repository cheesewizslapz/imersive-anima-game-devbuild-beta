"""Synthetic passive thermal circuits, not human thermophysiology fitting."""
from dataclasses import replace
from fractions import Fraction
import math
import pickle

import pytest
from scipy.integrate import quad
from scipy.optimize import brentq

from body_mass import BodyMass, BodyMassMeasurement
from oral_intake import SwallowedMatter
from thermal_body import (PassiveThermalProfile, SkinHeatExchange,
    STEFAN_BOLTZMANN_W_PER_M2_K4, ThermalBody, ThermalBodyInitialization,
    ThermalEnvironment, ThermalModelUnavailable, ThermalSkinInitialization)


def mass_account(person=1, mass='10', swallowed=None, at=0.):
    return BodyMass(person, body=SwallowedMatter(person) if swallowed is None else swallowed,
        measurement=BodyMassMeasurement(mass, 'synthetic-whole-mass', 'Software native-mass fixture'), at_seconds=at)


def initialization(*, core_temperature=310., skin_temperature=300.):
    return ThermalBodyInitialization('8', 5., core_temperature,
        (ThermalSkinInitialization('hand', '2', 2., skin_temperature),),
        'synthetic-native-thermal-initialization', 'Synthetic effective capacities, not measured human values')


def profile(*, conductance=3., area=.5, convection=0., emissivity=0., valid=100.):
    return PassiveThermalProfile((SkinHeatExchange('hand', conductance, area, convection, emissivity),),
        valid, 'synthetic-passive-exchange', 'Synthetic fixed passive network; no sweating, regulation or metabolic heat')


def environment(air=290., radiant=290.):
    return ThermalEnvironment(air, radiant, 'synthetic-shared-bath', 'Explicit fixed air and radiant thermal reservoir')


def body(person=1, *, state=None, exchange=None, bath=None, mass=None, now=0.):
    return ThermalBody(person, body_mass=mass_account(person, at=now) if mass is None else mass,
        initialization=initialization() if state is None else state,
        profile=profile() if exchange is None else exchange,
        environment=environment() if bath is None else bath, now_seconds=now)


def test_isolated_two_node_exchange_matches_analytic_decay_and_conserves_energy():
    process = body()
    c_core, c_skin, conductance = 40., 4., 3.
    equilibrium = (c_core*310.+c_skin*300.)/(c_core+c_skin)
    for target in (.1, .5, 2., 5.):
        state = process.check_interval(target)
        difference = 10.*math.exp(-conductance*(1/c_core+1/c_skin)*target)
        expected_core = equilibrium+c_skin/(c_core+c_skin)*difference
        expected_skin = equilibrium-c_core/(c_core+c_skin)*difference
        assert state.core_temperature_kelvin == pytest.approx(expected_core, abs=2e-9)
        assert dict(state.skin_temperatures_kelvin)['hand'] == pytest.approx(expected_skin, abs=2e-9)
        assert abs(float(state.stored_energy_change_j)) < 1e-10
        assert state.environment_heat_into_body_j == 0.
        assert abs(state.energy_residual_j) <= state.energy_tolerance_j
        assert process.body_mass.mass_exact_kg == 10


def test_single_skin_convection_matches_exponential_without_air_becoming_skin():
    process = body(exchange=profile(conductance=0., convection=2.))
    state = process.check_interval(2.)
    expected = 290.+10.*math.exp(-2.*.5/4.*2.)
    assert state.core_temperature_kelvin == 310.
    assert dict(state.skin_temperatures_kelvin)['hand'] == pytest.approx(expected, abs=2e-9)
    assert 290. < expected < 300.
    assert state.environment_heat_into_body_j == pytest.approx(4.*(expected-300.), abs=2e-8)
    assert abs(state.energy_residual_j) < 2e-8


def test_radiation_matches_independent_separated_variable_quadrature_root():
    process = body(state=initialization(skin_temperature=320.),
        exchange=profile(conductance=0., area=.01, emissivity=.7), bath=environment(air=270., radiant=300.))
    target = 2.
    coefficient = float(STEFAN_BOLTZMANN_W_PER_M2_K4)*.7*.01
    def elapsed_from(temperature):
        integral, _ = quad(lambda t: 1./(t**4-300.**4), temperature, 320., epsabs=1e-16, epsrel=1e-12)
        return 4./coefficient*integral
    reference = brentq(lambda t: elapsed_from(t)-target, 300.00001, 320., xtol=1e-11)
    state = process.check_interval(target)
    assert dict(state.skin_temperatures_kelvin)['hand'] == pytest.approx(reference, abs=2e-9)
    assert state.environment_heat_into_body_j < 0.
    assert abs(state.energy_residual_j) < 1e-7


def test_actual_distinct_air_and_radiant_temperatures_determine_heat_and_analytic_rates():
    process = body(exchange=profile(conductance=3., area=.5, convection=2., emissivity=.7),
        bath=environment(air=280., radiant=320.))
    state = process.check_interval(0.)
    radiation = .7*float(STEFAN_BOLTZMANN_W_PER_M2_K4)*.5*(320.**4-300.**4)
    skin_power = 3.*(310.-300.)+2.*.5*(280.-300.)+radiation
    assert dict(state.skin_rates_kelvin_per_second)['hand'] == pytest.approx(skin_power/4.)
    assert state.core_rate_kelvin_per_second == -3.*10./40.
    assert state.core_temperature_kelvin != process.environment.air_temperature_kelvin
    assert state.core_temperature_kelvin != process.environment.radiant_temperature_kelvin


def test_uniform_equilibrium_has_zero_rates_and_no_energy_or_forced_action():
    process = body(state=initialization(core_temperature=300., skin_temperature=300.),
        exchange=profile(convection=2., emissivity=.7), bath=environment(300., 300.))
    state = process.advance_to(50.)
    assert state.core_temperature_kelvin == dict(state.skin_temperatures_kelvin)['hand'] == 300.
    assert state.core_rate_kelvin_per_second == dict(state.skin_rates_kelvin_per_second)['hand'] == 0.
    assert state.stored_energy_change_j == state.environment_heat_into_body_j == state.energy_residual_j == 0.
    assert not process.audit_state()['receptor_feeling_reward_or_choice_supplied']


def test_fixed_origin_observation_partition_and_mid_interval_checkpoint_are_identical():
    first = body(exchange=profile(convection=2., emissivity=.7))
    restored = pickle.loads(pickle.dumps(first))
    first.advance_to(4.)
    for target in (.1, .4, .5, 1., 2., 4.):
        before = pickle.dumps(restored)
        restored.audit_state()
        restored.check_interval(target)
        assert pickle.dumps(restored) == before
        restored.advance_to(target)
        if target == 1.:
            restored = pickle.loads(pickle.dumps(restored))
    assert first.audit_state() == restored.audit_state()
    assert first._state == restored._state
    assert restored.body_mass is restored._original_body_mass
    assert restored.body_mass.body is restored._original_swallowed_body
    assert restored.environment is restored._original_environment


def test_multiple_regions_preserve_native_mass_and_explicit_measurement_protocol_without_equal_mean():
    state = ThermalBodyInitialization('7', 5., 310., (
        ThermalSkinInitialization('hand', '1', 2., 300.),
        ThermalSkinInitialization('forehead', '2', 3., 305.)), 'synthetic-state', 'Synthetic two-site native partition')
    exchange = PassiveThermalProfile((SkinHeatExchange('hand', 3., .2, 1., .8),
        SkinHeatExchange('forehead', 2., .3, 2., .7)), 100., 'synthetic-regions', 'Software regional exchange')
    process = body(state=state, exchange=exchange)
    original = process.check_interval(0.)
    snapshot = original.snapshot('hand', mean_skin_weights=(('hand', '0.1'), ('forehead', '0.9')),
                                  measurement_basis_ref='synthetic-protocol-not-published-seven-site')
    assert snapshot.person == 1 and snapshot.at_seconds == 0. and snapshot.site == 'hand'
    assert snapshot.local_skin_celsius == pytest.approx(26.85)
    assert snapshot.mean_skin_celsius == pytest.approx(31.35)
    assert snapshot.core_celsius == pytest.approx(36.85)
    assert snapshot.mean_skin_celsius != (300.+305.)/2-273.15
    assert snapshot.skin_rate_celsius_per_second == dict(original.skin_rates_kelvin_per_second)['hand']
    assert snapshot.core_rate_celsius_per_second == original.core_rate_kelvin_per_second
    process.advance_to(2.)
    audit = process.audit_state()
    assert Fraction(audit['core_mass_kg_exact'])+sum(map(Fraction, audit['skin_mass_kg_exact'].values())) == 10
    assert process.body_mass.mass_exact_kg == 10


@pytest.mark.parametrize('weights', [(), (('missing', 1),), (('hand', '0.5'),),
    (('hand', '0.5'), ('hand', '0.5')), (('hand', -1),), (('hand', 1.),)])
def test_missing_or_incompatible_measurement_sites_weights_do_not_get_fabricated(weights):
    state = body().check_interval(0.)
    with pytest.raises(ValueError):
        state.snapshot('hand', mean_skin_weights=weights, measurement_basis_ref='explicit-protocol')


def test_native_partition_excludes_gut_and_later_swallowing_does_not_create_heat_or_native_mass():
    from embodied_actions import Material
    swallowed = SwallowedMatter(1)
    material = Material('water', 'kg', 1., 'synthetic-water')
    swallowed.accept(material, Fraction(1))
    mass = mass_account(mass='11', swallowed=swallowed)
    process = body(mass=mass)
    expected = process.check_interval(2.)
    swallowed.accept(material, Fraction(1))
    assert mass.mass_exact_kg == 12
    assert process.check_interval(2.) == expected
    assert not process.audit_state()['gut_enthalpy_metabolic_work_heat_sweat_or_regulation_supplied']
    with pytest.raises(ThermalModelUnavailable, match='partition'):
        body(mass=mass_account(mass='10', swallowed=swallowed))


@pytest.mark.parametrize('change', ['body', 'body-initialization', 'body-measurement', 'swallowed',
                                  'profile', 'profile-region', 'initialization', 'initial-region',
                                  'environment', 'environment-value', 'state', 'state-value', 'clock', 'origin',
                                  'derived-capacity', 'derived-origin'])
def test_out_of_model_changes_fail_before_any_thermal_mutation(change):
    process = body()
    process.advance_to(.5)
    if change == 'body': process.body_mass = mass_account()
    elif change == 'body-initialization': process.body_mass.initialization = replace(process.body_mass.initialization)
    elif change == 'body-measurement': object.__setattr__(process.body_mass.initialization.measurement, 'total_body_mass_kg', Fraction(11))
    elif change == 'swallowed': process.body_mass.body = SwallowedMatter(1)
    elif change == 'profile': process.profile = replace(process.profile)
    elif change == 'profile-region': object.__setattr__(process.profile.regions[0], 'emissivity', .5)
    elif change == 'initialization': process.initialization = replace(process.initialization)
    elif change == 'initial-region': object.__setattr__(process.initialization.skin_regions[0], 'specific_heat_j_per_kg_k', 3.)
    elif change == 'environment': process.environment = replace(process.environment)
    elif change == 'environment-value': object.__setattr__(process.environment, 'air_temperature_kelvin', 280.)
    elif change == 'state': process._state = replace(process._state)
    elif change == 'state-value': object.__setattr__(process._state, 'core_temperature_kelvin', 400.)
    elif change == 'clock': process.now_seconds = 1.
    elif change == 'origin': process.origin_seconds = 1.
    elif change == 'derived-capacity': process._capacities = (Fraction(80), Fraction(4))
    else: process._initial_temperatures = (320., 300.)
    before = pickle.dumps(process)
    with pytest.raises(RuntimeError): process.advance_to(2.)
    assert pickle.dumps(process) == before


@pytest.mark.parametrize('target', [-1., True, float('nan'), 101.])
def test_elapsed_scope_and_invalid_clock_fail_without_state_changes(target):
    process = body()
    before = pickle.dumps(process)
    with pytest.raises((ValueError, ThermalModelUnavailable)): process.advance_to(target)
    assert pickle.dumps(process) == before


def test_backwards_and_old_incomplete_thermal_state_do_not_reinitialize():
    process = body();process.advance_to(.5)
    before = pickle.dumps(process)
    with pytest.raises(ValueError): process.advance_to(.25)
    assert pickle.dumps(process) == before
    del process._committed_state
    before = pickle.dumps(process)
    with pytest.raises(ThermalModelUnavailable, match='incomplete'): process.advance_to(1.)
    assert pickle.dumps(process) == before


def test_no_default_or_wrong_owner_or_missing_physical_site_can_be_installed():
    with pytest.raises(ValueError, match='owned'): body(person=2, mass=mass_account())
    with pytest.raises(ValueError, match='matching'):
        body(exchange=replace(profile(), regions=(replace(profile().regions[0], site='elsewhere'),)))
    with pytest.raises(ValueError): replace(environment(), air_temperature_kelvin=0.)
    with pytest.raises(ValueError): replace(environment(), radiant_temperature_kelvin=float('inf'))
    with pytest.raises(ValueError): replace(profile().regions[0], emissivity=1.1)
    with pytest.raises(ValueError): replace(initialization(), core_mass_kg=8.)


def test_no_minimum_pulse_or_silent_positive_evolution_below_temperature_resolution():
    process = body(exchange=profile(conductance=1e-300))
    before = pickle.dumps(process)
    with pytest.raises(ThermalModelUnavailable, match='resolution'): process.advance_to(1.)
    assert pickle.dumps(process) == before


def test_same_explicit_immutable_environment_can_be_shared_without_sharing_private_body_state():
    bath = environment(280., 320.)
    first, second = body(bath=bath), body(2, bath=bath)
    before = pickle.dumps(second)
    first.advance_to(2.)
    assert pickle.dumps(second) == before
    assert first.environment is second.environment
    assert first.body_mass is not second.body_mass
    assert first._state is not second._state


def test_passive_temperatures_remain_between_actual_initial_and_bath_extremes():
    process = body(exchange=profile(convection=2., emissivity=.7), bath=environment(280., 330.))
    for target in (.1, 1., 5., 10.):
        state = process.check_interval(target)
        assert 280. <= state.core_temperature_kelvin <= 330.
        assert all(280. <= value <= 330. for _, value in state.skin_temperatures_kelvin)
        assert abs(state.energy_residual_j) <= state.energy_tolerance_j
