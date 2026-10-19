"""Isolated receipt authority/transaction checks; synthetic geometry only."""
from dataclasses import FrozenInstanceError, replace
from decimal import Context, Decimal, ROUND_HALF_EVEN, localcontext
import hashlib
import math
import pickle
import random

import numpy as np
import pytest

from individual_control import MindMessage, MindView
from personal_context import (ContextInput, ContextModelUnavailable, ContextOperationUnavailable,
    ContextProfile, ContextReceiptPlan, PersonalContext, load_context_inputs)
from personal_experience import _encode


def profile():
    return ContextProfile(.5, .25, ((1.,), (0.,)), (0., 1.),
                          'synthetic-projection', 'Software checks only; no human calibration')


def context(person=1):
    return PersonalContext(person, profile=profile(), initial_context=(0., 1.))


def observation(value=2., *, reference='seen', person=1):
    message = MindMessage(reference, 'observation', _encode({
        'sensation': 'carried-load', 'reading': value, 'request_ref': reference}))
    view = MindView(person, (message,), None, False)
    return view, load_context_inputs(view)


def reject_unchanged(model, operation, error=(ValueError, RuntimeError)):
    before = pickle.dumps(model)
    with pytest.raises(error):
        operation()
    assert pickle.dumps(model) == before


def test_pure_receipt_plan_matches_independent_high_precision_geometry_and_digests():
    # Direct positive-root geometry is independent of the production law's
    # factored denominator algebra. No historical out-file is a test dependency.
    staged = context()
    generator = random.Random(1322)
    receipts = {}
    with localcontext(Context(prec=80, rounding=ROUND_HALF_EVEN)):
        current, beta = (Decimal(0), Decimal(1)), Decimal('.5')
        for index in range(24):
            value = generator.uniform(-10., 10.)
            incoming = (Decimal.from_float(value), Decimal(1))
            norm = sum(v*v for v in incoming).sqrt()
            incoming = tuple(v/norm for v in incoming)
            dot = sum(a*b for a, b in zip(current, incoming))
            rho = (1-beta*beta*(1-dot*dot)).sqrt()-beta*dot
            current = tuple(rho*a+beta*b for a, b in zip(current, incoming))
            norm = sum(v*v for v in current).sqrt()
            current = tuple(v/norm for v in current)
            view, inputs = observation(value, reference=f'actual-{index}')
            before = pickle.dumps(staged)
            plan = staged.preview_receive(view, inputs)
            assert pickle.dumps(staged) == before
            assert staged.commit_receive(plan) == 1
            assert staged.current == pytest.approx(tuple(float(v) for v in current), rel=2e-14, abs=2e-14)
            message = view.messages[0]
            receipts[message.reference] = hashlib.sha256(_encode(dict(kind=message.kind,
                content=message.content, interpretation=inputs[0].values)).encode()).hexdigest()
            assert staged._receipts == receipts and staged._updates == index+1
    assert math.hypot(*staged.current) == pytest.approx(1.)


def test_plan_is_frozen_and_source_mutable_links_are_exact():
    model = context()
    plan = model.preview_receive(*observation())
    assert type(plan) is ContextReceiptPlan
    assert plan.component is model and plan.source_profile is model.profile
    assert plan.source_array is model._current and plan.source_receipts is model._receipts
    with pytest.raises(FrozenInstanceError):
        plan.updates = 100
    assert model.commit_receive(plan) == 1
    reject_unchanged(model, lambda: model.commit_receive(plan), ContextOperationUnavailable)


@pytest.mark.parametrize('operation', ['receive', 'preview', 'commit'])
@pytest.mark.parametrize('driver_kind', ['missing', 'wrong'])
def test_attached_operations_reject_unauthorized_driver_before_reading_input(operation, driver_kind):
    model = context()
    driver = object()
    model._bind_engine_driver(driver)
    plan = model.preview_receive(*observation(), _driver=driver)
    supplied = None if driver_kind == 'missing' else object()
    call = (lambda: model.receive(object(), object(), _driver=supplied)) if operation == 'receive' else (
        lambda: model.preview_receive(object(), object(), _driver=supplied)) if operation == 'preview' else (
        lambda: model.commit_receive(plan, _driver=supplied))
    reject_unchanged(model, call, ContextOperationUnavailable)


def test_attached_original_driver_and_standalone_existing_api_both_work():
    standalone, attached = context(), context()
    driver = object()
    attached._bind_engine_driver(driver)
    assert standalone.receive(*observation()) == attached.receive(*observation(), _driver=driver) == 1
    assert standalone.audit_state() == attached.audit_state()
    attached._check_engine_binding(1, driver)
    reject_unchanged(attached, lambda: attached._bind_engine_driver(driver), ContextOperationUnavailable)
    reject_unchanged(attached, lambda: attached._bind_engine_driver(object()), ContextOperationUnavailable)


@pytest.mark.parametrize('mutation', ['owner', 'owner-bool', 'clockless-profile', 'array-copy',
    'array-inplace', 'receipts-copy', 'receipts-inplace', 'count', 'frozen-profile'])
def test_changed_source_or_equal_replacement_rejects_stale_plan_without_mutation(mutation):
    model = context()
    model.receive(*observation())
    plan = model.preview_receive(*observation(3., reference='next'))
    if mutation == 'owner':
        model.person = 2
    elif mutation == 'owner-bool':
        model.person = True
    elif mutation == 'clockless-profile':
        model.profile = replace(model.profile)
    elif mutation == 'array-copy':
        model._current = model._current.copy()
    elif mutation == 'array-inplace':
        model._current[:] = (1., 0.)
    elif mutation == 'receipts-copy':
        model._receipts = dict(model._receipts)
    elif mutation == 'receipts-inplace':
        model._receipts['seen'] = '0'*64
    elif mutation == 'count':
        model._updates += 1
    else:
        object.__setattr__(model.profile, 'observed_update', .6)
    reject_unchanged(model, lambda: model.commit_receive(plan))


@pytest.mark.parametrize('mutation', ['component', 'driver', 'owner-bool', 'profile-link',
    'array-link', 'receipt-link', 'current', 'receipts', 'count'])
def test_ordinary_plan_field_replacement_cannot_commit_unchecked_output(mutation):
    model = context()
    plan = model.preview_receive(*observation())
    if mutation == 'component':
        plan = replace(plan, component=pickle.loads(pickle.dumps(model)))
    elif mutation == 'driver':
        plan = replace(plan, driver=object())
    elif mutation == 'owner-bool':
        plan = replace(plan, owner=True)
    elif mutation == 'profile-link':
        plan = replace(plan, source_profile=replace(model.profile))
    elif mutation == 'array-link':
        plan = replace(plan, source_array=model._current.copy())
    elif mutation == 'receipt-link':
        plan = replace(plan, source_receipts=dict(model._receipts))
    elif mutation == 'current':
        plan = replace(plan, current_after=(1., 0.))
    elif mutation == 'receipts':
        plan = replace(plan, receipts_after=(('other', '0'*64),))
    else:
        plan = replace(plan, updates=0)
    reject_unchanged(model, lambda: model.commit_receive(plan), ContextOperationUnavailable)


@pytest.mark.parametrize('bad', ['zero-projection', 'wrong-current-reference', 'wrong-owner',
    'duplicate-message', 'wrong-source-kind', 'changed-old-interpretation'])
def test_every_input_is_checked_before_any_receipt_or_context_commit(bad):
    model = context()
    if bad == 'zero-projection':
        model.profile = replace(model.profile, input_bias=(0., 0.))
        first, one = observation(1., reference='new')
        second, two = observation(0., reference='bad')
    else:
        model.receive(*observation(reference='old'))
        first, one = observation(3., reference='new')
        second, two = observation(4., reference='bad')
    view = MindView(1, first.messages+second.messages, None, False)
    inputs = one+two
    if bad == 'wrong-current-reference':
        inputs = one+(ContextInput('not-present', 'observation', (4.,)),)
    elif bad == 'wrong-owner':
        view = MindView(2, view.messages, None, False)
    elif bad == 'duplicate-message':
        view = MindView(1, first.messages+first.messages, None, False)
    elif bad == 'wrong-source-kind':
        inputs = one+(ContextInput('bad', 'recollection', (4.,)),)
    elif bad == 'changed-old-interpretation':
        second, two = observation(9., reference='old')
        view, inputs = MindView(1, first.messages+second.messages, None, False), one+two
    reject_unchanged(model, lambda: model.preview_receive(view, inputs))
    reject_unchanged(model, lambda: model.receive(view, inputs))


def test_empty_and_replayed_receipts_are_identity_and_pickle_pure_even_on_repeated_commit():
    model = context()
    model.receive(*observation())
    for view, inputs in [observation(), (MindView(1, (), None, False), ())]:
        before = pickle.dumps(model)
        array, receipts = model._current, model._receipts
        plan = model.preview_receive(view, inputs)
        assert plan.updates == 0
        for _ in range(3):
            assert model.commit_receive(plan) == 0
            assert model.receive(view, inputs) == 0
            assert model._current is array and model._receipts is receipts
            assert pickle.dumps(model) == before


def test_commit_does_not_reproject_or_recalculate_a_checked_context(monkeypatch):
    model = context()
    plan = model.preview_receive(*observation())
    def fail(*args):
        pytest.fail('commit cannot rerun the model')
    monkeypatch.setattr(model, '_updated', fail)
    monkeypatch.setattr(model, '_project', fail)
    assert model.commit_receive(plan) == 1
    assert model.current == plan.current_after


def test_joint_checkpoint_preserves_driver_component_array_receipts_and_plan_links():
    model = context()
    driver = object()
    model._bind_engine_driver(driver)
    plan = model.preview_receive(*observation(), _driver=driver)
    restored, key, restored_plan = pickle.loads(pickle.dumps((model, driver, plan)))
    assert restored_plan.component is restored and restored_plan.driver is key
    assert restored_plan.source_array is restored._current
    assert restored_plan.source_receipts is restored._receipts
    assert restored_plan.source_profile is restored.profile
    assert restored.commit_receive(restored_plan, _driver=key) == model.commit_receive(plan, _driver=driver) == 1
    assert restored.audit_state() == model.audit_state()
    reject_unchanged(model, lambda: model.commit_receive(restored_plan, _driver=driver), ContextOperationUnavailable)


def test_plan_serialized_alone_belongs_to_its_restored_component():
    model = context()
    plan = model.preview_receive(*observation())
    restored_plan = pickle.loads(pickle.dumps(plan))
    reject_unchanged(model, lambda: model.commit_receive(restored_plan), ContextOperationUnavailable)
    assert restored_plan.component.commit_receive(restored_plan) == 1


def test_old_unbound_checkpoint_absent_driver_metadata_is_not_mutated_by_observation():
    model = context()
    del model._engine_key, model._engine_owner
    before = pickle.dumps(model)
    plan = model.preview_receive(MindView(1, (), None, False), ())
    assert model.commit_receive(plan) == 0 and pickle.dumps(model) == before
    assert not hasattr(model, '_engine_key') and not hasattr(model, '_engine_owner')
    assert model.receive(*observation()) == 1


@pytest.mark.parametrize('fault', ['owner', 'owner-bool', 'missing-owner', 'missing-key', 'foreign-owner'])
def test_binding_owner_and_driver_checks_are_pure_and_reject_restored_corruption(fault):
    model = context()
    driver = object()
    model._bind_engine_driver(driver)
    if fault == 'owner':
        model.person = 2
    elif fault == 'owner-bool':
        model._engine_owner = True
    elif fault == 'missing-owner':
        del model._engine_owner
    elif fault == 'missing-key':
        del model._engine_key
    reject_unchanged(model, lambda: model._check_engine_binding(2 if fault == 'foreign-owner' else 1, driver),
                     ContextOperationUnavailable)


@pytest.mark.parametrize('bad_driver', [None, 1, True, 'token', ()])
def test_binding_requires_an_explicit_opaque_driver_without_partial_mutation(bad_driver):
    model = context()
    reject_unchanged(model, lambda: model._bind_engine_driver(bad_driver), ContextOperationUnavailable)
