extends SceneTree
## terrain8k (Oct 12, 2026): dumps the hub backdrop ring's mesh arrays (read-only) in the format build_backdrop.gd
## reads (positions, normals, colours, uv, uv2, indices), so the ring can be refitted around the 8 km ground.
##   godot --headless --path <proj> --script res://tools/terrain8k/dump_backdrop.gd -- <mesh.res> <out.bin> <out.json>


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var mesh: ArrayMesh = load(a[0])
	var arr := mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	var c: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	var u: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var u2: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2]
	var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	var f := FileAccess.open(a[1], FileAccess.WRITE)
	var pf := PackedFloat32Array()
	for p: Vector3 in v:
		pf.append_array([p.x, p.y, p.z])
	f.store_buffer(pf.to_byte_array())
	pf = PackedFloat32Array()
	for p: Vector3 in n:
		pf.append_array([p.x, p.y, p.z])
	f.store_buffer(pf.to_byte_array())
	pf = PackedFloat32Array()
	for p: Color in c:
		pf.append_array([p.r, p.g, p.b, p.a])
	f.store_buffer(pf.to_byte_array())
	pf = PackedFloat32Array()
	for p: Vector2 in u:
		pf.append_array([p.x, p.y])
	f.store_buffer(pf.to_byte_array())
	pf = PackedFloat32Array()
	for p: Vector2 in u2:
		pf.append_array([p.x, p.y])
	f.store_buffer(pf.to_byte_array())
	f.store_buffer(idx.to_byte_array())
	f.close()
	var js := {"vertices": v.size(), "triangles": int(idx.size() / 3.0), "has_uv": u.size() == v.size(), "has_uv2": u2.size() == v.size(),
		"has_color": c.size() == v.size()}
	var fj := FileAccess.open(a[2], FileAccess.WRITE)
	fj.store_string(JSON.stringify(js))
	fj.close()
	print("DUMP ", js)
	quit(0)
