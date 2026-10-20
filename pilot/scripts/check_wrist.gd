extends SceneTree
## Checkpoint 32 wrist gate. Poses one full cycle (24 phases) for the axe and the pick at the assisted stance
## (same setup as capture_swing_strip.gd) and reads the rendered wrist from wrist_probe_modifier.gd (last in the
## chain): flexion, ulnar/radial deviation, wrist twist, handle-to-forearm angle, blade direction vs the face,
## plus the contact error at impact. Usage: -- --wrist-prefix <name>. Output: evidence/wrist-check-<name>.json.
func _initialize() -> void:_run.call_deferred()
func _run() -> void:
	var prefix="before"
	var args=OS.get_cmdline_user_args()
	if args.has("--wrist-prefix"):prefix=args[args.find("--wrist-prefix")+1]
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	var resources=scene.starter_resources;resources.save_path="user://wrist_check_only.json"
	scene.audio_muted=true
	var actor=scene.player;actor.automatic=true;actor.auto_targets=[]
	actor.set_physics_process(false);resources.set_process(false)
	var work=actor.gathering_visual
	var probe=load("res://scripts/wrist_probe_modifier.gd").new();probe.work=work;probe.grip=work.grip_modifier;actor.rig.add_child(probe)
	var fit=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/starter-resource-fit.json"))
	var report={"prefix":prefix,"cases":[]}
	for spec in [["PILOT_THAELUN_03",0.0,.3],["PILOT_VEYRITE_02",0.0,-1.0]]:
		var node=resources.nodes.filter(func(n):return n.id==spec[0])[0]
		spec[1]=resources.assist_stance_for(node)
		var p: Vector3
		if spec[2]>=0.0:
			p=node.root.position+Vector3(cos(spec[2]),0,sin(spec[2]))*.85
		else:
			var row=fit.approaches.filter(func(r):return r.id==node.id)[0].clear_capsule_and_visible_face_approaches[0];p=Vector3(row[0],row[1],row[2])
		p.y=scene.height_at(p.x,p.z)+.02;actor.position=p
		var surface=resources._working_surface(node,p)
		var d=p-surface.position;d.y=0;p=surface.position+d.normalized()*spec[1];p.y=scene.height_at(p.x,p.z)+.02
		actor.position=p;surface=resources._working_surface(node,p)
		work.stop();work.update_work(0,node,resources._tool_for(node),surface)
		var clip=actor.animator.get_animation(work.WORK_CLIP)
		actor.animator.play(work.WORK_CLIP,0.0);actor.animator.advance(.2);actor.animator.speed_scale=0
		var rows=[];var cm=work.contact_modifier
		for i in 24:
			var phase=i/24.0
			work.clock=1.45*phase+1.45 # second cycle: drive weight fully on
			actor.animator.seek(clip.length*phase,true)
			for k in 3:await process_frame
			var row=probe.last.duplicate();row["phase"]=phase;row["forearm_roll_added_deg"]=cm.last_forearm_roll_deg if cm.wrist_style=="natural" else 0.0
			if phase>=cm.T_IMPACT and phase<=cm.T_HOLD-.01:row["contact_error_m"]=cm.last_contact_error
			rows.append(row)
		var impact=rows.filter(func(r):return r.has("contact_error_m"))
		report.cases.append({"node":node.id,"family":work.family,"stance_m":spec[1],"impact_yaw_deg":cm.last_impact_yaw_deg,"wrist_style":cm.wrist_style,"plane_deg":[cm.last_plane.x,cm.last_plane.y] if work.family=="AXE" else [90.0,90.0],"plane_grid":cm.plane_grid if work.family=="AXE" else {},"rows":rows,
			"impact_worst_contact_m":impact.map(func(r):return r.contact_error_m).max() if not impact.is_empty() else -1.0})
		work.stop()
	FileAccess.open("res://evidence/wrist-check-%s.json"%prefix,FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	for c in report.cases:
		var at=c.rows.filter(func(r):return r.phase>=.3 and r.phase<.35)
		var r=at[0] if not at.is_empty() else {}
		print("WRIST ",c.family," impact flex=",snappedf(r.get("flexion_deg",0),.1)," ulnar=",snappedf(r.get("ulnar_deg",0),.1)," twist=",snappedf(r.get("twist_deg",0),.1),
			" shaft_forearm=",snappedf(r.get("shaft_forearm_deg",0),.1)," blade_into=",snappedf(r.get("blade_into_face_deg",0),.1)," blade_down=",snappedf(r.get("blade_down_deg",0),.1)," contact=",snappedf(c.impact_worst_contact_m,.0001))
	print("WRIST_CHECK_DONE prefix=",prefix)
	scene._finish(0)
