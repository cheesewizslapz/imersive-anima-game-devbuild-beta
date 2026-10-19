"""Typed thermal reception/memory; profiles and commands are explicit fixtures."""
from dataclasses import replace
from fractions import Fraction
import pickle

import pytest

from action_execution import ElapsedClockUnavailable
from individual_control import MindMessage, MindView
from personal_context import load_context_inputs
from personal_experience import _encode
from remembered_outcomes import CurrentRecalledOutcomes
from test_cued_memory import memory
from thermal_body import ThermalStateSnapshot
from thermal_response import SkinMeanBasis, ThermalResponseInput, ThermalResponseProfile
from thermal_sensation import (ThermalSense, ThermalSenseUnavailable,
    thermal_representation, thermal_representation_space, thermal_sequence_from_current,
    thermal_state_from_current, thermal_working_recollection)
from working_memory import (AssociativeWorkingStore, LOAD_SIGNAL_SPACE, WorkingStoreProfile,
                            load_representation, load_working_recollection)


SITE = 'left-hand-dorsum'
OTHER_SITE = 'right-hand-dorsum'
BASIS = 'synthetic-explicit-measurement-basis'


def basis():
    return SkinMeanBasis(BASIS, ((SITE, Fraction(1, 2)), ('trunk', Fraction(1, 2))),
                         'software-fixture', 'Explicit synthetic weighting; not Zhang original protocol')


def profile():
    return ThermalResponseProfile(SITE, 33., 33., 1., 1., 1., 1., 5., 5., 0.,
        'software-fixture', 'Synthetic coefficient/neutral values, not a human calibration', BASIS)


def sense(person=1, now=0.):
    return ThermalSense(person, profile=profile(), mean_skin_basis=basis(), now_seconds=now)


def snapshot(at=1., *, person=1, site=SITE, local=32., mean=33., skin_rate=-.1):
    return ThermalStateSnapshot(person, at, site, local, mean, 37., skin_rate, 0., BASIS)


def view(prediction=1.5, *, site=SITE, person=1, reference='thermal-now'):
    return MindView(person, (MindMessage(reference, 'observation', _encode(dict(
        sensation='local-thermal', site=site, prediction=prediction, request_ref='selected-sample'))),), None, False)


def recalled(value=1., *, space=None, kind='recollection', reference='thermal-reconstruction'):
    payload = dict(working_representation=None if value is None else [value], request_ref='selected-retrieval')
    if space is not None:
        payload['representation_space'] = space
    return MindMessage(reference, kind, _encode(payload))


def store(space):
    return AssociativeWorkingStore(1, profile=WorkingStoreProfile(2, 1, 1., 1., 1.,
        'software-fixture', 'Synthetic working-memory fixture', representation_space=space), now_seconds=0.)


def test_selected_elapsed_endpoint_only_prediction_no_physical_truth_or_automatic_choice():
    model = sense()
    before = pickle.dumps(model)
    assert model.check_sample(duration_seconds=1., request_ref='selected') == 1.
    assert pickle.dumps(model) == before
    pending = model.request_sample(duration_seconds=1., request_ref='selected')
    assert model.advance_to(.5, snapshot(.5, local=40.)) is None
    assert model.history == [] and model.pending is pending
    endpoint = snapshot()
    event = model.advance_to(1., endpoint)
    assert event.completed
    assert event.content == dict(sensation='local-thermal', site=SITE,
        prediction=profile().predict(ThermalResponseInput(SITE, 32., 33., -.1, 0., BASIS)), request_ref='selected')
    assert not set(event.content) & {'celsius', 'local_skin_celsius', 'core_celsius', 'heat',
                                     'comfort', 'pleasantness', 'reward', 'action', 'source_ref'}
    assert model.pending is None and len(model.history) == 1
    event.content['prediction'] = 900.
    assert model.history[-1].content['prediction'] != 900.


def test_idle_clock_has_no_automatic_attention_or_sensation():
    model = sense()
    assert model.advance_to(5.) is None
    assert model.pending is None and model.history == [] and model.now_seconds == 5.


def test_preview_observer_partition_and_checkpoint_do_not_change_the_result_or_produce_early_input():
    model = sense()
    model.request_sample(duration_seconds=1., request_ref='selected')
    restored = pickle.loads(pickle.dumps(model))
    before = pickle.dumps(model)
    for _ in range(5):
        assert model.preview_completion(.5, snapshot(.5)) is None
        preview = model.preview_completion(1., snapshot())
        assert preview.completed
        model.audit_state()
        assert model.history == []
    assert pickle.dumps(model) == before
    model.advance_to(.25, snapshot(.25, local=35.))
    model.advance_to(.75, snapshot(.75, local=30.))
    assert model.advance_to(1., snapshot()) == preview == restored.advance_to(1., snapshot())
    assert model.audit_state() == restored.audit_state()


@pytest.mark.parametrize('changed', [dict(person=2), dict(at_seconds=.5), dict(site=OTHER_SITE),
    dict(measurement_basis_ref='different-basis'), dict(local_skin_celsius=float('nan')),
    dict(core_celsius=float('nan')), dict(skin_rate_celsius_per_second=True)])
def test_wrong_or_invalid_endpoint_cannot_partly_commit_sensation(changed):
    model = sense()
    model.request_sample(duration_seconds=1., request_ref='selected')
    invalid = replace(snapshot(), **changed)
    before = pickle.dumps(model)
    with pytest.raises(ValueError):
        model.advance_to(1., invalid)
    assert pickle.dumps(model) == before


def test_physical_validation_also_applies_before_a_pending_operation():
    model = sense()
    before = pickle.dumps(model)
    assert model.check_physical_snapshot(snapshot(0.)).site == SITE
    with pytest.raises(ValueError):
        model.check_physical_snapshot(snapshot())
    with pytest.raises(ValueError):
        model.preview_completion(.5, snapshot(.5, person=2))
    assert pickle.dumps(model) == before


def test_missing_endpoint_and_overshoot_fail_without_time_or_pending_changes():
    model = sense()
    model.request_sample(duration_seconds=1., request_ref='selected')
    before = pickle.dumps(model)
    with pytest.raises(ThermalSenseUnavailable):
        model.advance_to(1.)
    with pytest.raises(ValueError):
        model.advance_to(2., snapshot(2.))
    assert pickle.dumps(model) == before


@pytest.mark.parametrize('duration', [True, 0., -1., float('nan'), float('inf')])
def test_duration_is_explicit_positive_representable_not_a_default_biological_delay(duration):
    model = sense()
    before = pickle.dumps(model)
    with pytest.raises((ValueError, ElapsedClockUnavailable)):
        model.request_sample(duration_seconds=duration, request_ref='selected')
    assert pickle.dumps(model) == before
    distant = sense(now=1.e20)
    with pytest.raises(ElapsedClockUnavailable):
        distant.request_sample(duration_seconds=1., request_ref='unresolvable')


def test_busy_cancel_does_not_complete_supply_a_sensation_or_restart():
    model = sense()
    model.request_sample(duration_seconds=2., request_ref='selected')
    before = pickle.dumps(model)
    with pytest.raises(ThermalSenseUnavailable):
        model.request_sample(duration_seconds=1., request_ref='different')
    assert pickle.dumps(model) == before
    model.advance_to(1., snapshot())
    event = model.cancel(source_ref='actual-sleep-or-chosen-interruption')
    assert not event.completed and 'prediction' not in event.content
    assert model.advance_to(3., snapshot(3.)) is None and model.pending is None
    with pytest.raises(ValueError, match='new request'):
        model.request_sample(duration_seconds=1., request_ref='selected')


def test_basis_and_profile_cannot_be_silently_replaced_or_relabelled():
    with pytest.raises(ValueError, match='basis'):
        ThermalSense(1, profile=profile(), mean_skin_basis=replace(basis(), reference='other'), now_seconds=0.)
    for field, replacement in [('profile', replace(profile(), c1_cold=2.)),
                               ('mean_skin_basis', replace(basis(), source_ref='another-source'))]:
        model = sense()
        setattr(model, field, replacement)
        before = pickle.dumps(model)
        with pytest.raises(ThermalSenseUnavailable):
            model.check_interval(1.)
        assert pickle.dumps(model) == before


def test_changing_the_person_cannot_transfer_private_thermal_history_to_another_body():
    model = sense()
    model.request_sample(duration_seconds=1., request_ref='selected')
    model.advance_to(1., snapshot())
    model.person = 2
    before = pickle.dumps(model)
    with pytest.raises(ThermalSenseUnavailable):
        model.check_physical_snapshot(snapshot(person=2))
    with pytest.raises(ThermalSenseUnavailable):
        model.request_sample(duration_seconds=1., request_ref='different-person')
    assert pickle.dumps(model) == before


def test_raw_dynamic_prediction_and_recalled_coordinate_are_not_clipped_into_truth():
    model = sense()
    model.request_sample(duration_seconds=1., request_ref='selected')
    event = model.advance_to(1., snapshot(local=33., skin_rate=2.))
    assert event.content['prediction'] == 10. and event.content['prediction'] > 4.
    representation = thermal_representation(view(event.content['prediction']), 'thermal-now', site=SITE)
    assert representation.values == (10.,)
    reconstruction = thermal_working_recollection(recalled(-15., space=thermal_representation_space(SITE)), site=SITE)
    assert reconstruction.values == (-15.,)


def test_selected_working_binding_reconstructs_current_thermal_coordinate_without_original_lookup():
    current = view(2.)
    representation = thermal_representation(current, 'thermal-now', site=SITE)
    model = store(thermal_representation_space(SITE))
    model.request_binding(current, representation=representation, context=(1., 0.),
                          duration_seconds=1., request_ref='selected-binding')
    model.advance_to(1.)
    model.request_retrieval(context=(1., 0.), request_ref='selected-retrieval')
    event = model.advance_to(2.)
    message = MindMessage('actual-reconstruction', 'recollection', event.content_json)
    reconstruction = thermal_working_recollection(message, site=SITE)
    assert reconstruction.values[0] != 2. and 0. < reconstruction.values[0] < 2.
    assert reconstruction.representation_space == representation.representation_space
    state = thermal_state_from_current(MindView(1, (message,), None, False), message.reference, site=SITE)
    assert state.features['local-thermal-impression-v1']['prediction'] == reconstruction.values[0]


@pytest.mark.parametrize('space', [None, LOAD_SIGNAL_SPACE, thermal_representation_space(OTHER_SITE)])
def test_generic_load_or_another_site_reconstruction_is_not_a_thermal_coordinate(space):
    message = recalled(1., space=space)
    with pytest.raises(ValueError):
        thermal_working_recollection(message, site=SITE)
    with pytest.raises(ValueError):
        thermal_state_from_current(MindView(1, (message,), None, False), message.reference, site=SITE)


def test_thermal_coordinates_are_not_load_current_context_or_generic_store_contents():
    current = view(2.)
    representation = thermal_representation(current, 'thermal-now', site=SITE)
    with pytest.raises(ValueError):
        load_representation(current, 'thermal-now')
    with pytest.raises(ValueError):
        load_working_recollection(recalled(1., space=thermal_representation_space(SITE)))
    assert load_context_inputs(current) == ()
    for space in (None, LOAD_SIGNAL_SPACE, thermal_representation_space(OTHER_SITE)):
        model = store(space)
        before = pickle.dumps(model)
        with pytest.raises(ValueError, match='space'):
            model.request_binding(current, representation=representation, context=(1., 0.),
                                  duration_seconds=1., request_ref='wrong-space')
        assert pickle.dumps(model) == before


def test_current_and_recalled_impressions_remain_distinct_and_failed_recall_is_not_zero():
    message = recalled(20., space=thermal_representation_space(SITE))
    recalled_view = MindView(1, (message,), None, False)
    with pytest.raises(ValueError, match='observation'):
        thermal_representation(recalled_view, message.reference, site=SITE)
    assert load_context_inputs(recalled_view) == ()
    failed = recalled(None, space=thermal_representation_space(SITE))
    assert thermal_working_recollection(failed, site=SITE) is None
    with pytest.raises(ValueError, match='Failed'):
        thermal_state_from_current(MindView(1, (failed,), None, False), failed.reference, site=SITE)


def test_subjective_thermal_sequence_uses_actual_reconstruction_and_recall_stays_unranked():
    before = recalled(20., space=thermal_representation_space(SITE))
    completion = MindMessage('own-finished', 'own-action-finished', _encode(dict(action='walk', choice_ref='own-chosen-attempt')))
    after = view(-2.).messages[0]
    current = MindView(1, (completion, after, before), None, False)
    state = thermal_sequence_from_current(current, remembered_before=before.reference,
        completed_attempt=completion.reference, observed_after=after.reference, site=SITE,
        interpretation_ref='explicit-subjective-interpretation')
    model = memory()
    model.receive(current)
    model.request_encode(state=state, cue_tokens=('thermal-experience',), trace_key='own-sequence', request_ref='encoding')
    model.advance_to(1.)
    model.request_recall(cue_tokens=('thermal-experience',), request_ref='actual-recall')
    event = model.advance_to(model.pending.ready_at)
    message = MindMessage('actual-episodic-recall', 'recollection', event.encoded_content)
    recall_view = MindView(1, (message,), None, False)
    alternatives = CurrentRecalledOutcomes(recall_view)
    assert len(alternatives.outcomes) == 1
    sequence = alternatives.outcomes[0].impression
    assert sequence.before == {'local-thermal-impression-v1': {'site': SITE, 'prediction': 20.}}
    assert sequence.after == {'local-thermal-impression-v1': {'site': SITE, 'prediction': -2.}}
    assert alternatives.outcomes[0].source_kind == 'recollection'
    assert not hasattr(alternatives.outcomes[0], 'reward')
    assert load_context_inputs(recall_view) == ()


def test_sequence_rejects_report_replaced_before_current_after_order_or_foreign_site():
    before = recalled(1., space=thermal_representation_space(SITE))
    completion = MindMessage('own-finished', 'own-action-finished', _encode(dict(action='walk', choice_ref='selected')))
    after = view(-2.).messages[0]
    for messages in ((after, completion, before),
                     (completion, after, replace(before, kind='report')),
                     (completion, view(-2., site=OTHER_SITE).messages[0], before),
                     (completion, after)):
        with pytest.raises(ValueError):
            thermal_sequence_from_current(MindView(1, messages, None, False),
                remembered_before=before.reference, completed_attempt=completion.reference,
                observed_after=after.reference, site=SITE, interpretation_ref='explicit')
