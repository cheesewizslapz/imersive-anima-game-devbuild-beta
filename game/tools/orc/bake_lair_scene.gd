extends Node
## Lair entrance (world-build, Oct 14 2026): loads the GLB at run time (no editor import needed), turns the
## "-colonly" mesh into a static collision shape, and saves a ready scene the layout can place.
const SRC := "res://assets/props_night/lair/sentinel_lair_entrance.glb"
const OUT := "res://assets/props_night/lair/sentinel_lair_entrance.scn"

func _ready() -> void:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var err := doc.append_from_file(ProjectSettings.globalize_path(SRC), st)
	if err != OK:
		print("LAIRBAKE load failed ", error_string(err)); get_tree().quit(); return
	var root: Node3D = doc.generate_scene(st)
	root.name = "SentinelLairEntrance"
	var shapes := 0
	for n: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if String(mi.name).to_lower().ends_with("colonly"):
			var body := StaticBody3D.new()
			body.name = "collision"
			var cs := CollisionShape3D.new()
			cs.shape = mi.mesh.create_trimesh_shape()
			body.add_child(cs)
			mi.get_parent().add_child(body)
			body.transform = mi.transform
			mi.get_parent().remove_child(mi)
			mi.free()
			shapes += 1
	for n: Node in root.find_children("*", "", true, false):
		n.owner = root
	var ps := PackedScene.new()
	ps.pack(root)
	err = ResourceSaver.save(ps, OUT)
	print("LAIRBAKE collision shapes ", shapes, " save ", error_string(err))
	get_tree().quit()
