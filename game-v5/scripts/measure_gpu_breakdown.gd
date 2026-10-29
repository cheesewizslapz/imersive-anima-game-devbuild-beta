extends SceneTree
## Checkpoint 29 diagnostic (measurement only, changes nothing permanently): where does the GPU time go at a
## gathering spot? Same view as measure_gathering_frametime.gd (axe tree PILOT_THAELUN_01, follow camera, vsync
## off, uncapped). Measures a baseline, then turns ONE rendering feature or object group off at a time,
## measures again and restores it. Output: evidence/gpu-breakdown.json. No saves, no rewards.
var vp
func _initialize() -> void:_run.call_deferred()
func _median(values: Array) -> float:
	var v=values.duplicate();v.sort();return v[v.size()/2] if v.size() else -1.0
func _measure(label: String) -> Dictionary:
	for f in 30:await process_frame
	var gpu=[];var cpu=[]
	for f in 150:
		await process_frame
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp));cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp))
	var row={"label":label,"gpu_ms_median":_median(gpu),"cpu_render_ms_median":_median(cpu),
		"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"objects":Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"vram_mb":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0}
	print("GPU_ROW ",JSON.stringify(row))
	return row
func _set_visible(nodes: Array,on: bool) -> void:
	for n in nodes:n.visible=on
func _run() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED);Engine.max_fps=0
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	scene.audio_muted=true
	var resources=scene.starter_resources;resources.save_path="user://gpu_breakdown_only.json"
	var actor=scene.player;actor.automatic=true;actor.auto_targets=[]
	if actor.camera:actor.camera.current=true
	vp=root.get_viewport_rid();RenderingServer.viewport_set_measure_render_time(vp,true)
	var node=resources.nodes[0]
	var p=node.root.position+Vector3(1.0,0,.2);p.y=scene.height_at(p.x,p.z)+.08
	actor.position=p;actor.velocity=Vector3.ZERO;actor.yaw=atan2(-1.0,-.2)+PI
	for f in 90:await process_frame
	var rows=[]
	var base=await _measure("baseline");rows.append(base)
	# Environment features (world environment and the camera's own environment, if any).
	var envs=[]
	for we in scene.find_children("*","WorldEnvironment",true,false):if we.environment:envs.append(we.environment)
	if actor.camera and actor.camera.environment:envs.append(actor.camera.environment)
	for prop in ["ssao_enabled","ssil_enabled","sdfgi_enabled","glow_enabled","volumetric_fog_enabled","ssr_enabled","fog_enabled"]:
		var changed=[]
		for env in envs:
			if env.get(prop):env.set(prop,false);changed.append(env)
		if changed.size():
			rows.append(await _measure("off:"+prop))
			for env in changed:env.set(prop,true)
	# Shadows from every light, then directional only.
	var lights=scene.find_children("*","Light3D",true,false).filter(func(l):return l.shadow_enabled and l.visible)
	if lights.size():
		for l in lights:l.shadow_enabled=false
		rows.append(await _measure("off:all_light_shadows(%d)"%lights.size()))
		for l in lights:l.shadow_enabled=true
	var omni=scene.find_children("*","OmniLight3D",true,false)+scene.find_children("*","SpotLight3D",true,false)
	omni=omni.filter(func(l):return l.visible)
	if omni.size():
		_set_visible(omni,false);rows.append(await _measure("off:omni_spot_lights(%d)"%omni.size()));_set_visible(omni,true)
	# Anti-aliasing and resolution sensitivity.
	var w=root
	var old={"msaa":w.msaa_3d,"ssaa":w.screen_space_aa,"taa":w.use_taa,"scale":w.scaling_3d_scale}
	if old.msaa!=Viewport.MSAA_DISABLED:w.msaa_3d=Viewport.MSAA_DISABLED;rows.append(await _measure("off:msaa"));w.msaa_3d=old.msaa
	if old.taa:w.use_taa=false;rows.append(await _measure("off:taa"));w.use_taa=true
	if old.ssaa!=Viewport.SCREEN_SPACE_AA_DISABLED:w.screen_space_aa=Viewport.SCREEN_SPACE_AA_DISABLED;rows.append(await _measure("off:screen_space_aa"));w.screen_space_aa=old.ssaa
	w.scaling_3d_scale=old.scale*.5;rows.append(await _measure("render_scale_half"));w.scaling_3d_scale=old.scale
	# Object groups.
	var groups={
		"multimesh_instances":scene.find_children("*","MultiMeshInstance3D",true,false),
		"particles":scene.find_children("*","GPUParticles3D",true,false)+scene.find_children("*","CPUParticles3D",true,false),
		"terrain3d":scene.find_children("*","",true,false).filter(func(n):return n.get_class()=="Terrain3D"),
		"water_named":scene.find_children("*Water*","Node3D",true,false)+scene.find_children("*water*","Node3D",true,false),
	}
	for key in groups:
		var nodes=groups[key].filter(func(n):return n is Node3D and n.visible)
		if nodes.size():
			_set_visible(nodes,false);rows.append(await _measure("off:%s(%d)"%[key,nodes.size()]));_set_visible(nodes,true)
	# Transparency: count meshes whose material uses alpha (not toggled, just counted).
	var alpha=0;var meshes=scene.find_children("*","GeometryInstance3D",true,false)
	for m in meshes:
		var mat=m.material_override
		if mat is BaseMaterial3D and mat.transparency!=BaseMaterial3D.TRANSPARENCY_DISABLED:alpha+=1
	var report={"adapter":RenderingServer.get_video_adapter_name(),"view":"PILOT_THAELUN_01 follow camera, idle","window":[w.size.x,w.size.y],
		"environments":envs.size(),"geometry_instances":meshes.size(),"alpha_override_materials":alpha,"rows":rows,
		"boundary":"Single view, single machine, features removed one at a time; savings are not additive. Measurement only."}
	for r in rows:r["gpu_saved_ms"]=base.gpu_ms_median-r.gpu_ms_median
	var out_path="res://evidence/gpu-breakdown.json"
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):out_path=a.substr(6)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out_path.get_base_dir()))
	var fh=FileAccess.open(out_path,FileAccess.WRITE)
	if fh==null:
		print("GPU RESULT FAIL (cannot write ",out_path,")");scene._finish(1);return
	fh.store_string(JSON.stringify(report,"\t"));fh.close()
	print("GPU BASELINE gpu_ms=",base.gpu_ms_median," draw_calls=",base.draw_calls," primitives=",base.primitives," adapter=",report.adapter)
	DirAccess.remove_absolute(resources.save_path)
	print("GPU_BREAKDOWN_DONE")
	print("GPU RESULT PASS (measurement only; the budget is judged by Claude, not by this job)")
	scene._finish(0)
