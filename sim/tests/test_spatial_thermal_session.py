"""Actual selected motion changes encountered heat; no behavior policy supplied."""
from copy import copy
from fractions import Fraction
import math
import pickle

import pytest

from affine_thermal_scene import AffineKelvinField, AffineThermalScene, ThermalSceneUnavailable
from body_mass import BodyMass, BodyMassMeasurement
from embodied_actions import EmbodiedSession
from individual_control import AttendThermal, IndividualControl, Pause, Wait, WalkForward
from oral_intake import SwallowedMatter
from performed_trajectory import OwnedTrajectory, Pose
from sleep_physiology import SleepHomeostat, adult_laboratory_reference
from thermal_body import (PassiveThermalProfile, SkinHeatExchange, ThermalBody,
    ThermalBodyInitialization, ThermalSkinInitialization, ThermalModelUnavailable)
from thermal_response import SkinMeanBasis, ThermalResponseProfile
from thermal_sensation import ThermalSense
from test_cued_memory import FixtureChooser
from test_ground_motion import Nature, profile as motor_profile


SITE = 'hand-dorsum'


def environment(*,right='25',gradient='1'):
    air = AffineKelvinField('300',gradient,'0','synthetic-air-gradient','Prescribed external reservoir, not weather')
    radiant = AffineKelvinField('300','0','0','synthetic-radiant','Independent fixed radiant reservoir')
    return AffineThermalScene(x_min_m='-25',x_max_m=right,z_min_m='-25',z_max_m='25',
        origin_x_m='-10',origin_z_m='0',air_field=air,radiant_field=radiant,
        source_ref='synthetic-spatial-scene',applicability='Software physics fixture; no human calibration')


def scene(*,people=1,right='25',gradient='1',initial_ref='actual-initial-pose',sensing=False):
    session = EmbodiedSession(Nature())
    for person in range(1,people+1):
        session.register(person,(2,1),carrying_capacity_kg=100.,body_source_ref='synthetic-body')
        session.attach_motor(person,profile=motor_profile(),heading_radians=0.)
    session.attach_intake_body(1,SwallowedMatter(1))
    mass = BodyMass(1,body=session.intake_bodies[1],
        measurement=BodyMassMeasurement('10','synthetic-native-mass','Software fixture'),at_seconds=0.)
    session.attach_body_mass(1,mass)
    session.attach_thermal_environment(environment(right=right,gradient=gradient))
    motor = session.motor_states[1]
    path = OwnedTrajectory.initialized(1,origin_seconds=0.,pose=Pose(motor.x_m,motor.z_m,motor.heading_radians),
        source_ref='synthetic-actual-pose',applicability='Physical path only',transition_ref=initial_ref)
    initial = ThermalBodyInitialization('8',5.,300.,
        (ThermalSkinInitialization(SITE,'2',2.,300.),),'synthetic-thermal-initialization','Software fixture')
    profile = PassiveThermalProfile((SkinHeatExchange(SITE,0.,.5,2.,0.),),1000.,
        'synthetic-passive-profile','Isolated core and single convective skin; no work heat')
    body = ThermalBody(1,body_mass=mass,initialization=initial,profile=profile,
        environment=session.thermal_environment,trajectory=path,now_seconds=0.)
    session.attach_thermal_body(1,body)
    if sensing:
        basis = SkinMeanBasis('synthetic-one-site',((SITE,'1'),),'synthetic-basis','Software fixture')
        response = ThermalResponseProfile(SITE,26.85,26.85,.2,.15,.45,.15,19.,46.,0.,
            'synthetic-response','Conditional report fixture, not human calibration',basis.reference)
        session.attach_thermal_sense(1,ThermalSense(1,profile=response,mean_skin_basis=basis,now_seconds=0.))
    return session,body


def skin(body):
    return dict(body.check_interval(body.now_seconds).skin_temperatures_kelvin)[SITE]


def test_real_performed_walk_from_equilibrium_changes_actual_heat_and_matches_analytic_solution():
    session,body = scene()
    session.start_motion(1,distance_m=4.,choice_ref='chosen-walk')
    assert body.trajectory is session.thermal_trajectories[1]
    assert session.now_seconds == 0. and skin(body) == 300.
    assert session.advance_to(100.) == 2.
    expected = 300.+2.*(2.-(1.-math.exp(-.25*2.))/.25)
    assert skin(body) == pytest.approx(expected,abs=3e-8)
    assert session.motor_states[1].x_m == -6.
    assert body.trajectory.epochs[-1].transition_kind == 'completion'
    assert body.origin_seconds == 0. and abs(body.audit_state()['energy_residual_j']) <= body.audit_state()['energy_tolerance_j']
    assert not any(record.kind == 'observation' for record in session.people[1].actions.experiences.records)


def test_equivalent_stationary_time_and_uniform_scene_do_not_get_a_walking_heat_bonus():
    stationary,still_body = scene()
    stationary.start_wait(1,duration_seconds=2.,choice_ref='chosen-wait')
    stationary.advance_to(2.)
    assert skin(still_body) == 300.
    uniform,uniform_body = scene(gradient='0')
    uniform.start_motion(1,distance_m=4.,choice_ref='chosen-walk')
    uniform.advance_to(2.)
    assert skin(uniform_body) == 300.
    assert len(still_body.trajectory.epochs) == 1


def test_pause_wait_resume_abandon_keep_reached_exposure_and_original_heat_origin():
    session,body = scene()
    session.start_motion(1,distance_m=8.,choice_ref='chosen-walk')
    session.advance_to(1.)
    session.pause(1)
    paused_x = session.motor_states[1].x_m
    before = skin(body)
    session.advance_to(20.)
    assert session.motor_states[1].x_m == paused_x == -8.
    assert before < skin(body) < 302.
    assert body.trajectory.epochs[-1].transition_kind == 'pause'
    session.resume(1)
    session.advance_to(21.)
    assert session.motor_states[1].x_m == -6.
    session.abandon(1)
    session.advance_to(30.)
    assert session.motor_states[1].x_m == -6. and body.origin_seconds == 0.
    assert body.trajectory.epochs[-1].transition_kind == 'abandon'
    assert body.trajectory is session.thermal_trajectories[1]
    assert not session._thermal_motion_bindings


@pytest.mark.parametrize('attach_asleep',[False,True])
def test_actual_sleep_pauses_motion_while_heat_continues_and_waking_does_not_restart(attach_asleep):
    session,body = scene()
    if not attach_asleep:
        session.attach_sleep_process(1,SleepHomeostat(kinetics=adult_laboratory_reference(),initial_s=.2,
            sleeping=False,now_seconds=0.))
    session.start_motion(1,distance_m=8.,choice_ref='chosen-walk')
    session.advance_to(1.)
    if attach_asleep:
        session.attach_sleep_process(1,SleepHomeostat(kinetics=adult_laboratory_reference(),initial_s=.2,
            sleeping=True,now_seconds=1.))
    else:
        session.set_actual_sleep(1,True,source_ref='actual-onset')
    session.advance_to(10.)
    assert session.motor_states[1].x_m == -8. and skin(body) > 300.
    assert body.trajectory.epochs[-1].transition_kind == 'pause'
    session.set_actual_sleep(1,False,source_ref='actual-wake')
    session.advance_to(12.)
    assert session.motor_states[1].x_m == -8. and session.people[1].actions.clock.paused
    session.resume(1)
    session.advance_to(13.)
    assert session.motor_states[1].x_m == -6.


def test_direct_split_unrelated_completions_and_checkpoint_preserve_path_and_actual_heat():
    original,body = scene(people=2)
    original.start_motion(1,distance_m=20.,choice_ref='chosen-walk')
    original.start_wait(2,duration_seconds=1.,choice_ref='other-wait')
    assert original.advance_to(10.) == 1.
    restored = pickle.loads(pickle.dumps(original))
    original.advance_to(10.)
    for at in (1.25,2.,3.,4.,5.,8.,10.):
        restored.advance_to(at)
        restored.check_private_state()
    other_body = restored.thermal_bodies[1]
    assert original.thermal_trajectories[1] == restored.thermal_trajectories[1]
    assert vars(original.motor_states[1]) == vars(restored.motor_states[1])
    assert skin(body) == skin(other_body)
    assert body.audit_state()['environment_heat_into_body_j'] == other_body.audit_state()['environment_heat_into_body_j']
    assert len(body.trajectory.epochs) == 3
    assert body.trajectory is original.thermal_trajectories[1]
    assert other_body.trajectory is restored.thermal_trajectories[1]


def test_scene_domain_failure_rejects_whole_interval_before_any_actor_or_body_advances():
    session,body = scene(people=2,right='-7')
    session.start_motion(1,distance_m=8.,choice_ref='chosen-walk')
    session.start_wait(2,duration_seconds=10.,choice_ref='other-wait')
    before = pickle.dumps(session)
    with pytest.raises((ThermalSceneUnavailable,ThermalModelUnavailable,ValueError)):
        session.advance_to(2.)
    assert pickle.dumps(session) == before
    assert session.now_seconds == 0. and skin(body) == 300.


@pytest.mark.parametrize('kind',['path-alias','motor','profile','motion','actor-clock','scene','pose'])
def test_changed_spatial_physical_link_is_rejected_before_private_view_or_any_work(kind):
    session,body = scene()
    session.start_motion(1,distance_m=4.,choice_ref='chosen-walk')
    control = IndividualControl(session)
    if kind == 'path-alias':session.thermal_trajectories[1] = copy(body.trajectory)
    elif kind == 'motor':session.motor_states[1] = copy(session.motor_states[1])
    elif kind == 'profile':session.motor_states[1].profile = copy(session.motor_states[1].profile)
    elif kind == 'motion':session.motions[1] = copy(session.motions[1])
    elif kind == 'actor-clock':session.people[1].actions.clock = copy(session.people[1].actions.clock)
    elif kind == 'scene':object.__setattr__(session.thermal_environment.air_field,'at_origin_kelvin',Fraction(301))
    else:session.motor_states[1].x_m += .01
    before = pickle.dumps(session)
    with pytest.raises((ThermalModelUnavailable,RuntimeError,ValueError)):
        control.view(1)
    with pytest.raises((ThermalModelUnavailable,RuntimeError,ValueError)):
        session.advance_to(1.)
    assert pickle.dumps(session) == before


def test_turn_and_pure_observers_do_not_change_position_dependent_bath_or_create_epochs():
    session,body = scene()
    session.start_motion(1,angle_radians=math.pi,choice_ref='chosen-turn')
    before = pickle.dumps(session)
    for _ in range(5):
        session.check_private_state()
        body.check_interval(0.)
    assert pickle.dumps(session) == before
    session.advance_to(2.)
    assert (session.motor_states[1].x_m,session.motor_states[1].z_m) == (-10.,0.)
    assert session.motor_states[1].heading_radians == math.pi
    assert skin(body) == 300. and len(body.trajectory.epochs) == 3


def test_selected_private_thermal_input_follows_actual_encounter_without_physical_map_fields():
    session,body = scene(sensing=True)
    first = FixtureChooser([WalkForward(4.,'chosen-walk')])
    control = IndividualControl(session)
    control.connect(1,first)
    control.choose_all()
    first.intents = [AttendThermal(1.,'chosen-attention')]
    control.request_decision(1,source_ref='explicit-fixture-private-thought')
    control.choose_all()
    control.advance_to(1.)
    view = control.view(1)
    observation = next(m for m in view.messages if m.kind=='observation')
    assert set(observation.content) == {'sensation','site','prediction','request_ref'}
    assert observation.content['sensation'] == 'local-thermal' and skin(body)>300.
    assert not any(hasattr(view,k) for k in ('position','heading','world','scene','temperature','trajectory'))
    assert not any(k in observation.content for k in ('comfort','reward','air','heat','temperature','position'))


def test_late_physical_archive_collision_cannot_commit_path_or_heat_or_other_actor():
    session,body = scene(people=2)
    session.start_motion(1,distance_m=4.,choice_ref='chosen-walk')
    session.start_wait(2,duration_seconds=10.,choice_ref='other-wait')
    archive = session.people[1].actions.experiences
    archive._append('physical:1:1',0.,'physical-outcome','unrelated-existing-record',0.,{})
    before = pickle.dumps(session)
    with pytest.raises(ValueError):session.advance_to(1.)
    assert pickle.dumps(session) == before and session.now_seconds == 0.


def test_controller_checks_spatial_pause_transition_before_starting_other_intents():
    reserved = 'thermal-path:1:chosen-walk:pause:2'
    session,body = scene(initial_ref=reserved)
    session.start_motion(1,distance_m=8.,choice_ref='chosen-walk')
    # Sorted actor0 is validated/committed before actor1. Its new action must
    # not start when the later actor's physical transition cannot be recorded.
    session.register(0,(2,1),carrying_capacity_kg=100.,body_source_ref='synthetic-other-body')
    control = IndividualControl(session)
    control.connect(0,FixtureChooser([Wait(1.,'other-new-wait')]))
    control.connect(1,FixtureChooser([Pause('chosen-pause')]))
    before = pickle.dumps(session)
    with pytest.raises(ValueError,match='unique'):
        control.choose_all()
    assert pickle.dumps(session) == before and session.people[0].actions.clock.action is None


@pytest.mark.parametrize('kind',['pause','resume','abandon'])
def test_failed_same_time_physical_transition_is_preflighted_before_action_or_path_commit(kind):
    ordinal = 3 if kind == 'resume' else 2
    session,body = scene(initial_ref=f'thermal-path:1:chosen-walk:{kind}:{ordinal}')
    session.start_motion(1,distance_m=8.,choice_ref='chosen-walk')
    if kind == 'resume':session.pause(1)
    before = pickle.dumps(session)
    with pytest.raises(ValueError,match='unique'):
        getattr(session,kind)(1)
    assert pickle.dumps(session) == before


@pytest.mark.parametrize('route',['set','attach'])
def test_failed_sleep_pause_does_not_change_actual_sleep_or_register_a_new_process(route):
    session,body = scene(initial_ref='thermal-path:1:chosen-walk:pause:2')
    if route == 'set':
        session.attach_sleep_process(1,SleepHomeostat(kinetics=adult_laboratory_reference(),initial_s=.2,
            sleeping=False,now_seconds=0.))
    session.start_motion(1,distance_m=8.,choice_ref='chosen-walk')
    before = pickle.dumps(session)
    with pytest.raises(ValueError,match='unique'):
        if route == 'set':session.set_actual_sleep(1,True,source_ref='actual-onset')
        else:session.attach_sleep_process(1,SleepHomeostat(kinetics=adult_laboratory_reference(),initial_s=.2,
            sleeping=True,now_seconds=0.))
    assert pickle.dumps(session) == before


def test_selected_thermal_output_collision_cannot_advance_actual_path_heat_or_other_person():
    session,body = scene(people=2,sensing=True)
    session.start_motion(1,distance_m=4.,choice_ref='chosen-walk')
    session.start_wait(2,duration_seconds=10.,choice_ref='other-wait')
    # Explicit owned diagnostic request; no attention policy is introduced.
    session.thermal_senses[1].request_sample(duration_seconds=1.,request_ref='chosen-attention')
    archive = session.people[1].actions.experiences
    archive._append('thermal:1:1',0.,'observation','preexisting-internal-record',0.,{})
    before = pickle.dumps(session)
    with pytest.raises(ValueError):session.advance_to(1.)
    assert pickle.dumps(session) == before and session.now_seconds == 0.


@pytest.mark.parametrize('invalid',['pose','active'])
def test_spatial_body_attachment_requires_actual_idle_motor_origin_without_fabricated_history(invalid):
    session,_ = scene(people=2)
    session.attach_intake_body(2,SwallowedMatter(2))
    mass = BodyMass(2,body=session.intake_bodies[2],
        measurement=BodyMassMeasurement('10','synthetic-second-mass','Software fixture'),at_seconds=0.)
    session.attach_body_mass(2,mass)
    p = Pose(-9.,0.,0.) if invalid == 'pose' else Pose(-10.,0.,0.)
    path = OwnedTrajectory.initialized(2,origin_seconds=0.,pose=p,source_ref='synthetic-second-pose',
        applicability='Software fixture',transition_ref='second-initial')
    candidate = ThermalBody(2,body_mass=mass,initialization=ThermalBodyInitialization('8',5.,300.,
        (ThermalSkinInitialization(SITE,'2',2.,300.),),'second-initial','Software fixture'),
        profile=PassiveThermalProfile((SkinHeatExchange(SITE,0.,.5,2.,0.),),1000.,'second-profile','Software fixture'),
        environment=session.thermal_environment,trajectory=path,now_seconds=0.)
    if invalid == 'active':session.start_motion(2,distance_m=4.,choice_ref='already-chosen-walk')
    before = pickle.dumps(session)
    with pytest.raises(ThermalModelUnavailable,match='actual idle motor'):
        session.attach_thermal_body(2,candidate)
    assert pickle.dumps(session) == before and set(session.thermal_bodies) == {1}


@pytest.mark.parametrize('sensing',[False,True])
def test_removed_spatial_body_cannot_leave_orphaned_owned_registry_passing_private_or_physical_boundary(sensing):
    session,body = scene(sensing=sensing)
    control = IndividualControl(session)
    # Simulate a restored graph that lost its body/sense registry entries,
    # while original actor/path bindings still retain the spatial process.
    session.thermal_bodies.clear()
    session.thermal_senses.clear()
    before = pickle.dumps(session)
    with pytest.raises(ThermalModelUnavailable,match='registr'):
        control.view(1)
    with pytest.raises(ThermalModelUnavailable,match='registr'):
        session.advance_to(1.)
    assert pickle.dumps(session) == before


SPATIAL_REGISTRIES = ('thermal_trajectories','_thermal_actor_bindings','_thermal_motion_bindings')


class RestoredDictSubclass(dict):
    pass


def empty_restored_spatial_graph():
    session,body = scene()
    # Preserve actual native body, motor pose and supplied external scene.
    # Remove every attachment, so these checks concern an empty saved group.
    for name in ('thermal_bodies','thermal_senses')+SPATIAL_REGISTRIES:
        getattr(session,name).clear()
    return session,body


def assert_invalid_restored_group_rejects_view_and_attachment_without_mutation(session,body):
    control = IndividualControl(session)
    before = pickle.dumps(session)
    for action in (session.check_private_state, lambda: control.view(1),
                   lambda: session.attach_thermal_body(1,body)):
        with pytest.raises(ThermalModelUnavailable,match='registr'):
            action()
        assert pickle.dumps(session) == before
    assert session.thermal_bodies == {} and session.thermal_senses == {}


@pytest.mark.parametrize('mask',[1,2,3,4,5,6])
def test_partial_empty_restored_spatial_group_rejects_before_private_input_or_attachment(mask):
    session,body = empty_restored_spatial_graph()
    for index,name in enumerate(SPATIAL_REGISTRIES):
        if not mask & (1<<index):delattr(session,name)
    # The original out-only repro accepted this check before attachment.
    # The installed invariant now correctly rejects that earlier boundary.
    assert_invalid_restored_group_rejects_view_and_attachment_without_mutation(session,body)


@pytest.mark.parametrize('name',SPATIAL_REGISTRIES)
@pytest.mark.parametrize('kind',['list','tuple','none','dict-subclass'])
def test_wrong_empty_restored_spatial_registry_type_rejects_before_mutation(name,kind):
    session,body = empty_restored_spatial_graph()
    value = {'list':[],'tuple':(),'none':None,'dict-subclass':RestoredDictSubclass()}[kind]
    setattr(session,name,value)
    assert_invalid_restored_group_rejects_view_and_attachment_without_mutation(session,body)


@pytest.mark.parametrize('first,second',[
    ('thermal_trajectories','_thermal_actor_bindings'),
    ('thermal_trajectories','_thermal_motion_bindings'),
    ('_thermal_actor_bindings','_thermal_motion_bindings'),
    *[(name,base) for name in SPATIAL_REGISTRIES for base in ('thermal_bodies','thermal_senses')],
    ('thermal_bodies','thermal_senses')])
def test_empty_thermal_registry_aliases_reject_before_private_input_or_attachment(first,second):
    session,body = empty_restored_spatial_graph()
    setattr(session,first,getattr(session,second))
    assert_invalid_restored_group_rejects_view_and_attachment_without_mutation(session,body)


def test_all_absent_older_spatial_registry_group_remains_pure_until_explicit_valid_attachment():
    session,body = empty_restored_spatial_graph()
    for name in SPATIAL_REGISTRIES:delattr(session,name)
    before = pickle.dumps(session)
    control = IndividualControl(session)
    session.check_private_state()
    control.view(1)
    assert pickle.dumps(session) == before
    assert not any(hasattr(session,name) for name in SPATIAL_REGISTRIES)
    session.attach_thermal_body(1,body)
    assert session.thermal_bodies[1] is body
    assert session.thermal_trajectories[1] is body.trajectory
    assert session._thermal_actor_bindings[1][0] is body
    assert session._thermal_motion_bindings == {}
    assert len({id(getattr(session,name)) for name in SPATIAL_REGISTRIES}) == 3
    session.check_private_state()


def test_all_absent_spatial_group_cannot_install_into_aliased_older_body_and_sense_maps():
    session,body = empty_restored_spatial_graph()
    for name in SPATIAL_REGISTRIES:delattr(session,name)
    session.thermal_senses = session.thermal_bodies
    before = pickle.dumps(session)
    with pytest.raises(ThermalModelUnavailable,match='registr'):
        session.attach_thermal_body(1,body)
    assert pickle.dumps(session) == before


def test_older_fixed_bath_with_all_spatial_maps_absent_keeps_normal_physics_without_inventing_paths():
    from test_thermal_session import scene as fixed_scene
    session,control,body,_ = fixed_scene()
    for name in SPATIAL_REGISTRIES:delattr(session,name)
    before = pickle.dumps(session)
    session.check_private_state()
    control.view(1)
    assert pickle.dumps(session) == before
    session.start_wait(1,duration_seconds=1.,choice_ref='existing-fixed-mode-wait')
    session.advance_to(1.)
    assert body.now_seconds == 1. and body.trajectory is None
    assert not any(hasattr(session,name) for name in SPATIAL_REGISTRIES)
