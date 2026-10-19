# Headless check of a region's backdrop against the region's real terrain (Claude, Oct 11, 2026).
#   godot --headless --path <project> --script res://world_backdrop/tools/check_backdrop.gd -- --region hub
# Loads backdrop_<region>.tscn and the region's Terrain3D data, then checks:
#   - the scene: root script, one mesh, no shadows, the far-look material, triangle count
#   - the seam: every backdrop vertex ON the terrain's edge sits at the terrain's own height (a little under it,
#     never above it by more than 5 cm)
#   - the apron: backdrop vertices just INSIDE the edge stay under the terrain (so they never poke through)
#   - the edge walls: 4 collision boxes appear when the scene runs
# Prints CHECK lines and BACKDROP CHECK OK / FAILED.
extends SceneTree

const TERRAIN := {
	"hub": {"data": "res://world_data/region_data"},
	"nile": {"scene": "res://world_data_nile/region_nile.tscn"},
}

var ok := true


func _initialize() -> void:
	var region := "hub"
	var args := OS.get_cmdline_user_args()
	for i in range(0, args.size() - 1):
		if args[i] == "--region":
			region = args[i + 1]
	process_frame.connect(_run.bind(region), CONNECT_ONE_SHOT)


func _check(name: String, good: bool, detail: String) -> void:
	if not good:
		ok = false
	print("CHECK %-34s %s  %s" % [name, "PASS" if good else "FAIL", detail])


func _run(region: String) -> void:
	var terrain: Node = null
	var t: Dictionary = TERRAIN.get(region, {})
	if t.has("scene"):
		var w: Node = (load(t["scene"]) as PackedScene).instantiate()
		get_root().add_child(w)
		terrain = w.find_child("Terrain3D", true, false)
	elif t.has("data"):
		terrain = ClassDB.instantiate("Terrain3D")
		terrain.set("data_directory", t["data"])
		get_root().add_child(terrain)
	var bd: Node3D = (load("res://world_backdrop/backdrop_%s.tscn" % region) as PackedScene).instantiate()
	get_root().add_child(bd)
	for k in 4:
		await process_frame
	var far := bd.get_node_or_null(^"Far") as MeshInstance3D
	_check("scene has Far mesh", far != null and far.mesh != null, "")
	if far == null:
		quit(1)
		return
	_check("root script", bd.get_script() != null and bd.has_method("_make_walls"), str(bd.get_script()))
	_check("no shadows", far.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF, "")
	var mat := far.material_override as ShaderMaterial
	_check("far-look material", mat != null and mat.shader.resource_path.ends_with("backdrop_far.gdshader"), "")
	var arr := far.mesh.surface_get_arrays(0)
	var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var U: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
	var U2: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV2]
	var I: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
	_check("surfaces / triangles", far.mesh.get_surface_count() == 1 and I.size() / 3 <= 60000,
			"%d surface, %d triangles, %d vertices" % [far.mesh.get_surface_count(), I.size() / 3, V.size()])
	var rect: Rect2 = bd.get("terrain_rect")
	var x0 := rect.position.x
	var z0 := rect.position.y
	var x1 := rect.end.x
	var z1 := rect.end.y
	if terrain == null:
		_check("terrain loaded", false, "no Terrain3D for " + region)
		quit(1)
		return
	var data: Object = terrain.get("data")
	var n_edge := 0
	var sum_d := 0.0
	var max_above := -1e9
	var max_below := 0.0
	var n_apron := 0
	var apron_above := 0
	var worst_apron := -1e9
	for i in V.size():
		if U2[i].y > 0.5:
			continue        # water
		var p := V[i]
		var on_edge := (absf(p.x - x0) < 0.01 or absf(p.x - x1) < 0.01) and p.z >= z0 - 0.01 and p.z <= z1 + 0.01
		on_edge = on_edge or ((absf(p.z - z0) < 0.01 or absf(p.z - z1) < 0.01) and p.x >= x0 - 0.01 and p.x <= x1 + 0.01)
		var inside := p.x > x0 + 0.01 and p.x < x1 - 0.01 and p.z > z0 + 0.01 and p.z < z1 - 0.01
		if not on_edge and not inside:
			continue
		# Terrain3D reads NaN exactly on its last row/column (no neighbour to blend with): ask a millimetre inside
		var q := Vector3(clampf(p.x, x0, x1 - 0.001), 0.0, clampf(p.z, z0, z1 - 0.001))
		var th: float = data.call("get_height", q)
		if is_nan(th):
			continue
		var d := p.y - th
		if on_edge:
			n_edge += 1
			sum_d += d
			max_above = maxf(max_above, d)
			max_below = minf(max_below, d)
		else:
			n_apron += 1
			worst_apron = maxf(worst_apron, d)
			if d > 0.05:
				apron_above += 1
	_check("seam vertices found", n_edge > 1000, "%d on the terrain edge" % n_edge)
	_check("seam never above the ground", max_above <= 0.05,
			"mesh - terrain: mean %.2f m, highest %.2f m, lowest %.2f m" % [sum_d / maxf(n_edge, 1), max_above, max_below])
	_check("seam close to the ground", sum_d / maxf(n_edge, 1) > -1.5, "(mean gap under 1.5 m)")
	_check("apron stays under the ground", apron_above == 0,
			"%d apron vertices, %d above the ground (worst %.2f m)" % [n_apron, apron_above, worst_apron])
	var walls := bd.get_node_or_null(^"EdgeWalls")
	_check("edge walls", walls != null and walls.get_child_count() == 4, "")
	var cam := Camera3D.new()
	cam.far = 1500.0
	get_root().add_child(cam)
	cam.make_current()
	await process_frame
	await process_frame
	_check("camera far raised", cam.far >= float(bd.get("camera_far_m")) - 0.5, "far now %.0f m" % cam.far)
	print("BACKDROP CHECK ", "OK" if ok else "FAILED", " (", region, ")")
	quit(0 if ok else 2)
