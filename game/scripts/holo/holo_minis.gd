class_name HoloMinis
extends RefCounted
## Tiny 3D models of the places, for the holo map (holo round 3, Oct 12, 2026).
##
##   HoloMinis.for_place(place, scene)  -> {mesh, size, tris, real, kind, offset, pad_r, target}
##
## A place that has a model in the hub (the garage, the gazebo, the Sparring Grounds) gets its real GLB scenes merged
## into ONE mesh in real metres (collision and scripts never come along: the scenes are only read, never added to the
## tree). Any other place gets a small generic mini built from simple shapes in code by kind: a tent for a camp, a
## standing stone for a waypoint or a view, a little arch for a portal, landmark or waterfall, a crate for the rest.
## The map scales a mini to the disc (real metres x disc scale x a readability boost) every time it zooms.
##   mesh     ArrayMesh, one surface: vertex colour = the model's own colour (linear), CUSTOM0 = smoothed normal (for the
##            outline pass)
##   size     the mini's bounds in real metres
##   offset   where the model stands, in region metres from the place's own spot (Vector2)
##   target   how wide the mini should read at zoom x1, in disc metres
## Interior places (the loft) have no mini of their own: they return {}.

const BUILDING := ["hub_shell", "hub_mound", "hub_door", "hub_loft"]
const GAZEBO := "res://assets/stations/gazebo_holotable.glb"
const GROUNDS := "res://data/sparring/grounds.json"
const SPARRING_DIR := "res://assets/sparring/"
## Triangle caps per mini (the pieces with the least area are dropped first).
const TRI_CAP := {"garage": 8000, "gazebo": 6000, "sparring": 9000}
## Pieces whose names hold one of these are left out of a mini: thin roots, vines, seams and railings are only
## scribble at this size and spoil the outline.
const DETAIL_SKIP := ["root", "vine", "seam", "railing", "leaf", "strand", "cable"]
## Footprint at zoom x1 in disc metres: modelled places (the garage; the Sparring Grounds take 60 % of it), then the
## generic ones.
## (Round 3b: the garage is the hero of the disc, twice as wide as in round 3, so its door shows on a small picture; the gazebo and the grounds are smaller.)
const TARGET_REAL := 0.42
const TARGET_GAZEBO := 0.19
const TARGET_GROUNDS := 0.16
const TARGET_GENERIC := 0.10

## The real models come thinned from files baked ahead of time (the thinning takes seconds): tools/bake_holo_minis.gd
## writes them. With a file missing the mini is built the slow way at load, so nothing breaks.
const BAKED_DIR := "res://assets/holo_minis/"

static var _cache: Dictionary = {}
## The baker turns the baked files off while it builds fresh ones.
static var baked_off: bool = false


## The kind of generic mini a place gets ("tent", "stone", "arch", "crate"), by its id, note and type.
static func generic_kind(p: Dictionary) -> String:
	var id := str(p.get("id", "")).to_lower()
	var note := str(p.get("note", "")).to_lower()
	if id.contains("camp") or id.contains("fire") or note.contains("camp"):
		return "tent"
	match str(p.get("type", "")):
		"pad", "landmark", "falls":
			return "arch"
		"view", "trail", "water":
			return "stone"
	return "crate"


## True for places inside a bigger model (the loft is part of the garage): they keep a small pin.
static func is_interior(p: Dictionary) -> bool:
	return bool(p.get("interior", false)) and str(p.get("id", "")) != "garage"


static func for_place(p: Dictionary, scene: Node = null) -> Dictionary:
	if is_interior(p):
		return {}
	var id := str(p.get("id", ""))
	var key := id if id in ["garage", "gazebo", "sparring"] else "generic_" + generic_kind(p)
	if _cache.has(key) and key.begins_with("generic_"):
		return _cache[key]
	var place_at := Vector2(float(p.get("x", 0.0)), float(p.get("z", 0.0)))
	var r: Dictionary
	match id:
		"garage":
			r = _baked(id, place_at)
			if r.is_empty():
				r = _garage(scene, place_at)
		"gazebo":
			r = _baked(id, place_at)
			if r.is_empty():
				r = _gazebo(scene, place_at)
		"sparring":
			r = _baked(id, place_at)
			if r.is_empty():
				r = _sparring(place_at)
		_:
			r = _generic(generic_kind(p))
	if r.is_empty():
		r = _generic(generic_kind(p))
	_cache[key] = r
	return r


## A baked real model: {mesh, ...} from res://assets/holo_minis/<id>.res, or {} when there is none.
static func _baked(id: String, place_at: Vector2) -> Dictionary:
	var path := BAKED_DIR + id + ".res"
	if baked_off or not ResourceLoader.exists(path):
		return {}
	var m := load(path) as ArrayMesh
	if m == null or not m.has_meta("mini"):
		return {}
	var r: Dictionary = (m.get_meta("mini") as Dictionary).duplicate()
	r["mesh"] = m
	r["offset"] = (r["world"] as Vector2) - place_at
	# how wide it reads is a map setting, not part of the baked shape
	r["target"] = {"garage": TARGET_REAL, "gazebo": TARGET_GAZEBO, "sparring": TARGET_GROUNDS}[id]
	return r


## Builds the three real minis the slow way against the live hub `scene` and saves them to BAKED_DIR (run from
## tools/bake_holo_minis.gd). Returns what was written, one line per model.
static func bake(scene: Node, places: Array) -> PackedStringArray:
	var out := PackedStringArray()
	baked_off = true
	clear_cache()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(BAKED_DIR))
	for p: Variant in places:
		var pd := p as Dictionary
		var id := str(pd.get("id", ""))
		if not id in ["garage", "gazebo", "sparring"]:
			continue
		var r := for_place(pd, scene)
		var m := r.get("mesh") as ArrayMesh
		if m == null or not bool(r.get("real", false)):
			out.append("%s: nothing to bake" % id)
			continue
		var meta := r.duplicate()
		meta.erase("mesh")
		meta.erase("offset")
		m.set_meta("mini", meta)
		var err := ResourceSaver.save(m, BAKED_DIR + id + ".res")
		out.append("%s: %d tris, size %s, saved (%s)" % [id, int(r["tris"]), str(r["size"]), error_string(err)])
	baked_off = false
	clear_cache()
	return out


## Forget the cached minis (tests that change the scene).
static func clear_cache() -> void:
	_cache.clear()


## Triangles in a mesh.
static func tri_count(m: Mesh) -> int:
	var n := 0
	for s: int in m.get_surface_count():
		var arrays := m.surface_get_arrays(s)
		var idx: Variant = arrays[Mesh.ARRAY_INDEX]
		if idx is PackedInt32Array and not (idx as PackedInt32Array).is_empty():
			n += int((idx as PackedInt32Array).size() / 3.0)
		else:
			n += int((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size() / 3.0)
	return n


# --- the real models --------------------------------------------------------------------------------------------

static func _garage(scene: Node, place_at: Vector2) -> Dictionary:
	var origin := Vector3.ZERO
	var yaw := 0.0
	if scene:
		var g := scene.find_child("Garage", true, false) as Node3D
		if g and g.is_inside_tree():
			origin = g.global_position
			yaw = g.global_rotation.y
	var parts: Array[Dictionary] = []
	for nm: String in BUILDING:
		parts.append({"path": "res://assets/hub/%s.glb" % nm, "xf": Transform3D.IDENTITY})
	var out := _merge(parts, int(TRI_CAP["garage"]), Basis(Vector3.UP, yaw))
	if out.is_empty():
		return out
	out["offset"] = Vector2(origin.x, origin.z) - place_at
	out["world"] = Vector2(origin.x, origin.z)
	out["kind"] = "garage"
	# which way the big door faces (in the mesh's own frame), so the map can turn the mini to show it
	var door := _bounds_centre("res://assets/hub/hub_door.glb", Basis(Vector3.UP, yaw))
	var whole_c: Vector3 = out["centre"]
	var dd := Vector2(door.x - whole_c.x, door.z - whole_c.z)
	out["door_dir"] = dd.normalized() if dd.length() > 0.01 else Vector2(0.0, 1.0)
	return out


static func _gazebo(scene: Node, place_at: Vector2) -> Dictionary:
	var origin := Vector3(-16.0, 0.0, 38.0)
	var yaw := atan2(-0.8, -0.6) # the hub scene's own turn for the gazebo
	if scene:
		var g := scene.find_child("gazebo_holotable", true, false) as Node3D
		if g and g.is_inside_tree():
			origin = g.global_position
			yaw = g.global_rotation.y
	var out := _merge([{"path": GAZEBO, "xf": Transform3D.IDENTITY}], int(TRI_CAP["gazebo"]), Basis(Vector3.UP, yaw))
	if out.is_empty():
		return out
	out["offset"] = Vector2(origin.x, origin.z) - place_at
	out["world"] = Vector2(origin.x, origin.z)
	out["kind"] = "gazebo"
	out["target"] = TARGET_GAZEBO
	return out


## The Sparring Grounds' stones, posts, torches, sign, bench, rack and training pieces, placed like the grounds do.
static func _sparring(place_at: Vector2) -> Dictionary:
	if not FileAccess.file_exists(GROUNDS):
		return {}
	var g: Variant = JSON.parse_string(FileAccess.get_file_as_string(GROUNDS))
	if not g is Dictionary:
		return {}
	var gd: Dictionary = g
	var c: Array = gd.get("centre", [0.0, 0.0, 0.0])
	var centre := Vector3(float(c[0]), 0.0, float(c[2]))
	var e: Array = gd.get("entrance_toward", [0.0, 0.0, 0.0])
	var to_e := Vector3(float(e[0]) - centre.x, 0.0, float(e[2]) - centre.z)
	var base_yaw := atan2(to_e.x, to_e.z) if to_e.length() > 0.01 else 0.0
	var parts: Array[Dictionary] = []
	for p: Variant in gd.get("pieces", []):
		var pd: Dictionary = p
		var path := SPARRING_DIR + str(pd.get("piece", "")) + ".glb"
		if ResourceLoader.exists(path):
			parts.append({"path": path, "xf": _ring_xf(pd, base_yaw), "keep": true})
	var target_models := {"dummy": "training_dummy", "construct": "crystal_construct"}
	for t: Variant in gd.get("targets", []):
		var td: Dictionary = t
		var mdl := str(target_models.get(str(td.get("type", "")), ""))
		if mdl == "":
			continue
		var at := _ring_spot(float(td.get("a", 0.0)), float(td.get("r", 0.0)), base_yaw)
		var to_c := -at
		parts.append({"path": SPARRING_DIR + mdl + ".glb", "xf": Transform3D(Basis(Vector3.UP, atan2(to_c.x, to_c.z)), at), "keep": true})
	var out := _merge(parts, int(TRI_CAP["sparring"]), Basis.IDENTITY)
	if out.is_empty():
		return out
	out["offset"] = Vector2(centre.x, centre.z) - place_at
	out["world"] = Vector2(centre.x, centre.z)
	out["kind"] = "sparring"
	out["target"] = TARGET_GROUNDS
	return out


## The middle of a GLB scene's meshes (turned by `rot`), in real metres.
static func _bounds_centre(path: String, rot: Basis) -> Vector3:
	if not ResourceLoader.exists(path):
		return Vector3.ZERO
	var ps := load(path) as PackedScene
	if ps == null:
		return Vector3.ZERO
	var root := ps.instantiate()
	var pieces: Array[Dictionary] = []
	_collect(root, root, Transform3D(rot, Vector3.ZERO), pieces)
	root.free()
	var lo := Vector3(1e9, 1e9, 1e9)
	var hi := Vector3(-1e9, -1e9, -1e9)
	for pc: Dictionary in pieces:
		var bb := (pc["xf"] as Transform3D) * (pc["mesh"] as Mesh).get_aabb()
		lo = lo.min(bb.position)
		hi = hi.max(bb.end)
	return (lo + hi) * 0.5 if not pieces.is_empty() else Vector3.ZERO


static func _ring_spot(a_deg: float, r: float, base_yaw: float) -> Vector3:
	var yaw := base_yaw + deg_to_rad(a_deg)
	return Vector3(sin(yaw) * r, 0.0, cos(yaw) * r)


static func _ring_xf(p: Dictionary, base_yaw: float) -> Transform3D:
	var at := _ring_spot(float(p.get("a", 0.0)), float(p.get("r", 0.0)), base_yaw)
	var f: Variant = p.get("face", "centre")
	var yaw := 0.0
	if f is String and f == "centre":
		yaw = atan2(-at.x, -at.z)
	elif f is String and f == "out":
		yaw = atan2(at.x, at.z)
	else:
		yaw = deg_to_rad(float(f))
	return Transform3D(Basis(Vector3.UP, yaw), at)


## Merges the meshes of GLB scenes into one single-surface mesh. parts: [{path, xf}]; `rot` turns the whole thing.
## When the total passes `cap` triangles the whole thing is thinned to about that many (_cluster). Meshes under a collision or non-visible node are skipped. Returns {} if nothing could be read.
static func _merge(parts: Array, cap: int, rot: Basis) -> Dictionary:
	var pieces: Array[Dictionary] = []   # {mesh, xf, cols: PackedColorArray per surface, tris, area}
	for part: Dictionary in parts:
		var path := str(part["path"])
		if not ResourceLoader.exists(path):
			continue
		var ps := load(path) as PackedScene
		if ps == null:
			continue
		var root := ps.instantiate()
		_collect(root, root, Transform3D(rot, Vector3.ZERO) * (part["xf"] as Transform3D), pieces)
		root.free()
	if pieces.is_empty():
		return {}
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	for pc: Dictionary in pieces:
		var m := pc["mesh"] as Mesh
		var xf := pc["xf"] as Transform3D
		var nb := xf.basis.inverse().transposed()
		var flip := xf.basis.determinant() < 0.0
		for s: int in m.get_surface_count():
			var arrays := m.surface_get_arrays(s)
			if arrays.is_empty() or arrays[Mesh.ARRAY_VERTEX] == null:
				continue
			var vs := arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array
			var ns: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL] if arrays[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
			var col := (pc["cols"] as PackedColorArray)[s]
			var count := idx.size() if not idx.is_empty() else vs.size()
			for k: int in count:
				# a mirrored node (negative scale) turns its triangles inside out: swap two corners of each to put them right
				var kk := k
				if flip:
					kk = k - (k % 3) + [0, 2, 1][k % 3]
				var vi := idx[kk] if not idx.is_empty() else kk
				verts.append(xf * vs[vi])
				norms.append((nb * ns[vi]).normalized() if vi < ns.size() else Vector3.UP)
				cols.append(col)
	if verts.is_empty():
		return {}
	if int(verts.size() / 3.0) > cap:
		var small := _cluster(verts, norms, cols, cap)
		verts = small[0]
		norms = small[1]
		cols = small[2]
	var out := _pack(verts, norms, cols)
	out.merge({"real": true, "target": TARGET_REAL, "offset": Vector2.ZERO, "kind": ""}, true)
	return out


## Cuts a triangle-corner soup down to about `cap` triangles by vertex clustering: corners falling in the same cell of
## a 3D grid become one point (their average), and triangles that collapse are dropped. The whole model stays, coarser,
## each triangle keeping its own paint. The grid is sized from the surface area and refined twice to land near the cap.
## Returns [verts, norms, cols] (3 corners per triangle). Slow on big models (a second or two): the game loads the
## result from the baked files instead (see bake()).
static func _cluster(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray, cap: int) -> Array:
	var n_tri := int(verts.size() / 3.0)
	var lo := Vector3(1e9, 1e9, 1e9)
	var hi := Vector3(-1e9, -1e9, -1e9)
	var area := 0.0
	for t: int in n_tri:
		var a := verts[t * 3]
		var b := verts[t * 3 + 1]
		var c := verts[t * 3 + 2]
		lo = lo.min(a).min(b).min(c)
		hi = hi.max(a).max(b).max(c)
		area += (b - a).cross(c - a).length() * 0.5
	var cell := sqrt(2.0 * area / float(cap))
	var best: Array = []
	for _try: int in 4:
		var sums := PackedVector3Array()
		var cnt := PackedInt32Array()
		var ids := {}
		var corner := PackedInt32Array()
		corner.resize(verts.size())
		var inv := 1.0 / cell
		for i: int in verts.size():
			var v := (verts[i] - lo) * inv
			var key := int(v.x) | (int(v.y) << 21) | (int(v.z) << 42)
			var id: int = ids.get(key, -1)
			if id < 0:
				id = sums.size()
				ids[key] = id
				sums.append(Vector3.ZERO)
				cnt.append(0)
			sums[id] += verts[i]
			cnt[id] += 1
			corner[i] = id
		var ov := PackedVector3Array()
		var on := PackedVector3Array()
		var oc := PackedColorArray()
		for t: int in n_tri:
			var i0 := corner[t * 3]
			var i1 := corner[t * 3 + 1]
			var i2 := corner[t * 3 + 2]
			if i0 == i1 or i1 == i2 or i0 == i2:
				continue
			var a := sums[i0] / float(cnt[i0])
			var b := sums[i1] / float(cnt[i1])
			var c := sums[i2] / float(cnt[i2])
			var n := (b - a).cross(c - a)
			if n.length() < 1e-12:
				continue
			n = n.normalized()
			# keep the original facing: the new flat normal agrees with the old one
			if n.dot(norms[t * 3] + norms[t * 3 + 1] + norms[t * 3 + 2]) < 0.0:
				n = -n
			ov.append(a)
			ov.append(b)
			ov.append(c)
			on.append(n)
			on.append(n)
			on.append(n)
			oc.append(cols[t * 3])
			oc.append(cols[t * 3])
			oc.append(cols[t * 3])
		var got := int(ov.size() / 3.0)
		best = [ov, on, oc]
		if got <= cap and got >= int(cap * 0.7):
			break
		cell *= sqrt(float(got) / float(cap))
	return best


## Builds the final mesh from triangle-corner arrays (3 per triangle): stands it on y = 0, and stores a smoothed
## normal (corners at one spot averaged) in CUSTOM0, which the outline pass grows the shape along without tearing it
## open at the hard edges.
static func _pack(verts: PackedVector3Array, norms: PackedVector3Array, cols: PackedColorArray) -> Dictionary:
	var lo := Vector3(1e9, 1e9, 1e9)
	var hi := Vector3(-1e9, -1e9, -1e9)
	for v: Vector3 in verts:
		lo = lo.min(v)
		hi = hi.max(v)
	var sums := {}
	for i: int in verts.size():
		var key := Vector3i((verts[i] * 200.0).round())
		sums[key] = (sums[key] as Vector3 if sums.has(key) else Vector3.ZERO) + norms[i]
	var smooth := PackedFloat32Array()
	smooth.resize(verts.size() * 3)
	var shifted := PackedVector3Array()
	shifted.resize(verts.size())
	for i: int in verts.size():
		var sn: Vector3 = sums[Vector3i((verts[i] * 200.0).round())]
		sn = sn.normalized() if sn.length() > 0.25 else norms[i]
		smooth[i * 3] = sn.x
		smooth[i * 3 + 1] = sn.y
		smooth[i * 3 + 2] = sn.z
		shifted[i] = verts[i] - Vector3(0.0, lo.y, 0.0)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = shifted
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_COLOR] = cols
	arrays[Mesh.ARRAY_CUSTOM0] = smooth
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, Mesh.ARRAY_CUSTOM_RGB_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	var size := hi - lo
	return {"mesh": mesh, "size": size, "tris": int(verts.size() / 3.0), "pad_r": maxf(size.x, size.z) * 0.5 * 1.08,
		"centre": (lo + hi) * 0.5}


static func _collect(node: Node, root: Node, root_xf: Transform3D, out: Array[Dictionary]) -> void:
	var low := node.name.to_lower()
	if low.contains("collision") or low.contains("col_") or node is CollisionObject3D or node is CollisionShape3D:
		return
	for w: String in DETAIL_SKIP:
		if low.contains(w):
			return
	# the table's own hologram (map, globe and mount) is not part of the gazebo's shape
	if low.begins_with("holotable_") or low.begins_with("holo_anchor"):
		return
	if node is Node3D and not (node as Node3D).visible:
		return
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		var mi := node as MeshInstance3D
		var xf := Transform3D.IDENTITY
		var n: Node = node
		while n != null and n != root:
			xf = (n as Node3D).transform * xf
			n = n.get_parent()
		xf = root_xf * xf
		var m := mi.mesh
		var cols := PackedColorArray()
		var tris := 0
		var area := 0.0
		var bb := xf * m.get_aabb()
		area = bb.size.x * bb.size.z + bb.size.x * bb.size.y + bb.size.y * bb.size.z
		for s: int in m.get_surface_count():
			cols.append(_surface_colour(mi, s))
		tris = tri_count(m)
		out.append({"mesh": m, "xf": xf, "cols": cols, "tris": tris, "area": area})
	for c: Node in node.get_children():
		_collect(c, root, root_xf, out)


## A surface's own colour (linear): its material's albedo colour times the average of its albedo picture, so the mini
## keeps the model's real paint. The hub's models carry the toon ShaderMaterial the import rules make (parameters
## "albedo" and "albedo_texture"); a plain StandardMaterial3D works too. No usable material: a plain warm grey.
static func _surface_colour(mi: MeshInstance3D, s: int) -> Color:
	var mat := mi.get_active_material(s)
	var c := Color(0.55, 0.53, 0.5)
	var tex: Texture2D = null
	if mat is BaseMaterial3D:
		c = (mat as BaseMaterial3D).albedo_color
		tex = (mat as BaseMaterial3D).albedo_texture
	elif mat is ShaderMaterial:
		var sm := mat as ShaderMaterial
		var a: Variant = sm.get_shader_parameter("albedo")
		if a is Color:
			c = a
		var t: Variant = sm.get_shader_parameter("albedo_texture")
		if t is Texture2D:
			tex = t
	if tex != null:
		c *= _texture_mean(tex)
	c.a = 1.0
	return c.srgb_to_linear()


static var _tex_means: Dictionary = {}


## The average colour (sRGB) of a texture, from a grid of samples.
static func _texture_mean(t: Texture2D) -> Color:
	var key := t.get_instance_id()
	if _tex_means.has(key):
		return _tex_means[key]
	var avg := Color(1, 1, 1, 1)
	var img := t.get_image()
	if img != null and not img.is_empty():
		if img.is_compressed():
			img.decompress()
		if not img.is_compressed():
			var w := img.get_width()
			var h := img.get_height()
			var sum := Vector3.ZERO
			var n := 0
			for gy: int in 8:
				for gx: int in 8:
					var px := img.get_pixel(int((gx + 0.5) / 8.0 * w), int((gy + 0.5) / 8.0 * h))
					sum += Vector3(px.r, px.g, px.b)
					n += 1
			sum /= float(maxi(n, 1))
			avg = Color(sum.x, sum.y, sum.z, 1.0)
	_tex_means[key] = avg
	return avg


# --- generic shapes ---------------------------------------------------------------------------------------------

## A tiny mesh builder: flat-shaded boxes, prisms and cones in real metres, coloured by `tone` (sRGB) times a shade.
class Shapes:
	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var cols := PackedColorArray()
	var tris := 0
	## The paint of the piece being added.
	var tone := Color(0.7, 0.7, 0.7)
	## A point inside the piece being added: faces are turned to look away from it.
	var inside := Vector3.ZERO

	## A triangle with its normal turned away from `inside` (Godot's front faces wind clockwise from outside).
	func tri(a: Vector3, b: Vector3, c: Vector3, lum: float) -> void:
		var n := (b - a).cross(c - a)
		if n.length() < 1e-9:
			return
		n = n.normalized()
		var order: Array[Vector3] = [a, c, b]
		if n.dot((a + b + c) / 3.0 - inside) < 0.0:
			n = -n
			order = [a, b, c]
		var col := Color(tone.r * lum, tone.g * lum, tone.b * lum, 1.0).srgb_to_linear()
		for v: Vector3 in order:
			verts.append(v)
			norms.append(n)
			cols.append(col)
		tris += 1

	func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, lum: float) -> void:
		tri(a, b, c, lum)
		tri(a, c, d, lum)

	## A box of `size` centred on `at` (its bottom at at.y - size.y/2), turned by xf's basis.
	func box(xf: Transform3D, size: Vector3, lum: float = 1.0) -> void:
		var h := size * 0.5
		inside = xf.origin
		var p: Array[Vector3] = []
		for i: int in 8:
			p.append(xf * Vector3(h.x if i & 1 else -h.x, h.y if i & 2 else -h.y, h.z if i & 4 else -h.z))
		# faces, wound counter-clockwise from outside
		quad(p[1], p[5], p[7], p[3], lum)   # +x
		quad(p[4], p[0], p[2], p[6], lum)   # -x
		quad(p[2], p[3], p[7], p[6], lum)   # +y
		quad(p[0], p[4], p[5], p[1], lum * 0.7)   # -y
		quad(p[4], p[6], p[7], p[5], lum)   # +z
		quad(p[0], p[1], p[3], p[2], lum)   # -z

	## A cone / tapered prism with `sides` sides: bottom radius r0 at y0, top radius r1 at y1 (r1 = 0 for a point).
	func taper(at: Vector3, r0: float, r1: float, y0: float, y1: float, sides: int, lum: float = 1.0, twist: float = 0.0) -> void:
		inside = at + Vector3(0.0, (y0 + y1) * 0.5, 0.0)
		for i: int in sides:
			var a0 := TAU * float(i) / float(sides) + twist
			var a1 := TAU * float(i + 1) / float(sides) + twist
			var b0 := at + Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var b1 := at + Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var t0 := at + Vector3(cos(a0) * r1, y1, sin(a0) * r1)
			var t1 := at + Vector3(cos(a1) * r1, y1, sin(a1) * r1)
			if r1 > 0.001:
				quad(b0, t0, t1, b1, lum)
				tri(at + Vector3(0.0, y1, 0.0), t1, t0, lum)
			else:
				tri(b0, t0, b1, lum)
			tri(at + Vector3(0.0, y0, 0.0), b0, b1, lum * 0.7)


static func _generic(kind: String) -> Dictionary:
	var s := Shapes.new()
	match kind:
		"tent":
			# an A-frame canvas tent 5 m wide, 6 m long, 3.4 m high, a dark doorway and a wooden ridge pole
			var w := 2.5
			var l := 3.0
			var h := 3.4
			s.tone = Color(0.84, 0.66, 0.4)
			s.inside = Vector3(0.0, h * 0.4, 0.0)
			s.quad(Vector3(-w, 0, -l), Vector3(0, h, -l), Vector3(0, h, l), Vector3(-w, 0, l), 1.0)
			s.quad(Vector3(w, 0, l), Vector3(0, h, l), Vector3(0, h, -l), Vector3(w, 0, -l), 0.82)
			s.tri(Vector3(w, 0, -l), Vector3(0, h, -l), Vector3(-w, 0, -l), 0.9)
			s.quad(Vector3(-w, 0, -l), Vector3(w, 0, -l), Vector3(w, 0, l), Vector3(-w, 0, l), 0.4)
			s.tone = Color(0.2, 0.14, 0.1)
			s.tri(Vector3(-w, 0, l), Vector3(0, h, l), Vector3(w, 0, l), 1.0)
			s.tone = Color(0.5, 0.33, 0.2)
			s.box(Transform3D(Basis.IDENTITY, Vector3(0, h + 0.2, 0)), Vector3(0.4, 0.4, l * 2.0 + 1.2), 1.0)
		"stone":
			# a standing stone: five-sided, leaning, broken at the top, with a lower stone beside it
			s.tone = Color(0.6, 0.61, 0.64)
			s.taper(Vector3.ZERO, 1.7, 1.0, 0.0, 4.2, 5, 1.0, 0.3)
			s.tone = Color(0.74, 0.74, 0.7)
			s.taper(Vector3(0, 0, 0), 1.0, 0.0, 4.2, 5.4, 5, 1.0, 0.3)
			s.tone = Color(0.5, 0.52, 0.55)
			s.taper(Vector3(2.4, 0, 1.2), 1.0, 0.6, 0.0, 1.8, 5, 1.0, 1.0)
		"arch":
			# two pillars and a half-ring on top, 8 m wide
			var rr := 3.4
			var th := 0.9
			s.tone = Color(0.72, 0.7, 0.64)
			for sgn: float in [-1.0, 1.0]:
				s.box(Transform3D(Basis.IDENTITY, Vector3(sgn * rr, 2.2, 0.0)), Vector3(th, 4.4, th * 1.1), 1.0)
			s.tone = Color(0.82, 0.78, 0.66)
			var steps := 8
			for i: int in steps:
				var a := PI * (float(i) + 0.5) / float(steps)
				var ctr := Vector3(-cos(a) * rr, 4.4 + sin(a) * rr * 0.55, 0.0)
				var tilt := Basis(Vector3.BACK, atan2(-sin(a) * rr, cos(a) * rr * 0.55))
				s.box(Transform3D(tilt, ctr), Vector3(th, PI * rr / float(steps) * 1.15, th * 1.1), 1.0)
		_:
			# a wooden crate: a box with a lid and darker bands
			s.tone = Color(0.66, 0.46, 0.25)
			s.box(Transform3D(Basis.IDENTITY, Vector3(0, 1.1, 0)), Vector3(3.2, 2.2, 3.2), 1.0)
			s.tone = Color(0.8, 0.6, 0.36)
			s.box(Transform3D(Basis.IDENTITY, Vector3(0, 2.35, 0)), Vector3(3.5, 0.3, 3.5), 1.0)
			s.tone = Color(0.34, 0.22, 0.13)
			s.box(Transform3D(Basis.IDENTITY, Vector3(0, 1.1, 0)), Vector3(3.4, 0.35, 3.4), 1.0)
	var out := _pack(s.verts, s.norms, s.cols)
	out.merge({"real": false, "pad_r": maxf((out["size"] as Vector3).x, (out["size"] as Vector3).z) * 0.5 * 1.15,
		"target": TARGET_GENERIC, "offset": Vector2.ZERO, "kind": kind}, true)
	return out
