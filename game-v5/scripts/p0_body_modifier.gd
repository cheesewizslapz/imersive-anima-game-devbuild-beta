extends SkeletonModifier3D
## The October 8-9 "Garage P0" body animation (Tyler 2026-10-29: "just switch it back to the october 8th movement").
## Ported from anima-garage/scripts/actors/avatar.gd set_motion/_process (commit e49b87f, 2026-10-09 09:04 UTC, "jointed
## avatar with walk animation"): no clips; the legs and arms swing from code at a rate that follows the real speed, so
## the feet always keep up with the ground. Same formulas and numbers as P0:
##   amount  -> speed / 4.2 (0..1.3), eased at 8/s;   phase += (2 + 1.55 * speed) rad/s (backwards when backpedalling)
##   air     -> eased to 1 in the air at 10/s
##   thigh   = sin(phase) * 0.6 * amount * side - air * 0.5            (P0: negative = leg forward)
##   knee    = max(0, -sin(phase + side offset)) * 0.9 * amount + air * 0.8
##   arm     = -leg * 0.75 + air * 0.3, splayed side * (0.08 + air * 0.25)   (0.08 rest splay: already in the Idle base)
##   elbow   = -0.25 - 0.35 * amount + air * 0.2                            (-0.25 rest bend: already in the Idle base)
##   hips    = |sin(phase)| * 3.5 cm * amount + breathing 6 mm at rest
##   torso   = lean -0.04 * amount (more past 1.0), twist sin(phase) * 0.08 * amount
## P0's jointed body and our mannequin have different bone axes, so each angle goes through a SIGN that turns P0's
## meaning (forward, bend) into this rig's axes; the signs were checked on renders, not tuned (evidence/p0_body_*.png).
## The base pose under it is the Idle clip frozen at its first frame (arms down), set by player.gd.

## Axes MEASURED on the game body (tests/measure_bone_axes.gd, 2026-10-29): thigh +X = foot forward; knee +X = foot back
## (bend); upper arm +Z = left hand forward / right hand back, -X = away from the body; elbow +X = bend; spine +X = lean.
const THIGH_SIGN := -1.0     ## P0 used negative for forward
const KNEE_SIGN := 1.0       ## same as P0

var speed_local := Vector2.ZERO   ## x = strafe, y = forward (m/s), set by the player each physics frame
var on_floor := true
var _amount := 0.0
var _phase := 0.0
var _air := 0.0
var _t := 0.0
var _b := {}


func set_motion(local_velocity: Vector2, floor: bool) -> void:
	speed_local = local_velocity
	on_floor = floor


func _bone(rig: Skeleton3D, names: Array) -> int:
	for n: String in names:
		var i := rig.find_bone(n)
		if i >= 0:
			return i
	return -1


func _rot(rig: Skeleton3D, bone: int, axis: Vector3, angle: float) -> void:
	if bone >= 0 and absf(angle) > 0.0001:
		rig.set_bone_pose_rotation(bone, rig.get_bone_pose_rotation(bone) * Quaternion(axis, angle))


func _process_modification_with_delta(delta: float) -> void:
	var rig := get_skeleton()
	if rig == null:
		return
	if _b.is_empty():
		_b = {"hips": _bone(rig, ["Hips"]), "spine": _bone(rig, ["Spine"]), "chest": _bone(rig, ["Chest"]),
			"thigh_l": _bone(rig, ["LeftUpperLeg"]), "thigh_r": _bone(rig, ["RightUpperLeg"]),
			"knee_l": _bone(rig, ["LeftLowerLeg"]), "knee_r": _bone(rig, ["RightLowerLeg"]),
			"arm_l": _bone(rig, ["LeftUpperArm"]), "arm_r": _bone(rig, ["RightUpperArm"]),
			"elbow_l": _bone(rig, ["LeftLowerArm"]), "elbow_r": _bone(rig, ["RightLowerArm"])}
	# --- P0 set_motion ---
	var speed := speed_local.length()
	var target := clampf(speed / 4.2, 0.0, 1.3)
	_amount = lerpf(_amount, target, 1.0 - exp(-8.0 * delta))
	var dir := -1.0 if speed_local.y < -0.1 else 1.0
	_phase += delta * (2.0 + speed * 1.55) * dir * (1.0 if speed > 0.1 else 0.0)
	_air = lerpf(_air, 0.0 if on_floor else 1.0, 1.0 - exp(-10.0 * delta))
	# --- P0 _process ---
	_t += delta
	var a := _amount
	var swing := sin(_phase) * 0.6 * a
	for i: int in 2:
		var side := 1.0 if i == 0 else -1.0
		var s := "l" if i == 0 else "r"
		var leg := swing * side
		_rot(rig, _b["thigh_" + s], Vector3.RIGHT, THIGH_SIGN * (leg - _air * 0.5))
		_rot(rig, _b["knee_" + s], Vector3.RIGHT, KNEE_SIGN * (maxf(0.0, -sin(_phase + (0.0 if i == 0 else PI))) * 0.9 * a + _air * 0.8))
		# arm swing: P0 negative = forward; on this rig +Z swings the LEFT hand forward and -Z the RIGHT (measured)
		_rot(rig, _b["arm_" + s], Vector3.BACK, -(-leg * 0.75 + _air * 0.3) * side)
		# splay away from the body: -X on both arms (measured); P0's 0.08 rest splay is in the Idle base
		_rot(rig, _b["arm_" + s], Vector3.RIGHT, -(_air * 0.25))
		# elbow: P0 negative = more bent; +X bends this rig's elbow (measured); P0's -0.25 rest bend is in the Idle base
		_rot(rig, _b["elbow_" + s], Vector3.RIGHT, -(-0.35 * a + _air * 0.2))
	var breath := sin(_t * 1.6) * 0.006 * (1.0 - a)
	var h: int = _b["hips"]
	if h >= 0:
		var sc := rig.global_transform.basis.get_scale().y
		rig.set_bone_pose_position(h, rig.get_bone_pose_position(h) + Vector3(0, (absf(sin(_phase)) * 0.035 * a + breath) / maxf(sc, 0.0001), 0))
	_rot(rig, _b["spine"], Vector3.RIGHT, -(-0.12 * clampf(a - 1.0, 0.0, 1.0) * 3.0 - 0.04 * a))
	_rot(rig, _b["spine"], Vector3.UP, sin(_phase) * 0.08 * a)
