extends SceneTree
## Void glass test (voidglass, Oct 12, 2026): the three void-glass materials load and their shader compiles (a failed
## compile leaves no uniforms), they go on 3 different meshes (box, sphere, a hub tree trunk) with per-instance pull,
## VoidPull raises pull as the player approaches and drops it as they leave (and does nothing while far away),
## and the test scene loads with all three pieces wearing it.
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_void_glass.gd
## run_all.sh also fails it on any SHADER ERROR/WARNING or SCRIPT ERROR in its log.

const MATS := ["res://materials/void_glass.tres", "res://materials/void_glass_violet.tres", "res://materials/void_glass_teal.tres"]
const VoidPullScript := preload("res://scripts/materials/void_pull.gd")
const NEEDED := ["core_amount", "node_glow", "scuff_amount", "dust_amount", "galaxy_amount", "pattern_scale", "reflection", "toon_bands"]
var fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("VOID %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _run() -> void:
	await process_frame
	# 1) materials load and compile
	var mats: Array[ShaderMaterial] = []
	for path: String in MATS:
		var m := load(path) as ShaderMaterial
		_check(m != null and m.shader != null, "loads " + path.get_file())
		if m == null or m.shader == null:
			continue
		mats.append(m)
		var names: Array[String] = []
		for u: Dictionary in m.shader.get_shader_uniform_list(true):
			names.append(str(u["name"]))
		var missing := NEEDED.filter(func(n: String) -> bool: return not names.has(n))
		_check(missing.is_empty(), "shader compiled with its layer controls (" + path.get_file() + ")",
				"%d uniforms, missing %s" % [names.size(), missing])
		_check(m.next_pass != null, "ink outline in Next Pass (" + path.get_file() + ")")
	if mats.size() < 3:
		_finish()
		return

	# 2) three different meshes wear it, each with its own pull
	var world := Node3D.new()
	root.add_child(world)
	var box := MeshInstance3D.new()
	box.name = "Box"
	box.mesh = BoxMesh.new()
	var ball := MeshInstance3D.new()
	ball.name = "Sphere"
	ball.mesh = SphereMesh.new()
	ball.position = Vector3(30, 0, 0)
	var tree: Node3D = (load("res://assets/flora/tree_lantern_twist_a.glb") as PackedScene).instantiate()
	tree.position = Vector3(-30, 0, 0)
	world.add_child(box)
	world.add_child(ball)
	world.add_child(tree)
	var trunk := tree.get_node_or_null("lantern_twist_wood") as MeshInstance3D
	_check(trunk != null, "hub tree has its trunk mesh")
	if trunk == null:
		_finish()
		return
	box.material_override = mats[0]
	ball.set_surface_override_material(0, mats[1])
	for s in trunk.mesh.get_surface_count():
		trunk.set_surface_override_material(s, mats[2])
	var meshes: Array[GeometryInstance3D] = [box, ball, trunk]
	for g: GeometryInstance3D in meshes:
		var act: Material = g.material_override if g.material_override else (g as MeshInstance3D).get_active_material(0)
		_check(act is ShaderMaterial and (act as ShaderMaterial).shader == mats[0].shader, "void glass on " + str(g.name))
		g.set_instance_shader_parameter(&"pull", 0.3)
		_check(is_equal_approx(float(g.get_instance_shader_parameter(&"pull")), 0.3), "per-instance pull on " + str(g.name))
		g.set_instance_shader_parameter(&"pull", 0.0)

	# 3) VoidPull follows the player in and out
	var player := Node3D.new()
	player.add_to_group(&"player")
	player.position = Vector3(0, 0, 60)
	world.add_child(player)
	var vp: Node = VoidPullScript.new()
	box.add_child(vp)
	var tp: Node = VoidPullScript.new()
	trunk.add_child(tp)
	await _frames(30)
	_check(vp.pull == 0.0 and float(box.get_instance_shader_parameter(&"pull")) == 0.0, "far away: pull stays 0")
	_check(tp.radius > 0.0 and (trunk.get_instance_shader_parameter(&"vortex_centre") as Vector3).is_equal_approx(trunk.get_aabb().get_center()),
			"vortex centred on the trunk's bounds")
	var s_box := float(box.get_instance_shader_parameter(&"seed"))
	var s_trunk := float(trunk.get_instance_shader_parameter(&"seed"))
	_check(s_box != s_trunk, "each object gets its own pattern seed", "%d, %d" % [s_box, s_trunk])
	player.position = Vector3(0, 0, 1.0)
	await _frames(90)
	_check(vp.pull > 0.95, "player 0.5 m from the box: pull rises to full", "%.2f" % vp.pull)
	_check(is_equal_approx(float(box.get_instance_shader_parameter(&"pull")), vp.pull), "the box's material sees it")
	_check(tp.pull == 0.0, "the far tree is not pulled", "%.2f" % tp.pull)
	player.position = Vector3(0, 0, 0.5 + 6.75)
	await _frames(90)
	_check(absf(vp.pull - 0.5) < 0.08, "6.75 m away: about half", "%.2f" % vp.pull)
	var mid: float = vp.pull
	player.position = Vector3(0, 0, 0.5 + 10.0)
	await _frames(5)
	_check(vp.pull < mid, "backing off lowers pull", "%.2f" % vp.pull)
	player.position = Vector3(0, 0, 40)
	await _frames(120)
	_check(vp.pull == 0.0 and float(box.get_instance_shader_parameter(&"pull")) == 0.0, "leaving: pull drops back to 0")
	player.position = Vector3(-30, 2, 4.0)
	await _frames(90)
	_check(tp.pull > 0.3, "near the tree trunk: its pull rises", "%.2f" % tp.pull)
	world.queue_free()
	await _frames(2)

	# 4) the test scene
	var scene: Node3D = (load("res://scenes/tests/void_glass_test.tscn") as PackedScene).instantiate()
	scene.set("auto_tour", false)
	root.add_child(scene)
	await _frames(5)
	for path: String in ["Pillar", "Rock/rock_medium_outcrop_stone", "Tree/lantern_twist_wood"]:
		var m := scene.get_node_or_null(path) as MeshInstance3D
		var ok := m != null and m.get_surface_override_material(0) is ShaderMaterial and m.get_node_or_null("VoidPull") != null
		_check(ok, "test scene: " + path + " wears void glass with a VoidPull")
	scene.queue_free()
	await _frames(2)
	_finish()


func _finish() -> void:
	print("VOID RESULT %s (%d failed)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
