"""Synthetic performed-path/passive-heat connections, not human calibration."""
from dataclasses import replace
from fractions import Fraction
import math
import pickle

import pytest
from scipy.integrate import solve_ivp
from scipy.optimize import brentq

from affine_thermal_scene import AffineKelvinField, AffineThermalScene, ThermalSceneUnavailable
from ground_motion import Motion, MotorProfile
from performed_trajectory import OwnedTrajectory, Pose
from test_thermal_body import mass_account, initialization, profile, environment
from thermal_body import ThermalBody, ThermalModelUnavailable


def scene(*, air=300., gradient=1., radiant=300., radiant_gradient=0., xmax=100.):
    return AffineThermalScene(x_min_m=0., x_max_m=xmax, z_min_m=-100., z_max_m=100.,
        origin_x_m=0., origin_z_m=0.,
        air_field=AffineKelvinField(air, gradient, 0., 'synthetic-air', 'Explicit external reservoir'),
        radiant_field=AffineKelvinField(radiant, radiant_gradient, 0., 'synthetic-radiant', 'Independent external reservoir'),
        source_ref='synthetic-shared-scene', applicability='Software heat-transfer fixture only')


def origin(person=1, now=0., pose=Pose(0., 0., 0.)):
    return OwnedTrajectory.initialized(person, origin_seconds=now, pose=pose,
        source_ref='synthetic-performed-path', applicability='Explicit diagnostic movement only',
        transition_ref='original-pose')


def walk(*, distance=8., pose=Pose(0., 0., 0.), ref='selected-walk'):
    motor = MotorProfile(2., 1., 1., 100., 'synthetic-motor', 'Not human gait')
    return Motion('walk-forward', ref, pose.x_m, pose.z_m, pose.heading_radians,
                  distance, 0., distance/2., motor)


def body(*, now=0., bath=None, exchange=None, state=None, person=1):
    return ThermalBody(person, body_mass=mass_account(person, at=now),
        initialization=initialization(core_temperature=300., skin_temperature=300.) if state is None else state,
        profile=profile(conductance=0., convection=2., valid=100.) if exchange is None else exchange,
        environment=scene() if bath is None else bath, trajectory=origin(person, now), now_seconds=now)


def start(process, *, distance=8.):
    candidate = process.trajectory.start_motion(walk(distance=distance), transition_ref='actual-start')
    process.replace_trajectory(candidate)
    return candidate


def at(path, target, *, complete=False):
    candidate = path.commit_through(target)
    return candidate.complete(transition_ref='actual-completion') if complete else candidate


def skin(state):
    return dict(state.skin_temperatures_kelvin)['hand']


def ramp(t, *, initial=300., air=300., slope=2., coefficient=.25):
    return air+slope*(t-1/coefficient)+(initial-air+slope/coefficient)*math.exp(-coefficient*t)


def test_initial_equilibrium_does_not_freeze_a_body_moving_through_actual_reservoir_gradient():
    process = body()
    path = start(process)
    before = pickle.dumps(process)
    final_path = at(path, 4., complete=True)
    state = process.check_interval(4., trajectory=final_path)
    assert pickle.dumps(process) == before
    assert skin(state) == pytest.approx(ramp(4.), abs=2e-8)
    assert state.core_temperature_kelvin == 300.
    assert 300. < skin(state) < 308.
    assert state.environment_heat_into_body_j == pytest.approx(4.*(ramp(4.)-300.), abs=1e-7)
    assert dict(state.skin_rates_kelvin_per_second)['hand'] == pytest.approx((308.-skin(state))/4.)
    assert abs(state.energy_residual_j) <= state.energy_tolerance_j
    assert process.body_mass.mass_exact_kg == 10


def test_uniform_spatial_fields_match_the_existing_constant_bath_physics_with_declared_solver_error():
    exchange = profile(convection=2., emissivity=.7)
    initial = initialization()
    spatial = body(bath=scene(air=290., gradient=0., radiant=310.), exchange=exchange, state=initial)
    path = start(spatial)
    fixed = ThermalBody(1, body_mass=mass_account(), initialization=initial,
        profile=exchange, environment=environment(290., 310.), now_seconds=0.)
    actual = spatial.check_interval(4., trajectory=at(path, 4., complete=True))
    expected = fixed.check_interval(4.)
    assert actual.core_temperature_kelvin == pytest.approx(expected.core_temperature_kelvin, abs=2e-8)
    assert skin(actual) == pytest.approx(skin(expected), abs=2e-8)
    assert actual.environment_heat_into_body_j == pytest.approx(expected.environment_heat_into_body_j, abs=2e-7)
    assert fixed.trajectory is None


def test_distinct_radiant_and_air_fields_match_an_independent_time_varying_energy_ode():
    exchange = profile(conductance=2., area=.02, convection=2., emissivity=.7)
    process = body(bath=scene(air=280., gradient=.5, radiant=320., radiant_gradient=-.25), exchange=exchange)
    path = start(process)
    def independent(t, values):
        core, outer, energy = values
        air, radiant = 280.+t, 320.-.5*t
        internal = 2.*(core-outer)
        incoming = 2.*.02*(air-outer)+.7*5.670374419e-8*.02*(radiant**4-outer**4)
        return (-internal/40., (internal+incoming)/4., incoming)
    reference = solve_ivp(independent, (0., 4.), (300., 300., 0.), method='DOP853',
                          rtol=1e-12, atol=1e-12).y[:, -1]
    state = process.check_interval(4., trajectory=at(path, 4., complete=True))
    assert state.core_temperature_kelvin == pytest.approx(reference[0], abs=2e-8)
    assert skin(state) == pytest.approx(reference[1], abs=2e-8)
    assert state.environment_heat_into_body_j == pytest.approx(reference[2], abs=2e-7)


def test_observer_partition_and_checkpoint_do_not_change_heat_state_or_make_physical_epochs():
    direct = body()
    start(direct)
    split = pickle.loads(pickle.dumps(direct))
    final_direct = at(direct.trajectory, 4., complete=True)
    direct.advance_to(4., trajectory=final_direct)
    for target in (.1, .6, 1., 2., 3., 4.):
        candidate = at(split.trajectory, target, complete=target == 4.)
        before = pickle.dumps(split)
        preview = split.check_interval(target, trajectory=candidate)
        split.audit_state()
        assert pickle.dumps(split) == before
        assert split.advance_to(target, trajectory=candidate) == preview
        if target == 1.:
            split = pickle.loads(pickle.dumps(split))
    assert split._state == direct._state
    assert split.audit_state() == direct.audit_state()
    assert len(split.trajectory.epochs) == len(direct.trajectory.epochs) == 3
    assert split.trajectory is split._committed_trajectory


def test_pause_resume_replays_real_epochs_and_passive_exchange_continues_while_stopped():
    first = body()
    path = start(first)
    first.advance_to(1., trajectory=at(path, 1.))
    first.replace_trajectory(first.trajectory.pause(transition_ref='actual-pause'))
    stopped_start = skin(first._state)
    first.advance_to(3., trajectory=at(first.trajectory, 3.))
    expected_stopped = 302.+(stopped_start-302.)*math.exp(-.25*2.)
    assert skin(first._state) == pytest.approx(expected_stopped, abs=2e-8)
    assert first.trajectory.pose_at(3.).x_m == 2.
    first.replace_trajectory(first.trajectory.resume(transition_ref='actual-resume'))
    restored = pickle.loads(pickle.dumps(first))
    first.advance_to(6., trajectory=at(first.trajectory, 6., complete=True))
    for target in (3.2, 4., 5., 6.):
        restored.advance_to(target, trajectory=at(restored.trajectory, target, complete=target == 6.))
    assert first._state == restored._state
    assert first.trajectory.pose_at(6.).x_m == 8.


def test_same_time_transition_preflight_and_replace_do_not_reset_heat_state_or_origin():
    process = body()
    start(process)
    process.advance_to(1., trajectory=at(process.trajectory, 1.))
    candidate = process.trajectory.pause(transition_ref='actual-pause')
    state, original_time = process._state, process.origin_seconds
    before = pickle.dumps(process)
    assert process.check_interval(1., trajectory=candidate) is state
    assert pickle.dumps(process) == before
    process.replace_trajectory(candidate)
    assert process._state is state and process.origin_seconds == original_time
    assert process.trajectory is candidate


@pytest.mark.parametrize('origin_time', [.1, float(2**50)])
def test_normalized_solver_preserves_exact_prefix_end_and_small_steps_at_late_origins(origin_time):
    process = body(now=origin_time)
    path = start(process)
    target = .6 if origin_time == .1 else origin_time+1.
    elapsed = float(Fraction(target)-Fraction(origin_time))
    state = process.check_interval(target, trajectory=at(path, target))
    assert skin(state) == pytest.approx(ramp(elapsed), abs=2e-8)
    assert skin(state) > 300.


def test_early_rounded_completion_integrates_prejump_exposure_but_reports_reached_endpoint_rate():
    now = 1.e15
    process = body(now=now, bath=scene(gradient=10.))
    path = start(process, distance=.6)
    epoch = path.epochs[-1]
    assert epoch.completion_rounding_seconds < 0
    target = float(epoch.completion_at_seconds)
    elapsed = float(Fraction(target)-Fraction(now))
    state = process.check_interval(target, trajectory=at(path, target, complete=True))
    assert skin(state) == pytest.approx(ramp(elapsed, slope=20.), abs=2e-8)
    assert dict(state.skin_rates_kelvin_per_second)['hand'] == pytest.approx((306.-skin(state))/4.)


def test_late_rounded_completion_uses_requested_work_end_kink_then_holds_exposure():
    now = 1.e15
    process = body(now=now, bath=scene(gradient=10.))
    path = start(process, distance=.9)
    epoch = path.epochs[-1]
    assert epoch.completion_rounding_seconds > 0
    target = float(epoch.completion_at_seconds)
    elapsed = float(Fraction(target)-Fraction(now))
    work = epoch.motion.duration_seconds
    expected = 309.+(ramp(work, slope=20.)-309.)*math.exp(-.25*(elapsed-work))
    state = process.check_interval(target, trajectory=at(path, target, complete=True))
    assert skin(state) == pytest.approx(expected, abs=2e-8)
    assert abs(state.energy_residual_j) <= state.energy_tolerance_j


def test_zero_exchange_remains_stationary_even_with_varying_reservoirs_without_invented_heat():
    process = body(exchange=profile(conductance=0., convection=0., emissivity=0.))
    path = start(process)
    state = process.check_interval(4., trajectory=at(path, 4., complete=True))
    assert skin(state) == state.core_temperature_kelvin == 300.
    assert state.stored_energy_change_j == state.environment_heat_into_body_j == 0.


@pytest.mark.parametrize('change', ['owner', 'origin', 'source', 'horizon', 'chosen-law'])
def test_foreign_rewritten_or_wrong_horizon_candidate_rejects_without_mutation(change):
    process = body()
    path = start(process)
    candidate = at(path, 1.)
    if change == 'owner':
        candidate = replace(candidate, person=2)
    elif change == 'origin':
        candidate = origin(pose=Pose(1., 0., 0.)).start_motion(
            walk(pose=Pose(1., 0., 0.)), transition_ref='actual-start').commit_through(1.)
    elif change == 'source':
        candidate = replace(candidate, source_ref='another-source')
    elif change == 'horizon':
        candidate = at(path, 2.)
    else:
        candidate = origin().start_motion(walk(distance=10.), transition_ref='actual-start').commit_through(1.)
    before = pickle.dumps(process)
    with pytest.raises(ThermalModelUnavailable):
        process.advance_to(1., trajectory=candidate)
    assert pickle.dumps(process) == before


def test_future_spatial_preview_requires_explicit_current_horizon_candidate():
    process = body()
    start(process)
    before = pickle.dumps(process)
    with pytest.raises(ThermalModelUnavailable, match='horizon'):
        process.check_interval(1.)
    assert pickle.dumps(process) == before


def test_out_of_scene_prefix_fails_before_any_heat_or_path_commit():
    process = body(bath=scene(xmax=2.))
    path = start(process)
    before = pickle.dumps(process)
    with pytest.raises(ThermalSceneUnavailable):
        process.advance_to(2., trajectory=at(path, 2.))
    assert pickle.dumps(process) == before


@pytest.mark.parametrize('change', ['trajectory-copy', 'field-value', 'equal-field-replacement'])
def test_changed_current_scene_or_trajectory_pin_rejects_purely(change):
    process = body()
    if change == 'trajectory-copy':
        process.trajectory = replace(process.trajectory)
    elif change == 'field-value':
        object.__setattr__(process.environment.air_field, 'x_gradient_kelvin_per_m', Fraction(2))
    else:
        object.__setattr__(process.environment, 'air_field', replace(process.environment.air_field))
    before = pickle.dumps(process)
    with pytest.raises(ThermalModelUnavailable):
        process.check_interval(0.)
    assert pickle.dumps(process) == before


def test_constructor_refuses_fabricated_historical_exposure_and_fixed_bath_path_mix():
    path = origin().start_motion(walk(), transition_ref='prior-start').commit_through(1.)
    with pytest.raises(ThermalModelUnavailable):
        ThermalBody(1, body_mass=mass_account(at=1.), initialization=initialization(),
            profile=profile(), environment=scene(), trajectory=path, now_seconds=1.)
    with pytest.raises(ValueError):
        ThermalBody(1, body_mass=mass_account(), initialization=initialization(),
            profile=profile(), environment=environment(), trajectory=origin(), now_seconds=0.)


@pytest.mark.parametrize('external', [False, True])
def test_positive_unresolved_exchange_is_rejected_without_a_minimum_heat_pulse(external):
    initial = initialization(core_temperature=300. if external else 310., skin_temperature=300.)
    exchange = profile(conductance=0. if external else 3., convection=2. if external else 0.)
    process = body(state=initial, exchange=exchange, bath=scene(air=301., gradient=0.))
    candidate = at(process.trajectory, 1e-20)
    before = pickle.dumps(process)
    with pytest.raises(ThermalModelUnavailable, match='represent|resolution'):
        process.check_interval(1e-20, trajectory=candidate)
    assert pickle.dumps(process) == before


def test_real_cooling_then_warming_can_return_to_initial_temperature_without_being_called_unresolved():
    process = body(state=initialization(core_temperature=305., skin_temperature=305.))
    path = start(process, distance=20.)
    target = brentq(lambda t: ramp(t, initial=305.)-305., 4., 5., xtol=1e-14)
    middle = process.check_interval(2., trajectory=at(path, 2.))
    state = process.check_interval(target, trajectory=at(path, target))
    assert skin(middle) < 305.
    assert skin(state) == pytest.approx(305., abs=2e-8)
    assert dict(state.skin_rates_kelvin_per_second)['hand'] > 0
    assert abs(state.environment_heat_into_body_j) < 1e-7
    assert abs(state.energy_residual_j) <= state.energy_tolerance_j


def test_abandon_then_turn_keeps_reached_position_and_its_real_passive_exposure():
    process = body()
    path = start(process)
    process.advance_to(1., trajectory=at(path, 1.))
    process.replace_trajectory(process.trajectory.abandon(transition_ref='actual-abandon'))
    reached = process.trajectory.pose_at(1.)
    turning = Motion('turn', 'selected-turn', reached.x_m, reached.z_m, reached.heading_radians,
                     0., math.pi/2, math.pi/2, walk().profile)
    process.replace_trajectory(process.trajectory.start_motion(turning, transition_ref='actual-turn'))
    initial = skin(process._state)
    target = float(process.trajectory.epochs[-1].completion_at_seconds)
    elapsed = float(Fraction(target)-Fraction(1.))
    state = process.check_interval(target, trajectory=at(process.trajectory, target, complete=True))
    assert skin(state) == pytest.approx(302.+(initial-302.)*math.exp(-.25*elapsed), abs=2e-8)
    assert process.trajectory.pose_at(target).x_m == reached.x_m == 2.


def test_same_time_candidate_cannot_rewrite_an_already_closed_exposure_epoch():
    process = body()
    path = start(process)
    process.advance_to(1., trajectory=at(path, 1.))
    process.replace_trajectory(process.trajectory.pause(transition_ref='actual-pause'))
    process.advance_to(2., trajectory=at(process.trajectory, 2.))
    rewritten = origin().start_motion(walk(), transition_ref='actual-start').commit_through(.5)
    rewritten = rewritten.pause(transition_ref='actual-pause').commit_through(2.)
    before = pickle.dumps(process)
    with pytest.raises(ThermalModelUnavailable):
        process.check_interval(2., trajectory=rewritten)
    assert pickle.dumps(process) == before

