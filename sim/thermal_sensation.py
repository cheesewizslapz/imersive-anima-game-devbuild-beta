"""Selected local thermal-sensation prediction and typed private impressions.

Actual own body heat supplies the conditional human response model. This is
not comfort, pleasantness, affect, a neural circuit or a production chooser.
The selected elapsed operation samples its completion endpoint; its explicit
duration is not a fitted human latency, questionnaire schedule or work quota.
"""
from dataclasses import asdict, dataclass, fields
import json
import math

from action_execution import elapsed_deadline
from personal_experience import _encode, _reference, _time
from thermal_response import SkinMeanBasis, ThermalResponseInput, ThermalResponseProfile
from working_memory import WorkingRepresentation


class ThermalSenseUnavailable(RuntimeError):
    pass


_SPACE_PREFIX = 'local-thermal-prediction-v1:'
_IMPRESSION = 'local-thermal-impression-v1'


def thermal_representation_space(site):
    """Numerical coordinate declaration, not learned anatomy or physical C."""
    return _SPACE_PREFIX + _reference(site)


def _signature(value):
    return tuple(getattr(value, field.name) for field in fields(value))


def _prediction(value):
    try:
        valid = type(value) in (int, float) and math.isfinite(value)
    except OverflowError:
        valid = False
    if not valid:
        raise ValueError('A finite raw thermal prediction coordinate is required')
    return value  # never clip a current prediction or a recalled reconstruction


@dataclass(frozen=True)
class PendingThermalSense:
    request_ref: str
    started_at: float
    ready_at: float


@dataclass(frozen=True)
class ThermalSenseEvent:
    request_ref: str
    started_at: float
    end_at: float
    completed: bool
    content_json: str

    @property
    def content(self):
        return json.loads(self.content_json)


class ThermalSense:
    """One person's separately owned, opt-in local thermal response process.

    Body truth remains backend-only. A completed selected operation supplies
    only site and raw sensation prediction, never C, heat, a comfort label or
    an instruction. A declared mean basis is checked structurally; naming it
    does not establish human calibration or the original experimental basis.
    """
    def __init__(self, person, *, profile, mean_skin_basis, now_seconds):
        if type(person) is not int or type(profile) is not ThermalResponseProfile:
            raise ValueError('An individual and explicit conditional thermal response profile are required')
        if type(mean_skin_basis) is not SkinMeanBasis:
            raise ValueError('Supply the actual explicit mean-skin measurement basis')
        if profile.measurement_basis_ref != mean_skin_basis.reference:
            raise ValueError('Thermal response and actual mean-skin measurement basis must agree')
        self.person, self.profile, self.mean_skin_basis = person, profile, mean_skin_basis
        self._original_person = person
        self.now_seconds = _time(now_seconds)
        self._original_profile, self._original_basis = profile, mean_skin_basis
        self._profile_signature, self._basis_signature = _signature(profile), _signature(mean_skin_basis)
        self.pending, self.history, self._requests = None, [], set()

    @property
    def mean_skin_weights(self):
        return self.mean_skin_basis.weights

    def _check_configuration(self):
        if (type(self.person) is not int or self.person != self._original_person
                or self.profile is not self._original_profile or self.mean_skin_basis is not self._original_basis
                or _signature(self.profile) != self._profile_signature
                or _signature(self.mean_skin_basis) != self._basis_signature):
            raise ThermalSenseUnavailable('Thermal owner, model or measurement basis changed outside a represented process')

    def check_sample(self, *, duration_seconds, request_ref):
        self._check_configuration()
        _reference(request_ref)
        if self.pending is not None:
            raise ThermalSenseUnavailable('Finish or explicitly cancel the pending thermal operation')
        if request_ref in self._requests:
            raise ValueError('Each selected thermal operation needs a new request reference')
        duration = _time(duration_seconds)
        if duration <= 0:
            raise ValueError('The selected thermal operation needs an explicit positive elapsed duration')
        return elapsed_deadline(self.now_seconds, duration)

    def request_sample(self, *, duration_seconds, request_ref):
        ready = self.check_sample(duration_seconds=duration_seconds, request_ref=request_ref)
        self.pending = PendingThermalSense(request_ref, self.now_seconds, ready)
        self._requests.add(request_ref)
        return self.pending

    def check_interval(self, end_seconds):
        self._check_configuration()
        end = _time(end_seconds)
        if end < self.now_seconds:
            raise ValueError('Thermal reception time cannot move backwards')
        if self.pending is not None and end > self.pending.ready_at:
            raise ValueError('Stop at the selected thermal completion boundary')
        return end

    def check_physical_snapshot(self, snapshot, *, at_seconds=None):
        """Pure backend validation; no personal input is produced by a query."""
        from thermal_body import ThermalStateSnapshot
        self._check_configuration()
        at = self.now_seconds if at_seconds is None else _time(at_seconds)
        if (type(snapshot) is not ThermalStateSnapshot or snapshot.person != self.person
                or snapshot.site != self.profile.site or snapshot.at_seconds != at
                or snapshot.measurement_basis_ref != self.mean_skin_basis.reference):
            raise ValueError('Thermal reception requires this body/site/time and actual declared measurement basis')
        _time(snapshot.at_seconds)
        if type(snapshot.person) is not int:
            raise ValueError('The body snapshot needs a plain individual identity')
        if _prediction(snapshot.core_celsius) <= -273.15:
            raise ValueError('Actual core temperature must be above absolute zero')
        return ThermalResponseInput(snapshot.site, snapshot.local_skin_celsius,
            snapshot.mean_skin_celsius, snapshot.skin_rate_celsius_per_second,
            snapshot.core_rate_celsius_per_second, snapshot.measurement_basis_ref)

    def preview_completion(self, end_seconds, physical_snapshot=None):
        """Pure endpoint plan, not an early delivered sensation or attention."""
        end = self.check_interval(end_seconds)
        inputs = (self.check_physical_snapshot(physical_snapshot, at_seconds=end)
                  if physical_snapshot is not None else None)
        pending = self.pending
        if pending is None or end < pending.ready_at:
            return None
        if inputs is None:
            raise ThermalSenseUnavailable('A completed thermal operation needs its actual endpoint body snapshot')
        prediction = _prediction(self.profile.predict(inputs))
        return ThermalSenseEvent(pending.request_ref, pending.started_at, end, True,
            _encode(dict(sensation='local-thermal', site=self.profile.site,
                         prediction=prediction, request_ref=pending.request_ref)))

    def advance_to(self, end_seconds, physical_snapshot=None):
        event = self.preview_completion(end_seconds, physical_snapshot)
        self.now_seconds = _time(end_seconds)
        if event is not None:
            self.history.append(event)
            self.pending = None
        return event

    def cancel(self, *, source_ref):
        self._check_configuration()
        _reference(source_ref)
        if self.pending is None:
            raise ThermalSenseUnavailable('There is no selected thermal operation to interrupt')
        pending = self.pending
        event = ThermalSenseEvent(pending.request_ref, pending.started_at, self.now_seconds,
                                  False, _encode(dict(interrupted_by=source_ref)))
        self.history.append(event)
        self.pending = None
        return event

    def audit_state(self):
        """Backend diagnostic only, never a mental history/readout channel."""
        self._check_configuration()
        return dict(person=self.person, now_seconds=self.now_seconds,
            profile=asdict(self.profile), mean_skin_basis=asdict(self.mean_skin_basis),
            pending=None if self.pending is None else asdict(self.pending),
            completed_operations=sum(event.completed for event in self.history),
            endpoint_prediction_not_comfort_reward_or_choice=True,
            selected_duration_not_a_fitted_human_latency=True)


def _messages(view):
    from individual_control import MindView
    if type(view) is not MindView:
        raise ValueError('A copied current private view is required')
    result = {message.reference: message for message in view.messages}
    if len(result) != len(view.messages):
        raise ValueError('A current private view cannot repeat evidence references')
    return result


def thermal_representation(view, reference, *, site):
    """Known-source current prediction coordinate; not general interpretation."""
    message = _messages(view).get(reference)
    if message is None or message.kind != 'observation':
        raise ValueError('A current received thermal observation is required')
    content = message.content
    if (type(content) is not dict or set(content) != {'sensation', 'site', 'prediction', 'request_ref'}
            or content['sensation'] != 'local-thermal' or content['site'] != site):
        raise ValueError('A compatible local thermal-sensation site/coordinate is required')
    _reference(content['request_ref'])
    return WorkingRepresentation((_prediction(content['prediction']),), (reference,),
                                 thermal_representation_space(site))


def thermal_working_recollection(message, *, site):
    """Only an actual compatible working reconstruction; absence is not zero."""
    from individual_control import MindMessage
    if type(message) is not MindMessage or message.kind != 'recollection':
        raise ValueError('A current private working recollection is required')
    content = message.content
    space = thermal_representation_space(site)
    if (type(content) is not dict or
            set(content) != {'working_representation', 'request_ref', 'representation_space'}
            or content['representation_space'] != space):
        raise ValueError('A compatible explicitly declared local thermal site/coordinate is required')
    _reference(content['request_ref'])
    values = content['working_representation']
    if values is None:
        return None
    if type(values) is not list or len(values) != 1:
        raise ValueError('A scalar reconstructed local thermal coordinate is required')
    return WorkingRepresentation((_prediction(values[0]),), (message.reference,), space)


def _impression(site, prediction):
    return {_IMPRESSION: dict(site=_reference(site), prediction=_prediction(prediction))}


def thermal_state_from_current(view, reference, *, site):
    """Prepare selected encoding from received or reconstructed current input.

    Recollection remains recollection in its evidence. It is not converted
    into a new bodily encounter or corrected with hidden physical state.
    This prepares an interpretation; it performs no encoding or choice.
    """
    from experienced_learning import PerceivedState
    message = _messages(view).get(reference)
    if message is None:
        raise ValueError('Encoding interpretation needs an actual current input')
    if message.kind == 'observation':
        representation = thermal_representation(view, reference, site=site)
    else:
        representation = thermal_working_recollection(message, site=site)
        if representation is None:
            raise ValueError('Failed thermal recall supplies no impression, not zero')
    return PerceivedState.encode(_impression(site, representation.values[0]), evidence=(reference,))


def thermal_sequence_from_current(view, *, remembered_before, completed_attempt,
                                  observed_after, site, interpretation_ref):
    """Reconstructed before -> own attempt -> received thermal prediction.

    This represents an interpreted subjective sequence, not physical causation,
    pleasantness, a value estimate, a recipe, skill or an action instruction.
    """
    from remembered_outcomes import SequenceImpression
    messages = _messages(view)
    refs = (remembered_before, completed_attempt, observed_after)
    if len(set(refs)) != 3 or any(ref not in messages for ref in refs):
        raise ValueError('Three distinct current private inputs are required')
    before = thermal_working_recollection(messages[remembered_before], site=site)
    if before is None:
        raise ValueError('Failed thermal recall supplies no before impression')
    completion = messages[completed_attempt]
    feedback = completion.content
    if (completion.kind != 'own-action-finished' or type(feedback) is not dict
            or set(feedback) != {'action', 'choice_ref'}):
        raise ValueError('Personally received feedback about an own completed attempt is required')
    _reference(feedback['action'])
    _reference(feedback['choice_ref'])
    if tuple(messages).index(completed_attempt) >= tuple(messages).index(observed_after):
        raise ValueError('Own completion must precede the received after observation')
    after = thermal_representation(view, observed_after, site=site)
    return SequenceImpression.encode(before=_impression(site, before.values[0]),
        attempt=feedback['action'], after=_impression(site, after.values[0]),
        interpretation_ref=interpretation_ref).as_state(evidence=refs)
