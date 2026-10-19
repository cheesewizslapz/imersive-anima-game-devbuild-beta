"""Current controller input independently bounds selected episodic encoding.

Callbacks are trusted and may retain/fabricate interpretations. These checks
close a particular old-view replay through the normal selection port; they
do not sandbox callbacks or implement a human thinker.
"""
import pickle

import pytest

from experienced_learning import PerceivedState
from individual_control import EncodeMemory, IndividualControl, MindView, RecallMemory, Wait
from test_cued_memory import FixtureChooser, memory, observed, scene


class ReplayOldInput:
    """Deliberate callback counterexample; not a natural thinking model."""
    def __init__(self, model, *, mix_current):
        self.model = model
        self.retained = None
        self.mix_current = mix_current

    def choose(self, view):
        if self.retained is None:
            self.retained = view
            return Wait(1., 'explicit-first-wait')
        messages = self.retained.messages + (view.messages if self.mix_current else ())
        self.model.receive(MindView(view.person, messages, view.current_action, view.paused))
        evidence = ('seen',) + (tuple(m.reference for m in view.messages) if self.mix_current else ())
        state = PerceivedState.encode({'place': 'retained-raw-impression'}, evidence=evidence)
        return EncodeMemory(state, ('place',), 'late-trace', 'replayed-encode')


@pytest.mark.parametrize('mix_current', [False, True])
@pytest.mark.parametrize('checkpoint', [False, True])
def test_callback_reoffering_old_view_cannot_redefine_current_encoding_input(mix_current, checkpoint):
    session, _, _, _ = scene()
    control = IndividualControl(session)
    model = session.memory_processes[1]
    control.connect(1, ReplayOldInput(model, mix_current=mix_current))
    control.connect(2, FixtureChooser([Wait(100., 'explicit-other-wait')]))
    control.choose_all()
    control.advance_to(1.)
    if checkpoint:
        control = pickle.loads(pickle.dumps(control))
        session = control.session
        model = session.memory_processes[1]
    assert 'seen' not in {m.reference for m in control.view(1).messages}
    physical = pickle.dumps((session.people, session.sources, session.outcomes))
    clock = session.now_seconds
    rng = pickle.dumps(model.rng)
    committed_control = pickle.dumps((control.delivered, control.decisions, control._used_choices))
    with pytest.raises(ValueError, match='current private input'):
        control.choose_all()
    # The callback's own mutable state is not rolled back or sandboxed. Its
    # replay nevertheless cannot commit encoding, another action or delivery.
    assert model.pending is None and model.history == [] and model.audit_state()['traces'] == []
    assert pickle.dumps(model.rng) == rng
    assert pickle.dumps((session.people, session.sources, session.outcomes)) == physical
    assert session.now_seconds == clock == 1.
    assert pickle.dumps((control.delivered, control.decisions, control._used_choices)) == committed_control


def test_genuine_current_input_is_held_during_selected_encoding_not_expired_by_later_delivery():
    session, control, first, _ = scene()
    control.choose_all()
    model = session.memory_processes[1]
    assert model.pending.encoded_trace[2] == ('seen',)
    control.advance_to(.5)
    session.receive_observation(1, reference='later-observation', source_ref='explicit-detection',
                                source_at=.5, content={'place': 'another current experience'})
    first.intents = [None]
    control.choose_all()
    assert model._current_input == frozenset({'later-observation'})
    control.advance_to(1.)
    assert model.audit_state()['traces'][0]['impression'] == {'place': 'past-impression'}
    assert model.audit_state()['traces'][0]['presentations'] == [0.]


def test_actual_current_recollection_can_support_another_selected_elapsed_encoding():
    session, control, first, _ = scene()
    model = session.memory_processes[1]
    control.choose_all()
    control.advance_to(1.)
    first.intents = [Wait(1., 'explicit-age-previous-trace')]
    control.choose_all()
    control.advance_to(2.)
    first.intents = [RecallMemory(('place',), 'actual-recall')]
    control.choose_all()
    control.advance_to(model.pending.ready_at)
    message = next(m for m in control.view(1).messages if m.kind == 'recollection')
    assert message.content['recalled'] is True
    state = PerceivedState.encode(message.content['impression'], evidence=(message.reference,))
    first.intents = [EncodeMemory(state, ('place',), 'recalled-trace', 'encode-current-recall')]
    control.choose_all()
    assert model.pending.encoded_trace[2] == (message.reference,)
    control.advance_to(model.pending.ready_at)
    assert [event.operation for event in model.history] == ['encode', 'recall', 'encode']
    traces = model.audit_state()['traces']
    assert len(traces) == 2 and traces[1]['impression'] == {'place': 'past-impression'}


def test_direct_scoped_memory_input_api_remains_available_without_a_controller():
    model = memory()
    state = observed(model)
    model.request_encode(state=state, cue_tokens=('place',), trace_key='direct', request_ref='direct-encode')
    assert model.advance_to(model.pending.ready_at).completed
    assert model.audit_state()['traces'][0]['impression'] == state.features
