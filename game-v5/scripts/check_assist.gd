extends SceneTree
## Checkpoint 31 gate for the assisted approach: start 1.6m from each tree at 8 angles, hold Use (injected key at
## the real physics rate), and record whether the player steps into the chopping stance, faces the trunk and the
## normal timed work starts. Also checks a movement key cancels the step. Test-only state; no saves kept.
const TREES=["PILOT_THAELUN_01","PILOT_THAELUN_02","PILOT_THAELUN_03","PILOT_THAELUN_04","PILOT_THAELUN_05","PILOT_THAELUN_06","PILOT_THAELUN_07","PILOT_THAELUN_08"]
func _initialize() -> void:_run.call_deferred()
func key(code: int,pressed: bool) -> void:
	var event=InputEventKey.new();event.physical_keycode=code;event.keycode=code;event.pressed=pressed;Input.parse_input_event(event)
func _run() -> void:
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	var resources=scene.starter_resources;resources.save_path="user://assist_check_only.json"
	resources.inventory={};resources.depleted={}
	for node in resources.nodes:resources._set_depleted(node,false)
	scene.audio_muted=true
	var actor=scene.player;actor.automatic=true;actor.auto_targets=[]
	var rows=[];var started=0;var tried=0;var worst_stance_err=0.0;var slowest=0.0
	for id in TREES:
		var node=resources.nodes.filter(func(n):return n.id==id)[0]
		for k in 8:
			var a=TAU*k/8.0+.2;var p=node.root.position+Vector3(cos(a),0,sin(a))*1.6;p.y=scene.height_at(p.x,p.z)+.05
			resources._reset_action();resources.require_release=false;resources.assist_tried_id=""
			actor.assist_cancel();actor.position=p;actor.velocity=Vector3.ZERO
			for f in 8:await physics_frame
			if resources.selected.get("id","")!=id:rows.append({"node":id,"k":k,"skipped":"not selected from here"});continue
			tried+=1
			key(KEY_E,true)
			var t0=Time.get_ticks_msec();var t_start=-1.0
			while Time.get_ticks_msec()-t0<3000:
				await physics_frame
				if t_start<0 and resources.active==id:t_start=(Time.get_ticks_msec()-t0)/1000.0
			key(KEY_E,false);await physics_frame
			var surface=resources._working_surface(node,actor.position)
			var d=actor.position-surface.position;d.y=0
			var stance_err=absf(d.length()-resources.assist_stance_for(node))
			var f=surface.position-actor.global_position;f.y=0
			var facing=rad_to_deg(absf(wrapf(actor.visual.rotation.y-atan2(f.x,f.z),-PI,PI)))
			if t_start>=0:started+=1;slowest=maxf(slowest,t_start);worst_stance_err=maxf(worst_stance_err,stance_err)
			rows.append({"node":id,"k":k,"work_started_s":t_start,"stance_m":d.length(),"facing_deg":facing})
			resources._reset_action()
	# Cancel check: a movement key during the step-in cancels it.
	var node0=resources.nodes.filter(func(n):return n.id==TREES[0])[0]
	var p0=node0.root.position+Vector3(1.6,0,0);p0.y=scene.height_at(p0.x,p0.z)+.05
	resources._reset_action();resources.require_release=false;resources.assist_tried_id="";actor.position=p0;actor.velocity=Vector3.ZERO
	actor.automatic=false
	for f in 8:await physics_frame
	key(KEY_E,true);for f in 3:await physics_frame
	key(KEY_S,true);for f in 3:await physics_frame
	var cancelled=not actor.assist_active
	key(KEY_S,false);key(KEY_E,false);actor.automatic=true
	var passed=tried>0 and started==tried and slowest<1.5 and worst_stance_err<.12 and cancelled
	FileAccess.open("res://evidence/assist-check.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":passed,"tried":tried,"work_started":started,"slowest_start_s":slowest,"worst_stance_error_m":worst_stance_err,"movement_key_cancels":cancelled,"rows":rows,"boundary":"Start 1.6m out at 8 angles per tree, injected Use at 60Hz physics. Headless. Not watched live."},"\t"))
	DirAccess.remove_absolute(resources.save_path)
	print("ASSIST_CHECK passed=",passed," tried=",tried," started=",started," slowest_s=",slowest," worst_stance_err_m=",worst_stance_err," cancel=",cancelled)
	scene._finish(0)
