"""Synthetic declared basis/parameters; no human calibration or chooser."""
from dataclasses import replace
from fractions import Fraction
import math
import pickle

import pytest

from cued_memory import CuedMemory, MemoryOperationUnavailable, MemoryProfile
from experienced_learning import PerceivedState
from individual_control import MindMessage, MindView
from personal_context import ContextInput, ContextProfile, PersonalContext
from personal_experience import _encode

from learned_trace_context import (AssociationProfile, AssociationStateUnavailable,
                                   LearnedTraceContext, direction, normalized_step)


def candidate(person=1, *, gamma_fc=2., gamma_cf=.25, beta=.5, bound=False):
    memory = CuedMemory(person, profile=MemoryProfile(.5, 0., -100., .5, 1.,
        'synthetic', 'transaction tests only'), run_seed=7, now_seconds=0.)
    context = PersonalContext(person, profile=ContextProfile(1., beta,
        ((1., 0.), (0., 1.)), (0., 0.), 'synthetic-coordinate-fixture',
        'unfitted signed two-axis software fixture'), initial_context=(1., 0.))
    driver = object() if bound else None
    if bound:
        memory._bind_engine_driver(driver)
        if hasattr(context, '_bind_engine_driver'):
            context._bind_engine_driver(driver)
    result = LearnedTraceContext(person, memory=memory, context=context,
        profile=AssociationProfile(gamma_fc, gamma_cf, 'declared-synthetic-two-axis-basis',
                                   'CMR-family one-hot prototype', 'not calibrated'), _driver=driver)
    return result, driver


def change_context(c, vector, ref):
    # Explicit actual synthetic observation, using the existing context law.
    c.context.receive(MindView(c.person, (MindMessage(ref, 'observation', _encode({'fixture': vector})),), None, False),
                      (ContextInput(ref, 'observation', vector),), _driver=c._driver)


def begin(c, request, *, key='trace', cues=('place',), driver=None):
    ref = 'seen-'+request
    c.memory.receive(MindView(c.person, (MindMessage(ref, 'observation', _encode({'same': 'impression'})),), None, False), _driver=driver)
    state = PerceivedState.encode({'same': 'impression'}, evidence=(ref,))
    return c.request_encode(state=state, cue_tokens=cues, trace_key=key, request_ref=request, _driver=driver)


def complete(c, *, driver=None, target=None):
    target = c.memory.pending.ready_at if target is None else target
    return c.commit_completion(c.preview_completion(c.memory.preview_completion(target, _driver=driver), _driver=driver), _driver=driver)


def encode(c, request, **arguments):
    driver = arguments.get('driver')
    begin(c, request, **arguments)
    return complete(c, driver=driver)


def assert_rejects_unchanged(c, operation):
    before = pickle.dumps(c)
    with pytest.raises((AssociationStateUnavailable, MemoryOperationUnavailable, ValueError, RuntimeError)):
        operation()
    assert pickle.dumps(c) == before


def test_one_trace_learns_sum_of_authorized_start_contexts_and_recall_uses_aggregate_direction():
    c, _ = candidate()
    encode(c, 'encode-A1')
    encode(c, 'encode-A2')
    change_context(c, (0., 1.), 'observed-B')
    encode(c, 'encode-B')
    row = c._rows['trace']
    assert row.u == (Fraction(4), Fraction(2)) and row.v == (Fraction(.5), Fraction(.25))
    assert row.completed_encodes == 3 and row.trace is c.memory._traces['trace']
    before_weights = (row.u, row.v, row.completed_encodes)
    # Independent closed form: dot=1/sqrt(5), rho=1.5/sqrt(5).
    expected = (1/math.sqrt(5), 2/math.sqrt(5))
    c.memory.request_recall(cue_tokens=('place',), request_ref='recall')
    plan = c.preview_completion(c.memory.preview_completion(c.memory.pending.ready_at))
    assert plan.status == 'reinstatement' and plan.context_after == pytest.approx(expected)
    event = c.commit_completion(plan)
    assert event.content == {'recalled': True, 'impression': {'same': 'impression'}, 'request_ref': 'recall'}
    assert c.context.current == pytest.approx(expected)
    # Trace presentations legitimately change under existing ACT-R rehearsal;
    # the associated row and its learned strengths must not change.
    assert c._rows['trace'] is row
    assert (row.u, row.v, row.completed_encodes) == before_weights
    assert c.audit_state()['completed_encoding_receipts'] == ('encode-A1', 'encode-A2', 'encode-B')
    assert not set(event.content) & {'trace_key', 'basis_ref', 'row_u', 'row_v', 'context_start'}


def test_identical_payload_different_keys_keep_their_actual_selected_associations():
    c, _ = candidate(beta=1.)
    encode(c, 'encode-A', key='key-A', cues=('cue-A',))
    change_context(c, (0., 1.), 'observed-B')
    encode(c, 'encode-B', key='key-B', cues=('cue-B',))
    assert c.memory._traces['key-A'].features_json == c.memory._traces['key-B'].features_json
    c.memory.request_recall(cue_tokens=('cue-A',), request_ref='recall-A')
    assert c.memory.pending.trace_key == 'key-A'
    complete(c)
    assert c.context.current == pytest.approx((1., 0.))
    assert c._rows['key-A'].u == (2, 0) and c._rows['key-B'].u == (0, 2)


def test_actual_successful_recall_rehearses_existing_trace_but_never_strengthens_u_v():
    c, _ = candidate()
    encode(c, 'encode')
    rows = tuple(c._rows.items())
    for number in range(3):
        c.memory.request_recall(cue_tokens=(), request_ref='recall-'+str(number))
        complete(c)
    assert tuple(c._rows.items()) == rows
    assert c._rows['trace'].completed_encodes == 1
    assert len(c.memory._traces['trace'].presentations) == 4
    assert c._reinstatements == 3


def test_encoding_start_context_survives_actual_context_and_input_changes_during_encoding():
    c, _ = candidate()
    begin(c, 'encode')
    partial = c.preview_completion(c.memory.preview_completion(.5))
    c.commit_completion(partial)
    change_context(c, (0., 1.), 'observed-B')
    c.memory.receive(MindView(1, (MindMessage('later', 'observation', '{}'),), None, False))
    assert c._encoding.values == (1., 0.) and 'seen-encode' not in c.memory._current_input
    complete(c)
    assert c._rows['trace'].u == (2, 0) and c.context.current == (0., 1.)


def test_cancellation_adds_no_rows_and_reencoding_needs_a_distinct_authorized_completion():
    c, _ = candidate()
    begin(c, 'cancelled')
    c.commit_completion(c.preview_completion(c.memory.preview_completion(.5)))
    event = c.cancel_memory(source_ref='explicit-changed-attention')
    assert not event.completed and c._encoding is None and c._rows == {} and c._completed_encodings == {}
    assert_rejects_unchanged(c, lambda: c.request_encode(
        state=PerceivedState.encode({'same': 'impression'}, evidence=('seen-cancelled',)),
        cue_tokens=('place',), trace_key='trace', request_ref='cancelled'))
    encode(c, 'new-selected-encoding')
    assert c._rows['trace'].completed_encodes == 1


def test_mid_encoding_checkpoint_preserves_snapshot_and_exact_trace_binding_once_completed():
    c, driver = candidate(bound=True)
    begin(c, 'encode', driver=driver)
    c.commit_completion(c.preview_completion(c.memory.preview_completion(.4, _driver=driver), _driver=driver), _driver=driver)
    restored, restored_driver = pickle.loads(pickle.dumps((c, driver)))
    for branch, key in ((c, driver), (restored, restored_driver)):
        change_context(branch, (0., 1.), 'later-context')
        complete(branch, driver=key)
        assert branch._rows['trace'].trace is branch.memory._traces['trace']
        assert branch._rows['trace'].u == (2, 0)
    assert c.audit_state() == restored.audit_state()


def test_replayed_completion_plan_and_request_cannot_add_association_strength():
    c, _ = candidate()
    begin(c, 'encode')
    plan = c.preview_completion(c.memory.preview_completion(1.))
    c.commit_completion(plan)
    assert_rejects_unchanged(c, lambda: c.commit_completion(plan))
    assert c._rows['trace'].completed_encodes == 1


def test_legacy_trace_without_learned_row_recalls_normally_with_explicit_absent_reinstatement():
    c, _ = candidate()
    m = c.memory
    m.receive(MindView(1, (MindMessage('legacy', 'observation', '{}'),), None, False))
    m.request_encode(state=PerceivedState.encode({}, evidence=('legacy',)), cue_tokens=(), trace_key='legacy', request_ref='legacy-encode')
    m.advance_to(1.)  # existing standalone memory, not an invented association row
    m.request_recall(cue_tokens=(), request_ref='recall')
    before = c.context.current
    plan = c.preview_completion(m.preview_completion(m.pending.ready_at))
    assert plan.status == 'missing-learned-row' and plan.context_after is None
    assert c.commit_completion(plan).content['recalled'] is True
    assert c.context.current == before and not c._rows and c._reinstatements == 0


def test_exact_signed_cancellation_has_absent_direction_not_a_fabricated_neutral_context():
    c, _ = candidate()
    encode(c, 'encode-positive')
    change_context(c, (0., 1.), 'turn-via-orthogonal')
    change_context(c, (-1., 0.), 'observed-opposing')
    encode(c, 'encode-negative')
    assert c._rows['trace'].u == (0, 0) and c._rows['trace'].v == (0, 0)
    before = c.context.current
    c.memory.request_recall(cue_tokens=(), request_ref='recall')
    plan = c.preview_completion(c.memory.preview_completion(c.memory.pending.ready_at))
    assert plan.status == 'zero-learned-direction' and plan.context_after is None
    assert c.commit_completion(plan).content['recalled'] is True
    assert c.context.current == before and c._reinstatements == 0


def test_failed_recall_creates_no_row_context_update_or_completed_encoding_receipt():
    c, _ = candidate()
    c.memory.request_recall(cue_tokens=('missing',), request_ref='failed')
    plan = c.preview_completion(c.memory.preview_completion(c.memory.pending.ready_at))
    assert plan.status == 'failed-recall' and plan.context_after is None
    assert c.commit_completion(plan).content['recalled'] is False
    assert c._rows == {} and c._completed_encodings == {} and c.context.current == (1., 0.)


def test_tiny_gamma_is_accumulated_before_normalization_and_positive_scale_cancels_direction():
    c, _ = candidate(gamma_fc=math.ulp(0.), gamma_cf=0.)
    change_context(c, (.6, .8), 'explicit-two-component-context')
    encode(c, 'encode')
    assert c._rows['trace'].u == tuple(Fraction(math.ulp(0.))*Fraction(x) for x in c.context.current)
    assert direction(c._rows['trace'].u) == pytest.approx((.6, .8))
    assert direction((Fraction(2), Fraction(1))) == direction((Fraction(200), Fraction(100)))
    assert direction((Fraction(0), Fraction(0))) is None


def test_signed_beta_one_opposing_input_retains_existing_positive_root_law():
    assert normalized_step((1., 0.), (-1., 0.), 1.) == (1., 0.)


def test_preview_is_observer_pure_and_captured_plan_survives_joint_checkpoint():
    c, driver = candidate(bound=True)
    begin(c, 'encode', driver=driver)
    before = pickle.dumps(c)
    plan = c.preview_completion(c.memory.preview_completion(1., _driver=driver), _driver=driver)
    assert pickle.dumps(c) == before
    restored, restored_driver, restored_plan = pickle.loads(pickle.dumps((c, driver, plan)))
    assert restored_plan.component is restored and restored_plan.memory_plan.component is restored.memory
    restored.commit_completion(restored_plan, _driver=restored_driver)
    c.commit_completion(plan, _driver=driver)
    assert c.audit_state() == restored.audit_state()


@pytest.mark.parametrize('change', ['current', 'profile', 'memory-pending', 'memory-clock', 'memory-receipt'])
def test_stale_completion_plan_rejects_before_any_memory_or_context_mutation(change):
    c, _ = candidate()
    begin(c, 'encode')
    plan = c.preview_completion(c.memory.preview_completion(1.))
    if change == 'current':
        change_context(c, (0., 1.), 'current-changed')
    elif change == 'profile':
        c.profile = replace(c.profile, basis_ref='another-same-dimensional-basis')
    elif change == 'memory-pending':
        c.memory.pending = replace(c.memory.pending)
    elif change == 'memory-clock':
        c.memory.now_seconds = .25
    else:
        c.memory.receive(MindView(1, (MindMessage('later', 'observation', '{}'),), None, False))
    assert_rejects_unchanged(c, lambda: c.commit_completion(plan))


@pytest.mark.parametrize('change', ['row_u', 'context_after', 'row_key', 'status', 'memory_plan'])
def test_ordinary_completion_plan_field_replacement_cannot_forge_an_association_update(change):
    c, _ = candidate()
    begin(c, 'encode')
    plan = c.preview_completion(c.memory.preview_completion(1.))
    if change == 'row_u':
        plan = replace(plan, row_u=(Fraction(99), Fraction(99)))
    elif change == 'context_after':
        plan = replace(plan, context_after=(0., 1.))
    elif change == 'row_key':
        plan = replace(plan, row_key='other')
    elif change == 'status':
        plan = replace(plan, status='partial-or-idle')
    else:
        plan = replace(plan, memory_plan=c.memory.preview_completion(.5))
    assert_rejects_unchanged(c, lambda: c.commit_completion(plan))


def test_two_individuals_and_driver_keys_keep_rows_contexts_and_private_traces_separate():
    first, first_driver = candidate(1, bound=True)
    second, second_driver = candidate(2, bound=True)
    encode(first, 'encode', driver=first_driver)
    change_context(second, (0., 1.), 'second-context')
    begin(second, 'encode', driver=second_driver)
    plan = second.preview_completion(second.memory.preview_completion(1., _driver=second_driver), _driver=second_driver)
    assert_rejects_unchanged(first, lambda: first.commit_completion(plan, _driver=first_driver))
    assert_rejects_unchanged(second, lambda: second.commit_completion(plan, _driver=first_driver))
    second.commit_completion(plan, _driver=second_driver)
    assert first._rows['trace'].u == (2, 0) and second._rows['trace'].u == (0, 2)
    assert first._rows['trace'].trace is not second._rows['trace'].trace


def test_an_already_pending_encoding_without_admission_snapshot_cannot_fabricate_start_context():
    c, _ = candidate()
    m = c.memory
    m.receive(MindView(1, (MindMessage('seen', 'observation', '{}'),), None, False))
    m.request_encode(state=PerceivedState.encode({}, evidence=('seen',)), cue_tokens=(), trace_key='legacy', request_ref='pending')
    assert_rejects_unchanged(c, lambda: c.preview_completion(m.preview_completion(1.)))


def test_failed_or_stale_encoding_admission_creates_no_snapshot_or_learned_row():
    c, _ = candidate()
    m = c.memory
    m.receive(MindView(1, (MindMessage('seen', 'observation', '{}'),), None, False))
    state = PerceivedState.encode({}, evidence=('seen',))
    plan = c.preview_encode_start(state=state, cue_tokens=(), trace_key='trace', request_ref='encode')
    change_context(c, (0., 1.), 'new-context')
    assert_rejects_unchanged(c, lambda: c.commit_encode_start(plan))
    assert m.pending is None and c._encoding is None and not c._rows


def test_actual_orthogonal_reinstatement_matches_independent_closed_form():
    c, _ = candidate(beta=.6)
    encode(c, 'encode-A')
    change_context(c, (0., 1.), 'experienced-B')
    c.memory.request_recall(cue_tokens=(), request_ref='recall-A')
    plan = c.preview_completion(c.memory.preview_completion(c.memory.pending.ready_at))
    assert plan.context_after == pytest.approx((.6, .8), abs=1e-15)
    complete_event = c.commit_completion(plan)
    assert complete_event.content['recalled'] and c.context.current == pytest.approx((.6, .8), abs=1e-15)


def test_pure_cancel_preflight_and_actual_recall_cancellation_leave_weights_and_context_unchanged():
    c, driver = candidate(bound=True)
    encode(c, 'encode', driver=driver)
    c.memory.request_recall(cue_tokens=(), request_ref='cancelled-recall', _driver=driver)
    rows, current, presentations = tuple(c._rows.items()), c.context.current, list(c.memory._traces['trace'].presentations)
    before = pickle.dumps(c)
    assert c.check_cancel_memory(source_ref='explicit-cancel', _driver=driver) is c.memory.pending
    assert c.check_state(_driver=driver) and pickle.dumps(c) == before
    assert not c.cancel_memory(source_ref='explicit-cancel', _driver=driver).completed
    assert tuple(c._rows.items()) == rows and c.context.current == current
    assert c.memory._traces['trace'].presentations == presentations


def test_unsupported_pending_validation_can_be_explicitly_cancelled_without_strengthening():
    c, _ = candidate()
    begin(c, 'encode')
    object.__setattr__(c.memory.pending, 'current_input_validated', False)
    before = pickle.dumps(c)
    c.check_cancel_memory(source_ref='explicit-cancel-unsupported')
    assert pickle.dumps(c) == before
    assert not c.cancel_memory(source_ref='explicit-cancel-unsupported').completed
    assert c._encoding is None and not c._rows and not c._completed_encodings


def test_observer_partition_cannot_add_strength_or_change_selected_start_context():
    direct, _ = candidate()
    begin(direct, 'encode')
    split = pickle.loads(pickle.dumps(direct))
    for end in (.1, .3, .8):
        split.commit_completion(split.preview_completion(split.memory.preview_completion(end)))
    assert complete(direct) == complete(split)
    for branch in (direct, split):
        branch.memory.request_recall(cue_tokens=(), request_ref='recall')
    ready = split.memory.pending.ready_at
    split.commit_completion(split.preview_completion(split.memory.preview_completion(1.+(ready-1.)*.4)))
    assert complete(direct) == complete(split)
    assert direct.audit_state() == split.audit_state()


def test_large_exact_aggregate_can_supply_finite_direction_without_float_weight_overflow():
    c, _ = candidate(gamma_fc=1e308, gamma_cf=0.)
    encode(c, 'first')
    encode(c, 'second')
    assert c._rows['trace'].u[0] == 2*Fraction(1e308)
    assert direction(c._rows['trace'].u) == (1., 0.)


def test_zero_declared_item_to_context_gain_has_explicit_absence_despite_context_to_item_strength():
    c, _ = candidate(gamma_fc=0., gamma_cf=.25)
    encode(c, 'encode')
    assert c._rows['trace'].u == (0, 0) and c._rows['trace'].v == (Fraction(.25), 0)
    c.memory.request_recall(cue_tokens=(), request_ref='recall')
    plan = c.preview_completion(c.memory.preview_completion(c.memory.pending.ready_at))
    assert plan.status == 'zero-learned-direction' and plan.context_after is None
    assert c.commit_completion(plan).content['recalled']


def test_preattachment_constructor_can_validate_unbound_context_without_operation_authority():
    original, driver = candidate(bound=True)
    memory = original.memory
    unbound = PersonalContext(1, profile=original.context.profile, initial_context=(1., 0.))
    before_context = pickle.dumps(unbound)
    staged = LearnedTraceContext(1, memory=memory, context=unbound, profile=original.profile, _driver=driver)
    assert pickle.dumps(unbound) == before_context
    assert_rejects_unchanged(staged, lambda: staged.check_state(_driver=driver))
    assert_rejects_unchanged(staged, lambda: staged.request_encode(
        state=PerceivedState.encode({}, evidence=('unreceived',)), cue_tokens=(),
        trace_key='not-admitted', request_ref='not-admitted', _driver=driver))
    memory_plan = memory.preview_completion(0., _driver=driver)
    assert_rejects_unchanged(staged, lambda: staged.preview_completion(memory_plan, _driver=driver))
    assert_rejects_unchanged(staged, lambda: staged.commit_completion(None, _driver=driver))
    unbound._bind_engine_driver(driver)
    encode(staged, 'after-real-binding', driver=driver)
    assert staged._rows['trace'].u == (2, 0)
