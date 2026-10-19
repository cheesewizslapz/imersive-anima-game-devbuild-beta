"""Comparison feedback owns its recorder names; collisions cannot half-commit.

Profiles and command sequences remain software fixtures, not a human mind.
"""
import pickle

import pytest

from personal_experience import ExperienceArchive
from test_native_water_session import add_native
from test_perceptual_comparison import connected, finish


@pytest.mark.parametrize('route', ['observe', 'hear'])
@pytest.mark.parametrize('reference', ['comparison:1:1', 'comparison:external'])
def test_external_inputs_cannot_claim_the_comparison_recorder_namespace(route, reference):
    archive = ExperienceArchive(1)
    before = pickle.dumps(archive)
    with pytest.raises(ValueError, match='namespace'):
        if route == 'observe':
            archive.observe(recipient=1, reference=reference, at=0., source_ref='external-detection',
                            source_at=0., content={'notice': 'ordinary observation'})
        else:
            archive.hear(recipient=1, speaker=2, reference=reference, at=0.,
                         communication_ref='represented-communication', spoken_at=0.,
                         content={'notice': 'another person speaking'})
    assert pickle.dumps(archive) == before


def prospective_record(session):
    process = session.comparison_processes[1]
    pending = process.pending
    return dict(reference=f'comparison:1:{len(process.history)+1}', received_at=pending.ready_at,
                kind='cognitive-completion', source_ref=process.profile.source_ref,
                source_at=pending.started_at,
                content={'judgment': ('current_signal_greater' if pending.upper_boundary
                                      else 'current_signal_less'),
                         'request_ref': pending.request_ref})


@pytest.mark.parametrize('kind', ['observation', 'report', 'cognitive-completion'])
@pytest.mark.parametrize('checkpoint', [False, True])
def test_preexisting_collision_rejects_before_actor_native_body_or_cognition_commits(kind, checkpoint):
    session, control = connected()
    add_native(session)
    archive = session.people[1].actions.experiences
    record = prospective_record(session)
    # An old checkpoint can contain a prefix accepted by the earlier public
    # API. Internal insertion constructs that old state without relying on
    # the now-rejected external admission route.
    archive._append(record['reference'], session.now_seconds, kind,
                    'preexisting-input', session.now_seconds, {'notice': 'older received content'},
                    speaker=2 if kind == 'report' else None,
                    believed_speaker=2 if kind == 'report' else None)
    control.choose_all()
    if checkpoint:
        control = pickle.loads(pickle.dumps(control))
        session = control.session
    process = session.comparison_processes[1]
    deadline = process.pending.ready_at
    before = pickle.dumps(control)
    with pytest.raises(ValueError, match='reference'):
        control.advance_to(deadline)
    assert pickle.dumps(control) == before
    assert session.now_seconds == session.people[1].actions.clock.now_seconds == 4.
    assert session.native_water[1].now_seconds == 4.
    assert process.pending is not None and process.history == []


def test_exact_preexisting_output_is_idempotent_without_a_second_feedback_record():
    session, control = connected()
    add_native(session)
    archive = session.people[1].actions.experiences
    archive._append(**prospective_record(session))
    assert finish(control)['judgment'] in ('current_signal_greater', 'current_signal_less')
    matches = [record for record in archive.records if record.reference == 'comparison:1:1']
    assert len(matches) == 1 and matches[0].kind == 'cognitive-completion'


def test_aligned_normal_and_checkpointed_completion_keep_private_feedback_and_native_mass():
    session, control = connected()
    native = add_native(session)
    restored = pickle.loads(pickle.dumps(control))
    assert finish(control) == finish(restored)
    assert native.audit_state() == restored.session.native_water[1].audit_state()
    assert session.represented_body_mass_kg(1) == 70
    assert restored.session.represented_body_mass_kg(1) == 70
    assert control.delivered == restored.delivered
    assert control.view(2).messages == ()


def test_archive_preflight_is_pure_copied_idempotent_and_rejects_conflicting_provenance():
    archive = ExperienceArchive(1)
    arguments = dict(reference='comparison:1:1', received_at=2., kind='cognitive-completion',
                     source_ref='explicit-comparison-profile', source_at=1.,
                     content={'judgment': 'current_signal_less', 'request_ref': 'selected-comparison'})
    before = pickle.dumps(archive)
    preview = archive.check_append(**arguments)
    assert archive.records == () and pickle.dumps(archive) == before
    arguments['content']['judgment'] = 'changed-by-caller'
    assert preview.content['judgment'] == 'current_signal_less'
    arguments['content'] = preview.content
    committed = archive._append(**arguments)
    assert committed == preview
    before = pickle.dumps(archive)
    assert archive.check_append(**arguments) is committed
    assert archive._append(**arguments) is committed
    assert pickle.dumps(archive) == before
    for changed in (dict(source_ref='different-source'), dict(source_at=.5),
                    dict(kind='observation'), dict(believed_speaker=2),
                    dict(content={'judgment': 'a different interpretation'})):
        with pytest.raises(ValueError, match='reference'):
            archive.check_append(**{**arguments, **changed})
        assert pickle.dumps(archive) == before
    with pytest.raises(ValueError, match='future'):
        archive.check_append(**{**arguments, 'source_at': 3.})
    assert pickle.dumps(archive) == before


def test_comparison_preview_neither_delivers_a_judgment_nor_advances_or_resamples():
    session, control = connected()
    process = session.comparison_processes[1]
    pending = process.pending
    before = pickle.dumps(control)
    midpoint = (session.now_seconds+pending.ready_at)/2.
    for _ in range(3):
        assert process.preview_completion(midpoint) is None
        event = process.preview_completion(pending.ready_at)
        assert event.content['request_ref'] == pending.request_ref
        assert control.view(1).messages == ()
    assert pickle.dumps(control) == before
    assert process.pending is pending and process.history == []
    assert finish(control) == event.content
