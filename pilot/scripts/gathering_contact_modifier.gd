extends SkeletonModifier3D
## One-arm contact correction; hips, feet and off-hand are never solved here.
var work
var contact_samples=0
var max_contact_error=0.0
var last_contact_error=0.0
var reach_clamped_samples=0
var last_burst=""
var rendered_hand_world=Transform3D.IDENTITY

func _aim(rig: Skeleton3D,index: int,child: int,target: Vector3) -> void:
	var pose=rig.get_bone_global_pose(index)
	var current=(rig.get_bone_global_pose(child).origin-pose.origin).normalized()
	var wanted=(target-pose.origin).normalized()
	var desired=Basis(Quaternion(current,wanted))*pose.basis
	var parent=rig.get_bone_parent(index)
	var parent_basis=rig.get_bone_global_pose(parent).basis if parent>=0 else Basis.IDENTITY
	rig.set_bone_pose_rotation(index,(parent_basis.inverse()*desired).orthonormalized().get_rotation_quaternion())

func _process_modification_with_delta(_delta: float) -> void:
	if not work or not work.working or work.contact_surface.is_empty() or not work.tool:return
	var rig=get_skeleton()
	var hand=rig.find_bone("RightHand")
	rendered_hand_world=rig.global_transform*rig.get_bone_global_pose(hand)
	var phase=fmod(work.clock,1.45)/1.45
	var weight=smoothstep(.20,.32,phase)*(1.0-smoothstep(.39,.58,phase))
	if weight<=.001:return
	var upper=rig.find_bone("RightUpperArm");var lower=rig.find_bone("RightLowerArm")
	var hand_pose=rig.get_bone_global_pose(hand)
	var shoulder=rig.get_bone_global_pose(upper).origin
	var tip=Vector3(.115,.44,0) if work.family=="AXE" else Vector3(.254,.50,0)
	var surface=rig.to_local(work.contact_surface.position)
	var horizontal=surface-shoulder;horizontal.y=0;horizontal=horizontal.normalized()
	# The blade/tine meets the face; the shaft must not point upward away from it.
	var shaft=(horizontal*.96+Vector3.UP*.28).normalized()
	var blade=(horizontal*.28-Vector3.UP*.96).normalized()
	var tool_basis=Basis(blade,shaft,blade.cross(shaft)).orthonormalized()
	var desired_basis=(tool_basis*work.tool.basis.inverse()).orthonormalized()
	var grip_offset=work.tool.transform*tip
	var target=hand_pose.origin.lerp(surface-desired_basis*grip_offset,weight)
	var wrist_basis=Basis(hand_pose.basis.orthonormalized().get_rotation_quaternion().slerp(desired_basis.get_rotation_quaternion(),weight))
	var offset=target-shoulder
	var a=rig.get_bone_rest(lower).origin.length();var b=rig.get_bone_rest(hand).origin.length()
	var distance=clampf(offset.length(),absf(a-b)+.008,a+b-.008)
	if weight>.98 and distance<offset.length()-.005:reach_clamped_samples+=1
	var direction=offset.normalized()
	var bend=rig.get_bone_global_pose(lower).origin-shoulder
	bend=(bend-direction*bend.dot(direction)).normalized()
	if bend.length()<.1:bend=Vector3.RIGHT.cross(direction).normalized()
	var along=(a*a-b*b+distance*distance)/(2*distance)
	var elbow=shoulder+direction*along+bend*sqrt(maxf(0,a*a-along*along))
	_aim(rig,upper,lower,elbow);_aim(rig,lower,hand,shoulder+direction*distance)
	var parent=rig.get_bone_parent(hand)
	rig.set_bone_pose_rotation(hand,(rig.get_bone_global_pose(parent).basis.inverse()*wrist_basis).orthonormalized().get_rotation_quaternion())
	rendered_hand_world=rig.global_transform*rig.get_bone_global_pose(hand)
	if weight>.98:
		last_contact_error=(rig.get_bone_global_pose(hand)*work.tool.transform*tip).distance_to(surface)
		max_contact_error=maxf(max_contact_error,last_contact_error);contact_samples+=1
		var stamp=str(work.action_serial)+":"+str(int(work.clock/1.45))
		if last_contact_error<.06 and stamp!=last_burst and work.feedback:
			work.feedback.emit_shards(work.contact_surface,work.family,work.action_serial*7919+int(work.clock/1.45));last_burst=stamp

