extends SkeletonModifier3D
## Test-only probe (checkpoint 32). Added last in the modifier chain, so it reads the pose actually rendered
## (Godot restores modifier output after the frame). Measures the right wrist against the forearm, in the
## hand's own anatomical frame (wrist->knuckles, palm normal, thumb side), plus how the tool meets the face.
## Never writes bone poses.
var work
var grip
var last={}
var _frame={}

func _anatomy(rig: Skeleton3D) -> Dictionary:
	if not _frame.is_empty():return _frame
	var knuckles=Vector3.ZERO
	for f in ["Index","Middle","Ring","Little"]:knuckles+=rig.get_bone_rest(rig.find_bone("Right"+f+"Proximal")).origin
	var along=(knuckles/4.0).normalized()
	var pn=grip.palm_normal if grip and grip.palm_normal!=Vector3.ZERO else Vector3.FORWARD
	pn=(pn-along*pn.dot(along)).normalized()
	var thumb=along.cross(pn).normalized()
	if thumb.dot(rig.get_bone_rest(rig.find_bone("RightThumbMetacarpal")).origin)<0:thumb=-thumb
	_frame={"along":along,"palm":pn,"thumb":thumb}
	return _frame

func _wrist(rig: Skeleton3D,q: Quaternion) -> Dictionary:
	# Forearm direction (elbow->wrist) seen from the hand. Neutral wrist: it equals the wrist->knuckle axis.
	var a=_anatomy(rig);var hand=rig.find_bone("RightHand")
	var f=(Basis(q).inverse()*rig.get_bone_rest(hand).origin.normalized()).normalized()
	var xa=f.dot(a.along);var xp=f.dot(a.palm);var xt=f.dot(a.thumb)
	# Twist of the hand about its own long axis relative to the rest pose (forearm roll belongs to the forearm).
	var rel=rig.get_bone_rest(hand).basis.get_rotation_quaternion().inverse()*q
	var v=Vector3(rel.x,rel.y,rel.z);var p=a.along*v.dot(a.along)
	var tw=Quaternion(p.x,p.y,p.z,rel.w).normalized()
	var twist=rad_to_deg(2.0*atan2(Vector3(tw.x,tw.y,tw.z).dot(a.along),tw.w))
	if twist>180.0:twist-=360.0
	if twist<-180.0:twist+=360.0
	return {"flexion_deg":rad_to_deg(atan2(-xp,xa)),"ulnar_deg":rad_to_deg(atan2(xt,xa)),"twist_deg":twist,"forearm_hand":f}

func _process_modification_with_delta(_delta: float) -> void:
	var rig=get_skeleton();var hand=rig.find_bone("RightHand")
	var w=_wrist(rig,rig.get_bone_pose_rotation(hand))
	var rest=_wrist(rig,rig.get_bone_rest(hand).basis.get_rotation_quaternion())
	last={"flexion_deg":w.flexion_deg,"ulnar_deg":w.ulnar_deg,"twist_deg":w.twist_deg,"rest_flexion_deg":rest.flexion_deg,"rest_ulnar_deg":rest.ulnar_deg}
	# Forearm twist: the lower arm's turn about elbow->wrist relative to its rest pose (pronation/supination proxy).
	var lower=rig.find_bone("RightLowerArm");var ax=rig.get_bone_rest(hand).origin.normalized()
	var pl=rig.get_bone_rest(lower).basis.get_rotation_quaternion().inverse()*rig.get_bone_pose_rotation(lower)
	var pr=ax*Vector3(pl.x,pl.y,pl.z).dot(ax);var tq=Quaternion(pr.x,pr.y,pr.z,pl.w)
	if tq.length()>.001:
		tq=tq.normalized();var ft=rad_to_deg(2.0*atan2(Vector3(tq.x,tq.y,tq.z).dot(ax),tq.w))
		last["forearm_twist_deg"]=wrapf(ft,-180.0,180.0)
	if not work or not work.working or not work.tool:return
	var tool=work.tool
	var shaft_h=tool.basis.y.normalized();var blade_h=tool.basis.x.normalized() # hand-local
	last["shaft_forearm_deg"]=rad_to_deg(shaft_h.angle_to(w.forearm_hand)) # 90 = handle across the fist; small = handle in line with the forearm
	var hand_world=rig.global_transform*rig.get_bone_global_pose(hand)
	var shaft=(hand_world.basis*shaft_h).normalized();var blade=(hand_world.basis*blade_h).normalized()
	last["shaft_world"]=[shaft.x,shaft.y,shaft.z];last["blade_world"]=[blade.x,blade.y,blade.z]
	if not work.contact_surface.is_empty():
		var into=work.contact_surface.position-work.actor.global_position;into.y=0;into=into.normalized()
		last["blade_into_face_deg"]=rad_to_deg(blade.angle_to(into)) # 0 = edge points straight into the face
		last["blade_down_deg"]=rad_to_deg(asin(clampf(-blade.y,-1,1)))
		last["shaft_to_forward_deg"]=rad_to_deg(Vector3(shaft.x,0,shaft.z).normalized().angle_to(into))
