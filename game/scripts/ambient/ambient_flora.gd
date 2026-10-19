extends Node3D
## A little extra flora where the hub region is bare (life_v3, Claude, Oct 11, 2026): reeds and lily pads on
## the far lake shores and river banks (beyond the polish bank plants' 1300 m reach), glow mushrooms and orb
## flowers on the far trail sides. Rows come from res://data/life/flora_v3.json (tools/life_v3/bake_habitat.py),
## by 128 m chunk. One MultiMesh per species and chunk, built only when the player is near and freed when far,
## no collision, no shadows from the small ones. Nothing is placed near the clearing.

const PATH := "res://data/life/flora_v3.json"

var chunk_m: float = 128.0
var species: Dictionary = {}
var view_m: Dictionary = {}
var chunks: Dictionary = {}       # species -> {key -> rows}
var built: Dictionary = {}        # "species|key" -> MultiMeshInstance3D
var extra_m: float = 40.0
## species -> a fauna_v3 plant GLB drawn instead of the stand-in mesh (ambient_kinds.json "flora_models")
var swap: Dictionary = {}
var _meshes: Dictionary = {}
var _keys: Array = []             # every "species|key"
var _cursor: int = 0


func load_file(path: String = PATH) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return false
	var d: Variant = JSON.parse_string(f.get_as_text())
	if not (d is Dictionary):
		return false
	chunk_m = float(d.get("chunk_m", 128.0))
	species = d.get("species", {})
	view_m = d.get("view_m", {})
	chunks = d.get("chunks", {})
	for sp: String in chunks:
		for k: String in (chunks[sp] as Dictionary):
			_keys.append("%s|%s" % [sp, k])
	return true


func instance_count() -> int:
	var n := 0
	for k: String in built:
		n += (built[k] as MultiMeshInstance3D).multimesh.instance_count
	return n


## Checks a few chunks per call (spread over frames): builds the ones in reach, frees the far ones.
func update(at: Vector3, per_call: int = 12) -> void:
	if _keys.is_empty():
		return
	for _i in mini(per_call, _keys.size()):
		_cursor = (_cursor + 1) % _keys.size()
		var key: String = _keys[_cursor]
		var parts := key.split("|")
		var cc := parts[1].split("_")
		var cx := (float(cc[0]) + 0.5) * chunk_m
		var cz := (float(cc[1]) + 0.5) * chunk_m
		var reach := float(view_m.get(parts[0], 90.0)) + extra_m + chunk_m * 0.71
		var d := Vector2(at.x - cx, at.z - cz).length()
		if d < reach and not built.has(key):
			_build(key, parts[0], parts[1], Vector3(cx, 0.0, cz))
		elif d > reach + 60.0 and built.has(key):
			(built[key] as Node).queue_free()
			built.erase(key)


func _mesh(sp: String) -> Mesh:
	if _meshes.has(sp):
		return _meshes[sp]
	var m: Mesh = null
	var glb := str(swap.get(sp, ""))
	if glb != "" and ResourceLoader.exists(glb):
		m = _mesh_from_scene(glb)
	if m == null:
		var path := str((species.get(sp, {}) as Dictionary).get("mesh", ""))
		m = load(path) as Mesh if path != "" and ResourceLoader.exists(path) else null
	_meshes[sp] = m
	return m


## One mesh from every MeshInstance3D of a model (their transforms baked in, materials kept per surface).
static func _mesh_from_scene(path: String) -> Mesh:
	var ps := load(path) as PackedScene
	if ps == null:
		return null
	var top := ps.instantiate() as Node3D
	var out := ArrayMesh.new()
	for n: Node in top.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		var xf := Transform3D.IDENTITY
		var c: Node = mi
		while c != null and c != top:
			if c is Node3D:
				xf = (c as Node3D).transform * xf
			c = c.get_parent()
		for si in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(si)
			var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			for i in verts.size():
				verts[i] = xf * verts[i]
			arr[Mesh.ARRAY_VERTEX] = verts
			if arr[Mesh.ARRAY_NORMAL] != null:
				var nr: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
				for i in nr.size():
					nr[i] = (xf.basis * nr[i]).normalized()
				arr[Mesh.ARRAY_NORMAL] = nr
			arr[Mesh.ARRAY_BONES] = null
			arr[Mesh.ARRAY_WEIGHTS] = null
			arr[Mesh.ARRAY_TANGENT] = null
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
			var mat := mi.get_active_material(si)
			out.surface_set_material(out.get_surface_count() - 1, mat)
	top.free()
	return out if out.get_surface_count() > 0 else null


func _build(key: String, sp: String, ck: String, origin: Vector3) -> void:
	var mesh := _mesh(sp)
	if mesh == null:
		return
	var rows: Array = (chunks[sp] as Dictionary)[ck]
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = rows.size()
	for i in rows.size():
		var r: Array = rows[i]
		var b := Basis(Vector3.UP, deg_to_rad(float(r[3]))).scaled(Vector3.ONE * float(r[4]))
		mm.set_instance_transform(i, Transform3D(b, Vector3(float(r[0]), float(r[1]), float(r[2])) - origin))
	var mi := MultiMeshInstance3D.new()
	mi.name = key.replace("|", "__")
	mi.multimesh = mm
	mi.position = origin
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = float(view_m.get(sp, 90.0)) + chunk_m * 0.71
	mi.visibility_range_end_margin = 10.0
	mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	add_child(mi)
	built[key] = mi
