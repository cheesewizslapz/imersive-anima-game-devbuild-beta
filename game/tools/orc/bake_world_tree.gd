extends Node
## World Tree v3 (world-build, Oct 14 2026): loads the near (155k tris) and far (23k tris) models at run time, makes the
## near model's collision (walk in, between the roots, up the inner ramp), sets near/far view ranges, and saves one ready
## scene for the layout: assets/props_night/world_tree/world_tree_v3.scn
const NEAR := "res://assets/props_night/world_tree/world_tree_v3.glb"
const FAR := "res://assets/props_night/world_tree/world_tree_v3_far.glb"
const OUT := "res://assets/props_night/world_tree/world_tree_v3.scn"
const SWITCH_M := 4000.0

func _load(path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(ProjectSettings.globalize_path(path), st) != OK:
		return null
	return doc.generate_scene(st)

func _ready() -> void:
	var root := Node3D.new()
	root.name = "WorldTree"
	var near := _load(NEAR)
	var far := _load(FAR)
	if near == null or far == null:
		print("TREEBAKE load failed"); get_tree().quit(); return
	near.name = "Near"; far.name = "Far"
	root.add_child(near); root.add_child(far)
	var body := StaticBody3D.new()
	body.name = "collision"
	root.add_child(body)
	var tris := 0
	for n: Node in near.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.visibility_range_end = SWITCH_M
		mi.visibility_range_end_margin = 300.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		mi.extra_cull_margin = 50.0
		var cs := CollisionShape3D.new()
		cs.shape = mi.mesh.create_trimesh_shape()
		cs.transform = mi.global_transform if mi.is_inside_tree() else _xf(mi, near)
		body.add_child(cs)
		for s in mi.mesh.get_surface_count():
			tris += int((mi.mesh.surface_get_arrays(s)[Mesh.ARRAY_INDEX] as PackedInt32Array).size() / 3.0)
	for n: Node in far.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		mi.visibility_range_begin = SWITCH_M - 300.0
		mi.visibility_range_begin_margin = 300.0
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
		mi.extra_cull_margin = 200.0
	for n: Node in root.find_children("*", "", true, false):
		n.owner = root
	var ps := PackedScene.new()
	ps.pack(root)
	var err := ResourceSaver.save(ps, OUT)
	print("TREEBAKE near tris ", tris, " collision shapes ", body.get_child_count(), " save ", error_string(err))
	get_tree().quit()

func _xf(n: Node3D, top: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var p: Node = n
	while p and p != top:
		if p is Node3D:
			xf = (p as Node3D).transform * xf
		p = p.get_parent()
	return xf
