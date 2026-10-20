extends SceneTree
## Read-only checkpoint 28 inspection: body bone names/rests and a whole-cycle body curve (arm elevation,
## elbow height, hips/chest yaw relative to the work direction, foot drift) read inside the modifier chain.
## Usage: -- --body-tag <name>   (writes evidence/body-rig-inspect-<name>.json). No saves, rewards or asset writes.
const CASES=[["PILOT_THAELUN_04","AXE"],["PILOT_VEYRITE_02","PICK"]]
func _initialize() -> void:_run.call_deferred()
func _yaw(v: Array,f: Vector3) -> float:
	var d=Vector3(v[0],0,v[2]).normalized()
	return rad_to_deg(atan2(f.cross(d).y,f.dot(d)))
func _run() -> void:
	var tag="baseline"
	var args=OS.get_cmdline_user_args()
	if args.has("--body-tag"):tag=args[args.find("--body-tag")+1]
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	var actor=scene.player;actor.set_physics_process(false);scene.starter_resources.set_process(false);scene.audio_muted=true
	var resources=scene.starter_resources;var work=actor.gathering_visual;var rig=actor.rig
	var report={"tag":tag,"bones":[],"cases":[],"body_mode":work.get("body_mode"),"arc_mode":work.arc_mode}
	for i in rig.get_bone_count():
		var n=rig.get_bone_name(i)
		if n.begins_with("Left") or n.begins_with("Right"):
			if "Thumb" in n or "Index" in n or "Middle" in n or "Ring" in n or "Little" in n:continue
		var rest=rig.get_bone_rest(i)
		report.bones.append({"name":n,"parent":rig.get_bone_name(rig.get_bone_parent(i)) if rig.get_bone_parent(i)>=0 else "","rest_origin":[rest.origin.x,rest.origin.y,rest.origin.z]})
	var probe=load("res://scripts/body_probe_modifier.gd").new();rig.add_child(probe)
	var sweep=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/gathering-approach-sweep.json"))
	for c in CASES:
		var node=resources.nodes.filter(func(n):return n.id==c[0])[0]
		var point=sweep.nodes.filter(func(r):return r.node==c[0])[0].worst_position
		var p=Vector3(point[0],point[1],point[2]);actor.position=p
		var surface=resources._working_surface(node,p)
		work.stop();work.update_work(0,node,resources._tool_for(node),surface)
		var clip=actor.animator.get_animation(work.WORK_CLIP)
		actor.animator.play(work.WORK_CLIP,0.0);actor.animator.advance(.2);actor.animator.speed_scale=0
		var f=node.root.global_position-p;f.y=0;f=f.normalized()
		var rows=[];probe.reset_feet();probe.recording=false
		for k in 51:
			var phase=k/50.0
			work.clock=1.45*(1.0+phase)
			actor.animator.seek(clip.length*phase,true)
			await process_frame;await process_frame
			if k==0:probe.reset_feet();probe.recording=true
			var row=probe.last.duplicate();row["phase"]=phase
			row["head_height_above_feet"]=work.tool.to_global(Vector3(0,.45,0)).y-p.y
			row["hips_yaw_deg"]=_yaw(row.hips_forward,f);row["chest_yaw_deg"]=_yaw(row.chest_forward,f)
			row["chest_pitch_deg"]=rad_to_deg(asin(clampf(Vector3(row.chest_up[0],row.chest_up[1],row.chest_up[2]).dot(f),-1,1)))
			rows.append(row)
		probe.recording=false
		var windup=rows.filter(func(r):return absf(r.phase-.2)<.011 or absf(r.phase-.22)<.011)
		report.cases.append({"node":c[0],"tool":c[1],"approach":point,"rows":rows,"max_upper_arm_elevation_torso_deg":rows.map(func(r):return r.upper_arm_elevation_torso_deg).max(),"max_upper_arm_elevation_world_deg":rows.map(func(r):return r.upper_arm_elevation_world_deg).max(),"max_elbow_above_shoulder_m":rows.map(func(r):return r.elbow_above_shoulder_m).max(),"max_head_height_m":rows.map(func(r):return r.head_height_above_feet).max(),"max_foot_drift_m":probe.max_foot_slide,"contact_error_m":work.contact_modifier.max_contact_error})
		actor.animator.speed_scale=1
	FileAccess.open("res://evidence/body-rig-inspect-%s.json"%tag,FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	for c in report.cases:print("BODY_INSPECT ",tag," ",c.tool," elev_torso=",c.max_upper_arm_elevation_torso_deg," elev_world=",c.max_upper_arm_elevation_world_deg," elbow_up=",c.max_elbow_above_shoulder_m," foot_drift=",c.max_foot_drift_m," head_max=",c.max_head_height_m)
	print("BODY_INSPECT_DONE")
	scene._finish(0)
