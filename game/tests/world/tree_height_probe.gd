extends Node
## Oct 15: ground height around the World Tree vs the tree's fixed height, and the tree model's size. Test only.
func _ready() -> void:
	_run()
func _run() -> void:
	await get_tree().process_frame
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	add_child(hub)
	for _i in 300:
		await get_tree().physics_frame
	var td: Object = null
	for t: Node in hub.find_children("*", "Terrain3D", true, false):
		td = t.get("data")
	var out: Array[String] = []
	var sx := -1859.0
	var sz := -1220.0
	for r: int in [0, 100, 200, 300, 400, 500, 600, 700, 800, 900]:
		var line := "r=%d:" % r
		for a: int in range(0, 360, 45):
			var x := sx + r * cos(deg_to_rad(a))
			var z := sz + r * sin(deg_to_rad(a))
			var h := float(td.call("get_height", Vector3(x, 0, z))) if td else -999.0
			line += " %.0f" % h
		out.append(line)
	for n: Node in hub.find_children("world_tree*", "Node3D", true, false):
		var bb := AABB()
		var first := true
		for gi: Node in n.find_children("*", "MeshInstance3D", true, false):
			var m := gi as MeshInstance3D
			var ab := m.global_transform * m.get_aabb()
			if first:
				bb = ab; first = false
			else:
				bb = bb.merge(ab)
		out.append("NODE %s pos %s aabb pos %s size %s" % [n.name, str(n.global_position), str(bb.position), str(bb.size)])
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures/tree_live"))
	var f := FileAccess.open("res://captures/tree_live/heights.txt", FileAccess.WRITE)
	f.store_string("\n".join(out))
	f.close()
	get_tree().quit()
