"""Conditional math and private integration; profiles/commands are synthetic."""
import copy
from dataclasses import replace
import math
import pickle

import numpy as np
import pytest

from diffusion_passage import PassageUnavailable, _accept_ratio, _normalized_sample, preview_passage
from individual_control import (CompareLoad, CancelComparison, CollectionBinding, CollectHere,
    DecisionPending, FeelLoad, BindWorking, RetrieveWorking, MindMessage, MindView, Wait)
from perceptual_comparison import ComparisonProfile, PerceptualComparison
from personal_experience import _encode
from sim_rng import Stream
from test_cued_memory import FixtureChooser
from test_load_sensation import scene
from test_working_memory import store
from working_memory import LOAD_SIGNAL_SPACE, load_representation
from embodied_actions import CollectionRate


def profile():
    return ComparisonProfile(1., 1., 1., 'synthetic-comparison',
                             'Software fixture only; no empirical human calibration')


def process(person=1, now=0.):
    return PerceptualComparison(person, profile=profile(), run_seed=19, now_seconds=now)


def view(current=3., remembered=1., *, person=1, episodic=False):
    recall = ({'recalled': True, 'impression': {'load-impression': remembered}, 'request_ref': 'retrieve'}
              if episodic else {'working_representation': [remembered], 'request_ref': 'retrieve',
                                'representation_space': LOAD_SIGNAL_SPACE})
    return MindView(person, (
        MindMessage('now', 'observation', _encode(dict(sensation='carried-load', reading=current, request_ref='sense'))),
        MindMessage('past', 'recollection', _encode(recall))), None, False)


def request(p, v=None, ref='compare'):
    return p.request_comparison(view() if v is None else v, current_ref='now', remembered_ref='past', request_ref=ref)


@pytest.mark.parametrize('mu', [0., .25, 1., 4., 12.])
def test_time_law_against_independent_backward_equation_laplace_transform(mu):
    # Solve (1/2)u''+mu*u'=q*u, u(-1)=u(1)=1, evaluate at x=0.
    # This transform is independent of the image rejection algorithm.
    rng = Stream(173, f'law:{mu}')
    t = np.array([_normalized_sample(rng, mu) for _ in range(18000)])
    expected_mean = math.tanh(mu)/mu if mu else 1.
    variance = ((math.tanh(mu)-mu/(math.cosh(mu)**2))/mu**3 if mu else 2./3.)
    assert abs(t.mean()-expected_mean) < 6.*math.sqrt(variance/len(t))
    for q in (.2, 1., 3.):
        expected = math.cosh(mu)/math.cosh(math.sqrt(mu*mu+2.*q))
        measured = np.exp(-q*t)
        assert abs(measured.mean()-expected) < 6./math.sqrt(4.*len(t))
    assert np.all(np.isfinite(t)) and np.all(t>0.)


def test_boundary_frequency_and_time_independence_and_sign_reversal():
    rng = Stream(73, 'joint-law')
    times, upper = [], []
    for _ in range(2200):
        sample, rng = preview_passage(rng, drift=.4, noise_sd=1., bound=1.)
        times.append(sample.seconds); upper.append(sample.upper_boundary)
    times, upper = np.array(times), np.array(upper)
    p=1./(1.+math.exp(-.8))
    assert abs(upper.mean()-p) < 6.*math.sqrt(p*(1-p)/len(upper))
    assert abs(times[upper].mean()-times[~upper].mean()) < .2
    for drift in (.1, 2., 40.):
        rng = Stream(19,'reversal')
        positive, a = preview_passage(rng, drift=drift, noise_sd=1., bound=1.)
        negative, b = preview_passage(rng, drift=-drift, noise_sd=1., bound=1.)
        assert positive.seconds == negative.seconds
        assert positive.upper_boundary != negative.upper_boundary
        assert pickle.dumps(a) == pickle.dumps(b)


def test_scaling_preview_checkpoint_and_extreme_compensated_units():
    rng = Stream(13,'scaling'); before=pickle.dumps(rng)
    base,a = preview_passage(rng, drift=.3, noise_sd=1., bound=1.)
    scaled,b = preview_passage(rng, drift=.3/4., noise_sd=.5, bound=1.)
    assert scaled.seconds == 4.*base.seconds and scaled.upper_boundary == base.upper_boundary
    compensated,c = preview_passage(rng, drift=.3e200, noise_sd=1.e200, bound=1.e200)
    assert compensated.seconds == pytest.approx(base.seconds)
    assert compensated.upper_boundary == base.upper_boundary
    assert pickle.dumps(rng) == before
    assert preview_passage(pickle.loads(before),drift=.3,noise_sd=1.,bound=1.)[0] == base


@pytest.mark.parametrize('kwargs', [dict(drift=float('nan'),noise_sd=1.,bound=1.),
    dict(drift=1.,noise_sd=0.,bound=1.),dict(drift=1.,noise_sd=1.,bound=-1.),
    dict(drift=1.e300,noise_sd=1.e-300,bound=1.),dict(drift=0.,noise_sd=1.e300,bound=1.e-300)])
def test_invalid_or_unrepresentable_diffusion_never_consumes_original_stream(kwargs):
    rng=Stream(13,'invalid'); before=pickle.dumps(rng)
    with pytest.raises((ValueError,PassageUnavailable)):
        preview_passage(rng,**kwargs)
    assert pickle.dumps(rng)==before


def test_series_agrees_with_independent_absorbing_heat_density_near_switch():
    # Independent Fourier sum, not the normalized series used by acceptance.
    for t in (.7,.999999,1.,1.000001,1.4,3.):
        g = sum((-1.)**k*(2*k+1)*math.pi/4.*math.exp(-(2*k+1)**2*math.pi**2*t/8.) for k in range(80))
        h = math.exp(-.5/t)/math.sqrt(2.*math.pi*t**3)
        ratio=g/h
        assert _accept_ratio(t,ratio*.999) is True
        if ratio*1.001 < 1.:
            assert _accept_ratio(t,ratio*1.001) is False


@pytest.mark.parametrize('episodic',[False,True])
def test_selected_comparison_needs_elapsed_time_and_returns_only_fallible_judgment(episodic):
    p=process(); pending=request(p,view(episodic=episodic))
    assert p.advance_to(pending.ready_at/2.) is None
    event=p.advance_to(pending.ready_at)
    assert event.completed and set(event.content)=={'judgment','request_ref'}
    assert event.content['judgment'] in ('current_signal_greater','current_signal_less')
    event.content['judgment']='modified'
    assert p.history[-1].content['judgment']!='modified'


def test_preflight_cancel_and_partition_checkpoint_do_not_redraw_or_award_judgment():
    p=process(); before=pickle.dumps(p)
    for _ in range(4):
        p.check_comparison(view(),current_ref='now',remembered_ref='past',request_ref='compare')
        p.audit_state()
    assert pickle.dumps(p)==before
    pending=request(p); restored=pickle.loads(pickle.dumps(p))
    p.advance_to(pending.ready_at/2.)
    assert p.advance_to(pending.ready_at)==restored.advance_to(pending.ready_at)
    assert pickle.dumps(p.rng)==pickle.dumps(restored.rng)
    pending=request(p,ref='other'); p.advance_to((p.now_seconds+pending.ready_at)/2.)
    event=p.cancel(source_ref='explicit-cancel')
    assert not event.completed and 'judgment' not in event.content
    assert p.advance_to(pending.ready_at+1.) is None and p.pending is None


@pytest.mark.parametrize('change',['other-owner','missing','failed','report','sequence','boolean','many','duplicate'])
def test_invalid_input_cannot_partly_mutate_process_or_use_old_log(change):
    p=process(); v=view(); messages=list(v.messages)
    if change=='other-owner': v=replace(v,person=2)
    elif change=='missing': v=replace(v,messages=())
    else:
        if change=='failed': content=dict(working_representation=None,request_ref='r')
        elif change=='sequence': content=dict(recalled=True,impression={'perceived-sequence-v1':{}},request_ref='r')
        elif change=='boolean': content=dict(working_representation=[True],request_ref='r')
        elif change=='many': content=dict(working_representation=[1.,2.],request_ref='r')
        else: content=messages[1].content
        if 'working_representation' in content:
            content['representation_space']=LOAD_SIGNAL_SPACE
        messages[1]=MindMessage('past','report' if change=='report' else 'recollection',_encode(content))
        if change=='duplicate': messages.append(messages[1])
        v=replace(v,messages=tuple(messages))
    before=pickle.dumps(p)
    with pytest.raises(ValueError): request(p,v)
    assert pickle.dumps(p)==before


def test_equal_signals_can_produce_either_answer_and_wrong_recollection_stays_wrong():
    # Results are judgments about the inputs, not guaranteed physical truth.
    answers=set()
    for person in range(40):
        p=process(person); pending=request(p,view(1.,1.,person=person))
        answers.add(p.advance_to(pending.ready_at).content['judgment'])
    assert len(answers)==2
    p=process(); pending=request(p,view(0.,100.))
    assert p.advance_to(pending.ready_at).content['judgment']=='current_signal_less'


class LiveComparisonFixture:
    """Explicit operation script for integration only; NOT human preferences."""
    def __init__(self): self.stage=0; self.seen=[]
    def choose(self,v):
        self.seen.append(v)
        if self.stage==0:
            self.stage=1; return CollectHere(1.,'first-collection')
        if self.stage==1:
            self.stage=2; return FeelLoad(1.,'first-sense')
        if self.stage==2:
            self.stage=3
            ref=next(m.reference for m in v.messages if m.kind=='observation')
            return BindWorking(load_representation(v,ref),(1.,0.),1.,'binding')
        if self.stage==3:
            self.stage=4; return CollectHere(2.,'second-collection')
        if self.stage==4:
            self.stage=5; return FeelLoad(1.,'second-sense')
        if self.stage==5:
            self.stage=6; return RetrieveWorking((1.,0.),'retrieval')
        if self.stage==6:
            self.stage=7
            now=next(m.reference for m in v.messages if m.kind=='observation')
            past=next(m.reference for m in v.messages if m.kind=='recollection')
            return CompareLoad(now,past,'judgment')
        return None


def connected(stock=100.):
    s,c=scene(stock); s.attach_working_store(1,store()); s.attach_comparison_process(1,process())
    c.connect(1,LiveComparisonFixture(),collection_binding=CollectionBinding('patch',CollectionRate(1.,'synthetic-rate')))
    c.connect(2,FixtureChooser([Wait(1000.,'other-wait')]))
    c.choose_all(); c.advance_to(1.); c.choose_all()
    c.advance_to(2.); c.choose_all(); c.advance_to(3.); c.choose_all()
    c.request_decision(1,source_ref='fixture-concurrent-sense'); c.choose_all()
    c.request_decision(1,source_ref='fixture-concurrent-retrieval'); c.choose_all()
    assert c.advance_to(100.)==4.
    c.choose_all()
    return s,c


def finish(c):
    p=c.session.comparison_processes[1]
    deadline=p.pending.ready_at
    while c.session.now_seconds<deadline:
        c.advance_to(deadline)
        c.choose_all()
    return p.history[-1].content


def test_continuous_private_sensation_reconstruction_comparison_connection_checkpoint_and_actual_matter():
    s,c=connected(); restored=pickle.loads(pickle.dumps(c)); deadline=s.comparison_processes[1].pending.ready_at
    midpoint=(s.now_seconds+min(deadline,5.))/2.
    c.advance_to(midpoint)
    answer=finish(c); other=finish(restored)
    assert answer==other
    assert c.delivered==restored.delivered and c.decisions==restored.decisions
    assert s.comparison_processes[1].audit_state()==restored.session.comparison_processes[1].audit_state()
    assert s.people[1].inventory==restored.session.people[1].inventory
    assert s.people[2].inventory=={} and c.view(2).messages==()
    assert len(c.controllers[2].views)==1
    assert len(s.working_stores[1].history)==2
    assert s.people[1].inventory['fixture']<=3.
    assert s.sources['patch'].quantity+s.people[1].inventory['fixture']==100.
    assert not any(m.kind=='cognitive-completion' and 'judgment' in m.content for m in c.controllers[1].seen[-2].messages)


def test_hidden_stock_cannot_change_inputs_timing_or_comparison_before_depletion_encounter():
    results=[]
    for stock in (100.,10000.):
        s,c=connected(stock); answer=finish(c)
        results.append((s.comparison_processes[1].audit_state(),answer,c.decisions,c.controllers[1].seen))
    assert results[0]==results[1]


def test_shared_random_state_and_old_checkpoint_without_process_are_not_silently_accepted():
    s,c=scene(); first,second=process(),process(2); second.rng=first.rng
    s.attach_comparison_process(1,first)
    with pytest.raises(ValueError,match='share'): s.attach_comparison_process(2,second)
    del s.comparison_processes
    with pytest.raises(PassageUnavailable,match='not connected'): s.awake_comparison(1)
    s.attach_comparison_process(2,process(2))
    assert list(s.comparison_processes)==[2]


def test_idle_comparison_does_not_assign_rest_and_completion_leaves_decision_pending():
    s,c=connected(); s.abandon(1)
    finish(c)
    assert s.people[1].actions.clock.action is None
    with pytest.raises(DecisionPending): c.advance_to(s.now_seconds+1.)


def test_actual_sleep_interrupts_comparison_without_finished_judgment_or_restart():
    from sleep_physiology import SleepHomeostat, adult_laboratory_reference
    s,c=connected()
    s.attach_sleep_process(1,SleepHomeostat(kinetics=adult_laboratory_reference(), initial_s=.2,
        sleeping=False,now_seconds=s.now_seconds))
    s.set_actual_sleep(1,True,source_ref='explicit-test-sleep')
    p=s.comparison_processes[1]
    assert p.pending is None and not p.history[-1].completed
    with pytest.raises(RuntimeError): s.awake_comparison(1)
    s.set_actual_sleep(1,False,source_ref='explicit-test-wake')
    assert p.pending is None


def test_bad_second_individual_intent_leaves_first_comparison_rng_and_delivery_untouched():
    s,c=connected()
    # A new operation requests cancellation for person 1, and an invalid
    # comparison for person 2. Validate everyone before either commits.
    c.controllers[1]=FixtureChooser([CancelComparison('cancel')])
    c.controllers[2]=FixtureChooser([CompareLoad('missing','missing','bad')])
    c.request_decision(1,source_ref='explicit-first')
    c.request_decision(2,source_ref='explicit-second')
    before=pickle.dumps((s.comparison_processes,c.delivered,c.decisions))
    with pytest.raises(PassageUnavailable): c.choose_all()
    assert pickle.dumps((s.comparison_processes,c.delivered,c.decisions))==before


def test_pending_comparison_has_no_public_early_answer_and_cancel_intent_has_no_restart():
    s,c=connected()
    assert not any('judgment' in m.content for m in c.view(1).messages)
    p=s.comparison_processes[1]; before=pickle.dumps(p)
    with pytest.raises(PassageUnavailable): request(p,view(),ref='busy')
    assert pickle.dumps(p)==before
    c.controllers[1]=FixtureChooser([CancelComparison('cancel'),None])
    c.request_decision(1,source_ref='explicit-cancel')
    c.choose_all()
    assert p.pending is None and not p.history[-1].completed
    assert not any('judgment' in m.content for m in c.view(1).messages)
    with pytest.raises(ValueError,match='new request'): request(p,view(),ref='judgment')


def test_unresolvable_clock_and_contrast_fail_before_mutation_without_minimum_delay():
    p=process(now=1.e300); before=pickle.dumps(p)
    with pytest.raises(RuntimeError,match='clock'): request(p)
    assert pickle.dumps(p)==before
    p=process(); p.profile=replace(profile(),drift_per_signal_second=1.e-300)
    before=pickle.dumps(p)
    with pytest.raises(PassageUnavailable,match='contrast'): request(p,view(1.e-300,0.))
    assert pickle.dumps(p)==before
