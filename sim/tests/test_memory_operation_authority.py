"""Engine-owned episodic operations; synthetic fixtures, not a human mind.

The original_bypass cases are runnable on the old runtime and reproduce real
unguarded mutations. Registry cases exercise the new attachment/checkpoint
contract separately. This is an operation boundary, not a Python sandbox.
"""
from copy import copy
import pickle

import pytest

from experienced_learning import PerceivedState
from individual_control import (CancelThinking, EncodeMemory, IndividualControl,
                                MindMessage, MindView, RecallMemory, Wait)
from personal_experience import _encode
from test_cued_memory import FixtureChooser, memory, observed, scene


def _bytes(value):
    return pickle.dumps(value, protocol=pickle.HIGHEST_PROTOCOL)


def _committed(control):
    session = control.session
    return _bytes((session.now_seconds, session.people, session.sources,
                   session.outcomes, control.delivered, control.decisions,
                   control._used_choices))


def _setup(*, noise=.3):
    """A received observation, explicit chooser, and separately owned noisy model."""
    from embodied_actions import EmbodiedSession
    from test_ground_motion import Nature
    session = EmbodiedSession(Nature())
    for person in (1, 2):
        session.register(person, (2, 3), carrying_capacity_kg=100.,
                         body_source_ref='synthetic-memory-operation-fixture')
    model = memory(1, noise=noise)
    session.attach_memory_process(1, model)
    session.receive_observation(1, reference='seen', source_ref='fixture-detection',
                                source_at=0., content={'place': 'past-impression'})
    state = PerceivedState.encode({'place': 'past-impression'}, evidence=('seen',))
    first = FixtureChooser([EncodeMemory(state, ('place',), 'trace', 'encode')])
    second = FixtureChooser([Wait(1000., 'explicit-other-wait')])
    control = IndividualControl(session)
    control.connect(1, first)
    control.connect(2, second)
    return session, control, first, second, model, state


def _age_encoded_trace(control, first, model):
    control.choose_all()
    control.advance_to(model.pending.ready_at)
    first.intents = [Wait(1., 'explicit-age-trace')]
    control.choose_all()
    control.advance_to(control.session.now_seconds + 1.)


class DirectOldViewEncoder:
    """Deliberate trusted-callback counterexample, never a production thinker."""
    def __init__(self, model):
        self.model, self.retained = model, None

    def choose(self, view):
        if self.retained is None:
            self.retained = view
            return Wait(1., 'explicit-first-wait')
        self.model.receive(self.retained)
        self.model.request_encode(
            state=PerceivedState.encode({'place': 'retained-raw-impression'},
                                        evidence=('seen',)),
            cue_tokens=('place',), trace_key='direct-callback-trace',
            request_ref='direct-callback-encode')
        return None  # deliberately bypasses normal returned EncodeMemory checks


@pytest.mark.parametrize('checkpoint', [False, True])
def test_original_bypass_callback_cannot_directly_reoffer_old_view_and_encode_then_return_none(checkpoint):
    session, _, _, _, model, _ = _setup()
    control = IndividualControl(session)
    control.connect(1, DirectOldViewEncoder(model))
    control.connect(2, FixtureChooser([Wait(100., 'explicit-other-wait')]))
    control.choose_all()
    control.advance_to(1.)
    if checkpoint:
        control = pickle.loads(_bytes(control))
        session, model = control.session, control.session.memory_processes[1]
    assert 'seen' not in {m.reference for m in control.view(1).messages}
    before, rng = _committed(control), _bytes(model.rng)
    with pytest.raises(ValueError, match='current private input'):
        control.choose_all()
    assert model.pending is None and model.history == []
    assert model.audit_state()['traces'] == []
    assert _bytes(model.rng) == rng and _committed(control) == before


def _otherwise_valid_mutation(operation):
    session, control, first, _, model, state = _setup()
    if operation in ('receive', 'encode'):
        first.intents = [None]
        control.choose_all()  # actual checked current receipt, no operation
    elif operation == 'recall':
        _age_encoded_trace(control, first, model)
    else:
        control.choose_all()  # explicit unfinished encode for cancel/advance
    if operation == 'receive':
        view = MindView(1, (MindMessage('direct-receipt', 'observation',
                          _encode({'place': 'direct impression'})),), None, False)
        return control, model, lambda **kwargs: model.receive(view, **kwargs)
    if operation == 'encode':
        return control, model, lambda **kwargs: model.request_encode(
            state=state, cue_tokens=('place',), trace_key='direct-trace',
            request_ref='direct-encode', **kwargs)
    if operation == 'recall':
        return control, model, lambda **kwargs: model.request_recall(
            cue_tokens=('place',), request_ref='direct-recall', **kwargs)
    if operation == 'cancel':
        return control, model, lambda **kwargs: model.cancel(
            source_ref='direct-interruption', **kwargs)
    return control, model, lambda **kwargs: model.advance_to(.5, **kwargs)


@pytest.mark.parametrize('operation', ['receive', 'encode', 'recall', 'cancel', 'advance'])
@pytest.mark.parametrize('checkpoint', [False, True])
def test_original_bypass_attached_mutator_requires_engine_operation_authority_before_change(operation, checkpoint):
    control, model, call = _otherwise_valid_mutation(operation)
    if checkpoint:
        # Rebuild the call against the restored bound component; closures are
        # intentionally not used as a checkpoint format.
        control = pickle.loads(_bytes(control))
        model = control.session.memory_processes[1]
        if operation == 'receive':
            call = lambda: model.receive(MindView(1, (MindMessage('direct-receipt',
                'observation', _encode({'place': 'direct impression'})),), None, False))
        elif operation == 'encode':
            state = PerceivedState.encode({'place': 'past-impression'}, evidence=('seen',))
            call = lambda: model.request_encode(state=state, cue_tokens=('place',),
                trace_key='direct-trace', request_ref='direct-encode')
        elif operation == 'recall':
            call = lambda: model.request_recall(cue_tokens=('place',), request_ref='direct-recall')
        elif operation == 'cancel':
            call = lambda: model.cancel(source_ref='direct-interruption')
        else:
            call = lambda: model.advance_to(.5)
    before, committed, rng = _bytes(model), _committed(control), _bytes(model.rng)
    with pytest.raises(ValueError, match='current private input'):
        call()
    assert _bytes(model) == before and _bytes(model.rng) == rng
    assert _committed(control) == committed


@pytest.mark.parametrize('operation', ['receive', 'encode', 'recall', 'cancel', 'advance'])
def test_forged_driver_is_rejected_before_attached_operation_mutation(operation):
    control, model, call = _otherwise_valid_mutation(operation)
    before, committed = _bytes(model), _committed(control)
    with pytest.raises(ValueError, match='current private input'):
        call(_driver=object())
    assert _bytes(model) == before and _committed(control) == committed


def test_standalone_receive_encode_recall_cancel_and_advance_remain_explicitly_available():
    model = memory(noise=.3)
    state = observed(model)
    model.request_encode(state=state, cue_tokens=('place',), trace_key='trace', request_ref='encode')
    model.advance_to(.5)
    assert model.cancel(source_ref='explicit-cancel').completed is False
    assert model.audit_state()['traces'] == []
    state = observed(model, reference='again')
    model.request_encode(state=state, cue_tokens=('place',), trace_key='trace', request_ref='encode-again')
    assert model.advance_to(model.pending.ready_at).completed
    model.advance_to(model.now_seconds+1.)
    before = model.rng._i
    model.request_recall(cue_tokens=('place',), request_ref='recall')
    assert model.rng._i > before
    assert model.advance_to(model.pending.ready_at).operation == 'recall'


def test_selected_encode_recall_and_cancel_still_run_through_checked_intents():
    _, control, first, _, model, _ = _setup()
    _age_encoded_trace(control, first, model)
    first.intents = [RecallMemory(('place',), 'chosen-recall')]
    control.choose_all()
    before = model.rng._i
    control.advance_to(model.pending.ready_at)
    message = next(m for m in control.view(1).messages if m.kind == 'recollection')
    assert message.content['recalled'] is True
    assert model.rng._i == before  # advancing/observing never resamples
    impression = PerceivedState.encode(message.content['impression'], evidence=(message.reference,))
    first.intents = [EncodeMemory(impression, ('place',), 'second-trace', 'chosen-second-encode')]
    control.choose_all()
    control.advance_to(model.now_seconds+.25)
    first.intents = [CancelThinking('chosen-cancel')]
    control.request_decision(1, source_ref='explicit-attention-change')
    control.choose_all()
    assert model.pending is None
    assert len(model.audit_state()['traces']) == 1
    assert [(e.operation, e.completed) for e in model.history] == [
        ('encode', True), ('recall', True), ('encode', False)]


@pytest.mark.parametrize('operation', ['encode', 'recall'])
def test_checkpoint_mid_operation_preserves_component_key_alias_and_continuation(operation):
    _, control, first, _, model, _ = _setup()
    if operation == 'recall':
        _age_encoded_trace(control, first, model)
        first.intents = [RecallMemory(('place',), 'chosen-recall')]
    control.choose_all()
    control.advance_to(model.now_seconds+(model.pending.ready_at-model.now_seconds)/2.)
    restored = pickle.loads(_bytes(control))
    other = restored.session.memory_processes[1]
    for current in (control, restored):
        component, key = current.session._memory_drivers[1]
        assert component is current.session.memory_processes[1]
        assert component._engine_key is key
        assert component._engine_owner == 1
        current.session.check_private_state()
    assert other is not model and other._engine_key is not model._engine_key
    assert model.pending == other.pending
    end = model.pending.ready_at
    assert control.advance_to(end) == restored.advance_to(end)
    assert model.audit_state() == other.audit_state()
    assert _bytes(model.rng) == _bytes(other.rng)


def _damage_binding(session, kind):
    model = session.memory_processes[1]
    if kind == 'shallow-copy':
        session.memory_processes[1] = copy(model)
    elif kind == 'unsealed-replacement':
        session.memory_processes[1] = memory(1)
    elif kind == 'wrong-key':
        session._memory_drivers[1] = (model, object())
    elif kind == 'foreign-owner':
        session.attach_memory_process(2, memory(2))
        session._memory_drivers[1] = session._memory_drivers[2]
    elif kind == 'changed-owner-marker':
        model._engine_owner = 2
    elif kind == 'missing-registry':
        session.__dict__.pop('_memory_drivers', None)
    elif kind == 'missing-entry':
        session._memory_drivers.pop(1)
    else:
        del model._engine_key


@pytest.mark.parametrize('damage', ['shallow-copy', 'unsealed-replacement', 'wrong-key',
    'foreign-owner', 'changed-owner-marker', 'missing-registry', 'missing-entry', 'missing-marker'])
@pytest.mark.parametrize('port', ['view', 'choose', 'advance', 'physical'])
def test_changed_or_legacy_unsealed_attachment_rejected_before_public_commit(damage, port):
    session, control, first, second, _, _ = _setup()
    _damage_binding(session, damage)
    before, calls = _committed(control), (len(first.views), len(second.views))
    model_bytes = _bytes(session.memory_processes)
    with pytest.raises(ValueError):
        if port == 'view':
            control.view(1)
        elif port == 'choose':
            control.choose_all()
        elif port == 'advance':
            session.advance_to(.25)
        else:
            session.start_wait(1, duration_seconds=.25, choice_ref='would-be-action')
    assert _committed(control) == before
    assert _bytes(session.memory_processes) == model_bytes
    assert (len(first.views), len(second.views)) == calls


def test_observers_do_not_rotate_authority_or_mutate_pending_state_rng_or_delivery():
    session, control, _, _, model, _ = _setup()
    control.choose_all()
    component, key = session._memory_drivers[1]
    before, committed = _bytes(model), _committed(control)
    for _ in range(5):
        session.check_private_state()
        control.view(1)
        model.audit_state()
        model.check_interval(.25)
        assert session._memory_drivers[1] == (component, key)
        assert model._engine_key is key
    assert _bytes(model) == before and _committed(control) == committed


def test_legacy_checkpoint_without_any_attached_memory_needs_no_invented_registry():
    from embodied_actions import EmbodiedSession
    from test_ground_motion import Nature
    session = EmbodiedSession(Nature())
    session.register(1, (2, 3), carrying_capacity_kg=100., body_source_ref='synthetic')
    session.__dict__.pop('_memory_drivers', None)
    restored = pickle.loads(_bytes(session))
    restored.check_private_state()
    assert restored.memory_processes == {}

