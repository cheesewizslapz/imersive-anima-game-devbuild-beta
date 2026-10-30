extends RefCounted
## STAND-IN road strip (first-playable S3, 2026-10-29). The installed pilot patch ends at local x/z 180; the opening's
## ROAD, ESCORT, TOWN and INN sites lie past it. This is a SEPARATE ground module: its own height field
## (data/road_strip.f32, cut from canon terrain-fit height.npy by source/prepare_road_strip.py, same origin, seam 0 m at
## x = 180), a plain earth-coloured mesh at 2 m steps and HeightMapShape3D collision at 1 m. pilot._terrain() and the
## approved look are untouched; the strip is only built while the opening is active (never in captures or perf runs).
## Fallback when the data file is missing: flat collision at the patch edge height (PROVISIONAL, logged).
## Re-cutting the main patch instead is left for Tyler (plan canon gap 4).

const DATA := "res://data/road_strip.f32"
const META := "res://data/road_strip.json"
const VIS_STEP := 2

var origin := Vector2(180, 100)
var width: int = 321
var depth: int = 281
var heights := PackedFloat32Array()
var flat_fallback: bool = false
var flat_y: float = 0.0
var root: Node3D = null


func load_data(edge_height: float) -> RefCounted:
	var meta: Variant = JSON.parse_string(FileAccess.get_file_as_string(META)) if FileAccess.file_exists(META) else null
	if meta is Dictionary and FileAccess.file_exists(DATA):
		origin = Vector2(float(meta.origin_local_xz[0]), float(meta.origin_local_xz[1]))
		width = int(meta.width)
		depth = int(meta.depth)
		heights = FileAccess.get_file_as_bytes(DATA).to_float32_array()
	if heights.size() != width * depth:
		flat_fallback = true
		flat_y = edge_height
		push_warning("STANDIN road strip: height data missing, using flat ground (PROVISIONAL)")
	return self


## True when (x, z) is on the strip and NOT on the installed pilot patch (which owns x, z < 180).
func owns(x: float, z: float, patch_max: float = 180.0) -> bool:
	var inside := x >= origin.x and z >= origin.y and x <= origin.x + width - 1 and z <= origin.y + depth - 1
	return inside and (x > patch_max or z > patch_max)


func height_at(x: float, z: float) -> float:
	if flat_fallback:
		return flat_y
	var fx := clampf(x - origin.x, 0, width - 1.001)
	var fz := clampf(z - origin.y, 0, depth - 1.001)
	var ix := int(fx)
	var iz := int(fz)
	var ax := fx - ix
	var az := fz - iz
	return lerpf(lerpf(heights[iz * width + ix], heights[iz * width + ix + 1], ax),
		lerpf(heights[(iz + 1) * width + ix], heights[(iz + 1) * width + ix + 1], ax), az)


func build(parent: Node3D) -> Node3D:
	root = Node3D.new()
	root.name = "STANDIN_RoadStrip"
	parent.add_child(root)
	var body := StaticBody3D.new()
	body.name = "STANDIN_RoadStripCollision"
	var col := CollisionShape3D.new()
	if flat_fallback:
		var box := BoxShape3D.new()
		box.size = Vector3(width, 1, depth)
		col.shape = box
		col.position = Vector3(origin.x + width * 0.5, flat_y - 0.5, origin.y + depth * 0.5)
	else:
		var hs := HeightMapShape3D.new()
		hs.map_width = width
		hs.map_depth = depth
		hs.map_data = heights
		col.shape = hs
		col.position = Vector3(origin.x + float(width - 1) * 0.5, 0, origin.y + float(depth - 1) * 0.5)
	body.add_child(col)
	root.add_child(body)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nx := int((width - 1) / VIS_STEP) + 1
	var nz := int((depth - 1) / VIS_STEP) + 1
	for iz: int in nz:
		for ix: int in nx:
			var x := origin.x + ix * VIS_STEP
			var z := origin.y + iz * VIS_STEP
			var n := Vector3(height_at(x - 1, z) - height_at(x + 1, z), 2, height_at(x, z - 1) - height_at(x, z + 1)).normalized()
			st.set_normal(n)
			st.add_vertex(Vector3(x, height_at(x, z) + 0.02, z))
	for iz: int in nz - 1:
		for ix: int in nx - 1:
			var a := iz * nx + ix
			for i: int in [a, a + 1, a + nx, a + 1, a + nx + 1, a + nx]:
				st.add_index(i)
	var mi := MeshInstance3D.new()
	mi.name = "STANDIN_RoadStripGround"
	mi.mesh = st.commit()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://shaders/s25_road_ground.gdshader")
	mat.set_shader_parameter("forest_colour", load("res://assets/materials/forest_floor/forest_floor_diff_2k.jpg"))
	mat.set_shader_parameter("forest_normal", load("res://assets/materials/forest_floor/forest_floor_nor_gl_2k.jpg"))
	mat.set_shader_parameter("path_colour", load("res://assets/materials/brown_mud_leaves_01/brown_mud_leaves_01_diff_2k.jpg"))
	mat.set_shader_parameter("path_normal", load("res://assets/materials/brown_mud_leaves_01/brown_mud_leaves_01_nor_gl_2k.jpg"))
	mi.material_override = mat
	root.add_child(mi)
	return root
