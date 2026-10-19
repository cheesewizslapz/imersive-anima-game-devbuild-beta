"""Joined private ports; explicit probes/commands are not a human chooser."""
import pickle

import pytest

from individual_control import DecisionPending, MindMessage, MindView, Wait
from individual_recollection import IndividualRecollectionConnection
from personal_experience import _encode
from test_personal_context import profile
from test_remembered_outcomes import connected_encoding, finish_recall, recalled, sequence
from test_load_sensation import scene


class ExplicitCommandProbe:
    """Backend test recorder with explicit commands, not personal memory."""
    def __init__(self, command=None):
        self.command = command
        self.received = []

    def choose(self, view, current_context, alternatives):
        self.received.append((view.person, current_context, tuple(alternatives.outcomes)))
        return self.command


def connection(person=1, *, chooser=None):
    return IndividualRecollectionConnection(person, profile=profile(), initial_context=(0., 1.),
        chooser=ExplicitCommandProbe() if chooser is None else chooser)


def prepare_connected(stock=100.):
    session, control, state = connected_encoding(stock)
    finish_recall(session, control)
    first, second = connection(), connection(2)
    # The command is explicitly supplied; context/recall do not assign it.
    first.chooser.command = Wait(1., "explicit-after-recall")
    second.chooser.command = Wait(1000., "explicit-other-wait")
    control.connect(1, first)
    control.connect(2, second)
    return session, control, first, second, state


def test_actual_private_signal_and_recalled_sequence_reach_one_port_and_selected_work_uses_time():
    session, control, first, second, state = prepare_connected()
    start = session.now_seconds
    control.choose_all()
    owner, context, alternatives = first.chooser.received[0]
    assert owner == 1 and context != (0., 1.) and len(alternatives) == 1
    assert alternatives[0].impression.content == state.features
    # The recalled sequence is not an additional current body signal: only
    # two received load observations and one working reconstruction feed context.
    assert first.context.audit_state()["received_context_updates"] == 3
    assert second.chooser.received == [(2, (0., 1.), ())]
    assert session.people[2].inventory == {} and control.view(2).messages == ()
    assert control.advance_to(start+1.) == start+1.
    assert session.people[1].inventory == {"fixture": 3.}
    assert session.people[1].actions.clock.action is None
    assert first.chooser.received[0][2][0].impression.before != {"load-impression": 2.}


def test_hidden_unencountered_stock_does_not_change_joint_context_recall_or_command():
    histories = []
    for stock in (100., 10000.):
        session, control, first, _, _ = prepare_connected(stock)
        control.choose_all()
        histories.append((first.context.audit_state(), first.chooser.received,
                          [(p,intent) for _,p,intent in control.decisions]))
    assert histories[0] == histories[1]
    session, control, first, _, _ = prepare_connected(0.)
    control.choose_all()
    assert (first.context.audit_state(), first.chooser.received) != histories[0][:2]


def test_checkpoint_before_decision_preserves_both_private_channels_and_physical_continuation():
    session, control, first, _, _ = prepare_connected()
    restored = pickle.loads(pickle.dumps(control))
    start = session.now_seconds
    for branch in (control, restored):
        branch.choose_all()
        branch.advance_to(start+.4)
        branch.advance_to(start+1.)
    assert control.decisions == restored.decisions and control.delivered == restored.delivered
    assert first.context.audit_state() == restored.controllers[1].context.audit_state()
    assert first.chooser.received == restored.controllers[1].chooser.received
    assert session.memory_processes[1].audit_state() == restored.session.memory_processes[1].audit_state()
    assert session.people[1].inventory == restored.session.people[1].inventory


def test_recalled_past_outcome_is_not_automatically_a_current_sensation_or_feeling():
    model = connection()
    old = recalled(sequence(before=2., after=100.)).messages[0]
    now = MindMessage("body-now", "observation", _encode(dict(sensation="carried-load", reading=3., request_ref="attend")))
    model.choose(MindView(1, (old, now), None, False))
    assert model.context.audit_state()["received_context_updates"] == 1
    assert len(model.chooser.received[-1][2]) == 1
    assert model.chooser.received[-1][2][0].impression.after == {"load-impression": 100.}
    assert model.chooser.received[-1][2][0].source_kind == "recollection"


def test_failed_or_absent_recall_does_not_recover_old_alternatives_or_reset_personal_context():
    model = connection()
    view = recalled(sequence())
    model.choose(view)
    current = model.context.current
    failed = MindMessage("miss", "recollection", '{"recalled":false,"impression":null,"request_ref":"r"}')
    model.choose(MindView(1, (failed,), None, False))
    assert model.context.current == current and model.chooser.received[-1][2] == ()
    model.choose(MindView(1, (), None, False))
    assert model.chooser.received[-1][2] == ()


def test_invalid_recalled_channel_cannot_partly_update_otherwise_valid_current_context():
    model = connection()
    now = MindMessage("body", "observation", '{"sensation":"carried-load","reading":3,"request_ref":"s"}')
    bad = MindMessage("bad", "recollection", _encode(dict(recalled=True, impression={"perceived-sequence-v1":{}}, request_ref="r")))
    before = pickle.dumps(model)
    with pytest.raises(ValueError, match="sequence"):
        model.choose(MindView(1, (now,bad), None, False))
    assert pickle.dumps(model) == before


@pytest.mark.parametrize("shared", ["context", "chooser"])
def test_individual_control_rejects_shared_private_context_or_chooser(shared):
    session, control = scene()
    first, second = connection(), connection(2)
    setattr(second, shared, getattr(first, shared))
    control.connect(1, first)
    with pytest.raises(ValueError, match="share"):
        control.connect(2, second)


def test_other_person_input_is_rejected_before_either_channel_changes():
    model = connection(2)
    before = pickle.dumps(model)
    with pytest.raises(ValueError, match="individual"):
        model.choose(recalled(sequence()))
    assert pickle.dumps(model) == before


def test_replaying_input_does_not_integrate_context_twice_or_initiate_memory_work():
    session, control, first, _, _ = prepare_connected()
    view = control.view(1)
    first.choose(view)
    context = pickle.dumps(first.context)
    memory = pickle.dumps(session.memory_processes[1])
    first.choose(view)
    assert pickle.dumps(first.context) == context
    assert pickle.dumps(session.memory_processes[1]) == memory


def test_no_response_stays_undecided_without_an_assigned_rest_or_fallback_job():
    session, control = scene()
    control.connect(1, connection())
    control.connect(2, connection(2))
    control.choose_all()
    with pytest.raises(DecisionPending):
        control.advance_to(10.)
    assert session.now_seconds == 0.
    assert all(person.actions.clock.action is None for person in session.people.values())
    with pytest.raises(ValueError, match="explicit"):
        IndividualRecollectionConnection(1, profile=profile(), initial_context=(0.,1.), chooser=None)
