extends SceneTree
## Read-only inspection for checkpoint 27: right-hand bone names/rests, tool handle cross-section
## and tool-head height across the work clip. No saves, rewards or asset writes.
func _initialize() -> void:_run.call_deferred()
func _run() -> void:
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	var actor=scene.player;actor.set_physics_process(false);scene.starter_resources.set_process(false);scene.audio_muted=true
	var rig=actor.rig;var report={"bones":[],"tools":{},"head_curve":{}}
	for i in rig.get_bone_count():
		var n=rig.get_bone_name(i)
		if n.begins_with("Right") and ("Hand" in n or "Thumb" in n or "Index" in n or "Middle" in n or "Ring" in n or "Little" in n or "Arm" in n):
			var rest=rig.get_bone_rest(i)
			report.bones.append({"name":n,"parent":rig.get_bone_name(rig.get_bone_parent(i)),"rest_origin":[rest.origin.x,rest.origin.y,rest.origin.z],"length_to_parent":rest.origin.length()})
	var work=actor.gathering_visual
	for kind in work.tools:
		var tool=work.tools[kind];var rows=[]
		for mesh in tool.find_children("*","MeshInstance3D",true,false):
			var to_tool=tool.global_transform.affine_inverse()*mesh.global_transform
			for s in mesh.mesh.get_surface_count():
				for v in mesh.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
					var p=to_tool*v
					if p.y>-.11 and p.y<.22 and absf(p.x)<.06:rows.append(p)
		var cx=0.0;var cz=0.0
		for p in rows:cx+=p.x;cz+=p.z
		cx/=maxf(rows.size(),1);cz/=maxf(rows.size(),1)
		var radius=0.0
		for p in rows:radius=maxf(radius,Vector2(p.x-cx,p.z-cz).length())
		var aabb=AABB()
		var first=true
		for mesh in tool.find_children("*","MeshInstance3D",true,false):
			var box=(tool.global_transform.affine_inverse()*mesh.global_transform)*mesh.get_aabb()
			aabb=box if first else aabb.merge(box);first=false
		var slices=[]
		for y0 in [-.1,-.05,0.0,.05,.1,.15,.2]:
			var xs=rows.filter(func(q):return absf(q.y-y0)<.03)
			if xs.is_empty():continue
			var mn=Vector2(9,9);var mx=Vector2(-9,-9)
			for q in xs:mn=Vector2(minf(mn.x,q.x),minf(mn.y,q.z));mx=Vector2(maxf(mx.x,q.x),maxf(mx.y,q.z))
			slices.append([y0,xs.size(),[mn.x,mx.x],[mn.y,mx.y]])
		report.tools[kind]={"slices_y_n_xrange_zrange":slices,"grip_band_vertices":rows.size(),"grip_center_xz":[cx,cz],"grip_radius_m":radius,"tool_aabb_pos":[aabb.position.x,aabb.position.y,aabb.position.z],"tool_aabb_size":[aabb.size.x,aabb.size.y,aabb.size.z],"tool_basis_in_hand":str(tool.transform)}
	for index in [0,9]:
		var node=scene.starter_resources.nodes[index]
		var p=node.root.position+Vector3(1.0,0,.2);p.y=scene.height_at(p.x,p.z)+.08;actor.position=p
		var surface=scene.starter_resources._working_surface(node,p)
		work.stop();work.update_work(0,node,scene.starter_resources._tool_for(node),surface)
		var clip=actor.animator.get_animation(work.WORK_CLIP);actor.animator.play(work.WORK_CLIP,0.0);actor.animator.advance(0.2);actor.animator.speed_scale=0
		var curve=[]
		for k in 21:
			var phase=k/20.0;work.clock=1.45*phase
			actor.animator.seek(clip.length*phase,true);await process_frame;await process_frame
			var head=work.tool.to_global(Vector3(0,.45,0));var hand=work.socket.global_position
			curve.append({"phase":phase,"head_y_above_feet":head.y-p.y,"hand_y_above_feet":hand.y-p.y,"gaps":work.grip_modifier.measure_gaps() if work.get("grip_modifier") else {},"grip_weight":work.grip_modifier.weight if work.get("grip_modifier") else 0})
		report.head_curve[work.family]=curve;actor.animator.speed_scale=1
	var dbg=[]
	for nm in ["RightHand","RightIndexProximal","RightIndexIntermediate","RightIndexDistal"]:
		var b=rig.find_bone(nm)
		dbg.append([nm,str(rig.get_bone_pose_position(b)),str(rig.get_bone_rest(b).origin),str(rig.get_bone_pose_scale(b)),str(rig.get_bone_pose_rotation(b)),str(work.grip_modifier.poses[work.family].get(b,"-"))])
	report["dbg"]=dbg;report["motion_scale"]=rig.motion_scale;report["rig_scale"]=str(rig.global_transform.basis.get_scale())
	if work.get("grip_modifier"):
		report["palm_normal"]=str(work.grip_modifier.palm_normal);report["handles"]=str(work.grip_modifier.handles);report["thumb_fit"]=work.grip_modifier.thumb_fit;report["finger_fit"]=work.grip_modifier.finger_fit
	print("GRIP_RIG ",JSON.stringify(report))
	scene._finish(0)
