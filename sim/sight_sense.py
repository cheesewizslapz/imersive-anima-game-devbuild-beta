"""Looking around: a selected window that reports what is in view, not the world's truth.

Built by Claude (Oct 20, 2026) for mind-loop v1. Same pattern as the other
senses: an explicit attended window with elapsed time; the completion message
is a private observation. What it reports per visible thing: its kind (the
material's name), bearing relative to the person's heading, distance, and a
ROUGH amount word. It never reports the exact stock, hidden contents, or
anything outside range.

Evidence boundary. Range, the amount buckets and the absence of noise are
ASSUMPTIONS (open flat ground, daylight, no vegetation screening). Line of
sight over terrain is available in `terrain_sight.py` and is not used on the
flat scene; wiring it in is a later step. No recognition learning: a person
sees "wild-blueberries" by name because the scene supplies the name; that is a
stand-in for recognition the person would otherwise have to learn.
"""
import copy
from dataclasses import dataclass
import math

from action_execution import elapsed_deadline
from personal_experience import _encode, _reference, _time


class SightUnavailable(RuntimeError):
    pass


class SightBusy(RuntimeError):
    pass


@dataclass(frozen=True)
class SightProfile:
    range_m: float
    few_below_kg: float      # 'few' when the visible amount is below this, else 'many'
    source_ref: str
    applicability: str

    def __post_init__(self):
        for name in ('range_m', 'few_below_kg'):
            value = float(getattr(self, name))
            if not math.isfinite(value) or value <= 0:
                raise ValueError('Sight needs a positive finite range and bucket')
            object.__setattr__(self, name, value)
        _reference(self.source_ref)
        _reference(self.applicability)

    def amount_word(self, kg):
        if kg is None:
            return 'one'          # a single countable thing (another person), never a stock
        if kg <= 0:
            return 'none'
        return 'few' if kg < self.few_below_kg else 'many'


@dataclass
class PendingSight:
    request_ref: str
    started_at: float
    ready_at: float


@dataclass(frozen=True)
class SightEvent:
    request_ref: str
    started_at: float
    end_at: float
    completed: bool
    content_json: str

    @property
    def content(self):
        import json
        return json.loads(self.content_json)


def visible_things(profile, pose, things):
    """Pure geometry: which (kind, x, z, kg, place) entries are in range, as the person would report them (no `place`).
    kg None marks a countable single thing such as another person (amount 'one')."""
    x0, z0, heading = pose
    seen = []
    for kind, x, z, kg, place in things:
        dx, dz = x - x0, z - z0
        distance = math.hypot(dx, dz)
        if distance > profile.range_m:
            continue
        bearing = (math.atan2(dz, dx) - heading + math.pi) % math.tau - math.pi   # relative, in (-pi, pi]
        # No world coordinates leave here: a person reports bearing and distance
        # from where it stands, never the map's cell (that would be world truth).
        seen.append(dict(kind=kind, bearing_radians=bearing, distance_m=distance,
                         amount=profile.amount_word(kg)))
    seen.sort(key=lambda s: s['distance_m'])
    return seen


class SightSense:
    def __init__(self, person, *, profile, now_seconds):
        if type(person) is not int or type(profile) is not SightProfile:
            raise ValueError('Supply a private owner and an explicit sight profile')
        self.person, self.profile, self.now_seconds = person, profile, _time(now_seconds)
        self.pending, self.history, self._requests = None, [], set()

    def check_sample(self, *, duration_seconds, request_ref):
        _reference(request_ref)
        if self.pending is not None:
            raise SightBusy('Finish or explicitly cancel this look first')
        if request_ref in self._requests:
            raise ValueError('A new look needs a new request reference')
        duration = float(duration_seconds)
        if not math.isfinite(duration) or duration <= 0:
            raise ValueError('Supply a positive look window')
        return PendingSight(request_ref, self.now_seconds, elapsed_deadline(self.now_seconds, duration))

    def request_sample(self, **kwargs):
        self.pending = self.check_sample(**kwargs)
        self._requests.add(self.pending.request_ref)
        return self.pending

    def check_interval(self, end_seconds):
        end = _time(end_seconds)
        if end < self.now_seconds:
            raise ValueError('Sight time cannot move backwards')
        if self.pending is not None and end > self.pending.ready_at:
            raise ValueError("Stop at the look's actual event boundary")
        return end

    def _event(self, end, seen):
        pending = self.pending
        return SightEvent(pending.request_ref, pending.started_at, end, True,
                          _encode({'sensation': 'sight', 'seen': seen, 'request_ref': pending.request_ref}))

    def preview_completion(self, end_seconds, seen):
        end = self.check_interval(end_seconds)
        if self.pending is None or end < self.pending.ready_at:
            return None
        return self._event(end, seen)

    def advance_to(self, end_seconds, seen):
        end = self.check_interval(end_seconds)
        pending = self.pending
        self.now_seconds = end
        if pending is None or end < pending.ready_at:
            return None
        event = self._event(end, seen)
        self.history.append(event)
        self.pending = None
        return event

    def cancel(self, *, source_ref):
        _reference(source_ref)
        if self.pending is None:
            raise SightBusy('There is no look to cancel')
        pending, self.pending = self.pending, None
        event = SightEvent(pending.request_ref, pending.started_at, self.now_seconds, False,
                           _encode({'interrupted_by': source_ref}))
        self.history.append(event)
        return event

    def audit_state(self):
        return dict(pending=None if self.pending is None else self.pending.request_ref, events=len(self.history))
