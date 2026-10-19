"""Staged canonical physical path checks; no production actor attachment."""
from dataclasses import FrozenInstanceError, replace
from fractions import Fraction
import math
from pathlib import Path
import pickle
import sys

import pytest

from action_execution import Action, ActionExecution
from ground_motion import Motion, MotorProfile
from performed_trajectory import (MotionEpoch, OwnedTrajectory, PausedMotion, Pose,
                                  StationaryEpoch, TrajectorySlice, TrajectoryUnavailable)


def motor():
    return MotorProfile(2., math.pi/2, 1., 100., "synthetic-motor", "Software fixture, not human gait")


def walk(*,pose=None,distance=400.,choice="selected-walk"):
    p = Pose(0.,0.,0.) if pose is None else pose
    return Motion("walk-forward",choice,p.x_m,p.z_m,p.heading_radians,distance,0.,distance/2.,motor())


def initial(*,origin=0.,person=1,pose=None):
    return OwnedTrajectory.initialized(person,origin_seconds=origin,
        pose=Pose(0.,0.,0.) if pose is None else pose,
        source_ref="synthetic-original-pose",applicability="Path geometry only, not an attached actor",
        transition_ref="explicit-initial-pose")


def started(*,origin=0.):
    return initial(origin=origin).start_motion(walk(),transition_ref="actual-start")


def test_original_direct_split_counterexample_has_same_canonical_pose_and_history():
    origin,middle,end = 9.899135276199322,41.82191284384042,105.26342526275769
    path = started(origin=origin)
    direct = path.commit_through(end)
    split = path.commit_through(middle).commit_through(end)
    expected = Fraction(end)-Fraction(origin)
    assert direct == split
    assert direct.epochs[-1].performed_at(Fraction(end)) == expected
    assert direct.pose_at(end) == split.pose_at(end) == Pose(*walk().pose(float(expected)))
    for steps in ((end,),(middle,end)):
        clock = ActionExecution(1,origin)
        clock.start(Action(1,"walk-forward",200.,"selected-walk","synthetic-motor"))
        for at in steps:
            clock.advance_to(at)
        assert clock.performed_exact_seconds == expected
        assert direct.pose_at(end) == Pose(*walk().pose(clock.performed_seconds))
        assert direct.epochs[-1].completion_at_seconds == Fraction(clock.completion_time)


def test_commit_horizon_is_not_a_physical_epoch_or_observer_event():
    path = started()
    before = pickle.dumps(path)
    for target in (1,3,Fraction(13,2),20,200,1000):
        path.pose_at(target)
        path.pose_after(target)
        path.prefix(target)
    assert pickle.dumps(path) == before and len(path.epochs) == 2
    committed = path.commit_through(20.)
    assert committed.epochs == path.epochs and committed.origin_seconds == path.origin_seconds
    assert len(committed.epochs) == 2 and path.committed_until_seconds == 0
    with pytest.raises(TrajectoryUnavailable,match="past"):
        committed.commit_through(19.)


def test_future_prefix_uses_only_chosen_motion_then_holds_endpoint():
    path = started()
    pieces = path.prefix(250)
    assert [(p.start_seconds,p.end_seconds,p.mode) for p in pieces] == [
        (0,200,"moving"),(200,250,"held-completion")]
    assert pieces[0].pose_after(100) == Pose(200.,0.,0.)
    assert pieces[1].pose_after(Fraction(1,1000)) == Pose(400.,0.,0.)
    assert path.pose_at(100000) == Pose(400.,0.,0.)
    assert path.committed_until_seconds == 0 and len(path.epochs) == 2
    with pytest.raises(ValueError,match="completion transition"):
        path.commit_through(201.)


def test_pause_stationary_time_resume_and_completion_match_actual_clock_contract():
    path = started().commit_through(3.).pause(transition_ref="actual-pause")
    assert path.pose_at(50.) == Pose(6.,0.,0.)
    assert path.epochs[-1].paused_motion.performed_seconds == 3
    path = path.commit_through(80.).resume(transition_ref="actual-resume")
    assert path.epochs[-1].base_performed_seconds == 3
    assert path.epochs[-1].completion_at_seconds == 277
    assert path.pose_at(82.) == Pose(10.,0.,0.)
    end = path.commit_through(277.).complete(transition_ref="actual-complete")
    assert end.pose_at(1000) == Pose(400.,0.,0.)
    assert end.origin_seconds == 0
    clock = ActionExecution(1)
    clock.start(Action(1,"walk-forward",200.,"selected-walk","synthetic-motor"))
    clock.advance_to(3.);clock.pause();clock.advance_to(80.);clock.resume()
    assert Fraction(clock.completion_time) == path.epochs[-1].completion_at_seconds
    result = clock.advance_to(1000.)
    assert result.completed and result.total_performed_exact_seconds == 200
    assert end.pose_at(result.end_seconds) == Pose(*walk().pose(result.total_performed_seconds))


@pytest.mark.parametrize("paused",[False,True])
def test_abandon_keeps_reached_pose_and_actual_past_then_allows_new_chosen_motion(paused):
    path = started().commit_through(3.)
    if paused:
        path = path.pause(transition_ref="actual-pause").commit_through(80.)
    abandoned = path.abandon(transition_ref="actual-abandon")
    assert abandoned.pose_at(1000.) == Pose(6.,0.,0.)
    assert abandoned.pose_at(2.) == Pose(4.,0.,0.)
    next_path = abandoned.start_motion(walk(pose=abandoned.pose_at(abandoned.committed_until_seconds),
        distance=4.,choice="new-chosen-walk"),transition_ref="actual-new-start")
    assert next_path.pose_after(next_path.committed_until_seconds+2) == Pose(10.,0.,0.)
    with pytest.raises(TrajectoryUnavailable):
        abandoned.resume(transition_ref="forbidden-resume")


def test_turn_changes_heading_after_performed_time_without_moving_or_selecting_direction():
    origin = initial(pose=Pose(3.,4.,0.))
    turning = Motion("turn","chosen-turn",3.,4.,0.,0.,-math.pi,2.,motor())
    path = origin.start_motion(turning,transition_ref="actual-turn")
    half = path.pose_at(1.)
    assert (half.x_m,half.z_m) == (3.,4.) and half.heading_radians == 3*math.pi/2
    assert path.pose_at(2.).heading_radians == math.pi
    final = path.commit_through(2.).complete(transition_ref="turn-complete")
    assert final.pose_at(100.) == Pose(3.,4.,math.pi)


def test_huge_absolute_origin_keeps_exact_relative_solver_substeps():
    origin = float(2**50)
    path = initial(origin=origin).start_motion(walk(distance=4.),transition_ref="actual-start")
    dt = Fraction(1,1000)
    assert float(Fraction(origin)+dt) == origin
    assert path.pose_after(dt).x_m == .002
    assert path.pose_at(Fraction(origin)+dt).x_m == .002
    piece = path.prefix(Fraction(origin)+1)[0]
    assert piece.pose_after(dt).x_m == .002
    assert path.committed_until_seconds == Fraction(origin)


def test_nearest_endpoint_residual_and_tiny_early_pose_jump_are_explicit():
    origin = 64.93836763490553
    path = started(origin=origin)
    epoch = path.epochs[-1]
    exact_end = Fraction(origin)+200
    assert epoch.completion_at_seconds == Fraction(float(exact_end))
    assert epoch.completion_rounding_seconds == epoch.completion_at_seconds-exact_end
    # An early-rounded case from the actual nearest endpoint policy.
    early = initial(origin=1.e15).start_motion(walk(distance=.6),transition_ref="actual-short-start")
    e = early.epochs[-1]
    assert e.completion_rounding_seconds < 0
    before = e.completion_at_seconds-Fraction(1,10**10)
    assert early.pose_at(before).x_m < .6
    assert early.pose_at(e.completion_at_seconds).x_m == .6
    assert early.pose_at(e.completion_at_seconds+1).x_m == .6


def test_checkpoint_and_different_horizon_partitions_do_not_rewrite_epochs():
    original = started().commit_through(3.).pause(transition_ref="pause").commit_through(80.)
    restored = pickle.loads(pickle.dumps(original))
    direct = original.resume(transition_ref="resume").commit_through(100.)
    split = restored.resume(transition_ref="resume").commit_through(82.).commit_through(100.)
    assert direct == split
    assert direct.pose_at(100.) == split.pose_at(100.)
    assert direct.prefix(250) == split.prefix(250)
    assert pickle.dumps(original) == pickle.dumps(restored)
    assert direct.epochs[:-2] == original.epochs[:-1]


@pytest.mark.parametrize("bad",[-1,float("nan"),float("inf"),True,None,{},lambda: 0])
def test_invalid_query_or_commit_has_no_mutation(bad):
    path = started()
    before = pickle.dumps(path)
    for method in (path.pose_at,path.pose_after,path.prefix,path.commit_through):
        with pytest.raises((ValueError,TrajectoryUnavailable)):
            method(bad)
    assert pickle.dumps(path) == before


def test_queries_before_origin_and_nonrepresented_physical_epochs_are_refused():
    path = started(origin=10.)
    with pytest.raises(TrajectoryUnavailable):path.pose_at(9)
    with pytest.raises(TrajectoryUnavailable):path.prefix(9)
    with pytest.raises(TrajectoryUnavailable,match="represented session"):
        path.commit_through(Fraction(101,10))
    with pytest.raises(TrajectoryUnavailable,match="resolve"):
        initial(origin=1.e15).start_motion(walk(distance=1.e-9),transition_ref="underresolved-start")


def test_history_refuses_gaps_discontinuities_early_completions_and_wrong_resume():
    path = started().commit_through(3.).pause(transition_ref="pause")
    first,run,pause = path.epochs
    with pytest.raises(ValueError,match="contiguous"):
        replace(path,epochs=(first,replace(run,end_seconds=2.),pause))
    with pytest.raises(ValueError,match="contiguous"):
        replace(path,epochs=(first,run,replace(pause,pose=Pose(999.,0.,0.))))
    with pytest.raises(TrajectoryUnavailable):
        path.complete(transition_ref="false-complete")
    with pytest.raises(TrajectoryUnavailable):
        path.start_motion(walk(),transition_ref="cannot-overwrite-paused")
    with pytest.raises(ValueError,match="unique"):
        path.resume(transition_ref="actual-start")
    with pytest.raises(TrajectoryUnavailable,match="canonical"):
        replace(run,completion_at_seconds=201.)


def test_immutable_path_and_slices_supply_no_owner_coupling_or_mind_claim():
    path = started()
    piece = path.prefix(1.)[0]
    with pytest.raises(FrozenInstanceError):path.person=2
    with pytest.raises(FrozenInstanceError):piece.end_seconds=2
    with pytest.raises(FrozenInstanceError):path.epochs[-1].motion.distance_m=1
    assert type(path.epochs) is tuple
    assert not any(hasattr(path,name) for name in ("choose","world","body","feelings","reward","mind_view","actor"))
    other = initial(person=2).start_motion(walk(),transition_ref="own-start")
    assert other.person == 2 and other.epochs is not path.epochs
    assert path.epochs[-1].motion is not other.epochs[-1].motion


def test_motion_start_must_match_reached_pose_and_duration_not_callback():
    path = initial()
    with pytest.raises(ValueError,match="contiguous"):
        path.start_motion(walk(pose=Pose(2.,0.,0.)),transition_ref="teleport")
    with pytest.raises(ValueError,match="motor law"):
        path.start_motion(replace(walk(),duration_seconds=1.),transition_ref="wrong-duration")
    with pytest.raises(ValueError,match="typed Motion"):
        path.start_motion(lambda: walk(),transition_ref="callback")


def test_empty_prefix_and_zero_duration_actual_transitions_do_not_invent_progress():
    path = started()
    assert path.prefix(0) == () and path.pose_at(0) == Pose(0.,0.,0.)
    paused = path.pause(transition_ref="immediate-pause")
    assert paused.epochs[-2].start_seconds == paused.epochs[-2].end_seconds == 0
    assert paused.pose_at(10) == Pose(0.,0.,0.)
    assert [p.mode for p in paused.prefix(10)] == ["stationary"]
    resumed = paused.resume(transition_ref="immediate-resume")
    assert resumed.pose_at(1) == Pose(2.,0.,0.)


def test_stationary_epoch_cannot_retain_untyped_mutable_motion_state():
    epoch = initial().epochs[0]
    with pytest.raises(ValueError,match="Only an actual pause"):
        replace(epoch,paused_motion=[])
    with pytest.raises(ValueError,match="Only an actual pause"):
        replace(epoch,paused_motion={"fake":"motion"})


def test_history_refuses_mutable_or_callback_iterable_instead_of_evaluating_it():
    path = initial()
    with pytest.raises(ValueError,match="immutable typed epoch tuple"):
        replace(path,epochs=list(path.epochs))
    class CallbackIterable:
        def __iter__(self):
            raise AssertionError("Do not call arbitrary iterables")
    with pytest.raises(ValueError,match="immutable typed epoch tuple"):
        replace(path,epochs=CallbackIterable())


def test_slice_mode_cannot_relabel_motion_as_completed_or_extend_motion_after_completion():
    path = started()
    epoch = path.epochs[-1]
    with pytest.raises(ValueError,match="relabel"):
        TrajectorySlice(1,epoch,Fraction(0),Fraction(1),"held-completion")
    with pytest.raises(ValueError,match="relabel"):
        TrajectorySlice(1,epoch,Fraction(200),Fraction(201),"moving")


def test_finite_motion_parameters_cannot_hide_an_unrepresentable_endpoint():
    maximum = sys.float_info.max
    path = initial(pose=Pose(maximum,0.,0.))
    too_far = walk(pose=Pose(maximum,0.,0.),distance=maximum)
    before = pickle.dumps(path)
    with pytest.raises(ValueError,match="finite"):
        path.start_motion(too_far,transition_ref="overflowing-endpoint")
    assert pickle.dumps(path) == before
