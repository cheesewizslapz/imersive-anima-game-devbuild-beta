extends Node3D
## Shaft +Y passes through the hand origins. The +X blade points radially away from the character,
## projected perpendicular to the shaft. Call update_hold after animation/skeleton processing.
var rig: Skeleton3D
var axe: Node3D
var actor_root: Node3D
var separation := 0.0

func update_hold() -> bool:
	if not rig or not axe or not actor_root:
		return false
	var li := rig.find_bone("LeftHand")
	var ri := rig.find_bone("RightHand")
	if li < 0 or ri < 0:
		return false
	var left := rig.global_transform * rig.get_bone_global_pose(li).origin
	var right := rig.global_transform * rig.get_bone_global_pose(ri).origin
	separation = left.distance_to(right)
	if separation < 0.001:
		return false
	var shaft := (right - left).normalized()
	var away := left - actor_root.global_position
	away.y = 0.0
	var x := away - shaft * away.dot(shaft)
	if x.length() < 0.001:
		x = Vector3.FORWARD - shaft * Vector3.FORWARD.dot(shaft)
	if x.length() < 0.001:
		return false
	x = x.normalized()
	var z := x.cross(shaft).normalized()
	x = shaft.cross(z).normalized()
	var model := axe.get_node_or_null("GatherAxe_Woodland_ROOT") as Node3D
	if model == null:
		return false
	var model_frame := Transform3D(Basis(x, shaft, z), left - shaft * 0.08)
	axe.global_transform = model_frame * model.transform.affine_inverse()
	return true
