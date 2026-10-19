"""Synthetic signal profiles: actual-source/privacy/timing checks, not human calibration."""
import pickle

import pytest

from embodied_actions import CollectionRate, EmbodiedSession, Material
from experienced_learning import LearningProfile, PerceivedState, PerceivedTransition, PrivateTransitionLearner
from individual_control import (CancelLoadSensing, CollectHere, CollectionBinding, DecisionPending, EncodeMemory,
                                FeelLoad, IndividualControl, RecallMemory, Wait)
from load_sensation import LoadSense, LoadSenseProfile, LoadSignalPhysics, SensationBusy, SensationUnavailable
from test_cued_memory import FixtureChooser, memory
from test_ground_motion import Nature


def profile(*, noise=0.):
    return LoadSenseProfile(1., 1., 0., noise,
                            "synthetic-load-signal", "Software fixture; not measured human proprioception")


def receiver(person=1, *, noise=0., now=0.):
    return LoadSense(person, physics=LoadSignalPhysics(1., "synthetic-world-physics", "software-test"),
                     profile=profile(noise=noise), run_seed=9, now_seconds=now)


def request(sense, *, duration=2., initial=0., reference="attend"):
    return sense.request_sample(duration_seconds=duration, request_ref=reference,
                                max_load_kg=100., initial_load_kg=initial)


def test_sampling_needs_an_actual_elapsed_window_and_returns_only_an_unclassified_signal():
    sense = receiver()
    request(sense)
    assert sense.advance_to(1., load_before_kg=0., load_after_kg=2.) is None
    event = sense.advance_to(2., load_before_kg=2., load_after_kg=4.)
    assert event.content == {"sensation": "carried-load", "reading": 2., "request_ref": "attend"}
    assert event.started_at == 0. and event.end_at == 2.
    assert not set(event.content) & {"load_kg", "food", "material", "source_ref", "capacity", "true_stock", "day"}
    event.content["reading"] = 999.
    assert sense.history[-1].content["reading"] == 2.


def test_interval_partition_preserves_signal_and_one_private_noise_draw():
    results = []
    for times in ((2.,), (.5, 1., 1.5, 2.)):
        sense = receiver(noise=.3)
        request(sense)
        prior = 0.
        for end in times:
            event = sense.advance_to(end, load_before_kg=2*prior, load_after_kg=2*end)
            prior = end
        results.append((event.content, pickle.dumps(sense.rng)))
    assert results[0] == results[1]


def test_preflight_and_observer_queries_cannot_draw_again_or_create_sensation():
    sense = receiver(noise=.3)
    before = pickle.dumps(sense)
    for _ in range(5):
        sense.check_sample(duration_seconds=2., request_ref="attend", max_load_kg=100., initial_load_kg=0.)
        sense.audit_state()
    assert pickle.dumps(sense) == before
    request(sense)
    before = pickle.dumps(sense)
    for _ in range(5):
        sense.audit_state()
    assert pickle.dumps(sense) == before
    with pytest.raises(SensationBusy):
        request(sense, reference="another")


def test_noise_is_owned_separately_and_does_not_always_reveal_actual_mass():
    results = []
    for person in (1, 1, 2):
        sense = receiver(person, noise=.5)
        request(sense, initial=3.)
        results.append(sense.advance_to(2., load_before_kg=3., load_after_kg=3.).content["reading"])
    assert results[0] == results[1] and results[0] != results[2] and results[0] != 3.


def test_cancelled_window_produces_no_finished_percept_or_automatic_restart():
    sense = receiver(noise=.3)
    request(sense)
    sense.advance_to(1., load_before_kg=0., load_after_kg=2.)
    event = sense.cancel(source_ref="fixture-attention-change")
    assert not event.completed and sense.pending is None
    assert sense.advance_to(5., load_before_kg=2., load_after_kg=2.) is None
    with pytest.raises(ValueError, match="new request"):
        request(sense)


def test_external_load_change_does_not_silently_rewrite_the_sampled_history():
    sense = receiver()
    request(sense)
    before = pickle.dumps(sense)
    with pytest.raises(SensationUnavailable, match="history"):
        sense.advance_to(1., load_before_kg=2., load_after_kg=3.)
    assert pickle.dumps(sense) == before


@pytest.mark.parametrize("bad", [-1., float('nan'), float('inf')])
def test_bad_noise_is_rejected_without_a_default_profile(bad):
    with pytest.raises(ValueError):
        profile(noise=bad)


def test_out_of_range_clock_or_signal_profile_is_rejected_before_any_private_draw():
    sense = receiver(now=1.e12, noise=.3)
    before = pickle.dumps(sense)
    with pytest.raises(RuntimeError, match="clock"):
        request(sense, duration=1.e-9)
    assert pickle.dumps(sense) == before
    huge = LoadSense(1, physics=LoadSignalPhysics(1.e308, "synthetic", "unsupported-numeric-test"),
                     profile=LoadSenseProfile(1., 1.e308, 0., 0., "synthetic", "unsupported-numeric-test"),
                     run_seed=9, now_seconds=0.)
    before = pickle.dumps(huge)
    with pytest.raises(SensationUnavailable):
        request(huge)
    assert pickle.dumps(huge) == before


def scene(stock=100., noise=0.):
    session = EmbodiedSession(Nature())
    for person in (1, 2):
        session.register(person, (2, 3), carrying_capacity_kg=100., body_source_ref="synthetic-body")
    session.nature.world.forage[2, 3] = stock
    session.bind_source("patch", "forage", (2, 3), Material("fixture", "unit", 1., "synthetic-mass"))
    session.attach_load_sense(1, receiver(noise=noise))
    control = IndividualControl(session)
    return session, control


def test_attended_load_changes_follow_actual_carried_material_while_work_continues():
    session, control = scene()
    first = FixtureChooser([CollectHere(4., "work"), FeelLoad(2., "attend"), None])
    second = FixtureChooser([Wait(1000., "remote-wait")])
    control.connect(1, first, collection_binding=CollectionBinding("patch", CollectionRate(1., "synthetic-rate")))
    control.connect(2, second)
    control.choose_all()
    control.advance_to(1.)
    control.request_decision(1, source_ref="fixture-attention-event")
    control.choose_all()
    assert control.advance_to(100.) == 3.
    control.choose_all()
    percept = [m for m in first.views[-1].messages if m.kind == "observation"]
    assert percept[0].content["reading"] == 2.  # average actual load 1 -> 3; not hidden current kg
    assert session.people[1].inventory == {"fixture": 3.}
    assert session.people[1].actions.clock.action.key == "collect"
    assert len(second.views) == 1 and second.views[0].messages == ()


def test_sensing_while_physically_idle_does_not_assign_rest_or_another_job():
    session, control = scene()
    first = FixtureChooser([FeelLoad(1., "attend"), None])
    control.connect(1, first)
    control.connect(2, FixtureChooser([Wait(1000., "remote-wait")]))
    control.choose_all()
    assert session.people[1].actions.clock.action is None
    assert control.advance_to(100.) == 1.
    control.choose_all()
    assert session.people[1].actions.clock.history == [] and session.people[1].inventory == {}
    with pytest.raises(DecisionPending):
        control.advance_to(2.)


def test_unseen_world_stock_does_not_become_a_load_percept():
    readings = []
    for stock in (1., 10000.):
        session, control = scene(stock=stock)
        first = FixtureChooser([FeelLoad(1., "attend"), None])
        control.connect(1, first)
        control.connect(2, FixtureChooser([Wait(1000., "remote-wait")]))
        control.choose_all()
        control.advance_to(1.)
        control.choose_all()
        readings.append(first.views[-1].messages)
    assert readings[0] == readings[1]


def test_cancel_is_a_private_intent_without_a_finished_signal_or_assigned_replacement():
    session, control = scene()
    control.connect(1, FixtureChooser([FeelLoad(2., "attend"), CancelLoadSensing("cancel")]))
    control.connect(2, FixtureChooser([Wait(1000., "remote-wait")]))
    control.choose_all()
    control.advance_to(.5)
    control.request_decision(1, source_ref="fixture-attention-change")
    control.choose_all()
    assert session.load_senses[1].pending is None
    assert not any(record.kind == "observation" for record in session.people[1].actions.experiences.records)
    with pytest.raises(DecisionPending):
        control.advance_to(1.)


def test_actual_sleep_interrupts_an_awake_window_and_wake_does_not_restart_it():
    from sleep_physiology import SleepHomeostat, adult_laboratory_reference
    session, control = scene()
    session.attach_sleep_process(1, SleepHomeostat(kinetics=adult_laboratory_reference(), initial_s=.2,
                                                  sleeping=False, now_seconds=0.))
    control.connect(1, FixtureChooser([FeelLoad(2., "attend")]))
    control.connect(2, FixtureChooser([Wait(1000., "remote-wait")]))
    control.choose_all()
    control.advance_to(.5)
    session.set_actual_sleep(1, True, source_ref="fixture-sleep")
    assert session.load_senses[1].pending is None and not session.load_senses[1].history[-1].completed
    control.advance_to(3.)
    session.set_actual_sleep(1, False, source_ref="fixture-wake")
    assert session.load_senses[1].pending is None
    assert not any(record.kind == "observation" for record in session.people[1].actions.experiences.records)


def test_private_receiver_ownership_includes_cross_component_random_streams():
    session, _ = scene()
    with pytest.raises(ValueError, match="ownership"):
        session.attach_load_sense(2, session.load_senses[1])
    another = receiver(2)
    another.rng = session.load_senses[1].rng
    with pytest.raises(ValueError, match="shared"):
        session.attach_load_sense(2, another)
    other_memory = memory(2)
    other_memory.rng = session.load_senses[1].rng
    with pytest.raises(ValueError, match="shared"):
        session.attach_memory_process(2, other_memory)


def test_individual_receivers_cannot_install_different_gravity_in_one_world():
    session, _ = scene()
    other = LoadSense(2, physics=LoadSignalPhysics(9., "synthetic-other-world", "software-test"),
                      profile=profile(), run_seed=9, now_seconds=0.)
    with pytest.raises(ValueError, match="gravity"):
        session.attach_load_sense(2, other)
    assert set(session.load_senses) == {1}


def test_external_observations_and_reports_cannot_forge_sensory_result_references():
    session, _ = scene()
    with pytest.raises(ValueError, match="namespace"):
        session.receive_observation(1, reference="sense:1:1", source_ref="fixture", source_at=0., content={})
    with pytest.raises(ValueError, match="namespace"):
        session.receive_report(1, speaker=2, reference="sense:1:1", communication_ref="fixture", spoken_at=0., content={})


def test_receiving_a_signal_does_not_automatically_encode_it_or_award_knowledge():
    session, control = scene()
    session.attach_memory_process(1, memory())
    control.connect(1, FixtureChooser([FeelLoad(1., "attend"), None]))
    control.connect(2, FixtureChooser([Wait(1000., "remote-wait")]))
    control.choose_all()
    control.advance_to(1.)
    control.choose_all()
    assert session.memory_processes[1].audit_state()["traces"] == []
    assert session.people[1].inventory == {} and session.people[1].actions.clock.history == []


def test_midnight_does_not_reset_the_window_or_create_an_extra_percept():
    session, control = scene(noise=.1)
    session.advance_to(86400.-.5)  # numerical setup, not an assigned day of rest
    first = FixtureChooser([FeelLoad(2., "attend"), None])
    control.connect(1, first)
    control.connect(2, FixtureChooser([Wait(1000., "remote-wait")]))
    control.choose_all()
    assert control.advance_to(100000.) == 86400.+1.5
    assert session.nature.day == 1 and len(session.load_senses[1].history) == 1
    control.choose_all()
    assert len([m for m in first.views[-1].messages if m.kind == "observation"]) == 1


def test_repeated_global_reads_cannot_create_another_window_or_private_controller_call():
    session, control = scene(noise=.1)
    first, second = FixtureChooser([FeelLoad(2., "attend")]), FixtureChooser([Wait(1000., "remote-wait")])
    control.connect(1, first)
    control.connect(2, second)
    control.choose_all()
    before = pickle.dumps(session.load_senses[1])
    for _ in range(5):
        control.view(1)
        control.choose_all()
    assert pickle.dumps(session.load_senses[1]) == before
    assert len(first.views) == len(second.views) == 1


def test_unconnected_receiver_does_not_fall_back_to_hidden_mass_or_start_other_work():
    session, control = scene()
    session.load_senses.clear()
    control.connect(1, FixtureChooser([Wait(1., "wait")]))
    control.connect(2, FixtureChooser([FeelLoad(1., "attend")]))
    with pytest.raises(SensationUnavailable, match="not connected"):
        control.choose_all()
    assert control.decisions == [] and all(p.actions.clock.action is None for p in session.people.values())


class LoadLearningFixture:
    """Explicit integration commands, NOT a production interpreter or chooser.

    In particular its retained before-state is not a working-memory model.
    Only the physical observations/learned estimate/encoded recall are tested.
    """
    def __init__(self):
        self.stage, self.views, self.before, self.after, self.finished = 0, [], None, None, None
        self.learning = PrivateTransitionLearner(1, profile=LearningProfile(.5, "synthetic-alpha", "software-test"))

    def choose(self, view):
        self.views.append(view)
        self.learning.receive(view)
        stage, self.stage = self.stage, self.stage+1
        if stage == 0:
            return FeelLoad(1., "before-sense")
        if stage == 1:
            message = next(m for m in view.messages if m.kind == "observation")
            self.before = PerceivedState.encode({"felt_load": message.content["reading"]}, evidence=(message.reference,))
            return CollectHere(2., "work")
        if stage == 2:
            self.finished = next(m.reference for m in view.messages if m.kind == "own-action-finished")
            return FeelLoad(1., "after-sense")
        if stage == 3:
            message = next(m for m in view.messages if m.kind == "observation")
            self.after = PerceivedState.encode({"felt_load": message.content["reading"]}, evidence=(message.reference,))
            self.learning.learn((PerceivedTransition("fixture-interpretation", self.before, self.finished, self.after, "fixture"),))
            return EncodeMemory(self.after, ("load",), "trace", "encode-sense")
        if stage == 4:
            return RecallMemory(("load",), "remember-sense")
        return None


def test_physical_sensation_can_feed_private_transition_learning_encoding_and_recall_with_checkpoint():
    session, control = scene(noise=.05)
    session.attach_memory_process(1, memory())
    first = LoadLearningFixture()
    control.connect(1, first, collection_binding=CollectionBinding("patch", CollectionRate(1., "synthetic-rate")))
    control.connect(2, FixtureChooser([Wait(1000., "remote-wait")]))
    control.choose_all()
    control.advance_to(.5)
    restored = pickle.loads(pickle.dumps(control))
    for branch in (control, restored):
        for _ in range(5):
            branch.advance_to(100.)
            branch.choose_all()
    assert control.decisions == restored.decisions and control.delivered == restored.delivered
    assert session.people[1].inventory == restored.session.people[1].inventory == {"fixture": 2.}
    assert session.load_senses[1].audit_state() == restored.session.load_senses[1].audit_state()
    assert session.memory_processes[1].audit_state() == restored.session.memory_processes[1].audit_state()
    prediction = first.learning.predict(first.before.features, "collect")
    assert prediction.outcomes[0].features == first.after.features and prediction.outcomes[0].probability == .5
    assert prediction == restored.controllers[1].learning.predict(first.before.features, "collect")
    recalled = [m.content for m in first.views[-1].messages if m.kind == "recollection"]
    assert recalled[0]["impression"] == first.after.features
    assert len(control.controllers[2].views) == 1 and control.controllers[2].views[0].messages == ()
