extends SceneTree
const OUT := "C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/"
const Climber := preload("res://scripts/world/tree_climber.gd")
var fails := 0
func _initialize() -> void:
	run.call_deferred()
func check(ok: bool, message: String) -> void:
	print("TREEPLAY %s %s" % ["PASS" if ok else "FAIL", message])
	if not ok: fails += 1
func wood(parent: Node3D, offset := Vector3.ZERO) -> StaticBody3D:
	var body := StaticBody3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(12, 7, 12)
	var shape := CollisionShape3D.new()
	shape.shape = box
	body.add_child(shape)
	body.position = Vector3(0, 3.5, -5.5) + offset
	body.add_to_group("tree_climbable")
	body.add_to_group("tree_build_surface")
	body.set_meta("tree_anchor_id", "test:branch")
	parent.add_child(body)
	return body
func run() -> void:
	var SaveManager: Variant = root.get_node("SaveManager")
	var SaveMirror: Variant = root.get_node("SaveMirror")
	var SettingsRegistry: Variant = root.get_node("SettingsRegistry")
	var TreeConstruction: Variant = root.get_node("TreeConstruction")
	check(OS.get_user_data_dir().contains("codex-tree-check"), "isolated player data")
	if fails: quit(1); return
	SaveManager.autosave_enabled = false
	SaveMirror.folder_override = OUT + "mirror-test/"
	SettingsRegistry.set_value("save_mirror", false)
	TreeConstruction.load_state({})
	var stage := Node3D.new()
	root.add_child(stage)
	current_scene = stage
	var branch := wood(stage)
	var body := CharacterBody3D.new()
	body.collision_layer = 2
	body.collision_mask = 1
	body.floor_snap_length = 0.45
	var shape := CollisionShape3D.new()
	shape.name = "capsule"
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	body.add_child(shape)
	stage.add_child(body)
	body.position = Vector3(0, 0.1, 1.1)
	for i in 3: await physics_frame
	var climber := Climber.new()
	for i in Engine.physics_ticks_per_second:
		await physics_frame
		climber.step(body, 1.0 / Engine.physics_ticks_per_second, true, Vector2(0, 1), false)
	check(climber.active and body.position.y > 3.0, "climbs a vertical tagged surface")
	var first_x := body.position.x
	for i in int(Engine.physics_ticks_per_second / 2.0):
		await physics_frame
		climber.step(body, 1.0 / Engine.physics_ticks_per_second, true, Vector2(1, 0), false)
	check(body.position.x > first_x + 1.0, "traverses sideways while attached")
	climber.step(body, 1.0 / 60.0, true, Vector2.ZERO, true)
	check(not climber.active and body.velocity.y > 0 and body.velocity.z > 0, "jump pushes away from the surface")
	body.position = Vector3(0, 4.8, 1.1)
	body.velocity = Vector3.ZERO
	climber.cooldown = 0.0
	var mantled := false
	for i in Engine.physics_ticks_per_second * 2:
		await physics_frame
		climber.step(body, 1.0 / Engine.physics_ticks_per_second, true, Vector2(0, 1), false)
		if climber.last_exit == "mantled":
			mantled = true
			break
	check(mantled and body.position.y >= 7.0 and body.position.z < 0.5, "pulls onto a clear branch ledge")
	climber.release(body)
	check(is_equal_approx(body.floor_snap_length, 0.45), "releasing restores normal floor snapping")
	body.position = Vector3(0, 7.1, 1.2)
	for i in 3: await physics_frame
	var hit := {"collider": branch, "position": Vector3(0, 7, -3), "normal": Vector3.UP}
	var placed: Dictionary = TreeConstruction.try_place(hit, 0.0, body.position)
	print("TREEPLAY place ", placed)
	check(placed.ok and TreeConstruction.records.size() == 1, "places a supported branch platform")
	for i in 3: await physics_frame
	var overlap: Dictionary = TreeConstruction.validate(hit, 0.0, body.position)
	check(not overlap.ok, "rejects overlapping platforms")
	var far: Dictionary = TreeConstruction.validate(hit, 0.0, Vector3(100, 7, -3))
	check(not far.ok, "rejects distant placement")
	var side: Dictionary = TreeConstruction.validate({"collider": branch, "position": Vector3(0, 2, 0.5), "normal": Vector3.BACK}, 0.0, body.position)
	check(not side.ok, "rejects unsupported side placement")
	TreeConstruction.protected_zones = [{"center": [2.1, 7.2, -3], "size": [1, 2, 1]}]
	var protected: Dictionary = TreeConstruction.validate(hit, 0.0, body.position)
	check(not protected.ok and "protected" in str(protected.reason), "rejects partial overlap with a protected-zone edge")
	TreeConstruction.protected_zones = []
	var saved: Dictionary = TreeConstruction.save_state()
	var save_document: Dictionary = SaveManager.gather("tree-test", "manual")
	check(save_document.building.pieces.size() == 1 and save_document.meta.version == 5, "normal save capture includes platforms")
	var file := FileAccess.open(OUT + "tree-building-roundtrip.json", FileAccess.WRITE)
	file.store_string(JSON.stringify(saved))
	file.close()
	branch.queue_free()
	for i in 3: await physics_frame
	branch = wood(stage, Vector3(20, 0, 0))
	TreeConstruction.load_state(JSON.parse_string(FileAccess.get_file_as_string(OUT + "tree-building-roundtrip.json")))
	for i in 4: await physics_frame
	var ray := PhysicsRayQueryParameters3D.create(Vector3(20, 10, -3), Vector3(20, 6, -3), 1)
	var restored := root.world_3d.direct_space_state.intersect_ray(ray)
	check(not restored.is_empty() and str(restored.collider.get_meta("tree_piece_id", "")) == str(placed.get("id", "")), "save/reload restores collision relative to the stable branch anchor")
	var old: Dictionary = SaveManager._migrate({"meta": {"version": 4}, "player": {"character": "warrior_orange"}, "building": {}})
	check(old.meta.version == 5 and old.building.is_empty(), "older saves migrate with no invented buildings")
	check(TreeConstruction.remove_piece(str(placed.get("id", "")), Vector3(20, 7, 1)), "player can remove the saved platform")
	TreeConstruction.load_state({})
	stage.queue_free()
	for i in 3: await process_frame
	print("TREEPLAY RESULT ", "PASS" if fails == 0 else "FAIL", " failures=", fails)
	quit(0 if fails == 0 else 1)
