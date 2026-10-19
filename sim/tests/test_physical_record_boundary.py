"""Physical recorder precommit regression; synthetic diagnostic motion only.

Original counterexamples were preserved outside root/tests during the frozen
139-source review. These explicit movements impose no autonomous chooser or
human performance calibration.
"""
import pickle

import pytest

from embodied_actions import EmbodiedSession
from individual_control import IndividualControl
from test_ground_motion import Nature, profile


def _bytes(value):
    return pickle.dumps(value, protocol=pickle.HIGHEST_PROTOCOL)


def movers(*, previous=False):
    """Non-sorted registry order and an idle actor exercise global sequencing."""
    session = EmbodiedSession(Nature())
    for person, cell in ((2, (2, 1)), (3, (1, 1)), (1, (3, 1))):
        session.register(person, cell, carrying_capacity_kg=10., body_source_ref='synthetic')
        if person != 3:
            session.attach_motor(person, profile=profile(), heading_radians=0.)
    if previous:
        for person in (2, 1):
            session.start_motion(person, distance_m=2., choice_ref=f'previous-walk-{person}')
        session.advance_to(1.)
        assert len(session.outcomes) == 2
    for person in (2, 1):
        session.start_motion(person, distance_m=20., choice_ref=f'current-walk-{person}')
    return session


def prospective(session, target, person):
    """Discover the true future record through a separate saved graph."""
    clean = pickle.loads(_bytes(session))
    clean.advance_to(target)
    return next(record for record in reversed(clean.people[person].actions.experiences.records)
                if record.kind == 'physical-outcome')


@pytest.mark.parametrize('duration', [1., 10.])
@pytest.mark.parametrize('victim', [2, 1])
@pytest.mark.parametrize('previous', [False, True])
@pytest.mark.parametrize('checkpoint', [False, True])
def test_original_bypass_physical_archive_collision_rejects_entire_interval_before_any_commit(
        duration, victim, previous, checkpoint):
    session = movers(previous=previous)
    target = session.now_seconds+duration
    record = prospective(session, target, victim)
    # This constructs a genuinely restored old namespace collision. Ordinary
    # external observe/hear calls already reject the reserved physical: prefix.
    session.people[victim].actions.experiences._append(
        record.reference, session.now_seconds, 'observation', 'older-restored-input',
        session.now_seconds, {'notice': 'unrelated old content'})
    if checkpoint:
        session = pickle.loads(_bytes(session))
    before = _bytes(session)
    with pytest.raises(ValueError, match='reference'):
        session.advance_to(target)
    assert _bytes(session) == before


@pytest.mark.parametrize('duration', [1., 10.])
@pytest.mark.parametrize('previous', [False, True])
def test_exact_existing_physical_output_is_idempotent_with_global_mover_sequence(duration, previous):
    session = movers(previous=previous)
    target = session.now_seconds+duration
    before_outcomes = len(session.outcomes)
    expected = [prospective(session, target, person) for person in (2, 1)]
    assert expected[0].reference == f'physical:2:{before_outcomes+1}'
    assert expected[1].reference == f'physical:1:{before_outcomes+2}'
    for record in expected:
        session.people[record.person].actions.experiences._records[record.reference] = record
    session = pickle.loads(_bytes(session))
    session.advance_to(target)
    assert len(session.outcomes) == before_outcomes+2  # idle actor3 gets no movement
    for record in expected:
        actual = session.people[record.person].actions.experiences.records
        assert sum(item.reference == record.reference for item in actual) == 1
        assert session.people[record.person].actions.experiences.by_ref(record.reference) == record
    assert session.people[3].actions.experiences.records == ()


@pytest.mark.parametrize('previous', [False, True])
def test_normal_checkpoint_motor_progress_and_completion_keep_canonical_pose_and_private_feedback(previous):
    direct = movers(previous=previous)
    origin = direct.now_seconds
    direct.advance_to(origin+1.)
    split = pickle.loads(_bytes(direct))
    direct.advance_to(origin+10.)
    for elapsed in (3., 7., 10.):
        split.advance_to(origin+elapsed)
    for person in (2, 1):
        first, second = direct.motor_states[person], split.motor_states[person]
        assert (first.x_m, first.z_m, first.heading_radians) == (
            second.x_m, second.z_m, second.heading_radians)
        assert first.profile == second.profile == profile()
        assert direct.people[person].cell == split.people[person].cell
        assert direct.people[person].actions.clock.action is None
        assert split.people[person].actions.clock.action is None
        assert IndividualControl(direct).view(person).messages == IndividualControl(split).view(person).messages
    assert direct.now_seconds == split.now_seconds == origin+10.
    assert direct.people[3].actions.clock.history == split.people[3].actions.clock.history == []


@pytest.mark.parametrize('route', ['observation', 'report'])
def test_new_external_input_cannot_enter_the_reserved_physical_recorder_namespace(route):
    session = movers()
    before = _bytes(session)
    if route == 'observation':
        operation = lambda: session.receive_observation(1, reference='physical:1:1',
            source_ref='external-input', source_at=0., content={})
    else:
        operation = lambda: session.receive_report(1, speaker=2, reference='physical:1:1',
            communication_ref='external-input', spoken_at=0., content={})
    with pytest.raises(ValueError, match='namespace'):
        operation()
    assert _bytes(session) == before


def test_paused_first_mover_consumes_no_global_ordinal_and_collision_preserves_its_clock():
    session = movers(previous=True)
    session.pause(2)
    target = session.now_seconds+1.
    record = prospective(session, target, 1)
    assert record.reference == f'physical:1:{len(session.outcomes)+1}'
    archive = session.people[1].actions.experiences
    archive._append(record.reference, session.now_seconds, 'observation', 'older-input',
                    session.now_seconds, {'notice': 'restored conflict'})
    before = _bytes(session)
    with pytest.raises(ValueError, match='reference'):
        session.advance_to(target)
    assert _bytes(session) == before
    # Once the restored collision is explicitly removed, the same selected
    # motion runs. Paused actor2 and idle actor3 consume no physical ordinal.
    archive._records.pop(record.reference)
    previous_outcomes = len(session.outcomes)
    session.advance_to(target)
    assert len(session.outcomes) == previous_outcomes+1
    assert archive.by_ref(record.reference) == record
    assert session.people[2].actions.clock.paused
    assert session.people[2].actions.clock.now_seconds == target


def test_pure_preview_matches_record_and_local_move_guard_refuses_collision_before_pose_or_outcome_writes():
    session = movers(previous=True)
    target = session.now_seconds+1.
    record = prospective(session, target, 2)
    progress = session.people[2].actions.clock.preview_progress(target)
    before = _bytes(session)
    plan = session._preview_physical_move(2, progress, ordinal=len(session.outcomes)+1)
    assert _bytes(session) == before
    assert plan[2] == record.content and plan[3][0] == record.reference
    session.people[2].actions.experiences._append(record.reference, session.now_seconds,
        'observation', 'older-input', session.now_seconds, {'notice': 'restored conflict'})
    before = _bytes(session)
    with pytest.raises(ValueError, match='reference'):
        session._move_performed(2, progress)
    assert _bytes(session) == before

