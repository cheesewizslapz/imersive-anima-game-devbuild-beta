class_name MannequinHelpers
## Runtime driver for the mannequin's shoulder helper bones (Tyler approved 2026-10-29).
## deltoid_helper_l/r are unmapped leaf bones (children of LeftShoulder/RightShoulder after the BoneMap), built in
## Blender as copies of the upper arm at the shoulder joint, 1/3 long, same orientation. They follow HALF of the upper
## arm's rotation relative to rest, matching the Blender Copy Rotation constraint (local, influence 0.5).
## Godot 4.7 API per the class docs: CopyTransformModifier3D (BoneConstraint3D family, since 4.5).
## Modified poses must be read in modification_processed (SkeletonModifier3D docs).

const PAIRS := [["LeftUpperArm", "deltoid_helper_l"], ["RightUpperArm", "deltoid_helper_r"]]
const FOLLOW := 0.5

static func attach(skel: Skeleton3D) -> CopyTransformModifier3D:
	var m := CopyTransformModifier3D.new()
	m.name = "ShoulderHelpers"
	m.set_setting_count(PAIRS.size())
	for i in PAIRS.size():
		m.set_reference_type(i, BoneConstraint3D.REFERENCE_TYPE_BONE)
		m.set_reference_bone_name(i, PAIRS[i][0])
		m.set_apply_bone_name(i, PAIRS[i][1])
		m.set_copy_position(i, false)
		m.set_copy_rotation(i, true)
		m.set_copy_scale(i, false)
		m.set_relative(i, true)
		m.set_amount(i, FOLLOW)
	skel.add_child(m)
	return m
