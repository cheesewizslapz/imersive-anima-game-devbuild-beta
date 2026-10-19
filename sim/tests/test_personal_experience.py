"""Information provenance, not empirical cognition; actions are selected by fixtures."""
from dataclasses import FrozenInstanceError

import pytest

from action_execution import Action
from personal_experience import ExperienceArchive, IndividualActions


def observe(archive, content=None, reference="visit-1", at=0):
    return archive.observe(recipient=archive.person, reference=reference, at=at,
                           source_ref="fixture-visit", source_at=at,
                           content=content if content is not None else {"patch": "A", "found": "empty"})


def selected(key="search", duration=5, person=1, reference="choice-1"):
    return Action(person, key, duration, reference, "synthetic-process")


def test_unseen_world_change_and_mutated_snapshot_cannot_rewrite_experience():
    person = ExperienceArchive(1)
    world_sample = {"patch": "A", "plants": ["berries"], "visible_count": 3}
    original = observe(person, world_sample)
    world_sample["visible_count"] = 0
    world_sample["plants"].clear()
    original.content["plants"].clear()
    assert original.content == {"patch": "A", "plants": ["berries"], "visible_count": 3}
    with pytest.raises(FrozenInstanceError):
        original.kind = "report"


def test_nearby_person_does_not_automatically_receive_another_experience():
    first, second = ExperienceArchive(1), ExperienceArchive(2)
    observe(first)
    assert second.records == ()
    with pytest.raises(ValueError, match="different person"):
        second.observe(recipient=1, reference="leak", at=0, source_ref="visit",
                       source_at=0, content=first.records[0].content)


def test_report_is_a_claim_with_speaker_not_world_truth_or_copied_skill():
    archive = ExperienceArchive(2)
    report = archive.hear(recipient=2, speaker=1, reference="heard-1", at=20,
                          communication_ref="fixture-conversation", spoken_at=19,
                          content={"claim": "the patch is full", "claimed_time": 100})
    assert report.kind == "report" and report.speaker == 1
    assert report.source_at == 19 and report.received_at == 20
    assert len(archive.records) == 1
    # A false statement or a prediction is still a possible report.
    assert report.content["claimed_time"] == 100


def test_conflicting_observations_remain_evidence_without_automatic_belief_winner():
    archive = ExperienceArchive(1)
    observe(archive, {"patch": "A", "found": "food"})
    observe(archive, {"patch": "A", "found": "empty"}, reference="visit-2", at=10)
    assert [r.content["found"] for r in archive.records] == ["food", "empty"]


def test_exact_redelivery_is_idempotent_but_reference_reuse_cannot_change_history():
    archive = ExperienceArchive(1)
    record = observe(archive)
    assert observe(archive) is record
    with pytest.raises(ValueError, match="reused"):
        observe(archive, {"found": "lots"})
    assert len(archive.records) == 1


@pytest.mark.parametrize("content", [object(), lambda: 1, float("nan"), {1: "not-a-string-key"}])
def test_live_objects_and_invalid_data_cannot_enter_archive(content):
    archive = ExperienceArchive(1)
    with pytest.raises(ValueError):
        observe(archive, content)
    assert archive.records == ()


def test_source_event_cannot_occur_after_receipt():
    archive = ExperienceArchive(1)
    with pytest.raises(ValueError, match="future"):
        archive.observe(recipient=1, reference="future", at=1, source_ref="event",
                        source_at=2, content={})
    assert archive.records == ()


def test_selection_cannot_cite_someone_elses_or_future_evidence():
    person = IndividualActions(1)
    observe(person.experiences, reference="later", at=10)
    for basis in [("other-persons-private-memory",), ("later",)]:
        with pytest.raises(ValueError):
            person.select(selected(), basis=basis)
        assert person.clock.action is None and person.clock.history == []
    # An action need not cite evidence: this layer does not prescribe reasoning.
    person.select(selected())
    assert person.clock.action.key == "search"


def test_action_history_records_work_across_midnight_and_stops_at_next_choice():
    person = IndividualActions(1, 86398)
    observe(person.experiences, at=86398)
    person.select(selected(duration=5), basis=("visit-1",))
    assert not person.advance_to(86400).completed
    result = person.advance_to(90000)
    assert result.completed and person.clock.now_seconds == 86403
    work = [r for r in person.experiences.records if r.kind == "performed-action"]
    assert sum(r.content["performed_seconds"] for r in work) == 5
    assert work[-1].content["basis"] == ["visit-1"]
    assert person.clock.action is None
    assert person.advance_to(90000) is None
    assert len(person.experiences.records) == 3


def test_pause_abandon_and_new_attempt_preserve_only_performed_work():
    person = IndividualActions(1)
    person.select(selected(duration=10))
    person.advance_to(2)
    person.pause()
    assert person.advance_to(100) is None
    person.resume()
    person.advance_to(103)
    assert person.abandon()[1] == 5
    person.select(selected("different", 2, reference="choice-2"))
    person.advance_to(105)
    records = person.experiences.records
    assert sum(r.content["performed_seconds"] for r in records) == 7
    assert sum(r.content["completed"] for r in records) == 1
    assert records[-1].source_ref == "choice-2"


def test_other_actor_and_reused_choice_are_rejected_without_losing_trace():
    person = IndividualActions(1)
    with pytest.raises(ValueError):
        person.select(selected(person=2))
    person.select(selected())
    person.advance_to(5)
    with pytest.raises(ValueError, match="new choice"):
        person.select(selected())
    assert person.clock.action is None
    assert len(person.experiences.records) == 1


def test_external_events_cannot_collide_with_execution_record_namespace():
    person = IndividualActions(1)
    with pytest.raises(ValueError, match="namespace"):
        observe(person.experiences, reference="action:1:1:1")
    person.select(selected())
    person.advance_to(5)
    assert len(person.experiences.records) == 1
