extends SceneTree
## Checkpoint 28 frame-time measurement during live gathering (axe tree + pick rock) through the player's own
## follow camera. Rendered Forward+, vsync off, uncapped frame rate, project physics rate (60 Hz).
## Reads Godot's per-viewport GPU and CPU render timers, the frame delta, and the body modifier's own CPU cost
## (timed inside the modifier). Usage: -- --frametime-tag <name> [--body-legacy]. Test-only state; no saves.
func _initialize() -> void:_run.call_deferred()
func key(code: int,pressed: bool) -> void:
	var event=InputEventKey.new();event.physical_keycode=code;event.keycode=code;event.pressed=pressed;Input.parse_input_event(event)
func _stats(values: Array) -> Dictionary:
	if values.is_empty():return {}
	var v=values.duplicate();v.sort()
	var sum=0.0
	for x in v:sum+=x
	return {"n":v.size(),"median":v[v.size()/2],"mean":sum/v.size(),"p95":v[int(v.size()*.95)],"max":v[-1]}
func _run() -> void:
	var tag="weight"
	var args=OS.get_cmdline_user_args()
	if args.has("--frametime-tag"):tag=args[args.find("--frametime-tag")+1]
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED);Engine.max_fps=0
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	var resources=scene.starter_resources;resources.save_path="user://frametime_review_only.json"
	resources.inventory={};resources.xp={"SK03":0,"SK08":0};resources.depleted={}
	for node in resources.nodes:resources._set_depleted(node,false)
	scene.audio_muted=true
	var actor=scene.player;actor.automatic=true;actor.auto_targets=[]
	if actor.camera:actor.camera.current=true
	var vp=root.get_viewport_rid();RenderingServer.viewport_set_measure_render_time(vp,true)
	var visual=actor.gathering_visual
	var report={"tag":tag,"body_mode":visual.body_mode,"adapter":RenderingServer.get_video_adapter_name(),"rendering_method":RenderingServer.get_current_rendering_method(),"physics_ticks_per_second":Engine.physics_ticks_per_second,"vsync":"disabled","phases":{}}
	for index in [0,9]:
		var node=resources.nodes[index]
		var p=node.root.position+Vector3(1.0,0,.2);p.y=scene.height_at(p.x,p.z)+.08
		actor.position=p;actor.velocity=Vector3.ZERO;actor.yaw=atan2(-1.0,-.2)+PI
		for f in 90:await process_frame
		# Idle at the same spot first (same view), then the full gather until the node depletes.
		var idle={"gpu":[],"cpu":[],"frame":[]}
		for f in 240:
			await process_frame
			idle.gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp));idle.cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp));idle.frame.append(Performance.get_monitor(Performance.TIME_PROCESS)*1000.0)
		var work={"gpu":[],"cpu":[],"frame":[],"delta":[]}
		if visual.body_modifier:visual.body_modifier.cost_usec_total=0;visual.body_modifier.cost_calls=0
		key(KEY_E,true)
		var last=Time.get_ticks_usec();var started=Time.get_ticks_msec()
		while Time.get_ticks_msec()-started<30000:
			await process_frame
			var now=Time.get_ticks_usec()
			if visual.working and visual.contact_modifier.drive_weight>.99:
				work.gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp));work.cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp));work.delta.append((now-last)/1000.0)
			last=now
			if resources.depleted.has(node.id):break
		key(KEY_E,false);await process_frame;await process_frame
		var cost=(float(visual.body_modifier.cost_usec_total)/maxf(visual.body_modifier.cost_calls,1)) if visual.body_modifier else null
		report.phases[visual.family if visual.family!="" else str(index)]={"node":node.id,"idle_gpu_ms":_stats(idle.gpu),"idle_cpu_ms":_stats(idle.cpu),"work_gpu_ms":_stats(work.gpu),"work_cpu_render_ms":_stats(work.cpu),"work_frame_delta_ms":_stats(work.delta),"body_modifier_usec_per_call":cost,"body_modifier_calls":visual.body_modifier.cost_calls if visual.body_modifier else 0}
	FileAccess.open("res://evidence/frametime-%s.json"%tag,FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	for k in report.phases:
		var r=report.phases[k]
		print("FRAMETIME ",tag," ",k," gpu_med=",r.work_gpu_ms.get("median")," gpu_p95=",r.work_gpu_ms.get("p95")," cpu_med=",r.work_cpu_render_ms.get("median")," delta_med=",r.work_frame_delta_ms.get("median")," delta_p95=",r.work_frame_delta_ms.get("p95")," idle_gpu_med=",r.idle_gpu_ms.get("median")," body_usec=",r.body_modifier_usec_per_call," n=",r.work_gpu_ms.get("n"))
	DirAccess.remove_absolute(resources.save_path)
	print("FRAMETIME_DONE")
	scene._finish(0)
