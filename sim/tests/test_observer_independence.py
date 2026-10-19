"""Observer calls must not change simulated state or random stream positions.

Legacy people are used diagnostically here; equivalence does not approve
their choice policies. Camera controls run in exported HTML, not this engine.
"""
from collections import deque
import copy
import hashlib

import numpy as np

from sim import Sim
from test_sim import _quiet_map


def state_digest(sim):
    """Capture the object graph including RNG buffers; exclude only viewer output/settings."""
    seen = {}
    keep_alive = []  # RNG state dictionaries are temporary; prevent Python id reuse while walking.
    def value(obj, path=()):
        if obj is None or isinstance(obj, (str, bytes, int, bool)):
            return obj
        if isinstance(obj, (float, np.floating)):
            return float(obj).hex()
        if isinstance(obj, np.integer):
            return int(obj)
        if isinstance(obj, np.bool_):
            return bool(obj)
        if isinstance(obj, np.ndarray):
            return ("array", obj.dtype.str, obj.shape, hashlib.sha256(obj.tobytes()).hexdigest())
        if isinstance(obj, np.random.Generator):
            return value(obj.bit_generator.state, path)
        ident = id(obj)
        if ident in seen:
            return ("ref", seen[ident])
        seen[ident] = len(seen)
        keep_alive.append(obj)
        if isinstance(obj, dict):
            return tuple((value(k), value(v, path + (k,))) for k, v in sorted(obj.items(), key=lambda kv: repr(kv[0]))
                         if not (path == ("cfg",) and k in ("frame_every", "herd_bins")))
        if isinstance(obj, (list, tuple, deque)):
            return tuple(value(v, path) for v in obj)
        if isinstance(obj, (set, frozenset)):
            return tuple(value(v, path) for v in sorted(obj, key=repr))
        attrs = dict(getattr(obj, "__dict__", {}))
        for cls in type(obj).__mro__:
            slots = getattr(cls, "__slots__", ())
            if isinstance(slots, str):
                slots = (slots,)
            for slot in slots:
                if slot not in ("__dict__", "__weakref__") and hasattr(obj, slot):
                    attrs[slot] = getattr(obj, slot)
        if not attrs:
            raise TypeError(f"Uncovered state type: {type(obj)} at {path}")
        return (type(obj).__name__, tuple((k, value(v, path + (k,))) for k, v in sorted(attrs.items())
                                         if not (obj is sim and k in ("frames", "herd_frames"))))
    return hashlib.sha256(repr(value(sim)).encode()).hexdigest()


def test_viewer_record_and_person_inspection_do_not_mutate_simulation():
    sim = Sim(seed=9, world=_quiet_map(9), mode="legacy-diagnostic")
    for _ in range(10):
        sim.step()
    before = state_digest(sim)
    assert state_digest(sim) == before  # the inspection tool itself must be repeatable
    sim.snapshot_people(per_band=1)
    sim.snapshot_people(per_band=100)
    sim._record()
    sim.herds.picture(bins=5)
    sim.herds.picture(bins=80)
    assert state_digest(sim) == before


def test_frame_frequency_and_inspection_do_not_change_subsequent_history():
    regular = Sim(seed=9, world=_quiet_map(9), mode="legacy-diagnostic")
    inspected = copy.deepcopy(regular)
    inspected.cfg.update(frame_every=1, herd_bins=5)
    assert state_digest(regular) == state_digest(inspected)
    for _ in range(30):
        regular.step()
        inspected.snapshot_people(per_band=100)
        inspected.step()
        inspected.snapshot_people(per_band=1)
    assert len(inspected.frames) > len(regular.frames)
    assert state_digest(regular) == state_digest(inspected)
