extends SkeletonModifier3D
## Subtle WoW-like jump pose (Tyler 2026-10-29 picked "Subtle, WoW-like" after the acrobatic UAL jump clips read as
## "Spider-Man"). Runs after the animation (SkeletonModifier3D), on top of the upright Idle the player holds in the air:
## - in the air: thighs lift a little and knees bend a little (eased in at 10/s like the 2026-10-09 code pose, but about
##   half its 0.5 / 0.8 rad, so the body stays upright and heavy);
## - on landing: a short knee-dip, hips lowered DIP_M with the knees bent to match, gone in DIP_S.
## The player sets `air` (true while airborne) and calls land().

const AIR_THIGH := 0.25        ## rad, thigh lifted forward in the air
const AIR_KNEE := 0.45         ## rad, knee bend in the air
const DIP_M := 0.045           ## hips drop on landing: (thigh 0.45 + shin 0.45 m) x (1 - cos 0.32), a symmetric squat
const DIP_THIGH := 0.32
const DIP_KNEE := 0.64          ## = 2 x thigh, so the shin leans back as much as the thigh leans forward
const DIP_S := 0.2

var air: bool = false
var _air_w := 0.0
var _dip := 0.0
var _bones := {}


func land(strength: float = 1.0) -> void:
	_dip = maxf(_dip, clampf(strength, 0.0, 1.0))


func _bone(rig: Skeleton3D, names: Array) -> int:
	for n: String in names:
		var i := rig.find_bone(n)
		if i >= 0:
			return i
	return -1


func _process_modification_with_delta(delta: float) -> void:
	var rig := get_skeleton()
	if rig == null:
		return
	if _bones.is_empty():
		_bones = {"hips": _bone(rig, ["Hips", "hips", "pelvis"]),
			"thigh_l": _bone(rig, ["LeftUpLeg", "UpperLeg.L", "thigh_l", "LeftUpperLeg"]),
			"thigh_r": _bone(rig, ["RightUpLeg", "UpperLeg.R", "thigh_r", "RightUpperLeg"]),
			"knee_l": _bone(rig, ["LeftLeg", "LowerLeg.L", "calf_l", "LeftLowerLeg"]),
			"knee_r": _bone(rig, ["RightLeg", "LowerLeg.R", "calf_r", "RightLowerLeg"])}
	_air_w = lerpf(_air_w, 1.0 if air else 0.0, 1.0 - exp(-10.0 * delta))
	_dip = maxf(_dip - delta / DIP_S, 0.0)
	var d := sin(_dip * PI * 0.5)   # eases out
	var thigh := AIR_THIGH * _air_w + DIP_THIGH * d
	var knee := AIR_KNEE * _air_w + DIP_KNEE * d
	if thigh < 0.001 and knee < 0.001:
		return
	for side: String in ["l", "r"]:
		var t: int = _bones["thigh_" + side]
		var k: int = _bones["knee_" + side]
		if t >= 0:
			rig.set_bone_pose_rotation(t, rig.get_bone_pose_rotation(t) * Quaternion(Vector3.RIGHT, thigh))   # +X = thigh forward on this rig (2026-10-29 picture: -X knelt)
		if k >= 0:
			rig.set_bone_pose_rotation(k, rig.get_bone_pose_rotation(k) * Quaternion(Vector3.RIGHT, knee))
	var h: int = _bones["hips"]
	if h >= 0 and d > 0.0:
		var s := rig.global_transform.basis.get_scale().y
		rig.set_bone_pose_position(h, rig.get_bone_pose_position(h) - Vector3(0, DIP_M * d / maxf(s, 0.0001), 0))
