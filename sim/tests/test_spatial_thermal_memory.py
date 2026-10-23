"""Performed path -> passive heat -> private prediction -> imperfect memory.

Explicit diagnostic commands exercise the connection, not a supplied human
chooser. Every body, field, timing and memory coefficient here is synthetic.
"""
from fractions import Fraction
import pickle

from affine_thermal_scene import AffineKelvinField, AffineThermalScene
from body_mass import BodyMass, BodyMassMeasurement
from individual_control import (AttendThermal, BindWorking, EncodeMemory,
    IndividualControl, RecallMemory, RetrieveWorking, Wait, WalkForward)
from oral_intake import SwallowedMatter
from performed_trajectory import OwnedTrajectory, Pose
from thermal_body import ThermalBody, ThermalBodyInitialization, ThermalSkinInitialization
from thermal_response import SkinMeanBasis, published_hand_profile
from thermal_sensation import (ThermalSense, thermal_representation,
    thermal_representation_space, thermal_state_from_current)
from working_memory import AssociativeWorkingStore, WorkingStoreProfile
from test_cued_memory import FixtureChooser, memory
from test_ground_motion import scene as ground_scene
from test_thermal_session import (SITE, command, finish_memory_connection,
    thermal_observation, thermal_profile)


def scene():
    session=ground_scene()
    session.attach_intake_body(1,SwallowedMatter(1))
    session.attach_body_mass(1,BodyMass(1,body=session.intake_bodies[1],
        measurement=BodyMassMeasurement('70','synthetic-body-measurement','Software fixture only'),at_seconds=0.))
    # Use the same represented initial temperature in both body and bath.
    # An exact decimal string is slightly different from the float body's
    # temperature, so it would not establish the claimed exact equilibrium.
    field=lambda gradient,kind:AffineKelvinField(306.15,gradient,0,
        'synthetic-'+kind+'-field','Externally maintained test reservoir, not actual weather')
    environment=AffineThermalScene(x_min_m=-25,x_max_m=25,z_min_m=-25,z_max_m=25,
        origin_x_m=-10,origin_z_m=0,air_field=field(1,'air'),radiant_field=field('0.5','radiant'),
        source_ref='synthetic-independent-reservoirs',applicability='Software gradient; not measured world climate')
    session.attach_thermal_environment(environment)
    state=session.motor_states[1]
    path=OwnedTrajectory.initialized(1,origin_seconds=0.,pose=Pose(state.x_m,state.z_m,state.heading_radians),
        source_ref='actual-fixture-motor-origin',applicability='Actual represented pose in synthetic motor scene',
        transition_ref='explicit-fixture-original-pose')
    initialization=ThermalBodyInitialization('50',3500.,306.15,(
        ThermalSkinInitialization(SITE,'5',3500.,306.15),
        ThermalSkinInitialization('trunk','15',3500.,306.15)),
        'synthetic-equilibrated-thermal-partition','Software fixture, not human calibration')
    body=ThermalBody(1,body_mass=session.body_masses[1],initialization=initialization,
        profile=thermal_profile(),environment=environment,now_seconds=0.,trajectory=path)
    session.attach_thermal_body(1,body)
    basis=SkinMeanBasis('synthetic-two-site-basis',((SITE,'0.1'),('trunk','0.9')),
        'synthetic-weights','Not the original seven-site human measurement protocol')
    response=published_hand_profile(site=SITE,local_neutral_celsius=33.,mean_neutral_celsius=33.,
        measurement_basis_ref=basis.reference,applicability='Conditional cohort law with synthetic test references/basis')
    sense=ThermalSense(1,profile=response,mean_skin_basis=basis,now_seconds=0.)
    session.attach_thermal_sense(1,sense)
    control=IndividualControl(session);control.connect(1,FixtureChooser([]))
    return session,control,body,sense


def prepared_connection():
    session,control,body,sense=scene()
    session.attach_memory_process(1,memory())
    session.attach_working_store(1,AssociativeWorkingStore(1,profile=WorkingStoreProfile(
        2,1,1.,1.,.5,'synthetic-working-store','Synthetic binding dynamics, no human attention model',
        thermal_representation_space(SITE)),now_seconds=0.))
    command(control,WalkForward(20.,'explicit-diagnostic-walk'))
    control.advance_to(10.)
    command(control,AttendThermal(1.,'selected-postwalk-attention'))
    control.advance_to(11.)
    observed=thermal_observation(control);received=observed.content['prediction']
    command(control,BindWorking(thermal_representation(control.view(1),observed.reference,site=SITE),
        (1.,0.),1.,'selected-postwalk-working-binding'))
    control.advance_to(12.)
    command(control,RetrieveWorking((1.,0.),'selected-postwalk-working-retrieval'))
    control.advance_to(12.5)
    view=control.view(1);recalled=next(m for m in view.messages if m.kind=='recollection')
    state=thermal_state_from_current(view,recalled.reference,site=SITE)
    reconstructed=state.features['local-thermal-impression-v1']['prediction']
    assert reconstructed!=received
    command(control,EncodeMemory(state,('walk-episode',),'postwalk-thermal-episode','selected-postwalk-encoding'))
    control.advance_to(13.5)
    command(control,Wait(1.,'explicit-elapsed-passage'));control.advance_to(14.5)
    command(control,RecallMemory(('walk-episode',),'selected-postwalk-episodic-recall'))
    return session,control,body,sense,received,reconstructed


def test_actual_performed_walk_changes_heat_while_unreceived_world_map_stays_out_of_mind():
    moving,control,body,sense=scene();stationary,_,other,_=scene()
    initial=body.check_interval(0.)
    command(control,WalkForward(20.,'explicit-diagnostic-walk'))
    control.advance_to(10.);stationary.advance_to(10.)
    assert moving.motor_states[1].x_m==10. and stationary.motor_states[1].x_m==-10.
    assert other.check_interval(10.).skin_temperatures_kelvin==initial.skin_temperatures_kelvin
    state=body.check_interval(10.)
    assert all(t>dict(initial.skin_temperatures_kelvin)[site] for site,t in state.skin_temperatures_kelvin)
    assert state.environment_heat_into_body_j>0 and abs(state.energy_residual_j)<=state.energy_tolerance_j
    assert sense.pending is None and sense.history==[]
    assert all(m.kind=='own-action-finished' for m in control.view(1).messages)
    command(control,AttendThermal(1.,'selected-attention'))
    control.advance_to(11.)
    message=thermal_observation(control)
    assert set(message.content)=={'sensation','site','prediction','request_ref'}
    # mind-loop v1 (Claude, Oct 20): 'progress' is the person's own sense of how far along its
    # OWN current act is (0..1) and 'walked_m' how far its own legs have gone in the current walk: bodily and private; still no world map, position or stock here.
    assert set(control.view(1).__dataclass_fields__)=={'person','messages','current_action','paused','progress','walked_m'}


def test_walk_heat_private_prediction_working_reconstruction_actual_recall_checkpoint():
    session,control,body,sense,received,reconstructed=prepared_connection()
    restored=pickle.loads(pickle.dumps(control));end=session.memory_processes[1].pending.ready_at
    control.advance_to((session.now_seconds+end)/2.)
    assert finish_memory_connection(control)==finish_memory_connection(restored)==reconstructed
    assert received!=reconstructed
    assert body.audit_state()==restored.session.thermal_bodies[1].audit_state()
    assert body.trajectory==restored.session.thermal_bodies[1].trajectory
    assert control.decisions==restored.decisions and control.delivered==restored.delivered
    assert session.memory_processes[1].audit_state()['traces'][0]['impression']['local-thermal-impression-v1']['prediction']==reconstructed


def test_observer_partitions_do_not_add_physical_epochs_or_change_heat_private_input_or_recall():
    session,control,body,sense=scene()
    command(control,WalkForward(20.,'same-explicit-walk'))
    restored=pickle.loads(pickle.dumps(control))
    control.advance_to(10.)
    for target in (.1,.6,2.,4.5,7.,10.):
        saved=pickle.dumps(restored)
        restored.view(1)
        progress=restored.session.people[1].actions.clock.preview_progress(target)
        path=restored.session._preview_thermal_trajectories(target,{1:progress})[1]
        restored.session.thermal_bodies[1].check_interval(target,trajectory=path)
        assert saved==pickle.dumps(restored)
        restored.advance_to(target)
    assert body.trajectory==restored.session.thermal_bodies[1].trajectory
    assert len(body.trajectory.epochs)==3
    assert body.audit_state()==restored.session.thermal_bodies[1].audit_state()
    for branch in (control,restored):
        command(branch,AttendThermal(1.,'same-selected-attention'));branch.advance_to(11.)
    assert thermal_observation(control)==thermal_observation(restored)
    assert body.audit_state()==restored.session.thermal_bodies[1].audit_state()


def test_two_people_share_only_the_physical_scene_and_keep_their_own_heat_path_and_private_input():
    session,control,body,sense=scene()
    session.register(2,(2,3),carrying_capacity_kg=10.,body_source_ref='synthetic-second-body')
    session.attach_motor(2,profile=session.motor_states[1].profile,heading_radians=0.)
    session.attach_intake_body(2,SwallowedMatter(2))
    session.attach_body_mass(2,BodyMass(2,body=session.intake_bodies[2],
        measurement=BodyMassMeasurement('70','synthetic-second-measurement','Software fixture only'),at_seconds=0.))
    motor=session.motor_states[2]
    path=OwnedTrajectory.initialized(2,origin_seconds=0.,pose=Pose(motor.x_m,motor.z_m,motor.heading_radians),
        source_ref='actual-second-fixture-pose',applicability='Actual represented pose in synthetic scene',
        transition_ref='explicit-second-fixture-origin')
    second=ThermalBody(2,body_mass=session.body_masses[2],initialization=body.initialization,
        profile=body.profile,environment=session.thermal_environment,now_seconds=0.,trajectory=path)
    session.attach_thermal_body(2,second)
    second_sense=ThermalSense(2,profile=sense.profile,mean_skin_basis=sense.mean_skin_basis,now_seconds=0.)
    session.attach_thermal_sense(2,second_sense)
    session.attach_memory_process(1,memory(1));session.attach_memory_process(2,memory(2))
    control.connect(2,FixtureChooser([]))
    # An explicit diagnostic reception for person2 does not attend for person1.
    second_sense.request_sample(duration_seconds=1.,request_ref='selected-second-attention')
    session.advance_to(1.)
    assert body.environment is second.environment
    assert body.trajectory is not second.trajectory and body._state is not second._state
    assert session.memory_processes[1] is not session.memory_processes[2]
    assert second._state.skin_temperatures_kelvin!=body._state.skin_temperatures_kelvin
    assert control.view(1).messages==() and sense.history==[]
    assert len(control.view(2).messages)==1 and control.view(2).messages[0].kind=='observation'
    assert session.memory_processes[1].audit_state()['traces']==session.memory_processes[2].audit_state()['traces']==[]
