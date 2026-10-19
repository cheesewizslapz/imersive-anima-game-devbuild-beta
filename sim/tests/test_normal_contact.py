"""Conditional mechanics checks; synthetic geometry is not human skin data."""
from fractions import Fraction
import math
import pickle

import pytest
from scipy.integrate import quad

from embodied_actions import CollectionRate
from individual_control import IndividualControl
from load_sensation import LoadSignalPhysics
from normal_contact import ContactModelUnavailable, StaticCircularContact, axis_normal_stress_pa
from test_body_mass import scene as body_scene, ingest
from test_cued_memory import FixtureChooser
from test_private_state import scene


def contact(radius=.01, fraction='1'):
    return StaticCircularContact(radius, fraction, 'synthetic-static-contact-configuration',
        'Conditional half-space, not validated layered skin', 'synthetic-geometry-and-support', 'Software mechanics fixture')


def physics(gravity=1.):
    return LoadSignalPhysics(gravity, 'synthetic-world-gravity', 'Software fixture')


@pytest.mark.parametrize('ratio',[.2,.5,1.,2.,5.])
def test_axis_stress_matches_independent_point_force_traction_integration(ratio):
    radius,force=.01,3.
    # Integrate the point-force kernel against flat-punch surface traction;
    # u=cos(theta) removes the rim singularity. This does not call the closed
    # form used in the implementation or approximate its value by a fixture.
    integral,error=quad(lambda u:(1-u*u+ratio*ratio)**(-2.5),0.,1.,epsabs=1.e-10,epsrel=1.e-12)
    expected=3*force*ratio**3/(2*math.pi*radius**2)*integral
    observed=axis_normal_stress_pa(force_newtons=force,radius_m=radius,depth_m=radius*ratio)
    assert math.isclose(observed,expected,rel_tol=2.e-12)
    assert error < abs(integral)*1.e-9


def test_center_surface_limit_and_far_field_match_separate_mechanical_limits():
    force,radius=3.,.01
    surface=axis_normal_stress_pa(force_newtons=force,radius_m=radius,depth_m=0.)
    assert math.isclose(surface,force/(2*math.pi*radius**2),rel_tol=1.e-15)
    depth=100.
    far=axis_normal_stress_pa(force_newtons=force,radius_m=radius,depth_m=depth)
    assert math.isclose(far,3*force/(2*math.pi*depth**2),rel_tol=2.e-8)


def test_force_linearity_and_length_scaling_have_consistent_si_units():
    base=axis_normal_stress_pa(force_newtons=3,radius_m=.01,depth_m=.002)
    assert axis_normal_stress_pa(force_newtons=6,radius_m=.01,depth_m=.002)==2*base
    scaled=axis_normal_stress_pa(force_newtons=3,radius_m=.1,depth_m=.02)
    assert math.isclose(scaled,base/100,rel_tol=1.e-15)


@pytest.mark.parametrize('force',[-1.,Fraction(-1,2**2000),True,float('nan'),float('inf')])
def test_invalid_force_is_not_a_zero_or_default_physical_signal(force):
    with pytest.raises((ValueError,OverflowError)):
        axis_normal_stress_pa(force_newtons=force,radius_m=.01,depth_m=.002)


@pytest.mark.parametrize('radius,depth',[(0.,.01),(-.01,.01),(.01,-.01),(.01,Fraction(-1,2**2000)),(.01,float('nan')),(float('inf'),.01)])
def test_invalid_geometry_has_no_invented_patch_or_receptor_location(radius,depth):
    with pytest.raises(ValueError):
        axis_normal_stress_pa(force_newtons=1,radius_m=radius,depth_m=depth)


def test_nonzero_unrepresentable_stress_is_not_clipped_or_rounded_to_zero():
    for force in (Fraction(1,2**3000),Fraction(2**3000)):
        with pytest.raises(ContactModelUnavailable):
            axis_normal_stress_pa(force_newtons=force,radius_m=1.,depth_m=1.)
    assert axis_normal_stress_pa(force_newtons=0,radius_m=1.,depth_m=1.)==0


def test_exact_force_and_geometry_can_compensate_without_intermediate_underflow():
    value=axis_normal_stress_pa(force_newtons=Fraction(1,2**1600),radius_m=2.**-800,depth_m=2.**-800)
    assert math.isclose(value,1/(2*math.pi),rel_tol=1.e-15)


def test_conditional_force_sharing_does_not_create_more_force_or_set_a_default():
    assert contact(fraction='1/4').carried_force_newtons(Fraction(3,2),2.)==Fraction(3,4)
    with pytest.raises(ValueError):
        contact(fraction='1.00000001')
    with pytest.raises(ValueError):
        contact(fraction='-0.01')
    with pytest.raises(ValueError):
        StaticCircularContact(.01,1,'','scope','source','applicability')


def test_backend_mechanics_reads_actual_cargo_and_delivers_no_personal_knowledge():
    session,mass,material=body_scene()
    session.attach_world_gravity(physics())
    control=IndividualControl(session)
    for owner in (1,2):
        control.connect(owner,FixtureChooser([]))
    before=pickle.dumps(control)
    first=session.carried_contact_audit(1,contact=contact(),depth_m=.002)
    second=session.carried_contact_audit(2,contact=contact(),depth_m=.002)
    assert first['normal_force_newtons_exact']=='1'
    assert second['normal_force_newtons_exact']=='0'
    assert not first['receptor_felt_touch_identity_or_action_supplied']
    assert pickle.dumps(control)==before
    assert control.view(1).messages==control.view(2).messages==()


def test_ingestion_reduces_carried_contact_force_without_losing_body_mass():
    session,mass,material=body_scene()
    session.attach_world_gravity(physics())
    initial=session.carried_contact_audit(1,contact=contact(),depth_m=.002)
    ingest(session,material)
    session.advance_to(4.)
    current=session.carried_contact_audit(1,contact=contact(),depth_m=.002)
    assert current['normal_force_newtons_exact']=='1/2'
    assert current['axis_normal_stress_pa']==initial['axis_normal_stress_pa']/2
    assert mass.mass_exact_kg==Fraction('70.5') and session.represented_moving_mass_kg(1)==71


def test_checkpoint_partition_and_observation_leave_the_same_contact_state():
    session,_,material=body_scene()
    session.attach_world_gravity(physics())
    ingest(session,material)
    session.advance_to(3.)
    restored=pickle.loads(pickle.dumps(session))
    session.advance_to(8.)
    for end in (4.,5.,7.,8.):
        before=pickle.dumps(restored)
        restored.carried_contact_audit(1,contact=contact(),depth_m=.002)
        assert pickle.dumps(restored)==before
        restored.advance_to(end)
    assert session.carried_contact_audit(1,contact=contact(),depth_m=.002)==restored.carried_contact_audit(1,contact=contact(),depth_m=.002)
    assert restored.represented_moving_mass_kg(1)==71


def test_gravity_is_shared_with_existing_load_receivers_and_query_never_initializes_it():
    from test_load_sensation import receiver
    session=scene()
    before=pickle.dumps(session)
    with pytest.raises(ContactModelUnavailable,match='gravity'):
        session.carried_contact_audit(1,contact=contact(),depth_m=.002)
    assert pickle.dumps(session)==before
    session.attach_world_gravity(physics())
    before=pickle.dumps(session)
    with pytest.raises(ValueError,match='gravity'):
        session.attach_world_gravity(physics(2.))
    assert pickle.dumps(session)==before
    sense=receiver(1)
    session.attach_load_sense(1,sense)
    assert sense.physics.gravity_m_s2==session.load_signal_physics.gravity_m_s2==1.


def test_actual_collection_changes_force_without_a_query_collecting_extra_matter():
    from test_load_sensation import scene as source_scene
    session,_=source_scene(stock=10.)
    initial=session.sources['patch'].quantity
    session.start_collection(1,'patch',duration_seconds=4.,rate=CollectionRate(1.,'synthetic-rate'),choice_ref='selected-collection')
    session.advance_to(2.)
    before=pickle.dumps(session)
    result=session.carried_contact_audit(1,contact=contact(),depth_m=.002)
    assert result['normal_force_newtons_exact']=='2'
    assert session.people[1].load_exact_kg==2 and initial-session.sources['patch'].quantity==2
    assert pickle.dumps(session)==before


def test_unencountered_source_stock_does_not_change_a_carried_contact_calculation():
    from test_load_sensation import scene as source_scene
    results=[]
    for stock in (1.,10000.):
        session,_=source_scene(stock=stock)
        results.append(session.carried_contact_audit(1,contact=contact(),depth_m=.002))
    assert results[0]==results[1]


def test_backend_contact_during_actual_sleep_does_not_create_an_awake_percept():
    from test_sleep_physiology import body
    session,_,_=body_scene()
    session.attach_world_gravity(physics())
    session.attach_sleep_process(1,body(sleeping=True))
    before=pickle.dumps(session)
    result=session.carried_contact_audit(1,contact=contact(),depth_m=.002)
    assert result['normal_force_newtons_exact']=='1' and session.is_asleep(1)
    assert pickle.dumps(session)==before
    assert session.people[1].actions.experiences.records==()


def test_old_unconnected_gravity_stays_missing_until_explicit_initialization():
    session=scene()
    del session.load_signal_physics
    restored=pickle.loads(pickle.dumps(session))
    with pytest.raises(ContactModelUnavailable):
        restored.carried_contact_audit(1,contact=contact(),depth_m=.002)
    assert not hasattr(restored,'load_signal_physics')
    restored.attach_world_gravity(physics())
    assert restored.people[1].inventory=={} and restored.people[1].actions.experiences.records==()
