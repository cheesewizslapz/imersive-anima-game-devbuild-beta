extends Node3D
## Isolated art pilot. No campaign autoloads, original saves or world edits.

const PlayerScript=preload("res://scripts/player.gd")
var rng=RandomNumberGenerator.new()
var cfg: Dictionary
var heights: PackedFloat32Array
var n=181
var ground_origin=Vector2(-90,-90)
var world: Node3D
var player: CharacterBody3D
var camera: Camera3D
var floor_y=.229
var wood: StandardMaterial3D
var bark: StandardMaterial3D
var stone: StandardMaterial3D
var bronze: StandardMaterial3D
var roof_mat: StandardMaterial3D
var loaded: Dictionary={}
var mats: Dictionary={}
var leaf_mesh: ArrayMesh
var path_points=[Vector2(0,8),Vector2(8,14),Vector2(21,17),Vector2(32,26),Vector2(40,37),Vector2(55,45)]
var elapsed=0.0
var capture_mode=false
var verify_mode=false
var verify_interior=false
var capture_index=0
var frame=0
var frame_times: Array[float]=[]
var verify_start=Vector3.ZERO
var hud_label: Label
var canopy_pivot=Vector3.ZERO
var fan_mesh: ArrayMesh
var night_mode=false
var night_capture=false
var scene_environment: Environment
var interior_fill: OmniLight3D
var scene_sun: DirectionalLight3D
var ambience: AudioStreamPlayer
var ambience_filter: AudioEffectLowPassFilter
var audio_capture: AudioEffectCapture
var audio_muted=false
var audio_loop_wrapped=false
var audio_previous_position=0.0
var audio_energy=0.0
var audio_samples=0
var audio_peak=0.0
var audio_min_db=0.0
var audio_max_db=-80.0
var audio_proof=false
var audio_mute_toggles=0
var camera_review=false
var camera_review_index=0
var camera_case_start=0
var camera_cases=[]
var render_walk=false
var walk_capture_index=-1
var walk_captures=[]
var verify_circuit=false
var ecology_capture=false
var detail_capture=false
var native_isolated=false
var native_motion=false
var motion_samples=[]
var native_ground_capture=false
var native_capture=false
var native_diagnostic=-1
var foliage_cutout_surfaces=0
var table_capture=false
var table_triangles={}
var table_contact_records=[]
var cladding_boards=0
var trail_flora_stats={}
var forest_accents={}
var starter_resources
var resource_capture=false
var resource_dressing_nodes=[]
var resource_rosettes_lowered=0
var finishing=false
## PERF-PATCH-1 (test-only switches; defaults change nothing)
var perf_lowpoly=false
var perf_label=""
var perf_hide=[]
var perf_no_msaa=false
var perf_no_omni_shadows=false
var perf_shadow_distance=0.0
var perf_at=[]
var perf_gpu: Array[float]=[]
var perf_cpu: Array[float]=[]

func _ready() -> void:
	get_tree().auto_accept_quit=false
	rng.seed=412803
	_parse_perf_flags()
	for arg in OS.get_cmdline_user_args():
		if arg=="--capture":capture_mode=true
		if arg=="--verify":verify_mode=true
		if arg=="--verify-interior":verify_mode=true;verify_interior=true
		if arg=="--capture-night":capture_mode=true;night_capture=true;night_mode=true
		if arg=="--audio-proof":audio_proof=true
		if arg=="--camera-review":camera_review=true
		if arg=="--walk-review":render_walk=true;verify_mode=true;verify_circuit=true
		if arg=="--verify-circuit":verify_mode=true;verify_circuit=true
		if arg=="--capture-resources":capture_mode=true;resource_capture=true
		if arg=="--capture-ecology":capture_mode=true;ecology_capture=true
		if arg=="--capture-details":capture_mode=true;detail_capture=true
		if arg=="--native-isolated":native_isolated=true
		if arg=="--capture-native-motion":capture_mode=true;native_motion=true;native_capture=true
		if arg=="--capture-table":capture_mode=true;table_capture=true
		if arg=="--capture-native-ground":capture_mode=true;native_capture=true;native_ground_capture=true
		if arg=="--capture-native":capture_mode=true;native_capture=true
		if arg.begins_with("--native-probe="):
			native_diagnostic=int(arg.split("=")[1]);capture_mode=true;native_capture=true
	cfg=JSON.parse_string(FileAccess.get_file_as_string("res://data/pilot.json"))
	resource_dressing_nodes=JSON.parse_string(FileAccess.get_file_as_string("res://data/starter_resources.json")).nodes
	if FileAccess.file_exists("res://assets/adapted/thaelun-pivot.json"):
		var p=JSON.parse_string(FileAccess.get_file_as_string("res://assets/adapted/thaelun-pivot.json")).pivot_source_xyz
		canopy_pivot=Vector3(p[0],p[1],p[2])
	heights=FileAccess.get_file_as_bytes("res://data/terrain.f32").to_float32_array()
	n=int(cfg.patch_size);ground_origin=Vector2(cfg.patch_origin_local_xz[0],cfg.patch_origin_local_xz[1])
	floor_y=float(cfg.sites[0].proposed_finished_floor_y)-float(cfg.origin_world_xyz[1])
	world=Node3D.new();world.name="PilotWorld";add_child(world)
	_materials();_lighting();_terrain();_homestead();_household_detail();_interior_finish();_house_cladding();_forest();_background_forest();_native_layers();_violet_flora();_native_tree_study();_trail_ecology();_dressing();forest_accents=load("res://scripts/forest_accents.gd").new().build(self);_player();_ui();_ambience();_apply_time()
	starter_resources=load("res://scripts/starter_resources.gd").new();add_child(starter_resources);starter_resources.setup(self)
	var fp_campaign=load("res://scripts/core/campaign_state.gd").new();add_child(fp_campaign);fp_campaign.setup(self)  # first-playable S1
	var fp_opening=load("res://scripts/world/opening_mq01.gd").new();add_child(fp_opening);fp_opening.setup(self)  # first-playable S2
	var fp_mq02=load("res://scripts/world/opening_mq02.gd").new();add_child(fp_mq02);fp_mq02.setup(self)  # first-playable S3
	var fp_hud=load("res://scripts/hud/opening_hud.gd").new();add_child(fp_hud);fp_hud.setup(self)  # first-playable S4
	_apply_perf_flags()
	if native_motion and native_isolated:
		for child in world.get_children():
			if child is Node3D and child.name!="OriginalNativeTreeStudy":child.visible=false
	if capture_mode:
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;player.set_physics_process(false)
		camera=Camera3D.new();camera.name="ReviewCamera";add_child(camera);camera.current=true;camera.fov=64;camera.far=220
		_capture_pose(0)
		if native_diagnostic>=0:_capture_pose(2)
	if verify_mode:
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;player.automatic=true
		player.auto_targets=[Vector3(0,0,9),Vector3(8,0,14),Vector3(21,0,17),Vector3(32,0,26),Vector3(40,0,37),Vector3(55,0,45)]
		if verify_interior:player.auto_targets=[Vector3(0,0,9),Vector3(0,0,-1.5),Vector3(0,0,9),Vector3(8,0,14),Vector3(21,0,17),Vector3(32,0,26),Vector3(40,0,37),Vector3(55,0,45)]
		if verify_circuit:
			player.auto_targets=[Vector3(-10,0,9),Vector3(-10,0,-8),Vector3(10,0,-8),Vector3(10,0,9),Vector3(0,0,9),Vector3(0,0,-1.5),Vector3(0,0,9),Vector3(8,0,14),Vector3(21,0,17),Vector3(32,0,26),Vector3(40,0,37),Vector3(55,0,45),Vector3(40,0,37),Vector3(32,0,26),Vector3(21,0,17),Vector3(8,0,14),Vector3(0,0,9)]
		verify_start=player.position
	if camera_review:
		Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;player.automatic=true;player.auto_targets=[];_camera_review_pose(0)
	print("PILOT_READY world origin ",cfg.origin_world_xyz," | geometry nodes ",world.get_child_count())

func height_at(x: float,z: float) -> float:
	var fx=clampf(x-ground_origin.x,0,n-1.001);var fz=clampf(z-ground_origin.y,0,n-1.001)
	var ix=int(fx);var iz=int(fz);var ax=fx-ix;var az=fz-iz
	return lerpf(lerpf(heights[iz*n+ix],heights[iz*n+ix+1],ax),lerpf(heights[(iz+1)*n+ix],heights[(iz+1)*n+ix+1],ax),az)

func _material(name: String,colour: Color,rough=.85) -> StandardMaterial3D:
	var m=StandardMaterial3D.new();m.resource_name=name;m.albedo_color=colour;m.roughness=rough
	return m

func _textured(name: String,colour: Color,uv_scale=1.0) -> StandardMaterial3D:
	var m=_material(name,colour)
	var folder="res://assets/materials/"+name+"/"
	for f in DirAccess.get_files_at(folder):
		if not f.ends_with(".jpg") and not f.ends_with(".png"):continue
		if "_diff_" in f:m.albedo_texture=load(folder+f)
		elif "_nor_gl_" in f:m.normal_enabled=true;m.normal_texture=load(folder+f);m.normal_scale=.55
		elif "_arm_" in f:m.roughness_texture=load(folder+f);m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
	m.uv1_scale=Vector3(uv_scale,uv_scale,uv_scale)
	m.uv1_triplanar=true
	return m

func _materials() -> void:
	wood=_textured("dark_wood",Color(.77,.66,.49),.7)
	bark=_textured("bark_brown_02",Color(.65,.74,.57),1.5)
	roof_mat=_textured("brown_planks_03",Color(.32,.44,.33),1.5)
	stone=_textured("forest_floor",Color(.42,.47,.39),1)
	bronze=_material("Weathered native alloy",Color(.23,.29,.25),.44);bronze.metallic=.5

func _lighting() -> void:
	var env=Environment.new();env.background_mode=Environment.BG_SKY
	scene_environment=env
	var sky=Sky.new();var sm=ProceduralSkyMaterial.new()
	sm.sky_top_color=Color(.20,.38,.46);sm.sky_horizon_color=Color(.55,.67,.57)
	sm.ground_bottom_color=Color(.09,.16,.12);sm.ground_horizon_color=Color(.49,.62,.5);sky.sky_material=sm;env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_SKY;env.ambient_light_energy=.6
	env.tonemap_mode=Environment.TONE_MAPPER_FILMIC;env.tonemap_exposure=1.15
	env.ssao_enabled=true;env.ssao_radius=1.8;env.ssao_intensity=1.8
	env.volumetric_fog_enabled=true;env.volumetric_fog_density=.0055;env.volumetric_fog_albedo=Color(.55,.72,.66)
	env.volumetric_fog_length=235;env.volumetric_fog_emission=Color(.015,.022,.012)
	env.glow_enabled=true;env.glow_intensity=.35
	var we=WorldEnvironment.new();we.name="CanopyLight";we.environment=env;add_child(we)
	var sun=DirectionalLight3D.new();sun.name="FilteredMorningSun";sun.rotation_degrees=Vector3(-44,-32,0)
	scene_sun=sun
	sun.light_color=Color(1,.94,.84);sun.light_energy=2.5;sun.shadow_enabled=true
	sun.directional_shadow_max_distance=60;sun.shadow_bias=.04;sun.light_angular_distance=0;add_child(sun)
	if native_diagnostic==2:
		sun.shadow_enabled=false;env.ssao_enabled=false;env.volumetric_fog_enabled=false
	if native_diagnostic==4:sun.shadow_enabled=false
	if native_diagnostic==5:env.ssao_enabled=false
	if native_diagnostic==6:env.volumetric_fog_enabled=false
	if native_diagnostic==10:sun.light_angular_distance=0

func _apply_time() -> void:
	var sky=scene_environment.sky.sky_material as ProceduralSkyMaterial
	if night_mode:
		sky.sky_top_color=Color(.012,.025,.07);sky.sky_horizon_color=Color(.06,.11,.16)
		sky.ground_horizon_color=Color(.035,.07,.09);sky.ground_bottom_color=Color(.008,.016,.024)
		scene_environment.ambient_light_energy=.42;scene_environment.tonemap_exposure=1.1
		scene_environment.volumetric_fog_albedo=Color(.15,.29,.36);scene_environment.volumetric_fog_emission=Color(.003,.008,.014)
		scene_sun.light_color=Color(.42,.64,1);scene_sun.light_energy=.65
		if interior_fill:interior_fill.light_energy=.70
	else:
		sky.sky_top_color=Color(.20,.38,.46);sky.sky_horizon_color=Color(.55,.67,.57)
		sky.ground_horizon_color=Color(.49,.62,.5);sky.ground_bottom_color=Color(.09,.16,.12)
		scene_environment.ambient_light_energy=.6;scene_environment.tonemap_exposure=1.15
		scene_environment.volumetric_fog_albedo=Color(.55,.72,.66);scene_environment.volumetric_fog_emission=Color(.015,.022,.012)
		scene_sun.light_color=Color(1,.94,.84);scene_sun.light_energy=2.5
		if interior_fill:interior_fill.light_energy=.45

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_N:
		# Story mode owns N (learn prompt) and day/night (review 2026-10-29): the pilot toggle is off there.
		var op=get_node_or_null(^"OpeningMQ01")
		if op==null or not bool(op.get("active")):night_mode=not night_mode;_apply_time()
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_M:
		audio_muted=not audio_muted;audio_mute_toggles+=1

func _notification(what: int) -> void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST:_finish()

func _finish(code=0) -> void:
	if finishing:return
	finishing=true;set_process(false)
	if player:
		player.set_physics_process(false)
		if player.gathering_visual.feedback:player.gathering_visual.feedback.shutdown()
	if ambience:
		ambience.stop();ambience.stream=null
	# Let the server consume the stop before destroying playback resources.
	await get_tree().process_frame
	OS.delay_msec(100)
	var bus=AudioServer.get_bus_index("PilotForest")
	if bus>0:AudioServer.remove_bus(bus)
	if player and player.gathering_visual.feedback:player.gathering_visual.feedback.release_audio_bus()
	audio_capture=null;ambience_filter=null
	await get_tree().process_frame
	get_tree().quit(code)

func _ambience() -> void:
	var path="res://assets/audio/forest_ambience.wav"
	if not ResourceLoader.exists(path):return
	var stream=load(path).duplicate() as AudioStreamWAV
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD;stream.loop_begin=0;stream.loop_end=int(stream.get_length()*stream.mix_rate)
	AudioServer.add_bus();var bus=AudioServer.bus_count-1;AudioServer.set_bus_name(bus,"PilotForest")
	ambience_filter=AudioEffectLowPassFilter.new();ambience_filter.cutoff_hz=8000;AudioServer.add_bus_effect(bus,ambience_filter)
	audio_capture=AudioEffectCapture.new();audio_capture.buffer_length=.3;AudioServer.add_bus_effect(bus,audio_capture)
	ambience=AudioStreamPlayer.new();ambience.name="QuietLicensedForestBed";ambience.bus="PilotForest";ambience.stream=stream;ambience.volume_db=-28;ambience.pitch_scale=.88;add_child(ambience)
	ambience.play(maxf(0,stream.get_length()-1.0) if audio_proof else 0)
	audio_previous_position=ambience.get_playback_position()

func _update_ambience(delta: float) -> void:
	if ambience==null:return
	var listener=get_viewport().get_camera_3d().global_position
	var sheltered=absf(listener.x)<5.9 and listener.z>-4.4 and listener.z<4.4 and listener.y<floor_y+5.3
	var target=-80.0 if audio_muted else (-36.0 if sheltered else (-25.0 if night_mode else -28.0))
	ambience.volume_db=lerpf(ambience.volume_db,target,minf(1,delta*3))
	ambience_filter.cutoff_hz=lerpf(ambience_filter.cutoff_hz,2600.0 if sheltered else 8000.0,minf(1,delta*3))
	audio_min_db=minf(audio_min_db,ambience.volume_db);audio_max_db=maxf(audio_max_db,ambience.volume_db)
	var position=ambience.get_playback_position()
	if audio_previous_position-position>1:audio_loop_wrapped=true
	audio_previous_position=position
	var available=audio_capture.get_frames_available()
	if available>0:
		var buffer=audio_capture.get_buffer(available)
		for i in range(0,buffer.size(),16):
			var sample=buffer[i];audio_energy+=sample.length_squared();audio_samples+=2;audio_peak=maxf(audio_peak,maxf(absf(sample.x),absf(sample.y)))

func _path_distance(p: Vector2) -> float:
	var d=10000.0
	for i in range(path_points.size()-1):
		var a=path_points[i];var b=path_points[i+1];var v=b-a
		var q=a+v*clampf((p-a).dot(v)/v.length_squared(),0,1);d=minf(d,p.distance_to(q))
	return d

func _terrain() -> void:
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in n:
		for x in n:
			var px=ground_origin.x+x;var pz=ground_origin.y+z;var h=heights[z*n+x]
			var normal=Vector3(height_at(px-1,pz)-height_at(px+1,pz),2,height_at(px,pz-1)-height_at(px,pz+1)).normalized()
			st.set_normal(normal);st.set_uv(Vector2(px,pz)/3.5)
			var edge_noise=.22*sin(px*2.7+pz*.8)+.15*sin(pz*4.2)
			var trail=1-smoothstep(1.0,2.8,_path_distance(Vector2(px,pz))+edge_noise)
			var home=1-smoothstep(6,11,Vector2(px,pz).length())
			st.set_color(Color(maxf(trail,home*.82),0,0,1));st.add_vertex(Vector3(px,h,pz))
	for z in n-1:
		for x in n-1:
			var a=z*n+x
			for i in [a,a+1,a+n,a+1,a+n+1,a+n]:st.add_index(i)
	st.generate_tangents();var mesh=st.commit()
	var mat=ShaderMaterial.new();mat.shader=load("res://shaders/ground.gdshader")
	mat.set_shader_parameter("forest_colour",load("res://assets/materials/forest_ground_04/forest_ground_04_diff_2k.jpg"))
	mat.set_shader_parameter("forest_normal",load("res://assets/materials/forest_ground_04/forest_ground_04_nor_gl_2k.jpg"))
	mat.set_shader_parameter("path_colour",load("res://assets/materials/brown_mud_leaves_01/brown_mud_leaves_01_diff_2k.jpg"))
	mat.set_shader_parameter("path_normal",load("res://assets/materials/brown_mud_leaves_01/brown_mud_leaves_01_nor_gl_2k.jpg"))
	var mi=MeshInstance3D.new();mi.name="InstalledGroundPatch";mi.mesh=mesh;mi.material_override=mat;world.add_child(mi)
	var body=StaticBody3D.new();body.name="GroundCollision";var col=CollisionShape3D.new()
	var hs=HeightMapShape3D.new();hs.map_width=n;hs.map_depth=n;hs.map_data=heights
	col.shape=hs;col.position=Vector3(ground_origin.x+float(n-1)*.5,0,ground_origin.y+float(n-1)*.5)
	body.add_child(col);world.add_child(body)

func _mesh(mesh: Mesh,pos: Vector3,mat: Material,name: String,collision=false) -> MeshInstance3D:
	var mi=MeshInstance3D.new();mi.name=name;mi.mesh=mesh;mi.position=pos;mi.material_override=mat;world.add_child(mi)
	if collision:
		var body=StaticBody3D.new();var col=CollisionShape3D.new();col.shape=mesh.create_trimesh_shape();body.position=pos;body.add_child(col);world.add_child(body)
	return mi

func _box(pos: Vector3,size: Vector3,mat: Material,name="Timber",collision=false) -> MeshInstance3D:
	var mesh=BoxMesh.new();mesh.size=size
	return _mesh(mesh,pos,mat,name,collision)

func _tube(points: Array,radii: Array,mat: Material,name="LivingRoot",sides=10) -> MeshInstance3D:
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var length=0.0
	for i in points.size():
		if i:length+=points[i].distance_to(points[i-1])
		var tangent=(points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)]).normalized()
		var normal=tangent.cross(Vector3.UP).normalized()
		if normal.length()<.1:normal=Vector3.RIGHT
		var binormal=tangent.cross(normal).normalized()
		for j in sides+1:
			var angle=TAU*j/sides;var radial=normal*cos(angle)+binormal*sin(angle)
			st.set_normal(radial);st.set_uv(Vector2(float(j)/sides,length*.25));st.add_vertex(points[i]+radial*radii[i])
	for i in points.size()-1:
		for j in sides:
			var a=i*(sides+1)+j;var b=a+sides+1
			for q in [a,b,a+1,a+1,b,b+1]:st.add_index(q)
	st.generate_tangents();return _mesh(st.commit(),Vector3.ZERO,mat,name)

func _homestead() -> void:
	var f=floor_y
	_box(Vector3(0,f-.22,0),Vector3(12,.44,9),stone,"RaisedStonePlinth",true)
	_box(Vector3(0,f+.02,0),Vector3(11.8,.12,8.8),wood,"HouseholdFloor",true)
	# Board walls leave a real doorway at the front and framed windows.
	for x in [-6.0,6.0]:
		_box(Vector3(x,f+1.9,0),Vector3(.22,3.8,9),wood,"SideWall",true)
		for z in [-4.3,0,4.3]:_tube([Vector3(x,f,z),Vector3(x*.99,f+2,z),Vector3(x*.97,f+4.4,z)],[.22,.20,.15],bark,"CurvedStructuralPost",12)
	# The rear window is a real opening, with solid sill/pier/header collision.
	for side in [-1.0,1.0]:_box(Vector3(side*3.65,f+1.9,-4.5),Vector3(4.7,3.8,.22),wood,"BackWallPier",true)
	_box(Vector3(0,f+.65,-4.5),Vector3(2.6,1.3,.22),wood,"BackWindowSill",true)
	_box(Vector3(0,f+3.4,-4.5),Vector3(2.6,.8,.22),wood,"BackWindowHeader",true)
	var rear_glass=_material("RearWindowGlass",Color(.25,.32,.27,.24),.18);rear_glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	_box(Vector3(0,f+2.15,-4.5),Vector3(2.52,1.68,.05),rear_glass,"RearHouseholdWindow",true)
	# Close the curved gable ends, leaving the public doorway below.
	for z in [-4.51,4.51]:
		var g=SurfaceTool.new();g.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 30:
			var x1=-6.0+float(i)*12/30;var x2=-6.0+float(i+1)*12/30
			var y1=f+4.05+3.0*pow(1-absf(x1)/7.65,.72);var y2=f+4.05+3.0*pow(1-absf(x2)/7.65,.72)
			var pp=[Vector3(x1,f+3.8,z),Vector3(x2,f+3.8,z),Vector3(x1,y1,z),Vector3(x2,y2,z)]
			for j in [0,1,2,1,3,2]:g.set_uv(Vector2(pp[j].x*.3,pp[j].y*.3));g.add_vertex(pp[j])
		g.generate_normals();g.generate_tangents();var gm=wood.duplicate();gm.cull_mode=BaseMaterial3D.CULL_DISABLED;_mesh(g.commit(),Vector3.ZERO,gm,"ClosedCurvedGable")
	for x in [-4.0,4.0]:
		_box(Vector3(x,f+.65,4.5),Vector3(4,1.3,.22),wood,"FrontSill",true)
		_box(Vector3(x,f+3.45,4.5),Vector3(4,.7,.22),wood,"WindowHeader",true)
		for dx in [-1.6,1.6]:_box(Vector3(x+dx,f+2.1,4.5),Vector3(.8,1.6,.22),wood,"WindowPier",true)
	_box(Vector3(0,f+3.35,4.5),Vector3(4,.9,.24),wood,"DoorHeader",true)
	for x in [-1.35,1.35]:_box(Vector3(x,f+1.5,4.55),Vector3(.25,3.0,.35),bronze,"DoorJamb",true)
	# Close the unintended narrow bays beside the jambs, preserving the doorway.
	for side in [-1.0,1.0]:_box(Vector3(side*1.74,f+1.5,4.5),Vector3(.53,3.0,.22),wood,"DoorSideInfill",true)
	for x in [-4.0,4.0]:
		var glass=_material("AmberWindow",Color(.25,.32,.27,.24),.18);glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA;glass.emission_enabled=true;glass.emission=Color(.8,.38,.08);glass.emission_energy_multiplier=.035
		_box(Vector3(x,f+2.2,4.48),Vector3(2.35,1.75,.05),glass,"WarmHouseholdWindow")
		for dx in [-.78,0,.78]:_box(Vector3(x+dx,f+2.2,4.6),Vector3(.07,1.85,.08),bronze,"WindowMullion")
		_box(Vector3(x,f+2.2,4.61),Vector3(2.4,.08,.08),bronze,"WindowTransom")
	for z in [-4.6,-1.6,1.6,4.6]:
		var pts=[];var rs=[]
		for i in 25:
			var x=-7.4+i*14.8/24;var y=f+4.0+3.0*pow(maxf(0,1-absf(x)/7.4),.72)
			pts.append(Vector3(x,y,z));rs.append(.17)
		_tube(pts,rs,bark,"ArchedRoofRib",10)
	# Thick curved roof strips; varied board tones avoid a flat primitive roof.
	for z_index in 28:
		var z=-5.8+z_index*.43;var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 30:
			var x1=-7.65+i*15.3/30;var x2=-7.65+(i+1)*15.3/30
			var y1=f+4.05+3.0*pow(maxf(0,1-absf(x1)/7.65),.72)
			var y2=f+4.05+3.0*pow(maxf(0,1-absf(x2)/7.65),.72)
			var pts=[Vector3(x1,y1,z),Vector3(x1,y1,z+.45),Vector3(x2,y2,z),Vector3(x2,y2,z+.45)]
			for j in [0,1,2,2,1,3]:st.set_uv(Vector2(pts[j].x*.25,pts[j].z*.25));st.add_vertex(pts[j])
		st.generate_normals();st.generate_tangents();var rm=roof_mat.duplicate();rm.cull_mode=BaseMaterial3D.CULL_DISABLED;rm.albedo_color*=rng.randf_range(.86,1.12)
		_mesh(st.commit(),Vector3.ZERO,rm,"CurvedTimberRoof")
	_box(Vector3(0,f-.07,5.3),Vector3(5,.3,2.9),wood,"CoveredThreshold",true)
	for i in 3:
		_box(Vector3(0,f-.2-float(i)*.12,6.65+float(i)*.42),Vector3(4.8,.18,.45),stone,"ThresholdStep")
	var ramp_body=StaticBody3D.new();ramp_body.name="SmoothThresholdCollision"
	var ramp_col=CollisionShape3D.new();var ramp=ConvexPolygonShape3D.new();var pts=PackedVector3Array()
	for x in [-2.4,2.4]:
		for z in [6.7,8.4]:
			pts.append(Vector3(x,-.6,z));pts.append(Vector3(x,f+.09 if z<7 else height_at(x,z),z))
	ramp.points=pts;ramp_col.shape=ramp;ramp_body.add_child(ramp_col);world.add_child(ramp_body)
	# Useful interior and family staging, with table/keepsake/work areas.
	_model("res://assets/catalogue/dining_table/dining_table_2k.gltf",Vector3(-2.8,f+.12,-1),Vector3(1,1,1),0,"FamilyTable")
	_box(Vector3(3.7,f+.95,-2.5),Vector3(2.7,.16,1.1),wood,"FamilyWorkbench",true)
	for x in [2.6,4.7]:_box(Vector3(x,f+.45,-2.5),Vector3(.14,.9,.14),bronze,"WorkbenchLeg")
	_box(Vector3(-4.5,f+1.5,-3.8),Vector3(2.2,.13,.6),wood,"KeepsakeShelf")
	for x in [-4.8,-4.2]:_box(Vector3(x,f+1.76,-3.75),Vector3(.28,.4,.3),bronze,"FamilyKeepsake")
	var warmth=OmniLight3D.new();warmth.name="KitchenWarmth";warmth.position=Vector3(-1,f+2.8,1);warmth.light_color=Color(1,.62,.28);warmth.light_energy=2.1;warmth.omni_range=10;warmth.shadow_enabled=true;warmth.omni_shadow_mode=OmniLight3D.SHADOW_DUAL_PARABOLOID;warmth.distance_fade_enabled=true;warmth.distance_fade_begin=60;warmth.distance_fade_length=10;warmth.distance_fade_shadow=10;world.add_child(warmth)
	# Restrained diffuse-only local fill approximates warm floor bounce; no GI claim.
	interior_fill=OmniLight3D.new();interior_fill.name="HouseholdDiffuseBounceStudy";interior_fill.position=Vector3(-1,f+.55,.4)
	interior_fill.light_color=Color(.78,.65,.46);interior_fill.light_energy=.45;interior_fill.light_specular=0;interior_fill.omni_range=8;interior_fill.shadow_enabled=false;world.add_child(interior_fill)
	for side in [-1.0,1.0]:
		for i in 4:
			var x=side*(6.9+i*.45);var z=5.3+i*.28
			_box(Vector3(x,height_at(x,z)+.8,z),Vector3(.13,1.6,.13),bark,"GardenFencePost",true)
		_tube([Vector3(side*6.9,height_at(side*6.9,5.3)+1,5.3),Vector3(side*8.3,height_at(side*8.3,6.2)+1,6.2)],[.055,.055],wood,"GardenRail",8)

func _model(path: String,pos: Vector3,scale3: Vector3,yaw: float,name: String) -> Node3D:
	if not ResourceLoader.exists(path):return null
	if not loaded.has(path):loaded[path]=load(path)
	var node=loaded[path].instantiate()
	var wrapper=Node3D.new();wrapper.name=name;world.add_child(wrapper);wrapper.add_child(node)
	var bounds=AABB();var found=false
	for mi in node.find_children("*","MeshInstance3D",true,false):
		var box=(wrapper.global_transform.affine_inverse()*mi.global_transform)*mi.get_aabb()
		bounds=bounds.merge(box) if found else box;found=true
	var target=0.0
	if "island_tree" in path or "thaelun_" in path:target=18.0
	elif "fern_02" in path:target=.85
	elif "coast_land_rocks" in path:target=1.0
	elif "dining_table" in path:target=.88
	if found and target>0:
		if "thaelun_native" in path:node.position.y-=bounds.position.y
		elif "thaelun_" in path:node.position-=canopy_pivot
		else:node.position-=Vector3(bounds.get_center().x,bounds.position.y,bounds.get_center().z)
		var factor=target/maxf(bounds.size.y,.001);scale3*=factor
		if "coast_land_rocks" in path:node.position.y-=bounds.size.y*.38
	wrapper.position=pos;wrapper.scale=scale3;wrapper.rotation.y=yaw
	for mi in node.find_children("*","MeshInstance3D",true,false):
		mi.visibility_range_end=285;mi.visibility_range_end_margin=20
		if native_diagnostic==9 and ("thaelun_" in path or "island_tree" in path) and not "thaelun_native" in path:mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return wrapper

func _lathe(profile: Array,pos: Vector3,mat: Material,name: String) -> MeshInstance3D:
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);var sides=32
	for i in profile.size():
		for j in sides+1:
			var angle=TAU*float(j)/sides;var p=profile[i]
			st.set_uv(Vector2(float(j)/sides,p.y));st.add_vertex(Vector3(cos(angle)*p.x,p.y,sin(angle)*p.x))
	for i in profile.size()-1:
		for j in sides:
			var a=i*(sides+1)+j;var b=a+sides+1
			for q in [a,a+1,b,a+1,b+1,b]:st.add_index(q)
	st.generate_normals();st.generate_tangents();return _mesh(st.commit(),pos,mat,name)


func _seat_on_table(object: MeshInstance3D) -> void:
	var table=world.get_node("FamilyTable")
	var highest=-INF
	for mi in table.find_children("*","MeshInstance3D",true,false):
		var key=mi.mesh.get_instance_id()
		if not table_triangles.has(key):table_triangles[key]=mi.mesh.generate_triangle_mesh()
		var inv=mi.global_transform.affine_inverse()
		var hit=table_triangles[key].intersect_segment(inv*Vector3(object.position.x,floor_y+4,object.position.z),inv*Vector3(object.position.x,floor_y-.1,object.position.z))
		if not hit.is_empty():highest=maxf(highest,(mi.global_transform*hit.position).y)
	if not is_finite(highest):push_error("No table contact surface for "+object.name);return
	var old_base=object.position.y+object.mesh.get_aabb().position.y
	object.position.y=highest-object.mesh.get_aabb().position.y+.002
	table_contact_records.append({"object":object.name,"xz":[object.position.x,object.position.z],"old_gap_m":old_base-highest,"surface_y":highest,"new_base_y":object.position.y+object.mesh.get_aabb().position.y,"seating_gap_m":.002})


func _household_detail() -> void:
	var f=floor_y
	# Slightly varied face boards and deep, useful window trim.
	for side in [-1.0,1.0]:
		for i in 16:
			var x=side*4.0-1.9+float(i)*.25
			var m=wood.duplicate();m.albedo_color*=rng.randf_range(.82,1.10)
			_box(Vector3(x,f+.63,4.64),Vector3(.235,1.22,.055),m,"HandFittedFaceBoard")
		var cx=side*4.0
		for z in [4.68,4.76]:
			_box(Vector3(cx,f+1.31,z),Vector3(2.75,.14,.15),bark,"CarvedWindowSill")
			_box(Vector3(cx,f+3.12,z),Vector3(2.75,.14,.15),bark,"CarvedWindowLintel")
		for dx in [-1.3,1.3]:
			_box(Vector3(cx+dx,f+2.2,4.73),Vector3(.12,1.75,.16),bronze,"WindowFrameDepth")
		# Open shutters sit outside the passage and retain a practical hand-built scale.
		for dx in [-1.8,1.8]:
			for j in 7:_box(Vector3(cx+dx,f+1.48+j*.22,4.7),Vector3(.75,.17,.08),wood,"SlattedShutter")
		var clay=_material("Vey-clay fired vessel",Color(.16,.27,.25) if side>0 else Color(.36,.22,.16),.83)
		var x=side*4.2;var z=6.6;var y=height_at(x,z)
		_lathe([Vector2(.18,0),Vector2(.30,.07),Vector2(.40,.32),Vector2(.36,.61),Vector2(.32,.69),Vector2(.27,.69),Vector2(.30,.58)],Vector3(x,y,z),clay,"HouseholdHerbVessel")
		_native_rosette(Vector3(x,y+.55,z),.3,int(side)+2)
		var lantern=_material("Warm seed-glass",Color(.35,.21,.08),.34);lantern.emission_enabled=true;lantern.emission=Color(.9,.45,.12);lantern.emission_energy_multiplier=.7
		_lathe([Vector2(.02,0),Vector2(.16,.10),Vector2(.21,.35),Vector2(.13,.56),Vector2(.03,.64)],Vector3(side*1.7,f+2.4,4.96),lantern,"NativeSeedLantern")
		var lamp=OmniLight3D.new();lamp.name="PorchSeedLight";lamp.position=Vector3(side*1.7,f+2.75,5.18);lamp.light_color=Color(1,.60,.27);lamp.light_energy=.7;lamp.omni_range=4.5;lamp.shadow_enabled=false;lamp.distance_fade_enabled=true;lamp.distance_fade_begin=60;lamp.distance_fade_length=10;lamp.distance_fade_shadow=8.5;world.add_child(lamp)
		for j in 5:
			var a=TAU*j/5;var xx=side*1.7+cos(a)*.19;var zz=4.96+sin(a)*.19
			_tube([Vector3(xx,f+2.47,zz),Vector3(xx,f+2.92,zz)],[.012,.012],bronze,"LanternRib",6)
	# A fixed-open door makes the opening legible; future interaction is separate.
	var hinge=Node3D.new();hinge.name="OpenFamilyDoor";hinge.position=Vector3(-1.25,0,4.8);hinge.rotation.y=-PI*.48;world.add_child(hinge)
	for i in 9:
		var door=_box(Vector3(.14+float(i)*.25,f+1.45,0),Vector3(.235,2.8,.14),wood,"DoorBoard")
		world.remove_child(door);hinge.add_child(door)
	var handle=MeshInstance3D.new();var sphere=SphereMesh.new();sphere.radius=.075;sphere.height=.15
	handle.mesh=sphere;handle.material_override=bronze;handle.position=Vector3(1.95,f+1.4,.13);hinge.add_child(handle)
	# Domestic objects give the kitchen/work area its first personal details.
	var ceramic=_material("Aunali household glaze",Color(.13,.22,.24),.38)
	for i in 3:
		var vessel=_lathe([Vector2(.10,0),Vector2(.16,.08),Vector2(.15,.23),Vector2(.12,.29),Vector2(.09,.29),Vector2(.10,.23)],Vector3(-3.1+i*.37,f+1.02,-1.2),ceramic,"FamilyDrinkingVessel_"+str(i))
		_seat_on_table(vessel)
	var bowl=_lathe([Vector2(.04,0),Vector2(.17,.06),Vector2(.23,.14),Vector2(.24,.22),Vector2(.21,.22),Vector2(.18,.15)],Vector3(-2.5,f+1.02,-.8),wood,"SharedTableBowl")
	_seat_on_table(bowl)
	var cloth=_material("Packed woven travel cloth",Color(.23,.28,.18),.97)
	var pack=SphereMesh.new();pack.radius=.36;pack.height=.70;pack.radial_segments=24;pack.rings=12
	var bag=_mesh(pack,Vector3(3.3,f+1.36,-2.5),cloth,"HalfPackedTravelBag");bag.scale=Vector3(.85,1,.55)
	for dx in [-.13,.13]:_tube([Vector3(3.3+dx,f+1.1,-2.7),Vector3(3.3+dx,f+1.68,-2.7)],[.025,.025],wood,"PackBinding",6)
	for side in [-1.0,1.0]:
		var points=[];var radii=[]
		for j in 15:
			var t=float(j)/14;points.append(Vector3(side*(1.6+5.7*t),f+6.25-1.8*t+sin(t*PI)*.25,5.74));radii.append(.055)
		_tube(points,radii,bronze,"EaveCraftTrim",8)

func _interior_finish() -> void:
	var f=floor_y
	# Rear elevation and side framing remain practical, maintained household construction.
	for x in [-1.4,1.4]:_box(Vector3(x,f+2.15,-4.68),Vector3(.15,1.9,.20),bark,"RearWindowFrame")
	for y in [1.25,3.06]:_box(Vector3(0,f+y,-4.68),Vector3(2.95,.15,.23),bark,"RearWindowTrim")
	for x in [-.43,.43]:_box(Vector3(x,f+2.15,-4.7),Vector3(.06,1.7,.08),bronze,"RearWindowMullion")
	_box(Vector3(0,f+2.13,-4.71),Vector3(2.7,.06,.08),bronze,"RearWindowTransom")
	for x in [-5.5,-3.6,3.6,5.5]:_box(Vector3(x,f+1.9,-4.66),Vector3(.15,3.8,.15),bark,"RearWallUpright")
	_box(Vector3(0,f+3.8,-4.65),Vector3(12,.18,.18),bark,"RearWallPlate")
	_box(Vector3(0,f+5.15,-4.65),Vector3(.16,2.65,.18),bark,"RearGableUpright")
	for side in [-1.0,1.0]:
		_tube([Vector3(side*5.8,f+3.75,-4.65),Vector3(side*3,f+4.4,-4.65),Vector3(0,f+6.45,-4.65)],[.13,.12,.1],bark,"RearGableBrace",10)
		_tube([Vector3(side*6.18,f+.65,3.4),Vector3(side*6.18,f+2.2,.5),Vector3(side*6.18,f+3.75,-3.4)],[.11,.12,.11],bark,"SideWallBrace",10)
	# Infill the real gap between the side wall tops and curved roof undersides.
	for side in [-1.0,1.0]:
		_box(Vector3(side*6.0,f+4.48,0),Vector3(.24,1.40,9.0),wood,"UpperSideWallInfill")
		_box(Vector3(side*5.85,f+3.84,0),Vector3(.18,.22,8.9),bark,"InteriorWallPlate")
	for z in [-3.0,0.0,3.0]:
		var pts=[];var radii=[]
		for i in 25:
			var x=-5.95+float(i)*11.9/24
			pts.append(Vector3(x,f+3.87+3*pow(maxf(0,1-absf(x)/7.65),.72),z));radii.append(.11)
		_tube(pts,radii,bark,"ExposedInteriorRafter",10)
	# Seats and storage leave the central doorway-to-room route clear.
	for z in [-2.15,.15]:
		_box(Vector3(-2.8,f+.55,z),Vector3(2.3,.12,.42),wood,"FamilyBenchSeat")
		for x in [-3.65,-1.95]:_box(Vector3(x,f+.27,z),Vector3(.14,.54,.32),bark,"BenchLeg")
	var woven=_material("Household woven fibre",Color(.28,.23,.15),.98)
	_lathe([Vector2(.34,0),Vector2(.42,.08),Vector2(.46,.65),Vector2(.43,.73),Vector2(.38,.73),Vector2(.39,.63)],Vector3(4.9,f+.1,-3.6),woven,"FamilyStorageHamper")
	for j in 10:
		var a=TAU*j/10;var x=4.9+cos(a)*.44;var z=-3.6+sin(a)*.44
		_tube([Vector3(x,f+.18,z),Vector3(x,f+.79,z)],[.018,.018],wood,"HamperWeaveRib",6)
	var roll=CapsuleMesh.new();roll.radius=.22;roll.height=1.25
	var bedroll=_mesh(roll,Vector3(4.4,f+.35,2.8),woven,"RolledTravelBedding");bedroll.rotation.z=PI*.5


func _cladding_board(st: SurfaceTool,origin: Vector3,horizontal: Vector3,outward: Vector3,left: float,right: float,y: float,h: float,random: RandomNumberGenerator,vertical=Vector3.UP,depth=.032) -> void:
	var bevel=minf(.024,h*.17)
	var profile=[Vector2(-h*.5,0),Vector2(-h*.5+bevel,depth),Vector2(h*.5-bevel,depth),Vector2(h*.5,0)]
	var offset=Vector2(random.randf_range(0,17),random.randf_range(0,17))
	var tint=random.randf_range(.82,1.14)
	for i in 3:
		var bottom=profile[i];var top=profile[i+1]
		var points=[origin+horizontal*left+vertical*(y+bottom.x)+outward*bottom.y,origin+horizontal*right+vertical*(y+bottom.x)+outward*bottom.y,origin+horizontal*left+vertical*(y+top.x)+outward*top.y,origin+horizontal*right+vertical*(y+top.x)+outward*top.y]
		var uv=[Vector2(0,bottom.x*.7),Vector2((right-left)*.4,bottom.x*.7),Vector2(0,top.x*.7),Vector2((right-left)*.4,top.x*.7)]
		for index in [0,1,2,2,1,3]:
			st.set_color(Color(tint,tint*random.randf_range(.985,1.0),tint*.97,1));st.set_uv(uv[index]+offset);st.add_vertex(points[index])
	cladding_boards+=1

func _cladding_span(st: SurfaceTool,origin: Vector3,horizontal: Vector3,outward: Vector3,left: float,right: float,y: float,h: float,random: RandomNumberGenerator,vertical=Vector3.UP,depth=.032) -> void:
	var x=left
	while x<right-.04:
		var end=minf(right,x+random.randf_range(1.8,3.65))
		_cladding_board(st,origin,horizontal,outward,x+.006,end-.006,y,h,random,vertical,depth)
		x=end

func _house_cladding() -> void:
	# A single original surface adds dimensional boards over existing wall/collision
	# panels. All openings remain explicit; random joints are construction detail.
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var random=RandomNumberGenerator.new();random.seed=130124
	var spacing=.245;var height=.233
	for face in 4:
		var sign_value=1.0 if face%2==0 else -1.0
		var inward=-1.0 if face>=2 else 1.0
		var origin=Vector3(0,floor_y,sign_value*(4.365 if face>=2 else 4.635))
		var horizontal=Vector3.RIGHT*sign_value*inward;var outward=Vector3.BACK*sign_value*inward
		for row in 28:
			var y=.14+float(row)*spacing;var top=y+height*.5;var spans=[]
			if y<3.08:
				if face%2==0:
					if top<1.3:spans=[Vector2(-6,-1.5),Vector2(1.5,6)]
					elif y-height*.5>2.99:spans=[Vector2(-6,-1.5),Vector2(1.5,6)]
					else:spans=[Vector2(-6,-5.22),Vector2(-2.78,-1.5),Vector2(1.5,2.78),Vector2(5.22,6)]
				else:
					if top<1.3:spans=[Vector2(-6,6)]
					else:spans=[Vector2(-6,-1.43),Vector2(1.43,6)]
			elif top<3.8:spans=[Vector2(-6,6)]
			else:
				var half_width=6.0 if top<4.05 else minf(6,7.65*(1-pow(clampf((top-4.05)/3,0,1),1/.72)))
				if half_width>.12:spans=[Vector2(-half_width,half_width)]
			for span in spans:_cladding_span(st,origin,horizontal,outward,span.x,span.y,y,height,random)
	for inside in 2:
		for side in [-1.0,1.0]:
			var inward=-1.0 if inside else 1.0
			var origin=Vector3(side*(5.865 if inside else 6.135),floor_y,0)
			for row in 20:_cladding_span(st,origin,Vector3(0,0,-side*inward),Vector3(side*inward,0,0),-4.32 if inside else -4.48,4.32 if inside else 4.48,.14+float(row)*spacing,height,random)
	for row in 24:
		_cladding_span(st,Vector3(0,floor_y+.074,0),Vector3.RIGHT,Vector3.UP,-5.84,5.84,-4.14+float(row)*.36,.348,random,Vector3.FORWARD,.012)
	st.generate_normals();st.generate_tangents()
	var mat=ShaderMaterial.new();mat.shader=load("res://shaders/house_cladding.gdshader")
	mat.set_shader_parameter("wood_colour",load("res://assets/materials/dark_wood/dark_wood_diff_2k.jpg"))
	mat.set_shader_parameter("wood_normal",load("res://assets/materials/dark_wood/dark_wood_nor_gl_2k.jpg"))
	mat.set_shader_parameter("wood_arm",load("res://assets/materials/dark_wood/dark_wood_arm_2k.jpg"))
	_mesh(st.commit(),Vector3.ZERO,mat,"CraftedHomesteadCladding")


func _native_layers() -> void:
	var local_rng=RandomNumberGenerator.new();local_rng.seed=781236
	# Original pleated, upright fans add a second native silhouette.
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var fr=9 if perf_lowpoly else 25
	for i in fr:
		var t=float(i)/(fr-1)
		for j in 33:
			var u=float(j)/32;var angle=(u-.5)*2.1
			var radius=t*(1.0+.07*cos(u*TAU*7))
			st.set_uv(Vector2(u,t));st.add_vertex(Vector3(sin(angle)*radius,cos(angle)*radius,.19*sin(t*PI)+.035*sin(u*TAU*9)*t))
	for i in fr-1:
		for j in 32:
			var a=i*33+j
			for q in [a,a+1,a+33,a+1,a+34,a+33]:st.add_index(q)
	st.generate_normals();st.generate_tangents();fan_mesh=st.commit()
	var fanmat=ShaderMaterial.new();fanmat.shader=load("res://shaders/native_leaf.gdshader")
	fanmat.set_shader_parameter("leaf_colour",Color(.06,.21,.19));fanmat.set_shader_parameter("edge_colour",Color(.15,.33,.28))
	for p in [Vector2(-12,17),Vector2(14,25),Vector2(30,14),Vector2(33,37),Vector2(47,29),Vector2(57,51),Vector2(-22,-7),Vector2(20,-17),Vector2(-26,46)]:
		var y=height_at(p.x,p.y);var h=local_rng.randf_range(1.7,2.8)
		_tube([Vector3(p.x,y,p.y),Vector3(p.x+.14,y+h*.65,p.y),Vector3(p.x+.25,y+h,p.y)],[.11,.08,.025],bark,"VeylithFanStalk",9)
		for j in 3:
			var blade=_mesh(fan_mesh,Vector3(p.x+.15,y+h*.72+float(j)*.13,p.y),fanmat,"VeylithPleatedFan")
			blade.scale=Vector3.ONE*local_rng.randf_range(1.2,1.7);blade.rotation=Vector3(-.25+float(j)*.19,local_rng.randf_range(-.45,.45)+float(j)*.8,-.55+float(j)*.48)
	# Instanced low leaves fill irregular islands of ground instead of a planted grid.
	var low=SurfaceTool.new();low.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 5:
		var t=float(i)/4;var w=sin(t*PI)*.4
		for j in 3:
			var u=float(j)/2
			low.set_uv(Vector2(u,t));low.add_vertex(Vector3((u*2-1)*w,sin(t*PI)*.32-.1*t,t))
	for i in 4:
		for j in 2:
			var a=i*3+j
			for q in [a,a+1,a+3,a+1,a+4,a+3]:low.add_index(q)
	low.generate_normals();low.generate_tangents();var low_leaf=low.commit()
	for group in 2:
		var transforms: Array[Transform3D]=[]
		for i in 1800:
			var p=Vector2(local_rng.randf_range(-42,77),local_rng.randf_range(-27,75))
			if p.length()<11 or _path_distance(p)<2.55:continue
			var patch=sin(p.x*.19+sin(p.y*.13)*2)+cos(p.y*.24-p.x*.07)
			if patch<-.15:continue
			var center=Vector3(p.x,height_at(p.x,p.y)+.03,p.y)
			for j in 4:
				var s=local_rng.randf_range(.16,.36)
				var basis=Basis.from_euler(Vector3(local_rng.randf_range(-.15,.15),local_rng.randf()*TAU,0)).scaled(Vector3(s,s*.8,s*1.5))
				transforms.append(Transform3D(basis,center+Vector3(0,.07,0)))
		var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.mesh=low_leaf;mm.instance_count=transforms.size()
		for i in transforms.size():mm.set_instance_transform(i,transforms[i])
		var mat=ShaderMaterial.new();mat.shader=load("res://shaders/native_leaf.gdshader")
		mat.set_shader_parameter("leaf_colour",Color(.065,.16,.105) if group==0 else Color(.09,.14,.15))
		mat.set_shader_parameter("edge_colour",Color(.14,.27,.15) if group==0 else Color(.17,.23,.20))
		var leaves=MultiMeshInstance3D.new();leaves.name="IrregularNativeGroundcover";leaves.multimesh=mm;leaves.material_override=mat;leaves.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;world.add_child(leaves)


func _trail_ecology() -> void:
	# Original low folded blades: scattered by irregular ecology fields, batched
	# spatially for culling. Batch cells do not determine plant locations.
	var random=RandomNumberGenerator.new();random.seed=120781
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 9:
		var t=float(i)/8
		for j in 5:
			var u=float(j)/4;var side=u*2-1
			var width=pow(maxf(.0001,sin(t*PI)),.75)*.32
			st.set_uv(Vector2(u,t))
			st.add_vertex(Vector3(side*width,.32*sin(t*PI)+t*.18+.055*absf(side)*sin(t*PI),t))
	for i in 8:
		for j in 4:
			var a=i*5+j
			for index in [a,a+1,a+5,a+1,a+6,a+5]:st.add_index(index)
	st.generate_normals();st.generate_tangents();var blade=st.commit()
	var groups={};var accepted=0;var rejected_clearance=0;var closest=1000.0
	for i in 2600:
		var p=Vector2(random.randf_range(-8,68),random.randf_range(9,60))
		var distance=_path_distance(p)
		var boundary=2.15+.35*sin(p.x*.37+p.y*.13)
		if p.length()<12 or distance<boundary or distance>8.5:rejected_clearance+=1;continue
		var field=sin(p.x*.43+sin(p.y*.19)*2.1)+cos(p.y*.31-p.x*.14)
		if field<-.45 or random.randf()>lerpf(.95,.25,clampf((distance-3)/5.5,0,1)):continue
		var excluded=false
		for site in cfg.get("future_scene_exclusions",[]):
			if p.distance_to(Vector2(site.local_xz[0],site.local_xz[1]))<site.radius:excluded=true
		if excluded:continue
		var center=Vector3(p.x,height_at(p.x,p.y)+.015,p.y)
		var normal=Vector3(height_at(p.x-.3,p.y)-height_at(p.x+.3,p.y),.6,height_at(p.x,p.y-.3)-height_at(p.x,p.y+.3)).normalized()
		var slope=Basis(Quaternion(Vector3.UP,normal))
		var dry=i%5==0
		var key=str(floori(p.x/12))+":"+str(floori(p.y/12))+":"+str(int(dry))
		if not groups.has(key):groups[key]=[]
		var count=1 if dry else random.randi_range(3,5)
		for j in count:
			var scale_value=random.randf_range(.4,.85) if not dry else random.randf_range(.3,.65)
			var basis=slope*Basis.from_euler(Vector3(0,random.randf()*TAU,0))
			basis=basis.scaled(Vector3(scale_value,scale_value*(.08 if dry else 1),scale_value*random.randf_range(.85,1.3)))
			var colour=Color(.19,.15,.075) if dry else Color(.08,.24,.145).lerp(Color(.21,.35,.20),random.randf())
			if not dry and i%11==0:colour=Color(.16,.115,.22)
			groups[key].append([Transform3D(basis,center),colour,Color(random.randf(),0,0,1)])
		accepted+=1;closest=minf(closest,distance)
	var blades=0
	for key in groups:
		var entries=groups[key];var dry=key.ends_with(":1")
		var mm=MultiMesh.new();mm.transform_format=MultiMesh.TRANSFORM_3D;mm.use_colors=true;mm.use_custom_data=true;mm.mesh=blade;mm.instance_count=entries.size()
		for i in entries.size():
			mm.set_instance_transform(i,entries[i][0]);mm.set_instance_color(i,entries[i][1].srgb_to_linear());mm.set_instance_custom_data(i,entries[i][2])
		var mat=ShaderMaterial.new();mat.shader=load("res://shaders/trail_flora.gdshader");mat.set_shader_parameter("dry_leaf",1.0 if dry else 0.0);mat.set_shader_parameter("wind_strength",0.0 if dry else .035)
		var batch=MultiMeshInstance3D.new();batch.name="TrailEcology_"+key.replace(":","_");batch.multimesh=mm;batch.material_override=mat;batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;batch.visibility_range_end=80;world.add_child(batch)
		blades+=entries.size()
	trail_flora_stats={"clusters":accepted,"blades":blades,"batches":groups.size(),"triangles_per_blade":64,"nearest_center_to_path_m":closest,"rejected_clearance_or_range":rejected_clearance,"scope":"Decorative original foliage/litter; no resources or harvesting; center exclusions retain route and future sites."}


func _native_tree_study() -> void:
	var path="res://assets/adapted/thaelun_native_specimen.glb"
	if not ResourceLoader.exists(path):return
	var y=height_at(72,53)
	var tree=_model(path,Vector3(72,y-.08,53),Vector3(1.4,1.4,1.4),.35,"OriginalNativeTreeStudy")
	for mi in tree.find_children("*","MeshInstance3D",true,false):
		var mat=ShaderMaterial.new()
		if "Bark" in mi.name:
			mat.shader=load("res://shaders/native_bark.gdshader")
			mat.set_shader_parameter("bark_detail",load("res://assets/materials/bark_brown_02/bark_brown_02_diff_2k.jpg"))
			mat.set_shader_parameter("bark_surface",load("res://assets/materials/bark_brown_02/bark_brown_02_arm_2k.jpg"))
			if "--native-flat" in OS.get_cmdline_user_args():mat.set_shader_parameter("flat_diagnostic",true)
			if native_diagnostic in [1,2]:mat.set_shader_parameter("unlit_diagnostic",true)
			if native_diagnostic==3:mat.set_shader_parameter("flat_diagnostic",true)
		else:
			mat.shader=load("res://shaders/native_leaf.gdshader");mat.set_shader_parameter("leaf_colour",Color(.095,.37,.235));mat.set_shader_parameter("edge_colour",Color(.25,.49,.31))
			mat.set_shader_parameter("leaf_roughness",.64);mat.set_shader_parameter("backlight_strength",.52)
			mat.set_shader_parameter("vertex_tint_strength",1.0)
		mi.material_override=mat
		if native_diagnostic==8 or (native_diagnostic==7 and "Bark" in mi.name):mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var body=StaticBody3D.new();body.name="NativeSpecimenTrunkCollision";body.position=Vector3(72,y+4,53)
	var col=CollisionShape3D.new();var shape=CylinderShape3D.new();shape.height=8;shape.radius=1.45;col.shape=shape;body.add_child(col);world.add_child(body)

func _violet_flora() -> void:
	# Decorative cup-flower study, not a gathering node or a canonical resource assignment.
	var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cr=9 if perf_lowpoly else 25
	for i in cr:
		var t=float(i)/(cr-1);var radius=.065+.51*pow(t,1.65)
		for j in 33:
			var u=float(j)/32;var a=TAU*u;var r=radius*(1+.035*sin(a*9)*t)
			var y=t*1.15+sin(a*4)*.12*pow(t,5)
			st.set_uv(Vector2(u,t));st.add_vertex(Vector3(cos(a)*r+.27*t*t,y,sin(a)*r))
	for i in cr-1:
		for j in 32:
			var a=i*33+j
			for q in [a,a+1,a+33,a+1,a+34,a+33]:st.add_index(q)
	st.generate_normals();st.generate_tangents();var cup_mesh=st.commit()
	var local_rng=RandomNumberGenerator.new();local_rng.seed=9183
	var leaf_mat=ShaderMaterial.new();leaf_mat.shader=load("res://shaders/native_leaf.gdshader")
	leaf_mat.set_shader_parameter("leaf_colour",Color(.10,.08,.16));leaf_mat.set_shader_parameter("edge_colour",Color(.22,.18,.27))
	var stem_mat=_material("Violet study fleshy stalk",Color(.16,.13,.23),.61)
	for entry in [Vector3(-10,0,5),Vector3(-9,0,2.5),Vector3(11,0,19),Vector3(16,0,29),Vector3(28,0,34),Vector3(31,0,41),Vector3(46,0,32),Vector3(57,0,58),Vector3(-18,0,27)]:
		var ground=height_at(entry.x,entry.z);var small=entry.x<0 and entry.z<10
		for j in 3:
			var a=float(j)*TAU/3+local_rng.randf_range(-.4,.4);var reach=.2+float(j)*.25
			var base=Vector3(entry.x+cos(a)*reach,ground,entry.z+sin(a)*reach)
			base.y=height_at(base.x,base.z)
			var h=local_rng.randf_range(.65,1.55)*(.6 if small else 1.0)
			var tip=base+Vector3(cos(a)*.28,h,sin(a)*.28)
			_tube([base,base+Vector3(0,h*.5,0),tip],[.075,.052,.035],stem_mat,"VioletCupStudyStalk",9)
			var mat=ShaderMaterial.new();mat.shader=load("res://shaders/violet_cup.gdshader");mat.set_shader_parameter("phase",local_rng.randf()*TAU)
			var cup=_mesh(cup_mesh,tip,mat,"VioletCupStudy")
			cup.scale=Vector3.ONE*local_rng.randf_range(.7,1.2)*(.65 if small else 1.0);cup.rotation=Vector3(.17,local_rng.randf()*TAU,.12)
			for k in 3:
				var leaf=_mesh(leaf_mesh,base+Vector3(0,h*.3,0),leaf_mat,"VioletStudyBasalLeaf")
				leaf.scale=Vector3(.5,.5,1.1)*(.65 if small else 1.0);leaf.rotation=Vector3(-.3,float(k)*TAU/3+a,0)

func _background_forest() -> void:
	var path="res://assets/adapted/thaelun_background.glb"
	if not ResourceLoader.exists(path):return
	var placed=[];var attempts=0
	while placed.size()<190 and attempts<2400:
		attempts+=1;var p=Vector2(rng.randf_range(-122,160),rng.randf_range(-122,160))
		if p.x>-30 and p.x<70 and p.y>-22 and p.y<65:continue
		var blocked=false
		for other in placed:
			if p.distance_to(other)<8.5:blocked=true;break
		for site in cfg.get("future_scene_exclusions",[]):
			if p.distance_to(Vector2(site.local_xz[0],site.local_xz[1]))<site.radius:blocked=true
		if blocked:continue
		placed.append(p);var s=rng.randf_range(.8,1.55)
		var chosen="res://assets/adapted/thaelun_high_crown.glb" if placed.size()%7==0 and p.length()<100 else path
		var node=_model(chosen,Vector3(p.x,height_at(p.x,p.y)-.1,p.y),Vector3(s,s*rng.randf_range(1.05,1.35),s),rng.randf()*TAU,"DistantNativeCanopy")
		_adapt_plant(node,Color(.64,.85,.66))
		_shadow_standin(node)
		if p.length()>120:
			for mi in node.find_children("*","MeshInstance3D",true,false):mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Foreground layers frame the route without covering its walking clearance.
	for i in 90:
		var p=Vector2(rng.randf_range(-47,79),rng.randf_range(-20,77))
		if p.length()<12 or _path_distance(p)<4:continue
		_native_rosette(Vector3(p.x,height_at(p.x,p.y),p.y),rng.randf_range(.3,.75),i)
	for entry in [Vector3(13,0,24),Vector3(28,0,38),Vector3(42,0,16),Vector3(54,0,57)]:
		if _path_distance(Vector2(entry.x,entry.z))>5:
			_native_rosette(Vector3(entry.x,height_at(entry.x,entry.z),entry.z),2.0,int(entry.x))

## Speed fix 5 (2026-10-28): kitchen light uses dual-paraboloid shadows; porch lamps cast none (keeps their wall glow).
## Speed fix 4 (2026-10-28): big canopy-type trees cast their shadow from a stand-in mesh with 1 in 4 leaf cards
## (source/build_canopy_shadow_proxy.py; research docs/research/2026-10-28-foliage-lod-trees.md). The visible tree casts
## no shadow; the stand-in is shadow-only and reuses the tree's adapted materials. Off with --no-shadow-standin.
var shadow_standin_meshes={}
func _shadow_standin(node: Node3D) -> void:
	if node==null or "--no-shadow-standin" in OS.get_cmdline_user_args():return
	for mi in node.find_children("*","MeshInstance3D",true,false):
		if mi.mesh==null:continue
		var key="high_crown" if "thaelun_high_crown" in mi.mesh.resource_path else ("canopy" if "thaelun_canopy" in mi.mesh.resource_path else "")
		var path="res://assets/adapted/thaelun_%s_shadow.glb"%key
		if key=="" or not ResourceLoader.exists(path):continue
		if not shadow_standin_meshes.has(key):
			var inst=load(path).instantiate();shadow_standin_meshes[key]=inst.find_children("*","MeshInstance3D",true,false)[0].mesh;inst.free()
		var s=MeshInstance3D.new();s.name="ShadowStandIn";s.mesh=shadow_standin_meshes[key]
		for i in mini(mi.mesh.get_surface_count(),s.mesh.get_surface_count()):s.set_surface_override_material(i,mi.get_active_material(i))
		s.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY;mi.add_child(s)
		mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _adapt_plant(node: Node3D,tint: Color,wind=.06) -> void:
	if node==null:return
	for mi in node.find_children("*","MeshInstance3D",true,false):
		for i in mi.mesh.get_surface_count():
			var old=mi.get_active_material(i)
			if old is StandardMaterial3D:
				var mat=old.duplicate();mat.albedo_color*=tint;mat.roughness=.72;mat.metallic=0
				mat.cull_mode=BaseMaterial3D.CULL_DISABLED
				# Scanned leaf cards were imported as BLEND, which dithered their shadows.
				# Treat their alpha as cutout coverage while retaining the original source.
				if "leaves" in old.resource_name.to_lower():
					mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR;mat.alpha_scissor_threshold=.35
					foliage_cutout_surfaces+=1
				mi.set_surface_override_material(i,mat)
				if old.albedo_texture and "native" in node.scene_file_path:
					var sm=ShaderMaterial.new();sm.shader=load("res://shaders/foliage.gdshader");sm.set_shader_parameter("leaf_texture",old.albedo_texture);sm.set_shader_parameter("tint",tint);sm.set_shader_parameter("wind_strength",wind);mi.set_surface_override_material(i,sm)

func _tree(x: float,z: float,scale_value: float,index: int) -> void:
	var y=height_at(x,z)
	var path="res://assets/adapted/thaelun_canopy.glb" if ResourceLoader.exists("res://assets/adapted/thaelun_canopy.glb") else "res://assets/catalogue/island_tree_02/island_tree_02_2k.gltf"
	if index%4==1 and ResourceLoader.exists("res://assets/adapted/thaelun_high_crown.glb"):path="res://assets/adapted/thaelun_high_crown.glb"
	var tree=_model(path,Vector3(x,y-.12,z),Vector3(scale_value,scale_value*1.3,scale_value),rng.randf()*TAU,"ThaelunCanopy_"+str(index))
	_adapt_plant(tree,Color(.70,.91,.76))
	_shadow_standin(tree)
	# Added original buttress roots change the silhouette and seat the adapted trunk.
	for j in 5:
		var a=TAU*j/5+rng.randf_range(-.2,.2);var length=scale_value*rng.randf_range(1.4,2.1)
		var end=Vector3(x+cos(a)*length,0,z+sin(a)*length);end.y=height_at(end.x,end.z)-.05
		_tube([Vector3(x,y+3.5,z),Vector3(x+cos(a)*length*.35,y+.9,z+sin(a)*length*.35),end],[.7,.5,.03],bark,"NativeButtress",12)
	var body=StaticBody3D.new();body.position=Vector3(x,y+3,z);var c=CollisionShape3D.new();var shape=CylinderShape3D.new();shape.radius=1.8*scale_value;shape.height=6;c.shape=shape;body.add_child(c);world.add_child(body)
	for j in 3:
		var xx=x+rng.randf_range(-4,4);var zz=z+rng.randf_range(-4,4)
		var top=y+15+rng.randf()*5;var length=rng.randf_range(4,8)
		_tube([Vector3(xx,top,zz),Vector3(xx+.3,top-length*.4,zz+.4),Vector3(xx-.2,top-length,zz+.6)],[.05,.035,.008],bark,"HangingVine",7)

func _resource_footing(pos: Vector3,size_value: float) -> float:
	# Flatten existing low foliage softly, instead of cutting circular bare holes.
	if pos.y-height_at(pos.x,pos.z)>.25:return 0.0
	var influence=0.0
	for entry in resource_dressing_nodes:
		var offset=Vector2(pos.x-entry.xz[0],pos.z-entry.xz[1])
		var edge=.95+size_value*.85+.14*sin(atan2(offset.y,offset.x)*3+float(entry.xz[0])*.1)
		influence=maxf(influence,1.0-smoothstep(edge-.45,edge+.2,offset.length()))
	return influence

func _native_rosette(pos: Vector3,s: float,seed_index: int) -> void:
	var footing=_resource_footing(pos,s)
	if footing>.15:resource_rosettes_lowered+=1
	if leaf_mesh==null:
		var st=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rr=13 if perf_lowpoly else 33;var rc=7 if perf_lowpoly else 17
		for i in rr:
			var t=float(i)/(rr-1);var width=pow(maxf(sin(PI*t),.001),.72)*.42
			for j in rc:
				var u=float(j)/(rc-1);var x=(u*2-1)*width
				var y=.46*sin(t*PI)-.18*t*t+.08*pow(absf(u*2-1),1.4)*sin(t*PI)+.025*sin(t*TAU*1.5)*(u*2-1)
				st.set_uv(Vector2(u,t));st.add_vertex(Vector3(x,y,t))
		for i in rr-1:
			for j in rc-1:
				var a=i*rc+j
				for k in [a,a+1,a+rc,a+1,a+rc+1,a+rc]:st.add_index(k)
		st.generate_normals();st.generate_tangents();leaf_mesh=st.commit()
	var mat=ShaderMaterial.new();mat.shader=load("res://shaders/native_leaf.gdshader")
	mat.set_shader_parameter("leaf_colour",Color(.045,.18,.15) if seed_index%4 else Color(.13,.07,.19))
	mat.set_shader_parameter("edge_colour",Color(.12,.32,.23) if seed_index%4 else Color(.24,.14,.29))
	mat.set_shader_parameter("phase_offset",rng.randf()*TAU)
	var center=pos+Vector3(0,s*.65*lerpf(1.0,.1,footing),0)
	for i in 5:
		var mi=_mesh(leaf_mesh,center,mat,"NativeCurvedBlade")
		mi.scale=Vector3(s*.9,s,s*1.9);mi.rotation=Vector3(rng.randf_range(-.65,-.15),float(i)*TAU/5+rng.randf_range(-.2,.2),0)
		# Preserve all original RNG draws and XZ anchors; adjust dressing height only.
		mi.scale*=Vector3(lerpf(1.0,.6,footing),lerpf(1.0,.15,footing),lerpf(1.0,.6,footing));mi.rotation.x*=lerpf(1.0,.12,footing)
		mi.visibility_range_end=100
	_tube([pos,center],[s*.09*lerpf(1.0,.5,footing),s*.035],bark,"NativeLeafStalk",8)

func _forest() -> void:
	var trunks=[Vector3(-16,0,-14),Vector3(17,0,-12),Vector3(-18,0,12),Vector3(27,0,-3),Vector3(-9,0,29),Vector3(25,0,3),Vector3(9,0,37),Vector3(35,0,9),Vector3(24,0,40),Vector3(48,0,19),Vector3(44,0,55),Vector3(63,0,35),Vector3(65,0,65),Vector3(18,0,65),Vector3(-32,0,39),Vector3(-35,0,-30),Vector3(43,0,-23),Vector3(-15,0,66),Vector3(78,0,5),Vector3(-45,0,65),Vector3(38,0,80),Vector3(78,0,72)]
	for i in trunks.size():_tree(trunks[i].x,trunks[i].z,rng.randf_range(1.2,1.9),i)
	for i in 230:
		var x=rng.randf_range(-52,80);var z=rng.randf_range(-35,77)
		if Vector2(x,z).length()<10 or _path_distance(Vector2(x,z))<2.8:continue
		var scale_value=rng.randf_range(.85,1.9)
		var fern=_model("res://assets/catalogue/fern_02/fern_02_1k.gltf",Vector3(x,height_at(x,z),z),Vector3(scale_value,scale_value,scale_value),rng.randf()*TAU,"NativeUnderstory")
		_adapt_plant(fern,Color(.58,.83,.65) if i%4 else Color(.64,.61,.87))
	for i in 80:
		var t=rng.randf_range(0,1);var p=Vector2(8,14).lerp(Vector2(59,52),t)+Vector2(rng.randf_range(-15,15),rng.randf_range(-15,15))
		if _path_distance(p)<3 or p.length()<12:continue
		var s=rng.randf_range(.65,1.4)
		_native_rosette(Vector3(p.x,height_at(p.x,p.y),p.y),s,i)

func _dressing() -> void:
	for i in 55:
		var x=rng.randf_range(-43,75);var z=rng.randf_range(-30,75)
		if _path_distance(Vector2(x,z))<3.3 or Vector2(x,z).length()<12:continue
		var s=rng.randf_range(.25,1.3)
		var rock=_model("res://assets/catalogue/coast_land_rocks_02/coast_land_rocks_02_2k.gltf",Vector3(x,height_at(x,z)-.1,z),Vector3(s,s*.7,s),rng.randf()*TAU,"MossboundStone")
		if rock:
			for mi in rock.find_children("*","MeshInstance3D",true,false):
				for j in mi.mesh.get_surface_count():
					var m=mi.get_active_material(j)
					if m is StandardMaterial3D:var mm=m.duplicate();mm.albedo_color*=Color(.65,.80,.67);mi.set_surface_override_material(j,mm)
	for i in 14:
		var x=-8.0+rng.randf_range(-1,1);var z=10+i*.55
		_native_rosette(Vector3(x,height_at(x,z),z),rng.randf_range(.25,.45),i)
	# Warm air motes are restrained environmental FX, not bright combat particles.
	var mote=_material("Pollen",Color(.92,.87,.53));mote.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;mote.emission_enabled=true;mote.emission=Color(.7,.65,.32)
	for i in 65:
		var s=SphereMesh.new();s.radius=.012;s.height=.024;s.radial_segments=6;s.rings=3
		var pos=Vector3(rng.randf_range(-12,60),rng.randf_range(1.8,8),rng.randf_range(8,55));_mesh(s,pos,mote,"CanopyPollen")

func _player() -> void:
	player=CharacterBody3D.new();player.name="PilotPlayer";player.set_script(PlayerScript)
	player.position=Vector3(0,height_at(0,9)+.1,9);player.yaw=PI
	add_child(player)

func _ui() -> void:
	var layer=CanvasLayer.new();add_child(layer)
	if capture_mode:layer.visible=false
	var panel=PanelContainer.new();panel.position=Vector2(20,20);layer.add_child(panel)
	var style=StyleBoxFlat.new();style.bg_color=Color(.035,.08,.065,.82);style.corner_radius_top_left=8;style.corner_radius_top_right=8;style.corner_radius_bottom_left=8;style.corner_radius_bottom_right=8;style.content_margin_left=18;style.content_margin_right=18;style.content_margin_top=12;style.content_margin_bottom=12;panel.add_theme_stylebox_override("panel",style)
	hud_label=Label.new();hud_label.text="IMMERSIVE ANIMA  /  WOODLAND ART PILOT\nWASD move · Mouse look · Shift run · Esc release mouse · N day/night · M mute\nF6 save pilot position · F9 load  |  Character is a scale/motion reference";hud_label.add_theme_font_size_override("font_size",16);panel.add_child(hud_label)

func _capture_pose(index: int) -> void:
	if resource_capture:
		var entries=[[Vector2(19,15),Vector2(15,19),3.4],[Vector2(38,15),Vector2(35,12),1.0],[Vector2(33,33),Vector2(28,30),3.6],[Vector2(56,40),Vector2(51,35),4.0]]
		var p=entries[index][0];var target=entries[index][1]
		camera.position=Vector3(p.x,height_at(p.x,p.y)+1.8,p.y);camera.look_at(Vector3(target.x,height_at(target.x,target.y)+entries[index][2],target.y));camera.fov=65;player.visible=false;return
	if ecology_capture:
		var entries=[[Vector2(27,25.5),Vector2(22,26)],[Vector2(34,25),Vector2(34,19)],[Vector2(26,27),Vector2(29,30)],[Vector2(45,39),Vector2(42,47)]]
		var p=entries[index][0];var target=entries[index][1]
		camera.position=Vector3(p.x,height_at(p.x,p.y)+1.75,p.y);camera.look_at(Vector3(target.x,height_at(target.x,target.y)+1.25,target.y));camera.fov=67;player.visible=false;return
	if table_capture:
		camera.position=Vector3(-.7,floor_y+1.65,1.35);camera.look_at(Vector3(-2.7,floor_y+1.05,-1.0));camera.fov=54;player.visible=false;return
	if native_ground_capture:
		var ground=height_at(72,53)
		var positions=[Vector2(83,55),Vector2(71,65),Vector2(61,51),Vector2(73,41)]
		var p=positions[index]
		camera.position=Vector3(p.x,height_at(p.x,p.y)+1.8,p.y);camera.look_at(Vector3(72,ground+9,53));camera.fov=74;player.visible=false;return
	if native_capture:
		var ground=height_at(72,53)
		var poses=[[Vector3(95,ground+5,60),Vector3(72,ground+12,53)],[Vector3(85,ground+12,57),Vector3(73,ground+19,54)],[Vector3(68,ground+2,58),Vector3(72,ground+5,53)],[Vector3(77,ground+10,45),Vector3(72,ground+17,54)]]
		camera.position=poses[index][0];camera.look_at(poses[index][1]);camera.fov=64;player.visible=false;return
	if detail_capture:
		var details=[[Vector3(24,2.0,30),Vector3(28,2.2,34)],[Vector3(-10,3.0,-15),Vector3(0,3,-2)],[Vector3(49,2.2,48),Vector3(24,3,20)],[Vector3(-14,1.1,17),Vector3(-18,3.0,12)]]
		camera.position=details[index][0];camera.look_at(details[index][1]);camera.fov=64;player.visible=false;return
	if index==3:
		player.visible=true;player.set_physics_process(true);player.automatic=true
		player.auto_targets=[Vector3(8,0,14),Vector3(21,0,17)];player.auto_index=0
		player.camera.current=true
		return
	var poses=[[Vector3(6,3.0,21),Vector3(-1,3,0)],[Vector3(23,1.85,19),Vector3(45,6,42)],[Vector3(-2,floor_y+1.65,2.6),Vector3(-3,floor_y+1.2,-1)]]
	camera.position=poses[index][0];camera.look_at(poses[index][1]);camera.fov=64
	player.visible=false


func _camera_review_pose(index: int) -> void:
	var positions=[Vector2(0,-1.5),Vector2(-4.9,0),Vector2(2.4,6.4),Vector2(0,3)]
	var p=positions[index]
	player.position=Vector3(p.x,(height_at(p.x,p.y) if index==2 else floor_y+.08)+.15,p.y)
	player.velocity=Vector3.ZERO;player.yaw=[PI,-PI*.5,PI,0][index];player.pitch=-.12
	camera_case_start=player.camera_obstruction_resolutions


func _process(delta: float) -> void:
	elapsed+=delta;frame+=1
	_perf_tick()
	if audio_proof and (frame==150 or frame==215):
		var key=InputEventKey.new();key.physical_keycode=KEY_M;key.keycode=KEY_M;key.pressed=true;Input.parse_input_event(key)
		var release=InputEventKey.new();release.physical_keycode=KEY_M;release.keycode=KEY_M;release.pressed=false;Input.parse_input_event(release)
	_update_ambience(delta)
	if verify_circuit and not render_walk:player.yaw+=delta*.4
	if render_walk:
		if Vector2(player.velocity.x,player.velocity.z).length()>.2:
			player.yaw=lerp_angle(player.yaw,atan2(player.velocity.x,player.velocity.z)+PI,minf(1,delta*2.5))
		if player.auto_index in [0,3,5,6,9,12,16] and player.auto_index!=walk_capture_index:
			walk_capture_index=player.auto_index
			var waypoint=walk_capture_index
			await RenderingServer.frame_post_draw
			var filename="walk_waypoint_"+str(waypoint)+".png"
			get_viewport().get_texture().get_image().save_png("res://evidence/"+filename)
			walk_captures.append({"waypoint":waypoint,"frame":frame,"file":filename})
	if camera_review and frame%120==0 and not finishing:
		await RenderingServer.frame_post_draw
		var names=["rear_window","left_wall","front_pier","open_door"]
		var filename="camera_review_"+names[camera_review_index]+".png"
		get_viewport().get_texture().get_image().save_png("res://evidence/"+filename)
		var resolutions=player.camera_obstruction_resolutions-camera_case_start
		var expected=camera_review_index<3
		camera_cases.append({"case":names[camera_review_index],"expected_obstruction":expected,"resolutions":resolutions,"focus_distance_m":player.camera.global_position.distance_to(player.global_position+Vector3(0,1.35,0)),"reference_body_transparency":player.reference_body_transparency,"file":filename,"passed":(resolutions>0)==expected})
		camera_review_index+=1
		if camera_review_index>=4:
			var passed=true
			for result in camera_cases:passed=passed and result.passed
			_report("render-camera-obstructions",passed);_finish(0 if passed else 1);return
		_camera_review_pose(camera_review_index)
	if frame>60:frame_times.append(delta*1000)
	if native_motion and not finishing:
		var progress=clampf(float(frame-120)/360.0,0,1)
		var angle=.24+progress*.32
		var radius=lerpf(24,82,progress)
		var ground=height_at(72,53)
		camera.position=Vector3(72+cos(angle)*radius,ground+10,53+sin(angle)*radius)
		camera.look_at(Vector3(72,ground+12,53));camera.fov=64
		if frame in [90,120,240,360,480]:
			await RenderingServer.frame_post_draw
			var filename="native_motion_"+str(frame)+".png"
			get_viewport().get_texture().get_image().save_png("res://evidence/"+filename)
			motion_samples.append({"frame":frame,"seconds":elapsed,"radius_m":radius,"camera_xyz":[camera.position.x,camera.position.y,camera.position.z],"file":filename,"visible_primitives":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)})
		if frame>=480:
			_report("render-native-motion",true);_finish()
		return
	if capture_mode and frame%120==0:
		await RenderingServer.frame_post_draw
		if native_diagnostic>=0:
			get_viewport().get_texture().get_image().save_png("res://evidence/native_surface_probe_"+str(native_diagnostic)+".png")
			_report("render-native-probe-"+str(native_diagnostic),true);_finish();return
		if table_capture:
			get_viewport().get_texture().get_image().save_png("res://evidence/table_contact_"+("night" if night_capture else "day")+".png")
			_report("render-table-contact-"+("night" if night_capture else "day"),true);_finish();return
		if night_capture:
			get_viewport().get_texture().get_image().save_png("res://evidence/homestead_night.png")
			_report("render-night-capture",true);_finish();return
		var names=["homestead","forest_trail","family_interior","player_traversal"]
		if ecology_capture:names=["moss_outcrop_detail","boulder_grove_detail","flora_variety_detail","flower_rock_pocket"]
		if detail_capture:names=["violet_foliage_detail","homestead_rear","trail_return_view","root_contact_detail"]
		if resource_capture:names=["starter_thaelun_grove","veyrite_ore_face","young_thaelun_spreading","mixed_tree_growth"]
		if native_capture:names=["native_specimen_wide","native_canopy_detail","native_bark_detail","native_fan_underlight"]
		if native_ground_capture:names=["native_ground_east","native_ground_south","native_ground_west","native_ground_north"]
		get_viewport().get_texture().get_image().save_png("res://evidence/"+names[capture_index]+".png")
		capture_index+=1
		if capture_index>=4:
			_report("render-starter-resources" if resource_capture else "render-forest-ecology" if ecology_capture else ("render-native-ground-capture" if native_ground_capture else ("render-native-capture" if native_capture else ("render-details-capture" if detail_capture else "render-capture"))),true);_finish()
		else:_capture_pose(capture_index)
	if verify_mode and (player.done or frame>5000):
		var ok=player.done and player.position.y>-30 and player.feet_on_ground_frames>50
		if verify_circuit:ok=ok and float(player.feet_on_ground_frames)/maxi(1,player.physics_frames)>.95
		_report("rendered-house-trail-walk" if render_walk else ("physics-house-and-return-circuit" if verify_circuit else ("physics-interior-and-trail" if verify_interior else "physics-traversal")),ok);_finish(0 if ok else 1)

func _report(kind: String,passed: bool) -> void:
	var times=frame_times.duplicate();times.sort()
	var data={"kind":kind,"passed":passed,"scene":"pilot.tscn","evidence_boundary":"Isolated art scene; not campaign beta or visual acceptance","frames":frame,"elapsed_seconds":elapsed,"rendering_method":RenderingServer.get_current_rendering_method(),"adapter":RenderingServer.get_video_adapter_name(),"frame_time_median_ms":times[times.size()/2] if times.size() else null,"rendered_frames_measured":times.size(),"player_world_offset":[player.position.x,player.position.y,player.position.z],"grounded_physics_frames":player.feet_on_ground_frames,"route_targets_reached":player.auto_index,"route_targets_total":player.auto_targets.size()}
	if kind.begins_with("physics"):
		data.frame_time_median_ms=null;data.rendered_frames_measured=0;data.timing_note="Headless fixed timestep validates physics only; it is not an FPS measurement."
	if kind.begins_with("physics") or render_walk:
		var before=player.position;player._save_checkpoint();player.position+=Vector3(2,3,2);player._load_checkpoint()
		data["pilot_position_save_restore"]=player.position.distance_to(before)<.001
	if native_motion:
		data["camera_samples"]=motion_samples
		data["isolated_visibility_study"]=native_isolated
		data["motion_boundary"]="Continuous rendered camera dolly/orbit from 24 to 82 metres; first two samples share camera pose with live shader wind. Automated render evidence, not manual animation or LOD-pop acceptance."
	data["character_clip"]=player.animator.current_animation if player.animator else "procedural fallback"
	data["camera_obstruction_resolutions"]=player.camera_obstruction_resolutions
	if camera_review:data["camera_cases"]=camera_cases
	if render_walk:
		data["waypoint_captures"]=walk_captures
		data["review_boundary"]="Continuous automatic GPU-rendered route with actual follow-camera, animation and collisions. No manual control, art or performance acceptance implied."
	data["interior_bounce_fill_energy"]=interior_fill.light_energy if interior_fill else 0.0
	data["table_contact"]=table_contact_records
	data["homestead_cladding_boards"]=cladding_boards
	data["texture_memory_bytes"]=RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TEXTURE_MEM_USED)
	data["forest_accents"]=forest_accents
	data["starter_resource_nodes"]=starter_resources.nodes.size() if starter_resources else 0
	data["resource_rosettes_lowered"]=resource_rosettes_lowered
	data["trail_ecology"]=trail_flora_stats
	data["foliage_cutout_surfaces"]=foliage_cutout_surfaces
	data["directional_shadow_filter_quality"]=ProjectSettings.get_setting("rendering/lights_and_shadows/directional_shadow/soft_shadow_filter_quality")
	data["sun_angular_distance"]=scene_sun.light_angular_distance
	data["minimum_camera_focus_distance"]=player.minimum_camera_focus_distance if player.physics_frames>0 else null
	data["audio"]={"playing":ambience.playing if ambience else false,"sampled_channels":audio_samples,"output_peak":audio_peak,"output_rms":sqrt(audio_energy/maxi(1,audio_samples)),"loop_wrapped":audio_loop_wrapped,"started_near_loop_end_for_test":audio_proof,"mute_key_toggles":audio_mute_toggles,"volume_range_db":[audio_min_db,audio_max_db],"acceptance":"Signal, key path and loop evidence only; listening review required."}
	var file=FileAccess.open("res://evidence/"+kind+".json",FileAccess.WRITE);file.store_string(JSON.stringify(data,"  "));file.close()
	print(JSON.stringify(data))


## PERF-PATCH-1 helpers. Groups are matched by node-name fragments (Godot may prefix duplicates).
const PERF_GROUPS={"rosettes":["NativeCurvedBlade","NativeLeafStalk"],"fronds":["GreenMidstoryFrond","CyanRibbedCompoundFrond","ArchedMidstoryRachis","CompoundFrondLivingStem"],"carpet":["OverlappingUnderstory"],"ferns":["NativeUnderstory"],"background":["DistantNativeCanopy"]}

func _parse_perf_flags() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg=="--lowpoly-plants":perf_lowpoly=true
		elif arg=="--no-msaa":perf_no_msaa=true
		elif arg=="--no-omni-shadows":perf_no_omni_shadows=true
		elif arg.begins_with("--shadow-distance="):perf_shadow_distance=float(arg.split("=")[1])
		elif arg.begins_with("--hide="):perf_hide=Array(arg.split("=")[1].split(","))
		elif arg.begins_with("--perf-report="):perf_label=arg.split("=")[1]
		elif arg.begins_with("--perf-at="):perf_at=Array(arg.split("=")[1].split(","))

func _apply_perf_flags() -> void:
	for group in perf_hide:
		if not PERF_GROUPS.has(group):push_error("Unknown --hide group: "+str(group));continue
		for child in world.get_children():
			for fragment in PERF_GROUPS[group]:
				if child is Node3D and String(child.name).contains(fragment):child.visible=false;break
	if perf_no_msaa:get_viewport().msaa_3d=Viewport.MSAA_DISABLED
	if perf_no_omni_shadows:
		for light in world.find_children("*","OmniLight3D",true,false):light.shadow_enabled=false
	if perf_shadow_distance>0:scene_sun.directional_shadow_max_distance=perf_shadow_distance
	if perf_at.size()>=2:
		var x=float(perf_at[0]);var z=float(perf_at[1])
		player.position=Vector3(x,height_at(x,z)+.1,z);player.velocity=Vector3.ZERO
		if perf_at.size()>=3:player.yaw=float(perf_at[2])

func _perf_median(values: Array) -> float:
	if values.is_empty():return -1.0
	var sorted=values.duplicate();sorted.sort();return sorted[sorted.size()/2]

func _placement_hash() -> String:
	# Positions of every built node, to the millimetre. Must match between runs whose
	# flags only hide or simplify meshes; a change means the forest layout moved.
	var text=""
	for node in world.find_children("*","Node3D",true,false):
		var p=node.global_position;text+="%.3f,%.3f,%.3f;"%[p.x,p.y,p.z]
	return text.md5_text()

func _perf_tick() -> void:
	if perf_label=="" or finishing:return
	var vp=get_viewport().get_viewport_rid()
	if frame==1:
		RenderingServer.viewport_set_measure_render_time(vp,true)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED);Engine.max_fps=0
	if frame>120 and frame<=600:
		perf_gpu.append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
		perf_cpu.append(RenderingServer.viewport_get_measured_render_time_cpu(vp))
	if frame==600:
		var data={"label":perf_label,"flags":OS.get_cmdline_user_args(),"adapter":RenderingServer.get_video_adapter_name(),
			"resolution":[get_viewport().size.x,get_viewport().size.y],"vsync":"disabled","frames_measured":perf_gpu.size(),
			"gpu_ms_median":_perf_median(perf_gpu),"cpu_render_ms_median":_perf_median(perf_cpu),
			"draw_calls":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			"objects":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
			"primitives":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			"video_mem_bytes":RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED),
			"placement_hash":_placement_hash(),"camera_xyz":[get_viewport().get_camera_3d().global_position.x,get_viewport().get_camera_3d().global_position.y,get_viewport().get_camera_3d().global_position.z],
			"boundary":"GPU timer, frames 121-600 after load, one camera; local observation, not acceptance."}
		var file=FileAccess.open("res://evidence/perf-"+perf_label+".json",FileAccess.WRITE);file.store_string(JSON.stringify(data,"  "));file.close()
		print("PERF_REPORT_DONE ",perf_label)
		_finish()
