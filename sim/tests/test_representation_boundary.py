"""Unchanged pre/post counterexamples: other experiences are not load signals."""
import pytest
import pickle
from dataclasses import replace

from experienced_learning import PerceivedState
from individual_control import MindMessage, MindView
from perceptual_comparison import PerceptualComparison, ComparisonProfile
from personal_context import load_context_inputs
from personal_experience import _encode
from remembered_outcomes import load_sequence_from_current
from working_memory import AssociativeWorkingStore, WorkingRepresentation, WorkingStoreProfile
from working_memory import LOAD_SIGNAL_SPACE, WorkingMemoryUnavailable, load_representation, load_working_recollection


def unrelated_reconstruction():
    # An explicitly supplied synthetic reported feeling, NOT a simulated body
    # or affect mechanism. The generic store is allowed to encode other data.
    store=AssociativeWorkingStore(1,profile=WorkingStoreProfile(1,1,1.,1.,1.,
        'synthetic-generic-store','Software counterexample; not human calibration'),now_seconds=0.)
    received=MindView(1,(MindMessage('unrelated','report',_encode({'reported-pleasantness':-80.})),),None,False)
    store.request_binding(received,representation=WorkingRepresentation((-80.,),('unrelated',)),
                          context=(1.,),duration_seconds=1.,request_ref='bind')
    store.advance_to(1.)
    store.request_retrieval(context=(1.,),request_ref='retrieve')
    event=store.advance_to(2.)
    return MindMessage('reconstructed','recollection',_encode(event.content))


def current_view():
    return MindView(1,(unrelated_reconstruction(),
        MindMessage('finished','own-action-finished','{"action":"collect","choice_ref":"own-attempt"}'),
        MindMessage('current','observation','{"sensation":"carried-load","reading":3,"request_ref":"sense"}')),
        None,False)


def test_untyped_other_experience_cannot_be_used_as_load_in_comparison():
    p=PerceptualComparison(1,profile=ComparisonProfile(1.,1.,1.,'synthetic','counterexample'),run_seed=19,now_seconds=2.)
    with pytest.raises(ValueError):
        p.request_comparison(current_view(),current_ref='current',remembered_ref='reconstructed',request_ref='compare')


def test_untyped_other_experience_cannot_become_load_context_input():
    inputs=load_context_inputs(current_view())
    assert [item.reference for item in inputs]==['current']


def test_untyped_other_experience_cannot_become_remembered_before_load():
    with pytest.raises(ValueError):
        load_sequence_from_current(current_view(),remembered_before='reconstructed',
            completed_attempt='finished',observed_after='current',interpretation_ref='test')


def test_generic_numeric_reconstruction_is_preserved_without_becoming_physical_truth():
    message=unrelated_reconstruction()
    assert message.content['working_representation'][0] < -50.
    assert set(message.content)=={'working_representation','request_ref'}


def test_declared_episodic_load_impression_remains_available():
    remembered=MindMessage('remember','recollection',_encode(dict(recalled=True,
        impression={'load-impression':1.},request_ref='r')))
    v=MindView(1,(remembered,current_view().messages[-1]),None,False)
    p=PerceptualComparison(1,profile=ComparisonProfile(1.,1.,1.,'synthetic','counterexample'),run_seed=19,now_seconds=2.)
    pending=p.request_comparison(v,current_ref='current',remembered_ref='remember',request_ref='compare')
    assert pending.ready_at>2.


def typed_store(space=LOAD_SIGNAL_SPACE):
    return AssociativeWorkingStore(1,profile=WorkingStoreProfile(1,1,1.,1.,1.,
        'synthetic','Explicit software representation; not a human concept',space),now_seconds=0.)


@pytest.mark.parametrize('space',[None,'synthetic-reported-affect-v1','synthetic-brightness-v1'])
def test_foreign_or_missing_space_is_not_load_despite_equal_numeric_dimension(space):
    content=dict(working_representation=[-50.],request_ref='retrieve')
    if space is not None: content['representation_space']=space
    wrong=MindMessage('reconstructed','recollection',_encode(content))
    v=replace(current_view(),messages=(wrong,*current_view().messages[1:]))
    assert [i.reference for i in load_context_inputs(v)]==['current']
    with pytest.raises(ValueError): load_working_recollection(wrong)
    with pytest.raises(ValueError):
        load_sequence_from_current(v,remembered_before='reconstructed',completed_attempt='finished',
                                   observed_after='current',interpretation_ref='test')


@pytest.mark.parametrize('source,target',[(None,LOAD_SIGNAL_SPACE),(LOAD_SIGNAL_SPACE,None),
    ('synthetic-reported-affect-v1',LOAD_SIGNAL_SPACE),(LOAD_SIGNAL_SPACE,'synthetic-reported-affect-v1')])
def test_binding_does_not_convert_another_representation_or_partly_change_weights(source,target):
    s=typed_store(target); before=pickle.dumps(s)
    with pytest.raises(ValueError,match='spaces'):
        s.request_binding(current_view(),representation=WorkingRepresentation((3.,),('current',),source),
            context=(1.,),duration_seconds=1.,request_ref='bind')
    assert pickle.dumps(s)==before


@pytest.mark.parametrize('space',[LOAD_SIGNAL_SPACE,'synthetic-reported-affect-v1'])
def test_same_space_preserves_imperfect_weights_and_checkpoint_without_concept_or_truth_labels(space):
    s=typed_store(space)
    s.request_binding(current_view(),representation=WorkingRepresentation((3.,),('current',),space),
        context=(1.,),duration_seconds=1.,request_ref='bind')
    s.advance_to(.25)
    restored=pickle.loads(pickle.dumps(s))
    for branch in (s,restored):
        branch.advance_to(1.)
        branch.request_retrieval(context=(1.,),request_ref='retrieve')
    s.advance_to(1.5)
    first,second=s.advance_to(2.),restored.advance_to(2.)
    assert first==second
    assert first.content['representation_space']==space
    assert first.content['working_representation'][0] != 3.
    assert set(first.content)=={'representation_space','working_representation','request_ref'}
    assert 'true_mass' not in first.content and 'emotion' not in first.content


def test_numeric_load_encoder_declares_only_coordinates_not_physical_identity_or_meaning():
    rep=load_representation(current_view(),'current')
    assert rep.representation_space==LOAD_SIGNAL_SPACE and rep.values==(3.,)
    assert not hasattr(rep,'true_mass') and not hasattr(rep,'feeling')


def test_replacing_profile_cannot_relabel_old_weights_even_with_no_pending_operation():
    s=typed_store(None)
    s.request_binding(current_view(),representation=WorkingRepresentation((3.,),('current',)),
        context=(1.,),duration_seconds=1.,request_ref='bind')
    s.advance_to(1.)
    s.profile=replace(s.profile,representation_space=LOAD_SIGNAL_SPACE)
    before=pickle.dumps(s)
    with pytest.raises(WorkingMemoryUnavailable,match='relabelled'):
        s.request_retrieval(context=(1.,),request_ref='retrieve')
    assert pickle.dumps(s)==before


def test_legacy_checkpoint_stays_generic_instead_of_gaining_load_meaning():
    s=typed_store(None)
    del s._representation_space
    object.__delattr__(s.profile,'representation_space')
    s=pickle.loads(pickle.dumps(s))
    s.request_binding(current_view(),representation=WorkingRepresentation((3.,),('current',)),
        context=(1.,),duration_seconds=1.,request_ref='bind')
    s.advance_to(1.); s.request_retrieval(context=(1.,),request_ref='retrieve')
    event=s.advance_to(2.)
    assert 'representation_space' not in event.content
    with pytest.raises(ValueError):
        load_working_recollection(MindMessage('r','recollection',_encode(event.content)))


def test_legacy_pending_binding_cannot_gain_a_new_space_before_world_or_body_commits():
    from test_load_sensation import scene
    from individual_control import CollectionBinding,CollectHere,Wait
    from embodied_actions import CollectionRate
    from test_cued_memory import FixtureChooser
    s,c=scene()
    memory=typed_store(); s.attach_working_store(1,memory)
    memory.request_binding(current_view(),representation=load_representation(current_view(),'current'),
        context=(1.,),duration_seconds=1.,request_ref='bind')
    memory.pending.representation_space=None  # an untagged saved pending state
    c.connect(1,FixtureChooser([Wait(10.,'one')]))
    c.connect(2,FixtureChooser([CollectHere(2.,'two')]),
        collection_binding=CollectionBinding('patch',CollectionRate(1.,'synthetic-rate')))
    c.choose_all(); before=pickle.dumps(s)
    with pytest.raises(WorkingMemoryUnavailable,match='Pending'):
        c.advance_to(.25)
    assert pickle.dumps(s)==before


@pytest.mark.parametrize('space',['',False,[],{}])
def test_invalid_representation_coordinates_cannot_be_installed(space):
    with pytest.raises(ValueError): typed_store(space)


def test_known_scalar_load_space_cannot_be_declared_with_two_coordinates():
    with pytest.raises(ValueError,match='one coordinate'):
        WorkingStoreProfile(1,2,1.,1.,1.,'synthetic','unsupported dimension',LOAD_SIGNAL_SPACE)


def test_typed_failed_recall_stays_missing_and_never_neutral_zero():
    message=MindMessage('r','recollection',_encode(dict(working_representation=None,request_ref='r',
                                                     representation_space=LOAD_SIGNAL_SPACE)))
    assert load_working_recollection(message) is None
    assert load_context_inputs(MindView(1,(message,),None,False))==()


def test_malformed_typed_recall_rejects_before_valid_current_signal_partly_changes_context():
    from individual_recollection import IndividualRecollectionConnection
    from test_individual_recollection import ExplicitCommandProbe
    from test_personal_context import profile
    model=IndividualRecollectionConnection(1,profile=profile(),initial_context=(0.,1.),chooser=ExplicitCommandProbe())
    bad=MindMessage('bad','recollection',_encode(dict(working_representation=[1.,2.],request_ref='r',
                                                    representation_space=LOAD_SIGNAL_SPACE)))
    v=MindView(1,(current_view().messages[-1],bad),None,False)
    before=pickle.dumps(model)
    with pytest.raises(ValueError): model.choose(v)
    assert pickle.dumps(model)==before
