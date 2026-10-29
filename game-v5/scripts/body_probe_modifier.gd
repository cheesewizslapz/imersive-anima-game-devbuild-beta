extends SkeletonModifier3D
## Test-only probe (checkpoint 28). Added last in the modifier chain, so it reads the final pose that is
## actually rendered this frame (Godot restores modifier output after the frame, so outside reads miss it).
## Records arm elevation, elbow height, torso angles and feet. Never writes bone poses.
var last={}
var feet_reference={}
var max_foot_slide=0.0
var foot_samples=0
var recording=false

func _bone_origin(rig: Skeleton3D,name: String) -> Vector3:
	return rig.global_transform*rig.get_bone_global_pose(rig.find_bone(name)).origin

func reset_feet() -> void:
	feet_reference={};max_foot_slide=0.0;foot_samples=0

func _process_modification_with_delta(_delta: float) -> void:
	var rig=get_skeleton()
	var shoulder=_bone_origin(rig,"RightUpperArm");var elbow=_bone_origin(rig,"RightLowerArm");var hand=_bone_origin(rig,"RightHand")
	var chest=rig.global_transform.basis*rig.get_bone_global_pose(rig.find_bone("UpperChest")).basis
	var hips=rig.global_transform*rig.get_bone_global_pose(rig.find_bone("Hips"))
	var upper=(elbow-shoulder).normalized()
	var torso_down=-chest.y.normalized()
	var feet={}
	for side in ["Left","Right"]:
		feet[side]=_bone_origin(rig,side+"Foot")
		var toe=rig.find_bone(side+"Toes")
		if toe>=0:feet[side+"Toes"]=_bone_origin(rig,side+"Toes")
	if recording:
		for k in feet:
			if not feet_reference.has(k):feet_reference[k]=feet[k]
			max_foot_slide=maxf(max_foot_slide,feet[k].distance_to(feet_reference[k]))
		foot_samples+=1
	last={"upper_arm_elevation_world_deg":rad_to_deg(upper.angle_to(Vector3.DOWN)),
		"upper_arm_elevation_torso_deg":rad_to_deg(upper.angle_to(torso_down)),
		"elbow_above_shoulder_m":elbow.y-shoulder.y,"hand_above_shoulder_m":hand.y-shoulder.y,
		"shoulder_world":[shoulder.x,shoulder.y,shoulder.z],"hips_world":[hips.origin.x,hips.origin.y,hips.origin.z],
		"chest_up":[chest.y.x,chest.y.y,chest.y.z],"chest_forward":[chest.z.x,chest.z.y,chest.z.z],
		"hips_forward":[hips.basis.z.x,hips.basis.z.y,hips.basis.z.z],
		"feet":feet.keys().map(func(k):return [k,feet[k].x,feet[k].y,feet[k].z])}
