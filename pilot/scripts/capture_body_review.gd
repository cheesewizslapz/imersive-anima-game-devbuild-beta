extends SceneTree
## Checkpoint 28 whole-body weight review captures. Rendered Forward+ run, test-only state, no saves or rewards.
## Usage: -- --body-prefix before|after|legacy   (after/legacy reuse the cameras AND approach positions frozen in
## evidence/body-review-before.json; nothing is re-derived from files that tests regenerate).
## Framing fixes from checkpoint 27: every CanvasLayer (HUD) hidden; near plane past foreground leaves; full-body
## framing tall enough for the wind-up; no hand-hugging close-ups (near-plane cuts). World-fixed cameras.
## Body measurements come from body_probe_modifier.gd, the last modifier in the chain (the rendered pose).
const APPROACHES=["PILOT_THAELUN_04","PILOT_THAELUN_01","PILOT_VEYRITE_02","PILOT_VEYRITE_01"]
const PHASES={"windup":.21,"downswing":.27,"impact":.35,"follow":.47}
func _initialize() -> void:_run.call_deferred()
func _run() -> void:
	var prefix="before"
	var args=OS.get_cmdline_user_args()
	if args.has("--body-prefix"):prefix=args[args.find("--body-prefix")+1]
	var frozen={};var frozen_approach={}
	if prefix!="before":
		var before=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/body-review-before.json"))
		for row in before.shots:frozen[row.image.replace("before_","")]=row;frozen_approach[row.approach]=row.approach_position
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	var actor=scene.player;actor.set_physics_process(false);scene.starter_resources.set_process(false);scene.audio_muted=true
	var resources=scene.starter_resources
	var work=actor.gathering_visual;var rig=actor.rig
	for layer in scene.find_children("*","CanvasLayer",true,false):layer.visible=false
	var probe=load("res://scripts/body_probe_modifier.gd").new();rig.add_child(probe)
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	var sweep=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/gathering-approach-sweep.json"))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://evidence/body-review"))
	var shots=[];var passed=true
	for id in APPROACHES:
		var node=resources.nodes.filter(func(n):return n.id==id)[0]
		var point=frozen_approach[id] if frozen_approach.has(id) else sweep.nodes.filter(func(r):return r.node==id)[0].worst_position
		var p=Vector3(point[0],point[1],point[2]);actor.position=p;actor.velocity=Vector3.ZERO
		var surface=resources._working_surface(node,p)
		if surface.is_empty() or not resources._within_work_reach(surface,p):passed=false;continue
		work.stop();work.update_work(0,node,resources._tool_for(node),surface)
		var clip=actor.animator.get_animation(work.WORK_CLIP)
		actor.animator.play(work.WORK_CLIP,0.0);actor.animator.advance(.2);actor.animator.speed_scale=0
		var f=node.root.global_position-p;f.y=0;f=f.normalized()
		var s=f.cross(Vector3.UP).normalized()
		var right=rig.global_transform*rig.get_bone_global_rest(rig.find_bone("RightUpperArm"))
		var left=rig.global_transform*rig.get_bone_global_rest(rig.find_bone("LeftUpperArm"))
		if s.dot(right.origin-left.origin)<0:s=-s
		var shoulder_rest=right.origin
		# eye, look, fov, near. side = profile from the working side; threequarter = back three-quarter, working side;
		# front = front three-quarter from the off side; shoulder = working shoulder/deltoid close-up from behind-above.
		# Full-body cameras sit 2.8 m from a point just ahead of the feet; the near plane clips everything closer
		# than 1.1 m in front of the actor (foreground leaves, trunks), and the frame spans feet to raised tool.
		var centre=p+f*.15+Vector3.UP*1.1
		var full=func(dir: Vector3,lift: float):
			var eye=centre+dir.normalized()*2.8+Vector3.UP*lift
			return [eye,centre,48.0,eye.distance_to(centre)-1.1]
		var views={
			"side":full.call(s,0.0),
			"threequarter":full.call(-f*.75+s,.35),
			"front":full.call(f*.6-s,.15),
			"shoulder":[shoulder_rest+s*.85-f*.65+Vector3.UP*.40,shoulder_rest+Vector3.UP*.12,52.0,.3]}
		for phase_name in PHASES:
			var phase=PHASES[phase_name]
			work.clock=1.45*phase;work.contact_modifier.contact_samples=0;work.contact_modifier.max_contact_error=0.0
			work.contact_modifier.reach_clamped_samples=0;work.contact_modifier.arc_reach_clamped_samples=0
			actor.animator.seek(clip.length*phase,true)
			for i in 4:await process_frame
			for view in views:
				var key="%s_%s_%s_%s.png"%[id.to_lower(),work.family.to_lower(),phase_name,view]
				var eye=views[view][0];var look=views[view][1];var fov=views[view][2];var near=views[view][3]
				if frozen.has(key):
					var row=frozen[key];eye=Vector3(row.camera_eye[0],row.camera_eye[1],row.camera_eye[2]);look=Vector3(row.camera_look[0],row.camera_look[1],row.camera_look[2]);fov=row.camera_fov;near=row.camera_near
				camera.fov=fov;camera.near=near;camera.global_position=eye;camera.look_at(look)
				for i in 10:await process_frame
				await RenderingServer.frame_post_draw
				var image=prefix+"_"+key
				root.get_texture().get_image().save_png("res://evidence/body-review/"+image)
				var head=work.tool.to_global(Vector3(0,.45,0))
				var row={"image":image,"approach":id,"approach_position":point,"tool":work.family,"phase_name":phase_name,"phase":phase,"view":view,
					"camera_eye":[eye.x,eye.y,eye.z],"camera_look":[look.x,look.y,look.z],"camera_fov":fov,"camera_near":near,
					"grip_mode":work.grip_mode,"arc_mode":work.arc_mode,"body_mode":work.get("body_mode") if work.get("body_mode") else "arm_only(checkpoint-27 code)",
					"head_height_above_feet":head.y-p.y,"head_world":[head.x,head.y,head.z],
					"contact_error_m":work.contact_modifier.max_contact_error if work.contact_modifier.contact_samples>0 else null,
					"reach_clamped_samples":work.contact_modifier.reach_clamped_samples,"arc_reach_clamped_samples":work.contact_modifier.arc_reach_clamped_samples,
					"body":probe.last.duplicate()}
				shots.append(row)
		actor.animator.speed_scale=1
	FileAccess.open("res://evidence/body-review-%s.json"%prefix,FileAccess.WRITE).store_string(JSON.stringify({"passed":passed and shots.size()==APPROACHES.size()*16,"prefix":prefix,"shots":shots,"boundary":"Static rendered poses at fixed phases with the animation player paused; four approaches (two axe, two pick), world-fixed cameras. Not live motion, not every angle, not visual acceptance."},"\t"))
	print("BODY_REVIEW prefix=",prefix," shots=",shots.size()," passed=",passed)
	print("BODY_REVIEW_DONE")
	scene._finish(0)
