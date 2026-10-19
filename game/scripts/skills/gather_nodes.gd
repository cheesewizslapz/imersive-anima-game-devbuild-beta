extends Node3D
## Makes the gathering nodes of a scene (skills helper, Oct 12, 2026), added by AdventureSkills to any scene with hub
## flora. data/skills/nodes.json says which flora species are nodes: for each, the `per_hub` nearest plants of that
## species to the clearing (within radius_m) become a node (scripts/skills/gather_node.gd) bound to their MultiMesh
## instance, so the real plant falls, dulls or shrinks. Fishing spots sit on the hub's real water (data/water.json):
## the water vertices nearest each spot's `near` point (the M map's River bank, the falls pool and the oxbow lake).

const NODE := preload("res://scripts/skills/gather_node.gd")
const WATER := "res://data/water.json"

var made: int = 0


func _ready() -> void:
	name = "GatherNodes"
	var ads := get_node_or_null(^"/root/AdventureSkills")
	if ads == null:
		return
	var nd: Dictionary = ads.get("nodes_data")
	var near := get_parent().get_node_or_null(^"Flora/Near")
	if near:
		_flora_nodes(nd, near)
	_fishing_spots(nd)


func _flora_nodes(nd: Dictionary, near: Node) -> void:
	var c: Array = nd.get("centre", [0, 0, 30])
	var centre := Vector3(float(c[0]), float(c[1]), float(c[2]))
	var radius := float(nd.get("radius_m", 70.0))
	var reach := float(nd.get("reach_m", 2.5))
	var kinds: Dictionary = nd.get("kinds", {})
	var chunks: Dictionary = {}       # species -> Array of FloraChunk
	for ch: Node in near.find_children("*", "", true, false):
		var f := str(ch.get("data_file")) if ch.get("data_file") != null else ""
		if f == "":
			continue
		var species := f.get_file().get_basename().trim_prefix("near_")
		if kinds.has(species):
			if not chunks.has(species):
				chunks[species] = []
			(chunks[species] as Array).append(ch)
	for species: String in kinds:
		var d: Dictionary = kinds[species]
		var found: Array = []
		for ch: Node3D in chunks.get(species, []):
			var rows: Array = ch.call("_rows")
			for i: int in rows.size():
				var r: Array = rows[i]
				if r.size() < 5:
					continue
				var lx := FloraChunk.row_transform(r)
				var gp := ch.global_transform * lx.origin
				var dist := Vector2(gp.x - centre.x, gp.z - centre.z).length()
				if dist <= radius:
					found.append([dist, ch, i, lx, float(r[4])])
		found.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		var kept := 0
		for f: Array in found:
			if kept >= int(d.get("per_hub", 3)):
				break
			var ch: Node3D = f[1]
			var at := ch.global_transform * (f[3] as Transform3D).origin
			var twin := _taken(at)
			if twin:
				# two plants on one spot (overlapping placements): one node that hides and regrows both
				(twin.get("twins") as Array).append([ch, int(f[2]), f[3]])
				continue
			var k := kept
			kept += 1
			var n: Node3D = NODE.new()
			n.name = "%s_%d" % [species, k]
			n.call("setup", species, d, reach)
			n.set("chunk", ch)
			n.set("index", int(f[2]))
			n.set("local_xf", f[3])
			var sz := _size(ch, float(f[4]), str(d.get("skill", "")))
			n.set("radius", sz.x)
			n.set("height", sz.y)
			add_child(n)
			n.global_position = ch.global_transform * (f[3] as Transform3D).origin
			made += 1


## Radius and height of one plant from its mesh bounds and its row scale.
func _taken(at: Vector3) -> Node3D:
	for c: Node in get_children():
		if (c as Node3D).global_position.distance_to(at) < 1.2:
			return c as Node3D
	return null


func _size(ch: Node, row_scale: float, skill: String) -> Vector2:
	var mm: Variant = ch.get("multimesh")
	if mm is MultiMesh and (mm as MultiMesh).mesh:
		var bb := (mm as MultiMesh).mesh.get_aabb()
		var r := maxf(bb.size.x, bb.size.z) * 0.5 * row_scale
		if skill == "woodcutting":
			r = minf(r * 0.25, 1.4)   # a tree's reach is measured from its trunk, not its crown
		return Vector2(clampf(r, 0.3, 3.0), clampf(bb.size.y * row_scale, 0.4, 30.0))
	return Vector2(0.6, 2.0) if skill == "woodcutting" else Vector2(0.5, 0.8)


func _fishing_spots(nd: Dictionary) -> void:
	if not FileAccess.file_exists(WATER):
		return
	var w: Variant = JSON.parse_string(FileAccess.get_file_as_string(WATER))
	if not (w is Dictionary):
		return
	var spots: Dictionary = nd.get("fishing_spots", {})
	for id: String in spots:
		var d: Dictionary = spots[id]
		var verts: Array = ((w as Dictionary).get(str(d.get("water", "")), {}) as Dictionary).get("vertices", [])
		var nr: Array = d.get("near", [0, 0])
		var p := Vector2(float(nr[0]), float(nr[1]))
		var sorted := verts.duplicate()
		sorted.sort_custom(func(a: Array, b: Array) -> bool:
			return Vector2(float(a[0]), float(a[2])).distance_squared_to(p) < Vector2(float(b[0]), float(b[2])).distance_squared_to(p))
		var placed: Array[Vector3] = []
		var terrain := _terrain_data()
		for v: Array in sorted:
			var at := Vector3(float(v[0]), float(v[1]), float(v[2]))
			if terrain:
				var h: Variant = terrain.call("get_height", Vector3(at.x, 0.0, at.z))
				if h != null and not is_nan(float(h)) and float(h) > at.y - 0.4:
					continue   # the water mesh runs under the bank here: a spot must sit on open water
			var ok := true
			for q: Vector3 in placed:
				if q.distance_to(at) < 5.0:
					ok = false
			if not ok:
				continue
			placed.append(at)
			var n: Node3D = NODE.new()
			n.name = "fishing_%s_%d" % [id, placed.size()]
			var dd := d.duplicate()
			dd["skill"] = "fishing"
			n.call("setup", id, dd, float(nd.get("reach_m", 2.5)))
			n.set("radius", 1.0)
			n.set("height", 0.5)
			add_child(n)
			n.global_position = at
			made += 1
			if placed.size() >= int(d.get("count", 2)):
				break


func _terrain_data() -> Object:
	var scene := get_parent()
	for t: Node in scene.find_children("*", "Terrain3D", true, false):
		var d: Object = t.get("data")
		if d and d.has_method("get_height"):
			return d
	return null


func nodes() -> Array:
	return get_tree().get_nodes_in_group(&"gather_node")
