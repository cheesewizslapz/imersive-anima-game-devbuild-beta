extends Node3D
## Wild flora across the whole 8 km map (world-build, Oct 13 2026).
## Streams square cells of plants around the camera, layer by layer (undergrowth, grass, small plants, rocks).
## Nothing is stored per plant: each cell is rebuilt the same way every time from a seed, the density mask
## (data/world8k/maps/wild_mask_1024.bin, made by tools/flora/make_wild_mask.py) and the species table for the
## biome (data/flora/wild_layers.json). Ground height comes from Terrain3D. Inside start_m of the clearing the
## hand-built jungle flora is used instead (soft edge over blend_m). Villages are kept clear.
## One MultiMesh per species per cell (one draw call each), drawn only within the layer's radius.
## Cost: cells are built a couple per frame as you move; cells left behind are freed.

const MASK := "res://data/world8k/maps/wild_mask_1024.bin"
const LAYERS := "res://data/flora/wild_layers.json"
const MESH_DIR := "res://assets/flora/meshes/"
const CLEARING := Vector3(0.0, 0.0, 26.0)
const OUTDOOR_BIT := 1 << 4
const WorldGrid := preload("res://scripts/world/world_grid.gd")
const MASK_N := 1024          # cells per side; the square it covers comes from WorldGrid (data/world8k/maps_8k.json)

var cfg: Dictionary = {}
var mask := PackedByteArray()
var terrain_data: Object = null
var villages: Array = []      # [Vector3 centre, radius]
var road_clear: Image = null  # Oct 14: white 4 m cells along every road (data/world8k/maps/road_clear_4m.png): no plants but grass
var cells: Dictionary = {}    # "layer:i,j" -> Node3D
var queue: Array = []         # [layer, i, j]
var meshes: Dictionary = {}
var shapes: Dictionary = {}      # tree species -> [Shape3D, Transform3D] (first collision shape in assets/flora/<sp>.glb)
var bodies: Dictionary = {}      # cell key -> physics body RID
var built_plants := 0
var _last_scan := Vector3(1e9, 0, 1e9)


func _ready() -> void:
	name = "WildFlora"
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAYERS))
	if not (v is Dictionary):
		push_warning("wild_flora: wild_layers.json missing or broken")
		set_process(false)
		return
	cfg = v
	mask = FileAccess.get_file_as_bytes(MASK)
	if mask.size() != MASK_N * MASK_N * 4:
		push_warning("wild_flora: mask missing (run tools/flora/make_wild_mask.py)")
		set_process(false)
		return
	_load_villages()
	var rp := "res://data/world8k/maps/road_clear_4m.png"
	if FileAccess.file_exists(rp):
		road_clear = Image.load_from_file(ProjectSettings.globalize_path(rp))
	_find_terrain.call_deferred()


func _find_terrain() -> void:
	var root: Node = get_tree().current_scene if get_tree() else get_parent()
	if root:
		for t: Node in root.find_children("*", "Terrain3D", true, false):
			var d: Object = t.get("data")
			if d and d.has_method("get_height"):
				terrain_data = d
				break
	if terrain_data == null:
		push_warning("wild_flora: no Terrain3D found; off")
		set_process(false)


func _load_villages() -> void:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/world8k/villages.json")) if FileAccess.file_exists("res://data/world8k/villages.json") else null
	if v is Dictionary:
		for vv: Dictionary in (v as Dictionary).get("villages", []):
			var c: Variant = vv.get("centre")
			if c is Array and (c as Array).size() >= 2:
				villages.append([Vector3(float(c[0]), 0, float(c[1])), float(vv.get("radius_m", 15.0)) + float(cfg.get("village_clear_m", 2.0))])
	# Layout v2 keep-outs (world-build, Oct 14): hub, holds, camps and doors get clear ground; ruins keep their overgrowth.
	var s: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/world8k/layout_v2_sites.json")) if FileAccess.file_exists("res://data/world8k/layout_v2_sites.json") else null
	if s is Dictionary:
		var extra := {"dwarf_great_gate": 70.0, "goblin_door": 25.0, "sentinel_lair_entrance": 45.0, "fish_town": 75.0, "asgard_citadel": 60.0}
		for k: String in (s as Dictionary).keys():
			var e: Variant = (s as Dictionary)[k]
			if not (e is Dictionary) or not (e as Dictionary).has("x"):
				continue
			var r := float((e as Dictionary).get("pad_r", extra.get(k, 0.0)))
			if r > 0.0:
				villages.append([Vector3(float(e["x"]), 0, float(e["z"])), r + 6.0])


func _focus() -> Vector3:
	var cam := get_viewport().get_camera_3d()
	return cam.global_position if cam else Vector3.ZERO


func _process(_dt: float) -> void:
	if terrain_data == null:
		return
	var f := _focus()
	if Vector2(f.x - _last_scan.x, f.z - _last_scan.z).length() > 12.0:
		_scan(f)
		_last_scan = f
	var n := int(cfg.get("cells_per_frame", 2))
	while n > 0 and not queue.is_empty():
		var q: Array = queue.pop_front()
		var key := "%s:%d,%d" % [q[0], q[1], q[2]]
		if cells.has(key):
			continue
		var lc: Dictionary = cfg["layers"][q[0]]
		var cs := float(lc["cell"])
		var cc := Vector3((float(q[1]) + 0.5) * cs, 0, (float(q[2]) + 0.5) * cs)
		if Vector2(cc.x - f.x, cc.z - f.z).length() > float(lc["radius"]) + cs:
			continue
		cells[key] = _build_cell(str(q[0]), int(q[1]), int(q[2]), key)
		n -= 1


## Queue the cells near the camera (nearest first) and free the ones left far behind.
func _scan(f: Vector3) -> void:
	var start := float(cfg.get("start_m", 1120.0))
	var wanted: Array = []
	for ln: String in cfg["layers"]:
		var lc: Dictionary = cfg["layers"][ln]
		var cs := float(lc["cell"])
		var r := float(lc["radius"]) + cs * 0.75
		var i0 := int(floor((f.x - r) / cs))
		var i1 := int(floor((f.x + r) / cs))
		var j0 := int(floor((f.z - r) / cs))
		var j1 := int(floor((f.z + r) / cs))
		for i in range(i0, i1 + 1):
			for j in range(j0, j1 + 1):
				var cc := Vector3((float(i) + 0.5) * cs, 0, (float(j) + 0.5) * cs)
				var d := Vector2(cc.x - f.x, cc.z - f.z).length()
				if d > r:
					continue
				if Vector2(cc.x - CLEARING.x, cc.z - CLEARING.z).length() + cs * 0.75 < start:
					continue        # fully inside the hand-built jungle
				if not cells.has("%s:%d,%d" % [ln, i, j]):
					wanted.append([d, ln, i, j])
	wanted.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	queue.clear()
	for w: Array in wanted:
		queue.append([w[1], w[2], w[3]])
	for key: String in cells.keys():
		var ln := key.split(":")[0]
		var lc: Dictionary = cfg["layers"][ln]
		var cs := float(lc["cell"])
		var ij := key.split(":")[1].split(",")
		var cc := Vector3((float(ij[0]) + 0.5) * cs, 0, (float(ij[1]) + 0.5) * cs)
		if Vector2(cc.x - f.x, cc.z - f.z).length() > (float(lc["radius"]) + cs) * 1.3:
			var nd: Node = cells[key]
			if bodies.has(key):
				PhysicsServer3D.free_rid(bodies[key])
				bodies.erase(key)
			if is_instance_valid(nd):
				built_plants -= int(nd.get_meta(&"plants", 0))
				nd.queue_free()
			cells.erase(key)


func _mask_at(x: float, z: float) -> PackedByteArray:
	var c := WorldGrid.cell(x, z, MASK_N)   # Oct 15: outside the mapped square = no plants (was: copy of the edge cell)
	if c.x < 0:
		return PackedByteArray([0, 0, 0, 0])
	var k := (c.y * MASK_N + c.x) * 4
	return mask.slice(k, k + 4)


func _table(layer: String, biome: int) -> Dictionary:
	var b: Dictionary = (cfg.get("biomes", {}) as Dictionary).get(str(biome), {})
	if b.has(layer):
		return b[layer]
	return (cfg.get("default", {}) as Dictionary).get(layer, {})


func _mesh(sp: String) -> Mesh:
	if meshes.has(sp):
		return meshes[sp]
	var p := MESH_DIR + sp + ".res"
	var m: Mesh = load(p) if ResourceLoader.exists(p) else null
	meshes[sp] = m
	return m


func _shape(sp: String) -> Array:
	if shapes.has(sp):
		return shapes[sp]
	var out: Array = []
	var p := "res://assets/flora/%s.glb" % sp
	if ResourceLoader.exists(p):
		var inst := (load(p) as PackedScene).instantiate()
		for c: Node in inst.find_children("*", "CollisionShape3D", true, false):
			var cs := c as CollisionShape3D
			if cs.shape:
				var xf := Transform3D.IDENTITY
				var n: Node = cs
				while n and n != inst:
					if n is Node3D:
						xf = (n as Node3D).transform * xf
					n = n.get_parent()
				out = [cs.shape, xf]
				break
		inst.free()
	shapes[sp] = out
	return out


func _build_cell(layer: String, ci: int, cj: int, key: String = "") -> Node3D:
	var lc: Dictionary = cfg["layers"][layer]
	var cs := float(lc["cell"])
	var start := float(cfg.get("start_m", 1120.0))
	var blend := float(cfg.get("blend_m", 160.0))
	var ch := {"r": 0, "g": 1, "b": 2}.get(str(lc.get("channel", "g")), 1) as int
	var sc: Array = lc.get("scale", [0.8, 1.2])
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%s:%d,%d" % [layer, ci, cj])
	var ox := float(ci) * cs
	var oz := float(cj) * cs
	var n := int(round(float(lc["per_m2"]) * cs * cs))
	var by: Dictionary = {}
	for _k in n:
		var x := ox + rng.randf() * cs
		var z := oz + rng.randf() * cs
		var m := _mask_at(x, z)
		var dens := float(m[ch]) / 255.0
		var roll := rng.randf()
		var pick := rng.randf()
		var turn := rng.randf() * 360.0
		var s := rng.randf_range(float(sc[0]), float(sc[1]))
		if roll > dens:
			continue
		var dc := Vector2(x - CLEARING.x, z - CLEARING.z).length()
		if dc < start or (dc < start + blend and rng.randf() > (dc - start) / blend):
			continue
		if road_clear and layer != "grass" and WorldGrid.image_set(road_clear, x, z):
			continue
		var blocked := false
		for vk: Array in villages:
			if Vector2(x - vk[0].x, z - vk[0].z).length() < float(vk[1]):
				blocked = true
				break
		if blocked:
			continue
		var tab := _table(layer, int(m[3]))
		if tab.is_empty():
			continue
		var tot := 0.0
		for sp: String in tab:
			tot += float(tab[sp])
		var t := pick * tot
		var chosen := ""
		for sp: String in tab:
			t -= float(tab[sp])
			if t <= 0.0:
				chosen = sp
				break
		if chosen == "":
			continue
		var h: Variant = terrain_data.call("get_height", Vector3(x, 0, z))
		if h == null or is_nan(float(h)) or float(h) < -1000.0:
			continue
		if not by.has(chosen):
			by[chosen] = []
		(by[chosen] as Array).append([x - ox, float(h), z - oz, turn, s])
	var node := Node3D.new()
	node.position = Vector3(ox, 0, oz)
	add_child(node)
	var count := 0
	var end := float(lc["radius"]) + cs * 0.75
	var is_tree := str(lc.get("type", "")) == "tree"
	var body := RID()
	if is_tree and bool(lc.get("collide", false)) and not by.is_empty():
		body = PhysicsServer3D.body_create()
		PhysicsServer3D.body_set_mode(body, PhysicsServer3D.BODY_MODE_STATIC)
		PhysicsServer3D.body_set_space(body, get_world_3d().space)
		PhysicsServer3D.body_set_state(body, PhysicsServer3D.BODY_STATE_TRANSFORM, Transform3D(Basis.IDENTITY, Vector3(ox, 0, oz)))
		PhysicsServer3D.body_set_collision_layer(body, 1)
		PhysicsServer3D.body_set_collision_mask(body, 0)
		bodies[key] = body
	for sp: String in by:
		var rows: Array = by[sp]
		if is_tree:
			var shp := _shape(sp)
			if body.is_valid() and not shp.is_empty():
				for r: Array in rows:
					var b := Basis(Vector3.UP, deg_to_rad(float(r[3]))).scaled(Vector3.ONE * float(r[4]))
					PhysicsServer3D.body_add_shape(body, (shp[0] as Shape3D).get_rid(), Transform3D(b, Vector3(float(r[0]), float(r[1]), float(r[2]))) * (shp[1] as Transform3D))
			var far_mesh := _mesh(sp + "_far")
			if far_mesh:
				_mm(node, far_mesh, rows, rng, float(lc.get("near_end", 190.0)), end, false)
		var mesh := _mesh(sp)
		if mesh == null:
			continue
		var near_end := float(lc.get("near_end", 190.0)) if is_tree else end
		_mm(node, mesh, rows, rng, 0.0, near_end, is_tree)
		count += rows.size()
	node.set_meta(&"plants", count)
	built_plants += count
	return node


func _mm(node: Node3D, mesh: Mesh, rows: Array, rng: RandomNumberGenerator, begin: float, end: float, shadow: bool) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = rows.size()
	for i in rows.size():
		var r: Array = rows[i]
		var b := Basis(Vector3.UP, deg_to_rad(float(r[3]))).scaled(Vector3.ONE * float(r[4]))
		mm.set_instance_transform(i, Transform3D(b, Vector3(float(r[0]), float(r[1]), float(r[2]))))
		mm.set_instance_custom_data(i, Color(rng.randf(), 0, 0, 0))
	var mi := MultiMeshInstance3D.new()
	mi.multimesh = mm
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	mi.layers = OUTDOOR_BIT
	mi.visibility_range_begin = begin
	mi.visibility_range_end = end
	mi.visibility_range_end_margin = 4.0
	node.add_child(mi)


func stats() -> Dictionary:
	return {"cells": cells.size(), "queued": queue.size(), "plants": built_plants}
