extends SceneTree
const Lib=preload("res://tests/opening_test_lib.gd")
class Dummy extends Node3D:
	var id="test_target"
	var display_name="Test target"
	var hp=9999
	var max_hp=9999
	var level=10
	var state="idle"
	func targetable():return true
	func take_hit(amount, _attacker):return amount
	func stagger(_duration):pass
func _initialize():_run.call_deferred()
func _run():
	var L=Lib.new(self,"WARRIOR")
	if not await L.load_scene():_finish(L);return
	await L.choose_origin_first()
	var p=L.player();var m=L.melee();var cp=L.campaign().class_progress
	await _blade_clearance(L,p)
	cp.xp=cp.xp_for_level(10);cp.resource=100
	for node in m.node_of.values():L.campaign().state.choices["learned:"+str(node)]=true
	var target=Dummy.new();L.scene.add_child(target);target.global_position=p.global_position+Vector3(0,0,2)
	m.select(target)
	for ability in ["CL01_A01","CL01_A08","CL01_A09","CL01_A02","CL01_A10","CL01_A03"]:
		m.pending={};m.charge={};m.cooldowns={};m.gcd_ready=0.0;cp.resource=100
		target.global_position=p.global_position+Vector3(0,0,2)
		var result=m.try_use(ability)
		L.check(bool(result.ok),"commit "+ability+" "+str(result))
		L.check(p.combat_action==ability and p.animator.current_animation=="combat/"+str(p.COMBAT_CLIPS[ability]),"clip "+ability)
		var wait=3.2 if ability=="CL01_A02" else (0.7 if ability=="CL01_A08" else (1.1 if ability=="CL01_A09" else 0.85))
		await L.frames(int(wait*60))
		L.check(p.combat_action=="" and (not p.animator.current_animation.begins_with("combat/") or p.animator.current_animation=="combat/Sword_Idle"),"locomotion after "+ability+" "+p.animator.current_animation)
	m.pending={};m.gcd_ready=0;cp.resource=100;m.auto_attack=true
	await L.frames(3)
	L.check(p.combat_action=="CL01_A01","auto attack uses same committed event")
	m.auto_attack=false
	# 2026-10-30 sheathe rule: weapons show in a fight and go away once nothing nearby is targeted.
	L.check(p.combat_sword.visible and p.combat_shield.visible,"weapons drawn while fighting")
	await L.frames(60)
	target.global_position=p.global_position+Vector3(0,0,40)
	await L.frames(10)
	L.check(not p.combat_sword.visible and not p.combat_shield.visible,"weapons sheathed when the target is far away")
	_finish(L)
func _bone_point(p, name):
	return p.rig.global_transform * p.rig.get_bone_global_pose(p.rig.find_bone(name)).origin
func _segment_distance(point: Vector3, a: Vector3, b: Vector3) -> float:
	var d=b-a
	return point.distance_to(a+d*clampf((point-a).dot(d)/maxf(d.length_squared(),0.000001),0.0,1.0))
func _segments_distance(p1: Vector3, q1: Vector3, p2: Vector3, q2: Vector3) -> float:
	var d1=q1-p1;var d2=q2-p2;var r=p1-p2
	var a=d1.dot(d1);var e=d2.dot(d2);var f=d2.dot(r)
	var s=0.0;var t=0.0
	if a<0.000001:return _segment_distance(p1,p2,q2)
	if e<0.000001:return _segment_distance(p2,p1,q1)
	var b=d1.dot(d2);var c=d1.dot(r);var denom=a*e-b*b
	if denom>0.000001:s=clampf((b*f-c*e)/denom,0.0,1.0)
	t=(b*s+f)/e
	if t<0.0:t=0.0;s=clampf(-c/a,0.0,1.0)
	elif t>1.0:t=1.0;s=clampf((b-c)/a,0.0,1.0)
	return (p1+d1*s).distance_to(p2+d2*t)
func _blade_clearance(L,p):
	# Anatomical proxies in metres, following the animated bones. Point sampling is not a mesh collision test.
	var capsules=[["LeftUpperLeg","LeftLowerLeg",.115],["RightUpperLeg","RightLowerLeg",.115],
		["LeftLowerLeg","LeftFoot",.075],["RightLowerLeg","RightFoot",.075],
		["Hips","UpperChest",.19],["Neck","Head",.105],["Head","Head",.12]]
	var clips=["combat/Sword_Regular_A","combat/Sword_Block","combat/Sword_Block","combat/Sword_Regular_B","combat/Idle_Rail_Call","combat/Sword_Dash","combat/Sword_Idle","ual1/Walk",p.clip_run]
	var names=["Measured Blow","Iron Guard","Shield Turn","Sweeping Reach","Rallying Call","Driving Charge","Idle","Walk","Run"]
	var total=0;var hits=0;var failures=[];var segment_hits=0;var segment_failures=[]
	p.set_physics_process(false)
	for c in clips.size():
		var clip=clips[c];var length=p.animator.get_animation(clip).length
		p.animator.stop();p.animator.play(clip,0.0);p.animator.pause()
		for frame in range(int(ceil(length*30.0))+1):
			var t=minf(frame/30.0,length);p.animator.seek(t,true)
			await process_frame
			var hand=p.rig.global_transform*p.rig.get_bone_global_pose(p.rig.find_bone("RightHand"))
			var sword=hand*p.combat_sword.transform
			if c==6 and frame==0:
				var direction=(sword.basis*Vector3.UP).normalized()
				print("BLADE IDLE DIRECTION ",direction)
				# 2026-10-30: drawn-weapon idle is the sword-authored Sword_Idle (a ready stance); clearance is checked below, direction is only reported.
			var frame_hits=[]
			var segment_frame_hits=[]
			for capsule in capsules:
				if _segments_distance(sword*Vector3(0,.25,0),sword*Vector3(0,1.40,0),_bone_point(p,capsule[0]),_bone_point(p,capsule[1])) < capsule[2]:
					segment_frame_hits.append(str(capsule[0])+"/"+str(capsule[1]))
			for y in [.25,.83,1.40]:
				var point=sword*Vector3(0,y,0)
				for capsule in capsules:
					if _segment_distance(point,_bone_point(p,capsule[0]),_bone_point(p,capsule[1])) < capsule[2]:
						var label=str(capsule[0])+"/"+str(capsule[1])
						if not frame_hits.has(label):frame_hits.append(label)
			total+=1
			if not frame_hits.is_empty():
				hits+=1;failures.append("%s %.3f %s"%[names[c],t,",".join(frame_hits)])
			if not segment_frame_hits.is_empty():
				segment_hits+=1;segment_failures.append("%s %.3f %s"%[names[c],t,",".join(segment_frame_hits)])
	print("BLADE CLEARANCE %d/%d frames (%.2f%%): %s"%[hits,total,100.0*hits/total,"; ".join(failures)])
	print("BLADE SEGMENT %d/%d frames (%.2f%%): %s"%[segment_hits,total,100.0*segment_hits/total,"; ".join(segment_failures)])
	L.check(float(hits)/total<.02,"blade clearance below 2 percent")
	p.set_physics_process(true)
func _finish(L):
	print("WARRIOR RESULT ","PASS" if L.fails.is_empty() else "FAIL")
	quit(0 if L.fails.is_empty() else 1)
