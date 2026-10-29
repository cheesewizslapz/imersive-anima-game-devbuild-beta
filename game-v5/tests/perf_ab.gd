extends SceneTree
## GPU A/B measurement for the v5 speed pass (2026-10-28; plan docs/specs/2026-10-19-pilot-gpu-budget-plan.md).
## Measurement only: every case is switched on at runtime, measured, then switched back. Nothing is saved.
## Order per case is A/B/A/B (base, case, base, case) at BOTH gathering spots (resource nodes 0 and 9, the
## checkpoint-28 views: follow camera, idle), because one run lies (lesson). vsync off, uncapped, GPU timer.
## User args after --: --tag=<name> [--cases=none] plus any pilot perf flag (e.g. --lowpoly-plants), which
## pilot.gd reads itself when the scene is built. Output: res://evidence/perf-ab/<tag>.json.
## Prints PERF RESULT PASS when the file is written (the budget is judged by the reviewer, not by this job).
var vp
var scene
var spots := [0, 9, "house"]
var shots_dir := ""
var fixed_cam: Camera3D
var use_fixed_cam := true
var only_cases: Array = []
var shot_cases := false
var timeline_s := 0
var night := false
var sweep := false
var night := false
var sweep := false
const WARM := 60
const FRAMES := 200

func _initialize() -> void:_run.call_deferred()

func _median(v: Array) -> float:
	var s=v.duplicate();s.sort();return s[s.size()/2] if s.size() else -1.0

func _place(spot) -> void:
	var actor=scene.player
	if spot is String and spot=="house":
		# porch view: player 9 m in front of the house, facing it (same yaw rule as the tree views)
		var hp=Vector3(0,0,9.0);hp.y=scene.height_at(hp.x,hp.z)+.08
		actor.position=hp;actor.velocity=Vector3.ZERO;actor.yaw=atan2(0.0,-7.0)+PI
	else:
		var node=scene.starter_resources.nodes[spot]
		var p=node.root.position+Vector3(1.0,0,.2);p.y=scene.height_at(p.x,p.z)+.08
		actor.position=p;actor.velocity=Vector3.ZERO;actor.yaw=atan2(-1.0,-.2)+PI
	for f in 90:await process_frame
	if use_fixed_cam:
		# fixed measurement camera (lesson 2026-10-28: the follow camera lands differently each run)
		var eye: Vector3;var look: Vector3
		if spot is String and spot=="house":
			eye=Vector3(0,0,13.0);eye.y=scene.height_at(eye.x,eye.z)+2.2;look=Vector3(0,2.0,2.0)
		else:
			var n=scene.starter_resources.nodes[spot].root.position
			eye=actor.position+Vector3(3.5,2.2,.7);look=n+Vector3(0,1.5,0)
		fixed_cam.global_position=eye;fixed_cam.look_at(look,Vector3.UP);fixed_cam.current=true
		for f in 10:await process_frame

func _sample() -> Dictionary:
	for f in WARM:await process_frame
	var gpu=[];var cpu=[]
	for f in FRAMES:
		await process_frame
		gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp));cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp))
	var clk=[];OS.execute("nvidia-smi",["--query-gpu=clocks.gr,pstate","--format=csv,noheader,nounits"],clk)
	return {"gpu_clock":(clk[0].strip_edges() if clk.size() else "?"),"cpu_render_ms":_median(cpu),"gpu_ms":_median(gpu),"draw_calls":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		"primitives":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),
		"vram_mb":Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)/1048576.0}

func _group_nodes(group: String) -> Array:
	var out=[]
	for child in scene.world.get_children():
		for fragment in scene.PERF_GROUPS[group]:
			if child is Node3D and String(child.name).contains(fragment):
				out.append(child);break
	return out

func _geoms(nodes: Array) -> Array:
	var out=[]
	for n in nodes:
		if n is GeometryInstance3D:out.append(n)
		out.append_array(n.find_children("*","GeometryInstance3D",true,false))
	return out

# ---- case switches: each takes on=true to apply the change, on=false to restore it ----
func _sw_sun_shadow(on: bool) -> void:
	scene.scene_sun.shadow_enabled=not on
func _sw_shadow_distance(on: bool, d: float, old: float) -> void:
	scene.scene_sun.directional_shadow_max_distance=d if on else old
func _sw_soft_filter(on: bool) -> void:
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW if on else RenderingServer.SHADOW_QUALITY_SOFT_ULTRA)
func _sw_atlas(on: bool) -> void:
	RenderingServer.directional_shadow_atlas_set_size(2048 if on else 4096,true)
func _sw_omni(on: bool, lights: Array) -> void:
	for l in lights:l.shadow_enabled=not on
func _sw_msaa(on: bool, old: int) -> void:
	root.msaa_3d=Viewport.MSAA_DISABLED if on else old
func _sw_hide(on: bool, nodes: Array) -> void:
	for n in nodes:n.visible=not on
## Puts the pre-fix settings back (speed fix 1: MSAA 2x, house-light shadows with no distance cut-off).
func _sw_revert_fix1(on: bool, lights: Array) -> void:
	root.msaa_3d=Viewport.MSAA_2X if on else Viewport.MSAA_DISABLED
	for l in lights:l.distance_fade_enabled=not on
## Puts the pre-fix-2 values back (kitchen shadow cut-off 14 m, sun shadow distance 145 m).
func _sw_revert_fix2(on: bool, kitchen: Array) -> void:
	scene.scene_sun.directional_shadow_max_distance=145.0 if on else 60.0
	for l in kitchen:l.distance_fade_shadow=14.0 if on else 10.0
func _shot(name: String) -> void:
	if shots_dir=="":return
	await RenderingServer.frame_post_draw
	var img=root.get_texture().get_image()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(shots_dir))
	img.save_png(ProjectSettings.globalize_path(shots_dir).path_join(name+".png"))
# ---- fix 3 candidates (research docs/research/2026-10-28-godot-sun-shadow-cost.md) ----
func _sw_split(on: bool, mode: int, old: int) -> void:
	scene.scene_sun.directional_shadow_mode=mode if on else old
func _sw_double_sided(on: bool, geo: Array) -> void:
	for g in geo:g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
func _sw_vis_range(on: bool, geo: Array, end_m: float, saved: Array) -> void:
	for i in geo.size():
		var g=geo[i]
		if on:
			g.visibility_range_end=end_m if saved[i][0]<=0.0 else minf(saved[i][0],end_m);g.visibility_range_end_margin=4.0;g.visibility_range_fade_mode=GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
		else:
			g.visibility_range_end=saved[i][0];g.visibility_range_end_margin=saved[i][1];g.visibility_range_fade_mode=saved[i][2]
func _sw_lod(on: bool, v: float, old: float) -> void:
	root.mesh_lod_threshold=v if on else old
## One shared material per (mesh, surface) across all instances (research 2026-10-28 foliage LOD, rank 1).
func _sw_share(on: bool, geo: Array, saved: Array) -> void:
	if on:
		var first={}
		for g in geo:
			if not (g is MeshInstance3D) or g.mesh==null:continue
			for i in g.mesh.get_surface_count():
				var key=str(g.mesh.get_instance_id())+":"+str(i)
				var m=g.get_surface_override_material(i)
				if m==null:continue
				if not first.has(key):first[key]=m
				else:g.set_surface_override_material(i,first[key])
	else:
		for k in geo.size():
			var g=geo[k]
			if g is MeshInstance3D:
				for i in saved[k].size():g.set_surface_override_material(i,saved[k][i])
## Shadow stand-in (research 2026-10-28 foliage LOD, rank 2, runtime version): the visible tree stops casting shadows;
## an invisible copy of the same mesh casts them only, at a coarser LOD (lod_bias below 1 = simpler sooner).
var _proxies := []
func _sw_shadow_proxy(on: bool, geo: Array, bias: float) -> void:
	if on:
		for g in geo:
			if not (g is MeshInstance3D):continue
			var p=MeshInstance3D.new();p.mesh=g.mesh
			for i in g.mesh.get_surface_count():p.set_surface_override_material(i,g.get_surface_override_material(i))
			p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY;p.lod_bias=bias
			g.add_child(p);_proxies.append(p)
			g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		for p in _proxies:p.get_parent().cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON;p.queue_free()
		_proxies.clear()
## Real shadow stand-in mesh (source/build_canopy_shadow_proxy.py): 1 in 4 leaf cards, scaled 1.8x, shadows only.
func _proxy_mesh(path: String) -> Mesh:
	var inst=load(path).instantiate()
	var m=inst.find_children("*","MeshInstance3D",true,false)[0].mesh
	inst.free();return m
func _sw_shadow_proxy_mesh(on: bool, geo: Array, meshes: Dictionary) -> void:
	if on:
		for g in geo:
			var key="high_crown" if "high_crown" in g.mesh.resource_path else "canopy"
			var p=MeshInstance3D.new();p.mesh=meshes[key]
			for i in mini(g.mesh.get_surface_count(),p.mesh.get_surface_count()):p.set_surface_override_material(i,g.get_surface_override_material(i))
			p.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
			g.add_child(p);_proxies.append(p)
			g.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		for p in _proxies:p.get_parent().cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON;p.queue_free()
		_proxies.clear()
## Puts the pre-fix-4 tree shadows back: stand-ins hidden, the real trees cast again.
func _sw_revert_fix4(on: bool, standins: Array) -> void:
	for s in standins:
		s.visible=not on
		s.get_parent().cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
## House-light cases (Godot docs 2026-10-28: SHADOW_DUAL_PARABOLOID "Faster than SHADOW_CUBE, but lower-quality";
## shadow_caster_mask "The light will only cast shadows using objects in the selected layers").
func _sw_omni_mode(on: bool, lights: Array) -> void:
	for l in lights:l.omni_shadow_mode=OmniLight3D.SHADOW_DUAL_PARABOLOID if on else OmniLight3D.SHADOW_CUBE
func _sw_omni_mask(on: bool, lights: Array, foliage: Array) -> void:
	const BIT := 1 << 19
	for g in foliage:g.layers=(g.layers|BIT) if on else (g.layers&~BIT)
	for l in lights:l.shadow_caster_mask=(0xFFFFFFFF&~BIT) if on else 0xFFFFFFFF
## Kitchen light dual-paraboloid + porch lamps no shadow (keeps the lamp glow on the wall).
func _sw_kitchen_dp_porch_off(on: bool, kitchen: Array, porch: Array) -> void:
	for l in kitchen:l.omni_shadow_mode=OmniLight3D.SHADOW_DUAL_PARABOLOID if on else OmniLight3D.SHADOW_CUBE
	for l in porch:l.shadow_enabled=not on
func _sw_porch(on: bool, lights: Array) -> void:
	for l in lights:l.shadow_enabled=not on
## Puts the pre-fix-5 house lights back (kitchen cube shadows, porch lamps casting shadows).
func _sw_revert_fix5(on: bool, kitchen: Array, porch: Array) -> void:
	for l in kitchen:l.omni_shadow_mode=OmniLight3D.SHADOW_CUBE if on else OmniLight3D.SHADOW_DUAL_PARABOLOID
	for l in porch:l.shadow_enabled=on
## Hide then re-show (tests whether a visibility round trip changes later cost).
func _sw_retoggle(on: bool, nodes: Array) -> void:
	if on:
		for n in nodes:n.visible=false
		await process_frame
		for n in nodes:n.visible=true
func _sw_cast(on: bool, geo: Array, saved: Array) -> void:
	for i in geo.size():
		geo[i].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if on else saved[i]

func _cases() -> Array:
	var c=[]
	var kit5=scene.world.find_children("KitchenWarmth*","OmniLight3D",true,false).filter(func(l):return l.omni_shadow_mode==OmniLight3D.SHADOW_DUAL_PARABOLOID)
	if kit5.size():c.append(["revert_fix5",_sw_revert_fix5.bind(kit5,scene.world.find_children("PorchSeedLight*","OmniLight3D",true,false))])
	var house_lights=scene.world.find_children("*","OmniLight3D",true,false).filter(func(l):return l.shadow_enabled)
	if house_lights.size():
		c.append(["omni_dual_paraboloid",_sw_omni_mode.bind(house_lights)])
		var fol=[]
		for g in ["rosettes","fronds","carpet","ferns","background"]:fol.append_array(_geoms(_group_nodes(g)))
		for child in scene.world.get_children():
			if child is Node3D and String(child.name).begins_with("ThaelunCanopy_"):fol.append_array(_geoms([child]))
		fol.append_array(scene.world.find_children("*","MultiMeshInstance3D",true,false))
		print("PERF house_lights=",house_lights.size()," foliage_geoms=",fol.size())
		c.append(["omni_mask_no_foliage",_sw_omni_mask.bind(house_lights,fol)])
		var porch=house_lights.filter(func(l):return String(l.name).begins_with("PorchSeedLight"))
		if porch.size():c.append(["porch_shadows_off",_sw_porch.bind(porch)])
		var kit=house_lights.filter(func(l):return String(l.name).begins_with("KitchenWarmth"))
		c.append(["kitchen_dp_porch_off",_sw_kitchen_dp_porch_off.bind(kit,porch)])
	var standins=scene.world.find_children("ShadowStandIn*","MeshInstance3D",true,false)
	print("PERF shadow_standins=",standins.size())
	if standins.size():c.append(["revert_fix4",_sw_revert_fix4.bind(standins)])
	var faded=scene.world.find_children("*","OmniLight3D",true,false).filter(func(l):return l.distance_fade_enabled)
	if faded.size() and root.msaa_3d==Viewport.MSAA_DISABLED:c.append(["revert_fix1",_sw_revert_fix1.bind(faded)])
	var kitchen=scene.world.find_children("KitchenWarmth*","OmniLight3D",true,false)
	if is_equal_approx(scene.scene_sun.directional_shadow_max_distance,60.0):c.append(["revert_fix2",_sw_revert_fix2.bind(kitchen)])
	c.append(["sun_shadow_off",_sw_sun_shadow])
	var old_mode=scene.scene_sun.directional_shadow_mode
	c.append(["split_2",_sw_split.bind(DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS,old_mode)])
	c.append(["split_orthogonal",_sw_split.bind(DirectionalLight3D.SHADOW_ORTHOGONAL,old_mode)])
	var all_geo=scene.world.find_children("*","GeometryInstance3D",true,false)
	var dbl=all_geo.filter(func(g):return g.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED)
	print("PERF double_sided_casters=",dbl.size()," geometry=",all_geo.size())
	if dbl.size():c.append(["double_sided_to_on",_sw_double_sided.bind(dbl)])
	var plants=[]
	for g in ["rosettes","fronds","ferns","carpet"]:plants.append_array(_geoms(_group_nodes(g)))
	if plants.size():
		var saved=plants.map(func(m):return [m.visibility_range_end,m.visibility_range_end_margin,m.visibility_range_fade_mode])
		for d in [40.0,25.0]:c.append(["plants_range_%d"%int(d),_sw_vis_range.bind(plants,d,saved)])
	var old_lod=root.mesh_lod_threshold
	# tree groups (foliage LOD study 2026-10-28)
	for tg in [["canopy","ThaelunCanopy_"],["background","DistantNativeCanopy"]]:
		var trees=[]
		for child in scene.world.get_children():
			if child is Node3D and String(child.name).begins_with(tg[1]):trees.append(child)
		if trees.is_empty():continue
		c.append(["trees_hide_"+tg[0],_sw_hide.bind(trees)])
		var sgeo=_geoms(trees).filter(func(g):return g is MeshInstance3D and g.mesh!=null)
		c.append(["trees_share_mat_"+tg[0],_sw_share.bind(sgeo,sgeo.map(func(g):return range(g.mesh.get_surface_count()).map(func(i):return g.get_surface_override_material(i))))])
		c.append(["trees_retoggle_"+tg[0],_sw_retoggle.bind(trees)])
		if tg[0]=="canopy":
			for bias in [0.25,0.1]:c.append(["canopy_shadow_proxy_%s"%str(bias).replace(".","p"),_sw_shadow_proxy.bind(sgeo,bias)])
		var tgeo=_geoms(trees)
		c.append(["trees_noshadow_"+tg[0],_sw_cast.bind(tgeo,tgeo.map(func(m):return m.cast_shadow))])
	var big=scene.world.find_children("*","MeshInstance3D",true,false).filter(func(g):return g.mesh!=null and ("thaelun_canopy" in g.mesh.resource_path or "thaelun_high_crown" in g.mesh.resource_path))
	print("PERF canopy-type tree meshes=",big.size())
	if big.size() and ResourceLoader.exists("res://assets/adapted/thaelun_canopy_shadow.glb"):
		var pm={"canopy":_proxy_mesh("res://assets/adapted/thaelun_canopy_shadow.glb"),"high_crown":_proxy_mesh("res://assets/adapted/thaelun_high_crown_shadow.glb")}
		c.append(["shadow_standin_mesh",_sw_shadow_proxy_mesh.bind(big,pm)])
		var bg=_geoms(big);c.append(["big_trees_noshadow",_sw_cast.bind(bg,bg.map(func(m):return m.cast_shadow))])
	for v in [1.0,2.0,4.0,8.0,16.0]:c.append(["lod_threshold_%d"%int(v),_sw_lod.bind(v,old_lod)])
	var old_d=scene.scene_sun.directional_shadow_max_distance
	for d in [90.0,60.0]:c.append(["shadow_distance_%d"%int(d),_sw_shadow_distance.bind(d,old_d)])
	c.append(["shadow_soft_filter_low",_sw_soft_filter])
	c.append(["shadow_atlas_2048",_sw_atlas])
	var omni=scene.world.find_children("*","OmniLight3D",true,false).filter(func(l):return l.shadow_enabled)
	if omni.size():c.append(["omni_shadows_off",_sw_omni.bind(omni)])
	if root.msaa_3d!=Viewport.MSAA_DISABLED:c.append(["msaa_off",_sw_msaa.bind(root.msaa_3d)])
	for g in ["rosettes","fronds","carpet","ferns","background"]:
		var nodes=_group_nodes(g)
		if nodes.is_empty():continue
		c.append(["hide_"+g,_sw_hide.bind(nodes)])
		var geo=_geoms(nodes).filter(func(m):return m.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		if geo.size():c.append(["noshadowcast_"+g,_sw_cast.bind(geo,geo.map(func(m):return m.cast_shadow))])
	return c

func _run() -> void:
	var tag="run";var do_cases=true
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--tag="):tag=a.substr(6)
		elif a=="--cases=none":do_cases=false
		elif a.begins_with("--shots="):shots_dir=a.substr(8)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED);Engine.max_fps=0
	scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	scene.audio_muted=true
	var resources=scene.starter_resources;resources.save_path="user://perf_ab_only.json"
	var actor=scene.player;actor.automatic=true;actor.auto_targets=[]
	if actor.camera:actor.camera.current=true
	for a in OS.get_cmdline_user_args():
		if a=="--follow-cam":use_fixed_cam=false
		elif a.begins_with("--only="):only_cases=Array(a.substr(7).split(","))
		elif a=="--shot-cases":shot_cases=true
		elif a.begins_with("--timeline="):timeline_s=int(a.substr(11))
		elif a=="--night":night=true
		elif a=="--sweep":sweep=true
		elif a=="--night":night=true
		elif a=="--sweep":sweep=true
	fixed_cam=Camera3D.new();fixed_cam.fov=actor.camera.fov if actor.camera else 70.0;root.add_child(fixed_cam)
	vp=root.get_viewport_rid();RenderingServer.viewport_set_measure_render_time(vp,true)
	var report={"tag":tag,"adapter":RenderingServer.get_video_adapter_name(),"window":[root.size.x,root.size.y],
		"args":OS.get_cmdline_user_args(),"mesh_lod_threshold":root.mesh_lod_threshold,"msaa_3d":root.msaa_3d,"sun_shadow_distance":scene.scene_sun.directional_shadow_max_distance,"placement_hash":scene._placement_hash(),"frames_per_sample":FRAMES,"spots":{}}
	if night:
		scene.night_mode=true;scene._apply_time()
	if sweep:
		spots=range(resources.nodes.size()).map(func(i):return i)+["house"]
	report["night"]=night
	if night:
		scene.night_mode=true;scene._apply_time()
	if sweep:
		spots=range(resources.nodes.size()).map(func(i):return i)+["house"]
	report["night"]=night
	if timeline_s>0:
		# idle timeline: nothing changes; one row per 30 frames (diagnoses the bimodal base)
		await _place(0)
		var rows=[]
		var t0=Time.get_ticks_msec()
		while Time.get_ticks_msec()-t0<timeline_s*1000:
			var g=[]
			for f in 30:
				await process_frame
				g.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
			rows.append({"t":snappedf((Time.get_ticks_msec()-t0)/1000.0,.1),"gpu_ms":snappedf(_median(g),.01),
				"prims":Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME),"draws":Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
				"objects":Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),"fps":Engine.get_frames_per_second()})
		report["timeline"]=rows
		do_cases=false;spots=[]
	var cases=_cases() if do_cases else []
	if only_cases.size():cases=cases.filter(func(cs):return only_cases.has(cs[0]))
	for s in spots:
		await _place(s)
		var base=[await _sample()]
		await _shot("%s_spot%s_after"%[tag,str(s)])
		for cs in cases:
			if String(cs[0]).begins_with("revert_"):
				cs[1].call(true)
				for f in 30:await process_frame
				await _shot("%s_spot%s_%s"%[tag,str(s),cs[0]])
				cs[1].call(false)
				for f in 30:await process_frame
		var res={}
		for cs in cases:
			var vals=[]
			for rep in 2:
				cs[1].call(true);vals.append(await _sample())
				if shot_cases and rep==0:await _shot("%s_spot%s_%s"%[tag,str(s),cs[0]])
				cs[1].call(false)
				base.append(await _sample())
			res[cs[0]]=vals
		var bg=base.map(func(r):return r.gpu_ms)
		var base_med=_median(bg)
		var summary={"base_clocks":base.map(func(r):return r.gpu_clock),"base_gpu_ms_median":snappedf(base_med,.01),"base_samples":bg.map(func(x):return snappedf(x,.01)),
			"base_primitives":base[0].primitives,"base_draw_calls":base[0].draw_calls,"base_vram_mb":snappedf(base[0].vram_mb,1),"cases":{}}
		for k in res:
			var g=res[k].map(func(r):return r.gpu_ms)
			summary.cases[k]={"cpu_ms":res[k].map(func(r):return snappedf(r.cpu_render_ms,.01)),"clocks":res[k].map(func(r):return r.gpu_clock),"gpu_ms":g.map(func(x):return snappedf(x,.01)),"saved_ms":snappedf(base_med-(g[0]+g[1])/2.0,.01),
				"primitives":res[k][0].primitives,"draw_calls":res[k][0].draw_calls}
		report.spots[str(s)]=summary
		print("PERF SPOT ",s," base_gpu_ms=",snappedf(base_med,.01)," primitives=",base[0].primitives," draws=",base[0].draw_calls)
	var out="res://evidence/perf-ab/%s.json"%tag
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out.get_base_dir()))
	var fh=FileAccess.open(out,FileAccess.WRITE)
	if fh==null:
		print("PERF RESULT FAIL (cannot write ",out,")");scene._finish(1);return
	fh.store_string(JSON.stringify(report,"\t"));fh.close()
	DirAccess.remove_absolute(resources.save_path)
	print("PERF HASH ",report.placement_hash)
	print("PERF RESULT PASS ",tag)
	scene._finish(0)
