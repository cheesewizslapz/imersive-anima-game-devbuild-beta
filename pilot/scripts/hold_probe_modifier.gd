extends SkeletonModifier3D
## Test-only probe for validate_holds.gd (weapon handling Route B skeleton, nonstop-1 queue item 5).
## validate_holds.gd adds it as the last child of the rig, so it runs after every pilot modifier and reads the pose
## actually rendered. Godot restores modifier output after the frame, so the pose has to be read here, inside the
## modifier, not from the SceneTree script afterwards (same reason as wrist_probe_modifier.gd).
## Never writes bone poses. It only copies the right-hand world transform, and the left-hand one for later
## off-hand checks (not used by the one-handed pilot).
## UNTESTED: written without running Godot.
var right_bone_name: String = "RightHand"
var left_bone_name: String = "LeftHand"
var right_hand_world: Transform3D = Transform3D.IDENTITY
var left_hand_world: Transform3D = Transform3D.IDENTITY
## Counts modifier passes, so the validator can tell a fresh reading from a stale one.
var samples: int = 0


func _process_modification_with_delta(_delta: float) -> void:
	var rig: Skeleton3D = get_skeleton()
	if rig == null:
		return
	var right: int = rig.find_bone(right_bone_name)
	if right < 0:
		return
	right_hand_world = rig.global_transform * rig.get_bone_global_pose(right)
	var left: int = rig.find_bone(left_bone_name)
	if left >= 0:
		left_hand_world = rig.global_transform * rig.get_bone_global_pose(left)
	samples += 1
