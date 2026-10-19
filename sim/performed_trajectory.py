"""Staged immutable performed-path math, not an attached simulation process.

Only explicit physical transitions append epochs. Pure solver/observer
queries do not commit time or create a movement/attention/decision event.
Root integration must still bind this history to the original actor and
drive commits from actual ActionExecution transitions. Metadata is not an
authentication system or a guarantee against arbitrary Python mutation.

Time arithmetic uses exact Fractions of represented values. Pose uses the
existing Motion.pose(float(exact performed total)) contract. Its pinned
nearest-float completion endpoint has an explicit quantization residual;
requested action work and absolute timestamp difference are not identical
exact-real quantities. An early rounded endpoint may have a pose jump;
its size depends on the explicit timestamp quantization and motor law,
and is not guaranteed negligible at an arbitrarily coarse absolute clock.
no tolerance, minimum movement or hidden trajectory smoothing is supplied.
"""
from dataclasses import dataclass, replace
from fractions import Fraction
import math

from ground_motion import Motion, MotorProfile


class TrajectoryUnavailable(RuntimeError):
    pass


def _ref(value):
    if type(value) is not str or not value.strip():
        raise ValueError("Explicit transition/source/applicability references are required")
    return value


def _exact(value):
    if type(value) not in (int, float, str, Fraction):
        raise ValueError("Supply a finite represented scalar, not a callback or mutable object")
    try:
        result = Fraction(value)
        if not math.isfinite(float(result)):
            raise ValueError("Trajectory values must have finite numerical scope")
        return result
    except (ValueError, ZeroDivisionError, OverflowError) as exc:
        raise ValueError("Trajectory values must be finite represented rational scalars") from exc


def _time(value, *, physical=False):
    result = _exact(value)
    if result < 0:
        raise ValueError("Physical time cannot be negative")
    if physical and Fraction(float(result)) != result:
        raise TrajectoryUnavailable("An actual epoch/horizon needs a represented session timestamp; solver queries may use exact relative time")
    return result


def _float(value):
    result = float(_exact(value))
    if not math.isfinite(result):
        raise ValueError("Pose must be finite")
    return result


@dataclass(frozen=True)
class Pose:
    x_m: float
    z_m: float
    heading_radians: float

    def __post_init__(self):
        for name in ("x_m", "z_m", "heading_radians"):
            object.__setattr__(self, name, _float(getattr(self, name)))
        if not 0 <= self.heading_radians < math.tau:
            raise ValueError("The actual normalized motor heading is required")


def _motion_copy(value):
    if type(value) is not Motion or type(value.profile) is not MotorProfile:
        raise ValueError("An explicitly selected typed Motion and MotorProfile are required")
    _ref(value.key)
    _ref(value.choice_ref)
    p = value.profile
    _ref(p.source_ref); _ref(p.applicability)
    profile = MotorProfile(*map(_float, (p.horizontal_speed_m_s, p.turning_radians_s,
                                        p.max_path_grade, p.max_load_kg)), p.source_ref, p.applicability)
    pose = Pose(value.start_x_m, value.start_z_m, value.start_heading_radians)
    distance, angle, duration = map(_float, (value.distance_m, value.angle_radians, value.duration_seconds))
    if duration <= 0 or distance < 0 or (distance == 0) == (angle == 0):
        raise ValueError("One positive forward movement or nonzero turn with explicit duration is required")
    if value.key != ("walk-forward" if distance else "turn"):
        raise ValueError("Motion kind must match its represented kinematics")
    expected_duration = distance/profile.horizontal_speed_m_s if distance else abs(angle)/profile.turning_radians_s
    if duration != expected_duration:
        raise ValueError("Motion duration must retain the selected conditional motor law")
    copied = Motion(value.key, value.choice_ref, pose.x_m, pose.z_m, pose.heading_radians,
                    distance, angle, duration, profile)
    Pose(*copied.pose(duration))  # a finite origin alone does not establish a finite chosen endpoint
    return copied


def _deadline(start, remaining):
    target = start + remaining
    try:
        result = float(target)
    except OverflowError as exc:
        raise TrajectoryUnavailable("The clock cannot represent this selected completion") from exc
    if remaining <= 0 or not math.isfinite(result) or result <= float(start):
        raise TrajectoryUnavailable("The clock cannot resolve this selected duration; no minimum pulse is supplied")
    return Fraction(result), Fraction(result)-target


@dataclass(frozen=True)
class PausedMotion:
    motion: Motion
    performed_seconds: Fraction

    def __post_init__(self):
        object.__setattr__(self, "motion", _motion_copy(self.motion))
        value = _exact(self.performed_seconds)
        if not 0 <= value < Fraction(self.motion.duration_seconds):
            raise ValueError("Paused work must be an unfinished exact performed total")
        object.__setattr__(self, "performed_seconds", value)


@dataclass(frozen=True)
class StationaryEpoch:
    start_seconds: Fraction
    end_seconds: Fraction | None
    pose: Pose
    transition_kind: str
    transition_ref: str
    paused_motion: PausedMotion | None

    def __post_init__(self):
        object.__setattr__(self, "start_seconds", _time(self.start_seconds, physical=True))
        if self.end_seconds is not None:
            object.__setattr__(self, "end_seconds", _time(self.end_seconds, physical=True))
            if self.end_seconds < self.start_seconds:
                raise ValueError("Epoch time cannot run backwards")
        if (type(self.pose) is not Pose or type(self.transition_kind) is not str
                or self.transition_kind not in ("origin", "pause", "abandon", "completion")):
            raise ValueError("A stationary physical epoch requires its actual typed pose and transition")
        _ref(self.transition_ref)
        if (type(self.paused_motion) is not PausedMotion if self.transition_kind == "pause"
                else self.paused_motion is not None):
            raise ValueError("Only an actual pause retains an unfinished motion")

    def pose_at(self, at_seconds):
        at = _time(at_seconds)
        if at < self.start_seconds or (self.end_seconds is not None and at > self.end_seconds):
            raise TrajectoryUnavailable("Query lies outside this physical epoch")
        return self.pose


@dataclass(frozen=True)
class MotionEpoch:
    start_seconds: Fraction
    end_seconds: Fraction | None
    motion: Motion
    base_performed_seconds: Fraction
    transition_kind: str
    transition_ref: str
    completion_at_seconds: Fraction
    completion_rounding_seconds: Fraction

    def __post_init__(self):
        start = _time(self.start_seconds, physical=True)
        motion, base = _motion_copy(self.motion), _exact(self.base_performed_seconds)
        if not 0 <= base < Fraction(motion.duration_seconds):
            raise ValueError("An active motion needs exact unfinished performed work")
        deadline, residual = _deadline(start, Fraction(motion.duration_seconds)-base)
        if (_time(self.completion_at_seconds, physical=True) != deadline
                or _exact(self.completion_rounding_seconds) != residual):
            raise TrajectoryUnavailable("Completion must retain the canonical nearest-rounded endpoint and residual")
        if (type(self.transition_kind) is not str or self.transition_kind not in ("start", "resume")
                or (self.transition_kind == "start" and base != 0)):
            raise ValueError("A motion begins through start or actual unfinished resume")
        _ref(self.transition_ref)
        object.__setattr__(self, "start_seconds", start)
        object.__setattr__(self, "motion", motion)
        object.__setattr__(self, "base_performed_seconds", base)
        object.__setattr__(self, "completion_at_seconds", deadline)
        object.__setattr__(self, "completion_rounding_seconds", residual)
        if self.end_seconds is not None:
            end = _time(self.end_seconds, physical=True)
            if not start <= end <= deadline:
                raise ValueError("An actual running epoch ends no later than its completion")
            object.__setattr__(self, "end_seconds", end)

    def performed_at(self, at_seconds):
        at = _time(at_seconds)
        if at < self.start_seconds or (self.end_seconds is not None and at > self.end_seconds):
            raise TrajectoryUnavailable("Query lies outside this physical epoch")
        duration = Fraction(self.motion.duration_seconds)
        if at >= self.completion_at_seconds:
            return duration
        # For sub-float solver queries in a late-rounded final gap, the chosen
        # motion has already reached its requested extent; no further motion.
        return min(duration, self.base_performed_seconds+at-self.start_seconds)

    def pose_at(self, at_seconds):
        return Pose(*self.motion.pose(float(self.performed_at(at_seconds))))


def _closed_pose(epoch):
    return epoch.pose_at(epoch.end_seconds)


@dataclass(frozen=True)
class TrajectorySlice:
    """Pure query portion; it is not stored as a new physical epoch."""
    person: int
    epoch: StationaryEpoch | MotionEpoch
    start_seconds: Fraction
    end_seconds: Fraction
    mode: str

    def __post_init__(self):
        if type(self.person) is not int or type(self.epoch) not in (StationaryEpoch, MotionEpoch):
            raise ValueError("A separately owned typed physical slice is required")
        start, end = _time(self.start_seconds), _time(self.end_seconds)
        if not start < end or start < self.epoch.start_seconds:
            raise ValueError("A query slice must cover positive time within its epoch")
        if self.epoch.end_seconds is not None and end > self.epoch.end_seconds:
            raise ValueError("A query slice cannot extend a closed physical epoch")
        allowed = ("stationary",) if type(self.epoch) is StationaryEpoch else ("moving", "held-completion")
        if type(self.mode) is not str or self.mode not in allowed:
            raise ValueError("Slice mode must match its actual physical epoch")
        if type(self.epoch) is MotionEpoch:
            if ((self.mode == "moving" and end > self.epoch.completion_at_seconds)
                    or (self.mode == "held-completion" and start < self.epoch.completion_at_seconds)):
                raise ValueError("A slice cannot relabel running motion as a held completion")
        object.__setattr__(self, "start_seconds", start)
        object.__setattr__(self, "end_seconds", end)

    def pose_after(self, elapsed_seconds):
        elapsed = _time(elapsed_seconds)
        if elapsed > self.end_seconds-self.start_seconds:
            raise TrajectoryUnavailable("Solver elapsed query exceeds this prefix portion")
        return self.epoch.pose_at(self.start_seconds+elapsed)


@dataclass(frozen=True, kw_only=True)
class OwnedTrajectory:
    person: int
    origin_seconds: Fraction
    origin_pose: Pose
    committed_until_seconds: Fraction
    epochs: tuple
    source_ref: str
    applicability: str

    def __post_init__(self):
        if type(self.person) is not int or type(self.origin_pose) is not Pose:
            raise ValueError("One explicit individual and original typed pose are required")
        origin, committed = _time(self.origin_seconds, physical=True), _time(self.committed_until_seconds, physical=True)
        if type(self.epochs) is not tuple:
            raise ValueError("Supply an immutable typed epoch tuple, not a mutable history or callback iterable")
        epochs = self.epochs
        _ref(self.source_ref); _ref(self.applicability)
        if (not epochs or type(epochs[0]) is not StationaryEpoch or epochs[0].transition_kind != "origin"
                or epochs[0].start_seconds != origin or epochs[0].pose != self.origin_pose or committed < origin):
            raise ValueError("An immutable history must retain its actual original stationary pose")
        refs = set()
        for index, epoch in enumerate(epochs):
            if type(epoch) not in (StationaryEpoch, MotionEpoch) or epoch.transition_ref in refs:
                raise ValueError("History needs typed physical epochs with unique transition references")
            refs.add(epoch.transition_ref)
            if (index == len(epochs)-1) != (epoch.end_seconds is None):
                raise ValueError("Only the final physical epoch may remain open")
            if index:
                previous = epochs[index-1]
                if previous.end_seconds != epoch.start_seconds or _closed_pose(previous) != epoch.pose_at(epoch.start_seconds):
                    raise ValueError("Physical epochs must be contiguous with the actual reached pose")
                self._check_transition(previous, epoch)
        tail = epochs[-1]
        if committed < tail.start_seconds or (type(tail) is MotionEpoch and committed > tail.completion_at_seconds):
            raise ValueError("Committed history cannot skip a physical completion transition")
        object.__setattr__(self, "origin_seconds", origin)
        object.__setattr__(self, "committed_until_seconds", committed)
        object.__setattr__(self, "epochs", epochs)

    @staticmethod
    def _check_transition(previous, epoch):
        if type(epoch) is MotionEpoch:
            if type(previous) is not StationaryEpoch:
                raise ValueError("A new motion requires the prior stopped physical state")
            paused = previous.paused_motion
            if epoch.transition_kind == "start":
                if paused is not None or epoch.base_performed_seconds != 0:
                    raise ValueError("Abandon paused work before selecting a different motion")
            elif paused is None or paused.motion != epoch.motion or paused.performed_seconds != epoch.base_performed_seconds:
                raise ValueError("Resume must retain the same unfinished chosen motion and exact work")
        elif epoch.transition_kind == "pause":
            if (type(previous) is not MotionEpoch or previous.end_seconds >= previous.completion_at_seconds
                    or epoch.paused_motion.motion != previous.motion
                    or epoch.paused_motion.performed_seconds != previous.performed_at(previous.end_seconds)):
                raise ValueError("Pause must retain actual unfinished performed motion")
        elif epoch.transition_kind == "completion":
            if type(previous) is not MotionEpoch or previous.end_seconds != previous.completion_at_seconds:
                raise ValueError("Completion requires the canonical reached motion endpoint")
        elif epoch.transition_kind == "abandon":
            if not (type(previous) is MotionEpoch and previous.end_seconds < previous.completion_at_seconds
                    or type(previous) is StationaryEpoch and previous.paused_motion is not None):
                raise ValueError("Only an unfinished chosen motion can be abandoned")
        else:
            raise ValueError("The original epoch cannot reappear inside the history")

    @classmethod
    def initialized(cls, person, *, origin_seconds, pose, source_ref, applicability, transition_ref):
        origin = _time(origin_seconds, physical=True)
        initial = StationaryEpoch(origin, None, pose, "origin", transition_ref, None)
        return cls(person=person, origin_seconds=origin, origin_pose=pose,
                   committed_until_seconds=origin, epochs=(initial,), source_ref=source_ref, applicability=applicability)

    def commit_through(self, at_seconds):
        at = _time(at_seconds, physical=True)
        if at < self.committed_until_seconds:
            raise TrajectoryUnavailable("Performed past cannot be rewritten")
        return replace(self, committed_until_seconds=at)

    def _append(self, epoch):
        if epoch.start_seconds != self.committed_until_seconds:
            raise TrajectoryUnavailable("A physical transition must occur at the actual committed horizon")
        closed = replace(self.epochs[-1], end_seconds=self.committed_until_seconds)
        return replace(self, epochs=self.epochs[:-1]+(closed, epoch))

    def start_motion(self, motion, *, transition_ref):
        if type(self.epochs[-1]) is not StationaryEpoch or self.epochs[-1].paused_motion is not None:
            raise TrajectoryUnavailable("Finish or abandon the previous motion first")
        chosen = _motion_copy(motion)
        now = self.committed_until_seconds
        deadline, residual = _deadline(now, Fraction(chosen.duration_seconds))
        return self._append(MotionEpoch(now, None, chosen, Fraction(0), "start", transition_ref, deadline, residual))

    def pause(self, *, transition_ref):
        tail, now = self.epochs[-1], self.committed_until_seconds
        if type(tail) is not MotionEpoch or now >= tail.completion_at_seconds:
            raise TrajectoryUnavailable("No unfinished running motion to pause")
        paused = PausedMotion(tail.motion, tail.performed_at(now))
        return self._append(StationaryEpoch(now, None, tail.pose_at(now), "pause", transition_ref, paused))

    def resume(self, *, transition_ref):
        tail, now = self.epochs[-1], self.committed_until_seconds
        if type(tail) is not StationaryEpoch or tail.paused_motion is None:
            raise TrajectoryUnavailable("No paused motion to resume")
        paused = tail.paused_motion
        deadline, residual = _deadline(now, Fraction(paused.motion.duration_seconds)-paused.performed_seconds)
        return self._append(MotionEpoch(now, None, paused.motion, paused.performed_seconds,
                                        "resume", transition_ref, deadline, residual))

    def abandon(self, *, transition_ref):
        tail, now = self.epochs[-1], self.committed_until_seconds
        if ((type(tail) is MotionEpoch and now < tail.completion_at_seconds)
                or (type(tail) is StationaryEpoch and tail.paused_motion is not None)):
            return self._append(StationaryEpoch(now, None, tail.pose_at(now), "abandon", transition_ref, None))
        raise TrajectoryUnavailable("No unfinished chosen motion to abandon")

    def complete(self, *, transition_ref):
        tail, now = self.epochs[-1], self.committed_until_seconds
        if type(tail) is not MotionEpoch or now != tail.completion_at_seconds:
            raise TrajectoryUnavailable("Completion must occur at the pinned physical endpoint")
        return self._append(StationaryEpoch(now, None, tail.pose_at(now), "completion", transition_ref, None))

    def pose_at(self, at_seconds):
        at = _time(at_seconds)
        if at < self.origin_seconds:
            raise TrajectoryUnavailable("No physical path is represented before the original origin")
        for epoch in reversed(self.epochs):
            if epoch.start_seconds <= at:
                return epoch.pose_at(at)
        raise AssertionError("Validated original history must cover this time")

    def pose_after(self, elapsed_seconds):
        return self.pose_at(self.origin_seconds+_time(elapsed_seconds))

    def prefix(self, until_seconds):
        end = _time(until_seconds)
        if end < self.origin_seconds:
            raise TrajectoryUnavailable("No prefix exists before the original origin")
        pieces = []
        for epoch in self.epochs:
            stop = min(end, epoch.end_seconds) if epoch.end_seconds is not None else end
            start = epoch.start_seconds
            if stop > start:
                if type(epoch) is MotionEpoch:
                    moving_end = min(stop, epoch.completion_at_seconds)
                    if moving_end > start:
                        pieces.append(TrajectorySlice(self.person, epoch, start, moving_end, "moving"))
                    if stop > epoch.completion_at_seconds:
                        pieces.append(TrajectorySlice(self.person, epoch, epoch.completion_at_seconds,
                                                      stop, "held-completion"))
                else:
                    pieces.append(TrajectorySlice(self.person, epoch, start, stop, "stationary"))
            if stop == end:
                break
        return tuple(pieces)
