extends SceneTree
## Checkpoint 28 gathering review: bark-vs-work-surface alignment, facing, and interrupt payout.
## Usage: -- --ckpt28-prefix before|after   Rendered Forward+ run at the project's 60 Hz physics rate.
## Test-only state file; never touches player saves. Cameras/approaches are frozen in evidence/ckpt28-review-before.json.
const TREES=["PILOT_THAELUN_01","PILOT_THAELUN_02","PILOT_THAELUN_03","PILOT_THAELUN_04","PILOT_THAELUN_05","PILOT_THAELUN_06","PILOT_THAELUN_07","PILOT_THAELUN_08"]
const CAPTURE_NODES=["PILOT_THAELUN_03","PILOT_THAELUN_01","PILOT_VEYRITE_02"]
var scene
var resources
func _initialize() -> void:_run.call_deferred()
func key(code: int,pressed: bool) -> void:
	var event=InputEventKey.new();event.physical_keycode=code;event.keycode=code;event.pressed=pressed;Input.parse_input_event(event)

func _bark_faces(node: Dictionary) -> Array:
	var faces=[]
	for mi in node.growth.find_children("*","MeshInstance3D",true,false):
		if "Bark" in mi.name:faces.append({"mesh":mi.mesh.generate_triangle_mesh(),"xf":mi.global_transform})
	return faces

func _bark_distance(faces: Array,origin: Vector3,direction: Vector3) -> float:
	# Distance from origin (outside) along direction to the first bark hit; -1 when missed.
	var best=-1.0
	for f in faces:
		var inv=f.xf.affine_inverse()
		var hit=f.mesh.intersect_segment(inv*origin,inv*(origin+direction*3.0))
		if not hit.is_empty():
			var d=(f.xf*hit.position).distance_to(origin)
			if best<0 or d<best:best=d
	return best

func _run() -> void:
	var prefix="before"
	var args=OS.get_cmdline_user_args()
	if args.has("--ckpt28-prefix"):prefix=args[args.find("--ckpt28-prefix")+1]
	scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	resources=scene.starter_resources;resources.save_path="user://ckpt28_review_only.json"
	resources.inventory={};resources.xp={"SK03":0,"SK08":0};resources.depleted={}
	for node in resources.nodes:resources._set_depleted(node,false)
	scene.audio_muted=true
	for layer in scene.find_children("*","CanvasLayer",true,false):layer.visible=false
	var actor=scene.player;actor.automatic=true;actor.auto_targets=[]
	var report={"prefix":prefix,"physics_ticks_per_second":Engine.physics_ticks_per_second}
	# 1. Alignment: where the code's working surface sits relative to the real bark, 8 directions per tree.
	var alignment=[];var worst_gap=0.0
	for id in TREES:
		var node=resources.nodes.filter(func(n):return n.id==id)[0]
		var faces=_bark_faces(node)
		var rows=[]
		for k in 8:
			var a=TAU*k/8.0;var dir=Vector3(cos(a),0,sin(a))
			var stand=node.root.position+dir*.85;stand.y=scene.height_at(stand.x,stand.z)+.02
			var surface=resources._working_surface(node,stand)
			if surface.is_empty():rows.append({"angle_deg":rad_to_deg(a),"surface":"none"});continue
			var n=Vector3(surface.normal).normalized()
			# Probe along the surface normal toward the trunk: positive gap = surface floats in air in front of bark.
			var d=_bark_distance(faces,surface.position+n*.6,-n)
			var gap=(d-.6) if d>=0 else 9.0
			# Lateral miss: horizontal distance from the stand->surface line to the bark centre at that height.
			rows.append({"angle_deg":rad_to_deg(a),"gap_to_bark_m":gap,"surface_height_above_root":surface.position.y-node.root.position.y})
			worst_gap=maxf(worst_gap,absf(gap))
		alignment.append({"node":id,"rows":rows})
	report["alignment"]=alignment;report["worst_abs_surface_to_bark_m"]=worst_gap
	# 2. Interrupt payout cases at real physics rate (process-driven, injected Use key).
	var fit=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/starter-resource-fit.json"))
	var interrupts=[]
	var cases=[["walk_away_holding_use",true,false],["release_then_walk_away",false,false],["walk_away_and_return_holding_use",true,true]]
	for i in cases.size():
		var case_name=cases[i][0];var keep_held=cases[i][1];var come_back=cases[i][2]
		var node=resources.nodes[i]
		var placement=fit.approaches.filter(func(r):return r.id==node.id)[0]
		var p0=placement.clear_capsule_and_visible_face_approaches[0];var start=Vector3(p0[0],p0[1]+.05,p0[2])
		resources.inventory={};resources.xp={"SK03":0,"SK08":0};resources.require_release=false;resources._reset_action()
		actor.position=start;actor.velocity=Vector3.ZERO;actor.auto_targets=[];actor.auto_index=0;actor.done=false
		for f in 10:await physics_frame
		key(KEY_E,true)
		var t0=Time.get_ticks_msec()
		while Time.get_ticks_msec()-t0<5000:await physics_frame
		var progress_at_leave=resources.progress
		if not keep_held:key(KEY_E,false)
		var away=start+(start-node.root.position).normalized()*5.0;away.y=start.y
		actor.auto_targets=[away] if not come_back else [away,start];actor.auto_index=0;actor.done=false
		t0=Time.get_ticks_msec()
		var max_progress_after_leave=0.0
		while Time.get_ticks_msec()-t0<9000:
			await physics_frame
			if Time.get_ticks_msec()-t0>600:max_progress_after_leave=maxf(max_progress_after_leave,resources.progress)
		key(KEY_E,false);await process_frame;await process_frame
		interrupts.append({"case":case_name,"node":node.id,"progress_at_leave_s":progress_at_leave,"max_progress_after_leaving_s":max_progress_after_leave,"yield_received":resources.inventory.get(node.item,0),"xp":resources.xp.get(node.contract.gathering_skill,0),"depleted":resources.depleted.has(node.id),"final_distance_to_node_m":actor.position.distance_to(node.root.position)})
		actor.auto_targets=[];resources.depleted.erase(node.id);resources._set_depleted(node,false)
	report["interrupts"]=interrupts
	# 3. Facing while a movement input is held against the work (tiny shuffle stays under the 0.3 m cancel).
	var node=resources.nodes.filter(func(n):return n.id=="PILOT_THAELUN_03")[0]
	var stand=node.root.position+Vector3(.8,0,.25);stand.y=scene.height_at(stand.x,stand.z)+.05
	resources.inventory={};resources.require_release=false;resources._reset_action()
	actor.position=stand;actor.velocity=Vector3.ZERO;actor.auto_targets=[];actor.done=false
	for f in 10:await physics_frame
	key(KEY_E,true)
	var t1=Time.get_ticks_msec();var facing_errors=[]
	while Time.get_ticks_msec()-t1<3000:
		await RenderingServer.frame_pre_draw
		if actor.gathering_visual.working and not actor.gathering_visual.contact_surface.is_empty():
			var to=actor.gathering_visual.contact_surface.position-actor.global_position;to.y=0
			facing_errors.append(absf(wrapf(actor.visual.rotation.y-atan2(to.x,to.z),-PI,PI)))
	key(KEY_E,false);await process_frame
	report["facing_error_to_strike_point_deg_max"]=rad_to_deg(facing_errors.max()) if facing_errors.size() else null
	resources._reset_action();resources.require_release=false
	# 4. Rendered phase captures (impact + recovery) from frozen cameras: follow-camera style and side view.
	actor.set_physics_process(false);resources.set_process(false)
	var work=actor.gathering_visual
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	var frozen={}
	if prefix!="before":
		for row in JSON.parse_string(FileAccess.get_file_as_string("res://evidence/ckpt28-review-before.json")).shots:
			if row.has("image"):frozen[row.image.replace("before_","")]=row
	var shots=[]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://evidence/ckpt28-review"))
	for id in CAPTURE_NODES:
		var cnode=resources.nodes.filter(func(n):return n.id==id)[0]
		for k in [0,2,5]:
			var a=TAU*k/8.0+.3;var dir=Vector3(cos(a),0,sin(a))
			var p=cnode.root.position+dir*(.85 if cnode.item=="M_WOODCUTTING_01" else 1.2);p.y=scene.height_at(p.x,p.z)+.02
			var tag="%s_a%d"%[id.to_lower(),k]
			for row in frozen.values():
				if row.tag==tag:p=Vector3(row.approach_position[0],row.approach_position[1],row.approach_position[2]);break
			actor.position=p
			var surface=resources._working_surface(cnode,p)
			if surface.is_empty() or not resources._within_work_reach(surface,p):shots.append({"tag":tag,"skipped":"no reachable surface"});continue
			work.stop();work.update_work(0,cnode,resources._tool_for(cnode),surface)
			var clip=actor.animator.get_animation(work.WORK_CLIP)
			actor.animator.play(work.WORK_CLIP,0.0);actor.animator.advance(.2);actor.animator.speed_scale=0
			var f=cnode.root.global_position-p;f.y=0;f=f.normalized();var s=f.cross(Vector3.UP).normalized()
			var views={"follow":[p-f*3.2+s*1.1+Vector3.UP*2.0,p+f*.6+Vector3.UP*1.1,62.0,.6],"side":[p+f*.45+s*2.6+Vector3.UP*1.3,p+f*.45+Vector3.UP*1.1,50.0,.6],"bark":[p+f*.5-s*1.1+Vector3.UP*1.35,p+f*.75+Vector3.UP*1.1,45.0,.3]}
			for phase_name in {"impact":.35,"recovery":.55}:
				var phase={"impact":.35,"recovery":.55}[phase_name]
				work.clock=1.45*phase;work.contact_modifier.contact_samples=0;work.contact_modifier.max_contact_error=0.0
				actor.animator.seek(clip.length*phase,true)
				for i in 4:await process_frame
				for view in views:
					var image_key="%s_%s_%s.png"%[tag,phase_name,view]
					var eye=views[view][0];var look=views[view][1]
					if frozen.has(image_key):var r=frozen[image_key];eye=Vector3(r.camera_eye[0],r.camera_eye[1],r.camera_eye[2]);look=Vector3(r.camera_look[0],r.camera_look[1],r.camera_look[2])
					camera.fov=views[view][2];camera.near=views[view][3];camera.global_position=eye;camera.look_at(look)
					for i in 8:await process_frame
					await RenderingServer.frame_post_draw
					root.get_texture().get_image().save_png("res://evidence/ckpt28-review/"+prefix+"_"+image_key)
					var head=work.tool.to_global(Vector3(0,.45,0))
					var faces=_bark_faces(cnode) if cnode.item=="M_WOODCUTTING_01" else []
					shots.append({"image":prefix+"_"+image_key,"tag":tag,"node":id,"approach_position":[p.x,p.y,p.z],"phase":phase,"view":view,"camera_eye":[eye.x,eye.y,eye.z],"camera_look":[look.x,look.y,look.z],"contact_error_m":work.contact_modifier.max_contact_error if work.contact_modifier.contact_samples>0 else null,"surface_world":[surface.position.x,surface.position.y,surface.position.z],"head_world":[head.x,head.y,head.z]})
			actor.animator.speed_scale=1
	report["shots"]=shots
	FileAccess.open("res://evidence/ckpt28-review-%s.json"%prefix,FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	DirAccess.remove_absolute(resources.save_path)
	print("CKPT28_REVIEW prefix=",prefix," worst_gap=",worst_gap," interrupts=",JSON.stringify(interrupts)," facing=",report["facing_error_to_strike_point_deg_max"])
	scene._finish(0)
