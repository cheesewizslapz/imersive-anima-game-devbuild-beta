extends SceneTree
## Read installed Terrain3D resources without running gameplay or saving game resources.
const DEST = "C:/LocalStudio/Docs/review/full-game-design/production/terrain-fit/installed"
func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(DEST)
	var rows: Array = []
	for f in DirAccess.get_files_at("res://world_data/region_data"):
		if not f.ends_with(".res"): continue
		var path = "res://world_data/region_data/" + f
		var r = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_IGNORE)
		if r == null:
			push_error("Cannot read " + path)
			quit(1)
			return
		var loc = r.get_location()
		# Some shipped files do not persist region location; the filename is authoritative.
		var nm = f.get_basename()
		if loc.x == 2147483647:
			loc = Vector2i(int(nm.substr(9, 3)), int(nm.substr(12, 3)))
		for kind in ["height", "control"]:
			var im: Image = r.get_height_map() if kind == "height" else r.get_control_map()
			if im.has_mipmaps():
				im = im.duplicate()
				im.clear_mipmaps()
			var file = FileAccess.open(DEST + "/" + nm + "_" + kind + ".raw", FileAccess.WRITE)
			file.store_buffer(im.get_data())
			file.close()
		rows.append({"file": f, "location": [loc.x,loc.y], "size": r.get_height_map().get_width(), "sha256": FileAccess.get_sha256(path)})
	var waters: Array = []
	var water_root = load("res://assets/generated/water8k_v10/water8k_v10.tscn").instantiate()
	for node in water_root.get_children():
		if not node is MeshInstance3D: continue
		var triangles = node.mesh.get_faces()
		var values = PackedFloat32Array()
		for v in triangles:
			var p = node.transform * v
			values.append(p.x)
			values.append(p.y)
			values.append(p.z)
		var file = FileAccess.open(DEST + "/" + node.name + "_water.raw", FileAccess.WRITE)
		file.store_buffer(values.to_byte_array())
		file.close()
		waters.append({"name": node.name, "triangles": triangles.size() / 3, "mesh": node.mesh.resource_path, "sha256": FileAccess.get_sha256(node.mesh.resource_path)})
	water_root.free()
	var out = FileAccess.open(DEST + "/manifest.json", FileAccess.WRITE)
	out.store_string(JSON.stringify({"regions": rows, "water": waters, "engine": Engine.get_version_info(), "evidence": "Installed Terrain3D and water-mesh resource inspection, not physics or navigation test."}, "  "))
	out.close()
	print("Exported installed terrain regions: ", rows.size())
	quit(0)
