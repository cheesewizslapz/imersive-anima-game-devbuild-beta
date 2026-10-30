extends SceneTree
const Cap := preload("res://tests/capture_lib.gd")
const Meas := preload("res://tests/measure_chop_arm.gd")
const Hold := preload("res://scripts/two_hand_axe_hold.gd")
const TILE := Vector2i(400, 300)
var body: Node3D
var rig: Skeleton3D
var ap: AnimationPlayer
var axe: Node3D
var hold: Node3D
var old_axe: Node3D
var old_source: Skeleton3D
var recording: Dictionary
var camera: Camera3D
var trunk: MeshInstance3D
var cap: RefCounted

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var world := Node3D.new(); root.add_child(world)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.34,0.39,0.42)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.75,0.75,0.75)
	world.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-48, -35, 0); world.add_child(sun)
	var ground := MeshInstance3D.new(); var plane := PlaneMesh.new(); plane.size = Vector2(20,20); ground.mesh = plane; var gm := StandardMaterial3D.new(); gm.albedo_color = Color(0.12,0.14,0.15); ground.material_override = gm; world.add_child(ground)
	body = load("res://assets/characters/mannequin/mannequin_grey.glb").instantiate(); world.add_child(body)
	rig = body.find_children("*", "Skeleton3D", true, false)[0]
	for child: Node in body.find_children("*", "AnimationPlayer", true, false): child.active = false
	ap = AnimationPlayer.new(); body.add_child(ap); ap.root_node = ap.get_path_to(body)
	var lib := AnimationLibrary.new(); lib.add_animation("chop", load("res://assets/characters/mannequin/chop_two_hand_mocap.res")); ap.add_animation_library("mocap",lib)
	axe = load("res://assets/adapted/woodland_gather_axe.glb").instantiate(); world.add_child(axe)
	hold = Hold.new(); world.add_child(hold); hold.rig = rig; hold.axe = axe; hold.actor_root = body
	var source: Node3D = load("res://assets/character/standin_body.glb").instantiate(); world.add_child(source); source.visible = false
	old_source = source.find_children("*", "Skeleton3D", true, false)[0]
	old_axe = load("res://assets/adapted/catalogue_axe_working.glb").instantiate(); world.add_child(old_axe); old_axe.visible = false
	for child: Node in old_axe.get_children():
		if child is Node3D: child.transform = Transform3D(Basis(Vector3.UP, PI),Vector3.ZERO) * child.transform
	var bin := FileAccess.open("res://evidence/chop_arm_poses_v2.bin",FileAccess.READ)
	if bin == null:
		print("CHOPCAP RESULT FAIL: missing recorded v2 poses"); quit(1); return
	recording = bin.get_var(); bin.close()
	var measure: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://evidence/chop_mocap_measurements.json"))
	if measure.is_empty():
		print("CHOPCAP RESULT FAIL: missing measurements"); quit(1); return
	var blade := Vector3(measure.impact_blade_xyz[0],measure.impact_blade_xyz[1],measure.impact_blade_xyz[2])
	var radial := Vector3(blade.x, 0, blade.z).normalized()
	trunk = MeshInstance3D.new(); var cyl := CylinderMesh.new(); cyl.top_radius = 0.2; cyl.bottom_radius = 0.2; cyl.height = 3.0; trunk.mesh = cyl
	var bark := StandardMaterial3D.new(); bark.albedo_color = Color(0.30,0.16,0.07); trunk.material_override = bark
	world.add_child(trunk); trunk.position = Vector3(blade.x,1.5,blade.z) + radial * 0.2
	camera = Camera3D.new(); camera.fov = 46; camera.near = 0.05; world.add_child(camera); camera.current = true
	cap = Cap.new(); cap.settle_frames = 3
	var frames := [0,72,89,int(measure.impact_frame),113]
	var labels := ["READY","WIND-UP TOP","DOWNSWING","IMPACT","FOLLOW-THROUGH"]
	var views := ["GAMEPLAY","SIDE","FRONT 3/4"]
	var sheet := Image.create_empty(TILE.x*5,TILE.y*3,false,Image.FORMAT_RGBA8)
	var compare := Image.create_empty(TILE.x*5,TILE.y*2,false,Image.FORMAT_RGBA8)
	ap.play("mocap/chop"); ap.pause()
	for view: int in 3:
		_set_camera(view)
		trunk.visible = (view == 0)
		for col: int in 5:
			ap.seek(float(frames[col])/60.0,true); await process_frame; hold.update_hold()
			var im: Image = await cap.shot(self,"","MOCAP | %s | %s | f%d" % [views[view],labels[col],frames[col]])
			im.resize(TILE.x,TILE.y,Image.INTERPOLATE_LANCZOS); im.convert(Image.FORMAT_RGBA8)
			sheet.blit_rect(im,Rect2i(Vector2i.ZERO,TILE),Vector2i(col*TILE.x,view*TILE.y))
			if view == 0: compare.blit_rect(im,Rect2i(Vector2i.ZERO,TILE),Vector2i(col*TILE.x,TILE.y))
	axe.visible = false; old_axe.visible = true; trunk.visible = true
	_set_camera(0)
	var old_phases := [0.0,0.20,0.28,0.33,0.60]
	for col: int in 5:
		var k := _nearest(float(old_phases[col]))
		if k < 0:
			print("CHOPCAP RESULT FAIL: missing v2 phase"); quit(1); return
		var converted: PackedFloat32Array = Meas.convert_pose(old_source,recording.poses[k],rig)
		Meas.apply_pose(rig,converted)
		var index := rig.get_bone_rest(rig.find_bone("RightIndexProximal")).origin
		var little := rig.get_bone_rest(rig.find_bone("RightLittleProximal")).origin
		var middle := rig.get_bone_rest(rig.find_bone("RightMiddleProximal")).origin
		var shaft := (index-little).normalized()
		var forward := (middle-shaft*middle.dot(shaft)).normalized()
		var grip := Transform3D(Basis(forward,shaft,forward.cross(shaft)).orthonormalized(),middle.normalized()*0.055)
		old_axe.global_transform = rig.global_transform * rig.get_bone_global_pose(rig.find_bone("RightHand")) * grip
		var im: Image = await cap.shot(self,"","V2 RECORDED | %s | phase %.2f" % [labels[col],old_phases[col]])
		im.resize(TILE.x,TILE.y,Image.INTERPOLATE_LANCZOS); im.convert(Image.FORMAT_RGBA8)
		compare.blit_rect(im,Rect2i(Vector2i.ZERO,TILE),Vector2i(col*TILE.x,0))
	var e1 := sheet.save_jpg(ProjectSettings.globalize_path("res://evidence/chop_mocap_v1_sheet.jpg"),0.84)
	var e2 := compare.save_jpg(ProjectSettings.globalize_path("res://evidence/chop_v2_vs_mocap_v1.jpg"),0.84)
	if e1 != OK or e2 != OK:
		print("CHOPCAP RESULT FAIL: saving sheets ",e1," ",e2); quit(1); return
	print("CHOPCAP RESULT PASS")
	quit(0)

func _nearest(phase: float) -> int:
	var best := -1; var dist := 10.0
	for k: int in recording.frames.size():
		if int(recording.cycle[k]) != 1: continue
		var d := absf(float(recording.phase[k])-phase)
		if d < dist: best = k; dist = d
	return best

func _set_camera(view: int) -> void:
	var target := Vector3(0, 1.05, 0.15)
	if view == 0:
		camera.global_position = Vector3(-0.4, 1.7, -2.8); camera.look_at(target)
	elif view == 1: Cap.frame(camera, target, Vector3(1, 0, 0), 3.0, 0.35)
	else: Cap.frame(camera, target, Vector3(-1, 0, 1), 3.0, 0.35)
