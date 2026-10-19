"""Engine completion atomicity; synthetic profiles, no human-choice policy."""
from dataclasses import FrozenInstanceError, replace
import json
import pickle

import pytest

from cued_memory import (CuedMemory, MemoryCompletionPlan, MemoryEvent,
                         MemoryModelUnavailable, MemoryOperationUnavailable,
                         MemoryProfile, PendingMemory, Trace)
from experienced_learning import PerceivedState
from individual_control import MindMessage, MindView
from personal_experience import _encode


def memory(*, person=1, noise=0.):
    return CuedMemory(person, profile=MemoryProfile(.5, noise, -2., .5, 1.,
        'synthetic-fixture', 'software transaction checks only'), run_seed=9, now_seconds=0.)


def receive(m, ref='seen', features=None):
    features = {'place': 'believed-location'} if features is None else features
    m.receive(MindView(m.person, (MindMessage(ref, 'observation', _encode(features)),), None, False))
    return PerceivedState.encode(features, evidence=(ref,))


def encoding(m, *, request='encode', ref='seen'):
    state = receive(m, ref)
    return m.request_encode(state=state, cue_tokens=('place',), trace_key='private-trace-key', request_ref=request)


def recalling(*, noise=.2):
    m = memory(noise=noise)
    encoding(m)
    m.advance_to(1.)
    m.request_recall(cue_tokens=('place',), request_ref='remember')
    return m


def unchanged_rejection(m, operation, errors=(MemoryModelUnavailable, MemoryOperationUnavailable, ValueError)):
    before = pickle.dumps(m)
    with pytest.raises(errors):
        operation()
    assert pickle.dumps(m) == before


def test_preview_is_pure_immutable_and_completion_commits_at_ready_not_target():
    m = memory(noise=.2)
    pending = encoding(m)
    before = pickle.dumps(m)
    first = m.preview_completion(100.)
    second = m.preview_completion(100.)
    assert first == second and pickle.dumps(m) == before
    assert first.target_seconds == 100. and first.prospective_seconds == pending.ready_at
    assert first.trace_key == 'private-trace-key'
    assert first.component is m and first.source_pending is pending
    with pytest.raises(FrozenInstanceError):
        first.target_seconds = 99.
    assert m.commit_completion(first) is first.event
    assert m.now_seconds == 1. and m.pending is None
    assert m._traces['private-trace-key'].presentations == [0.]
    assert first.event.content == {'completed': True, 'operation': 'encode', 'request_ref': 'encode'}
    assert not set(first.event.content) & {'trace_key', 'profile', 'driver', 'version', 'source_signature'}
    unchanged_rejection(m, lambda: m.commit_completion(first), (MemoryOperationUnavailable,))


def test_partial_and_idle_plans_change_only_clock_and_backend_version():
    m = memory()
    pending = encoding(m)
    partial = m.preview_completion(.5)
    assert partial.event is None and partial.trace_delta is None
    assert m.commit_completion(partial) is None
    assert m.now_seconds == .5 and m.pending is pending and not m.history and not m._traces
    unchanged_rejection(m, lambda: m.commit_completion(partial), (MemoryOperationUnavailable,))
    m.advance_to(1.)
    before = m.audit_state()
    idle = m.preview_completion(1.)
    assert m.commit_completion(idle) is None and m.audit_state() == before
    before_pickle = pickle.dumps(m)
    assert m.commit_completion(idle) is None and pickle.dumps(m) == before_pickle


def test_existing_trace_and_presentation_list_aliases_survive_reencoding_and_recall():
    m = memory()
    encoding(m)
    m.advance_to(1.)
    trace, presentations = m._traces['private-trace-key'], m._traces['private-trace-key'].presentations
    encoding(m, request='encode-again', ref='seen-again')
    plan = m.preview_completion(2.)
    assert plan.trace_delta.existing_trace is trace
    m.commit_completion(plan)
    assert m._traces['private-trace-key'] is trace and trace.presentations is presentations
    assert trace.evidence == ('seen', 'seen-again') and presentations == [0., 1.]
    m.request_recall(cue_tokens=(), request_ref='remember')
    plan = m.preview_completion(m.pending.ready_at)
    m.commit_completion(plan)
    assert m._traces['private-trace-key'] is trace and trace.presentations is presentations
    assert presentations == [0., 1., 2.] and trace.evidence == ('seen', 'seen-again')


def test_no_completion_noise_reselection_or_model_recalculation():
    m = recalling()
    ready, draws = m.pending.ready_at, (m.rng._i, m.rng._j)
    first = m.preview_completion(ready)
    for _ in range(3):
        assert m.preview_completion(ready).event == first.event
    m._matching = lambda *args: pytest.fail('completion cannot rematch')
    m.base_activation = lambda *args, **kwargs: pytest.fail('completion cannot recompute activation')
    event = m.commit_completion(first)
    assert event is first.event and (m.rng._i, m.rng._j) == draws
    assert event.content == {'recalled': True, 'impression': {'place': 'believed-location'}, 'request_ref': 'remember'}
    assert 'private-trace-key' not in event.encoded_content


def test_failed_recall_has_no_trace_delta_or_new_trace():
    m = memory()
    m.request_recall(cue_tokens=(), request_ref='remember')
    plan = m.preview_completion(100.)
    assert plan.trace_key is None and plan.trace_delta is None
    assert m.commit_completion(plan).content == {'recalled': False, 'impression': None, 'request_ref': 'remember'}
    assert m._traces == {}


def test_later_private_input_does_not_invalidate_an_admitted_encoding_snapshot():
    m = memory()
    encoding(m)
    m.advance_to(.5)
    receive(m, 'later', {'place': 'other-location'})
    assert 'seen' not in m._current_input
    plan = m.preview_completion(1.)
    m.commit_completion(plan)
    assert json.loads(m._traces['private-trace-key'].features_json) == {'place': 'believed-location'}
    assert m._traces['private-trace-key'].evidence == ('seen',)


@pytest.mark.parametrize('features', [None, True, 7, 1.25, 'a personal impression', [], {'x': None}])
def test_plain_json_impressions_and_empty_cues_remain_supported(features):
    m = memory()
    m.receive(MindView(1, (MindMessage('seen', 'observation', _encode(features)),), None, False))
    m.request_encode(state=PerceivedState.encode(features, evidence=('seen',)), cue_tokens=(),
                     trace_key='trace', request_ref='encode')
    m.commit_completion(m.preview_completion(1.))
    m.request_recall(cue_tokens=(), request_ref='recall')
    assert m.advance_to(100.).content['impression'] == features


@pytest.mark.parametrize('operation', ['preview', 'commit'])
@pytest.mark.parametrize('supplied', ['missing', 'wrong'])
def test_attached_plan_operations_require_original_driver_before_reading_component(operation, supplied):
    m = memory()
    encoding(m)
    driver = object()
    m._bind_engine_driver(driver)
    plan = m.preview_completion(1., _driver=driver)
    m.pending = object()  # deliberately unreadable pending state: binding must fail first
    supplied_driver = None if supplied == 'missing' else object()
    call = (lambda: m.preview_completion(1., _driver=supplied_driver)) if operation == 'preview' else (
        lambda: m.commit_completion(plan, _driver=supplied_driver))
    unchanged_rejection(m, call, (MemoryOperationUnavailable,))


def test_checkpoint_preserves_component_driver_pending_trace_aliases_and_plan_can_commit():
    m = recalling()
    driver = object()
    m._bind_engine_driver(driver)
    plan = m.preview_completion(m.pending.ready_at, _driver=driver)
    restored, restored_driver, restored_plan = pickle.loads(pickle.dumps((m, driver, plan)))
    assert restored_plan.component is restored and restored_plan.driver is restored_driver
    assert restored_plan.source_pending is restored.pending
    assert restored_plan.trace_delta.existing_trace is restored._traces['private-trace-key']
    assert restored.commit_completion(restored_plan, _driver=restored_driver) == plan.event
    unchanged_rejection(m, lambda: m.commit_completion(restored_plan, _driver=driver), (MemoryOperationUnavailable,))


def test_equal_detached_clone_cannot_commit_another_components_plan():
    m = recalling()
    plan = m.preview_completion(m.pending.ready_at)
    other = pickle.loads(pickle.dumps(m))
    unchanged_rejection(other, lambda: other.commit_completion(plan), (MemoryOperationUnavailable,))


@pytest.mark.parametrize('change', ['pending', 'profile', 'trace-object', 'trace-features', 'trace-cues',
    'trace-evidence', 'presentations', 'history-content', 'used-requests', 'received', 'current-input',
    'rng-object', 'rng-index', 'rng-buffer', 'rng-generator'])
def test_changed_same_objects_or_equal_replacements_make_plan_stale_without_commit_mutation(change):
    m = recalling()
    plan = m.preview_completion(m.pending.ready_at)
    trace = m._traces['private-trace-key']
    if change == 'pending':
        m.pending = replace(m.pending)
    elif change == 'profile':
        m.profile = replace(m.profile)
    elif change == 'trace-object':
        m._traces[trace.key] = Trace(trace.key, trace.cue_tokens, trace.features_json, trace.evidence, list(trace.presentations))
    elif change == 'trace-features':
        trace.features_json = '{}'
    elif change == 'trace-cues':
        trace.cue_tokens = ()
    elif change == 'trace-evidence':
        trace.evidence = ('other',)
    elif change == 'presentations':
        trace.presentations.append(0.)
    elif change == 'history-content':
        m.history[0] = replace(m.history[0], encoded_content='{}')
    elif change == 'used-requests':
        m._used_requests.add('unrelated')
    elif change == 'received':
        m._received['seen'] = (0, 'observation', '{}', None)
    elif change == 'current-input':
        m._current_input = frozenset()
    elif change == 'rng-object':
        m.rng = pickle.loads(pickle.dumps(m.rng))
    elif change == 'rng-index':
        m.rng._i += 1
    elif change == 'rng-buffer':
        m.rng._u[100] = .125
    else:
        m.rng.g.random()
    unchanged_rejection(m, lambda: m.commit_completion(plan))


@pytest.mark.parametrize('change', ['event', 'target', 'prospective', 'trace-key', 'delta-content',
                                   'delta-presentation', 'delta-evidence', 'delta-link'])
def test_ordinary_plan_field_replacement_cannot_forge_a_still_checked_output(change):
    m = recalling()
    plan = m.preview_completion(m.pending.ready_at)
    if change == 'event':
        plan = replace(plan, event=replace(plan.event, encoded_content='{"hidden":"fabricated"}'))
    elif change == 'target':
        plan = replace(plan, target_seconds=100.)
    elif change == 'prospective':
        plan = replace(plan, prospective_seconds=100.)
    elif change == 'trace-key':
        plan = replace(plan, trace_key='other')
    elif change == 'delta-content':
        plan = replace(plan, trace_delta=replace(plan.trace_delta, features_json='{}'))
    elif change == 'delta-presentation':
        plan = replace(plan, trace_delta=replace(plan.trace_delta, presentation=.5))
    elif change == 'delta-evidence':
        plan = replace(plan, trace_delta=replace(plan.trace_delta, evidence=('other',)))
    else:
        plan = replace(plan, trace_delta=replace(plan.trace_delta, existing_trace=None))
    unchanged_rejection(m, lambda: m.commit_completion(plan), (MemoryOperationUnavailable,))


@pytest.mark.parametrize('change', ['payload-none', 'payload-list', 'payload-short', 'uncanonical-cues',
    'bad-json', 'nonfinite-json', 'empty-evidence', 'unreceived-evidence', 'unadmitted',
    'unknown-operation', 'future-start', 'past-ready', 'zero-duration', 'missing-request', 'conflicting-trace'])
def test_malformed_pending_encoding_is_rejected_before_any_completion_or_clock_mutation(change):
    m = memory()
    encoding(m)
    pending, encoded = m.pending, m.pending.encoded_trace
    if change == 'payload-none':
        pending = replace(pending, encoded_trace=None)
    elif change == 'payload-list':
        pending = replace(pending, encoded_trace=list(encoded))
    elif change == 'payload-short':
        pending = replace(pending, encoded_trace=encoded[:2])
    elif change == 'uncanonical-cues':
        pending = replace(pending, encoded_trace=(('z', 'a'), encoded[1], encoded[2]))
    elif change == 'bad-json':
        pending = replace(pending, encoded_trace=(encoded[0], '{', encoded[2]))
    elif change == 'nonfinite-json':
        pending = replace(pending, encoded_trace=(encoded[0], 'NaN', encoded[2]))
    elif change == 'empty-evidence':
        pending = replace(pending, encoded_trace=(encoded[0], encoded[1], ()))
    elif change == 'unreceived-evidence':
        pending = replace(pending, encoded_trace=(encoded[0], encoded[1], ('not-received',)))
    elif change == 'unadmitted':
        pending = replace(pending, current_input_validated=False)
    elif change == 'unknown-operation':
        pending = replace(pending, operation='invent')
    elif change == 'future-start':
        pending = replace(pending, started_at=.5)
    elif change == 'past-ready':
        pending = replace(pending, ready_at=-1.)
    elif change == 'zero-duration':
        pending = replace(pending, ready_at=0.)
    elif change == 'missing-request':
        m._used_requests.clear()
    else:
        m._traces['private-trace-key'] = Trace('private-trace-key', ('place',), '{}', ('seen',), [0.])
    m.pending = pending
    unchanged_rejection(m, lambda: m.preview_completion(.25), (MemoryModelUnavailable,))


def test_disappeared_selected_recall_is_not_silently_a_new_failed_recall():
    m = recalling()
    assert m.pending.trace_key is not None
    m._traces.clear()
    unchanged_rejection(m, lambda: m.preview_completion(m.pending.ready_at), (MemoryModelUnavailable,))


def test_selected_trace_mutated_before_preview_cannot_finish_inconsistent_reencoding():
    m = memory()
    encoding(m)
    m.advance_to(1.)
    encoding(m, request='encode-again', ref='again')
    m._traces['private-trace-key'].features_json = '{"different":true}'
    unchanged_rejection(m, lambda: m.preview_completion(2.), (MemoryModelUnavailable,))


def test_encoding_and_recall_output_and_rng_are_independent_of_observer_partition():
    direct = memory(noise=.2)
    encoding(direct)
    split = pickle.loads(pickle.dumps(direct))
    split.advance_to(.2)
    split.advance_to(.7)
    assert direct.advance_to(1.) == split.advance_to(1.)
    for m in (direct, split):
        m.request_recall(cue_tokens=('place',), request_ref='remember')
    ready = direct.pending.ready_at
    split.advance_to(1. + (ready-1.)*.3)
    assert direct.advance_to(100.) == split.advance_to(100.)
    assert direct.audit_state() == split.audit_state()
    assert pickle.dumps(direct.rng) == pickle.dumps(split.rng)
    assert direct._completion_version != split._completion_version  # backend calls only


def test_older_absent_completion_version_adds_bookkeeping_without_new_memory_or_input():
    m = memory()
    del m._completion_version
    before = m.audit_state()
    plan = m.preview_completion(0.)
    assert not hasattr(m, '_completion_version') and plan.version == 0
    before_pickle = pickle.dumps(m)
    assert m.commit_completion(plan) is None and pickle.dumps(m) == before_pickle
    assert not hasattr(m, '_completion_version')
    assert m.audit_state() == before and not m.history and not m._received
    assert m.advance_to(.25) is None and m._completion_version == 1
    assert not m.history and not m._traces and not m._received


def test_invalid_target_does_not_change_pending_or_rng():
    m = recalling()
    unchanged_rejection(m, lambda: m.preview_completion(-1.), (ValueError,))


@pytest.mark.parametrize('change', ['owner-bool', 'version-bool', 'driver', 'component', 'profile-link', 'pending-link'])
def test_plan_metadata_cannot_replace_exact_ownership_and_source_links(change):
    m = memory()
    encoding(m)
    plan = m.preview_completion(1.)
    if change == 'owner-bool':
        plan = replace(plan, owner=True)
    elif change == 'version-bool':
        plan = replace(plan, version=False)
    elif change == 'driver':
        plan = replace(plan, driver=object())
    elif change == 'component':
        plan = replace(plan, component=pickle.loads(pickle.dumps(m)))
    elif change == 'profile-link':
        plan = replace(plan, source_profile=replace(m.profile))
    else:
        plan = replace(plan, source_pending=replace(m.pending))
    unchanged_rejection(m, lambda: m.commit_completion(plan), (MemoryOperationUnavailable,))


@pytest.mark.parametrize('change', ['frozen-pending', 'frozen-profile', 'frozen-history', 'trace-key', 'past-due-clock'])
def test_nested_in_place_or_restored_state_edits_are_checked_before_commit(change):
    m = recalling()
    plan = m.preview_completion(m.pending.ready_at)
    if change == 'frozen-pending':
        object.__setattr__(m.pending, 'request_ref', 'altered')
    elif change == 'frozen-profile':
        object.__setattr__(m.profile, 'source_ref', 'altered')
    elif change == 'frozen-history':
        object.__setattr__(m.history[0], 'encoded_content', '{}')
    elif change == 'trace-key':
        m._traces['private-trace-key'].key = 'altered'
    else:
        m.now_seconds = m.pending.ready_at + 1.
    unchanged_rejection(m, lambda: m.commit_completion(plan))


def test_plan_serialized_alone_belongs_to_its_restored_component_not_the_live_original():
    m = recalling()
    plan = m.preview_completion(m.pending.ready_at)
    restored_plan = pickle.loads(pickle.dumps(plan))
    unchanged_rejection(m, lambda: m.commit_completion(restored_plan), (MemoryOperationUnavailable,))
    restored_component = restored_plan.component
    assert restored_component.commit_completion(restored_plan) == plan.event


def test_plain_pending_checkpoint_can_make_a_fresh_plan_without_retaining_any_old_plan():
    m = recalling()
    restored = pickle.loads(pickle.dumps(m))
    assert restored.pending == m.pending
    assert restored.commit_completion(restored.preview_completion(100.)) == m.advance_to(100.)
    assert restored.audit_state() == m.audit_state()


@pytest.mark.parametrize('replace_unselected_trace', [False, True])
def test_duplicate_source_trace_links_cannot_omit_an_owned_trace(replace_unselected_trace):
    m = recalling(noise=0.)
    # Declared restored fixture with a second valid retained trace, never a
    # generated extra human memory or a change to pending recall selection.
    m._traces['other-retained'] = Trace('other-retained', (), '{}', ('seen',), [0.])
    plan = m.preview_completion(m.pending.ready_at)
    if replace_unselected_trace:
        old = m._traces['other-retained']
        m._traces['other-retained'] = Trace(old.key, old.cue_tokens, old.features_json,
                                           old.evidence, list(old.presentations))
    plan = replace(plan, source_traces=(plan.source_traces[0], plan.source_traces[0]))
    unchanged_rejection(m, lambda: m.commit_completion(plan), (MemoryOperationUnavailable,))
